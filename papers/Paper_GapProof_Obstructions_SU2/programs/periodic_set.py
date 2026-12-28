"""Corollary 5.4: the periodic set Y of plaquettes of Z^3.

Pipes parallel to the axis z with the centres (x, y) = (1/2 +- 3, 1/2 +- 7) modulo 20, with their handles between the heights 2k and 2k+1,
and the images under the two cyclic permutations of the axes.  Checked: 12 copies of X without common vertices; Y is mapped to itself by
x_i -> 1 - x_i and by the cyclic permutations; it is not invariant under the exchange of two axes.
Run: python -I periodic_set.py
"""
import itertools

P = 20


def norm(f): x, i, j = f; return tuple(a % P for a in x), min(i, j), max(i, j)


def turn(f, r):
    """the coordinate k becomes the coordinate k + r modulo 3."""
    x, i, j = f; y = [0]*3
    for k in range(3): y[(k+r) % 3] = x[k]
    return norm((tuple(y), (i+r) % 3, (j+r) % 3))


def pipe(cx, cy, r):
    around = lambda a, b, c, d: [((x, y), 0) for x in range(a, b) for y in (c, d)]+[((x, y), 1) for y in range(c, d) for x in (a, b)]
    F = []
    for z in range(P):
        F += [((*p, z), i, 2) for p, i in around(cx, cx+1, cy, cy+1)]
        if z % 2 == 0:
            F += [((*p, z), i, 2) for p, i in around(cx-1, cx+2, cy-1, cy+2)]
            F += [((x, y, h), 0, 1) for h in (z, z+1) for x, y in itertools.product(range(cx-1, cx+2), range(cy-1, cy+2)) if (x, y) != (cx, cy)]
    return {turn(f, r) for f in F}


def vertices(F):
    S = set()
    for x, i, j in F:
        for a, b in itertools.product((0, 1), repeat=2): y = list(x); y[i] += a; y[j] += b; S.add(tuple(t % P for t in y))
    return S


def reflect(f, k): x, i, j = f; y = list(x); y[k] = 1-y[k]-(1 if k in (i, j) else 0); return norm((tuple(y), i, j))


C = [pipe(3*s, 7*t, r) for r in range(3) for s in (1, -1) for t in (1, -1)]; Y = set().union(*C); V = [vertices(F) for F in C]
print('copies:', len(C), '  plaquettes of a copy for two heights:', {len(F)*2//P for F in C}, '  vertices pairwise disjoint:', all(not V[a] & V[b] for a in range(len(V)) for b in range(a)))
print('invariant under x_i -> 1-x_i:', [{reflect(f, k) for f in Y} == Y for k in range(3)], '  under the cyclic permutation:', {turn(f, 1) for f in Y} == Y,
      '  under the exchange of x and y:', {norm(((x[1], x[0], x[2]), (1, 0, 2)[i], (1, 0, 2)[j])) for x, i, j in Y} == Y)
print('fraction of the plaquettes of Z^3 in Y:', len(Y)/(3*P**3))
