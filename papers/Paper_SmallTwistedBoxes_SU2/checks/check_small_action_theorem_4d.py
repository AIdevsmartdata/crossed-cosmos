# Identities and inequalities behind Theorem 8, on arbitrary twisted fields, s = 0 and 1: (1) holonomy and (14); (2) Lemma 4(a); (3) identity (9) and Lemma 4(b);
# (4) identity (12); (5) bound (11); (6) bounds (13) and (15) of Lemma 5; (7) trial values for the constants of Lemma 5 (not a bound over all fields).
# Run: python3 -I check_small_action_theorem_4d.py   (needs numpy)
import os; os.environ["OMP_NUM_THREADS"] = os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np, itertools, time
t0 = time.time(); rng = np.random.default_rng(11)
def mul(p, q):
    a, b = p[..., :1], q[..., :1]; v, w = p[..., 1:], q[..., 1:]
    return np.concatenate([a*b-(v*w).sum(-1, keepdims=True), a*w+b*v+np.cross(v, w)], -1)
CJ = np.array([1., -1, -1, -1]); bar = lambda p: p*CJ
one = np.array([1., 0, 0, 0]); AD = np.array([[1., 1, -1, -1], [1, -1, 1, -1], [1, 1, 1, 1], [1, 1, 1, 1]])
GAM = [np.array([0., 1, 0, 0]), np.array([0., 0, 1, 0]), one, one]
unit = lambda q: q/np.linalg.norm(q, axis=-1, keepdims=True)
def shift(f, m, k=1):                       # f(x + k e_m), k = +1 or -1, quaternion values
    g = np.roll(f, -k, axis=m).copy(); ix = [slice(None)]*g.ndim; ix[m] = -1 if k == 1 else 0; g[tuple(ix)] = g[tuple(ix)]*AD[m]; return g
def qexp(v):
    t = np.linalg.norm(v[..., 1:], axis=-1, keepdims=True); return np.concatenate([np.cos(t), np.sinc(t/np.pi)*v[..., 1:]], -1)
class Champ:
    def __init__(s, n, W, sg=0):
        s.n, s.W, s.sg = n, W, sg; s.eps = np.ones(n+(1,))
        if sg: s.eps[:, :, n[2]-1, n[3]-1] = -1.
        s.P = {}
        for m in range(4):
            for k in range(4):
                if m != k:
                    q = mul(mul(W[m], shift(W[k], m)), bar(mul(W[k], shift(W[m], k)))); s.P[m, k] = q*(s.eps if {m, k} == {2, 3} else 1.)
        s.K = {c: np.concatenate([np.zeros(n+(1,)), p[..., 1:]], -1) for c, p in s.P.items()}
    def S(s): return sum((1-s.P[m, k][..., 0]).sum() for m in range(4) for k in range(m+1, 4))
    def tau(s, f, m): return mul(mul(s.W[m], shift(f, m)), bar(s.W[m]))
    def taui(s, f, m): return shift(mul(mul(bar(s.W[m]), f), s.W[m]), m, -1)
    def na(s, f, m): return s.tau(f, m)-f
    def nas(s, f, m): return s.taui(f, m)-f
dot = lambda f, g: (f*g).sum()
im = lambda n: np.concatenate([np.zeros(n+(1,)), rng.normal(size=n+(3,))], -1)
nor = lambda f: np.linalg.norm(f, axis=-1)
haar = lambda n: [unit(rng.normal(size=n+(4,))) for _ in range(4)]
def proche(n, amp, z=(1, 1)):                # g . W(small noise), g arbitrary in G_z
    a = [amp*im(n) for _ in range(4)]; W = [qexp(b) for b in a]; g = unit(rng.normal(size=n+(4,)))
    out = []
    for m in range(4):
        gs = shift(g, m)
        if m >= 2 and z[m-2] < 0: ix = [slice(None)]*5; ix[m] = -1; gs = gs.copy(); gs[tuple(ix)] *= -1
        out.append(mul(mul(g, W[m]), bar(gs)))
    return out
boites = [(1, 1, 1, 1), (1, 1, 1, 2), (1, 1, 2, 3), (2, 2, 2, 2), (2, 2, 2, 3), (2, 2, 3, 5), (3, 3, 3, 4), (4, 4, 4, 5)]
e = dict.fromkeys(range(1, 7), 0.); r3 = 0.; r5 = 0.; r6 = 0.; r6b = 0.; nb = 0
for n in boites:
    for sg in (0, 1):
        for W in (haar(n), proche(n, .3), proche(n, .05, (-1, 1))):
            C = Champ(n, W, sg); K = C.K; nb += 1; f, h = im(n), im(n)
            for m in range(4):                                                              # (1)
                e[1] = max(e[1], abs(dot(C.tau(f, m), C.tau(h, m))-dot(f, h))/n[2]/n[3]/n[0]**2, np.abs(C.taui(C.tau(f, m), m)-f).max())
                g = f; L = np.broadcast_to(one, n+(4,)); w = W[m]
                for _ in range(n[m]): g = C.tau(g, m); L = mul(L, w); w = shift(w, m)
                O = mul(L, GAM[m]); e[1] = max(e[1], np.abs(g-mul(mul(O, f), bar(O))).max())
                if m == 0: O1 = O
                if m == 1: O2 = O
            xi = [im(n) for _ in range(4)]; t = 1e-4                                         # (2)
            Sp, Sm = [Champ(n, [mul(qexp(s*xi[m]), W[m]) for m in range(4)], sg).S() for s in (t, -t)]
            dS = -sum(dot(xi[m], C.nas(K[m, k], k)) for m in range(4) for k in range(4) if k != m)
            e[2] = max(e[2], abs((Sp-Sm)/2/t-dS)/max(1, abs(dS)))
            nK = sum(dot(q, q) for m in range(4) for k in range(m+1, 4) for r in range(4) for q in [C.na(K[m, k], r)])   # (3),(4)
            DK = 0.; X = 0.
            for m, k, r in itertools.combinations(range(4), 3):
                P = C.P; Q = [C.tau(P[k, r], m), P[m, r], C.tau(P[m, k], r), bar(P[k, r]), bar(C.tau(P[m, r], k)), bar(P[m, k])]
                prod = Q[0]
                for q in Q[1:]: prod = mul(prod, q)
                e[3] = max(e[3], np.abs(prod-one).max())
                D = C.na(K[k, r], m)+C.na(K[r, m], k)+C.na(K[m, k], r); DK += dot(D, D)
                e[3] = max(e[3], np.abs(D-sum(np.concatenate([0*q[..., :1], q[..., 1:]], -1) for q in Q)).max())
                ok = np.all([q[..., 0] >= 0 for q in Q], axis=0); den = sum((q[..., 1:]**2).sum(-1) for q in Q)
                if ok.any(): r3 = max(r3, (nor(D)[ok]/den[ok]).max())
                for a, b, c in ((m, k, r), (k, r, m), (r, m, k)):
                    com = C.taui(C.tau(K[b, c], a), b)-C.tau(C.taui(K[b, c], b), a); X += dot(K[c, a], com)
                    bd = 2*nor(shift(K[a, b], b, -1))*nor(shift(shift(K[b, c], b, -1), a)); r5 = max(r5, (nor(com)/np.maximum(bd, 1e-300)).max())
            Ds = sum(dot(q, q) for m in range(4) for q in [sum(C.nas(K[k, m], k) for k in range(4) if k != m)])
            e[4] = max(e[4], abs(nK-DK-Ds+2*X)/nK)
            ac = nor(mul(O1, O2)+mul(O2, O1)); R = np.zeros(n); q = np.sqrt(np.maximum(0, 2-2*C.P[0, 1][..., 0]))        # (6)
            for i in range(n[0]):
                for j in range(n[1]): R += np.roll(np.roll(q, -i, 0), -j, 1)
            r6 = max(r6, (ac/np.maximum(R, 1e-300)).max()); v = im(n)
            mv = nor(mul(mul(O1, v), bar(O1))-v)**2+nor(mul(mul(O2, v), bar(O2))-v)**2; good = ac <= .5
            if good.any(): r6b = max(r6b, (nor(v)[good]**2/mv[good]).max())
print(f"{nb} fields, boxes {boites}")
print(f"(1) orthogonality and holonomy: max deviation {e[1]:.1e}\n(2) derivative of the action: max relative deviation {e[2]:.1e}")
print(f"(3) product of the six faces and sum of imaginary parts: max deviation {e[3]:.1e} ; max |DK| / sum |K|^2 = {r3:.3f} (bound 5)")
print(f"(4) identity (12): max relative deviation {e[4]:.1e}\n(5) max commutator ratio: {r5:.6f} (bound 1)")
print(f"(6) max rectangle ratio: {r6:.6f} (bound 1) ; max |v|^2 / sum = {r6b:.4f} (bound 0.5)")
# (7) matrix of nabla* nabla on F^0
def lap(C):
    n = C.n; V = int(np.prod(n)); M = np.zeros((3*V, 3*V)); 
    for j in range(3*V):
        b = np.zeros(3*V); b[j] = 1; f = np.concatenate([np.zeros(n+(1,)), b.reshape(n+(3,))], -1)
        g = sum(2*f-C.tau(f, m)-C.taui(f, m) for m in range(4)); M[:, j] = g[..., 1:].reshape(-1)
    return M
for n in ((1, 1, 1, 2), (1, 1, 2, 4), (2, 2, 2, 3), (2, 2, 3, 4), (3, 3, 3, 3)):
    N = n[0]; txt = []
    for amp in (0., .02, .1, .2):
        C = Champ(n, proche(n, amp, (-1, 1))); w, U = np.linalg.eigh(lap(C)); f = U[:, 0].reshape(n+(3,)); 
        l4 = ((f**2).sum(-1)**2).sum()**.25/np.sqrt(w[0]); txt.append(f"S={C.S():.2g}: {1/np.sqrt(w[0])/N:.3f}, {l4:.3f}")
    print("(7)", n, " max |phi|_2/(N|nabla phi|_2), and |phi|_4/|nabla phi|_2 at the lowest mode:", " ; ".join(txt))
print(f"time {time.time()-t0:.1f} s")
