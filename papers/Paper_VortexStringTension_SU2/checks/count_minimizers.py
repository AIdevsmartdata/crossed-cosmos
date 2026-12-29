# Section 9, "A measurement": the number of minimizers per position of the vortex for N=2, n=6 (16): random starts, L-BFGS, classes by complete invariants.
# Run several passes on one database: python3 -I count_minimizers.py seed database   (seed = 0..5; needs numpy, scipy). Read only your own database (pickle).
# Each pass runs for about 8 seconds: the number of draws depends on the machine.
import sys,time,pickle,os
import numpy as np
from scipy.optimize import minimize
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
def local_actions(W,tau):
    """S_q of (14): a_q + 1/2 sum over sides + 1/4 sum over corners; q=(y3,y4) lower corner"""
    re={p:plaq(W,*p)[...,0] for p in PL}
    ay=np.sum(1-re[(0,1)],axis=(0,1))
    ab={mu:np.sum(1-re[(0,mu)],axis=(0,1))+np.sum(1-re[(1,mu)],axis=(0,1)) for mu in (2,3)}
    aq=np.sum(1-tau*re[(2,3)],axis=(0,1))
    r=lambda f,i,j: np.roll(np.roll(f,-i,0),-j,1)
    Sq=aq+.5*(ab[2]+r(ab[2],0,1)+ab[3]+r(ab[3],1,0))+.25*(ay+r(ay,1,0)+r(ay,0,1)+r(ay,1,1))
    return ay,ab,aq,Sq
G=[np.array([0,1.,0,0]),np.array([0,0,1.,0])]
def poly(W):
    out=[]; N=W[0].shape[0]
    for nu in (0,1):
        P=W[nu]; X=W[nu]
        for s in range(1,N): X=sh(X,nu); P=qm(P,X)
        out.append(qm(P,np.broadcast_to(G[nu],P.shape)))
    return out
N,n,seed,fn=2,6,int(sys.argv[1]),sys.argv[2]; t0=time.time(); sh_=(4,N,N,n,n,4); tau=np.ones((n,n)); tau[n//2,n//2]=-1
def f(z):
    q=z.reshape(sh_); r=np.linalg.norm(q,axis=-1,keepdims=True); W=q/r
    S,G=grad(list(W),tau); G=np.stack(G); G=(G-np.sum(G*W,-1,keepdims=True)*W)/r
    return S,G.ravel()
def inv(W,c):
    O=poly(W); PP=[plaq(W,*p)*(tau[None,None,:,:,None] if p==(2,3) else 1) for p in PL]; X=PP+O
    out=[a[...,0] for a in X]+[np.sum(a[...,1:]*b[...,1:],-1) for i,a in enumerate(X) for b in X[i+1:]]
    out+=[np.sum(a[...,1:]*np.cross(b[...,1:],d[...,1:]),-1) for a,b,d in ((X[6],X[7],X[5]),(X[6],X[7],X[0]),(X[1],X[2],X[5]),(X[1],X[2],X[6]))]
    return np.stack([np.roll(np.roll(a,n//2-c[0],2),n//2-c[1],3) for a in out])
db=pickle.load(open(fn,'rb')) if os.path.exists(fn) else []
one=np.zeros(sh_); one[...,0]=1; k=0
while time.time()-t0<8.2:
    rng=np.random.default_rng(1000*seed+k); k+=1
    res=minimize(f,(one+rng.choice([.3,.6,1.])*rng.normal(size=sh_)).ravel(),jac=True,method='L-BFGS-B',options=dict(maxiter=3000,maxfun=3000,ftol=1e-15,gtol=1e-8,maxcor=20))
    if res.fun>6.678: continue
    q=res.x.reshape(sh_); W=list(q/np.linalg.norm(q,axis=-1,keepdims=True)); ay,ab,aq,Sq=local_actions(W,tau); c=np.unravel_index(Sq.argmax(),Sq.shape); v=inv(W,c)
    for e in db:
        if np.abs(e[0]-v).max()<3e-3: e[1]+=1; break
    else: db.append([v,1,W,res.fun])
pickle.dump(db,open(fn,'wb')); print('draws',sum(e[1] for e in db),' classes',len(db),' sizes',sorted([e[1] for e in db],reverse=True))
