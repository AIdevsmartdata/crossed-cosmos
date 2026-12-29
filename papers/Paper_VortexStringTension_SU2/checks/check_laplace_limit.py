# Lemma 15, formula (22): the Laplace limit of 2 log Y(n,2n) - log Y(2n,2n) by direct determinants (Hessian of S at W=1 and orbit map),
# against the sum (22).  Run: python3 -I check_laplace_limit.py 1,2 1,3 2,2      (arguments N,n; needs numpy)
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
t0=time.time()
def hess1(N,n3,n4):
    """exact Hessian at W=1: S0 = 1/2 |da|^2, da built from the twist"""
    s=(N,N,n3,n4); V=N*N*n3*n4; I=np.eye(12*V).reshape((12*V,4)+s+(3,)); rows=[]
    z=lambda a: np.concatenate([np.zeros(a.shape[:-1]+(1,)),a],-1)
    def shl(f,mu):   # shift applied to a batch: axis 0 = batch
        g=np.roll(f,-1,axis=mu+1)
        if mu<2:
            g=g.copy(); sl=[slice(None)]*5; sl[mu+1]=-1; g[tuple(sl)]=g[tuple(sl)]*SG[mu][1:]
        return g
    H=np.zeros((12*V,12*V))
    for m,n in PL:
        d=I[:,m]+shl(I[:,n],m)-shl(I[:,m],n)-I[:,n]; d=d.reshape(12*V,-1); H+=d@d.T
    J=np.eye(3*V).reshape((3*V,)+s+(3,)); G=np.zeros((3*V,3*V))
    for m in range(4):
        d=(shl(J,m)-J).reshape(3*V,-1); G+=d@d.T
    return H,G
def logY(N,n3,n4):
    H,G=hess1(N,n3,n4); V=N*N*n3*n4; w=np.linalg.eigvalsh(H); assert abs(w[:3*V]).max()<1e-9 and w[3*V]>1e-6
    return -.5*np.log(w[3*V:]).sum()+.5*np.linalg.slogdet(G)[1], w[3*V]
def y0(N,n):
    t=0
    for (a,b) in ((0,.5),(.5,0),(.5,.5)):
        k1=2*np.pi/N*(np.arange(N)+a); k2=2*np.pi/N*(np.arange(N)+b); k4=np.pi/n*np.arange(2*n)
        s=np.sin(k1/2)[:,None,None]**2+np.sin(k2/2)[None,:,None]**2+np.sin(k4/2)[None,None,:]**2
        om=2*np.arcsinh(np.sqrt(s)); t+=2*np.sum(-np.log(np.tanh(n*om/2)))
    return t
for N,n in [(int(a.split(',')[0]),int(a.split(',')[1])) for a in sys.argv[1:]]:
    A,g=logY(N,n,2*n); B,_=logY(N,2*n,2*n)
    print(f'N={N} n={n}: determinants {2*A-B:.10f}   formula (22) {y0(N,n):.10f}   |  lowest mode {g:.4f}   {time.time()-t0:.1f}s')
print('sufficient n (y0<=0.008):',{N:next(n for n in range(2,200) if y0(N,n)<=.008) for N in (1,2,3,4,5,8)})
