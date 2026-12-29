# (1) Gradient descent of S_s from random fields (illustrates Proposition 6, not a proof); (2) on the one-site box, means zero by symmetry (29) and the variance (31)
# by weighted Gaussian sampling, against an explicit bound of 48 times the Gaussian variance; (3) Lemma 12 (variance inequality) on a disc.
# Run: python3 -I check_minima_4d.py   (needs numpy)
import os; os.environ["OMP_NUM_THREADS"] = os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np, time
t0 = time.time(); rng = np.random.default_rng(8)
def mul(p, q):
    a, b, c, d = np.moveaxis(p, -1, 0); e, f, g, h = np.moveaxis(q, -1, 0)
    return np.stack([a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g, a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e], -1)
CJ = np.array([1., -1, -1, -1]); bar = lambda p: p*CJ
AD = np.array([[1., 1, -1, -1], [1, -1, 1, -1], [1, 1, 1, 1], [1, 1, 1, 1]])
def shift(f, m, k=1):
    g = np.roll(f, -k, axis=m); ix = [slice(None)]*g.ndim; ix[m] = -1 if k == 1 else 0; g[tuple(ix)] = g[tuple(ix)]*AD[m]; return g
def qexp(v):
    t = np.linalg.norm(v[..., 1:], axis=-1, keepdims=True); return np.concatenate([np.cos(t), np.sinc(t/np.pi)*v[..., 1:]], -1)
def pas(W, n, sg, eps):                                  # W[m]: n + (trials, 4)
    G = [0.]*4; S = 0.
    for m in range(4):
        for k in range(m+1, 4):
            P = mul(mul(W[m], shift(W[k], m)), bar(mul(W[k], shift(W[m], k))))
            if sg and (m, k) == (2, 3): P[:, :, n[2]-1, n[3]-1] *= -1
            S = S+(1-P[..., 0]).sum((0, 1, 2, 3)); K = P.copy(); K[..., 0] = 0
            for a, b, s in ((m, k, 1), (k, m, -1)):      # xi_a += nabla_b^* K_{ab}, K_{ba} = -K_{ab}
                G[a] = G[a]+s*(shift(mul(mul(bar(W[b]), K), W[b]), b, -1)-K)
    return [mul(qexp(eps*G[m]), W[m]) for m in range(4)], S, sum((g**2).sum((0, 1, 2, 3, 5)) for g in G)
for n, nst in (((1, 1, 1, 1), 120), ((1, 1, 1, 2), 160), ((2, 2, 2, 2), 200)):
    for sg in (0, 1):
        W = [rng.normal(size=n+(12, 4)) for _ in range(4)]; W = [w/np.linalg.norm(w, axis=-1, keepdims=True) for w in W]
        for it in range(nst): W, S, g2 = pas(W, n, sg, .1)
        print("(1)", n, "s =", sg, "sorted final actions:", " ".join(f"{v:.3g}" for v in np.sort(S)), f"; grad^2 max {g2.max():.0e}")
SG = np.array([[1, -1, -1], [-1, 1, -1], [1, 1, 1], [1, 1, 1]]).astype(float)      # sign of colour c in direction m
E = []; PL = [(m, k) for m in range(4) for k in range(m+1, 4)]
for c in range(3):
    D = np.zeros((6, 4))
    for p, (m, k) in enumerate(PL): D[p, m] += 1-SG[k, c]; D[p, k] += SG[m, c]-1
    w, U = np.linalg.eigh(D.T@D); E.append(U[:, w > 1e-9]/np.sqrt(w[w > 1e-9]))
champs = lambda x: np.stack([x[:, c]@E[c].T for c in range(3)], -1)               # (ns, 4, 3)
liens = lambda a: [[a[:, m], a[:, k]*SG[m], -a[:, m]*SG[k], -a[:, k]] for m, k in PL]
def s3(a):
    r = 0.
    for b in liens(a):
        q = [np.concatenate([np.zeros((len(a), 1)), v], -1) for v in b]; c = [q[0], q[0]+q[1], q[0]+q[1]+q[2]]
        r = r+((c[2]+q[3])[:, 1:]*sum(mul(c[j-1], q[j])[:, 1:] for j in (1, 2, 3))).sum(-1)     # imaginary part of the product = cross product
    return r
def s0(a):
    S = 0.; D2 = 0.
    for b in liens(a):
        q = [np.concatenate([np.sqrt(1-(v**2).sum(-1, keepdims=True)), v], -1) for v in b]; S = S+1-mul(mul(q[0], q[1]), mul(q[2], q[3]))[:, 0]; D2 = D2+(sum(b)**2).sum(-1)
    return S, D2
ns = 40000
for be in (30., 100.):
    x = rng.normal(size=(ns, 3, 3))/np.sqrt(be); x = x[(x**2).sum((1, 2)) <= 1.]; a = champs(x)
    S, D2 = s0(a); S3 = s3(a); w = np.exp(-be*S+be*D2/2); w /= w.sum(); h = 1e-4; g = []
    for c in range(3):
        for i in range(3):
            y = x.copy(); y[:, c, i] += h; z = x.copy(); z[:, c, i] -= h; g.append((s3(champs(y))-s3(champs(z)))/2/h)
    moy = lambda f: (w*f).sum(); er = lambda f: np.sqrt((w**2*(f-moy(f))**2).sum())
    ta = max(abs(moy(a[:, m, c]))/er(a[:, m, c]) for m in range(4) for c in range(3) if er(a[:, m, c]) > 1e-9); tg = max(abs(moy(f))/er(f) for f in g)
    v1 = be**2*(moy(S3**2)-moy(S3)**2); vg = .5/be
    print(f"(2) beta {be:.0f}: max |<a_l>|/error {ta:.1f}, max |<d_i S3>|/error {tg:.1f} ; beta<S3> = {be*moy(S3):.5f} +- {be*er(S3):.5f} (leading order -Var = {-vg:.5f}) ; Var_1(beta S3) = {v1:.5f}, Gaussian {vg:.5f}, bound {48*vg:.3f}")
print(f"time {time.time()-t0:.1f} s")
# (3) Lemma 12 in the plane: Var(f) <= (1/lambda) int |grad f|^2, disc |x| <= rho, Psi convex, not quadratic, Hessian >= lambda (minimum taken on the grid)
g = np.linspace(-1, 1, 161); X, Y = np.meshgrid(g, g, indexing='ij'); worst = 0.
for rho in (.3, 1., 3.):
    for _ in range(12):
        x, y = rho*X, rho*Y; m = X**2+Y**2 <= 1; c = rng.normal(size=8); q = 1+rng.random(2)*3
        Psi = q[0]*x*x/2+q[1]*y*y/2+.15*c[0]*np.cos(x+2*y)+.1*c[1]*np.sin(2*x-y)+c[2]*x+c[3]*y+.05*(x+y)**4
        pxx = q[0]-.15*c[0]*np.cos(x+2*y)-.4*c[1]*np.sin(2*x-y)+.6*(x+y)**2; pyy = q[1]-.6*c[0]*np.cos(x+2*y)-.1*c[1]*np.sin(2*x-y)+.6*(x+y)**2
        pxy = -.3*c[0]*np.cos(x+2*y)+.2*c[1]*np.sin(2*x-y)+.6*(x+y)**2; lam = ((pxx+pyy)/2-np.sqrt((pxx-pyy)**2/4+pxy**2))[m].min()
        if lam <= .05: continue
        w = np.where(m, np.exp(-(Psi-Psi[m].min())), 0); w /= w.sum(); f = c[4]*x+c[5]*y+.3*c[6]*x*y+.2*c[7]*(x*x-y**3)
        fx = c[4]+.3*c[6]*y+.4*c[7]*x; fy = c[5]+.3*c[6]*x-.6*c[7]*y*y; v = (w*f*f).sum()-(w*f).sum()**2; worst = max(worst, lam*v/(w*(fx**2+fy**2)).sum())
print(f"(3) Lemma 12 in the plane: max of lambda Var(f)/int|grad f|^2 = {worst:.3f} (bound 1) ; total time {time.time()-t0:.1f} s")
