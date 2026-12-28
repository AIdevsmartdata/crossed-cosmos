"""Checks of kvu3d with known answers (see README.md). From the kvu3d folder:

    make test                              compiles, then runs everything: about five minutes on one core
    python tests/lancer.py T2 T7           only some of the checks
    python tests/lancer.py --carte         the same with bin/kvu3d_cuda_f32 and _f64; T7 then compares card and processor
    python tests/lancer.py --facteur 10    ten times more replicas
    python tests/lancer.py T13             on request only: six minutes on one core

T0 refusal of invalid inputs, functions and kernels; T1 to T11 answers known beforehand; T12 reading by the scripts of plans/;
T13 flux ratio measured with the measurement plans. The seeds are fixed: one version of the program always gives the same
verdict. A deviation is refused beyond SEUIL standard errors. NumPy and mpmath are needed. Exit code 1 if a check fails.
A complete series leaves its report in tests/lancer.sortie.txt (lancer_carte.sortie.txt with --carte), with the
fingerprints of the engine and of this file: sha256sum src/kvu3d.cpp tests/lancer.py must give the same ones.
"""
import argparse
import hashlib
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

import numpy as np
from mpmath import mp, mpf

RACINE = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(RACINE / "outils"), str(RACINE / "plans")]
import lire                    # noqa: E402
import plans_tests as plans    # noqa: E402

SEUIL = 4.5  # over 500 Gaussian comparisons, one false alarm every 300 complete series
FICHIERS = (".repl.f64", ".series.f32", ".voisins.f32", ".pont.f64")
compte_rendu = []


def dire(texte):
    print(texte, flush=True)
    compte_rendu.append(texte + "\n")


class Banc:
    def __init__(self, args, dossier):
        self.dossier, self.facteur = dossier, args.facteur
        self.exe = {p: RACINE / "bin" / f"kvu3d_{'cuda' if args.carte else 'cpu'}_{p}" for p in ("f32", "f64")}
        self.carte, self.bilan, self.test, self.numero = args.carte, [], "", 0

    def note(self, bon, texte):
        """bon: True, False, or None when the check could not be made."""
        self.bilan.append((self.test, bon, texte))
        dire(f"{self.test:4}{ {True: 'ok   ', False: 'ECHEC', None: 'NON FAIT'}[bon]}  {texte}")

    def compare(self, texte, mesure, erreur, exact, erreur_exacte=0.):
        """Reduced deviations. A zero standard error accepts only a rounding difference."""
        d = np.ravel(np.asarray(mesure, float) - exact)
        s = np.ravel(np.broadcast_to(np.hypot(erreur, erreur_exacte), np.shape(mesure)))
        z = np.abs(d) / np.where(s > 0, s, 1e-300)
        z = np.where((s == 0) & (np.abs(d) < 1e-12), 0., z)
        self.note(bool(z.max() < SEUIL), f"{texte} : {z.size} valeurs, écart maximal {z.max():.2f} erreurs-types, chi2/n {np.mean(z * z):.2f}, "
                  f"erreur-type médiane {np.median(s):.1e}")
        return z

    def commande(self, plan, R, T, S, *options, exe="f32", m=1, nor=1, depart="mixte", graine=None, env=None):
        self.numero += 1
        base = self.dossier / f"{self.test}_{self.numero}"
        if not isinstance(plan, Path):
            plan = plan.ecrire(base.with_suffix(".plan"))
        R = 2 * max(1, round(R * self.facteur / 2))
        graine = 1000 * int(self.test[1:]) + self.numero if graine is None else graine
        exe = self.exe.get(exe, exe)
        c = [exe, "--plan", plan, "--sortie", base.with_suffix(".out"), "--repliques", R, "--therm", T, "--pas", S, "--mesure", m,
             "--nor", nor, "--graine", graine, "--depart", depart, *options]
        return [str(x) for x in c], dict(os.environ, **(env or {})), base.with_suffix(".out")

    def moteur(self, *args, **kw):
        c, env, sortie = self.commande(*args, **kw)
        p = subprocess.run(c, env=env, capture_output=True, text=True)
        if p.returncode:
            raise RuntimeError(f"code {p.returncode} : {' '.join(c)}\n{p.stderr}")
        r = lire.lire(sortie)
        r.chemin = sortie
        return r


# ---- References -------------------------------------------------------------------------------------------------
def rapport(K):
    """I2(K)/I1(K), odd"""
    return float(mp.besseli(2, K) / mp.besseli(1, K)) if K else 0.


def coef(d, K, derivee=False):
    """c_d(K) = 2 I_d(K)/K or its derivative, by the series of I_d; K of either sign or zero"""
    s = 0.
    for k in range(60):
        n = 2 * k + d - 1
        if derivee and n:
            s += n / 2 * (K / 2) ** (n - 1) / (math.factorial(k) * math.factorial(k + d))
        elif not derivee:
            s += (K / 2) ** n / (math.factorial(k) * math.factorial(k + d))
    return s


def tore2(effectifs, K):
    """Torus of dimension 2, n_c plaquettes of coupling K_c: exact log Z and exact means of the sums by class.
    Z = sum over d >= 1 of the product of the c_d(K_c)^n_c."""
    Z, D = 0., np.zeros(len(K))
    for d in range(1, 40):
        c = [coef(d, k) for k in K]
        Z += math.prod(x ** n for x, n in zip(c, effectifs))
        for i, n in enumerate(effectifs):
            autres = math.prod(x ** (m - (j == i)) for j, (x, m) in enumerate(zip(c, effectifs)))
            D[i] += n * coef(d, K[i], True) * autres
    return math.log(Z), D / Z


def g(x):
    return 1 / (1 + np.exp(-x))


def bennett(x, y):
    """log Z(q+1) - log Z(q) from the log-weight differences x (point q towards q+1) and y (q+1 towards q), replicas x measurements"""
    x, y = np.asarray(x, float), np.asarray(y, float)  # the series are in F32
    bas, haut = min(x.min(), -y.max()), max(x.max(), -y.min())
    for _ in range(60):
        f = (bas + haut) / 2
        bas, haut = (f, haut) if g(x - f).mean() > g(y + f).mean() else (bas, f)
    a, b = g(x - f), g(y + f)
    pente = (a * (1 - a)).mean() + (b * (1 - b)).mean()
    return f, math.hypot(erreur(a.mean(axis=1)), erreur(b.mean(axis=1))) / pente


def erreur(x, axe=0):
    return np.std(x, axis=axe, ddof=1) / math.sqrt(np.shape(x)[axe])


# ---- T0 ---------------------------------------------------------------------------------------------------------
def T0(b):
    """Refusal of invalid inputs; functions compared with mpmath; kernels compared with their definition"""
    bon = plans.hasard(4).texte()
    un, dernier = re.search(r"plaquettes\n(.*)\n", bon).group(1), bon.split("locaux")[0].splitlines()[-1]
    e = un.split()
    mauvais = {
        "première ligne": bon.replace("kvu3d-plan 1", "kvu3d-plan 2"), "lien répété": bon.replace(un, " ".join([e[0], e[1], e[0], *e[3:]])),
        "lien nul": bon.replace(un, " ".join(["0", *e[1:]])), "lien trop grand": bon.replace(un, " ".join(["31", *e[1:]])),
        "classe hors bornes": bon.replace(un, " ".join([*e[:4], "4", e[5]])), "touche hors bornes": bon.replace(un, " ".join([*e[:5], "4"])),
        "lien non entier": bon.replace(un, " ".join(["1.5", *e[1:]])), "plaquette en moins": bon.replace(un + "\n", ""),
        "plaquette en trop": bon.replace(un, un + "\n" + un), "NaN": bon.replace(dernier, "nan 0 0 0"), "infini": bon.replace(dernier, "inf 0 0 0"),
        "couplage en moins": bon.replace(dernier, "0 0 0"), "point en moins": bon.replace(dernier + "\n", ""),
        "local répété": bon + bon.split()[-1], "local hors bornes": re.sub(r"\d+\n$", "31\n", bon), "effectif négatif": bon.replace("nliens 30", "nliens -30"),
        "plan vide": ""}
    options = {"R impair": ("--repliques", "3"), "M impair": ("--pas", "3"), "S non multiple de m": ("--mesure", "3"), "graine négative": ("--graine", "-1"),
               "graine de 65 bits": ("--graine", str(2 ** 64)), "départ inconnu": ("--depart", "tiède"), "lot trop grand": ("--repliques", "2000000000"),
               "plan absent": ("--plan", "absent.plan"), "option inconnue": ("--toto", "1")}
    rates = []
    for nom, texte in mauvais.items():
        assert texte != bon, nom
        f = b.dossier / "mauvais.plan"
        f.write_text(texte)
        c, env, sortie = b.commande(f, 2, 0, 2)
        p = subprocess.run(c, env=env, capture_output=True, text=True)
        if p.returncode != 3 or "erreur" not in p.stderr or sortie.exists():
            rates.append(nom)
    f.write_text(bon)
    for nom, (cle, valeur) in options.items():
        c, env, sortie = b.commande(f, 2, 0, 2)
        c = c[:c.index(cle) + 1] + [valeur] + c[c.index(cle) + 2:] if cle in c else c + [cle, valeur]
        p = subprocess.run(c, env=env, capture_output=True, text=True)
        if p.returncode not in (2, 4, 5) or "erreur" not in p.stderr or sortie.exists():
            rates.append(nom)
    conflit, seul, trop = plans.tore((2, 2, 2)), plans.isolees(), b.dossier / "trop"
    for x in conflit.plaquettes:
        x[5] = 0
    conflit.points, seul.points = [[1.], [2.]], [[1.] * 4] * 2
    trop.write_text("0\n0\n0\n")  # the plan f has three points, hence two offsets
    refus = {"deux liens intégrés dans une plaquette": (conflit, ("--voisins",)), "décalages en trop": (f, ("--pont", trop)),
             "pas locaux sans lien local": (seul, ("--locaux", 1))}
    for nom, (p, o) in refus.items():
        c, env, sortie = b.commande(p, 2, 0, 2, *o)
        p = subprocess.run(c, env=env, capture_output=True, text=True)
        if p.returncode not in (2, 3) or "erreur" not in p.stderr or sortie.exists():
            rates.append(nom)
    r = b.moteur(f, 2, 0, 2)
    avant = r.chemin.read_bytes()
    p = subprocess.run([str(b.exe["f32"]), *r.entete["arguments"].split()[1:]], capture_output=True, text=True)
    if not p.returncode or r.chemin.read_bytes() != avant:
        rates.append("sortie existante écrasée")
    b.note(not rates, f"{len(mauvais) + len(options) + len(refus) + 1} entrées invalides refusées, sans rien écrire" + (f" SAUF {rates}" if rates else ""))

    # Functions. Arguments exactly representable in F32; relative error, unless stated otherwise.
    mp.dps = 40
    h = np.random.default_rng(1)

    def logJ(x):
        return mp.log(2 * mp.besseli(1, mp.sqrt(x)) / mp.sqrt(x)) if x else mpf(0)
    cas = [("log", x, 0) for x in np.r_[10 ** h.uniform(-9.6, 0, 300), 1 - 10 ** h.uniform(-7, -1, 100)]]
    cas += [("log1p", x, 0) for x in 10 ** h.uniform(-12, 4, 300)]
    cas += [(f, x, 0) for f in ("cos", "sin") for x in np.r_[h.uniform(0, 1, 300), np.arange(9) / 8]]
    cas += [("rapport", x, 0) for x in np.r_[10 ** h.uniform(-6, 4, 300), h.uniform(5, 30, 200)]]
    cas += [("ecart", x, x * y) for x, y in zip(10 ** h.uniform(-6, 6, 400), np.r_[10 ** h.uniform(-6, 3, 200), -(10 ** h.uniform(-6, 0, 200))])]
    cas += [("g", x, 0) for x in h.uniform(-740, 60, 300)]
    cas = [(f, float(np.float32(x)), float(np.float32(y))) for f, x, y in cas]
    vrai = {"log": lambda x, y: mp.log(x), "log1p": lambda x, y: mp.log1p(x), "cos": lambda x, y: mp.cospi(2 * x), "sin": lambda x, y: mp.sinpi(2 * x),
            "rapport": lambda x, y: mp.besseli(2, x) / mp.besseli(1, x), "ecart": lambda x, y: logJ(x + y) - logJ(x), "g": lambda x, y: 1 / (1 + mp.exp(-x))}
    ref = [vrai[f](mpf(x), mpf(y)) for f, x, y in cas]
    for precision, eps in (("f32", 2. ** -23), ("f64", 2. ** -52)):
        exe = RACINE / "bin" / f"unitaires_{precision}"
        p = subprocess.run([str(exe), "fonctions"], input="".join(f"{f} {x!r} {y!r}\n" for f, x, y in cas), capture_output=True, text=True, check=True)
        pire = {}
        for (f, x, y), v, r in zip(cas, p.stdout.split(), ref):
            if f == "g" and x < -700:
                continue  # returned as zero, worth less than 1e-304
            echelle = {"cos": 1, "sin": 1, "ecart": abs(r) + mpf(".05")}.get(f, abs(r))  # 0.05: size of the series in 1/z at the matching point
            e = float(abs(mpf(float(v)) - r) / echelle) / (2. ** -52 if f == "g" else eps)
            pire[f] = max(pire.get(f, 0.), e)
        limites = {"log": 1.5, "log1p": 2.5, "cos": 1.5, "sin": 1.5, "rapport": 3., "ecart": 12., "g": 3.}
        b.note(all(pire[f] < limites[f] for f in limites), f"{len(cas)} valeurs contre mpmath, {precision}, pire erreur en unités d'arrondi : "
               + ", ".join(f"{f} {e:.1f}" for f, e in pire.items()))

    # Kernels
    fichiers = [plans.hasard(k).ecrire(b.dossier / f"h{k}.plan") for k in (1, 2, 3)]
    t = plans.tore_a_pile((3, 2, 4), (0, 1))
    t.toucher([1])
    t.points = [[2., 2.], [2., 0.], [2., -2.], [6.06, -6.06]]
    fichiers.append(t.ecrire(b.dossier / "t.plan"))
    for exe in ("unitaires_f32", "unitaires_f64", "unitaires_simulee"):
        p = subprocess.run([str(RACINE / "bin" / exe), "noyaux", *map(str, fichiers)], capture_output=True, text=True)
        n = len(re.findall("^ok", p.stdout, re.M))
        rates = re.findall("^ECHEC.*", p.stdout, re.M)
        b.note(p.returncode == 0 and n == 49 and not rates, f"noyaux égaux à leur définition, {exe} : {n} contrôles sur 49 {rates or ''}{p.stderr}")


# ---- T1 to T3: exact answers --------------------------------------------------------------------------------------
def T1(b):
    """Isolated plaquette: mean, standard error and full law of P, for K from -8 to 8, then up to the fields of the measurements (20 to 35)"""
    ks = [-25, -8, -6.06, -4, -3, -2, -1.01, -.99, -.5, -.01, 0, .01, .5, .99, 1.01, 2, 3, 4, 6.06, 8, 15, 25, 40]
    p, n = plans.isolees(), len(ks)
    p.points = [[ks[(q + 5 * c) % n] for c in range(4)] for q in range(n)]
    exact = np.vectorize(rapport)(p.points)
    K = np.array(p.points)
    variance = 1 - exact ** 2 - 3 * np.where(K == 0, .25, exact / np.where(K == 0, 1, K))
    theta = np.linspace(0, np.pi, 4001)
    for exe, R, S in (("f32", 1000, 60), ("f64", 500, 40)):
        r = b.moteur(p, R, 1, S, "--series", "--voisins", exe=exe, nor=0)
        b.compare(f"{exe}, <P> = I2(K)/I1(K)", r.brut, r.err_brut, exact)
        e = np.abs(r.integre - exact).max()
        b.note(bool(e < {"f32": 2e-7, "f64": 5e-14}[exe]), f"{exe}, estimateur intégré exact, sans dispersion : écart maximal {e:.1e}")
        # One heat bath makes P independent of the previous step: the standard error is known
        x = r.err_brut / np.sqrt(variance / (r.R * S)) - 1
        b.note(bool(np.abs(x).max() < SEUIL / math.sqrt(2 * r.R - 2)), f"{exe}, erreurs-types annoncées justes à {100 * np.abs(x).max():.1f} % près au pire")
        pire = 0.
        for q in range(r.Q):
            for c in range(r.C):
                dens = np.sin(theta) ** 2 * np.exp(K[q, c] * np.cos(theta))
                F = np.r_[0, np.cumsum((dens[1:] + dens[:-1]) / 2)]
                u = np.sort(1 - np.interp(np.arccos(np.clip(r.series[q, :, :, c].ravel().astype(float), -1, 1)), theta, F / F[-1]))
                n = u.size
                pire = max(pire, math.sqrt(n) * max((np.arange(1, n + 1) / n - u).max(), (u - np.arange(n) / n).max()))
        b.note(pire < 2.7, f"{exe}, loi de P, test de Kolmogorov sur {r.Q * r.C} lois de {n} tirages : statistique maximale {pire:.2f} (seuil 2,7, dépassé une fois sur 10 000)")


def T2(b):
    """Torus of dimension 2, untwisted, twisted and in between, against the sum over characters"""
    K = [[k, k * s] for k in (1., 2., 4.) for s in (1., .5, 0., -.5, -1.)]
    for cotes, R in (((2, 2), 1000), ((2, 3), 600), ((3, 4), 300)):
        p = plans.tore(cotes, lambda x, i, j: int(x == (0, 0)))
        p.toucher([1])
        p.points = K
        exact = np.array([tore2(p.effectifs, k)[1] for k in K])
        r = b.moteur(p, R, 40, 160)
        b.compare(f"{cotes[0]} x {cotes[1]}, sommes par classe", r.brut, r.err_brut, exact)
        b.compare(f"{cotes[0]} x {cotes[1]}, estimateur intégré", r.integre, r.err_integre, exact)
    n = 4
    z = [tore2([n], [2.])[0], tore2([n - 1, 1], [2., -2.])[0]]
    f = [math.log(sum(s ** (d - 1) * (2 * float(mp.besseli(d, 2)) / 2) ** n for d in range(1, 30))) for s in (1, -1)]
    b.note(np.allclose(z, f, atol=1e-13), "la référence redonne Z+ et Z- de SPEC.md")


def T3(b):
    """Zero couplings: zero means, second moment 1/4 per plaquette, integrated estimator equal to zero"""
    p = plans.tore((4, 4, 4), lambda x, i, j: 2 if (x, i) == ((1, 1, 1), 1) else int((i, j) == (0, 1) and x[:2] == (0, 0)))
    p.toucher([1, 2])
    p.points = [[0.] * 3]
    r = b.moteur(p, 400, 0, 50, "--series", nor=0)
    n = np.array(p.effectifs)
    b.compare("<P> = 0", r.brut, r.err_brut, 0.)
    carres = (r.series[0].astype(float) ** 2).mean(axis=1)
    b.compare("<(somme des P)^2> = n/4", carres.mean(axis=0), erreur(carres), n / 4)
    b.note(not r.integre[0, 1:].any() and not r.err_integre[0, 1:].any(), "champ nul : estimateur intégré exactement nul")


# ---- T4, T5, T8: dimension 3 ----------------------------------------------------------------------------------------
def temoin(b, cotes, axe, beta, pile, R, T, S, serie):
    """The witness takes the seeds g, g+1... one per replica: each series has a million of them for itself"""
    graine = 1000000 * serie
    R = 2 * max(1, round(R * b.facteur / 2))
    p = subprocess.run([str(x) for x in (RACINE / "bin/temoin_ym04", *cotes, axe, beta, pile, R, T, S, graine)], capture_output=True, text=True, check=True)
    x = np.array(p.stdout.split(), float).reshape(R, 2)
    return x.mean(axis=0), erreur(x)


def T4(b):
    """Tori of dimension 3 against the independent engine ym04_moteur.h, untwisted, with a zero stack and twisted"""
    if not (RACINE / "bin/temoin_ym04").exists():
        return b.note(None, "bin/temoin_ym04 absent : il faut verifications/ym04_moteur.h")
    for cotes, points, R, T, S in (((4, 4, 4), [(k, k * s) for k in (2., 6.06) for s in (1, 0, -1)], 256, 60, 300),
                                   ((6, 8, 8), [(2., 2.), (6.06, 6.06), (6.06, -6.06)], 24, 100, 200)):
        p = plans.tore_a_pile(cotes, (0, 1))
        p.toucher([1])
        p.points = points
        r = b.moteur(p, R, T, S)
        t = [temoin(b, cotes, 2, *k, R, T, S, 10 * cotes[0] + q) for q, k in enumerate(points)]
        nom = "x".join(map(str, cotes))
        b.compare(f"{nom}, sommes par classe", r.brut, r.err_brut, *map(np.array, zip(*t)))
        b.compare(f"{nom}, estimateur intégré", r.integre, r.err_integre, *map(np.array, zip(*t)))
        q = points.index((6.06, 6.06))
        n = sum(p.effectifs)
        dire(f"         <P> à 6,06 : {r.brut[q].sum() / n:.6f}, témoin {t[q][0].sum() / n:.6f}")


def T5(b):
    """Symmetries: equivalent plaquettes of a homogeneous torus; moving or deforming a stack of twist does not change the action"""
    cotes, resultats = (4, 4, 4), []
    p = plans.tore(cotes)
    for i, x in enumerate(p.plaquettes):
        x[4] = i  # one class per plaquette
    p.points = [[6.06] * len(p.plaquettes)]
    x = np.asarray(b.moteur(p, 512, 60, 240).repl).mean(axis=2)[0, :, 0]
    x = x - x.mean(axis=1, keepdims=True)
    b.compare("tore homogène, 192 plaquettes de même moyenne", x.mean(axis=0), erreur(x), 0.)
    place, ailleurs, deformee = (plans.tore_a_pile(cotes, (0, 2), x) for x in ((0, 0), (2, 3), (0, 0)))
    # Changing U into -U on arbitrary links changes the sign of the plaquettes that contain an odd number of them
    h = np.random.default_rng(5)
    change = set(np.flatnonzero(h.random(deformee.N) < .5) + 1)
    for x in deformee.plaquettes:
        x[4] ^= sum(abs(e) in change for e in x[:4]) & 1
    for p in (place, ailleurs, deformee):
        p.points = [[2.5, -2.5], [6.06, -6.06]]
        r = b.moteur(p, 100, 60, 240)
        signe = r.repl.mean(axis=2)[:, :, 0] @ [1., -1.]
        resultats.append((signe.mean(axis=1), erreur(signe, 1)))
    for nom, (x, e) in (("déplacée", resultats[1]), (f"déformée, {deformee.effectifs[1]} plaquettes négatives au lieu de {place.effectifs[1]}", resultats[2])):
        b.compare(f"pile {nom}", x, e, *resultats[0])


def T8(b):
    """Gluings: three cubes at one end, four short boxes at the other"""
    def boites(n, beta, R, T, S):
        rendu = []
        for nombre, cotes in ((3, (2 * n,) * 3), (4, (3 * n // 2, 2 * n, 2 * n))):
            p = plans.tore(cotes)
            p.points = [[k] for k in beta]
            r = b.moteur(p, R, T, S)
            rendu.append((nombre * r.brut[:, 0], nombre * r.err_brut[:, 0]))
        return rendu
    source = RACINE / "plans/n4b606/F.plan"
    for n, beta, R, T, S, nom in ((2, (2., 6.06), 64, 60, 200, "n = 2"), (4, (6.06,), 16, 80, 160, "n = 4, plan de mesure F.plan")):
        if n == 2:
            p = plans.raccord(2)
            p.toucher([1, 2])
        elif source.exists():
            lignes = source.read_text().splitlines()
            debut, fin = lignes.index("plaquettes") + 1, lignes.index("points")
            p = plans.Plan(int(lignes[1].split()[1]), [list(map(int, x.split())) for x in lignes[debut:fin]])
        else:
            b.note(None, f"{source} absent")
            continue
        p.points = [k for x in beta for k in ([x, x, 0.], [x, 0., x])]
        r = b.moteur(p, R, T, S)
        for bout, (exact, err) in enumerate(boites(n, beta, 2 * R, T, S)):
            actifs = r.repl.mean(axis=2)[bout::2][..., [0, 1 + bout]].sum(axis=-1)
            for i, genre in enumerate(("brut", "intégré")):
                b.compare(f"{nom}, {('trois cubes', 'quatre boîtes courtes')[bout]}, {genre}", actifs[:, :, i].mean(axis=1), erreur(actifs[:, :, i], 1), exact, err)
            b.compare(f"{nom}, plaquettes de couplage nul", r.brut[bout::2, 2 - bout], r.err_brut[bout::2, 2 - bout], 0.)
        touchees = all(x[5] >= 0 for x in p.plaquettes if x[4])
        if touchees:
            b.note(not r.integre[0::2, 2].any() and not r.integre[1::2, 1].any(), f"{nom}, estimateur intégré nul sur les plaquettes de couplage nul")


# ---- T6, T7: precision, reproducibility --------------------------------------------------------------------------------
def T6(b):
    """F32 against F64, same draws. The chains separate after a few steps at β = 2, about ten at β = 6 (the walk is
    chaotic): the difference is measured before that, paired by replica, then at equilibrium, where the statistical error covers it"""
    if not b.exe["f64"].exists():
        return b.note(None, f"{b.exe['f64'].name} absent")
    t, u = plans.tore((4, 4, 4)), plans.tore((4, 4, 4))
    t.points, u.points = [[2.], [6.06], [8.33]], [[6.06], [8.33]]
    i = plans.isolees()
    i.points = [[1.01, 2., 6.06, 8.], [-.99, -.5, -6.06, .5]]
    for nom, p, n, R, T, S in (("plaquette isolée", i, 1, 1000, 1, 60), ("tore 4x4x4, pas 1 et 2", t, 192, 2000, 0, 2),
                               ("tore 4x4x4, pas 5 et 6, couplages 6,06 et 8,33", u, 192, 2000, 4, 2), ("tore 4x4x4, équilibre", t, 192, 64, 60, 300)):
        x, y = (b.moteur(p, R, T, S, exe=e, graine=6000 + T).repl.mean(axis=2)[:, :, 0] / n for e in ("f32", "f64"))
        d, e = (x - y).mean(axis=1), erreur(x - y, 1)
        k = np.unravel_index(np.argmax(np.abs(d)), d.shape)
        b.note(bool((np.abs(d) < np.maximum(2e-6, SEUIL * e)).all()), f"{nom} : écart sur <P> de {np.abs(d[k]):.1e} au pire, erreur-type de cet écart {e[k]:.1e}")


def memes_octets(a, b):
    """Binary files and text (header excluded) identical"""
    def corps(r):
        return r.chemin.read_text().split("\npoint 0\n", 1)[1]

    def lu(r, x):
        f = r.chemin.with_name(r.chemin.name + x)
        return f.read_bytes() if f.exists() else None
    return corps(a) == corps(b) and all(lu(a, x) == lu(b, x) for x in FICHIERS)


def T7(b):
    """Same seed, same bytes, whatever the threads, the batches, the packets and the machine; integrated estimator better"""
    cpu, simulee = RACINE / "bin/kvu3d_cpu_f32", RACINE / "bin/kvu3d_simulee_f32"
    f = b.dossier / "decalages"
    f.write_text("0.3\n-2\n")
    h, c = plans.hasard(5), plans.raccord(2)
    c.toucher([1, 2])
    # raccord(2) keeps variable plaquettes without an integrated link: they then count raw in the log-weight difference
    c.points = [[6.06, 6.06, 0.], [6.06, 4., 2.], [6.06, 1., 5.]]
    essais = [("un fil", cpu, (), {"OMP_NUM_THREADS": "1"}), ("deux fils", cpu, (), {"OMP_NUM_THREADS": "2"}), ("lots d'un point", cpu, ("--lot", 1), {}),
              ("lots de deux points", cpu, ("--lot", 2), {}), ("paquets d'une copie", cpu, (), {"KVU3D_PAQUET": "1"}), ("paquets de 7", cpu, (), {"KVU3D_PAQUET": "7"}),
              ("carte simulée", simulee, (), {}), ("carte simulée, mémoire étroite", simulee, (), {"KVU3D_SIMULEE_OCTETS": "3500000"})]
    if b.carte:
        essais += [("CARTE", b.exe["f32"], (), {}), ("CARTE, paquets de 256", b.exe["f32"], (), {"KVU3D_PAQUET": "256"})]
    for nom, p, options in (("graphe au hasard", h, ("--series", "--voisins", "--pont", f, "--locaux", 2)), ("raccord n = 2", c, ("--voisins", "--pont", f))):
        r = [b.moteur(p, 40, 40, 24, *options, *o, exe=e, m=2, graine=7, env=v) for _, e, o, v in essais]
        faux = [essais[i][0] for i in range(1, len(r)) if not memes_octets(r[0], r[i])]
        b.note(not faux, f"{nom}, mêmes octets : " + ", ".join(e[0] for e in essais) + (f" SAUF {faux}" if faux else ""))
        if nom.startswith("raccord"):
            b.note(int(r[7].entete["points_par_lot"]) < 3, "la mémoire étroite a bien imposé plusieurs lots")
        autre = b.moteur(p, 40, 40, 24, *options, m=2, graine=8)
        b.note(not (np.asarray(autre.repl) == np.asarray(r[0].repl)).any(axis=(1, 2, 3)).all(), f"{nom}, une autre graine donne d'autres tirages")
        ecart = max(lire.ecart_texte(x) for x in (r[0], autre))
        b.note(ecart < 1e-14, f"{nom}, texte recalculé d'après les moyennes par réplique : écart relatif {ecart:.0e}")
    h.points = [h.points[1]] * 5
    x = np.asarray(b.moteur(h, 200, 0, 2, "--lot", 2).repl)[:, :, 0, 0].reshape(1000, -1)
    b.note(all(np.unique(c).size == 1000 for c in x.T), "cinq points de mêmes couplages, 200 répliques : 1000 chaînes toutes différentes")
    p = plans.tore_a_pile((4, 4, 4), (0, 1))
    p.toucher([1])
    p.points = [[6.06, 6.06], [6.06, 1.], [6.06, -6.06]]
    r = b.moteur(p, 128, 60, 200)
    d = r.repl.mean(axis=2)[:, :, 0, 1] - r.repl.mean(axis=2)[:, :, 1, 1]
    b.compare("brut moins intégré, erreur appariée", d.mean(axis=1), erreur(d, 1), 0.)
    gain = (r.err_brut[:, 1] / r.err_integre[:, 1]) ** 2
    b.note(bool((gain > 1).all()), "l'intégration divise la variance de la pile par " + ", ".join(f"{x:.1f}" for x in gain))
    for x, y, nom in (("froid", "chaud", "départs froids et chauds"), ("moitie0", "moitie1", "deux moitiés")):
        x, y = r.parties[x], r.parties[y]
        b.compare(f"{nom} d'accord", x.brut, x.err_brut, y.brut, y.err_brut)


# ---- T9 to T11: ratios of partition functions, local steps -----------------------------------------------------------------
def chemin2():
    """Torus 3 x 3 of dimension 2: the coupling of class 1 goes from 3 to -3, that of class 0 from 3 to 2. Some plaquettes
    are variable without an integrated link, others contain an integrated link through a neighbour: all cases occur."""
    p = plans.tore((3, 3), lambda x, i, j: int(x == (0, 0)))
    p.toucher([1])
    p.points = [[3 - s / 8, 3 - .75 * s] for s in range(9)]
    return p, np.diff([tore2(p.effectifs, k)[0] for k in p.points])


def T9(b):
    """--voisins: log-weight differences and ratios of Z by the Bennett method"""
    p = plans.isolees()
    p.points = [[0., 1., -2., 6.06], [.3, -4., 9., 6.05], [8., 60., 9.01, -30.]]
    r = b.moteur(p, 2, 0, 2, "--voisins")
    lj = [sum(float(mp.log(2 * mp.besseli(1, abs(k)) / abs(k))) if k else 0. for k in ligne) for ligne in p.points]
    exact = np.array([[0, lj[1] - lj[0]], [lj[0] - lj[1], lj[2] - lj[1]], [lj[1] - lj[2], 0]])
    e = np.abs(r.voisins - exact[:, None, None]).max()
    b.note(bool(e < 2e-5), f"plaquettes isolées, écarts exacts sans dispersion, jusqu'à {np.abs(exact).max():.1f} : erreur maximale {e:.1e}")
    p, exact = chemin2()
    r = b.moteur(p, 500, 40, 200, "--voisins")
    b.note(not r.voisins[0, :, :, 0].any() and not r.voisins[-1, :, :, 1].any(), "bords nuls")
    f, s = map(np.array, zip(*(bennett(r.voisins[q, :, :, 1], r.voisins[q + 1, :, :, 0]) for q in range(8))))
    b.compare("tore 3x3, huit rapports Z(q+1)/Z(q) exacts", f, s, exact)
    if (RACINE / "plans/bennett.py").exists():
        import bennett as production
        x = production.estimate(r.voisins[..., 0], r.voisins[..., 1])
        b.compare("tore 3x3, log Z(8)/Z(0) par plans/bennett.py", x["value"], x["se"], exact.sum())
        e = np.abs(np.array(x["edge_values"]) - f).max()
        b.note(bool(e < 1e-9), f"plans/bennett.py et la résolution écrite ici donnent les mêmes racines : écart {e:.0e}")


def T10(b):
    """--pont: the same ratios for right or wrong offsets, and the agreement with the series of --voisins"""
    p, exact = chemin2()
    for nom, ecart in (("justes", 0.), ("faux de +1", 1.), ("faux de -1", -1.)):
        f = b.dossier / f"b{ecart:+.0f}"
        f.write_text("# décalages\n" + "".join(f"{x:.17g}\n" for x in exact + ecart))
        r = b.moteur(p, 400, 40, 160, "--pont", f, *(("--voisins",) if ecart != -1 else ()))
        x = r.pont.mean(axis=2)
        droite, gauche = x[:-1, :, 1], x[1:, :, 0]
        v = exact + ecart + np.log(droite.mean(axis=1)) - np.log(gauche.mean(axis=1))
        s = np.hypot(erreur(droite, 1) / droite.mean(axis=1), erreur(gauche, 1) / gauche.mean(axis=1))
        b.compare(f"décalages {nom}, huit rapports exacts", v, s, exact)
        if r.voisins is None:
            continue
        w, attendu = r.voisins.reshape(r.Q, r.R, 2, -1, 2), np.zeros((r.Q, r.R, 2, 2))
        attendu[1:, ..., 0] = g(w[1:, ..., 0] + (exact + ecart)[:, None, None, None]).mean(axis=-1)
        attendu[:-1, ..., 1] = g(w[:-1, ..., 1] - (exact + ecart)[:, None, None, None]).mean(axis=-1)
        e = np.abs(attendu - r.pont).max()
        b.note(bool(e < 2e-7), f"décalages {nom}, moyennes égales à celles des séries --voisins : écart {e:.0e}")


def T11(b):
    """--locaux k: same means as without local steps, exact answers in dimension 2, count of the updates"""
    p = plans.tore((3, 4), lambda x, i, j: int(x == (0, 0)))
    p.toucher([1])
    p.points = [[3., x] for x in (3., 1.5, 0., -1.5, -3.)]  # only class 1 varies: four local links out of 24
    exact = np.array([tore2(p.effectifs, k)[1] for k in p.points])
    for k, liste in ((1, ()), (4, ()), (7, (1, 6, 11, 20, 23))):
        p.locaux = liste
        r = b.moteur(p, 400, 60, 240, "--locaux", k)
        b.compare(f"tore 3x4 exact, k = {k}, {'liste du plan' if liste else 'liens des plaquettes variables'}", np.stack([r.brut, r.integre]),
                  np.stack([r.err_brut, r.err_integre]), exact)
        n, complets = len(liste) or 4, math.ceil(300 / (k + 1))
        attendu = {"liens_locaux": n, "pas_complets": complets, "pas_locaux": 300 - complets, "maj_liens": 2 * r.Q * r.R * (24 * complets + n * (300 - complets))}
        b.note(all(int(r.entete[x]) == y for x, y in attendu.items()), f"décompte annoncé juste : {attendu['maj_liens']} mises à jour")
    p = plans.tore_a_pile((4, 4, 4), (0, 1))
    p.toucher([1])
    p.points = [[6.06, 2.], [6.06, 0.], [6.06, -2.]]
    r0, r4 = (b.moteur(p, 100, 60, 300, "--locaux", k) for k in (0, 4))
    for nom in ("brut", "integre"):
        b.compare(f"4x4x4, pile intermédiaire, k = 4 contre k = 0, {nom}", *(getattr(r, x + nom) for r in (r4, r0) for x in ("", "err_")))
    if (RACINE / "bin/temoin_ym04").exists():
        t = [temoin(b, (4, 4, 4), 2, *k, 64, 60, 300, 110 + q) for q, k in enumerate(p.points)]
        b.compare("4x4x4, k = 4 contre le moteur de Codex", r4.brut, r4.err_brut, *map(np.array, zip(*t)))


# ---- T12: the scripts that use these outputs ---------------------------------------------------------------------------
def T12(b):
    """The measurement scripts of plans/ read the outputs unchanged: pilot, allocation, main run, analysis"""
    essai = RACINE.parent / "verifications/YM18_interface.py"
    if essai.exists() and not b.carte:
        p = subprocess.run([sys.executable, "-I", "-B", str(essai)], capture_output=True, text=True)
        b.note(p.returncode == 0 and "OK." in p.stdout, "verifications/YM18_interface.py, plans n4b606 s0, c2 et F" + (p.stderr if p.returncode else ""))
    if not (RACINE / "plans/analyse.py").exists():
        return b.note(None, "kvu3d/plans absent")
    import json
    import analyse
    import budget
    import commands
    import plan
    budget.PILOT.update(R=32, T=16, S=32, m=1, k=1)
    d = b.dossier
    plan.generate(d / "p", 2, 1., temporal=True)

    def etape(nom, **kw):
        run = commands.prepare(d / "p", d / nom, str(b.exe["f32"]), **kw)
        q = subprocess.run(["sh", str(d / nom / "run.sh")], capture_output=True, text=True)
        if q.returncode:
            raise RuntimeError(q.stderr)
        faits = {k: int(lire.lire(d / nom / f"{k}.out").entete["maj_liens"]) for k in run["jobs"]}
        b.note(faits == {k: x["updates"] for k, x in run["jobs"].items()}, f"{nom} : onze exécutions, mises à jour égales au devis de commands.py ({run['total']:.3g})")
        r = analyse.analyse(d / "p", d / nom)
        b.note(r["ok"], f"{nom} : lu par analyse.py, alarmes {r['alarms']}, alpha = {r['tests']['alpha']['value']:.4f} +- {r['tests']['alpha']['se']:.4f}, "
               f"phi = {r['tests']['phi']['value']:.5f} +- {r['tests']['phi']['se']:.5f}")
        (d / f"{nom}.json").write_text(json.dumps(r, allow_nan=False))
        return r
    pilote = etape("pilote", locals3=(0, 2, 3))
    a = budget.reprice(pilote, *(1.5 * pilote["tests"][x]["se"] for x in ("alpha", "phi")))
    a.update(manifest=pilote["manifest"], pilot_sha256=commands.digest(d / "pilote.json"))
    (d / "allocation.json").write_text(json.dumps(a))
    principal = etape("principal", phase="main", allocation=d / "allocation.json", pilot=d / "pilote.json", cap=1e10)
    x, y = (np.array([[t["tests"][k][v] for k in ("alpha", "phi")] for v in ("value", "se")]) for t in (principal, pilote))
    b.compare("alpha et phi, principal (--pont) contre pilote (--voisins)", *x, *y)


def T13(b):
    """On request: flux ratio phi of the short box, n = 4, coupling 6.06, by the plans s0 to s6 and the scripts of plans/, against
    an earlier measured value, 0.0781(3). A separate check, with its own seeds (phase check): neither pilot nor measurement"""
    import analyse
    import budget
    import commands
    import plan
    budget.PILOT.update(R=32, T=64, S=256, m=1, k=1)
    d = b.dossier
    plan.generate(d / "p", 4, 6.06, only=plan.IDS[:7])
    commands.prepare(d / "p", d / "o", str(b.exe["f32"]), phase="check", batch=901)
    subprocess.run(["sh", str(d / "o" / "run.sh")], check=True, stderr=subprocess.DEVNULL)
    r = analyse.analyse(d / "p", d / "o")
    b.note(r["ok"], f"analyse.py, alarmes {r['alarms']}, recouvrement minimal {min(x['min_overlap'] for x in r['paths'].values()):.3f}")
    phi = r["tests"]["phi"]
    b.compare(f"phi = {phi['value']:.4f} +- {phi['se']:.4f}, table 0,0781 +- 0,0003", phi["value"], phi["se"], .0781, .0003)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("tests", nargs="*", help="T0 à T13 ; T0 à T12 par défaut")
    a.add_argument("--carte", action="store_true")
    a.add_argument("--facteur", type=float, default=1.)
    a.add_argument("--garder", action="store_true", help="garder les fichiers produits, dans tests/sorties")
    a = a.parse_args()
    tous = {f"T{i}": globals()[f"T{i}"] for i in range(14)}
    if set(a.tests) - set(tous):
        sys.exit(f"contrôles inconnus : {sorted(set(a.tests) - set(tous))}")
    os.environ.setdefault("OMP_NUM_THREADS", "1")
    os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
    dossier = RACINE / "tests/sorties"
    shutil.rmtree(dossier, ignore_errors=True)
    dossier.mkdir()
    b, debut = Banc(a, dossier), time.time()
    dire(f"kvu3d, contrôles du {time.strftime('%d/%m/%Y %H:%M')}, {b.exe['f32'].name}, facteur {a.facteur:g}")
    for f in ("src/kvu3d.cpp", "tests/lancer.py"):
        dire(f"{hashlib.sha256((RACINE / f).read_bytes()).hexdigest()}  {f}")
    for nom, essai in tous.items():
        if nom not in (a.tests or list(tous)[:13]):
            continue
        b.test, b.numero, d = nom, 0, time.time()
        dire(f"\n{nom}. {' '.join(essai.__doc__.split())}")
        try:
            essai(b)
        except Exception as x:  # a check that stops counts as a failure, the following ones run anyway
            b.note(False, f"interrompu, {type(x).__name__} : {x}")
        dire(f"     {time.time() - d:.0f} s")
    if not a.garder:
        shutil.rmtree(dossier)
    rates, absents = ([x for x in b.bilan if x[1] is v] for v in (False, None))
    dire(f"\n{len(b.bilan)} contrôles : {len(b.bilan) - len(rates) - len(absents)} réussis, {len(rates)} échoués, {len(absents)} non faits, en {time.time() - debut:.0f} s")
    for t, bon, texte in rates + absents:
        dire(f"{t:4}{'ECHEC' if bon is False else 'NON FAIT'}  {texte}")
    if not a.tests:
        (RACINE / "tests" / f"lancer{'_carte' if a.carte else ''}.sortie.txt").write_text("".join(compte_rendu))
    sys.exit(bool(rates))


if __name__ == "__main__":
    main()
