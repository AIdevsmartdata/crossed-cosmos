# SU(2) twisted fields: (10), sum S_q = S_tau, (24), constants of Lemmas 6 and 8, construction of Lemma 9 (Section 9 (ii)); |sum k| (Section 9 (iv)).
# First make the fields: gcc -O3 -o cooling least_action_by_cooling.c -lm ; ./cooling 2 8 8 60 1 U_2_8.bin ; ./cooling 3 9 9 60 1 U_3_9.bin ; ./cooling 4 8 8 60 1 U_4_8.bin
# Run: python3 -I check_good_plaquettes_and_cut.py [directory_of_the_U_files]      (needs numpy)
# Note: in part (4) the plaquettes of the ring R are NOT all good (S_q > eta_0): the construction is tried outside the hypothesis of Lemma 9.
import numpy as np, sys, time, itertools
t0=time.time();rng=np.random.default_rng(5);DOS=sys.argv[1] if len(sys.argv)>1 else '.'
def mul(a,b):
    a0,a1,a2,a3=np.moveaxis(a,-1,0);b0,b1,b2,b3=np.moveaxis(b,-1,0)
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3,a0*b1+a1*b0+a2*b3-a3*b2,a0*b2-a1*b3+a2*b0+a3*b1,a0*b3+a1*b2-a2*b1+a3*b0],-1)
cj=lambda a:a*np.array([1.,-1,-1,-1])
G=[np.array([0.,1,0,0]),np.array([0.,0,1,0])]
one=np.array([1.,0,0,0])
def sh(f,nu,k=1):
    """f(x+k e_nu) for a twisted f, axes (x1,x2,x3,x4,quaternion)."""
    for _ in range(k):
        g=np.roll(f,-1,axis=nu).copy()
        if nu<2:
            sl=[slice(None)]*g.ndim;sl[nu]=-1;sl=tuple(sl);g[sl]=mul(mul(np.broadcast_to(G[nu],g[sl].shape),g[sl]),cj(np.broadcast_to(G[nu],g[sl].shape)))
        f=g
    return f
def unit(a): return a/np.linalg.norm(a,axis=-1,keepdims=True)
def plaq(W,mu,nu): return mul(mul(W[mu],sh(W[nu],mu)),cj(mul(W[nu],sh(W[mu],nu))))
def tauplaq(W,tau):
    P={}
    for mu in range(4):
        for nu in range(mu+1,4):
            p=plaq(W,mu,nu)
            if (mu,nu)==(2,3): p=p*tau[None,None,:,:,None]
            P[mu,nu]=p
    return P
def action(W,tau): return sum((1-p[...,0]).sum() for p in tauplaq(W,tau).values())
def Sq(W,tau):
    P=tauplaq(W,tau);e={k:(1-p[...,0]).sum((0,1)) for k,p in P.items()}
    sy=e[0,1];s3=e[0,2]+e[1,2];s4=e[0,3]+e[1,3]          # s4[y]: link (y,4), etc.
    r=lambda a,i,j:np.roll(np.roll(a,-i,0),-j,1)
    S=e[2,3]+.5*(s3+r(s3,0,1)+s4+r(s4,1,0))+.25*(sy+r(sy,1,0)+r(sy,0,1)+r(sy,1,1))
    return S,sy,s3,s4
def dchi(c3,c4): return c3*np.roll(c4,-1,0)*np.roll(c3,-1,1)*c4
def random_field(N,n3,n4,eps):
    """g.(exp noise) with a random twisted g, and random signs."""
    W=[unit(one+eps*np.concatenate([np.zeros((N,N,n3,n4,1)),rng.normal(size=(N,N,n3,n4,3))],-1)) for _ in range(4)]
    g=unit(rng.normal(size=(N,N,n3,n4,4)))
    W=[mul(mul(g,W[m]),cj(sh(g,m))) for m in range(4)]
    c3=rng.choice([-1.,1],size=(n3,n4));c4=rng.choice([-1.,1],size=(n3,n4))
    W[2]=W[2]*c3[None,None,:,:,None];W[3]=W[3]*c4[None,None,:,:,None]
    return W,dchi(c3,c4)
def charge(N,n):
    U=np.fromfile(f'{DOS}/U_{N}_{n}.bin').reshape(n,n,N,N,4,4).transpose(3,2,1,0,4,5)
    W=[U[...,m,:].copy() for m in range(4)]
    W[0][-1]=mul(W[0][-1],np.broadcast_to(cj(G[0]),W[0][-1].shape));W[1][:,-1]=mul(W[1][:,-1],np.broadcast_to(cj(G[1]),W[1][:,-1].shape))
    tau=np.ones((n,n));tau[n//2,n//2]=-1
    return W,tau
print('--- (1) signs and sum of the S_q')
for N in (1,2,3):
    W,tau=random_field(N,4,6,0.4);c3=rng.choice([-1.,1],size=(4,6));c4=rng.choice([-1.,1],size=(4,6))
    W2=[W[0],W[1],W[2]*c3[None,None,:,:,None],W[3]*c4[None,None,:,:,None]]
    print(f'N={N}: S_tau(chi W)-S_(tau dchi)(W) = {action(W2,tau)-action(W,tau*dchi(c3,c4)):.1e} ; sum S_q - S = {Sq(W,tau)[0].sum()-action(W,tau):.1e}')
print('--- (2) decimation: mean over the translations of S~ compared with S')
def decimate(W,tau,Np):
    """coarse lattice: N' intervals in directions 1,2; step b in 3,4. Returns the exact mean over the translations."""
    N,_,n3,n4=W[0].shape[:4];b=-(-N//Np);assert n3%b==0 and n4%b==0
    q,r=divmod(N,Np);arcs=[q+1]*r+[q]*(Np-r)
    # long products
    LP={}
    for mu in range(4):
        cur=W[mu];LP[mu,1]=cur
        for k in range(2,b+1): cur=mul(cur,sh(W[mu],mu,k-1));LP[mu,k]=cur
    T={}
    for i in range(1,b+1):
        for j in range(1,b+1):
            t=np.ones_like(tau)
            for a in range(i):
                for c in range(j): t=t*np.roll(np.roll(tau,-a,0),-c,1)
            T[i,j]=t
    # frequency of the intervals: in direction 1 or 2, x starts an interval of length k with probability (number of intervals of length k)/N
    fr={k:sum(1 for a in arcs if a==k)/N for k in set(arcs)}
    E=0
    for mu in range(4):
        for nu in range(mu+1,4):
            for k in (fr if mu<2 else {b:1/b}):
                for l in (fr if nu<2 else {b:1/b}):
                    pr=(fr[k] if mu<2 else 1/b)*(fr[l] if nu<2 else 1/b)
                    for rho in range(4):
                        if rho not in (mu,nu): pr*=(Np/N if rho<2 else 1/b)
                    p=mul(mul(LP[mu,k],sh(LP[nu,l],mu,k)),cj(mul(LP[nu,l],sh(LP[mu,k],nu,l))))
                    if (mu,nu)==(2,3): p=p*T[k,l][None,None,:,:,None]
                    E+=pr*(1-p[...,0]).sum()
    return E,b
for N,Np,n,eps in ((2,1,4,.3),(4,2,4,.1),(4,1,4,.03),(3,2,4,.2),(5,2,6,.05),(5,3,4,.05)):
    W,tau=random_field(N,n,n,eps);S=action(W,tau);E,b=decimate(W,tau,Np);f=1. if N%Np==0 else (1+Np/N)**2
    print(f"random  N={N}->N'={Np} (b={b}) : mean S~ = {E:.4f} ; S = {S:.4f} ; bound {f*S:.4f}  {'ok' if E<=f*S+1e-9 else 'FALSE'}")
for N,Np,n in ((4,2,8),(4,1,8),(2,1,8),(3,1,9)):
    W,tau=charge(N,n);S=action(W,tau);E,b=decimate(W,tau,Np)
    print(f"cooled N={N}->N'={Np} : mean S~ = {E:.4f} <= S = {S:.4f}   (measured S_*(N'): {({1:2.0,2:6.6735}[Np])})")
print(f'time {time.time()-t0:.1f} s')
print('--- (3) Lemmas 6, 7 and 8: largest ratio (quantity / bound), fields with S_q <= eta_0 = (60 N^2)^-2')
def qi(q): return cj(q)
def m1(*a):
    r=a[0]
    for b in a[1:]: r=mul(r,b)
    return r
def site_gauge(w1,w2):
    """w1,w2: arrays N x N x 4 (short links over a site). Returns the g (N x N x 4) of Lemma 6."""
    N=w1.shape[0];T1=one;T2=one
    for k in range(N): T1=mul(T1,w1[k,0]);T2=mul(T2,w2[0,k])
    O1=mul(T1,G[0]);O2=mul(T2,G[1])
    a=O1[1:]/np.linalg.norm(O1[1:]);c=O2[1:]-a*(a@O2[1:]);c/=np.linalg.norm(c);R=np.stack([a,c,np.cross(a,c)])   # R a = e1, R c = e2
    # quaternion u with u v u^-1 = R v
    tr=np.trace(R);cand=np.array([1+tr,1+2*R[0,0]-tr,1+2*R[1,1]-tr,1+2*R[2,2]-tr]);k=int(np.argmax(cand))
    if k==0:q=np.array([1+tr,R[2,1]-R[1,2],R[0,2]-R[2,0],R[1,0]-R[0,1]])
    elif k==1:q=np.array([R[2,1]-R[1,2],1+2*R[0,0]-tr,R[0,1]+R[1,0],R[0,2]+R[2,0]])
    elif k==2:q=np.array([R[0,2]-R[2,0],R[0,1]+R[1,0],1+2*R[1,1]-tr,R[1,2]+R[2,1]])
    else:q=np.array([R[1,0]-R[0,1],R[0,2]+R[2,0],R[1,2]+R[2,1],1+2*R[2,2]-tr])
    u=q/np.linalg.norm(q);g=np.zeros((N,N,4))
    for x1 in range(N):
        t=one
        for k in range(x1): t=mul(t,w1[k,0])
        for x2 in range(N):
            g[x1,x2]=mul(u,t);t=mul(t,w2[x1,x2])
    return g
def gauges(W):
    N,_,n3,n4=W[0].shape[:4];g=np.zeros((N,N,n3,n4,4))
    for a in range(n3):
        for b in range(n4): g[:,:,a,b]=site_gauge(W[0][:,:,a,b],W[1][:,:,a,b])
    return g
def trans(g,W): return [mul(mul(g,W[m]),cj(sh(g,m))) for m in range(4)]
for N in (1,2,3):
    best=[0,0,0];sg=True;nb=0
    for eps in (0.3/(360*N**3),0.6/(360*N**3),0.9/(360*N**3)):
        W,tau=random_field(N,5,5,eps);S,sy,s3,s4=Sq(W,tau);eta=(60*N*N)**-2.
        g=gauges(W);V=trans(g,W);good=S<=eta;nb+=good.sum()
        dm=np.max([np.linalg.norm(V[m]-one,axis=-1).max((0,1)) for m in (0,1)],0)      # per site
        ok=sy<=1/(200*N*N);best[0]=max(best[0],(dm/(3*N*np.sqrt(sy)))[ok].max())
        r=lambda a,i,j:np.roll(np.roll(a,-i,0),-j,1)
        e3=np.sign(V[2][0,0,...,0]);e4=np.sign(V[3][0,0,...,0])
        d3=np.linalg.norm(V[2]-e3[None,None,:,:,None]*one,axis=-1).max((0,1));d4=np.linalg.norm(V[3]-e4[None,None,:,:,None]*one,axis=-1).max((0,1))
        dq=np.max([d3,r(d3,0,1),d4,r(d4,1,0)],0)
        if good.any():
            best[1]=max(best[1],(dq/(14*N*N*np.sqrt(S)))[good].max());sg&=bool((dchi(e3,e4)==tau)[good].all())
    print(f'N={N}: {nb} good plaquettes ; |gW-1|/(3N a_y^1/2) <= {best[0]:.3f} ; |V-eps|/(14N^2 S_q^1/2) <= {best[1]:.4f} ; tau_q = product of the eps_b: {sg}')
print('--- (4) cut: D = square around the sign, W\'=1 outside. S(W\') compared with S_D and S_R')
for N,n in ((2,8),(3,9),(4,8)):
    W,tau=charge(N,n);S,sy,s3,s4=Sq(W,tau);c=n//2;g=gauges(W);V=trans(g,W);r=lambda a,i,j:np.roll(np.roll(a,-i,0),-j,1)
    for rho in range(1,(n-3)//2+1):
        lo,hi=c-rho,c+rho+1                       # plaquettes lo..hi-1, sites lo..hi
        insideS=np.zeros((n,n),bool);insideS[lo:hi+1,lo:hi+1]=True
        b3=np.zeros((n,n),bool);b3[lo:hi,lo:hi+1]=True;b4=np.zeros((n,n),bool);b4[lo:hi+1,lo:hi]=True
        dD3=np.zeros((n,n),bool);dD3[lo:hi,[lo,hi]]=True;dD4=np.zeros((n,n),bool);dD4[[lo,hi],lo:hi]=True
        e3=np.where(dD3,np.sign(V[2][0,0,...,0]),1.);e4=np.where(dD4,np.sign(V[3][0,0,...,0]),1.)
        Wp=[np.where(M[None,None,:,:,None],V[m]*(1 if m<2 else (e3 if m==2 else e4)[None,None,:,:,None]),one) for m,M in ((0,insideS),(1,insideS),(2,b3),(3,b4))]
        D=np.zeros((n,n),bool);D[lo:hi,lo:hi]=True;tp=np.where(D,tau*dchi(e3,e4),1.)
        Rg=np.zeros((n,n),bool);Rg[lo-1:hi+1,lo-1:hi+1]=True;Rg&=~D
        SD,SR=S[D].sum(),S[Rg].sum();Sp=action(Wp,tp)
        print(f'N={N} rho={rho}: flux {int(tp.prod()):+d} ; S_D={SD:.4f} S_R={SR:.5f} max S_q on R={S[Rg].max():.2e} ; S(W\')={Sp:.4f} ; (S(W\')-S_D)/S_R = {(Sp-SD)/SR:.2f}  (A_2 = {2145*N**6})')
print('--- (5) cooled vortices: action, half norm of K, sum K^K, covariant gradient; pi^2 = %.5f'%np.pi**2)
for N,n in ((2,8),(3,9),(4,8)):
    W,tau=charge(N,n);P=tauplaq(W,tau);K={k:p*np.array([0,1.,1,1]) for k,p in P.items()}
    kk=(K[0,1]*K[2,3]-K[0,2]*K[1,3]+K[0,3]*K[1,2]).sum();nk=sum((k**2).sum() for k in K.values());grad=0
    for rho in range(4):
        for k in K.values(): grad+=((mul(mul(W[rho],sh(k,rho)),cj(W[rho]))-k)**2).sum()
    print(f'N={N}: S={action(W,tau):.4f}  |K|^2/2={nk/2:.4f}  |sum K^K|={abs(kk):.4f}  |nabla K|^2={grad:.4f}  max|1-W_p|={max(np.sqrt(np.clip(2*(1-p[...,0]),0,None)).max() for p in P.values()):.3f}')
print(f'time {time.time()-t0:.1f} s')
