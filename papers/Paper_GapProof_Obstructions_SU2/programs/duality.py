"""Corollary 6.2: the duality between the Z_2 gauge theory on a box with free boundary and the Ising model with + boundary, by enumeration.

Box of 2 x 2 x 1 cubes. Gauge theory: weight exp(beta0 sum_p s_p), s_p the product of sigma over the boundary of p. Ising model: one spin for
each cube, + outside, weight exp(beta* sum tau tau'), one term for each plaquette, tanh(beta*) = exp(-2 beta0).
Checked: the mean of the product of exp(-2 beta0 s_p) over the plaquettes crossed by a path from x to y equals <tau_x tau_y>, and the same for a
product over two disjoint paths.
Run: python -I duality.py
"""
import itertools
import math
import numpy as np

n = (2, 2, 1); up = lambda x, i: tuple(c+(a == i) for a, c in enumerate(x)); box = lambda m: itertools.product(*[range(k) for k in m])
links = {}; plaq = {}
for i in range(3):
    for x in box([n[a]+(a != i) for a in range(3)]): links[(x, i)] = len(links)
for i, j in ((0, 1), (0, 2), (1, 2)):
    for x in box([n[a]+(a not in (i, j)) for a in range(3)]): plaq[(x, i, j)] = [links[(x, i)], links[(up(x, i), j)], links[(up(x, j), i)], links[(x, j)]]
P = list(plaq); M = np.zeros((len(P), len(links)), int)
for a, p in enumerate(P): M[a, plaq[p]] = 1
basis = []                                                       # basis of the image of the coboundary over Z_2
for col in M.T:
    c = col.copy()
    for b in basis:
        if c[np.flatnonzero(b)[0]]: c = c ^ b
    if c.any(): basis.append(c)
bits = np.array(list(itertools.product((0, 1), repeat=len(basis))), dtype=np.int8); s = 1-2*((bits@np.array(basis)) % 2)
cubes = list(box(n)); C = {c: a for a, c in enumerate(cubes)}
def across(p): x, i, j = p; k = 3-i-j; lo = tuple(c-(a == k) for a, c in enumerate(x)); return C.get(lo), C.get(x)
tau = np.array(list(itertools.product((1, -1), repeat=len(cubes)))); sp = lambda c: np.ones(len(tau)) if c is None else tau[:, c]
print(f'{len(links)} links, {len(P)} plaquettes, {len(basis)} independent; {len(cubes)} cubes')
for b0 in (.3, .7614, 1.):
    w = np.exp(b0*s.sum(1)); w /= w.sum(); bs = math.atanh(math.exp(-2*b0)); v = np.exp(bs*sum(sp(a)*sp(b) for a, b in map(across, P))); v /= v.sum(); g = lambda p: np.exp(-2*b0*s[:, P.index(p)])
    # plaquettes between neighbouring cubes: x-direction at y = 0, 1 and y-direction at x = 0, 1
    a1, a2, b1 = ((1, 0, 0), 1, 2), ((1, 1, 0), 1, 2), ((0, 1, 0), 0, 2); T = lambda *c: float((v*np.prod([tau[:, C[x]] for x in c], 0)).sum())
    r = [((w*g(a1)).sum(), T((0, 0, 0), (1, 0, 0))), ((w*g(a1)*g(b1)).sum(), T((1, 0, 0), (0, 1, 0))), ((w*g(a1)*g(a2)).sum(), T(*cubes))]
    print(f'   beta0 = {b0}, beta* = {bs:.6f}: ' + '   '.join(f'{x:.10f} = {y:.10f}' for x, y in r)); assert all(abs(x-y) < 1e-12 for x, y in r)
