"""Section 6: the geometry of the periodic couplings (no random numbers, integer arithmetic only).

A plaquette of Z^3 is (corner, i, j), i < j. Couplings: 'c' (central plaquette, beta0), 'R', 'b', all others 0; period M in the three directions.
Checked for M = 9 on the torus (Z/2M)^3, that is, for 2 x 2 x 2 coarse cubes:
1. numbers of plaquettes of each kind for one coarse plaquette (1, M^2-1 + 2 (8+16), 2 x 12);
2. the pipes of different coarse plaquettes have no common sites (this fails for M = 7);
3. the couplings are invariant under the translations by M, the permutations of the axes and the reflections in the planes x_i = 0 and x_i = M/2;
4. Corollary 6.2(a): multiplication by -1 of the links described there changes only the signs of the central plaquettes of the four coarse
   plaquettes that contain the coarse link e.
Run: python -I modulated_geometry.py
"""
import itertools


def frame(axis):
    """(i, j, k): i, j span the coarse plaquette, k is orthogonal to it."""
    k = axis; i, j = [a for a in range(3) if a != k]; return i, j, k


def gadget(X, axis, M, P):
    """plaquettes of the coarse plaquette with corner M X orthogonal to the axis, with their kind, and the sites of its two pipes."""
    i, j, k = frame(axis); c = (M-1)//2; out = {}; sites = set()
    def put(a, b, h, u, v, kind):
        """plaquette with the corner (a, b, h) in the frame (i, j, k), spanned by the directions u < v."""
        y = [0]*3; y[i], y[j], y[k] = M*X[i]+a, M*X[j]+b, M*X[k]+h; f = (tuple(t % P for t in y), u, v); assert f not in out; out[f] = kind
    def ring(a0, a1, b0, b1): return [(a, b, i) for a in range(a0, a1) for b in (b0, b1)]+[(a, b, j) for b in range(b0, b1) for a in (a0, a1)]
    for a, b in itertools.product(range(M), repeat=2): put(a, b, 0, i, j, 'c' if (a, b) == (c, c) else 'R')
    for s in (1, -1):
        for h in (0, 1):                                       # pipe: heights 0-1 and 1-2 on the side s
            for a, b, d in ring(c, c+1, c, c+1): put(a, b, h if s > 0 else -h-1, min(d, k), max(d, k), 'R')
        for a, b, d in ring(c-1, c+2, c-1, c+2): put(a, b, 1 if s > 0 else -2, min(d, k), max(d, k), 'b')
        for h in (1, 2):
            for a, b in itertools.product(range(c-1, c+2), repeat=2):
                if (a, b) != (c, c): put(a, b, s*h, i, j, 'R')
    for a, b, h in itertools.product(range(c-1, c+3), range(c-1, c+3), range(-2, 3)):
        if h or (a in (c, c+1) and b in (c, c+1)): y = [0]*3; y[i], y[j], y[k] = M*X[i]+a, M*X[j]+b, M*X[k]+h; sites.add(tuple(t % P for t in y))
    return out, sites


def build(M):
    P = 2*M; G = {}; S = []
    for X in itertools.product(range(2), repeat=3):
        for axis in range(3): g, s = gadget(X, axis, M, P); assert not set(g) & set(G); G.update(g); S.append(s)
    return P, G, S


def links(f, P):
    x, i, j = f; up = lambda y, a: tuple((t+(b == a)) % P for b, t in enumerate(y)); return [(x, i), (up(x, i), j), (up(x, j), i), (x, j)]


def act(f, P, perm=(0, 1, 2), refl=None, shift=(0, 0, 0)):
    """image of a plaquette under x -> x + shift, then x_a -> m - x_a for refl = (a, m), then the permutation of the axes."""
    x, i, j = f; x = [a+b for a, b in zip(x, shift)]
    if refl: a, m = refl; x[a] = m-x[a]-(1 if a in (i, j) else 0)
    y = [0]*3
    for a in range(3): y[perm[a]] = x[a]
    u, v = sorted((perm[i], perm[j])); return tuple(t % P for t in y), u, v


M = 9; P, G, S = build(M); one, _ = gadget((0, 0, 0), 2, M, P); n = {k: sum(v == k for v in one.values()) for k in 'cRb'}
print(f'M = {M}: plaquettes of one coarse plaquette with its pipes: {n}, expected c 1, R {M*M-1+2*(8+16)}, b {2*12}')
for m in (9, 7):
    try: _, _, s = build(m); ok = all(not s[a] & s[b] for a in range(len(s)) for b in range(a))
    except AssertionError: ok = False
    print(f'   pipes without common sites for M = {m}: {ok}')
sym = [dict(shift=tuple(M*(a == b) for b in range(3))) for a in range(3)]+[dict(perm=p) for p in itertools.permutations(range(3))]+[dict(refl=(a, m)) for a in range(3) for m in (0, M)]
print('   couplings invariant under the', len(sym), 'generating symmetries:', all({act(f, P, **g): k for f, k in G.items()} == G for g in sym))
# coarse link e from 0 in the direction 0; its middle fine link has the coordinate c on the axis 0
c = (M-1)//2; flipped = set()
for d, k in ((1, 2), (2, 1)):                                   # the coarse plaquettes that contain e: direction d, orthogonal to k
    for s in (1, -1):
        near = c if s > 0 else -c                               # side of the central plaquette next to e, coordinate on the axis d
        def add(t, h): y = [c, 0, 0]; y[d], y[k] = t, h; flipped.add((tuple(u % P for u in y), 0))
        for t in range(c+1): add(s*t, 0)
        for h in (-2, -1, 1, 2): add(near, h); add(near-s, h)
odd = [f for f in G if sum(l in flipped for l in links(f, P)) % 2]
print(f'   changed links: {len(flipped)};  plaquettes with an odd number of them: {len(odd)}, kinds {sorted(G[f] for f in odd)}')
