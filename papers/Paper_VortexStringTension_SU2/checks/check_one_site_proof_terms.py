# Proof of Proposition 16(a), N=1: S_tau(W) >= E(u,theta,frustration) term by term (sites, links, plaquettes) on random fields far from and
# near the vacuum, and the number of frustrated plaquettes is odd.  Run: python3 -I check_one_site_proof_terms.py      (needs numpy)
# The program draws fields for 7 seconds: the number of fields and the minima depend on the machine.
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
def rnd(shape,rng): 
    q=rng.normal(size=shape+(4,)); return q/np.linalg.norm(q,axis=-1,keepdims=True)
def expq(a):
    """a imaginary (...,3) -> unit quaternion"""
    r=np.linalg.norm(a,axis=-1,keepdims=True); s=np.where(r>1e-12,np.sin(r)/np.where(r>1e-12,r,1),1-r*r/6)
    return np.concatenate([np.cos(r),s*a],-1)
def local_actions(W,tau):
    """S_q of (14): a_q + 1/2 sum over sides + 1/4 sum over corners; q=(y3,y4) lower corner"""
    re={p:plaq(W,*p)[...,0] for p in PL}
    ay=np.sum(1-re[(0,1)],axis=(0,1))
    ab={mu:np.sum(1-re[(0,mu)],axis=(0,1))+np.sum(1-re[(1,mu)],axis=(0,1)) for mu in (2,3)}
    aq=np.sum(1-tau*re[(2,3)],axis=(0,1))
    r=lambda f,i,j: np.roll(np.roll(f,-i,0),-j,1)
    Sq=aq+.5*(ab[2]+r(ab[2],0,1)+ab[3]+r(ab[3],1,0))+.25*(ay+r(ay,1,0)+r(ay,0,1)+r(ay,1,1))
    return ay,ab,aq,Sq
t0=time.time(); rng=np.random.default_rng(9); I=np.array([0,1.,0,0]); J=np.array([0,0,1.,0]); Kq=np.eye(4)
def Qm(a,b):
    X=np.zeros(a.shape[:-1]+(4,4))
    for p in range(4):
        for q in range(4):
            for col,e in ((a,I),(b,J)): X[...,p,q]+=np.einsum('...k,k->...',col,qm(qm(Kq[p],e),qc(Kq[q]))[1:])
    return (X+np.swapaxes(X,-1,-2))/2
ms=ml=mp=mt=9; odd=True; minS=9; minE=9; cnt=0
r=lambda f,i,j: np.roll(np.roll(f,-i,0),-j,1)
while time.time()-t0<7:
    n3,n4=rng.integers(2,5,size=2); amp=rng.choice([.1,.4,1.,3.]); tau=np.ones((n3,n4)); 
    k=rng.choice([1,3]); k=min(k,n3*n4-1); ix=rng.choice(n3*n4,size=k if k%2 else 1,replace=False); tau.ravel()[ix]=-1
    W=[expq(amp*rng.normal(size=(1,1,n3,n4,3))) for _ in range(4)]
    chi={m:rng.choice([-1.,1.],size=(n3,n4)) for m in (2,3)}
    for m in (2,3): W[m]=W[m]*chi[m][None,None,:,:,None]
    tau=tau*chi[2]*r(chi[3],1,0)*r(chi[2],0,1)*chi[3]
    ay,ab,aq,Sq=local_actions(W,tau); S=action(W,tau)
    A=qm(W[0][0,0],np.broadcast_to(I,(n3,n4,4))); B=qm(W[1][0,0],np.broadcast_to(J,(n3,n4,4)))
    w,v=np.linalg.eigh(Qm(A[...,1:],B[...,1:])); u=(w[...,3]-w[...,2])/2; f=v[...,:,3]
    ms=min(ms,(ay-2*(1-u*u)**2).min()); th={}; ep={}
    for m,(i,j) in ((2,(1,0)),(3,(0,1))):
        V0=np.sum(f*qm(W[m][0,0],r(f,i,j)),-1); ep[m]=np.where(V0>=0,1.,-1.); th[m]=np.arccos(np.clip(np.abs(V0),0,1))
        ml=min(ml,(ab[m]-2*u*r(u,i,j)*np.sin(th[m])**2).min())
    T=th[2]+r(th[3],1,0)+r(th[2],0,1)+th[3]; e=ep[2]*r(ep[3],1,0)*r(ep[2],0,1)*ep[3]; fr=tau*e<0
    odd&=int(fr.sum())%2==1; mp=min(mp,(aq-np.where(fr,2-2*np.sin(np.minimum(T,np.pi)/2)**2,0)).min())
    E=np.sum(2*(1-u*u)**2)+sum(np.sum(2*u*r(u,*d)*np.sin(th[m])**2) for m,d in ((2,(1,0)),(3,(0,1))))+np.sum((2-2*np.sin(np.minimum(T,np.pi)/2)**2)[fr])
    mt=min(mt,S-E); minS=min(minS,S); minE=min(minE,E); cnt+=1
print(f'{cnt} fields: min(site-bound)={ms:.2e}  min(link-bound)={ml:.2e}  min(plaquette-bound)={mp:.2e}  min(S-E)={mt:.2e}  frustrated number always odd: {odd}  min S={minS:.4f}  min E={minE:.4f}')
