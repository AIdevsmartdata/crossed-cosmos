// unitaires.cpp: checks without statistics of the functions and kernels of src/kvu3d.cpp. Run by tests/lancer.py.
//   unitaires fonctions       reads "name x [y]" on each line and returns the computed value, which lancer.py compares with mpmath
//   unitaires noyaux plan...  compares all that the kernels return with its definition, recomputed here at each step with
//                             complex 2 x 2 matrices: no quaternions, no colouring, no tables of the program
#define KVU3D_SANS_MAIN
#include "../src/kvu3d.cpp"
#include <complex>
#include <map>

static int echecs = 0;
static void juger(bool bon, const char *quoi, double valeur, double seuil) {
  printf("%s %s %.3g (seuil %.3g)\n", bon ? "ok" : "ECHEC", quoi, valeur, seuil);
  echecs += !bon;
}

// ---- Functions ----------------------------------------------------------------------------------------------
static void fonctions() {
  char ligne[256], nom[32];
  while (fgets(ligne, sizeof ligne, stdin)) {
    double a = 0, b = 0, r = NAN;
    if (sscanf(ligne, "%31s %lf %lf", nom, &a, &b) < 2) echec(ERR_OPTION, "ligne illisible : %s", ligne);
    const std::string f = nom;
    const reel x = (reel)a;
    reel c, s;
    cos_sin_tours(x >= 0 && x <= 1 ? x : REEL(0), c, s);
    if (f == "log") r = (double)logarithme(x);
    else if (f == "log1p") r = (double)logarithme1p(x);
    else if (f == "cos") r = (double)c;
    else if (f == "sin") r = (double)s;
    else if (f == "rapport") r = (double)rapport_i2_i1(x);
    else if (f == "ecart") r = (double)ecart_logJ(x, (reel)(a + b), (reel)b);  // from z^2 = a to z'^2 = a + b
    else if (f == "g") r = logistique(a);
    else echec(ERR_OPTION, "fonction inconnue : %s", nom);
    printf("%.17g\n", r);
  }
}
// Vectors published with Random123 (kat_vectors, philox4x32 with 10 rounds)
static void controler_philox() {
  static const uint32_t v[3][10] = {
      {0, 0, 0, 0, 0, 0, 0x6627e8d5, 0xe169c58d, 0xbc57ac4c, 0x9b00dbd8},
      {~0u, ~0u, ~0u, ~0u, ~0u, ~0u, 0x408f276d, 0x41c83b0e, 0xa20bc7c6, 0x6d5451fd},
      {0x243f6a88, 0x85a308d3, 0x13198a2e, 0x03707344, 0xa4093822, 0x299f31d0, 0xd16cfe09, 0x94fdcceb, 0x5001e420, 0x24126ea1}};
  int faux = 0;
  for (auto &x : v) {
    const Mots m = philox(x[0], x[1], x[2], x[3], x[4], x[5]);
    for (int i = 0; i < 4; ++i) faux += m.m[i] != x[6 + i];
  }
  juger(!faux, "philox, mots différents des vecteurs publiés :", faux, 0);
}

// ---- Definitions, computed directly -------------------------------------------------------------------------
typedef std::complex<double> cplx;
struct Mat { cplx a, b, c, d; };
static Mat matrice(double a, double b, double c, double d) { return {cplx(a, -d), cplx(-c, -b), cplx(c, -b), cplx(a, d)}; }
static Mat fois(const Mat &x, const Mat &y) { return {x.a * y.a + x.b * y.c, x.a * y.b + x.b * y.d, x.c * y.a + x.d * y.c, x.c * y.b + x.d * y.d}; }
static Mat adjointe(const Mat &x) { return {std::conj(x.a), std::conj(x.c), std::conj(x.b), std::conj(x.d)}; }
typedef std::vector<Mat> Conf;  // by link number
static double demi_trace(const Plan &p, int i, const Conf &u) {
  Mat m = matrice(1, 0, 0, 0);
  for (int j = 0; j < 4; ++j) { const int e = p.e[4 * (size_t)i + j]; m = fois(m, e > 0 ? u[e] : adjointe(u[-e])); }
  return 0.5 * (m.a + m.d).real();
}
// sum of the y^k/(k! (k+n)!), y = z^2/4: I_n(z) = (z/2)^n times this sum
static long double serie_bessel(int n, long double z) {
  long double terme = 1, s = 0;
  for (int k = 2; k <= n; ++k) terme /= k;
  for (int k = 0; k < 2000; ++k) { s += terme; terme *= z * z / 4 / ((k + 1.L) * (k + 1.L + n)); }
  return s;
}
struct Attendu { std::vector<double> brut, integre; double ecart[2]; };
static Attendu definir(const Plan &p, int q, Conf u) {
  const int C = p.C;
  Attendu r;
  r.brut.assign(C, 0);
  r.integre.assign(C, 0);
  std::vector<char> t(p.N + 1, 0);
  for (int i = 0; i < p.M; ++i) if (p.touche[i] >= 0) t[abs(p.e[4 * (size_t)i + p.touche[i]])] = 1;
  const double *K = &p.K[(size_t)q * C];
  const double *Kv[2] = {q ? K - C : K, q + 1 < p.Q ? K + C : K};
  long double e[2] = {0, 0};
  for (int i = 0; i < p.M; ++i) {
    const double x = demi_trace(p, i, u);
    r.brut[p.classe[i]] += x;
    if (p.touche[i] < 0) r.integre[p.classe[i]] += x;
    bool libre = true;
    for (int j = 0; j < 4; ++j) libre &= !t[abs(p.e[4 * (size_t)i + j])];
    for (int c = 0; c < 2 && libre; ++c) e[c] += (Kv[c][p.classe[i]] - K[p.classe[i]]) * x;
  }
  for (int l = 1; l <= p.N; ++l) {
    if (!t[l]) continue;
    const Mat garde = u[l];
    std::map<int, std::vector<double>> v;  // plaquette -> v_p, read by replacing the link by 1, i, j, k
    for (int k = 0; k < 4; ++k) {
      u[l] = matrice(k == 0, k == 1, k == 2, k == 3);
      for (int i = 0; i < p.M; ++i)
        for (int j = 0; j < 4; ++j)
          if (abs(p.e[4 * (size_t)i + j]) == l) v[i].push_back(demi_trace(p, i, u));
    }
    u[l] = garde;
    long double V[3][4] = {};
    for (auto &a : v)
      for (int k = 0; k < 4; ++k) {
        V[0][k] += (long double)K[p.classe[a.first]] * a.second[k];
        for (int c = 0; c < 2; ++c) V[1 + c][k] += (long double)Kv[c][p.classe[a.first]] * a.second[k];
      }
    long double z[3];
    for (int c = 0; c < 3; ++c) z[c] = sqrtl(V[c][0] * V[c][0] + V[c][1] * V[c][1] + V[c][2] * V[c][2] + V[c][3] * V[c][3]);
    for (auto &a : v)
      if (p.touche[a.first] >= 0 && abs(p.e[4 * (size_t)a.first + p.touche[a.first]]) == l && z[0] > 0) {
        long double s = 0;
        for (int k = 0; k < 4; ++k) s += a.second[k] * V[0][k];
        r.integre[p.classe[a.first]] += (double)(s / z[0] * (z[0] / 2) * serie_bessel(2, z[0]) / serie_bessel(1, z[0]));
      }
    for (int c = 0; c < 2; ++c) e[c] += logl(serie_bessel(1, z[1 + c])) - logl(serie_bessel(1, z[0]));
  }
  r.ecart[0] = (double)e[0];
  r.ecart[1] = (double)e[1];
  return r;
}

// ---- Kernels ------------------------------------------------------------------------------------------------
static std::vector<Conf> lire_liens(const Vue &v, std::vector<Quat> &q) {
  q = Memoire::rapporter(v.U, (size_t)v.nliens * v.ncopies);
  std::vector<Conf> u(v.ncopies, Conf(v.nliens + 1));
  for (int l = 0; l < v.nliens; ++l)
    for (int c = 0; c < v.ncopies; ++c) {
      const Quat &x = q[(size_t)l * v.ncopies + c];
      u[c][l + 1] = matrice(x.a, x.b, x.c, x.d);
    }
  return u;
}
static double action(const Plan &p, int q, const Conf &u) {
  double s = 0;
  for (int i = 0; i < p.M; ++i) s += p.K[(size_t)q * p.C + p.classe[i]] * demi_trace(p, i, u);
  return s;
}
static void noyaux(const std::string &chemin) {
  const Plan p = lire_plan(chemin);
  const Tables t = faire_tables(p);
  printf("%s : %d liens dont %d locaux, %d couleurs\n", chemin.c_str(), p.N, t.nlocaux, t.ncouleurs);
  Options o;
  o.repliques = 4; o.graine = 0x0123456789abcdefULL; o.depart = 2;
  o.series = o.voisins = true; o.pont = "b";
  std::vector<double> b;
  for (int q = 0; q + 1 < p.Q; ++q) b.push_back(0.7 * q - 1);
  Marche m;
  m.t = &t; m.nor = 1; m.locaux = 3; m.mesure = 1; m.therm = 2; m.nmesures = 12;
  const int R = (int)o.repliques, C = p.C, N = p.N;
  const long long M = m.nmesures;
  Lot lot;
  preparer(lot, p, t, o, b, 0, p.Q, M);
  const Vue &v = lot.v;
  const size_t nc = (size_t)v.ncopies;
  sur_toutes_les_copies(v, true);
  std::vector<char> local(N + 1, 0);
  for (int c = 0; c < t.ncouleurs; ++c) for (int r = t.debut[c]; r < t.fin_locale[c]; ++r) local[t.lien[r]] = 1;
  std::vector<Quat> avant, apres;
  std::vector<Conf> u = lire_liens(v, avant);
  int faux_depart = 0, figes = 0, bouges = 0;
  for (int l = 0; l < N; ++l) for (size_t c = 0; c < nc; ++c) faux_depart += (avant[l * nc + c].a == REEL(1)) != ((int)c % R < R / 2);
  juger(!faux_depart, "départ mixte, liens du mauvais type :", faux_depart, 0);

  double ecart[5] = {0, 0, 0, 0, 0};  // raw, integrated, neighbours, accumulators, bridge
  std::vector<double> cumul(4 * C * nc, 0), pont(4 * nc, 0);
  for (long long pas = 1; pas <= m.therm + M; ++pas) {
    executer(v, m, pas - 1, 1, 5);
    u = lire_liens(v, apres);
    const bool complet = (pas - 1) % (m.locaux + 1) == 0;
    for (int l = 0; l < N; ++l)
      for (size_t c = 0; c < nc; ++c) {
        const bool pareil = !memcmp(&avant[l * nc + c], &apres[l * nc + c], sizeof(Quat));
        (complet || local[l + 1] ? figes : bouges) += complet || local[l + 1] ? pareil : !pareil;
      }
    avant = apres;
    if (pas <= m.therm) continue;
    const long long i = pas - m.therm - 1;
    const std::vector<float> serie = Memoire::rapporter(v.serie + i * C * nc, C * nc), voisins = Memoire::rapporter(v.serie_v + i * 2 * nc, 2 * nc);
    for (size_t c = 0; c < nc; ++c) {
      const int q = (int)c / R, demi = i >= M / 2;
      const Attendu a = definir(p, q, u[c]);
      for (int k = 0; k < C; ++k) {
        ecart[0] = std::max(ecart[0], fabs(serie[k * nc + c] - a.brut[k]));
        cumul[(2 * demi * C + k) * nc + c] += a.brut[k];
        cumul[((2 * demi + 1) * C + k) * nc + c] += a.integre[k];
      }
      for (int k = 0; k < 2; ++k) {
        ecart[2] = std::max(ecart[2], fabs(voisins[k * nc + c] - a.ecart[k]));
        if (k ? q + 1 < p.Q : q > 0) pont[(2 * demi + k) * nc + c] += 1 / (1 + exp(-(a.ecart[k] + (k ? -b[q] : b[q - 1]))));
      }
    }
  }
  juger(!bouges, "liens non locaux changés par un pas local :", bouges, 0);
  juger(!figes, "liens laissés en place par une mise à jour :", figes, 0);
  const std::vector<double> rendu = Memoire::rapporter(v.cumul, 4 * C * nc), rendu_pont = Memoire::rapporter(v.cumul_pont, 4 * nc);
  for (size_t i = 0; i < rendu.size(); ++i) ecart[(i / nc / C) % 2 ? 1 : 3] = std::max(ecart[(i / nc / C) % 2 ? 1 : 3], fabs(rendu[i] - cumul[i]));
  for (size_t i = 0; i < pont.size(); ++i) ecart[4] = std::max(ecart[4], fabs(rendu_pont[i] - pont[i]));
  double grand = 1;  // scale of the sums of weights
  for (int q = 0; q < p.Q; ++q) { double s = 0; for (int i = 0; i < p.M; ++i) s += fabs(p.K[(size_t)q * C + p.classe[i]]); grand = std::max(grand, s); }
  const double eps = std::numeric_limits<reel>::epsilon(), serre = std::numeric_limits<float>::epsilon();
  const char *noms[] = {"sommes brutes, écart à la définition :", "sommes intégrées :", "écarts de log-poids :", "cumuls bruts :", "sommes logistiques :"};
  // The accumulators reach 6 p.M (six measurements); the reference, also summed in F64, has its own roundings.
  const double cumules = 6. * p.M * (eps + 8 * std::numeric_limits<double>::epsilon());
  const double seuils[] = {p.M * serre, cumules, 6 * grand * serre, cumules, 6 * grand * eps};
  for (int i = 0; i < 5; ++i) juger(ecart[i] <= seuils[i], noms[i], ecart[i], seuils[i]);

  // Overrelaxation changes the links without changing the action
  m.bain = false; m.nor = 3; m.locaux = 0; m.mesure = 0;
  double derive = 0;
  executer(v, m, 100, 1, (int)nc);
  const std::vector<Conf> w = lire_liens(v, apres);
  for (size_t c = 0; c < nc; ++c) derive = std::max(derive, fabs(action(p, (int)c / R, w[c]) - action(p, (int)c / R, u[c])));
  figes = 0;
  std::vector<char> nul(N * p.Q, 1);  // links whose field is zero: no plaquette of non-zero coupling
  for (int q = 0; q < p.Q; ++q)
    for (int i = 0; i < p.M; ++i)
      if (p.K[(size_t)q * C + p.classe[i]] != 0) for (int j = 0; j < 4; ++j) nul[(size_t)q * N + abs(p.e[4 * (size_t)i + j]) - 1] = 0;
  for (int l = 0; l < N; ++l) for (size_t c = 0; c < nc; ++c) figes += !nul[c / R * N + l] && !memcmp(&avant[l * nc + c], &apres[l * nc + c], sizeof(Quat));
  juger(derive <= 20 * grand * eps, "surrelaxation, variation de l'action :", derive, 20 * grand * eps);
  juger(!figes, "surrelaxation, liens laissés en place :", figes, 0);
  sur_toutes_les_copies(v, false);
  const std::vector<float> norme = Memoire::rapporter(v.norme, nc);
  const double pire = *std::max_element(norme.begin(), norme.end());
  juger(pire <= 4 * eps, "écart de norme :", pire, 4 * eps);
  // Two damaged links in two copies: the norm check must point to these copies, and only to them
  Vue abime = v;
  apres[1 * nc + 2].c = (reel)NAN;
  apres[3 * nc + 5].a += REEL(0.01);
  apres[3 * nc + 5].b += REEL(0.01);
  abime.U = lot.mem.deposer(apres);
  sur_toutes_les_copies(abime, false);
  const std::vector<float> n2 = Memoire::rapporter(abime.norme, nc);
  int faux = 0;
  for (size_t c = 0; c < nc; ++c) faux += (n2[c] < 1e-5f) == (c == 2 || c == 5);
  juger(!faux, "liens abîmés, copies mal jugées :", faux, 0);
  lot.mem.liberer();
}

int main(int argc, char **argv) {
  const std::string quoi = argc > 1 ? argv[1] : "";
  if (quoi == "fonctions") { fonctions(); return 0; }
  if (quoi != "noyaux" || argc < 3) echec(ERR_OPTION, "usage : unitaires fonctions | noyaux plan...");
  controler_philox();
  for (int i = 2; i < argc; ++i) noyaux(argv[i]);
  return echecs ? 1 : 0;
}
