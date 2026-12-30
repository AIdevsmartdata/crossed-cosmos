"""Random test of Lemma 4 (one integrated link).  usage: python one_link.py SEED TRIALS
Left side: average over r of Lambda(|sum b_j h'_j^r K_j (h_j^r)^-1|), by a rotation design (60 icosahedral rotations, 8 random copies).
Lower bounds: Lambda((a+c-b)_+) and Lambda(a)+Lambda(c)-Lambda(b).  Also shows that the condition "c real" is needed for the second one."""
import sys, itertools
import numpy as np
from scipy.special import ive
def Lam(t): t = np.maximum(t, 1e-9); return np.log(2*ive(1, t)/t) + t
def mul(p, q):
    a, b, c, d = np.moveaxis(p, -1, 0); e, f, g, h = np.moveaxis(q, -1, 0)
    return np.stack([a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g, a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e], -1)
def inv(q): return q*np.array([1, -1, -1, -1.])
def expq(v): r = np.linalg.norm(v, axis=-1, keepdims=True); return np.concatenate([np.cos(r), np.sinc(r/np.pi)*v], -1)
def icosahedral():
    ph = (1+5**.5)/2; G = [np.array(s)/2 for s in itertools.product((1, -1), repeat=4)]
    for i in range(4):
        for s in (1, -1): e = np.zeros(4); e[i] = s; G.append(e)
    for p in itertools.permutations(range(4)):
        if sum(p[i] > p[j] for i in range(4) for j in range(i+1, 4)) % 2 == 0:
            for s in itertools.product((1, -1), repeat=3):
                v = np.zeros(4)
                for i, x in enumerate((ph/2*s[0], .5*s[1], s[2]/(2*ph), 0.)): v[p[i]] = x
                G.append(v)
    G = np.array(G); return G[G @ np.array([1, .1, .01, .001]) > 0]
rng = np.random.default_rng(int(sys.argv[1])); N = int(sys.argv[2]); G = icosahedral(); assert len(G) == 60
for real in (True, False):
    strong = weak = 9.
    for t in range(N):
        k = int(rng.integers(2, 7)); b = np.exp(rng.uniform(np.log(.1), np.log(30)))*rng.uniform(.2, 1, k); s = np.exp(rng.uniform(np.log(.03), np.log(4), 3))
        h, h2, K = [expq(x*rng.normal(size=(k, 3))) for x in s]
        C = (b[:, None]*K).sum(0); c = np.linalg.norm(C); g = inv(C)/c if real else expq(3*rng.normal(size=3)); K = mul(K, g[None])
        R = np.concatenate([mul(G, expq(2*rng.normal(size=3))) for _ in range(8)])[:, None]
        con = lambda x: mul(mul(R, x[None]), inv(R))
        left = Lam(np.linalg.norm((b[:, None]*mul(mul(con(h2), K[None]), inv(con(h)))).sum(1), axis=-1)).mean()
        a = np.linalg.norm((b[:, None]*mul(h2, inv(h))).sum(0)); B = b.sum()
        strong = min(strong, left-Lam(max(a+c-B, 0))); weak = min(weak, (left-Lam(a)-Lam(c)+Lam(B))/min(Lam(B)-Lam(a), Lam(B)-Lam(c)))
    print('c real  ' if real else 'c random', 'trials', N, ' min[left - Lambda((a+c-b)_+)] = %.2e   min[left - Lambda(a) - Lambda(c) + Lambda(b)]/min(costs) = %.4f' % (strong, weak))
