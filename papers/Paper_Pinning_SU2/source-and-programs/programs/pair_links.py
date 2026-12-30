"""Random test of Lemma 5 (two coupled integrated links, no flux in the common plaquette).  usage: python pair_links.py SEED TRIALS
log int int exp(g1.a1 + g2.a2 + e g1.g2) is a one-dimensional integral after integration over g1; the average over r uses 240 rotations.
Sources come in pairs K = e^{+v}, e^{-v} of equal weight with |v| <= pi/2, so that the weighted sums are real and Re K >= 0."""
import sys, itertools
import numpy as np
from scipy.special import ive
sys.argv, args = [sys.argv[0], '1', '0'], sys.argv[1:]
exec(open(__file__.replace('pair_links', 'one_link')).read().split('rng = ')[0])
rng = np.random.default_rng(int(args[0])); N = int(args[1]); G = icosahedral()
x, w = np.polynomial.legendre.leggauss(64); th = (x+1)*np.pi/2; w = w*np.pi/2; ct, st = np.cos(th), np.sin(th)
def logZ(a1, a2, e):
    n1 = np.linalg.norm(a1, axis=-1); u = np.where(n1[..., None] > 1e-12, a1/np.maximum(n1, 1e-12)[..., None], np.array([1., 0, 0, 0])); p = (u*a2).sum(-1); q = np.sqrt(np.maximum((a2*a2).sum(-1)-p*p, 0))
    y = st*q[..., None]; f = Lam(np.sqrt(np.maximum(n1[..., None]**2+e*e+2*e*n1[..., None]*ct, 1e-18)))+p[..., None]*ct+y+np.log(np.where(y < 1e-6, 1-y, -np.expm1(-2*np.maximum(y, 1e-6))/(2*np.maximum(y, 1e-6))))
    m = f.max(-1, keepdims=True); return m[..., 0]+np.log((np.exp(f-m)*w*2/np.pi*st*st).sum(-1))
worst = (9.,)
for t in range(N):
    n1, n2 = rng.integers(1, 4, 2); e = np.exp(rng.uniform(np.log(.1), np.log(10))); b = np.exp(rng.uniform(np.log(.1), np.log(10)))*rng.uniform(.2, 1, n1+n2); s1, s2 = np.exp(rng.uniform(np.log(.05), np.log(4), 2))
    v = rng.normal(size=(n1+n2, 3)); v *= np.minimum(s2*rng.random((n1+n2, 1)), np.pi/2)/np.linalg.norm(v, axis=1, keepdims=True)
    K = np.concatenate([expq(v[:n1]), expq(-v[:n1]), expq(v[n1:]), expq(-v[n1:])]); bb = np.concatenate([b[:n1], b[:n1], b[n1:], b[n1:]])[:, None]; k = 2*n1
    h, h2 = expq(s1*rng.normal(size=(2, len(K), 3))); R = np.concatenate([mul(G, expq(2*rng.normal(size=3))) for _ in range(4)])[:, None]; con = lambda z: mul(mul(R, z[None]), inv(R))
    F = lambda S: -logZ((bb*inv(S))[..., :k, :].sum(-2), (bb*inv(S))[..., k:, :].sum(-2), e)
    one = np.tile([1., 0, 0, 0], (len(K), 1)); F1, Fh, FK = F(one), F(mul(h2, inv(h))), F(K); m = Fh+FK-F1-F(mul(mul(con(h2), K[None]), inv(con(h)))).mean()
    worst = min(worst, (m/min(Fh-F1, FK-F1), m))
print('trials', N, ' min [F(h,1)+F(1,K)-F(1,1) - int F(h^r,K) dr] / min(costs) = %.5f  (margin %.2e)' % worst)
