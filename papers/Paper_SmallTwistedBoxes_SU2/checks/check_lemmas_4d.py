# Identities of Sections 4 and 5: (1) twisted lifting (Section 4); (2) identity (20) and the bound in the proof of Lemma 9; (4) derivative (17) and trace in Lemma 10;
# (5) second moment of the cubic term (Proposition 13, Step 4); (6) formula (23); (7) formula (33) of Lemma 14. (Numbering has no part 3.)
# Run: python3 -I check_lemmas_4d.py   (needs numpy)
import numpy as np, itertools, time
t0 = time.time(); rng = np.random.default_rng(5)
def mul(p, q):
    a, b = p[..., :1], q[..., :1]; v, w = p[..., 1:], q[..., 1:]
    return np.concatenate([a*b-(v*w).sum(-1, keepdims=True), a*w+b*v+np.cross(v, w)], -1)
bar = lambda p: p*np.array([1., -1, -1, -1])
one = np.array([1., 0, 0, 0]); GI = np.array([0., 1, 0, 0]); GJ = np.array([0., 0, 1, 0]); GAM = [GI, GJ, one, one]
unit = lambda q: q/np.linalg.norm(q, axis=-1, keepdims=True)
AD4 = np.array([[1., 1, -1, -1], [1, -1, 1, -1], [1, 1, 1, 1], [1, 1, 1, 1]])      # Ad(Gamma_mu) on quaternions
E = np.eye(4, dtype=int)
class Champ:
    """equivariant field: values f[x] (x in F), and f(x + n e_nu) = z_nu Ad(Gamma_nu) f(x)"""
    def __init__(s, n, val, z=(1, 1, 1, 1)): s.n, s.v, s.z = n, val, z
    def __call__(s, x):
        q = [x[m]//s.n[m] for m in range(4)]; y = tuple(x[m] % s.n[m] for m in range(4)); f = s.v[y].copy()
        for m in range(4):
            if q[m] % 2: f = f*s.z[m]*AD4[m]
        return f
def plaq(W, x, m, k):
    x = np.array(x); return mul(mul(W[m](x), W[k](x+E[m])), bar(mul(W[k](x), W[m](x+E[k]))))
def sites(n): return list(itertools.product(*map(range, n)))
def haar(n): return unit(rng.normal(size=tuple(n)+(4,)))
# (1)
for n in ((2, 3, 2, 3), (1, 1, 2, 2), (1, 2, 1, 3)):
    W = [Champ(n, haar(n)) for _ in range(4)]; U = {}
    for x in sites(n):
        for m in range(4):
            w = W[m](x); U[x, m] = mul(w, GAM[m]) if x[m] == n[m]-1 else w
    err = 0
    for x in sites(n):
        for m in range(4):
            for k in range(m+1, 4):
                xm = tuple((np.array(x)+E[m]) % n); xk = tuple((np.array(x)+E[k]) % n)
                P = mul(mul(U[x, m], U[xm, k]), bar(mul(U[x, k], U[xk, m])))
                z = -1 if (m, k) == (0, 1) and x[0] == n[0]-1 and x[1] == n[1]-1 else 1
                err = max(err, np.abs(z*P-plaq(W, x, m, k)).max())
    print("(1) box", n, ": max deviation zeta U_p - W_p =", f"{err:.1e}")
# (2)
def J(W, n): return sum(((one-W[m](x))**2).sum() for x in sites(n) for m in range(4))
for n, z in (((2, 2, 2, 3), (1, 1, 1, 1)), ((2, 3, 2, 2), (1, 1, -1, 1)), ((1, 2, 3, 2), (1, 1, -1, -1))):
    a = [Champ(n, np.concatenate([np.zeros(n+(1,)), 0.3*(rng.random(n+(3,))-.5)], -1)) for _ in range(4)]
    W = [Champ(n, np.concatenate([np.sqrt(1-(a[m].v**2).sum(-1, keepdims=True)), a[m].v[..., 1:]], -1)) for m in range(4)]
    g = Champ(n, haar(n), z); G = lambda m: Champ(n, np.array([mul(mul(g(x), W[m](x)), bar(g(np.array(x)+E[m]))) for x in sites(n)]).reshape(n+(4,)))
    gW = [G(m) for m in range(4)]; s1 = 0.; ok = True
    for x in sites(n):
        for m in range(4):
            y = np.array(x)+E[m]; de = g(y)-g(x); h = mul(bar(de), g(x)); s1 += W[m](x)[0]*(de**2).sum()+2*(a[m](x)*h)[1:].sum()
            c = rng.normal(); GG = g(x)-c*one; hh = mul(bar(de), GG); ok &= np.linalg.norm(hh[1:]) <= np.linalg.norm(de)*np.linalg.norm(GG)+1e-12
            ok &= np.allclose((h-hh)[1:], (c*bar(de))[1:])
    print("(2) box", n, "z", z, ": J(gW)-J(W) =", f"{J(gW, n)-J(W, n):.10f}", " formula =", f"{s1:.10f}", " bound and shift by m:", bool(ok))
# (4) and (5): matrices
def mats(n):
    F = sites(n); ix = {x: i for i, x in enumerate(F)}; V = len(F); D = np.zeros((V, 4, 3, V, 3)); A = np.zeros_like(D); d2 = []
    def vois(x, m):
        y = list(x); y[m] += 1; s = np.ones(3)
        if y[m] == n[m]: y[m] = 0; s = AD4[m][1:]
        return ix[tuple(y)], s
    for x in F:
        i = ix[x]
        for m in range(4):
            j, s = vois(x, m)
            for c in range(3): D[i, m, c, j, c] += s[c]; D[i, m, c, i, c] -= 1; A[i, m, c, j, c] += s[c]; A[i, m, c, i, c] += 1
            for k in range(m+1, 4):
                jm, sm = vois(x, m); jk, sk = vois(x, k); bb = np.zeros((4, 3, V, 4, 3))
                for c in range(3): bb[0, c, i, m, c] = 1; bb[1, c, jm, k, c] = sm[c]; bb[2, c, jk, m, c] = -sk[c]; bb[3, c, i, k, c] = -1
                d2.append(bb)
    return V, D.reshape(12*V, 3*V), A.reshape(V, 4, 3, 3*V), np.array(d2).reshape(6*V, 4, 3, 12*V)
eps3 = np.zeros((3, 3, 3))
for i, j, k in ((0, 1, 2), (1, 2, 0), (2, 0, 1)): eps3[i, j, k] = 1; eps3[i, k, j] = -1
for n in ((1, 1, 1, 2), (2, 2, 1, 2), (2, 2, 2, 2)):
    V, D, A, d2 = mats(n); G = D.T@D; ev, Q = np.linalg.eigh(G); Gm = Q@np.diag(ev**-.5)@Q.T; u = np.linalg.svd(D)[0][:, 3*V:]
    a = (u@(u.T@rng.normal(size=12*V))).reshape(V, 4, 3); a *= 0.02/np.abs(a).max(); w0 = np.sqrt(1-(a**2).sum(-1))
    # m_a omega = -(1-W0) d omega - (omega_x+omega_y) x a
    L = np.einsum('cbe,xmbj,xme->xmcj', eps3, A, a); ma = (-(1-w0)[..., None, None]*D.reshape(V, 4, 3, 3*V)-L).reshape(12*V, 3*V)
    X = Gm@D.T@ma@Gm; XL = Gm@D.T@(-L.reshape(12*V, 3*V))@Gm; ld = np.linalg.slogdet(np.eye(3*V)+X)[1]
    # numerical derivative
    om = rng.normal(size=(V, 3)); al = (u@rng.normal(size=9*V)).reshape(V, 4, 3); h = 1e-5
    def liens(t):
        b = a+t*al; q = np.concatenate([np.sqrt(1-(b**2).sum(-1, keepdims=True)), b], -1); w = t*om; r = np.linalg.norm(w, axis=-1, keepdims=True); ex = np.concatenate([np.cos(r), np.sinc(r/np.pi)*w], -1)
        out = np.zeros((V, 4, 3)); F = sites(n); ix = {x: i for i, x in enumerate(F)}
        for x in F:
            for m in range(4):
                y = list(x); y[m] += 1; s = np.ones(4)
                if y[m] == n[m]: y[m] = 0; s = AD4[m]
                out[ix[x], m] = mul(mul(ex[ix[x]], q[ix[x], m]), bar(ex[ix[tuple(y)]]*s))[1:]
        return out
    num = (liens(h)-liens(-h))/(2*h); th = al.ravel()-(D+ma)@om.ravel()
    # G0, second moment of the cubic term by sampling
    G0 = max(np.diag(np.linalg.inv(G))); d2s = d2.sum(1).reshape(18*V, 12*V); H = u.T@(d2s.T@d2s)@u; Lc = np.linalg.cholesky(H)
    y = np.linalg.solve(Lc.T, rng.normal(size=(9*V, 20000 if V < 8 else 6000))); aa = u@y; b = np.einsum('pick,ks->pics', d2, aa); da = b.sum(1)
    Qp = sum(np.einsum('cbe,pbs,pes->pcs', eps3, b[:, i], b[:, j]) for i in range(4) for j in range(i+1, 4)); W3 = np.einsum('pcs,pcs->s', da, Qp)
    print("(4) box", n, ": derivative, deviation", f"{np.abs(num.ravel()-th).max():.1e}", "; Tr(linear part) =", f"{np.trace(XL):.1e}", "; |ln det(1+X)| =", f"{abs(ld):.3e}", "<=", f"{abs(np.trace(X))+(X**2).sum():.3e}", "; 0 <= -Tr X quadratic part:", bool(-np.trace(X) >= -1e-12))
    print("(5)    G0 =", f"{G0:.4f}", "; E W3^2 (beta = 1) =", f"{(W3**2).mean():.4f}", "+-", f"{(W3**2).std()/len(W3)**.5:.4f}", "; bound 7776 V G0^2 =", f"{7776*V*G0**2:.1f}", "; mean of W3 =", f"{W3.mean():.4f}")
def formule(n):
    t = 0.
    for a, c in ((0, .5), (.5, 0), (.5, .5)):
        K = [4*np.sin(np.pi*(np.arange(L)+s)/L)**2 for L, s in zip(n, (a, c, 0, 0))]
        t += np.log(K[0][:, None, None, None]+K[1][None, :, None, None]+K[2][None, None, :, None]+K[3][None, None, None, :]).sum()
    return -t
def direct(n):
    V, D, A, d2 = mats(n); d2s = d2.sum(1).reshape(18*V, 12*V); u = np.linalg.svd(D)[0][:, 3*V:]; H = u.T@(d2s.T@d2s)@u
    return .5*np.linalg.slogdet(D.T@D)[1]-.5*np.linalg.slogdet(H)[1]
for n in ((1, 1, 1, 2), (1, 2, 2, 3), (2, 2, 2, 2), (2, 2, 2, 4)): print("(6) box", n, ": deviation", f"{abs(direct(n)-formule(n)):.1e}")
for N, n in ((1, 1), (1, 2), (2, 2)):
    s = 0.; k4 = np.pi*np.arange(2*n)/n
    for a, c in ((0, .5), (.5, 0), (.5, .5)):
        h = 4*((np.sin(np.pi*(np.arange(N)+a)/N)**2)[:, None, None]+(np.sin(np.pi*(np.arange(N)+c)/N)**2)[None, :, None]+(np.sin(k4/2)**2)[None, None, :])
        s += 2*np.log(1/np.tanh(n*np.arcsinh(np.sqrt(h)/2))).sum()
    f = 2*formule((N, N, n, 2*n))-formule((N, N, 2*n, 2*n)); g = 2*direct((N, N, n, 2*n))-direct((N, N, 2*n, 2*n)) if N*N*4*n*n <= 16 else float('nan')
    print(f"(7) N = {N}, n = {n} : coth {s:.10f} ; formula (23) {f:.10f} ; matrices {g:.10f}")
print("time %.1f s" % (time.time()-t0))
