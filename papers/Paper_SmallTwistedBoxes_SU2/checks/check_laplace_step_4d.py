# Proposition 13 and Lemma 7: (1) Lemma 7(a); (2) bound on the cubic tensor used for (31); (3) Lemma 7(c); (4) count of links and crude bound of Step 1;
# (5) coefficient kappa of 1/beta in log Y - N(Lambda,beta) by Gaussian sampling (exact values: check_wick_coefficient_4d.py); (6) colour symmetry (29).
# Run: python3 -I check_laplace_step_4d.py   (needs numpy)
import os; os.environ["OMP_NUM_THREADS"] = os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np, itertools, time
t0 = time.time(); rng = np.random.default_rng(3)
SG = np.array([[1, -1, 1, 1], [-1, 1, 1, 1], [-1, -1, 1, 1]])          # sign of colour c in direction m
def mul(p, q):
    a, b = p[..., :1], q[..., :1]; v, w = p[..., 1:], q[..., 1:]
    return np.concatenate([a*b-(v*w).sum(-1, keepdims=True), a*w+b*v+np.cross(v, w)], -1)
CJ = np.array([1., -1, -1, -1])
class Boite:
    def __init__(s, n):
        s.n = n; s.V = V = int(np.prod(n)); s.X = list(itertools.product(*map(range, n))); ix = {x: i for i, x in enumerate(s.X)}
        s.sh = np.zeros((4, V), int); s.sg = np.ones((4, 3, V))         # x+e_m: site index, sign of the colour
        for i, x in enumerate(s.X):
            for m in range(4):
                y = list(x); y[m] += 1
                if y[m] == n[m]: y[m] = 0; s.sg[m, :, i] = SG[:, m]
                s.sh[m, i] = ix[tuple(y)]
        s.pl = [(i, m, k) for m in range(4) for k in range(m+1, 4) for i in range(V)]
        s.B = np.zeros((3, 4, 6*V, 4*V)); s.d0 = np.zeros((3, 4*V, V))  # b_1..b_4 per colour; d on functions
        for c in range(3):
            for p, (i, m, k) in enumerate(s.pl):
                s.B[c, 0, p, m*V+i] = 1; s.B[c, 1, p, k*V+s.sh[m, i]] = s.sg[m, c, i]
                s.B[c, 2, p, m*V+s.sh[k, i]] = -s.sg[k, c, i]; s.B[c, 3, p, k*V+i] = -1
            for m in range(4):
                for i in range(V): s.d0[c, m*V+i, i] -= 1; s.d0[c, m*V+i, s.sh[m, i]] += s.sg[m, c, i]
        s.e = []; s.th = 0.
        for c in range(3):
            D = s.B[c].sum(0); w, U = np.linalg.eigh(D.T@D); k = w > 1e-9; assert k.sum() == 3*V; s.e.append(U[:, k]/np.sqrt(w[k]))
            L = s.d0[c].T@s.d0[c]; s.th = max(s.th, np.diag(np.linalg.inv(L)).max())
    def links(s, x): return np.stack([s.e[c]@x[c] for c in range(3)], -1)                 # x[c]: 3V coordinates -> a (4V,3)
    def bs(s, a): return np.stack([np.stack([s.B[c, j]@a[:, c] for c in range(3)], -1) for j in range(4)])
    def S0(s, a):
        b = s.bs(a); q = np.concatenate([np.sqrt(1-(b**2).sum(-1, keepdims=True)), b], -1); P = mul(mul(q[0], q[1]), mul(q[2], q[3])); return .5*(((P-[1, 0, 0, 0])**2).sum()), P, b
    def S3(s, a):
        b = s.bs(a); return (b.sum(0)*sum(np.cross(b[i], b[j]) for i in range(4) for j in range(i+1, 4))).sum()
    def logJ(s, a):
        V = s.V; W0 = np.sqrt(1-(a**2).sum(-1)); M = np.zeros((12*V, 3*V)); idx = lambda l, c: 3*l+c      # (d+L_a) omega = W0 d omega - (omega(x)+omega(x+e)) x a
        for m in range(4):
            for i in range(V):
                l = m*V+i; j = s.sh[m, i]; A = np.array([[0, a[l, 2], -a[l, 1]], [-a[l, 2], 0, a[l, 0]], [a[l, 1], -a[l, 0], 0]])     # omega x a = A omega
                for c in range(3):
                    M[idx(l, c), 3*i+c] -= W0[l]; M[idx(l, c), 3*j+c] += W0[l]*s.sg[m, c, i]
                M[3*l:3*l+3, 3*i:3*i+3] -= A; M[3*l:3*l+3, 3*j:3*j+3] -= A*s.sg[m, :, i]
        d = np.zeros((12*V, 3*V))
        for c in range(3): d[c::3, c::3] = s.d0[c]
        return np.linalg.slogdet(np.linalg.solve(d.T@d, d.T@M))[1]-np.log(W0).sum()
for n in ((1, 1, 1, 1), (1, 1, 1, 2), (1, 1, 2, 2), (1, 1, 2, 4), (2, 2, 2, 2), (2, 2, 2, 3)):
    b = Boite(n); V = b.V; r1 = 0; rs = []
    for _ in range(20):                                                                                    # (1)
        a = b.links(rng.normal(size=(3, 3*V))); a *= rng.choice([1/500, .05])/((a**2).sum(-1)**2).sum()**.25; S, P, B = b.S0(a)
        r1 = max(r1, (np.linalg.norm(P-np.concatenate([np.ones((6*V, 1)), B.sum(0)], -1), axis=-1)/(B**2).sum((0, 2))).max()); rs.append(S/(B.sum(0)**2).sum())
    E = [np.stack([b.B[c, j]@b.e[c] for j in range(4)]) for c in range(3)]; M = np.zeros((3*V,)*3)           # (2) M(x1,x2,x3) = S3
    for p, sgn in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((2, 1, 0), -1), ((1, 0, 2), -1)):
        c, u, v = p; D = E[c].sum(0); T = sum(np.einsum('pj,pk->pjk', E[u][i], E[v][i+1:].sum(0)) for i in range(3)); T = (D.T@T.reshape(6*V, -1)).reshape((3*V,)*3)
        M += sgn*np.transpose(T, np.argsort(p))
    x = rng.normal(size=(3, 3*V)); assert abs(np.einsum('ijk,i,j,k', M, *x)-b.S3(b.links(x))) < 1e-8*(1+np.abs(M).sum())
    inj = 0
    for _ in range(6):
        y = [v/np.linalg.norm(v) for v in rng.normal(size=(3, 3*V))]
        for _ in range(60):
            for c in range(3):
                z = [M@y[2]@y[1], (y[0]@M.reshape(3*V, -1)).reshape(3*V, 3*V)@y[2], y[1]@(y[0]@M.reshape(3*V, -1)).reshape(3*V, 3*V)][c]; y[c] = z/max(np.linalg.norm(z), 1e-300)
        inj = max(inj, np.einsum('ijk,i,j,k', M, *y))
    mix = max(np.linalg.norm(np.moveaxis(M, c, 0).reshape(3*V, -1), 2) for c in range(3)); T2 = (M**2).sum()/6
    h = 1e-3; rh = []                                                                                       # (3)
    for _ in range(10):
        a = b.links(rng.normal(size=(3, 3*V))); a *= .05/np.sqrt((b.bs(a).sum(0)**2).sum()); w = b.links(rng.normal(size=(3, 3*V))); w /= np.sqrt((b.bs(w).sum(0)**2).sum())
        rh.append((b.S0(a+h*w)[0]+b.S0(a-h*w)[0]-2*b.S0(a)[0])/h**2)
    a = b.links(rng.normal(size=(3, 3*V)))*.05; q = np.array([1, -1, -1]); sy = abs(b.S0(a)[0]-b.S0(a*q)[0])+abs(b.S3(a)-b.S3(a*q))   # (6)
    k3 = (M**2).sum()/2; k4 = []; kJ = []; ns = 1500 if V < 5 else (300 if V < 10 else 60); h = .02          # (5)
    for _ in range(ns):
        a = b.links(rng.normal(size=(3, 3*V))); q2 = (b.bs(a).sum(0)**2).sum(); k4.append((b.S0(h*a)[0]+b.S0(-h*a)[0]-h*h*q2)/2/h**4); kJ.append((b.logJ(h*a)+b.logJ(-h*a))/2/h**2)
    k = k3-np.mean(k4)+np.mean(kJ); er = np.std(np.array(kJ)-np.array(k4))/np.sqrt(ns)
    print(n, f"(1) max {r1:.3f} (2.1), S0/|da|^2 in [{min(rs):.3f},{max(rs):.3f}] ; (2) theta {b.th:.3f}, |T|^2/V {T2/V:.3f}, bound {1296*b.th**2:.0f}, |M|_HS {np.sqrt(6*T2):.2f}, |M|_12|3 {mix:.2f}, |M|_inj {inj:.3f} ; (3) second derivative in [{min(rh):.3f},{max(rh):.3f}] ; (6) {sy:.0e} ; (5) kappa {k:.3f} +- {er:.3f} = {k3:.3f} - {np.mean(k4):.3f} + {np.mean(kJ):.3f}, kappa/V {k/V:.3f}")
for n in ((1, 1, 1, 1), (1, 1, 2, 3), (2, 2, 2, 2), (2, 2, 3, 5), (3, 3, 4, 6), (4, 4, 4, 9)):                 # (4)
    V = int(np.prod(n)); pls = set(); cnt = 0; ok = True
    arbre = lambda y, k: all(y[r] == 0 for r in range(k+1, 4))
    for x in itertools.product(*map(range, n)):
        for m in range(4):
            if x[m] <= n[m]-2 and any(x[k] > 0 for k in range(m+1, 4)):
                k = max(r for r in range(m+1, 4) if x[r] > 0); y = list(x); y[k] -= 1; z = list(y); z[m] += 1; cnt += 1; pls.add((tuple(y), m, k)); ok &= arbre(y, k) and arbre(z, k) and all(0 <= z[r] < n[r] for r in range(4))
    print("(4)", n, "links", cnt, "formula", 3*V+1-sum(V//q for q in n), "distinct plaquettes", len(pls) == cnt, "other links in the forest and in the box", ok, " number >= 3V-4V/N:", cnt >= 3*V-4*V/n[0])
th = np.linspace(0, np.pi, 200001); I = lambda be: 2/np.pi*np.trapezoid(np.sin(th)**2*np.exp(-be*(1-np.cos(th))), th)
print("(4) max of beta^{3/2} I(beta):", max(be**1.5*I(be) for be in np.geomspace(.1, 1e5, 60)).round(4), " ; constant in the bound on N:", round(3*np.log(2*np.pi**2)-4.5*np.log(2*np.pi)+3*np.log(16), 4))
print(f"time {time.time()-t0:.1f} s")
