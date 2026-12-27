"""Finite algebraic checks. Run python3 -I -B check_screening.py."""
from collections import Counter
from itertools import product
from math import cos, exp, log, sqrt
from fractions import Fraction as Q
import numpy as np


def aretes(mot):
    return tuple(zip(mot, mot[1:]))


def reduit(mot):
    pile = []
    for x, y in mot:
        if pile and pile[-1] == (y, x):
            pile.pop()
        else:
            pile.append((x, y))
    return tuple(pile)


def detours():
    mots = ["abebcfcda", "abefcdcba", "abcbefcda"]
    g, h = aretes("abcda"), aretes("abefcba")
    valides = set(aretes("abcda") + aretes("befcb"))
    visites = Counter(a=1, b=2, c=2, d=1, e=1, f=1)
    for mot, cible in zip(mots, (g, h, h + g), strict=True):
        assert len(mot) == 9 and mot[0] == mot[-1] == "a"
        assert Counter(mot[1:]) == visites
        assert all((u, v) in valides or (v, u) in valides for u, v in aretes(mot))
        rep = reduit(aretes(mot))
        assert rep == reduit(cible)
        print(mot, "->", "a" + "".join(y for _, y in rep), dict(sorted(visites.items())))
    assert sum(j+1 for d in visites.values() for j in range(1, d+1)) == 18

    def representant(chaine):
        n = 0
        while chaine[8*n:8*n+8] in suffixes:
            n += 1
        return chaine[8:] if n % 2 else chaine

    suffixes = [mot[1:] for mot in mots]
    ntests = 0
    for n in range(6):
        for essai in product(suffixes, repeat=n):
            for fin in ("", "b", "bebcfcd", "dabcda"):
                w = "".join(essai) + fin
                rep = representant(w)
                classe = {p + rep for p in [""] + suffixes}
                assert len(classe) == 4 and w in classe
                assert all(representant(u) == rep for u in classe)
                ntests += 1
    print("Prefix partition, cases tested", ntests)
    C0 = 2*exp(3/16) / cos(7/12)**2 * 8/sqrt(15)
    seuil = 2*(2**-10)**0.25
    assert C0 < 8 and seuil <= exp(-1)
    print(f"Required C0 <= {C0:.9g}, 2 epsilon^(1/4) = {seuil:.9g}")
    # The derivative of the bracket minus 2 log(2d)+1 is increasing on d>=2.
    assert 4*(3-exp(1))-2/2 > 0
    for d in range(2, 1001):
        B = Q(d+1, 3)
        L = 8*d+8
        assert L-4*d*(exp(1)-1) > 2*log(2*d)+log(49)+1
        a2 = Q(1, 2**28)/B
        assert 16**2*B*a2 == Q(1, 2**20)
        rho = (2*(L+Q(9, 4)))**(-8)
        pmin = rho/(1+3*rho)
        c = pmin*a2/78
        assert 0 < c < Q(1, 13)
        if d in (2,3,4,10,100,1000):
            print(f"d = {d}, L = {L}, B = {B}, c = {float(c):.12g}")


def incidences(nx, ny):
    sommets = list(product(range(nx), range(ny)))
    liens = [(p, (p[0]+1, p[1])) for p in sommets if p[0]+1 < nx]
    liens += [(p, (p[0], p[1]+1)) for p in sommets if p[1]+1 < ny]
    libres = [i for i, (p, q) in enumerate(liens) if p[0] == q[0] and p[0] != 0]
    faces = list(product(range(nx-1), range(ny-1)))
    d0 = np.zeros((len(liens), len(sommets)))
    d1 = np.zeros((len(faces), len(liens)))
    for i, (a, b) in enumerate(liens):
        d0[i, sommets.index(a)], d0[i, sommets.index(b)] = -1, 1
    for i, (x, y) in enumerate(faces):
        a, b, c, d = (x, y), (x+1, y), (x+1, y+1), (x, y+1)
        for u, v, signe in [(a, b, 1), (b, c, 1), (d, c, -1), (a, d, -1)]:
            d1[i, liens.index((u, v))] = signe
    assert len(libres) == len(faces) and not (d1 @ d0).any()
    return d0[:, 1:], d1, np.eye(len(liens))[:, libres]


def determinant(d0, d1, arbre, s, psi):
    # Construire le coût complet en remontant les étages, sans éliminer xi.
    f, e = d1.shape
    I = np.eye(s*e)
    champs = [arbre @ I[:f]] + [I[f+h*e:f+(h+1)*e] for h in range(s-1)]
    xi = I[f+(s-1)*e:]
    lignes = [d1 @ U for U in champs]
    lignes += [V-U for U, V in zip(champs, champs[1:])]
    lignes += [-d0 @ xi + np.exp(1j*psi)*champs[0] - champs[-1]]
    D = np.vstack(lignes)
    signe, ld = np.linalg.slogdet(D.conj().T @ D)
    assert abs(signe-1) < 1e-10
    return ld


def gaussienne():
    for nx, ny in [(3, 3), (4, 3), (5, 4)]:
        inc = incidences(nx, ny)
        d1 = inc[1]
        omega = np.arccosh(1 + np.linalg.eigvalsh(d1 @ d1.T)/2)
        for s in (1, 2, 3, 5):
            ld0 = determinant(*inc, s, 0)
            erreurs = []
            for psi in (0.03, 0.6, 2.4, np.pi):
                ld = determinant(*inc, s, psi)
                attendu = np.log1p((1 - cos(psi))/(np.cosh(s*omega)-1)).sum()
                erreurs.append(abs(ld-ld0-attendu))
            assert max(erreurs) < 1e-10
            print(f"Box {nx} x {ny}, s = {s}, log determinant errors below 1e-10")


if __name__ == "__main__":
    detours()
    gaussienne()
    print("All checks passed.")
