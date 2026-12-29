# Numerical checks for the note zeros.tex (floating point, no interval arithmetic).
# Run: python3 -I check_constants_and_ising.py (needs numpy)
import time
import numpy as np

T0 = time.time()
pi = np.pi
ok = lambda b: "ok" if b else "FAIL"

print("(A) constants")
y = 1.01 ** 4 - 1
print("  Lemma 1: y <= %.5f (<= 0.041), 2/(1-0.041) = %.4f (<= 2.1)  %s" % (y, 2 / (1 - 0.041), ok(y <= 0.041 and 2 / (1 - 0.041) <= 2.1)))
for d in range(1, 8):
    K = 2.1 ** (d - 1)
    c1 = 2.1 ** (d - 2) / (100 * K * K) <= 1 / 100
    c2 = K * K * np.expm1(1 / (101 * K * K)) <= 1 / 100
    print("  d=%d  K^2=%.4f  threshold for q_n: %.4e  %s %s" % (d, K * K, 1 / (100 * K * K), ok(c1), ok(c2)))
h, s = 0.9, 0.4358
q = np.exp(-pi * s / h)
print("  Corollary 2: s^2+h^2=%.5f (<1), 2(1-2q)=%.4f (>= 9/8), pi/(2h)=%.4f (<= 1.75)  %s"
      % (s * s + h * h, 2 * (1 - 2 * q), pi / (2 * h), ok(s * s + h * h < 1 and 2 * (1 - 2 * q) >= 9 / 8 and pi / (2 * h) <= 1.75)))
r = 11 / (12 * pi)
print("  tubes: 11/(12 pi)=%.4f, pi/(2r)=%.4f, asymptotic freedom slope 3 pi^2/11=%.4f" % (r, pi / (2 * r), 3 * pi ** 2 / 11))

print("(B) rectangle: image sum against the lower bound of Corollary 2")
g = lambda t, h: 2 * np.arctanh(np.exp(-pi * np.abs(t) / (2 * h)))
def g_rect(x, B, s, h, N=80):
    W = B + 2 * s
    k = np.arange(-N, N + 1)
    return np.sum(g(x - 2 * k * W, h) - g(x + 2 * s - 2 * k * W, h))
low = 9.0
for B in (0.05, 0.3, 1.0, 3.0, 6.0):
    for r in (0.1, 0.4, 1.0, 3.0):
        hh, ss = 0.9 * r, 0.4358 * r
        for x in np.linspace(0.02 * B, B, 40):
            G = g_rect(x, B, ss, hh)
            low = min(low, G / (9 / 8 * np.exp(-1.75 * x / r)))
print("  smallest ratio G / bound = %.4f  %s" % (low, ok(low >= 1)))

print("(C) Ising d=1: zeros of cosh^L + sinh^L")
m = 1.0
for L in (3, 4, 7, 12):
    for k in range(L):
        w = np.exp(1j * pi * (2 * k + 1) / L)
        if abs(w * w - 1) < 1e-12:
            continue
        z = np.arctanh(w)
        assert abs(np.cosh(z) ** L + np.sinh(z) ** L) < 1e-6 * abs(np.cosh(z)) ** L
        m = min(m, abs(z.imag))
print("  smallest |Im z| = %.6f, pi/4 = %.6f  %s" % (m, pi / 4, ok(abs(m - pi / 4) < 1e-12)))

print("(D) Ising d=2, Kaufman products")
def four(L, w):
    """logs of the four products for s = sinh 2z = w (array of complex numbers)"""
    a = 2 * pi / L * (np.arange(L) + 0.5)
    p = 2 * pi / L * np.arange(L)
    out = []
    for u, v in ((a, a), (a, p), (p, a), (p, p)):
        c = (np.cos(u)[:, None] + np.cos(v)[None, :]).ravel()
        if u is p and v is p:
            i0 = 0                                  # zero mode: square root is 1 - s
            c = np.delete(c, i0)
            t = 0.5 * np.sum(np.log(1 + w[:, None] ** 2 - w[:, None] * c), axis=1) + np.log(1 - w)
        else:
            t = 0.5 * np.sum(np.log(1 + w[:, None] ** 2 - w[:, None] * c), axis=1)
        out.append(t)
    return out
def R(L, w):
    f = four(L, w)
    return f[0], 0.5 * (1 + np.exp(f[1] - f[0]) + np.exp(f[2] - f[0]) - np.exp(f[3] - f[0]))
def winding(L, rho, M=2048):
    w = rho * np.exp(2j * pi * np.arange(M) / M)
    v = R(L, w)[1]
    a = np.angle(np.roll(v, -1) / v)
    return a.sum() / (2 * pi), np.abs(a).max()
# brute force check of the formula: L = 3 and L = 4 with the uniform measure
def brute(L, b):
    n = L * L
    c = ((np.arange(2 ** n)[:, None] >> np.arange(n)) & 1) * 2 - 1
    c = c.reshape(-1, L, L).astype(np.int8)
    e = (c * np.roll(c, 1, 1)).sum((1, 2), dtype=np.int64) + (c * np.roll(c, 1, 2)).sum((1, 2), dtype=np.int64)
    return np.log(np.mean(np.exp(b * e)))
def logZ(L, b):
    # uniform measure: 4 cosh^2(2b) - ... ; each product carries prod (over momenta)^(1/2), prefactor 1
    la, r = R(L, np.array([np.sinh(2 * b) + 0j]))
    return (la + np.log(r)).real[0]
for L in (3, 4):
    for b in (0.1, 0.35):
        print("  L=%d b=%.2f  log Z brute %.10f  formula %.10f" % (L, b, brute(L, b), logZ(L, b)))
rho = {}
for L in (4, 8, 16):
    lo, hi = 0.3, 0.9999
    for _ in range(16):
        mid = 0.5 * (lo + hi)
        if abs(winding(L, mid)[0]) < 0.5:
            lo = mid
        else:
            hi = mid
    rho[L] = lo
    print("  L=%2d: no zero for |sinh 2z| < %.4f (winding %.3f, largest step %.2f)" % ((L, lo) + winding(L, lo)))
print("  inequality (5): beta, n, D_n, bound, ratio")
for b in (0.1, 0.2, 0.3, 0.4):
    for n in (4, 8):
        rr = min(rho[n], rho[2 * n])
        a = 0.5 * np.arcsinh(rr)
        D = 4 * logZ(n, b) - logZ(2 * n, b)
        G = np.log(rr / np.sinh(2 * b))
        bound = (2 * n) ** 2 * 2 * (b + 4 * a) ** 2 / (2 * a) * np.exp(-n * G)
        print("   %.2f %2d  %.4e  %.4e  %9.1f  %s" % (b, n, D, bound, bound / D, ok(0 <= D <= bound)))
bc = 0.5 * np.log(1 + 2 ** 0.5)
x = np.linspace(1e-4, bc, 4000)
diff = np.log(1 / np.tanh(x)) - 2 * x + np.log(np.sinh(2 * x))
print("  gap minus Green: between %.2e and %.5f (log 2 = %.5f), formula error %.1e, decreasing %s"
      % (diff.min(), diff.max(), np.log(2), np.abs(diff - np.log((1 + np.exp(-2 * x)) ** 2 / 2)).max(), ok(np.all(np.diff(diff) < 0))))
# pinching at beta_c: smallest disc around beta_c that contains a zero of Z_L (L even, polynomials in s)
def logs_poly(L, w):
    a = 2 * pi / L * (np.arange(L) + 0.5)
    p = 2 * pi / L * np.arange(L)
    f = lambda c: np.sum(np.log(1 + w[:, None] ** 2 - w[:, None] * c), axis=1)
    aa = f((np.cos(a[: L // 2])[:, None] + np.cos(a)[None, :]).ravel())
    ap = f((np.cos(a[: L // 2])[:, None] + np.cos(p)[None, :]).ravel())
    seen, c = set(), []
    for i in range(L):
        for j in range(L):
            r = ((-i) % L, (-j) % L)
            if (i, j) in seen or r == (i, j):
                continue
            seen.add((i, j)); seen.add(r)
            c.append(np.cos(p[i]) + np.cos(p[j]))
    pp = f(np.array(c)) + np.log(1 - w) + np.log(1 + w) + np.log(1 + w * w)
    return aa, ap, pp
def zeros_in_disc(L, rad, M=1200):
    w = np.sinh(2 * (bc + rad * np.exp(2j * pi * (np.arange(M) + 0.5) / M)))
    aa, ap, pp = logs_poly(L, w)
    top = np.maximum(np.maximum(aa.real, ap.real), pp.real)
    v = np.exp(aa - top) + 2 * np.exp(ap - top) - np.exp(pp - top)
    return np.angle(np.roll(v, -1) / v).sum() / (2 * pi)
print("  distance from beta_c = %.5f to the nearest zero of Z_L" % bc)
for L in (4, 8, 16, 32):
    lo, hi = 0.001, 0.3
    for _ in range(13):
        mid = 0.5 * (lo + hi)
        if zeros_in_disc(L, mid) > 0.5:
            hi = mid
        else:
            lo = mid
    print("   L=%2d  %.4f   times L: %.3f" % (L, hi, hi * L))
print("time %.1f s" % (time.time() - T0))
