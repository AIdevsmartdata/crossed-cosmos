# Section 9, "A measurement": Gaussian prefactor Z1/Z0 ~ n^2 m D exp(-beta S), D = [orbit volume * det'(H)^(-1/2)] at the vortex / at W=1; H by finite
# differences of the gradient; m minimizers per position (16 for N=2, see count_minimizers.py). Gives e^12.40 (N=2, n=6) and the ratio 22.4 = m D (N=1).
# Run in parts, each under ten seconds (needs numpy): prefactor_gaussian.py SRC dir W part nparts  (W=0: field 1; W=1: vortex), then SRC dir fin m.
# SRC = 1:6 (N=1, exact vortex) or U_2_6.bin, made by ./cooling 2 6 6 60 1 U_2_6.bin (N=2, n=6). dir: a directory for the pieces of H.
import sys,time,glob,os
os.environ['OPENBLAS_NUM_THREADS']='1'   # one thread: the small matrices are slower with several threads on a loaded machine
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
def expq(a):
    """a imaginary (...,3) -> unit quaternion"""
    r=np.linalg.norm(a,axis=-1,keepdims=True); s=np.where(r>1e-12,np.sin(r)/np.where(r>1e-12,r,1),1-r*r/6)
    return np.concatenate([np.cos(r),s*a],-1)
t0=time.time(); src,dos,mode=sys.argv[1:4]
if src.startswith('1:'):
    n=int(src[2:]); N=1; Wv=np.zeros((4,1,1,n,n,4)); Wv[...,0]=1; S=2.
else:
    # cooled field U for N=2, n=6: undo the twist on the seam, W = U Gamma^-1
    N,n=2,6; U=np.fromfile(src).reshape(n,n,N,N,4,4).transpose(3,2,1,0,4,5); Wv=[U[...,mu,:].copy() for mu in range(4)]
    Wv[0][-1]=qm(Wv[0][-1],np.broadcast_to(np.array([0.,-1,0,0]),Wv[0][-1].shape)); Wv[1][:,-1]=qm(Wv[1][:,-1],np.broadcast_to(np.array([0.,0,-1,0]),Wv[1][:,-1].shape))
    Wv=np.stack(Wv); tc=np.ones((n,n)); tc[n//2,n//2]=-1; S=action(list(Wv),tc)
V=N*N*n*n; one=np.zeros_like(Wv); one[...,0]=1; tau1=np.ones((n,n)); tauv=tau1.copy(); tauv[n//2,n//2]=-1; F=[(one,tau1),(Wv,tauv)]; tag=f'{dos}/H_{N}_{n}'
def orbit(W):
    s=W.shape[1:-1]; A=np.zeros((12*V,3*V))
    for i in range(3*V):
        w=np.zeros(3*V); w[i]=1; o=np.zeros(s+(4,)); o[...,1:]=w.reshape(s+(3,))
        A[:,i]=np.stack([(qm(qm(qc(W[m]),o),W[m])-sh(o,m))[...,1:] for m in range(4)]).ravel()
    return np.linalg.slogdet(A.T@A)[1]
if mode!='fin':
    w=int(mode); p,q=int(sys.argv[4]),int(sys.argv[5]); W,tau=F[w]; sh_=W.shape[:-1]+(3,); d=12*V; cols=np.arange(d)[p::q]; e=2e-4; H=np.zeros((d,len(cols)))
    def g(a):
        U=qm(W,expq(a)); _,G=grad(list(U),tau); return qm(qc(U),np.stack(G))[...,1:].ravel()
    for j,i in enumerate(cols):
        a=np.zeros(d); a[i]=e; H[:,j]=(g(a.reshape(sh_))-g(-a.reshape(sh_)))/(2*e)
    np.savez(f'{tag}_{w}_{p}.npz',H=H,cols=cols); print(f'N={N} n={n} field {w} part {p}/{q} {time.time()-t0:.1f}s')
else:
    m=int(sys.argv[4]); L=[]; O=[]
    for w in (0,1):
        H=np.zeros((12*V,12*V))
        for f in glob.glob(f'{tag}_{w}_*.npz'): z=np.load(f); H[:,z['cols']]=z['H']
        ev=np.linalg.eigvalsh((H+H.T)/2); assert abs(ev[:3*V]).max()<1e-5 and ev[3*V]>1e-3; L.append(np.log(ev[3*V:]).sum()); O.append(orbit(F[w][0])); low=ev[3*V:3*V+3]
    D=np.exp(.5*(O[1]-O[0])-.5*(L[1]-L[0]))
    print(f'N={N} n={n}: S={S:.6f}  D={D:.3f}  m={m}  log(m D)={np.log(m*D):.4f}  log(2 m D)={np.log(2*m*D):.4f}  lowest modes {np.round(low,4)}  {time.time()-t0:.1f}s')
