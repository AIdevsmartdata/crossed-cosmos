# Charge by projection, proof of Lemma 18 (Section 9 (iv)): (a) constant abelian field, charge of a cell theta12 theta34/(2 pi^2);
# (b) small random field in one cell, q compared with (K12.K34-K13.K24+K14.K23)/(2 pi^2).
# Run: python3 -I check_charge_by_projection.py      (needs numpy)
"""Fibre at x: image of the spectral projector P(x) (eigenvalue close to 1) of M(x)_{uu'}=c(x-u)c(x-u')T(u,u'), u,u' corners of the cell."""
import numpy as np, itertools, time
t0=time.time()
c=lambda t:np.cos(.5*np.pi*np.abs(t))      # c(t)^2+c(1-t)^2=1; continuous, smooth in each cell (fast quadrature)
cor=np.array(list(itertools.product((0,1),repeat=4)))
PA=[np.eye(2,dtype=complex),np.array([[1j,0],[0,-1j]]),np.array([[0,1],[-1,0]],complex),np.array([[0,1j],[1j,0]])]  # 1,i,j,k
def mat(q): return sum(q[a]*PA[a] for a in range(4))
def transports(W):
    """W(mu,x) -> 2x2 matrix; T(u,u'): canonical path (axes 1,2,3,4 in this order) from the smaller to the larger corner, inverse otherwise."""
    T=np.zeros((16,2,16,2),complex)
    for a in range(16):
        T[a,:,a,:]=np.eye(2)
        for b in range(a+1,16):
            x=cor[a].copy();m=np.eye(2,dtype=complex)
            for mu in range(4):
                d=cor[b][mu]-x[mu]
                if d==1: m=m@W(mu,tuple(x));x[mu]+=1
                elif d==-1: x[mu]-=1;m=m@W(mu,tuple(x)).conj().T
            T[a,:,b,:]=m;T[b,:,a,:]=m.conj().T
    return T.reshape(32,32)
def charge(W,ng=5,h=2e-4):
    T=transports(W);xg,wg=np.polynomial.legendre.leggauss(ng);xg=(xg+1)/2;wg=wg/2
    pts=np.array(list(itertools.product(xg,repeat=4)));w=np.prod(np.array(list(itertools.product(wg,repeat=4))),1)
    def P(X):
        D=np.prod(c(X[:,None,:]-cor[None]),-1);D=np.repeat(D,2,1)
        ev,V=np.linalg.eigh(D[:,:,None]*T[None]*D[:,None,:]);V=V[:,:,-2:]
        return V@V.conj().transpose(0,2,1),ev
    P0,ev=P(pts);dP=[(P(pts+h*np.eye(4)[m])[0]-P(pts-h*np.eye(4)[m])[0])/(2*h) for m in range(4)]
    F=lambda m,n:P0@(dP[m]@dP[n]-dP[n]@dP[m])@P0
    tr=lambda A,B:np.einsum('nij,nji->n',A,B).real
    dens=tr(F(0,1),F(2,3))-tr(F(0,2),F(1,3))+tr(F(0,3),F(1,2))
    return -(w*dens).sum()/(4*np.pi**2),ev[:,-2:].min(),ev[:,:-2].max()
for L in (3,4,6):
    th=np.pi/L**2;TH=np.zeros((4,4));TH[0,1]=TH[2,3]=th;TH-=TH.T
    W=lambda mu,x:mat(np.array([np.cos(a:=.5*sum(TH[nu,mu]*x[nu] for nu in range(4))),0,0,np.sin(a)]))
    q,lo,hi=charge(W,4);print(f'(a) L={L}: q per cell x 2L^4 = {q*2*L**4:.5f} (expected 1) ; eigenvalue of P >= {lo:.3f}, the others <= {hi:.3f}   {time.time()-t0:.1f} s')
rng=np.random.default_rng(3)
def ex(v): n=np.linalg.norm(v);return mat(np.concatenate([[np.cos(n)],np.sin(n)/n*v])) if n>0 else np.eye(2,dtype=complex)
for eps in (.1,.03,.01,.003):
    TH=rng.normal(size=(4,4,3))*eps;TH=TH-TH.transpose(1,0,2)       # constant curvature K_{mu nu} in R^3, linear potential
    W=lambda mu,x:ex(.5*sum(TH[nu,mu]*(x[nu]) for nu in range(4)))
    im=lambda m:np.array([m[0,0].imag,m[0,1].real,m[0,1].imag])
    def pl(m,n):
        e=np.eye(4,dtype=int);o=np.zeros(4,int);return im(W(m,tuple(o))@W(n,tuple(e[m]))@W(m,tuple(e[n])).conj().T@W(n,tuple(o)).conj().T)
    k=(pl(0,1)@pl(2,3)-pl(0,2)@pl(1,3)+pl(0,3)@pl(1,2))/(2*np.pi**2);k2=sum(pl(m,n)@pl(m,n) for m in range(4) for n in range(m+1,4))
    q,lo,hi=charge(W,4);print(f'(b) eps={eps}: q = {q:.4e}, K^K/(2 pi^2) = {k:.4e}, ratio {q/k:.4f}, difference/|K|^3 = {(q-k)/k2**1.5:.4f}   {time.time()-t0:.1f} s')
