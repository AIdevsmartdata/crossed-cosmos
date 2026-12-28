// kvu3d.cpp: Monte Carlo measurements for SU(2) on an arbitrary graph of plaquettes (file formats: FORMAT.md).
//
// One source, three ways to compile it:
//   g++ (OpenMP), without a card .............. make cpu   -> bin/kvu3d_cpu_f32, bin/kvu3d_cpu_f64
//   nvcc, on an NVIDIA card (src/kvu3d.cu) .... make cuda  -> bin/kvu3d_cuda_f32, bin/kvu3d_cuda_f64
//   g++ -DKVU3D_CARTE_SIMULEE (tests) ......... the "card" code path, executed on the processor
// The macro KVU3D_F32 selects the precision of the links (F32), otherwise F64. The sums are always in F64.
//
// MODEL. Variables U_e in SU(2) (unit quaternions), weight exp( sum_p K[c(p)] P_p ),
// P_p = 1/2 tr( U_e0 U_e1 U_e2 U_e3 ); a negative link number means the inverse.
// Conditionally on all the others, a link q has the density exp(q.V), V = sum of the K[c(p)] v_p (the "field", `champ`),
// where v_p is the part of the plaquette: P_p = q.v_p (scalar product of quaternions).
//
// SAME BITS EVERYWHERE. The kernels use only + - x / square root and fma, all correctly rounded according to the
// IEEE 754 standard, and conversions between integers and floating-point numbers. Logarithm, exponential, sine and cosine
// are written here. Compiled without implicit contraction (g++ -ffp-contract=off, nvcc -fmad=false) and without fast-math,
// the program must give the same bits on the processor and on the card, at equal precision. What is checked without a card
// is then checked for the card as well, and a silent corruption shows up when files are compared.
//
// NO RACE BETWEEN THREADS (proof). An update kernel treats one colour k; the thread (l, c) updates the link
// l of colour k in the copy c.
//   1. Writes: the thread (l, c) writes only U[l][c]. A link appears only once in the list of ranks, and each
//      pair (l, c) is given to a single thread: no cell is written twice.
//   2. Reads: the thread (l, c) reads U[l][c], its own, and U[m][c] for the links m that share a plaquette with
//      l. The colouring forbids two links of the same colour in one plaquette (verified afterwards by `colorier`),
//      so m is not of colour k and no thread of this kernel writes U[m][c].
//   3. The kernels are sent to the same stream: one is finished, its writes visible, before the next one starts.
//   A local step runs over a subset of the links of the colour: points 1 and 2 hold a fortiori.
//   The measurement kernels read U without writing it. Each of their threads (y, c) writes or increments only the cells
//   (row of y, copy c), which no other thread of the same kernel touches.
//   There is no atomic operation and the order of execution does not matter: the result is reproducible bit for bit.

#include <algorithm>
#include <cerrno>
#include <chrono>
#include <climits>
#include <cmath>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <new>
#include <string>
#include <vector>
#include <fcntl.h>
#include <math.h>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <unistd.h>
#ifdef _OPENMP
#include <omp.h>
#endif

#ifdef __FAST_MATH__
#error "kvu3d : ne pas compiler avec -ffast-math, la loi des tirages et l'identité des bits en dépendent"
#endif

#undef KV_CARTE
#undef KV_HD
#undef KV_PRECISION
#undef REEL
#if defined(__CUDACC__) || defined(__CUDA__)
#include <cuda_runtime.h>
#define KV_CARTE 1
#elif defined(KVU3D_CARTE_SIMULEE)
#include "../tests/carte_simulee.h"
#define KV_CARTE 1
#else
#define KV_CARTE 0
#endif

#if KV_CARTE
#define KV_HD __host__ __device__ static inline
#else
#define KV_HD static inline
#endif

#ifdef KVU3D_F32
typedef float reel;
#define KV_PRECISION "F32"
#else
typedef double reel;
#define KV_PRECISION "F64"
#endif
#define REEL(x) ((reel)(x))

static const char *const VERSION = "1.0.0";

// ===========================================================================================================
// 1. Arithmetic shared by the host and the card
// ===========================================================================================================
KV_HD float fma_(float a, float b, float c) { return fmaf(a, b, c); }
KV_HD double fma_(double a, double b, double c) { return fma(a, b, c); }
KV_HD float racine(float x) { return sqrtf(x); }
KV_HD double racine(double x) { return sqrt(x); }

struct alignas(4 * sizeof(reel)) Quat { reel a, b, c, d; };

KV_HD Quat quat(reel a, reel b, reel c, reel d) {
  Quat q;
  q.a = a; q.b = b; q.c = c; q.d = d;
  return q;
}
KV_HD Quat zero() { return quat(REEL(0), REEL(0), REEL(0), REEL(0)); }
KV_HD Quat produit(const Quat &p, const Quat &q) {
  return quat(fma_(p.a, q.a, -fma_(p.b, q.b, fma_(p.c, q.c, p.d * q.d))),
              fma_(p.a, q.b, fma_(p.b, q.a, fma_(p.c, q.d, -(p.d * q.c)))),
              fma_(p.a, q.c, fma_(p.c, q.a, fma_(p.d, q.b, -(p.b * q.d)))),
              fma_(p.a, q.d, fma_(p.d, q.a, fma_(p.b, q.c, -(p.c * q.b)))));
}
KV_HD reel scalaire(const Quat &p, const Quat &q) {
  return fma_(p.a, q.a, fma_(p.b, q.b, fma_(p.c, q.c, p.d * q.d)));
}
// w + k v
KV_HD Quat ajouter(const Quat &w, reel k, const Quat &v) {
  return quat(fma_(k, v.a, w.a), fma_(k, v.b, w.b), fma_(k, v.c, w.c), fma_(k, v.d, w.d));
}
// Brings an almost unit quaternion back to norm 1: one Newton step, q (1 - e/2) with e = |q|^2 - 1.
// The first fma gives a^2 - 1 without cancellation: the norm is right up to rounding.
KV_HD Quat unitaire(const Quat &q) {
  const reel e = fma_(q.d, q.d, fma_(q.c, q.c, fma_(q.b, q.b, fma_(q.a, q.a, REEL(-1)))));
  return ajouter(q, REEL(-0.5) * e, q);
}

// ---- Philox4x32-10 (Salmon et al., 2011): 128-bit counter, 64-bit key, 4 words of 32 bits ------------------
struct Mots { uint32_t m[4]; };
KV_HD Mots philox(uint32_t c0, uint32_t c1, uint32_t c2, uint32_t c3, uint32_t k0, uint32_t k1) {
  for (int tour = 0; tour < 10; ++tour) {
    const uint64_t p0 = (uint64_t)0xD2511F53u * c0, p1 = (uint64_t)0xCD9E8D57u * c2;
    const uint32_t n0 = (uint32_t)(p1 >> 32) ^ c1 ^ k0, n2 = (uint32_t)(p0 >> 32) ^ c3 ^ k1;
    c0 = n0; c1 = (uint32_t)p1; c2 = n2; c3 = (uint32_t)p0;
    k0 += 0x9E3779B9u; k1 += 0xBB67AE85u;
  }
  Mots r;
  r.m[0] = c0; r.m[1] = c1; r.m[2] = c2; r.m[3] = c3;
  return r;
}

// What identifies a draw: counter (copy, link, step, index), key = seed. A link is drawn at most once per
// step. Indices used: 4e and 4e+1 for the trial e = 0, 1, 2... (the second in F64 only), 4n+2 for the direction
// after n trials; they are all distinct. Step 0 serves for the hot start; full and local steps share the
// same count, starting from 1: no counter is used twice.
struct Tirage { uint32_t copie, lien, pas, g0, g1; };

// Uniform in (0, 1]. F32: (word + 1/2) 2^-32 rounded to nearest. F64: the same number extended by 32
// more bits. The two precisions therefore follow the same sequence, up to rounding.
KV_HD reel uniforme(uint32_t haut, uint32_t bas) {
#ifdef KVU3D_F32
  (void)bas;
  return ((float)haut + 0.5f) * 2.3283064365386962890625e-10f;  // 2^-32
#else
  return fma((double)haut, 2.3283064365386962890625e-10, ((double)bas + 0.5) * 5.42101086242752217003726400434970855712890625e-20);
#endif
}
struct Uniformes { reel u[4]; };
KV_HD Uniformes quatre_uniformes(const Tirage &t, uint32_t essai) {
  const Mots h = philox(t.copie, t.lien, t.pas, 4u * essai, t.g0, t.g1);
#ifdef KVU3D_F32
  const Mots b = h;  // not read in F32
#else
  const Mots b = philox(t.copie, t.lien, t.pas, 4u * essai + 1u, t.g0, t.g1);
#endif
  Uniformes r;
  for (int i = 0; i < 4; ++i) r.u[i] = uniforme(h.m[i], b.m[i]);
  return r;
}

// ---- Logarithm (fdlibm scheme: x = 2^k (1+f), s = f/(2+f), minimax polynomial in s^2) --------------------
KV_HD uint32_t bits_de(float x) { uint32_t i; memcpy(&i, &x, sizeof i); return i; }
KV_HD uint64_t bits_de(double x) { uint64_t i; memcpy(&i, &x, sizeof i); return i; }
KV_HD float reel_de(uint32_t i) { float x; memcpy(&x, &i, sizeof x); return x; }
KV_HD double reel_de(uint64_t i) { double x; memcpy(&x, &i, sizeof x); return x; }

// log(1+f) + k log 2 for 1+f in [sqrt(1/2), sqrt(2)]
KV_HD reel noyau_log(reel f, reel k) {
  const reel s = f / (REEL(2) + f), z = s * s, w = z * z, h = REEL(0.5) * f * f;
#ifdef KVU3D_F32
  const reel t1 = w * fma_(w, 0.2427907884120941162109375f, 0.4000097215175628662109375f);
  const reel t2 = z * fma_(w, 0.284987866878509521484375f, 0.66666662693023681640625f);
  const reel l2h = 0.69313812255859375f, l2b = 9.0580006144591607153415679931640625e-6f;
#else
  const reel t1 = w * fma_(w, fma_(w, 1.531383769920937332e-01, 2.222219843214978396e-01), 3.999999999940941908e-01);
  const reel t2 = z * fma_(w, fma_(w, fma_(w, 1.479819860511658591e-01, 1.818357216161805012e-01),
                                   2.857142874366239149e-01), 6.666666666666735130e-01);
  const reel l2h = 6.93147180369123816490e-01, l2b = 1.90821492927058770002e-10;
#endif
  const reel r = t1 + t2;
  return k * l2h - ((h - fma_(s, h + r, k * l2b)) - f);
}
// x > 0, normal
KV_HD reel logarithme(reel x) {
#ifdef KVU3D_F32
  const uint32_t i = bits_de(x) + (0x3f800000u - 0x3f3504f3u);
  const int k = (int)(i >> 23) - 127;
  const reel m = reel_de((i & 0x007fffffu) + 0x3f3504f3u);
#else
  const uint64_t decale = (uint64_t)0x3fe6a09eu << 32;
  const uint64_t i = bits_de(x) + (((uint64_t)0x3ff00000u << 32) - decale);
  const int k = (int)(i >> 52) - 1023;
  const reel m = reel_de((i & (uint64_t)0x000fffffffffffff) + decale);
#endif
  return noyau_log(m - REEL(1), (reel)k);
}
// log(1+x), x >= 0, accurate for small x
KV_HD reel logarithme1p(reel x) {
  if (x < REEL(0.41)) return noyau_log(x, REEL(0));
  return logarithme(REEL(1) + x);
}

// ---- g(x) = 1/(1 + exp(-x)), in F64 in both precisions --------------------------------------------------------
// exp(x), -700 < x <= 0: x = k log 2 + r with |r| <= log(2)/2, Taylor series up to r^13
KV_HD double exponentielle(double x) {
  const int k = (int)(x * 1.4426950408889634074 - 0.5);  // x <= 0: truncating towards zero rounds to nearest
  const double r = fma(-(double)k, 1.90821492927058770002e-10, fma(-(double)k, 6.93147180369123816490e-01, x));
  double s = fma(r, 1. / 6227020800., 1. / 479001600.);
  s = fma(r, s, 1. / 39916800.);
  s = fma(r, s, 1. / 3628800.);
  s = fma(r, s, 1. / 362880.);
  s = fma(r, s, 1. / 40320.);
  s = fma(r, s, 1. / 5040.);
  s = fma(r, s, 1. / 720.);
  s = fma(r, s, 1. / 120.);
  s = fma(r, s, 1. / 24.);
  s = fma(r, s, 1. / 6.);
  s = fma(r, s, 0.5);
  s = fma(r, s, 1.);
  s = fma(r, s, 1.);
  return s * reel_de((uint64_t)(k + 1023) << 52);
}
KV_HD double logistique(double x) {
  if (!(x > -700.)) return x < 0. ? 0. : x;  // minus infinity (no neighbour) gives 0, a NaN stays visible
  if (x > 40.) return 1.;
  const double e = exponentielle(x < 0. ? x : -x);
  return (x < 0. ? e : 1.) / (1. + e);
}

// ---- cos(2 pi u) and sin(2 pi u), 0 <= u <= 1: exact reduction to one eighth of a turn, then Taylor series ---
KV_HD void cos_sin_tours(reel u, reel &co, reel &si) {
  const int j = (int)fma_(REEL(4), u, REEL(0.5));
  const reel x = REEL(6.283185307179586477) * fma_(REEL(-0.25), (reel)j, u), y = x * x;
#ifdef KVU3D_F32
  reel s = fma_(y, REEL(1. / 362880), REEL(-1. / 5040));
  reel c = fma_(y, REEL(-1. / 3628800), REEL(1. / 40320));
#else
  reel s = fma_(y, 1. / 355687428096000., -1. / 1307674368000.);
  s = fma_(y, s, 1. / 6227020800.);
  s = fma_(y, s, -1. / 39916800.);
  s = fma_(y, s, 1. / 362880.);
  s = fma_(y, s, -1. / 5040.);
  reel c = fma_(y, 1. / 20922789888000., -1. / 87178291200.);
  c = fma_(y, c, 1. / 479001600.);
  c = fma_(y, c, -1. / 3628800.);
  c = fma_(y, c, 1. / 40320.);
#endif
  s = fma_(y, s, REEL(1. / 120));
  s = fma_(y, s, REEL(-1. / 6));
  s = fma_(x * y, s, x);
  c = fma_(y, c, REEL(-1. / 720));
  c = fma_(y, c, REEL(1. / 24));
  c = fma_(y, c, REEL(-0.5));
  c = fma_(y, c, REEL(1));
  co = (j & 1) ? s : c;
  si = (j & 1) ? c : s;
  if ((j + 1) & 2) co = -co;
  if (j & 2) si = -si;
}

// ---- Ratio I2/I1 and J(z) = 2 I1(z)/z -------------------------------------------------------------------------
// z < z_grand: continued fraction z I_k/I_(k-1) = z^2/(2k + z I_(k+1)/I_k), all terms positive, started with
//   I_(n+1)/I_n ~ z/(n + 1/2 + sqrt((n + 3/2)^2 + z^2));
// z >= z_grand: expansion I2/I1 = sum of the c_k z^-k, solution of r' = 1 - r^2 - 3 r/z (c_k exact rationals);
//   log J(z) = z - (3/2) log z + log sqrt(2/pi) - P(1/z), P(y) = sum of the c_(j+1) y^j / j.
// Truncation: at most 5e-9 in F32, 1e-16 in F64; the total error is measured by tests/lancer.py with mpmath.
#ifdef KVU3D_F32
enum { N_FRACTION = 14, N_SERIE = 26 };
KV_HD reel z_grand() { return 12.f; }  // the expansion in 1/z is used beyond this value
KV_HD reel z_petit() { return 20.f; }  // the power series of J is used up to this value
KV_HD reel serie_rapport(reel y) {
  reel r = REEL(275.6161079406738);
  r = fma_(r, y, REEL(63.333984375));
  r = fma_(r, y, REEL(16.585784912109375));
  r = fma_(r, y, REEL(5.0625));
  r = fma_(r, y, REEL(1.8544921875));
  r = fma_(r, y, REEL(0.84375));
  r = fma_(r, y, REEL(0.4921875));
  r = fma_(r, y, REEL(0.375));
  r = fma_(r, y, REEL(0.375));
  r = fma_(r, y, REEL(-1.5));
  return fma_(r, y, REEL(1));
}
KV_HD reel serie_logJ(reel y) {
  reel r = REEL(30.624011993408203);
  r = fma_(r, y, REEL(7.916748046875));
  r = fma_(r, y, REEL(2.3693978445870534));
  r = fma_(r, y, REEL(0.84375));
  r = fma_(r, y, REEL(0.3708984375));
  r = fma_(r, y, REEL(0.2109375));
  r = fma_(r, y, REEL(0.1640625));
  r = fma_(r, y, REEL(0.1875));
  r = fma_(r, y, REEL(0.375));
  return r * y;
}
#else
enum { N_FRACTION = 30, N_SERIE = 52 };
KV_HD reel z_grand() { return 24.; }
KV_HD reel z_petit() { return 40.; }
KV_HD reel serie_rapport(reel y) {
  reel r = 949785574.1693275;
  r = fma_(r, y, 112471808.58785248);
  r = fma_(r, y, 14165199.143220821);
  r = fma_(r, y, 1905343.3333740234);
  r = fma_(r, y, 275032.0825918615);
  r = fma_(r, y, 42844.29345703125);
  r = fma_(r, y, 7251.037440061569);
  r = fma_(r, y, 1344.05419921875);
  r = fma_(r, y, 275.6161079406738);
  r = fma_(r, y, 63.333984375);
  r = fma_(r, y, 16.585784912109375);
  r = fma_(r, y, 5.0625);
  r = fma_(r, y, 1.8544921875);
  r = fma_(r, y, 0.84375);
  r = fma_(r, y, 0.4921875);
  r = fma_(r, y, 0.375);
  r = fma_(r, y, 0.375);
  r = fma_(r, y, -1.5);
  return fma_(r, y, 1.);
}
KV_HD reel serie_logJ(reel y) {
  reel r = 55869739.657019265;
  r = fma_(r, y, 7029488.03674078);
  r = fma_(r, y, 944346.6095480548);
  r = fma_(r, y, 136095.95238385882);
  r = fma_(r, y, 21156.314045527808);
  r = fma_(r, y, 3570.3577880859375);
  r = fma_(r, y, 659.185221823779);
  r = fma_(r, y, 134.405419921875);
  r = fma_(r, y, 30.624011993408203);
  r = fma_(r, y, 7.916748046875);
  r = fma_(r, y, 2.3693978445870534);
  r = fma_(r, y, 0.84375);
  r = fma_(r, y, 0.3708984375);
  r = fma_(r, y, 0.2109375);
  r = fma_(r, y, 0.1640625);
  r = fma_(r, y, 0.1875);
  r = fma_(r, y, 0.375);
  return r * y;
}
#endif
// I2(z) / (z I1(z)), z >= 0; equal to 1/4 at 0, so a zero field needs no special case
KV_HD reel rapport_sur_z(reel z) {
  if (z < z_grand()) {
    const reel x = z * z, n = (reel)N_FRACTION;
    reel s = x / (n + REEL(0.5) + racine(fma_(n + REEL(1.5), n + REEL(1.5), x)));
    for (int k = N_FRACTION; k > 2; --k) s = x / ((reel)(2 * k) + s);
    return REEL(1) / (REEL(4) + s);
  }
  const reel y = REEL(1) / z;
  return y * serie_rapport(y);
}
KV_HD reel rapport_i2_i1(reel z) { return z * rapport_sur_z(z); }

// log J(z') - log J(z), with x = z^2, xp = z'^2 and dx = xp - x known without cancellation. We never form the difference
// of two large logarithms: the error is a few roundings of the difference, plus at worst 4e-9 (F32) from the series
// in 1/z. We always start from the smaller argument, hence the exact antisymmetry ecart(x, xp) = -ecart(xp, x).
// Series, dx >= 0: B(y) = J with y = z^2/4, and the divided difference E = (B(y') - B(y))/(y' - y), by Horner's rule.
KV_HD reel ecart_logJ_serie(reel x, reel xp, reel dx) {
  const reel y = REEL(0.25) * x, yp = REEL(0.25) * xp;
  reel b = REEL(1), bp = REEL(1), e = REEL(0);
  for (int k = N_SERIE; k > 0; --k) {
    const reel al = REEL(1) / (reel)(k * (k + 1));
    e = al * fma_(y, e, bp);
    bp = fma_(al * yp, bp, REEL(1));
    b = fma_(al * y, b, REEL(1));
  }
  return logarithme1p(REEL(0.25) * dx * e / b);
}
KV_HD reel ecart_logJ_grand(reel x, reel xp, reel dx) {
  const reel z = racine(x), zp = racine(xp);
  return dx / (z + zp) - REEL(0.75) * logarithme1p(dx / x) - (serie_logJ(REEL(1) / zp) - serie_logJ(REEL(1) / z));
}
KV_HD reel ecart_logJ(reel x, reel xp, reel dx) {
  const bool baisse = dx < REEL(0);
  const reel u = baisse ? xp : x, w = baisse ? x : xp, d = baisse ? -dx : dx;
  reel r;
  if (w <= z_petit() * z_petit()) r = ecart_logJ_serie(u, w, d);
  else if (u >= z_grand() * z_grand()) r = ecart_logJ_grand(u, w, d);
  else {
    const reel m = z_petit() * z_grand();  // relay point where both formulas are valid
    r = ecart_logJ_serie(u, m, m - u) + ecart_logJ_grand(m, w, w - m);
  }
  return baisse ? -r : r;
}

// ---- Heat bath: exact draw of q of density exp(q.V) with respect to Haar measure ------------------------------
// Write q = (V/|V|) r. The number t = 1 - r_0, in [0, 2], has the density sqrt(t(2-t)) exp(-z t), z = |V|, and the
// direction of (r_1, r_2, r_3) is uniform. We draw t itself: 1 - r_0 keeps its full precision in F32.
//   z >= 1 (Kennedy-Pendleton): t = -(log u0 + cos^2(2 pi u1) log u2)/z follows Gamma(3/2)/z, of density proportional
//          to sqrt(t) exp(-z t); accepted with probability sqrt(1 - t/2), that is u3^2 <= 1 - t/2.
//   z < 1: t uniform on [0, 2]; accepted with probability sqrt(t(2-t)) (by u1) times exp(-z t) (by
//          -log u2 >= z t). This is the same density, with no lower bound on z; z = 0 gives Haar measure.
// A trial succeeds with probability at least 0.3: 1000 failures in a row do not happen (less than 1e-150). This
// cap only prevents an endless loop on a corrupted field; the link then becomes NaN, which the host detects.
enum { ESSAIS_MAX = 1000 };
KV_HD reel champ_negligeable() {  // |V|^2 below which V counts as zero (change of the law: |V| <= 1e-15)
#ifdef KVU3D_F32
  return 1e-30f;
#else
  return 1e-60;
#endif
}
KV_HD Quat quat_invalide() { return quat((reel)NAN, (reel)NAN, (reel)NAN, (reel)NAN); }

KV_HD Quat tirer_bain(const Quat &V, const Tirage &tir) {
  const reel n2 = scalaire(V, V);
  if (!(n2 < REEL(1e30))) return quat_invalide();
  Quat dir = quat(REEL(1), REEL(0), REEL(0), REEL(0));
  reel z = REEL(0), iz = REEL(0), t = REEL(0);
  if (n2 > champ_negligeable()) {
    z = racine(n2);
    iz = REEL(1) / z;
    dir = quat(iz * V.a, iz * V.b, iz * V.c, iz * V.d);
  }
  uint32_t essai = 0;
  bool pris = false;
  if (z >= REEL(1)) {
    while (!pris && essai < ESSAIS_MAX) {
      const Uniformes w = quatre_uniformes(tir, essai++);
      reel c, s;
      cos_sin_tours(w.u[1], c, s);
      t = -iz * fma_(c * c, logarithme(w.u[2]), logarithme(w.u[0]));
      pris = w.u[3] * w.u[3] <= fma_(REEL(-0.5), t, REEL(1));
    }
  } else {
    while (!pris && essai < ESSAIS_MAX) {
      const Uniformes w = quatre_uniformes(tir, essai++);
      t = REEL(2) * w.u[0];
      pris = w.u[1] * w.u[1] <= t * (REEL(2) - t) && -logarithme(w.u[2]) >= z * t;
    }
  }
  if (!pris) return quat_invalide();
  const Mots h = philox(tir.copie, tir.lien, tir.pas, 4u * essai + 2u, tir.g0, tir.g1);
  const reel w0 = uniforme(h.m[0], h.m[2]), w1 = uniforme(h.m[1], h.m[3]);
  reel c, s;
  cos_sin_tours(w1, c, s);
  const reel rho = racine(t * (REEL(2) - t)), st = REEL(2) * racine(w0 * (REEL(1) - w0));
  const Quat r = quat(REEL(1) - t, rho * st * c, rho * st * s, rho * fma_(REEL(-2), w0, REEL(1)));
  return unitaire(produit(dir, r));
}

// ---- Overrelaxation: q -> 2 (q.V) V/|V|^2 - q, which keeps q.V and the measure; the identity if V is zero ------
KV_HD Quat surrelaxer(const Quat &V, const Quat &q) {
  const reel n2 = scalaire(V, V);
  if (!(n2 > champ_negligeable())) return q;
  return unitaire(ajouter(quat(-q.a, -q.b, -q.c, -q.d), REEL(2) * scalaire(q, V) / n2, V));
}

// ===========================================================================================================
// 2. Data seen by the kernels, and bodies of the kernels (one function per kernel, shared by the host and the card)
// ===========================================================================================================
// Storage: the copy is always the fastest index. "Rank" (rang): position of a link in the list ordered by colour.
struct alignas(16) Bras { int32_t a, b, c, cl; };    // v_p = U_a U_b U_c; cl = 2 class + (1 if p is integrated on this link)
struct alignas(16) Plaq { int32_t e[4]; };
struct Tranche { int32_t debut, fin, ligne, vide; };  // elements [debut, fin), sum stored in `ligne`
struct Groupe { int32_t rang, classe, premier, vide; };  // plaquettes of one class integrated on the same link

struct Vue {
  int32_t ncopies, repliques, nclasses, nliens, depart, ntouches;  // depart: 0 cold, 1 hot, 2 mixed
  uint32_t copie0, g0, g1;                 // global number of the first copy of the batch, key
  Quat *U;                                 // [link][copy]
  const int32_t *lien, *bras_debut;        // by rank
  const Bras *bras;
  const reel *K, *dK;                      // K[point][class]; dK[side][point][class] = K' - K
  const double *dK64, *decalage;           // decalage[side][point]: added to the difference before g (--pont)
  const Plaq *plaq;                        // ordered by class, then by category
  const Tranche *brut, *touches;
  const Groupe *groupe;
  const int32_t *seg;                      // seg[4 class + category]: first row of `partiel`
  double *partiel, *partiel_t;             // [row][copy]; [side][block][copy]
  double *cumul, *cumul_pont;              // [half][raw, integrated][class][copy]; [half][side][copy]
  float *serie, *serie_v, *norme;          // [measurement][class][copy]; [measurement][side][copy]; [copy]
};
struct Appel {
  uint32_t pas;
  int32_t c0, c1, y0;                      // copies [c0, c1), first element
  int32_t debut, demi, ligne;              // first rank; half and row of the measurement
};

KV_HD int64_t ind(const Vue &v, int ligne, int copie) { return (int64_t)ligne * v.ncopies + copie; }
KV_HD Quat lire_lien(const Vue &v, int e, int copie) {
  const Quat q = v.U[ind(v, (e < 0 ? -e : e) - 1, copie)];
  const reel s = e < 0 ? REEL(-1) : REEL(1);
  return quat(q.a, s * q.b, s * q.c, s * q.d);
}
KV_HD Quat agrafe(const Vue &v, const Bras &b, int copie) {
  return produit(produit(lire_lien(v, b.a, copie), lire_lien(v, b.b, copie)), lire_lien(v, b.c, copie));
}
KV_HD Quat champ(const Vue &v, int rang, int copie) {
  const reel *K = v.K + (int64_t)(copie / v.repliques) * v.nclasses;
  Quat V = zero();
  const int fin = v.bras_debut[rang + 1];
  for (int k = v.bras_debut[rang]; k < fin; ++k) {
    const Bras b = v.bras[k];
    V = ajouter(V, K[b.cl >> 1], agrafe(v, b, copie));
  }
  return V;
}

// Start. y = link - 1
KV_HD void corps_depart(const Vue &v, const Appel &, int y, int copie) {
  const bool chaud = v.depart == 1 || (v.depart == 2 && copie % v.repliques >= v.repliques / 2);
  Quat q = quat(REEL(1), REEL(0), REEL(0), REEL(0));
  if (chaud) {
    Tirage t;
    t.copie = v.copie0 + (uint32_t)copie; t.lien = (uint32_t)(y + 1); t.pas = 0; t.g0 = v.g0; t.g1 = v.g1;
    q = tirer_bain(zero(), t);
  }
  v.U[ind(v, y, copie)] = q;
}
// Updates. y = rank of the link within its colour
KV_HD void corps_bain(const Vue &v, const Appel &a, int y, int copie) {
  const int rang = a.debut + y, e = v.lien[rang];
  Tirage t;
  t.copie = v.copie0 + (uint32_t)copie; t.lien = (uint32_t)e; t.pas = a.pas; t.g0 = v.g0; t.g1 = v.g1;
  v.U[ind(v, e - 1, copie)] = tirer_bain(champ(v, rang, copie), t);
}
KV_HD void corps_surrelax(const Vue &v, const Appel &a, int y, int copie) {
  const int rang = a.debut + y;
  const int64_t i = ind(v, v.lien[rang] - 1, copie);
  v.U[i] = surrelaxer(champ(v, rang, copie), v.U[i]);
}
// Sum of the P_p of a block of plaquettes. y = block
KV_HD void corps_brut(const Vue &v, const Appel &, int y, int copie) {
  const Tranche b = v.brut[y];
  double s = 0;
  for (int p = b.debut; p < b.fin; ++p) {
    const Plaq q = v.plaq[p];
    const Quat g = produit(lire_lien(v, q.e[0], copie), lire_lien(v, q.e[1], copie));
    const Quat h = produit(lire_lien(v, q.e[2], copie), lire_lien(v, q.e[3], copie));
    s += (double)fma_(g.a, h.a, -fma_(g.b, h.b, fma_(g.c, h.c, g.d * h.d)));
  }
  v.partiel[ind(v, b.ligne, copie)] = s;
}
// Touched links (`touches`: the links integrated exactly). y = block of groups. With W = sum of the v_p of the group:
//   sum of the E[P_p | all links except the touched link] = (W.V) I2(|V|)/(|V| I1(|V|));
// and, once per touched link, log J(|V'|) - log J(|V|) towards the previous point (side 0) and the next one (side 1).
KV_HD void corps_touches(const Vue &v, const Appel &, int y, int copie) {
  const Tranche b = v.touches[y];
  const int64_t point = copie / v.repliques, npoints = v.ncopies / v.repliques;
  const reel *K = v.K + point * v.nclasses, *d0 = v.dK + point * v.nclasses, *d1 = d0 + npoints * v.nclasses;
  double s = 0, s0 = 0, s1 = 0;
  for (int g = b.debut; g < b.fin; ++g) {
    const Groupe gr = v.groupe[g];
    const bool ecarts = v.partiel_t && gr.premier;
    Quat V = zero(), W = zero(), D0 = zero(), D1 = zero();
    const int fin = v.bras_debut[gr.rang + 1];
    for (int k = v.bras_debut[gr.rang]; k < fin; ++k) {
      const Bras br = v.bras[k];
      const Quat w = agrafe(v, br, copie);
      V = ajouter(V, K[br.cl >> 1], w);
      if (br.cl == 2 * gr.classe + 1) W = ajouter(W, REEL(1), w);
      if (ecarts) {
        D0 = ajouter(D0, d0[br.cl >> 1], w);
        D1 = ajouter(D1, d1[br.cl >> 1], w);
      }
    }
    const reel x = scalaire(V, V);
    s += (double)(scalaire(W, V) * rapport_sur_z(racine(x)));
    if (ecarts) {  // |V + D|^2 - |V|^2 = D.(2V + D)
      const Quat V0 = ajouter(V, REEL(1), D0), V1 = ajouter(V, REEL(1), D1);
      s0 += (double)ecart_logJ(x, scalaire(V0, V0), scalaire(D0, ajouter(V0, REEL(1), V)));
      s1 += (double)ecart_logJ(x, scalaire(V1, V1), scalaire(D1, ajouter(V1, REEL(1), V)));
    }
  }
  v.partiel[ind(v, b.ligne, copie)] = s;
  if (v.partiel_t) {
    v.partiel_t[ind(v, y, copie)] = s0;
    v.partiel_t[ind(v, v.ntouches + y, copie)] = s1;
  }
}
KV_HD double somme_lignes(const Vue &v, int s, int copie) {
  double x = 0;
  const int fin = v.seg[s + 1];
  for (int l = v.seg[s]; l < fin; ++l) x += v.partiel[ind(v, l, copie)];
  return x;
}
// Assembles one measurement. y < C: class y. Categories of rows: 0 plaquettes without a touched link, 1 not integrated but
// containing a touched link, 2 integrated (raw value), 3 the same ones, integrated value.
// y = C + side: difference of the marginalised log-weights, where plaquettes without a touched link count as (K' - K) P_p.
KV_HD void corps_sommes(const Vue &v, const Appel &a, int y, int copie) {
  if (y < v.nclasses) {
    const double commun = somme_lignes(v, 4 * y, copie) + somme_lignes(v, 4 * y + 1, copie);
    const double brut = commun + somme_lignes(v, 4 * y + 2, copie), integre = commun + somme_lignes(v, 4 * y + 3, copie);
    v.cumul[ind(v, 2 * a.demi * v.nclasses + y, copie)] += brut;
    v.cumul[ind(v, (2 * a.demi + 1) * v.nclasses + y, copie)] += integre;
    if (v.serie) v.serie[ind(v, a.ligne * v.nclasses + y, copie)] = (float)brut;
    return;
  }
  const int cote = y - v.nclasses;
  const int64_t i = (int64_t)cote * (v.ncopies / v.repliques) + copie / v.repliques;
  const double *d = v.dK64 + i * v.nclasses;
  double x = 0;
  for (int l = 0; l < v.ntouches; ++l) x += v.partiel_t[ind(v, cote * v.ntouches + l, copie)];
  for (int c = 0; c < v.nclasses; ++c) x += d[c] * somme_lignes(v, 4 * c, copie);
  if (v.serie_v) v.serie_v[ind(v, 2 * a.ligne + cote, copie)] = (float)x;
  if (v.cumul_pont) v.cumul_pont[ind(v, 2 * a.demi + cote, copie)] += logistique(x + v.decalage[i]);
}
// Largest deviation | |U|^2 - 1 | of the copy; 1e30 if a link is not a number
KV_HD void corps_norme(const Vue &v, const Appel &, int, int copie) {
  float m = 0;
  for (int l = 0; l < v.nliens; ++l) {
    const Quat q = v.U[ind(v, l, copie)];
    const reel e = scalaire(q, q) - REEL(1);
    const float f = (float)(e < 0 ? -e : e);
    if (!(f < 1e30f)) m = 1e30f;
    else if (f > m) m = f;
  }
  v.norme[copie] = m;
}

// ===========================================================================================================
// 3. Launching the kernels, and memory: the only part that differs between processor and card
// ===========================================================================================================
enum CodeSortie { ERR_CALCUL = 1, ERR_OPTION = 2, ERR_PLAN = 3, ERR_MEMOIRE = 4, ERR_FICHIER = 5, ERR_CARTE = 6 };

__attribute__((format(printf, 2, 3), noreturn)) static void echec(int code, const char *fmt, ...) {
  va_list l;
  va_start(l, fmt);
  fflush(stdout);
  fprintf(stderr, "kvu3d : erreur : ");
  vfprintf(stderr, fmt, l);
  fputc('\n', stderr);
  va_end(l);
  exit(code);
}

#undef LANCER
#if KV_CARTE
#ifndef KV_BLOC
#define KV_BLOC 256        // threads per block: they all work on the same link, in neighbouring copies
#define KV_GRILLE_Y 65535  // hardware limit of the grid
#endif
#undef CARTE_OK
#define CARTE_OK(appel)                                                                                       \
  do {                                                                                                        \
    const cudaError_t e_ = (appel);                                                                           \
    if (e_ != cudaSuccess) echec(ERR_CARTE, "carte, ligne %d : %s", __LINE__, cudaGetErrorString(e_));        \
  } while (0)
#ifndef KVU3D_CARTE_SIMULEE
#define KV_LANCER_NOYAU(noyau, gx, gy, v, a) noyau<<<dim3(gx, gy, 1), dim3(KV_BLOC, 1, 1)>>>(v, a)
#endif
#undef KV_NOYAU
#define KV_NOYAU(nom)                                                                                         \
  __global__ void noyau_##nom(Vue v, Appel a) {                                                               \
    const int copie = a.c0 + (int)(blockIdx.x * blockDim.x + threadIdx.x);                                    \
    if (copie < a.c1) corps_##nom(v, a, a.y0 + (int)blockIdx.y, copie);                                       \
  }
KV_NOYAU(depart)
KV_NOYAU(bain)
KV_NOYAU(surrelax)
KV_NOYAU(brut)
KV_NOYAU(touches)
KV_NOYAU(sommes)
KV_NOYAU(norme)
// One kernel on ny elements x copies [debut_c, fin_c)
#define LANCER(nom, v, appel, ny, debut_c, fin_c)                                                             \
  do {                                                                                                        \
    Appel a_ = (appel);                                                                                       \
    const int ny_ = (ny);                                                                                     \
    a_.c0 = (debut_c);                                                                                        \
    a_.c1 = (fin_c);                                                                                          \
    const int gx_ = (a_.c1 - a_.c0 - 1) / KV_BLOC + 1;                                                        \
    for (a_.y0 = 0; a_.y0 < ny_; a_.y0 += KV_GRILLE_Y) {                                                      \
      const int gy_ = ny_ - a_.y0 < KV_GRILLE_Y ? ny_ - a_.y0 : KV_GRILLE_Y;                                  \
      KV_LANCER_NOYAU(noyau_##nom, gx_, gy_, v, a_);                                                          \
      CARTE_OK(cudaGetLastError());                                                                           \
    }                                                                                                         \
  } while (0)
static void attendre() { CARTE_OK(cudaDeviceSynchronize()); }
#else
#define LANCER(nom, v, appel, ny, debut_c, fin_c)                                                             \
  do {                                                                                                        \
    const int ny_ = (ny), c0_ = (debut_c), c1_ = (fin_c);                                                     \
    for (int y_ = 0; y_ < ny_; ++y_)                                                                          \
      for (int c_ = c0_; c_ < c1_; ++c_) corps_##nom((v), (appel), y_, c_);                                   \
  } while (0)
static void attendre() {}
#endif

// Allocations of the batch, on the card or in main memory
struct Memoire {
  std::vector<void *> blocs;
  template <class T> T *reserver(size_t n) {
    const size_t octets = std::max<size_t>(n, 1) * sizeof(T);
    void *p = nullptr;
#if KV_CARTE
    CARTE_OK(cudaMalloc(&p, octets));
    CARTE_OK(cudaMemset(p, 0, octets));
#else
    p = aligned_alloc(64, (octets + 63) / 64 * 64);
    if (!p) echec(ERR_MEMOIRE, "réservation de %zu octets refusée", octets);
    memset(p, 0, octets);
#endif
    blocs.push_back(p);
    return (T *)p;
  }
  template <class T> T *deposer(const std::vector<T> &x) {
    T *p = reserver<T>(x.size());
    if (!x.empty()) {
#if KV_CARTE
      CARTE_OK(cudaMemcpy(p, x.data(), x.size() * sizeof(T), cudaMemcpyHostToDevice));
#else
      memcpy(p, x.data(), x.size() * sizeof(T));
#endif
    }
    return p;
  }
  template <class T> static std::vector<T> rapporter(const T *depuis, size_t n) {
    std::vector<T> x(n);
#if KV_CARTE
    CARTE_OK(cudaMemcpy(x.data(), depuis, n * sizeof(T), cudaMemcpyDeviceToHost));
#else
    memcpy(x.data(), depuis, n * sizeof(T));
#endif
    return x;
  }
  void liberer() {
    for (void *p : blocs) {
#if KV_CARTE
      CARTE_OK(cudaFree(p));
#else
      free(p);
#endif
    }
    blocs.clear();
  }
};

static double memoire_centrale_libre() {
  double ko = -1;
  if (FILE *f = fopen("/proc/meminfo", "r")) {
    char ligne[256];
    while (fgets(ligne, sizeof ligne, f))
      if (sscanf(ligne, "MemAvailable: %lf", &ko) == 1) break;
    fclose(f);
  }
  return ko < 0 ? 1e18 : ko * 1024;
}
static double memoire_libre() {
#if KV_CARTE
  size_t libre = 0, total = 0;
  CARTE_OK(cudaMemGetInfo(&libre, &total));
  return (double)libre;
#else
  return memoire_centrale_libre();
#endif
}
static std::string nom_machine() {
  char t[512];
#if KV_CARTE
  int num = 0, api = 0;
  cudaDeviceProp d;
  CARTE_OK(cudaGetDevice(&num));
  CARTE_OK(cudaGetDeviceProperties(&d, num));
  CARTE_OK(cudaRuntimeGetVersion(&api));
  snprintf(t, sizeof t, "%s, CUDA %d.%d, %.1f Go", d.name, api / 1000, api / 10 % 100, (double)d.totalGlobalMem / 1e9);
#else
  std::string cpu = "processeur inconnu";
  if (FILE *f = fopen("/proc/cpuinfo", "r")) {
    while (fgets(t, sizeof t, f))
      if (!strncmp(t, "model name", 10)) {
        if (const char *p = strchr(t, ':')) cpu = p + 1;
        break;
      }
    fclose(f);
  }
  while (!cpu.empty() && isspace((unsigned char)cpu.front())) cpu.erase(cpu.begin());
  while (!cpu.empty() && isspace((unsigned char)cpu.back())) cpu.pop_back();
  int fils = 1;
#ifdef _OPENMP
  fils = omp_get_max_threads();
#endif
  snprintf(t, sizeof t, "%s, %d fil(s)", cpu.c_str(), fils);
#endif
  return t;
}

// ===========================================================================================================
// 4. Plan of a measurement: fingerprint, checked reading, colouring, tables
// ===========================================================================================================
static std::string sha256(const std::string &x) {
  static const uint32_t k[64] = {
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01,
      0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
      0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08,
      0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};
  uint32_t h[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
  std::string m = x;
  m += (char)0x80;
  while (m.size() % 64 != 56) m += (char)0;
  for (int i = 7; i >= 0; --i) m += (char)(((uint64_t)x.size() * 8) >> (8 * i));
  auto rot = [](uint32_t a, int n) { return (a >> n) | (a << (32 - n)); };
  for (size_t b = 0; b < m.size(); b += 64) {
    uint32_t w[64];
    for (int i = 0; i < 16; ++i) {
      w[i] = 0;
      for (int j = 0; j < 4; ++j) w[i] = (w[i] << 8) | (unsigned char)m[b + 4 * i + j];
    }
    for (int i = 16; i < 64; ++i)
      w[i] = w[i - 16] + (rot(w[i - 15], 7) ^ rot(w[i - 15], 18) ^ (w[i - 15] >> 3)) + w[i - 7] +
             (rot(w[i - 2], 17) ^ rot(w[i - 2], 19) ^ (w[i - 2] >> 10));
    uint32_t s[8];
    memcpy(s, h, sizeof s);
    for (int i = 0; i < 64; ++i) {
      const uint32_t t1 = s[7] + (rot(s[4], 6) ^ rot(s[4], 11) ^ rot(s[4], 25)) + ((s[4] & s[5]) ^ (~s[4] & s[6])) + k[i] + w[i];
      const uint32_t t2 = (rot(s[0], 2) ^ rot(s[0], 13) ^ rot(s[0], 22)) + ((s[0] & s[1]) ^ (s[0] & s[2]) ^ (s[1] & s[2]));
      for (int j = 7; j > 0; --j) s[j] = s[j - 1];
      s[4] += t1;
      s[0] = t1 + t2;
    }
    for (int i = 0; i < 8; ++i) h[i] += s[i];
  }
  char hex[65];
  for (int i = 0; i < 8; ++i) snprintf(hex + 8 * i, 9, "%08x", h[i]);
  return hex;
}

struct Plan {
  std::string sha;
  int N = 0, M = 0, C = 0, Q = 0;     // links, plaquettes, classes, points
  std::vector<int> e, classe, touche; // e: 4 signed links per plaquette
  std::vector<double> K;              // [point][class]
  std::vector<int> locaux;            // optional section
};

static bool lire_entier(const std::string &s, long long bas, long long haut, long long &x) {
  char *fin = nullptr;
  errno = 0;
  x = strtoll(s.c_str(), &fin, 10);
  return !s.empty() && !errno && fin == s.c_str() + s.size() && x >= bas && x <= haut;
}
static bool lire_nombre(const std::string &s, double &x) {
  char *fin = nullptr;
  x = strtod(s.c_str(), &fin);
  return !s.empty() && fin == s.c_str() + s.size() && std::isfinite(x);
}

static std::string lire_fichier(const std::string &chemin) {
  FILE *f = fopen(chemin.c_str(), "rb");
  if (!f) echec(ERR_FICHIER, "lecture de %s impossible : %s", chemin.c_str(), strerror(errno));
  std::string t;
  char tampon[65536];
  size_t n;
  while ((n = fread(tampon, 1, sizeof tampon, f)) > 0) t.append(tampon, n);
  if (ferror(f)) echec(ERR_FICHIER, "lecture de %s interrompue", chemin.c_str());
  fclose(f);
  return t;
}

struct Lecteur {  // useful lines of a text file (neither empty nor # comments), split into words
  const std::string &chemin, &texte;
  size_t pos = 0;
  int ligne = 0;
  std::vector<std::string> mots;
  Lecteur(const std::string &c, const std::string &t) : chemin(c), texte(t) {}
  bool suivante() {
    while (pos < texte.size()) {
      size_t fin = texte.find('\n', pos);
      if (fin == std::string::npos) fin = texte.size();
      const std::string l = texte.substr(pos, fin - pos);
      pos = fin + 1;
      ++ligne;
      mots.clear();
      auto blanc = [](char c) { return c == ' ' || c == '\t' || c == '\r'; };
      for (size_t i = 0; i < l.size();) {
        while (i < l.size() && blanc(l[i])) ++i;
        size_t j = i;
        while (j < l.size() && !blanc(l[j])) ++j;
        if (j > i) mots.push_back(l.substr(i, j - i));
        i = j;
      }
      if (!mots.empty() && mots[0][0] != '#') return true;
    }
    mots.clear();
    return false;
  }
  __attribute__((format(printf, 2, 3), noreturn)) void refuser(const char *fmt, ...) {
    char t[512];
    va_list l;
    va_start(l, fmt);
    vsnprintf(t, sizeof t, fmt, l);
    va_end(l);
    echec(ERR_PLAN, "%s refusé, ligne %d : %s", chemin.c_str(), ligne, t);
  }
  int entete(const char *mot, long long haut) {
    long long x = 0;
    if (!suivante()) refuser("fin du fichier, « %s N » attendu", mot);
    if (mots.size() != 2 || mots[0] != mot) refuser("« %s N » attendu", mot);
    if (!lire_entier(mots[1], 1, haut, x)) refuser("%s doit être un entier de 1 à %lld", mot, haut);
    return (int)x;
  }
  void titre(const char *mot) {
    if (!suivante() || mots.size() != 1 || mots[0] != mot) refuser("ligne « %s » attendue", mot);
  }
};

static const double COUPLAGE_MAX = 1e6;  // beyond this value, 1 - P is no longer resolved in F32

static Plan lire_plan(const std::string &chemin) {
  const std::string texte = lire_fichier(chemin);
  const long long lignes = (long long)std::count(texte.begin(), texte.end(), '\n') + 1;
  Plan p;
  p.sha = sha256(texte);
  Lecteur l(chemin, texte);
  if (!l.suivante() || l.mots.size() != 2 || l.mots[0] != "kvu3d-plan" || l.mots[1] != "1")
    l.refuser("première ligne « kvu3d-plan 1 » attendue");
  p.N = l.entete("nliens", 1 << 27);
  p.M = l.entete("nplaq", 1 << 27);
  p.C = l.entete("nclasses", 1024);
  p.Q = l.entete("npoints", 1 << 24);
  if ((long long)p.M + p.Q > lignes) l.refuser("%d plaquettes et %d points annoncés, le fichier n'a que %lld lignes", p.M, p.Q, lignes);
  l.titre("plaquettes");
  p.e.reserve(4 * (size_t)p.M);
  for (int i = 0; i < p.M; ++i) {
    if (!l.suivante()) l.refuser("%d plaquettes lues sur %d", i, p.M);
    if (l.mots.size() != 6) l.refuser("plaquette %d : 6 entiers attendus (e0 e1 e2 e3 classe touche), %zu mots lus", i, l.mots.size());
    long long x[6];
    for (int j = 0; j < 4; ++j) {
      if (!lire_entier(l.mots[j], -p.N, p.N, x[j]) || !x[j]) l.refuser("plaquette %d : lien « %s » hors de ±1..±%d", i, l.mots[j].c_str(), p.N);
      for (int k = 0; k < j; ++k)
        if (llabs(x[j]) == llabs(x[k])) l.refuser("plaquette %d : le lien %lld est répété", i, llabs(x[j]));
      p.e.push_back((int)x[j]);
    }
    if (!lire_entier(l.mots[4], 0, p.C - 1, x[4])) l.refuser("plaquette %d : classe « %s » hors de 0..%d", i, l.mots[4].c_str(), p.C - 1);
    if (!lire_entier(l.mots[5], -1, 3, x[5])) l.refuser("plaquette %d : position touchée « %s » hors de -1..3", i, l.mots[5].c_str());
    p.classe.push_back((int)x[4]);
    p.touche.push_back((int)x[5]);
  }
  l.titre("points");
  for (int q = 0; q < p.Q; ++q) {
    if (!l.suivante()) l.refuser("%d points lus sur %d", q, p.Q);
    if ((int)l.mots.size() != p.C) l.refuser("point %d : %d couplages attendus, %zu mots lus", q, p.C, l.mots.size());
    for (const std::string &m : l.mots) {
      double x = 0;
      if (!lire_nombre(m, x) || fabs(x) > COUPLAGE_MAX) l.refuser("point %d : couplage « %s » invalide (nombre fini, |K| <= 1e6)", q, m.c_str());
      p.K.push_back(x);
    }
  }
  if (!l.suivante()) return p;
  long long n = 0;
  if (l.mots[0] != "locaux") l.refuser("texte en trop après les %d points", p.Q);
  if (l.mots.size() != 2 || !lire_entier(l.mots[1], 1, p.N, n)) l.refuser("« locaux n » attendu, n de 1 à %d", p.N);
  std::vector<char> vu(p.N + 1, 0);
  while (l.suivante())
    for (const std::string &m : l.mots) {
      long long x = 0;
      if (!lire_entier(m, 1, p.N, x)) l.refuser("lien local « %s » hors de 1..%d", m.c_str(), p.N);
      if (vu[x]) l.refuser("lien local %lld répété", x);
      vu[x] = 1;
      p.locaux.push_back((int)x);
    }
  if ((long long)p.locaux.size() != n) l.refuser("%lld liens locaux annoncés, %zu lus", n, p.locaux.size());
  return p;
}

// File of --pont: the Q-1 numbers b[q], one per line
static std::vector<double> lire_pont(const std::string &chemin, int n, std::string &sha) {
  const std::string texte = lire_fichier(chemin);
  sha = sha256(texte);
  Lecteur l(chemin, texte);
  std::vector<double> b;
  while (l.suivante()) {
    double x = 0;
    if (l.mots.size() != 1 || !lire_nombre(l.mots[0], x)) l.refuser("un nombre fini par ligne attendu");
    b.push_back(x);
  }
  if ((int)b.size() != n) l.refuser("%d nombres attendus (points moins un), %zu lus", n, b.size());
  return b;
}

enum { PLAQ_PAR_BLOC = 16, GROUPES_PAR_BLOC = 2 };
struct Tables {
  int ncouleurs = 0, nlignes = 0, nlocaux = 0, nbrut_locaux = 0;
  std::vector<int32_t> debut, fin, fin_locale;  // ranks of a colour: [debut, fin); local links: [debut, fin_locale)
  std::vector<int32_t> lien, bras_debut;        // by rank
  std::vector<Bras> bras;
  std::vector<Plaq> plaq;
  std::vector<Tranche> brut, touches;           // the first nbrut_locaux blocks are those that contain local links
  std::vector<Groupe> groupe;
  std::vector<int32_t> seg;
  std::vector<int> compte;                      // plaquettes per class
  int conflit = -1;                             // a plaquette containing two touched links, or -1
  double octets() const {
    return 4. * (double)(lien.size() + bras_debut.size() + seg.size()) + 16. * (double)(bras.size() + plaq.size() + brut.size() + touches.size() + groupe.size());
  }
};

// Deterministic greedy colouring: each link, taken in a given order, receives the smallest colour absent among its
// neighbours. First pass in the order of the numbers, then greedy passes whose order follows the colours already found
// (permuted in a fixed way): the number of colours can then only decrease. Fewer colours, larger kernels.
static std::vector<int> colorier(const Plan &p, const std::vector<int> &deb, const std::vector<int> &pl, int &nc) {
  std::vector<int> ordre(p.N), coul(p.N + 1), meilleur, vu;
  for (int i = 0; i < p.N; ++i) ordre[i] = i + 1;
  nc = INT_MAX;
  uint32_t alea = 1;
  const int passes = 1 + std::min(200, (int)(2000000 / (long long)p.N));
  for (int passe = 0; passe < passes && nc > 4; ++passe) {
    std::fill(coul.begin(), coul.end(), -1);
    vu.assign(64, 0);
    int n = 0;
    for (int e : ordre) {
      for (int i = deb[e]; i < deb[e + 1]; ++i)
        for (int j = 0; j < 4; ++j) {
          const int c = coul[abs(p.e[4 * (size_t)pl[i] + j])];
          if (c >= 0) vu[c] = e;
        }
      int c = 0;
      while (vu[c] == e) ++c;
      coul[e] = c;
      n = std::max(n, c + 1);
      if ((int)vu.size() < n + 2) vu.resize(2 * vu.size(), 0);
    }
    if (n < nc) { nc = n; meilleur = coul; }
    std::vector<int> perm(n), cases(n + 1, 0);
    for (int i = 0; i < n; ++i) perm[i] = n - 1 - i;
    if (passe % 2)
      for (int i = n - 1; i > 0; --i) { alea = alea * 1664525u + 1013904223u; std::swap(perm[i], perm[(alea >> 8) % (uint32_t)(i + 1)]); }
    for (int e = 1; e <= p.N; ++e) ++cases[perm[coul[e]] + 1];
    for (int i = 0; i < n; ++i) cases[i + 1] += cases[i];
    for (int e = 1; e <= p.N; ++e) ordre[cases[perm[coul[e]]]++] = e;
  }
  // Independent check of hypothesis 2 of the proof at the top of this file
  for (int i = 0; i < p.M; ++i)
    for (int j = 0; j < 4; ++j)
      for (int k = 0; k < j; ++k)
        if (meilleur[abs(p.e[4 * (size_t)i + j])] == meilleur[abs(p.e[4 * (size_t)i + k])]) echec(ERR_CALCUL, "coloriage incorrect, plaquette %d", i);
  return meilleur;
}

static Tables faire_tables(const Plan &p) {
  Tables t;
  const int N = p.N, M = p.M, C = p.C;
  auto lien = [&](int plaquette, int j) { return p.e[4 * (size_t)plaquette + j]; };
  std::vector<int> deb(N + 2, 0), pl(4 * (size_t)M);  // plaquettes of each link
  for (int x : p.e) ++deb[abs(x) + 1];
  for (int e = 1; e <= N + 1; ++e) deb[e] += deb[e - 1];
  {
    std::vector<int> pos(deb.begin(), deb.end());
    for (size_t i = 0; i < p.e.size(); ++i) pl[pos[abs(p.e[i])]++] = (int)(i / 4);
  }
  // Local links: the list of the plan, otherwise all links of the classes whose coupling varies from point to point
  std::vector<char> local(N + 1, 0);
  for (int e : p.locaux) local[e] = 1;
  if (p.locaux.empty()) {
    std::vector<char> varie(C, 0);
    for (int q = 1; q < p.Q; ++q)
      for (int c = 0; c < C; ++c) varie[c] |= p.K[(size_t)q * C + c] != p.K[c];
    for (int i = 0; i < M; ++i)
      if (varie[p.classe[i]])
        for (int j = 0; j < 4; ++j) local[abs(lien(i, j))] = 1;
  }
  // Ranks: in each colour, the local links come first. A local step therefore runs over the beginning of each colour.
  const std::vector<int> coul = colorier(p, deb, pl, t.ncouleurs);
  for (int c = 0; c < t.ncouleurs; ++c) {
    t.debut.push_back((int)t.lien.size());
    for (int passe = 1; passe >= 0; --passe) {
      for (int e = 1; e <= N; ++e)
        if (coul[e] == c && local[e] == passe) t.lien.push_back(e);
      (passe ? t.fin_locale : t.fin).push_back((int)t.lien.size());
    }
    t.nlocaux += t.fin_locale[c] - t.debut[c];
  }
  // Arms: P_p = q.v_p. If q enters as q, v_p = conj(U_(i+1) U_(i+2) U_(i+3)); if it enters as its inverse, v_p is this product.
  std::vector<char> est_t(N + 1, 0);
  std::vector<std::vector<int>> classes_t(N + 1);
  for (int i = 0; i < M; ++i)
    if (p.touche[i] >= 0) {
      const int e = abs(lien(i, p.touche[i]));
      est_t[e] = 1;
      classes_t[e].push_back(p.classe[i]);
    }
  for (int r = 0; r < N; ++r) {
    const int e = t.lien[r];
    t.bras_debut.push_back((int)t.bras.size());
    for (int i = deb[e]; i < deb[e + 1]; ++i) {
      const int q = pl[i];
      int j = 0;
      while (abs(lien(q, j)) != e) ++j;
      const int a = lien(q, (j + 1) & 3), b = lien(q, (j + 2) & 3), c = lien(q, (j + 3) & 3);
      Bras br;
      if (lien(q, j) > 0) { br.a = -c; br.b = -b; br.c = -a; }
      else { br.a = a; br.b = b; br.c = c; }
      br.cl = 2 * p.classe[q] + (p.touche[q] == j);
      t.bras.push_back(br);
    }
  }
  t.bras_debut.push_back((int)t.bras.size());
  // Plaquettes by class, category (see corps_sommes) and presence of a local link; groups (touched link, class)
  std::vector<std::vector<int>> cases(6 * (size_t)C);
  std::vector<std::vector<Groupe>> groupes(C);
  t.compte.assign(C, 0);
  for (int i = 0; i < M; ++i) {
    int nt = 0, nl = 0;
    for (int j = 0; j < 4; ++j) { nt += est_t[abs(lien(i, j))]; nl += local[abs(lien(i, j))]; }
    if (nt > 1 && t.conflit < 0) t.conflit = i;
    const int categorie = p.touche[i] >= 0 ? 2 : nt ? 1 : 0;
    cases[2 * (3 * (size_t)p.classe[i] + categorie) + (nl == 0)].push_back(i);
    ++t.compte[p.classe[i]];
  }
  for (int r = 0; r < N; ++r) {
    std::vector<int> &c = classes_t[t.lien[r]];
    std::sort(c.begin(), c.end());
    c.erase(std::unique(c.begin(), c.end()), c.end());
    for (size_t i = 0; i < c.size(); ++i) {
      Groupe g;
      g.rang = r; g.classe = c[i]; g.premier = i == 0; g.vide = 0;
      groupes[c[i]].push_back(g);
    }
  }
  auto decouper = [&t](std::vector<Tranche> &v, size_t debut, size_t fin, int taille) {
    for (size_t i = debut; i < fin; i += taille) {
      Tranche b;
      b.debut = (int)i; b.fin = (int)std::min(fin, i + taille); b.ligne = t.nlignes++; b.vide = 0;
      v.push_back(b);
    }
  };
  std::vector<Tranche> autres;
  for (int c = 0; c < C; ++c) {
    for (int k = 0; k < 6; ++k) {
      if (k % 2 == 0) t.seg.push_back(t.nlignes);
      const size_t d = t.plaq.size();
      for (int i : cases[6 * (size_t)c + k]) { Plaq q; memcpy(q.e, &p.e[4 * (size_t)i], sizeof q.e); t.plaq.push_back(q); }
      decouper(k % 2 ? autres : t.brut, d, t.plaq.size(), PLAQ_PAR_BLOC);
    }
    t.seg.push_back(t.nlignes);
    const size_t d = t.groupe.size();
    t.groupe.insert(t.groupe.end(), groupes[c].begin(), groupes[c].end());
    decouper(t.touches, d, t.groupe.size(), GROUPES_PAR_BLOC);
  }
  t.seg.push_back(t.nlignes);
  t.nbrut_locaux = (int)t.brut.size();
  t.brut.insert(t.brut.end(), autres.begin(), autres.end());
  return t;
}

// ===========================================================================================================
// 5. Options
// ===========================================================================================================
struct Options {
  std::string plan, sortie, pont, ligne;
  long long repliques = -1, therm = -1, pas = -1, mesure = -1, nor = -1, lot = 0, locaux = 0;
  uint64_t graine = 0;
  int depart = -1;
  bool series = false, voisins = false, bench = false;
  bool ecarts() const { return voisins || !pont.empty(); }
};
static const char *const USAGE =
    "kvu3d --plan f --sortie f --repliques R --therm T --pas S --mesure m --nor k --graine s\n"
    "      --depart froid|chaud|mixte [--series] [--voisins] [--pont fichier] [--locaux k] [--lot Q'] [--bench]\n"
    "R pair, S multiple de m, M = S/m mesures, pair. Avec --bench, --sortie est facultatif et seules les vitesses\n"
    "sont écrites. Le format des fichiers est décrit dans LISEZMOI.md et SPEC.md.\n";

static Options lire_options(int argc, char **argv) {
  Options o;
  std::vector<std::string> vues;
  std::string graine, depart;
  for (int i = 0; i < argc; ++i) o.ligne += (i ? " " : "") + std::string(argv[i]);
  for (char &c : o.ligne) if ((unsigned char)c < 32) c = '?';
  const long long pas_max = 4294967295LL;
  struct { const char *nom; long long *x, bas, haut; } entiers[] = {
      {"--repliques", &o.repliques, 2, INT_MAX}, {"--therm", &o.therm, 0, pas_max},  {"--pas", &o.pas, 1, pas_max},
      {"--mesure", &o.mesure, 1, pas_max},       {"--nor", &o.nor, 0, 1000000},      {"--lot", &o.lot, 1, INT_MAX},
      {"--locaux", &o.locaux, 0, pas_max}};
  struct { const char *nom; std::string *x; } textes[] = {
      {"--plan", &o.plan}, {"--sortie", &o.sortie}, {"--pont", &o.pont}, {"--graine", &graine}, {"--depart", &depart}};
  struct { const char *nom; bool *x; } drapeaux[] = {{"--series", &o.series}, {"--voisins", &o.voisins}, {"--bench", &o.bench}};
  for (int i = 1; i < argc; ++i) {
    const std::string a = argv[i];
    if (a == "--aide" || a == "--help" || a == "-h") { printf("kvu3d %s (%s)\n%s", VERSION, KV_PRECISION, USAGE); exit(0); }
    if (std::find(vues.begin(), vues.end(), a) != vues.end()) echec(ERR_OPTION, "option %s donnée deux fois", a.c_str());
    vues.push_back(a);
    bool connue = false, seule = false;
    for (auto &x : drapeaux) if (a == x.nom) { *x.x = true; connue = seule = true; }
    if (seule) continue;
    const char *val = i + 1 < argc ? argv[i + 1] : nullptr;
    for (auto &x : textes) if (a == x.nom) {
      connue = true;
      if (!val || !*val) echec(ERR_OPTION, "l'option %s attend une valeur", x.nom);
      *x.x = val;
    }
    for (auto &x : entiers) if (a == x.nom) {
      connue = true;
      if (!val || !lire_entier(val, x.bas, x.haut, *x.x))
        echec(ERR_OPTION, "%s : entier de %lld à %lld attendu, « %s » reçu", x.nom, x.bas, x.haut, val ? val : "");
    }
    if (!connue) echec(ERR_OPTION, "option inconnue : %s\n%s", a.c_str(), USAGE);
    ++i;
  }
  for (auto &x : textes)
    if (x.x->empty() && x.x != &o.pont && !(x.x == &o.sortie && o.bench)) echec(ERR_OPTION, "%s manque\n%s", x.nom, USAGE);
  for (auto &x : entiers)
    if (*x.x < 0) echec(ERR_OPTION, "%s manque\n%s", x.nom, USAGE);
  char *fin = nullptr;
  errno = 0;
  o.graine = strtoull(graine.c_str(), &fin, 10);
  if (errno || *fin || !isdigit((unsigned char)graine[0])) echec(ERR_OPTION, "--graine : entier de 0 à 2^64-1 attendu, « %s » reçu", graine.c_str());
  o.depart = depart == "froid" ? 0 : depart == "chaud" ? 1 : depart == "mixte" ? 2 : -1;
  if (o.depart < 0) echec(ERR_OPTION, "--depart : froid, chaud ou mixte attendu, « %s » reçu", depart.c_str());
  if (o.repliques % 2) echec(ERR_OPTION, "--repliques doit être pair");
  if (o.pas % o.mesure) echec(ERR_OPTION, "--pas (%lld) doit être un multiple de --mesure (%lld)", o.pas, o.mesure);
  if (o.pas / o.mesure % 2) echec(ERR_OPTION, "le nombre de mesures S/m = %lld doit être pair", o.pas / o.mesure);
  if (o.pas / o.mesure > INT_MAX) echec(ERR_OPTION, "trop de mesures : %lld", o.pas / o.mesure);
  if (o.therm + o.pas > pas_max) echec(ERR_OPTION, "trop de pas : le compteur aléatoire en admet 2^32 - 1");
  return o;
}

// ===========================================================================================================
// 6. The walk: one step, a sequence of steps, size of the packets
// ===========================================================================================================
struct Marche {
  const Tables *t = nullptr;
  bool bain = true;
  int nor = 0;
  long long locaux = 0;                                 // local steps after each full step
  long long mesure = 0, therm = 0, nmesures = 0;        // one measurement every `mesure` steps after `therm`; 0: none
  long long fenetre0 = 0;                               // first measurement kept in the series
};

// Steps are numbered 1, 2, 3... without a break between thermalisation and production: 1 + j (k+1) is full, the others
// are local. There are therefore ceil(P/(k+1)) full steps among the first P.
static void un_pas(const Vue &v, const Marche &m, long long pas, int c0, int c1) {
  const Tables &t = *m.t;
  const long long complet = pas - (pas - 1) % (m.locaux + 1);  // last full step, this one included
  const std::vector<int32_t> &fin = pas == complet ? t.fin : t.fin_locale;
  Appel a;
  a.pas = (uint32_t)pas;
  a.c0 = a.c1 = a.y0 = a.debut = a.demi = a.ligne = 0;
  if (m.bain)
    for (int k = 0; k < t.ncouleurs; ++k) { a.debut = t.debut[k]; LANCER(bain, v, a, fin[k] - t.debut[k], c0, c1); }
  for (int r = 0; r < m.nor; ++r)
    for (int k = 0; k < t.ncouleurs; ++k) { a.debut = t.debut[k]; LANCER(surrelax, v, a, fin[k] - t.debut[k], c0, c1); }
  if (!m.mesure || pas <= m.therm || (pas - m.therm) % m.mesure) return;
  const long long i = (pas - m.therm) / m.mesure - 1;
  a.demi = i >= m.nmesures / 2;
  a.ligne = (int32_t)(i - m.fenetre0);
  // A local step changes only the plaquettes containing a local link: if there was no full step since the
  // previous measurement, the partial sums of the other blocks, left in place, are still exact.
  const bool tout = i == 0 || pas - m.mesure < complet;
  LANCER(brut, v, a, tout ? (int)t.brut.size() : t.nbrut_locaux, c0, c1);
  LANCER(touches, v, a, v.ntouches, c0, c1);
  LANCER(sommes, v, a, v.nclasses + (v.partiel_t ? 2 : 0), c0, c1);
}

// Steps pas0+1 .. pas0+n. The copies are independent: they advance in packets, each packet for the whole duration, so
// that its links stay in cache memory. On a processor, the threads share the packets.
static void executer(const Vue &v, const Marche &m, long long pas0, long long n, int paquet) {
  const int paquets = (v.ncopies - 1) / paquet + 1;
#if !KV_CARTE
#pragma omp parallel for schedule(dynamic, 1)
#endif
  for (int q = 0; q < paquets; ++q) {
    const int c0 = q * paquet, c1 = v.ncopies - c0 > paquet ? c0 + paquet : v.ncopies;
    for (long long s = 1; s <= n; ++s) un_pas(v, m, pas0 + s, c0, c1);
  }
  attendre();
}
static void sur_toutes_les_copies(const Vue &v, bool depart) {
  Appel a;
  a.pas = 0;
  a.c0 = a.c1 = a.y0 = a.debut = a.demi = a.ligne = 0;
  if (depart) LANCER(depart, v, a, v.nliens, 0, v.ncopies);
  else LANCER(norme, v, a, 1, 0, v.ncopies);
  attendre();
}
static double maintenant() {
  return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Size of the packets: it changes only the speed, never a bit of the result. Processor: 16 copies. Card: a large
// packet keeps the threads busier, a small one keeps its links in cache memory; the first thermalisation steps try several
// sizes and the fastest is kept. The environment variable KVU3D_PAQUET imposes a size.
static std::vector<int> tailles_de_paquet(int ncopies) {
  std::vector<int> t;
  const char *s = getenv("KVU3D_PAQUET");
  long long x = 16;
  if (s && *s && !lire_entier(s, 1, INT_MAX, x)) echec(ERR_OPTION, "KVU3D_PAQUET : entier positif attendu, « %s » lu", s);
#if KV_CARTE
  if (!s || !*s)
    for (x = 2 * KV_BLOC; x < ncopies; x *= 2) t.push_back((int)x);
#endif
  t.push_back((int)std::min<long long>(x, ncopies));
  return t;
}
static int regler_paquet(const Vue &v, const Marche &m, long long therm, long long &pas) {
  const std::vector<int> t = tailles_de_paquet(v.ncopies);
  const size_t nt = t.size();
  const long long n = (m.locaux + 16) / (m.locaux + 1) * (m.locaux + 1);  // whole patterns, at least 16 steps
  int choix = t[std::min<size_t>(nt - 1, 2)];
  if (nt == 1 || pas + (2 * (long long)nt + 1) * n > therm) return choix;
  executer(v, m, pas, n, choix);  // first pass, not timed: loading of the kernels, rise of the clock frequency
  pas += n;
  std::vector<double> duree(nt, 1e300);
  for (size_t i = 0; i < 2 * nt; ++i) {  // there and back
    const size_t j = std::min(i, 2 * nt - 1 - i);
    const double d = maintenant();
    executer(v, m, pas, n, t[j]);
    pas += n;
    duree[j] = std::min(duree[j], maintenant() - d);
  }
  return t[(size_t)(std::min_element(duree.begin(), duree.end()) - duree.begin())];
}

// ===========================================================================================================
// 7. Batches, memory, files
// ===========================================================================================================
struct Besoin { double liens, sommes, par_copie, tables, serie; };  // bytes; serie: per copy and per measurement kept
static Besoin besoin(const Plan &p, const Tables &t, const Options &o) {
  Besoin b;
  b.liens = (double)p.N * sizeof(Quat);
  b.sommes = 8. * t.nlignes + 32. * p.C + 4 + (o.ecarts() ? 16. * (double)t.touches.size() : 0) + (o.pont.empty() ? 0 : 32);
  b.par_copie = b.liens + b.sommes;
  b.tables = t.octets() + 1e6;
  b.serie = (o.series ? 4. * p.C : 0) + (o.voisins ? 8. : 0);
  return b;
}

// File filled piece by piece, written under a temporary name and renamed at the end
struct Fichier {
  std::string nom;
  int fd = -1;
  std::string provisoire() const { return nom + ".partiel"; }
  void ouvrir(const std::string &n) {
    nom = n;
    struct stat s;
    if (stat(nom.c_str(), &s) == 0) echec(ERR_FICHIER, "%s existe déjà : l'effacer ou choisir un autre nom", nom.c_str());
    fd = open(provisoire().c_str(), O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) echec(ERR_FICHIER, "écriture de %s impossible : %s", provisoire().c_str(), strerror(errno));
  }
  void ecrire(const void *x, size_t n, int64_t place) {
    const char *c = (const char *)x;
    while (n) {
      const ssize_t k = pwrite(fd, c, n, place);
      if (k < 0 && errno == EINTR) continue;
      if (k <= 0) echec(ERR_FICHIER, "écriture de %s : %s", provisoire().c_str(), strerror(errno));
      c += k; n -= (size_t)k; place += k;
    }
  }
  void clore() {
    if (fsync(fd) || close(fd) || rename(provisoire().c_str(), nom.c_str())) echec(ERR_FICHIER, "clôture de %s : %s", nom.c_str(), strerror(errno));
    fd = -1;
  }
};

struct Lot { Vue v; Memoire mem; };
// Prepares the points q0 .. q0+n-1. nligne: number of measurements kept at a time for the series
static void preparer(Lot &lot, const Plan &p, const Tables &t, const Options &o, const std::vector<double> &pont, int q0, int n, long long nligne) {
  Vue &v = lot.v;
  Memoire &mem = lot.mem;
  v.repliques = (int)o.repliques;
  v.ncopies = (int)(n * o.repliques);
  v.nclasses = p.C; v.nliens = p.N; v.depart = o.depart; v.ntouches = (int)t.touches.size();
  v.copie0 = (uint32_t)(q0 * o.repliques);
  v.g0 = (uint32_t)o.graine; v.g1 = (uint32_t)(o.graine >> 32);
  const size_t nc = (size_t)v.ncopies, C = (size_t)p.C;
  std::vector<reel> K, dK;
  std::vector<double> dK64, decalage;
  for (int cote = 0; cote < 2; ++cote)
    for (int q = q0; q < q0 + n; ++q) {
      const int w = q + 2 * cote - 1;  // neighbouring point
      const bool existe = w >= 0 && w < p.Q;
      for (size_t c = 0; c < C; ++c) {
        if (!cote) K.push_back((reel)p.K[q * C + c]);
        dK64.push_back(existe ? p.K[w * C + c] - p.K[q * C + c] : 0.);
        dK.push_back((reel)dK64.back());
      }
      decalage.push_back(pont.empty() || !existe ? -std::numeric_limits<double>::infinity() : cote ? -pont[q] : pont[q - 1]);
    }
  v.U = mem.reserver<Quat>((size_t)p.N * nc);
  v.lien = mem.deposer(t.lien);
  v.bras_debut = mem.deposer(t.bras_debut);
  v.bras = mem.deposer(t.bras);
  v.K = mem.deposer(K);
  v.dK = mem.deposer(dK);
  v.dK64 = mem.deposer(dK64);
  v.decalage = mem.deposer(decalage);
  v.plaq = mem.deposer(t.plaq);
  v.brut = mem.deposer(t.brut);
  v.touches = mem.deposer(t.touches);
  v.groupe = mem.deposer(t.groupe);
  v.seg = mem.deposer(t.seg);
  v.partiel = mem.reserver<double>((size_t)t.nlignes * nc);
  v.partiel_t = o.ecarts() ? mem.reserver<double>(2 * t.touches.size() * nc) : nullptr;
  v.cumul = mem.reserver<double>(4 * C * nc);
  v.cumul_pont = o.pont.empty() ? nullptr : mem.reserver<double>(4 * nc);
  v.serie = o.series ? mem.reserver<float>((size_t)nligne * C * nc) : nullptr;
  v.serie_v = o.voisins ? mem.reserver<float>((size_t)nligne * 2 * nc) : nullptr;
  v.norme = mem.reserver<float>(nc);
}

// Series: the card stores [measurement][column][copy], the file [point][replica][measurement][column]
static void verser_serie(Fichier &f, const float *carte, int colonnes, long long m0, long long nm, long long M, const Vue &v) {
  const size_t nc = (size_t)v.ncopies, bloc = (size_t)nm * colonnes;
  const std::vector<float> x = Memoire::rapporter(carte, bloc * nc);
  std::vector<float> y(bloc * nc);
  for (size_t j = 0; j < bloc; ++j) for (size_t c = 0; c < nc; ++c) y[c * bloc + j] = x[j * nc + c];
  if (nm == M) f.ecrire(y.data(), y.size() * 4, (int64_t)v.copie0 * M * colonnes * 4);
  else for (size_t c = 0; c < nc; ++c) f.ecrire(&y[c * bloc], bloc * 4, (((int64_t)v.copie0 + (int64_t)c) * M + m0) * colonnes * 4);
}

// ===========================================================================================================
// 8. Statistics and text file
// ===========================================================================================================
struct Estimation { std::vector<double> moyenne, cov; };  // cov: covariance of the mean, n x n
// Mean and covariance of the mean from the rows x[r] (n numbers), r0 <= r < r1. The replicas are independent,
// so the autocorrelation inside each of them is included. Fewer than two replicas: NaN.
static Estimation estimer(const std::vector<double> &x, int n, long long r0, long long r1) {
  Estimation e;
  const long long R = r1 - r0;
  e.moyenne.assign(n, R ? 0. : (double)NAN);
  e.cov.assign((size_t)n * n, R > 1 ? 0. : (double)NAN);
  for (long long r = r0; r < r1; ++r) for (int i = 0; i < n; ++i) e.moyenne[i] += x[(size_t)r * n + i];
  for (int i = 0; i < n && R; ++i) e.moyenne[i] /= (double)R;
  if (R < 2) return e;
  std::vector<double> d(n);
  for (long long r = r0; r < r1; ++r) {
    for (int i = 0; i < n; ++i) d[i] = x[(size_t)r * n + i] - e.moyenne[i];
    for (int i = 0; i < n; ++i) for (int j = 0; j <= i; ++j) e.cov[(size_t)i * n + j] += d[i] * d[j];
  }
  for (int i = 0; i < n; ++i) for (int j = 0; j <= i; ++j) e.cov[(size_t)j * n + i] = e.cov[(size_t)i * n + j] /= (double)R * (double)(R - 1);
  return e;
}
static void ligne_nombres(FILE *f, const std::string &nom, const double *x, int n) {
  fputs(nom.c_str(), f);
  for (int i = 0; i < n; ++i) fprintf(f, "%s%.17g", i || !nom.empty() ? " " : "", x[i]);
  fputc('\n', f);
}
static void bloc_estimation(FILE *f, const std::string &prefixe, const Estimation &e, int C) {
  std::vector<double> err(2 * (size_t)C);
  for (int i = 0; i < 2 * C; ++i) err[i] = sqrt(e.cov[(size_t)i * 2 * C + i]);
  ligne_nombres(f, prefixe + "brut", &e.moyenne[0], C);
  ligne_nombres(f, prefixe + "integre", &e.moyenne[C], C);
  ligne_nombres(f, prefixe + "err_brut", &err[0], C);
  ligne_nombres(f, prefixe + "err_integre", &err[C], C);
}
static void ecrire_points(FILE *f, const Plan &p, const Options &o, const std::vector<double> &repl) {
  const long long R = o.repliques;
  const int C = p.C, n = 2 * C;
  std::vector<double> x((size_t)R * n), h[2];
  h[0] = h[1] = x;
  for (int q = 0; q < p.Q; ++q) {
    for (long long r = 0; r < R; ++r)
      for (int i = 0; i < n; ++i) {
        const double *z = &repl[((size_t)q * R + r) * 2 * n];
        h[0][(size_t)r * n + i] = z[i];
        h[1][(size_t)r * n + i] = z[n + i];
        x[(size_t)r * n + i] = 0.5 * (z[i] + z[n + i]);
      }
    fprintf(f, "point %d\n", q);
    ligne_nombres(f, "couplages", &p.K[(size_t)q * C], C);
    const Estimation e = estimer(x, n, 0, R);
    bloc_estimation(f, "", e, C);
    fprintf(f, "covariance\n");
    for (int i = 0; i < n; ++i) ligne_nombres(f, "", &e.cov[(size_t)i * n], n);
    bloc_estimation(f, "moitie0_", estimer(h[0], n, 0, R), C);
    bloc_estimation(f, "moitie1_", estimer(h[1], n, 0, R), C);
    const long long nf = o.depart == 0 ? R : o.depart == 1 ? 0 : R / 2;  // cold replicas, stored first
    bloc_estimation(f, "froid_", estimer(x, n, 0, nf), C);
    bloc_estimation(f, "chaud_", estimer(x, n, nf, R), C);
  }
}

// ===========================================================================================================
// 9. Main sequence
// ===========================================================================================================
// Measurement of the speeds, for each packet size: heat bath alone and overrelaxation alone on all links, then the
// requested walk (overrelaxations, local steps) without and with the measurements. Unit: one update of one link of one copy.
static void bancs(const Plan &p, const Tables &t, const Options &o, const std::vector<double> &pont, int lot, long long fenetre) {
  Lot l;
  preparer(l, p, t, o, pont, 0, lot, fenetre);
  sur_toutes_les_copies(l.v, true);
  FILE *f = o.sortie.empty() ? nullptr : fopen(o.sortie.c_str(), "w");
  if (!o.sortie.empty() && !f) echec(ERR_FICHIER, "écriture de %s impossible : %s", o.sortie.c_str(), strerror(errno));
  std::string texte;
  char tampon[1024];
  auto dire = [&]() { texte += tampon; fputs(tampon, stdout); fflush(stdout); };
  snprintf(tampon, sizeof tampon, "bench machine = %s, %s ; %d liens dont %d locaux, %d couleurs, %d points x %lld répliques = %d copies, %.1f Mo de liens\n",
           nom_machine().c_str(), KV_PRECISION, p.N, t.nlocaux, t.ncouleurs, lot, o.repliques, l.v.ncopies, (double)p.N * l.v.ncopies * sizeof(Quat) / 1e6);
  dire();
  Marche complete;
  complete.t = &t; complete.nor = (int)o.nor; complete.locaux = o.locaux;
  const std::vector<int> tailles = tailles_de_paquet(l.v.ncopies);
  long long pas = 0;
  executer(l.v, complete, pas, o.therm, tailles[0]);
  pas += o.therm;
  for (int paquet : tailles) {
    double vitesse[4];
    for (int essai = 0; essai < 4; ++essai) {
      Marche m = complete;
      if (essai < 2) { m.bain = essai == 0; m.nor = essai; m.locaux = 0; }
      if (essai == 3) { m.mesure = o.mesure; m.nmesures = o.pas / o.mesure; }
      pas = (pas + m.locaux) / (m.locaux + 1) * (m.locaux + 1);  // the first step is full
      m.therm = pas;
      const long long complets = (o.pas + m.locaux) / (m.locaux + 1);
      const double maj = ((double)p.N * (double)complets + (double)t.nlocaux * (double)(o.pas - complets)) * l.v.ncopies * (m.nor + m.bain);
      const double d = maintenant();
      if (essai < 3) executer(l.v, m, pas, o.pas, paquet);
      else
        for (long long m0 = 0; m0 < m.nmesures; m0 += fenetre) {
          m.fenetre0 = m0;
          executer(l.v, m, pas + m0 * o.mesure, std::min(fenetre, m.nmesures - m0) * o.mesure, paquet);
        }
      vitesse[essai] = maj / (maintenant() - d);
      pas += o.pas;
    }
    snprintf(tampon, sizeof tampon, "bench paquet %d : bain %.4g, surrelaxation %.4g, marche sans mesure %.4g, marche avec mesures %.4g mises à jour de liens par seconde\n",
             paquet, vitesse[0], vitesse[1], vitesse[2], vitesse[3]);
    dire();
  }
  if (f && (fputs(texte.c_str(), f) < 0 || fclose(f))) echec(ERR_FICHIER, "écriture de %s", o.sortie.c_str());
  l.mem.liberer();
}

static int derouler(const Options &o) {
  const double t0 = maintenant();
  const Plan p = lire_plan(o.plan);
  const Tables t = faire_tables(p);
  const long long R = o.repliques, M = o.pas / o.mesure;
  std::string sha_pont;
  std::vector<double> pont;
  if (!o.pont.empty()) pont = lire_pont(o.pont, p.Q - 1, sha_pont);
  if (o.ecarts() && t.conflit >= 0) echec(ERR_OPTION, "--voisins et --pont refusés : la plaquette %d contient deux liens touchés", t.conflit);
  if (o.locaux && !t.nlocaux) echec(ERR_OPTION, "--locaux refusé : aucun couplage ne varie d'un point à l'autre et le plan n'a pas de section « locaux »");
  if ((double)p.Q * (double)R > 4294967295.) echec(ERR_OPTION, "points x répliques = %.4g dépasse 2^32 - 1 copies", (double)p.Q * (double)R);
  const long long pas_total = o.therm + o.pas, complets = (pas_total + o.locaux) / (o.locaux + 1);
  const double maj_approchees = (double)p.Q * (double)R * (double)(1 + o.nor) * ((double)p.N * (double)complets + (double)t.nlocaux * (double)(pas_total - complets));
  if (maj_approchees > 9e18) echec(ERR_OPTION, "calcul démesuré : %.3g mises à jour de liens", maj_approchees);
  const long long maj = p.Q * R * (1 + o.nor) * (p.N * complets + t.nlocaux * (pas_total - complets));

  // Memory: announced before any allocation
  const Besoin b = besoin(p, t, o);
  const double libre = memoire_libre(), utile = 0.9 * libre - b.tables;
  const double budget = b.serie > 0 ? std::min(0.25 * std::max(utile, 0.), KV_CARTE ? 1e9 : 6.4e7) : 0;
  const double tient = std::min(std::floor((utile - budget) / (b.par_copie * (double)R + b.serie * (double)R)), std::floor((double)INT_MAX / (double)R));
  const int lot = (int)std::min<double>(o.lot ? (double)o.lot : std::max(tient, 1.), p.Q);
  long long fenetre = M;
  if (b.serie > 0) fenetre = std::min(M, std::max(1LL, (long long)(budget / (b.serie * (double)R * lot))));
  fenetre = std::min<long long>(fenetre, INT_MAX / (2 * std::max(p.C, 2)));
  const double total = lot * (double)R * (b.par_copie + b.serie * (double)fenetre) + b.tables;
  fprintf(stderr, "kvu3d %s %s : %d liens dont %d locaux, %d plaquettes, %d couleurs, %d classe(s), %d point(s), %lld répliques\n", VERSION, KV_PRECISION, p.N, t.nlocaux, p.M, t.ncouleurs, p.C, p.Q, R);
  fprintf(stderr, "mémoire : %.1f Ko par copie (liens %.1f, sommes %.1f) ; %.1f Mo par point ; libre %.1f Mo\n", b.par_copie / 1e3, b.liens / 1e3, b.sommes / 1e3, b.par_copie * (double)R / 1e6, libre / 1e6);
  fprintf(stderr, "lots : %d de %d point(s), %.1f Mo demandés, dont %.1f Mo de liens\n", (p.Q + lot - 1) / lot, lot, total / 1e6, b.liens * (double)R * lot / 1e6);
  if (tient < 1) echec(ERR_MEMOIRE, "un seul point ne tient pas dans la mémoire libre : réduire --repliques");
  if (lot > tient) echec(ERR_MEMOIRE, "ce lot ne tient pas dans la mémoire libre : --lot %.0f au plus", tient);
  if (o.bench) { bancs(p, t, o, pont, lot, fenetre); return 0; }

  // Files: opened, and their size announced, before the computation
  const int n = 2 * p.C;
  const double copies = (double)p.Q * (double)R;
  const double tr = copies * 8 * 2 * n, tp = pont.empty() && o.pont.empty() ? 0 : copies * 32, ts = o.series ? copies * (double)M * 4 * p.C : 0, tv = o.voisins ? copies * (double)M * 8 : 0;
  Fichier ft, fr, fp, fs, fv;
  ft.ouvrir(o.sortie);
  fr.ouvrir(o.sortie + ".repl.f64");
  if (tp > 0) fp.ouvrir(o.sortie + ".pont.f64");
  if (o.series) fs.ouvrir(o.sortie + ".series.f32");
  if (o.voisins) fv.ouvrir(o.sortie + ".voisins.f32");
  fprintf(stderr, "fichiers : répliques %.1f Mo, pont %.1f Mo, séries %.1f Mo, voisins %.1f Mo ; %.4g mises à jour de liens prévues\n", tr / 1e6, tp / 1e6, ts / 1e6, tv / 1e6, (double)maj);
  struct statvfs disque;
  if (fstatvfs(ft.fd, &disque) == 0 && (double)disque.f_bavail * (double)disque.f_frsize < 1.02 * (tr + tp + ts + tv) + 1e6)
    echec(ERR_FICHIER, "place insuffisante sur le disque : %.1f Mo demandés, %.1f Mo libres", (tr + tp + ts + tv) / 1e6, (double)disque.f_bavail * (double)disque.f_frsize / 1e6);
  if (tr + tp + 5 * 8. * (double)R * n > 0.9 * memoire_centrale_libre()) echec(ERR_MEMOIRE, "moyennes par réplique : %.1f Mo ne tiennent pas en mémoire centrale", (tr + tp) / 1e6);

  std::vector<double> repl((size_t)p.Q * (size_t)R * 2 * n), moy_pont(tp > 0 ? (size_t)p.Q * (size_t)R * 4 : 0);
  Marche m;
  m.t = &t; m.nor = (int)o.nor; m.locaux = o.locaux; m.mesure = o.mesure; m.therm = o.therm; m.nmesures = M;
  const double maj_par_pas = (double)maj / ((double)p.Q * (double)pas_total);  // on average, per point
  int paquet = 0;
  double duree = 0, faits = 0, affiche = maintenant();
  float pire = 0;
  for (int q0 = 0; q0 < p.Q; q0 += lot) {
    const int nq = std::min(lot, p.Q - q0);
    Lot l;
    preparer(l, p, t, o, pont, q0, nq, fenetre);
    const size_t nc = (size_t)l.v.ncopies;
    sur_toutes_les_copies(l.v, true);
    long long pas = 0;
    double debut = maintenant();
    if (!paquet) paquet = regler_paquet(l.v, m, o.therm, pas);
    duree += maintenant() - debut;
    faits += (double)pas * nq;
    // Advances to step `but`, in slices short enough to report the progress (without effect on the results). A corrupted
    // link, for example after a memory fault of the card, stops the computation at the end of the slice.
    const long long tranche = std::max(1LL, (long long)((KV_CARTE ? 2e10 : 2e8) / (maj_par_pas * nq)));
    auto avancer = [&](long long but) {
      while (pas < but) {
        const long long k = std::min(tranche, but - pas);
        debut = maintenant();
        executer(l.v, m, pas, k, paquet);
        const double fin = maintenant();
        duree += fin - debut;
        faits += (double)k * nq;
        pas += k;
        sur_toutes_les_copies(l.v, false);
        const std::vector<float> norme = Memoire::rapporter(l.v.norme, nc);
        for (size_t c = 0; c < nc; ++c) {
          pire = std::max(pire, norme[c]);
          if (!(norme[c] < 1e-5f)) echec(ERR_CALCUL, "point %d, réplique %d, pas %lld : lien corrompu (écart de norme %.3g) ; aucun résultat écrit", q0 + (int)(c / (size_t)R), (int)(c % (size_t)R), pas, norme[c]);
        }
        if (fin - affiche > 10) {
          affiche = fin;
          const double part = faits / ((double)p.Q * (double)pas_total);
          fprintf(stderr, "point %d/%d, pas %lld/%lld, %.1f %%, environ %.3g liens/s, reste %.0f s\n", q0, p.Q, pas, pas_total, 100 * part, part * (double)maj / duree, duree * (1 / part - 1));
        }
      }
    };
    avancer(o.therm);
    for (long long m0 = 0; m0 < M; m0 += fenetre) {
      const long long nm = std::min(fenetre, M - m0);
      m.fenetre0 = m0;
      avancer(o.therm + (m0 + nm) * o.mesure);
      if (o.series) verser_serie(fs, l.v.serie, p.C, m0, nm, M, l.v);
      if (o.voisins) verser_serie(fv, l.v.serie_v, 2, m0, nm, M, l.v);
    }
    // Checks of the batch: means finite and bounded by the number of plaquettes
    const std::vector<double> cumul = Memoire::rapporter(l.v.cumul, 2 * (size_t)n * nc);
    std::vector<double> cumul_pont;
    if (tp > 0) cumul_pont = Memoire::rapporter(l.v.cumul_pont, 4 * nc);
    for (size_t k = 0; k < nc; ++k) {
      const int q = q0 + (int)(k / (size_t)R), r = (int)(k % (size_t)R);
      const size_t place = (size_t)q0 * R + k;
      for (int i = 0; i < 2 * n; ++i) {
        const double x = cumul[(size_t)i * nc + k] / (double)(M / 2);
        if (!(fabs(x) <= t.compte[i % p.C] * 1.00001 + 1e-12)) echec(ERR_CALCUL, "point %d, réplique %d, classe %d : moyenne %.6g impossible ; aucun résultat écrit", q, r, i % p.C, x);
        repl[place * 2 * n + i] = x;
      }
      for (int i = 0; i < 4 && tp > 0; ++i) {
        const double x = cumul_pont[(size_t)i * nc + k] / (double)(M / 2);
        if (!(x >= 0 && x <= 1.00001)) echec(ERR_CALCUL, "point %d, réplique %d : moyenne de pont %.6g impossible ; aucun résultat écrit", q, r, x);
        moy_pont[place * 4 + i] = x;
      }
    }
    l.mem.liberer();
  }

  if (o.series) fs.clore();
  if (o.voisins) fv.clore();
  if (tp > 0) { fp.ecrire(moy_pont.data(), moy_pont.size() * 8, 0); fp.clore(); }
  fr.ecrire(repl.data(), repl.size() * 8, 0);
  fr.clore();
  FILE *f = fdopen(ft.fd, "w");  // the text file is closed last: its presence means normal termination
  if (!f) echec(ERR_FICHIER, "écriture de %s impossible", o.sortie.c_str());
  fprintf(f, "# version = kvu3d %s\n# arguments = %s\n# sha256_plan = %s\n", VERSION, o.ligne.c_str(), p.sha.c_str());
  if (tp > 0) fprintf(f, "# sha256_pont = %s\n", sha_pont.c_str());
  fprintf(f, "# graine = %llu\n# precision = %s\n# machine = %s\n", (unsigned long long)o.graine, KV_PRECISION, nom_machine().c_str());
  fprintf(f, "# duree_s = %.3f\n# maj_liens_par_s = %.6g\n# Q = %d\n# R = %lld\n# M = %lld\n# C = %d\n", maintenant() - t0, (double)maj / duree, p.Q, R, M, p.C);
  fprintf(f, "# nliens = %d\n# nplaq = %d\n# plaquettes_par_classe =", p.N, p.M);
  for (int k : t.compte) fprintf(f, " %d", k);
  fprintf(f, "\n# locaux = %lld\n# liens_locaux = %d\n# pas_complets = %lld\n# pas_locaux = %lld\n# maj_liens = %lld\n", o.locaux, t.nlocaux, complets, pas_total - complets, maj);
  fprintf(f, "# couleurs = %d\n# points_par_lot = %d\n# copies_par_paquet = %d\n# ecart_norme_max = %.3g\n", t.ncouleurs, lot, paquet, pire);
  ecrire_points(f, p, o, repl);
  if (ferror(f) || fflush(f) || fsync(ft.fd) || fclose(f) || rename(ft.provisoire().c_str(), ft.nom.c_str())) echec(ERR_FICHIER, "écriture de %s : %s", o.sortie.c_str(), strerror(errno));
  fprintf(stderr, "terminé : %.4g mises à jour de liens en %.2f s, %.4g par seconde ; écart de norme %.2g ; %s\n", (double)maj, duree, (double)maj / duree, pire, o.sortie.c_str());
  return 0;
}

#ifndef KVU3D_SANS_MAIN
int main(int argc, char **argv) {
  try {
    return derouler(lire_options(argc, argv));
  } catch (const std::bad_alloc &) {
    echec(ERR_MEMOIRE, "mémoire centrale épuisée");
  }
}
#endif
