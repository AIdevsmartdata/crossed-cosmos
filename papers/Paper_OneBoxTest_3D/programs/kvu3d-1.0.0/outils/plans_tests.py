"""Test plans for kvu3d, written without taking anything from the measurement plans of plans/.

From the kvu3d folder:
    python outils/plans_tests.py FOLDER       writes a few examples and their numbers of plaquettes
The functions return a Plan; lancer.py uses them for the checks T1 to T11.
"""
from itertools import product
from math import prod
from pathlib import Path
import random
import sys


class Plan:
    """Links numbered 1..N, plaquettes [e0, e1, e2, e3, class, touched], points = rows of couplings."""

    def __init__(self, nliens, plaquettes, points=(), locaux=()):
        self.N, self.plaquettes = nliens, [list(p) for p in plaquettes]
        self.points, self.locaux = [list(k) for k in points], list(locaux)

    @property
    def effectifs(self):
        n = [0] * (1 + max(p[4] for p in self.plaquettes))
        for p in self.plaquettes:
            n[p[4]] += 1
        return n

    def texte(self):
        c = len(self.points[0])
        lignes = ["kvu3d-plan 1", f"nliens {self.N}", f"nplaq {len(self.plaquettes)}", f"nclasses {c}",
                  f"npoints {len(self.points)}", "plaquettes"]
        lignes += [" ".join(map(str, p)) for p in self.plaquettes]
        lignes += ["points"] + [" ".join("%.17g" % k for k in ligne) for ligne in self.points]
        if self.locaux:
            lignes += [f"locaux {len(self.locaux)}"] + [str(e) for e in self.locaux]
        return "\n".join(lignes) + "\n"

    def ecrire(self, chemin):
        Path(chemin).write_text(self.texte())
        return Path(chemin)

    def toucher(self, classes):
        """Chooses an integrated link in each plaquette of the given classes, without ever putting two integrated links
        in the same plaquette. Returns the number of plaquettes for which this was possible."""
        de = {}
        for p in self.plaquettes:
            p[5] = -1
            for e in p[:4]:
                de.setdefault(abs(e), []).append(p)
        pris, fait = set(), 0
        for p in self.plaquettes:
            if p[4] not in classes:
                continue
            for j, e in enumerate(map(abs, p[:4])):
                if all(abs(x) == e or abs(x) not in pris for q in de[e] for x in q[:4]):
                    p[5] = j
                    pris.add(e)
                    fait += 1
                    break
        return fait


def isolees():
    """Four plaquettes without a common link: all touched positions, several sets of signs, one class each."""
    return Plan(16, [(1, 2, -3, -4, 0, 0), (5, -6, 7, 8, 1, 1), (-9, 10, -11, 12, 2, 2), (-13, -14, -15, -16, 3, 3)])


def tore(cotes, classe=lambda x, i, j: 0):
    """Torus of dimension len(cotes). Link (x, i): 1 + d rank(x) + i. classe(x, i, j) gives the class of the plaquette."""
    d = len(cotes)

    def lien(x, i):
        r = 0
        for c, l in zip(x, cotes):
            r = r * l + c % l
        return 1 + d * r + i

    def pas(x, i):
        return tuple(c + (k == i) for k, c in enumerate(x))
    plaquettes = [(lien(x, i), lien(pas(x, i), j), -lien(pas(x, j), i), -lien(x, j), classe(x, i, j), -1)
                  for x in product(*map(range, cotes)) for i in range(d) for j in range(i + 1, d)]
    return Plan(d * prod(cotes), plaquettes)


def tore_a_pile(cotes, plan, place=(0, 0)):
    """Torus in which the plaquettes of the plane (i, j) placed at (x_i, x_j) = place form class 1, a "stack".
    An opposite coupling on the stack is a twist; the place of the stack changes nothing."""
    return tore(cotes, lambda x, i, j: int((i, j) == tuple(plan) and (x[i], x[j]) == tuple(place)))


def raccord(n):
    """3 boxes (2n)^3 and 4 boxes 3n/2 x (2n)^2 on the same sites. Classes: 0 common plaquettes, 1 those of the cubes
    only, 2 those of the short boxes only. A temporal link is labelled by its two time slices: it is common when
    both decompositions contain it."""
    cote, numeros, vues = 2 * n, {}, {}

    def num(*cle):
        return numeros.setdefault(cle, len(numeros) + 1)
    for boite, duree in enumerate((2 * n, 3 * n // 2)):
        for t, x, y in product(range(6 * n), range(cote), range(cote)):
            u = t - t % duree + (t + 1) % duree
            droite, haut = ((x + 1) % cote, y), (x, (y + 1) % cote)
            faces = [(num(t, t, x, y, 1), num(t, t, *droite, 2), -num(t, t, *haut, 1), -num(t, t, x, y, 2))]
            for direction, voisin in ((1, droite), (2, haut)):
                faces.append((num(t, u, x, y, 0), num(u, u, x, y, direction), -num(t, u, *voisin, 0), -num(t, t, x, y, direction)))
            for f in faces:
                vues.setdefault(f, set()).add(boite)
    return Plan(len(numeros), [(*f, 0 if len(b) == 2 else 1 + min(b), -1) for f, b in vues.items()])


def hasard(graine, nliens=30, nplaq=45, nclasses=4, npoints=3):
    """Arbitrary graph: four distinct links drawn at random per plaquette, random signs and classes."""
    r = random.Random(graine)
    p = Plan(nliens, [[e * r.choice((-1, 1)) for e in r.sample(range(1, nliens + 1), 4)] + [r.randrange(nclasses), -1] for _ in range(nplaq)],
             [[r.choice((0., r.uniform(-7, 7), r.uniform(-1, 1), r.uniform(-7, 7))) for _ in range(nclasses)] for _ in range(npoints)],
             r.sample(range(1, nliens + 1), nliens // 4))
    p.toucher(range(1, nclasses))
    return p


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    dossier = Path(sys.argv[1])
    dossier.mkdir(parents=True, exist_ok=True)
    tordu, rac = tore_a_pile((4, 4, 4), (0, 1)), raccord(4)
    tordu.points, rac.points = [[6.06, 6.06], [6.06, 0.], [6.06, -6.06]], [[6.06, 6.06, 0.], [6.06, 3.03, 3.03], [6.06, 0., 6.06]]
    for nom, p, classes in (("tore_tordu", tordu, [1]), ("raccord", rac, [1, 2]), ("hasard", hasard(1), None)):
        if classes:
            p.toucher(classes)
        print(p.ecrire(dossier / (nom + ".plan")), ":", p.N, "liens, plaquettes par classe", p.effectifs)
