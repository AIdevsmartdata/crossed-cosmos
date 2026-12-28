"""Direct simulation of SU(2) on the set X of plaquettes of Z^3, against the reduction to one angle per height (Section 5.2).

The links and plaquettes of X are generated from the coordinates (periodic in z, 8 heights). Heat bath of Kennedy and Pendleton, link after
link, many independent replicas at once, half of them started at random and half at 1. Measured: <(1/2)tr h_0 (1/2)tr h_d>, where h_z is the
boundary of the square [0,1]^2 at height z (this plaquette has coupling 0). Exact values: trace of the product of the 8 one-dimensional kernels.
This is a Monte Carlo check with statistical errors, not a proof.
Run: python -I removed_simulation.py B [B ...]
"""
import itertools
import math
import sys
import numpy as np
from scipy.special import ive

LZ, DIST = 8, (1, 2, 4)


def geometry():
    links, plaq = {}, []
    lk = lambda x, i: links.setdefault((x[0], x[1], x[2] % LZ, i), len(links))
    up = lambda x, i: tuple(c+(a == i) for a, c in enumerate(x))
    face = lambda x, i, j: [(lk(x, i), 1), (lk(up(x, i), j), 1), (lk(up(x, j), i), -1), (lk(x, j), -1)]
    def around(a, b): return [((x, y), 0) for x in range(a, b) for y in (a, b)]+[((x, y), 1) for y in range(a, b) for x in (a, b)]
    for z in range(LZ):
        plaq += [face((*p, z), i, 2) for p, i in around(0, 1)]
        if z % 2 == 0:
            plaq += [face((*p, z), i, 2) for p, i in around(-1, 2)]
            plaq += [face((x, y, h), 0, 1) for h in (z, z+1) for x, y in itertools.product((-1, 0, 1), repeat=2) if (x, y) != (0, 0)]
    return len(links), plaq, [face((0, 0, z), 0, 1) for z in range(LZ)]


def mul(a, b):
    return np.stack([a[0]*b[0]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3], a[0]*b[1]+a[1]*b[0]+a[2]*b[3]-a[3]*b[2], a[0]*b[2]-a[1]*b[3]+a[2]*b[0]+a[3]*b[1], a[0]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[0]])


def inv(a): return np.stack([a[0], -a[1], -a[2], -a[3]])


def word(U, w):
    r = None
    for e, o in w: g = U[e] if o > 0 else inv(U[e]); r = g if r is None else mul(r, g)
    return r


def heat_bath(rng, k):
    """x0 with the density sqrt(1-x^2) e^{k x} (Kennedy and Pendleton), then a random direction."""
    n = len(k); x = np.empty(n); todo = np.arange(n)
    while len(todo):
        u = 1-rng.random((3, len(todo))); d = -(np.log(u[0])+np.log(u[1])*np.cos(2*math.pi*rng.random(len(todo)))**2)/k[todo]
        ok = u[2]**2 <= 1-d/2; x[todo[ok]] = 1-d[ok]; todo = todo[~ok]
    v = rng.normal(size=(3, n)); v *= np.sqrt(np.maximum(1-x*x, 0)/(v*v).sum(0)); return np.concatenate([x[None], v])


def exact(B, N=300):
    h = math.pi/N; t = (np.arange(N)+.5)*h; n = np.arange(1, 160); q = ive(n, B)/ive(1, B); s = np.sin(np.outer(t, n)); d = np.sin(t)
    k = lambda A: 2/math.pi*(s*q**A)@s.T
    P = k(4)*h; H = math.pi/2*k(4)*k(28)/np.outer(d, d)*h; H *= P.max()/H.max(); c = np.diag(np.cos(t))
    def tr(ins):
        M = np.eye(N)
        for z in range(LZ): M = (M@c if z in ins else M)@(H if z % 2 == 0 else P)
        return np.trace(M)
    Z = tr(()); return [tr((0, d))/Z for d in DIST]


nl, plaq, loops = geometry(); print(f'{nl} links, {len(plaq)} plaquettes ({len(plaq)//(LZ//2)} for two heights: 2 x 4 + 28 = 36)')
at = [[] for _ in range(nl)]
for w in plaq:
    for a, (e, o) in enumerate(w):
        r = w[a+1:]+w[:a]                                        # the plaquette is U_e^o * word(r)
        at[e].append(r if o > 0 else [(f, -s) for f, s in reversed(r)])
print('numbers of plaquettes of X at a link:', sorted({len(a) for a in at}))
R, THERM, SWEEPS = 2048, 150, 600
for B in map(float, sys.argv[1:]):
    rng = np.random.default_rng(int(1000*B)+20261228); U = rng.normal(size=(nl, 4, R)); U /= np.sqrt((U*U).sum(1, keepdims=True)); U[:, :, ::2] = np.array([1., 0, 0, 0])[None, :, None]
    acc = np.zeros((len(DIST), R))
    for sweep in range(THERM+SWEEPS):
        for e in rng.permutation(nl):
            M = sum(word(U, w) for w in at[e]); k = np.sqrt((M*M).sum(0)); U[e] = mul(heat_bath(rng, B*k), inv(M/k))
        if sweep >= THERM:
            c = np.stack([word(U, w)[0] for w in loops])
            for a, d in enumerate(DIST): acc[a] += np.mean([c[z]*c[(z+d) % LZ] for z in range(0, LZ, 2)], 0)/SWEEPS
    ex = exact(B)
    for a, d in enumerate(DIST): m = acc[a]; print(f'B = {B:g}, distance {d}: simulation {m.mean():.5f} +- {m.std(ddof=1)/math.sqrt(R):.5f}   reduction {ex[a]:.5f}', flush=True)
