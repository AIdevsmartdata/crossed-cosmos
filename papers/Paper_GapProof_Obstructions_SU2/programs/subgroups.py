"""Theorem 4.2: the finite subgroups of SU(2) as products of cyclic groups, and the 16 quaternions z.

Quaternions are vectors (x0, x1, x2, x3). (i) the relations that fix w and w2; (ii) the 16 solutions z of
z^10 = (z i)^10 = (z j)^6 = (z k)^4 = 1, found from the squares of the components, exactly in Q(sqrt 5);
(iii) the product of the uniform measures on the cyclic groups is the uniform measure on the group.
Run: python -I subgroups.py
"""
import itertools
import math
from fractions import Fraction as Q
import numpy as np


def mul(a, b):
    return np.array([a[0]*b[0]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3], a[0]*b[1]+a[1]*b[0]+a[2]*b[3]-a[3]*b[2],
                     a[0]*b[2]-a[1]*b[3]+a[2]*b[0]+a[3]*b[1], a[0]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[0]])


inv = lambda a: a*np.array([1, -1, -1, -1])
key = lambda a: tuple(int(round(x*1e8)) for x in a)
one, i, j, k = np.eye(4)
w, w2 = (one+i+j+k)/2, (one+i)/math.sqrt(2)


def cyclic(a):
    g, x = [one], a
    while np.abs(x-one).max() > 1e-9: g.append(x); x = mul(x, a)
    return g


def product(groups):
    d = {key(one): (one, 1)}
    for g in groups:
        e = {}
        for x, c in d.values():
            for y in g: z = mul(x, y); q = key(z); e[q] = (z, e[q][1]+c if q in e else c)
        d = e
    return d


def report(d):
    s = set(d); el = [x for x, _ in d.values()]
    return len(d), len({c for _, c in d.values()}) == 1, all(key(mul(x, y)) in s for x in el for y in el)


con = lambda a, b: mul(mul(a, b), inv(a))
print('(i)  w i w^-1 = j:', np.allclose(con(w, i), j), '  w j w^-1 = k:', np.allclose(con(w, j), k), '  w2 i w2^-1 = i:', np.allclose(con(w2, i), i), '  w2 j w2^-1 = k:', np.allclose(con(w2, j), k),
      '  orders', len(cyclic(w)), len(cyclic(w2)))
# squares of cos(pi n/5), cos(pi n/3), cos(pi n/2), written a + b sqrt 5
c5, c3, c2 = [(Q(1), Q(0)), (Q(3, 8), Q(1, 8)), (Q(3, 8), Q(-1, 8))], [(Q(1), Q(0)), (Q(1, 4), Q(0))], [(Q(0), Q(0)), (Q(1), Q(0))]
sol = [c for c in itertools.product(c5, c5, c3, c2) if (sum(x[0] for x in c), sum(x[1] for x in c)) == (1, 0)]
Z = {}
for c in sol:
    for sg in itertools.product((1, -1), repeat=4):
        z = np.array([math.copysign(math.sqrt(float(x[0])+float(x[1])*5**.5), s) for x, s in zip(c, sg)])+0.; Z[key(z)] = z
Z = list(Z.values()); print('(ii) squares with sum 1:', len(sol), '  number of z:', len(Z), '  each satisfies the four relations:',
      all(all(np.abs(np.array(cyclic(x)[len(cyclic(x))-1]) - inv(x)).max() < 1e-7 and n % len(cyclic(x)) == 0 for x, n in ((z, 10), (mul(z, i), 10), (mul(z, j), 6), (mul(z, k), 4))) for z in Z))
print('(iii) group: number of elements, every element equally often, closed under multiplication')
for name, gr in (('Q8 = <i><j>', (i, j)), ('2T = <i><j><w>', (i, j, w)), ('2O = <i><j><w><w2>', (i, j, w, w2))): print(f'     {name:22s}', *report(product([cyclic(x) for x in gr])))
for m in (2, 3, 5): a = np.array([math.cos(math.pi/m), math.sin(math.pi/m), 0, 0]); print(f'     2D_{m} = <e^(i pi/{m})><j> ', *report(product([cyclic(a), cyclic(j)])))
groups = {}
for z in Z:
    c = cyclic(z); d = product([cyclic(i), cyclic(j), cyclic(w), c if len(c) == 10 else cyclic(-z)]); groups.setdefault(frozenset(d), []).append((len(c), report(d)))
print('     2I = <i><j><w><+-z>: number of z, orders of z, report, for each of the', len(groups), 'groups obtained:', [(len(v), sorted({x[0] for x in v}), v[0][1]) for v in groups.values()])
g0, g1 = [[x for x, _ in product([cyclic(i), cyclic(j), cyclic(w), cyclic(z if len(cyclic(z)) == 10 else -z)]).values()] for z in (next(z for z in Z if frozenset(product([cyclic(i), cyclic(j), cyclic(w), cyclic(z) if len(cyclic(z)) == 10 else cyclic(-z)])) == g) for g in groups)]
print('     the two groups are conjugate under w2:', {key(con(w2, x)) for x in g0} == {key(x) for x in g1})
