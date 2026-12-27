"""First program of Section 10. Estimates 2 log G_A^+ - log G_B^+ and R_+ on the tori A = l x 2l and B = 2l x 2l.
Gauge fields: independent draws from the SU(2) Wilson measure on the Lx x Ly torus in a tree gauge, no Markov chain. With
P(x,y) = X(x,y) Y(x+1,y) X(x,y+1)^-1 Y(x,y)^-1, X = 1 for x < Lx-1, Y(0,y) = 1 for y < Ly-1, a = X(Lx-1,0), b = Y(0,Ly-1),
the ordered product of the m plaquettes is [a,b]. The pair (a,b) has density K_m([a,b]) (rejection from Haar measure). Then the
plaquettes are drawn one by one from the Wilson weight times K_(k-1)(remaining product), by rejection.
K_k(g) = sum over d of d chi_d(g) (I_d/I_1)^k.
Temporal links: covariant Gaussian proposals and a radial change of variables with bounded Jacobian.
Usage: torus_ratio_radial.py            (tests, less than one minute)
       torus_ratio_radial.py beta l N_A N_B PROCESSES SEED
Words in the output: graine = seed, defaut de G = 2 log G_A^+ - log G_B^+, jauge pure = log(Y_A^2/Y_B), total = R_+, seuil = log(5/2),
ecart-type du log poids = standard deviation of the log weight, part du plus grand poids = share of the largest weight,
log det moyen = mean log determinant, plaquette ... (exacte ...) = mean plaquette and its exact value."""
import sys, numpy as np, multiprocessing as mp, scipy.linalg as sl
from scipy.special import ive, logsumexp
def mul(a, b):
    a0,a1,a2,a3 = np.moveaxis(a,-1,0); b0,b1,b2,b3 = np.moveaxis(b,-1,0)
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3, a0*b1+a1*b0+a2*b3-a3*b2, a0*b2-a1*b3+a2*b0+a3*b1, a0*b3+a1*b2-a2*b1+a3*b0], -1)
def inv(a): return a*np.array([1,-1,-1,-1.])
def haar(n, rng): q = rng.normal(size=(n,4)); return q/np.linalg.norm(q,axis=1)[:,None]
def wilson(n, rng):
    """n unit quaternions with density exp(beta Re U) (Kennedy-Pendleton)."""
    a0 = np.empty(n); r = np.arange(n)
    while len(r):
        x = -np.log(1-rng.random((2,len(r)))); d = (x[0]*np.cos(2*np.pi*rng.random(len(r)))**2+x[1])/beta; ok = (d <= 2) & (rng.random(len(r))**2 <= 1-d/2); a0[r[ok]] = 1-d[ok]; r = r[~ok]
    v = rng.normal(size=(n,3)); return np.concatenate([a0[:,None], v*(np.sqrt(np.maximum(0,1-a0**2))/np.linalg.norm(v,axis=1))[:,None]],1)
G = 8192; TH = np.linspace(0,np.pi,G+1)
def prepare():
    global S, LQ, DD
    DD = np.arange(1, int(12+9*beta**.5)); LQ = np.log(ive(DD,beta)/ive(1,beta)); s = np.sin(TH[1:-1]); S = np.empty((G+1,len(DD))); S[1:-1] = np.sin(TH[1:-1,None]*DD)/s[:,None]; S[0] = DD; S[-1] = DD*(-1.)**(DD+1)
def rapport(k):
    """K_k(theta)/K_k(0) on the grid."""
    if k == 1: return np.exp(beta*(np.cos(TH)-1))
    v = S@(DD*np.exp(k*LQ)); return np.clip(v/v[0],0,1)
def lire(t, q): x = np.arccos(np.clip(q[:,0],-1,1))*(G/np.pi); i = np.minimum(x.astype(int),G-1); f = x-i; return t[i]*(1-f)+t[i+1]*f
def tirer(n, Lx, Ly, rng):
    m = Lx*Ly; a = np.empty((n,4)); b = np.empty((n,4)); r = np.arange(n); t = rapport(m)
    while len(r):
        x, y = haar(len(r),rng), haar(len(r),rng); ok = rng.random(len(r)) < lire(t, mul(mul(x,y),mul(inv(x),inv(y)))); a[r[ok]] = x[ok]; b[r[ok]] = y[ok]; r = r[~ok]
    R = mul(mul(a,b),mul(inv(a),inv(b))); P = np.empty((n,m,4))
    for s in range(m-1):                      # k = m-s plaquettes left, with product R
        t = rapport(m-s-1); r = np.arange(n)
        while len(r):
            p = wilson(len(r),rng); q = mul(inv(p),R[r]); ok = rng.random(len(r)) < lire(t,q); P[r[ok],s] = p[ok]; R[r[ok]] = q[ok]; r = r[~ok]
        R /= np.linalg.norm(R,axis=1)[:,None]
    P[:,m-1] = R; P = P.reshape(n,Ly,Lx,4)[:,:,::-1].transpose(0,2,1,3)     # P[n,x,y]; in each row y the factor x = Lx-1 comes first
    U = np.zeros((n,2,Lx,Ly,4)); U[...,0] = 1; X, Y = U[:,0], U[:,1]; X[:,-1,0] = a; Y[:,0,-1] = b
    for x in range(Lx-1): Y[:,x+1] = mul(P[:,x],Y[:,x])
    for y in range(Ly-1):
        g = P[:,-1,y]
        for x in range(Lx-2,-1,-1): g = mul(g,P[:,x,y])
        X[:,-1,y+1] = mul(inv(g),X[:,-1,y])
    return U, P
def plaq(U): X, Y = U[:,0], U[:,1]; return mul(mul(X, np.roll(Y,-1,1)), mul(inv(np.roll(X,-1,2)), inv(Y)))
def rot(q):
    w,x,y,z = np.moveaxis(q,-1,0); return np.stack([np.stack([1-2*(y*y+z*z),2*(x*y-w*z),2*(x*z+w*y)],-1),np.stack([2*(x*y+w*z),1-2*(x*x+z*z),2*(y*z-w*x)],-1),np.stack([2*(x*z-w*y),2*(y*z+w*x),1-2*(x*x+y*y)],-1)],-2)
def changement(r, a):
    u = np.clip((r-a)/(1-a),0,1); f = np.where(r<=a,r,1-(1-a)*(1-u)**2*(1+u)); h = np.where(r<=a,np.sqrt(np.maximum(0,1-r*r)),(1-u)*np.sqrt((1-a)*(1+u)*(1+f)))
    g = np.divide(f,r,out=np.ones_like(r),where=(r>0)); return h, g, g*g*np.where(r<=a,1/np.maximum(h,1e-100),(1+3*u)/np.sqrt((1-a)*(1+u)*(1+f)))
def poids(U, rng, ns=48):
    """Log of the integral over the temporal links in the hemisphere (unbiased for the integral), and log det."""
    Lx, Ly = U.shape[1:3]; m = Lx*Ly; i = np.arange(m).reshape(Lx,Ly); M = np.zeros((m,3,m,3)); M[np.arange(m),:,np.arange(m),:] = 4*np.eye(3); O = [rot(U[mu]) for mu in (0,1)]; I3 = np.arange(3)
    for mu in (0,1):
        j = np.roll(i,-1,mu).ravel(); R = O[mu].reshape(m,3,3); a = i.ravel(); np.add.at(M,(a[:,None,None],I3[None,:,None],j[:,None,None],I3[None,None,:]),-R); np.add.at(M,(j[:,None,None],I3[None,:,None],a[:,None,None],I3[None,None,:]),-R.transpose(0,2,1))
    M = M.reshape(3*m,3*m); M.flat[::3*m+1] += .1/m; C = sl.cholesky(M,lower=True,overwrite_a=True,check_finite=False); ld = 2*np.log(np.diag(C)).sum()
    z = rng.normal(size=(3*m,ns)); y = sl.solve_triangular(C,z,lower=True,trans='T',check_finite=False).reshape(m,3,ns)/beta**.5; r = np.sqrt((y*y).sum(1)); ok = (r<1).all(0)
    if not ok.any(): return -np.inf, ld
    y, r, z = y[:,:,ok], r[:,ok], z[:,ok]; h, g, jac = changement(r,.7); v = (y*g[:,None]).reshape(Lx,Ly,3,-1); h = h.reshape(Lx,Ly,-1); E = 0
    for mu in (0,1): E = E+((v-np.einsum('xyij,xyjk->xyik',O[mu],np.roll(v,-1,mu)))**2).sum((0,1,2))+((h-np.roll(h,-1,mu))**2).sum((0,1))
    return logsumexp(-ld/2+(z*z).sum(0)/2-np.log(ns)+np.log(jac).sum(0)-beta*E/2), ld
def travail(a):
    (Lx,Ly), n, s = a; rng = np.random.default_rng([graine,Lx,Ly,s]); prepare(); U, P = tirer(n,Lx,Ly,rng); return np.array([(*poids(u,rng), p[...,0].mean()) for u, p in zip(U,P)])
def jauge(m): d = np.arange(1,400); q = ive(d,beta)/ive(1,beta); return np.log((q**m).sum())
def moyenne_plaquette(m, h=1e-4):
    global beta; b = beta; f = []
    for x in (b+h,b-h): d = np.arange(1,400); q = ive(d,x)*np.exp(x)/x*2; f.append(np.log(((q/q[0])**m).sum())/m+np.log(q[0]))
    return (f[0]-f[1])/(2*h)
def lm(w): k = w.max(); e = np.exp(w-k); return k+np.log(e.mean()), e.std(ddof=1)/e.mean()/len(e)**.5
if __name__ == '__main__':
    if len(sys.argv) == 1:
        for beta, Lx, Ly, n in ((3.,2,4,20000),(9.,4,6,6000),(36.,6,12,3000)):
            prepare(); rng = np.random.default_rng(5); U, P = tirer(n,Lx,Ly,rng); m = Lx*Ly; e = abs(plaq(U)-P).max(); w = P[...,0].mean((1,2)); ex = moyenne_plaquette(m)
            hx = U[:,0,0,0]
            for x in range(1,Lx): hx = mul(hx,U[:,0,x,0])
            # exact mean of chi_2(holonomy)^2 = 1 + chi_3: E[chi_3(a)] under K_m([a,b]) is sum_d q_d^m N(d,3,d)/Z with N = 1 for d >= 2 and 0 for d = 1
            q = np.exp(m*LQ); c3 = q[1:].sum()/q.sum(); o = 4*hx[:,0]**2-1; pl = P[...,0]; cor = (pl.std()**2/m)**.5
            print(f'beta {beta:g} tore {Lx}x{Ly} : liens et plaquettes coherents a {e:.1e} ; plaquette {w.mean():.6f} ± {w.std()/n**.5:.6f}, exacte {ex:.6f} ; chi_3 de l holonomie {o.mean():+.4f} ± {o.std()/n**.5:.4f}, exact {c3:+.4f}')
        sys.exit()
    beta, l, NA, NB, NP, graine = float(sys.argv[1]), *map(int,sys.argv[2:]); T = {'A':((l,2*l),NA),'B':((2*l,2*l),NB)}; D = {}
    with mp.get_context('fork').Pool(NP) as pool:
        for k,(t,n) in T.items(): bloc = max(1,min(64,n//NP)); D[k] = np.concatenate(pool.map(travail,[(t,bloc,s) for s in range(n//bloc)],chunksize=1))
    (ga,ea),(gb,eb) = lm(D['A'][:,0]), lm(D['B'][:,0]); y = 2*jauge(2*l*l)-jauge(4*l*l); g = 2*ga-gb; se = (4*ea**2+eb**2)**.5
    print(f"beta {beta:g} l {l} l/racine(beta) {l/beta**.5:.2f} N {len(D['A'])} {len(D['B'])} graine {graine} : defaut de G {g:+.4f} ± {se:.4f} ; jauge pure {y:.5f} ; total {np.log(2)+y+g:.4f} ± {se:.4f} [seuil 0.9163]")
    for k in 'AB': w = D[k][:,0]; e = np.exp(w-w.max()); ld = D[k][:,1]; m = T[k][0][0]*T[k][0][1]; print(f"   {k} : ecart-type du log poids {w.std():.3f}, part du plus grand poids {e.max()/e.sum():.1e}, log det moyen {ld.mean():.3f} variance {ld.var():.3f}, plaquette {D[k][:,2].mean():.6f} ± {D[k][:,2].std()/len(ld)**.5:.6f} (exacte {moyenne_plaquette(m):.6f})")
