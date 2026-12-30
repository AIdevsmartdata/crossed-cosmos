"""Theorem 2 for the cube [0,2]^d with its median wall and a random boundary field.  usage: python cube_wall.py d beta roughness seed
Rays 2m, 2m+1 = +-direction m from the centre; H[i,j] = product of the two boundary links of the plaquette of the rays i, j.
log p(B) = -beta S_wall(B) + sum_{+-} log z(beta |staples|) - log Z(omega), maximized over B; log Z by integration of the mean action in beta."""
import sys
import numpy as np
from scipy.special import ive
d = int(sys.argv[1]); beta = float(sys.argv[2]); sig = float(sys.argv[3]); rng = np.random.default_rng(int(sys.argv[4]))
def mul(p, q):
    a, b, c, e = np.moveaxis(p, -1, 0); f, g, h, i = np.moveaxis(q, -1, 0)
    return np.stack([a*f-b*g-c*h-e*i, a*g+b*f+c*i-e*h, a*h-b*i+c*f+e*g, a*i+b*h-c*g+e*f], -1)
inv = lambda q: q*np.array([1, -1, -1, -1.])
def expq(v): r = np.linalg.norm(v, axis=-1, keepdims=True); return np.concatenate([np.cos(r), np.sinc(r/np.pi)*v], -1)
def Lam(t): t = np.maximum(t, 1e-9); return np.log(2*ive(1, t)/t)+t
n = 2*d; nb = [[j for j in range(n) if j != i and j != i ^ 1] for i in range(n)]; nf = sum(map(len, nb))//2
one = np.zeros((n, n, 4)); one[..., 0] = 1; H = one.copy()
for i in range(n):
    for j in range(i):
        if j != i ^ 1: q = expq(sig*rng.normal(size=3)/3**.5); H[i, j] = q; H[j, i] = inv(q)
def bath(h, b):
    k = b*np.linalg.norm(h, axis=-1); N = len(k); w = np.empty(N); todo = np.arange(N)
    while len(todo):
        kk = k[todo]; u = rng.random(len(todo)); x = 1+np.log(u+(1-u)*np.exp(-2*kk))/kk; ok = rng.random(len(todo)) < np.sqrt(np.maximum(1-x*x, 0)); w[todo[ok]] = x[ok]; todo = todo[~ok]
    v = rng.normal(size=(N, 3)); v /= np.linalg.norm(v, axis=1, keepdims=True)
    return mul(np.concatenate([w[:, None], np.sqrt(np.maximum(1-w*w, 0))[:, None]*v], 1), h/np.linalg.norm(h, axis=-1, keepdims=True))
staple = lambda g, i, H, js: sum(mul(g[:, j], H[j, i][None]) for j in js)
def mean_action(H, b, M=1200, therm=20, meas=30):
    g = np.zeros((M, n, 4)); g[..., 0] = 1; s = []
    for t in range(therm+meas):
        for i in range(n): g[:, i] = bath(staple(g, i, H, nb[i]), b)
        if t >= therm: s.append(nf-sum((g[:, i]*mul(g[:, j], H[j, i][None])).sum(-1) for i in range(n) for j in nb[i] if j < i))
    s = np.array(s).mean(0); return s.mean(), s.std()/M**.5
xs, ws = np.polynomial.legendre.leggauss(7); xs = (xs+1)*beta/2; ws = ws*beta/2
def logZ(H): r = [mean_action(H, x) for x in xs]; return -sum(w*a[0] for w, a in zip(ws, r)), sum((w*a[1])**2 for w, a in zip(ws, r))**.5
W = range(2, n)
def logPhi(B, H):
    S = sum(1-(B[i]*mul(B[j], H[j, i])).sum() for i in W for j in nb[i] if j in W and j < i)
    return -beta*S+sum(Lam(beta*np.linalg.norm(sum(mul(B[j], H[j, i]) for j in W)))-beta*len(W) for i in (0, 1))
best = -1e9
for start in range(5):
    B = expq((start > 0)*1.5*rng.normal(size=(n, 3)))
    for it in range(150):
        v = [sum(mul(B[j], H[j, i]) for j in W) for i in (0, 1)]
        for i in W:
            g = sum(mul(B[j], H[j, i]) for j in nb[i] if j in W)
            for k in (0, 1): x = beta*np.linalg.norm(v[k]); g = g+ive(2, x)/ive(1, x)*mul(v[k]/np.linalg.norm(v[k]), H[k, i])
            B[i] = g/np.linalg.norm(g)
    best = max(best, logPhi(B, H))
(Z1, e1), (Zw, ew) = logZ(one), logZ(H); p1 = logPhi(np.tile([1., 0, 0, 0], (n, 1)), one)
print('d=%d beta=%.1f roughness=%.1f: log Z(omega)-log Z(1) = %.3f(%.3f);  max_B log p_omega(B) - log p_1(1) = %.3f(%.3f)' % (d, beta, sig, Zw-Z1, np.hypot(e1, ew), best-Zw-p1+Z1, np.hypot(e1, ew)))
