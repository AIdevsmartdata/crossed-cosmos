# Lemma 9 (Landau gauge): the identity Im(conj(dg) g) = (v+v') dr + v x dv - d(rv), with g = r+v at x and r'+v' at x+e, and the constant 33
# in |sum_l a_l . Im(conj(dg_l) g(x))| <= 33 |a|_4 |dg|_2^2 for d*a = 0 and g in G_z, on random draws.
# Run: python3 -I check_landau_gauge_identity.py   (needs numpy)
import numpy as np, itertools
rng = np.random.default_rng(1)
def mul(p, q):
    a, b = p[..., :1], q[..., :1]; v, w = p[..., 1:], q[..., 1:]
    return np.concatenate([a*b-(v*w).sum(-1, keepdims=True), a*w+b*v+np.cross(v, w)], -1)
conj = np.array([1., -1, -1, -1])
# identity, on random quaternions g, h = g(x), g(x+e)
g, h = rng.normal(size=(2, 100000, 4))
r, v, r1, v1 = g[:, :1], g[:, 1:], h[:, :1], h[:, 1:]
left = mul((h-g)*conj, g)[:, 1:]
right = (v+v1)*(r1-r) + np.cross(v, v1-v) - (r1*v1-r*v)
print("identity: max deviation %.1e" % np.abs(left-right).max())
# constant: twisted box, g in G_z, a with d*a = 0
SG = np.array([[1, -1, 1, 1], [-1, 1, 1, 1], [-1, -1, 1, 1]])          # sign of colour c in direction m
worst = 0.; wv = 0.; per = 0.
for n in ((1, 1, 1, 1), (1, 1, 2, 3), (2, 2, 2, 2), (2, 2, 3, 4), (3, 3, 3, 3)):
    V = int(np.prod(n)); X = list(itertools.product(*map(range, n))); ix = {x: i for i, x in enumerate(X)}
    d = np.zeros((3, 4*V, V))
    for c in range(3):
        for i, x in enumerate(X):
            for m in range(4):
                y = list(x); y[m] += 1; s = 1
                if y[m] == n[m]: y[m] = 0; s = SG[c, m]
                d[c, m*V+i, ix[tuple(y)]] += s; d[c, m*V+i, i] -= 1
    U = [np.linalg.svd(d[c])[0][:, V:] for c in range(3)]              # basis of ker d*, per colour
    for t in range(200):
        z = rng.choice([1, -1], 2); g = rng.normal(size=(V, 4)); g /= np.linalg.norm(g, axis=1, keepdims=True)
        if t % 2: g = 0.1*g + rng.normal(size=4)                        # nearly constant g
        h = np.zeros((4, V, 4))
        for i, x in enumerate(X):
            for m in range(4):
                y = list(x); y[m] += 1; s = np.ones(4)
                if y[m] == n[m]: y[m] = 0; s = np.r_[1, SG[:, m]]*(z[m-2] if m >= 2 else 1)
                h[m, i] = g[ix[tuple(y)]]*s
        a = np.stack([U[c] @ (U[c].T @ rng.normal(size=4*V)) for c in range(3)], -1).reshape(4, V, 3)
        dg = h - g[None]; term = (a*mul(dg*conj, np.broadcast_to(g, dg.shape))[..., 1:]).sum()
        r, v = g[:, :1], g[:, 1:]
        per = max(per, abs((a*(h[..., :1]*h[..., 1:] - (r*v)[None])).sum()))
        a4 = ((a**2).sum(-1)**2).sum()**.25
        worst = max(worst, abs(term)/(a4*(dg**2).sum()))
        wv = max(wv, ((v**2).sum(-1)**2).sum()**.25/np.linalg.norm(dg[..., 1:]))
print("sum a . d(rv), must vanish: %.1e" % per)
print("max |sum a . Im| / (|a|_4 |dg|^2) = %.3f (must be <= 33) ; max |v|_4/|dv|_2 = %.3f (<= 14)" % (worst, wv))
phi = (1+5**.5)/2
print("constant of the proof: sqrt(2)*14*%.4f = %.3f <= 33 ; 2*33/500 = %.3f < 0.14" % (phi, 2**.5*14*phi, 2*33/500))
