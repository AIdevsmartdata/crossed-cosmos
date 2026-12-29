# Section 1: third method for the least action of a vortex (L-BFGS on q/|q|), box (N,N,n,n), start W=1+noise; floating point, not certified.
# Also prints the sum of k(x) on the field found (Section 9 (iv)).  Run: python3 -I least_action_by_lbfgs.py N n seed noise   (needs numpy, scipy)
# The search stops after 8.3 seconds if it has not converged (N=4, n=12): the last digits can then depend on the machine.
import sys,time
import numpy as np
# Fields W on (Z/N)^2 x (Z/n3 x Z/n4), W_mu(x+N e_nu) = Gamma_nu W_mu(x) Gamma_nu^-1, Gamma = (i, j).
def qm(a,b):
    a0,a1,a2,a3=a[...,0],a[...,1],a[...,2],a[...,3]; b0,b1,b2,b3=b[...,0],b[...,1],b[...,2],b[...,3]
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3,a0*b1+a1*b0+a2*b3-a3*b2,a0*b2-a1*b3+a2*b0+a3*b1,a0*b3+a1*b2-a2*b1+a3*b0],-1)
C=np.array([1.,-1,-1,-1])
def qc(a): return a*C
SG=[np.array([1.,1,-1,-1]),np.array([1.,-1,1,-1])]   # conjugation by i, by j
def sh(f,mu,tw=True):
    """f(x+e_mu), with the twist in directions 0,1"""
    g=np.roll(f,-1,axis=mu)
    if tw and mu<2:
        g=g.copy(); s=[slice(None)]*4; s[mu]=-1; g[tuple(s)]=g[tuple(s)]*SG[mu]
    return g
def shb(f,mu,tw=True):
    """f(x-e_mu)"""
    g=np.roll(f,1,axis=mu)
    if tw and mu<2:
        g=g.copy(); s=[slice(None)]*4; s[mu]=0; g[tuple(s)]=g[tuple(s)]*SG[mu]
    return g
def plaq(W,mu,nu):
    return qm(qm(W[mu],sh(W[nu],mu)),qc(qm(W[nu],sh(W[mu],nu))))
PL=[(m,n) for m in range(4) for n in range(m+1,4)]
def action(W,tau):
    """tau: array (n3,n4) of signs"""
    S=0.
    for m,n in PL:
        r=plaq(W,m,n)[...,0]
        S+=np.sum(1-(tau*r if (m,n)==(2,3) else r))
    return S
def grad(W,tau):
    """value and Euclidean gradient of S seen as a multilinear function of the links"""
    G=[np.zeros_like(W[0]) for _ in range(4)]; S=0.
    for m,n in PL:
        a=W[m]; b=sh(W[n],m); c=sh(W[m],n); d=W[n]
        ab=qm(a,b); dc=qm(d,c); P=qm(ab,qc(dc))
        t=(tau[None,None,:,:,None] if (m,n)==(2,3) else 1.0)
        S+=np.sum(1-(t*P[...,:1]))
        # Re(a b c* d*): derivatives = conjugate of the cyclic remainder
        G[m]-=t*qm(dc,qc(b))               # d/da: conj(b c* d*) = d c b*
        G[n]-=shb(t*qm(qc(a),dc),m)        # d/db: a* d c
        G[m]-=shb(t*qm(qc(d),ab),n)        # d/dc: d* a b
        G[n]-=t*qm(ab,qc(c))               # d/dd: a b c*
    return S,G
from scipy.optimize import minimize
N,n,seed,amp=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),float(sys.argv[4])
t0=time.time(); rng=np.random.default_rng(seed); sh_=(4,N,N,n,n,4)
tau=np.ones((n,n)); tau[n//2,n//2]=-1
class Stop(Exception): pass
best=[1e9,None]
def f(z):
    q=z.reshape(sh_); r=np.linalg.norm(q,axis=-1,keepdims=True); W=q/r
    S,G=grad(list(W),tau); G=np.stack(G); G=(G-np.sum(G*W,-1,keepdims=True)*W)/r
    if S<best[0]: best[0]=S; best[1]=W.copy()
    if time.time()-t0>8.3: raise Stop
    return S,G.ravel()
one=np.zeros(sh_); one[...,0]=1; z0=(one+amp*rng.normal(size=sh_)).ravel()
try:
    res=minimize(f,z0,jac=True,method='L-BFGS-B',options=dict(maxiter=20000,maxfun=20000,ftol=1e-15,gtol=1e-7,maxcor=20)); msg=res.message
except Stop: msg='time limit'
W=best[1]; S,G=grad(list(W),tau); G=np.stack(G); g=np.linalg.norm(G-np.sum(G*W,-1,keepdims=True)*W)
K={p:(plaq(list(W),*p)*(tau[None,None,:,:,None] if p==(2,3) else 1))[...,1:] for p in PL}
k=np.sum(K[(0,1)]*K[(2,3)]-K[(0,2)]*K[(1,3)]+K[(0,3)]*K[(1,2)])
mx=max(np.max(np.sqrt(np.maximum(0,2-2*(plaq(list(W),*p)[...,0]*(tau if p==(2,3) else 1))))) for p in PL)
print(f'N={N} n={n} seed={seed} noise={amp}: S={best[0]:.6f} |grad|={g:.1e} sum k={k:.4f} max|1-tauW|={mx:.3f}  2N^2={2*N*N}  ({msg}) {time.time()-t0:.1f}s')
if len(sys.argv)>5: np.savez(sys.argv[5],W=W,tau=tau)
