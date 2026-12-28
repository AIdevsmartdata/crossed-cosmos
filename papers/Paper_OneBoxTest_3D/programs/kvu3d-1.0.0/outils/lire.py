"""Reads the outputs of kvu3d (format: FORMAT.md). Only NumPy is needed.

    import lire
    r = lire.lire("s0.out")
    r.Q, r.R, r.M, r.C          sizes; r.entete["graine"] etc.: header, as text
    r.K[q, c]                   couplings
    r.brut[q, c], r.err_brut    mean of the sum of the P_p of the class, and standard error; likewise integre, err_integre
    r.cov[q]                    covariance 2C x 2C of the means (raw, then integrated)
    r.parties["froid"].brut     the same arrays for moitie0, moitie1 (halves), froid (cold starts), chaud (hot starts)
    r.repl[q, r, half, 0 raw or 1 integrated, c]      means per replica
    r.series[q, r, measurement, c], r.voisins[q, r, measurement, side], r.pont[q, r, half, side]     None if the option was absent

On the command line: python outils/lire.py s0.out     summary, after a check of the text against the means per replica
"""
from pathlib import Path
from types import SimpleNamespace
import sys

import numpy as np

MESURES = ("brut", "integre", "err_brut", "err_integre")
PARTIES = ("moitie0", "moitie1", "froid", "chaud")


def _binaire(chemin, dtype, forme):
    if not chemin.exists():
        return None
    attendu = int(np.prod(forme, dtype=object)) * np.dtype(dtype).itemsize
    if chemin.stat().st_size != attendu:
        raise ValueError(f"{chemin} : {chemin.stat().st_size} octets, {attendu} attendus")
    return np.memmap(chemin, dtype=dtype, mode="r", shape=forme)


def lire(chemin):
    chemin = Path(chemin)
    entete, points = {}, []
    lignes = iter(chemin.read_text().splitlines())
    for ligne in lignes:
        mots = ligne.split()
        if ligne.startswith("#"):
            cle, _, valeur = ligne[1:].partition("=")
            entete[cle.strip()] = valeur.strip()
        elif mots and mots[0] == "point":
            if int(mots[1]) != len(points):
                raise ValueError(f"{chemin} : point {len(points)} attendu, {mots[1]} lu")
            points.append({})
        elif mots and mots[0] == "covariance":
            points[-1]["cov"] = [[float(x) for x in next(lignes).split()] for _ in range(2 * int(entete["C"]))]
        elif mots:
            points[-1][mots[0]] = [float(x) for x in mots[1:]]
    r = SimpleNamespace(entete=entete, **{n: int(entete[n]) for n in "QRMC"})
    if len(points) != r.Q:
        raise ValueError(f"{chemin} : {len(points)} points lus, {r.Q} annoncés")

    def tableau(nom):
        return np.array([p[nom] for p in points])
    r.K, r.cov = tableau("couplages"), tableau("cov")
    for m in MESURES:
        setattr(r, m, tableau(m))
    r.parties = {n: SimpleNamespace(**{m: tableau(f"{n}_{m}") for m in MESURES}) for n in PARTIES}

    def voisin(suffixe):
        return chemin.with_name(chemin.name + suffixe)
    r.repl = _binaire(voisin(".repl.f64"), "<f8", (r.Q, r.R, 2, 2, r.C))
    r.series = _binaire(voisin(".series.f32"), "<f4", (r.Q, r.R, r.M, r.C))
    r.voisins = _binaire(voisin(".voisins.f32"), "<f4", (r.Q, r.R, r.M, 2))
    r.pont = _binaire(voisin(".pont.f64"), "<f8", (r.Q, r.R, 2, 2))
    return r


def ecart_texte(r):
    """Recomputes the text file from .repl.f64. Returns the largest deviation, relative to the scale of each line."""
    demi = {"0": r.R, "1": 0}.get({"froid": "0", "chaud": "1"}.get(_depart(r)), r.R // 2)
    choix = {"": r.repl.mean(axis=2), "moitie0": r.repl[:, :, 0], "moitie1": r.repl[:, :, 1],
             "froid": r.repl[:, :demi].mean(axis=2), "chaud": r.repl[:, demi:].mean(axis=2)}
    pire = 0.
    for nom, x in choix.items():
        n = x.shape[1]
        if n < 2:
            continue
        x = x.reshape(r.Q, n, 2 * r.C)
        moyenne = x.mean(axis=1)
        d = x - moyenne[:, None]
        cov = np.einsum("qri,qrj->qij", d, d) / (n * (n - 1))
        err = np.sqrt(np.einsum("qii->qi", cov))
        lu = r.parties[nom] if nom else r
        echelle = np.abs(x).max() + 1e-300
        paires = [(moyenne, np.hstack([lu.brut, lu.integre])), (err, np.hstack([lu.err_brut, lu.err_integre]))]
        if not nom:
            paires.append((cov / echelle, r.cov / echelle))
        pire = max([pire] + [float(np.abs(a - b).max()) / echelle for a, b in paires])
    return pire


def _depart(r):
    mots = r.entete["arguments"].split()
    return mots[mots.index("--depart") + 1]


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    r = lire(sys.argv[1])
    for cle in ("version", "precision", "machine", "graine", "sha256_plan", "duree_s", "maj_liens_par_s", "Q", "R", "M", "C"):
        print(f"{cle:16} {r.entete.get(cle, '')}")
    print("fichiers joints  " + ", ".join(n for n in ("repl", "series", "voisins", "pont") if getattr(r, n) is not None))
    if r.repl is not None:
        ecart = ecart_texte(r)
        print(f"texte recalculé depuis les moyennes par réplique : écart relatif {ecart:.1e}")
        if ecart > 1e-12:
            sys.exit("le texte ne correspond pas aux moyennes par réplique")
    print("point classe      couplage          brut     erreur       intégré     erreur")
    for q in range(r.Q):
        for c in range(r.C):
            print(f"{q:5d} {c:6d} {r.K[q, c]:13.7g} {r.brut[q, c]:13.7g} {r.err_brut[q, c]:10.3g} {r.integre[q, c]:13.7g} {r.err_integre[q, c]:10.3g}")


if __name__ == "__main__":
    main()
