# Lemma 18: charge Q of the projected bundle on cooled vortices, integrated by Gauss quadrature (K^4 points per cell), c(t)=cos(pi t/2).
# First make the fields: gcc -O3 -o cooling least_action_by_cooling.c -lm ; ./cooling 3 6 6 60 1 U_3_6.bin ; ./cooling 4 8 8 60 1 U_4_8.bin
# Run: python3 -I check_charge_of_vortices.py U_N_n.bin N n K part nparts      (needs numpy; Q is the sum over part = 0..nparts-1)
# To stay under ten seconds a run, the sum is cut into parts, and only N=3 (K=3,4) and N=4 (K=3) are run here.
import sys,time,itertools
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
t0=time.time(); N,n3=int(sys.argv[2]),int(sys.argv[3]); n4=n3; K=int(sys.argv[4]); part,np_=int(sys.argv[5]),int(sys.argv[6])
# read the cooled field U and undo the twist on the seam: W = U Gamma^-1
U=np.fromfile(sys.argv[1]).reshape(n3,n3,N,N,4,4).transpose(3,2,1,0,4,5)
W=[U[...,m,:].copy() for m in range(4)]
W[0][-1]=qm(W[0][-1],np.broadcast_to(np.array([0.,-1,0,0]),W[0][-1].shape)); W[1][:,-1]=qm(W[1][:,-1],np.broadcast_to(np.array([0.,0,-1,0]),W[1][:,-1].shape))
W=np.stack(W); tau=np.ones((n3,n3)); tau[n3//2,n3//2]=-1
cor=list(itertools.product((0,1),repeat=4))      # lexicographic order
# link (u,mu) for the 16 corners of each cell: W_mu(x+u) with the twist
def shift(f,u):
    for m in range(4):
        if u[m]: f=sh(f,m)
    return f
L={}
for m in range(4):
    for u in cor:
        if u[m]==0:
            w=shift(W[m],u)
            # sign: if tau_q=-1, change the sign of the links of direction 3 at u4=0 (side (y;3) of q)
            if m==2 and u[3]==0: w=w*tau[None,None,:,:,None]
            L[(u,m)]=w.reshape(-1,4)
ncell=N*N*n3*n4; sel=np.arange(ncell)[part::np_]
def cm(q):
    """quaternion -> complex 2x2 matrix"""
    a,b,c,d=q[...,0],q[...,1],q[...,2],q[...,3]
    return np.stack([np.stack([a+1j*b,c+1j*d],-1),np.stack([-c+1j*d,a-1j*b],-1)],-2)
T=np.zeros((len(sel),32,32),complex)
for i,u in enumerate(cor):
    T[:,2*i:2*i+2,2*i:2*i+2]=np.eye(2)
    for j in range(i+1,16):
        v=cor[j]; cur=list(u); q=np.broadcast_to(np.array([1.,0,0,0]),(len(sel),4))
        for m in range(4):
            if cur[m]!=v[m]:
                lo=list(cur); lo[m]=0; w=L[(tuple(lo),m)][sel]
                q=qm(q,w if v[m]==1 else qc(w)); cur[m]=v[m]
        M=cm(q); T[:,2*i:2*i+2,2*j:2*j+2]=M; T[:,2*j:2*j+2,2*i:2*i+2]=np.conj(np.swapaxes(M,-1,-2))
g,wg=np.polynomial.legendre.leggauss(K); g=(g+1)/2; wg=wg/2
tot=0.; gap=1e9
CU=np.array(cor)
for pt in itertools.product(range(K),repeat=4):
    x=g[list(pt)]; w=np.prod(wg[list(pt)])
    f=np.where(CU==0,np.cos(np.pi*x/2),np.sin(np.pi*x/2)); df=np.where(CU==0,-np.sin(np.pi*x/2),np.cos(np.pi*x/2))*np.pi/2
    c=np.repeat(f.prod(1),2); dc=[np.repeat(df[:,m]*np.prod(np.delete(f,m,1),1),2) for m in range(4)]
    M=T*c[None,:,None]*c[None,None,:]
    e,v=np.linalg.eigh(M); psi=v[:,:,-2:]; lam=e[:,-1]; gap=min(gap,(e[:,-2]-e[:,-3]).min())
    Tc=np.matmul(T,c[None,:,None]*psi); D=[]
    for m in range(4):
        dMpsi=dc[m][None,:,None]*Tc+c[None,:,None]*np.matmul(T,dc[m][None,:,None]*psi)
        co=np.matmul(np.conj(np.swapaxes(v[:,:,:-2],1,2)),dMpsi)/(lam[:,None]-e[:,:-2])[:,:,None]
        D.append(co)
    F=lambda a,b: (lambda X: X-np.conj(np.swapaxes(X,1,2)))(np.matmul(np.conj(np.swapaxes(D[a],1,2)),D[b]))
    dot=lambda X,Y: -.5*np.einsum('nij,nji->n',X,Y).real
    tot+=w*np.sum(dot(F(0,1),F(2,3))-dot(F(0,2),F(1,3))+dot(F(0,3),F(1,2)))
KK={p:(plaq(list(W),*p)*(tau[None,None,:,:,None] if p==(2,3) else 1))[...,1:].reshape(-1,3)[sel] for p in PL}
k=np.sum(KK[(0,1)]*KK[(2,3)]-KK[(0,2)]*KK[(1,3)]+KK[(0,3)]*KK[(1,2)])
print(f'N={N} n={n3} K={K} part {part}/{np_}: partial Q = {tot/(2*np.pi**2):.8f}   sum k/(2 pi^2) (this part) = {k/(2*np.pi**2):.6f}   min spectral gap = {gap:.3f}  {time.time()-t0:.1f}s')
