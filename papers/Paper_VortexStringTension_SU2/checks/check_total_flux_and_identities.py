# Total flux (Lemma 10), decomposition of the 2x2 square and product of the six faces (used in Section 8), identity (31),
# and (22) against the full product of the eigenvalues (Section 9 (ii), (iii)).
# Run: python3 -I check_total_flux_and_identities.py      (needs numpy)
import numpy as np, itertools, time
t0=time.time();rng=np.random.default_rng(11)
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
rl=lambda a,i,j:np.roll(np.roll(a,-i,0),-j,1)
print('--- (1) total flux: defects placed at random on a torus, m=1,2')
for N,n,eps in ((1,14,1e-3),(2,14,1e-4)):
    ok=tot=ncl=neg=0
    for trial in range(12):
        W=[unit(one+eps*np.concatenate([np.zeros((N,N,n,n,1)),rng.normal(size=(N,N,n,n,3))],-1)) for _ in range(4)]
        # defects: a few links replaced by random elements, a few signs -1
        for _ in range(rng.integers(1,5)):
            a,b=rng.integers(0,n,2);m=rng.integers(0,4);W[m][:,:,a,b]=unit(rng.normal(size=(N,N,4)))
        tau=np.ones((n,n));
        for _ in range(rng.integers(0,6)): a,b=rng.integers(0,n,2);tau[a,b]*=-1
        g=unit(rng.normal(size=(N,N,n,n,4)));W=[mul(mul(g,W[m]),cj(sh(g,m))) for m in range(4)]
        c3=rng.choice([-1.,1],size=(n,n));c4=rng.choice([-1.,1],size=(n,n))
        W[2]=W[2]*c3[None,None,:,:,None];W[3]=W[3]*c4[None,None,:,:,None];tau=tau*dchi(c3,c4)
        S=Sq(W,tau)[0];bad=S>(60*N*N)**-2.;jg=gauges(W);V=trans(jg,W);e3=np.sign(V[2][0,0,...,0]);e4=np.sign(V[3][0,0,...,0])
        pts=[tuple(p) for p in np.argwhere(bad)];d1=lambda a,b:min((a-b)%n,(b-a)%n);dist=lambda p,q:max(d1(p[0],q[0]),d1(p[1],q[1]))
        for m in (1,2):
            left=set(pts);prod=1;good=True
            while left:
                st=[left.pop()];C=[st[0]]
                while st:
                    p=st.pop()
                    for q in [q for q in left if dist(p,q)<=2*m]: left.discard(q);C.append(q);st.append(q)
                fl=[]
                for rho in range(m):
                    D=np.zeros((n,n))
                    for a in range(n):
                        for b in range(n): D[a,b]=min(dist((a,b),c) for c in C)<=rho
                    # boundary: link (y,3) between the plaquettes y and y-e4; link (y,4) between y and y-e3
                    b3=D!=np.roll(D,1,1);b4=D!=np.roll(D,1,0)
                    fl.append(int(round(np.prod(np.where(D>0,tau,1))*np.prod(np.where(b3,e3,1))*np.prod(np.where(b4,e4,1)))))
                good&=len(set(fl))==1;prod*=fl[0];ncl+=1;neg+=fl[0]<0
            tot+=1;ok+=good and prod==int(round(tau.prod()))
    print(f'N={N}: {ok}/{tot} agreements, {ncl} clusters, {neg} of them with flux -1')
W,tau=random_field(2,4,4,.5);P=tauplaq(W,tau)
PP=lambda m,n:P[m,n] if m<n else cj(P[n,m])
th=lambda m,f:mul(mul(W[m],sh(f,m)),cj(W[m]))
def thi(m,f):
    r=f
    # inverse of theta_m: W_m(x-e_m)^-1 f(x-e_m) W_m(x-e_m)
    Ns=W[0].shape[m] if m>1 else 2*W[0].shape[0]*2
    h=mul(mul(cj(W[m]),f),W[m])
    return sh(h,m,(W[0].shape[m]-1) if m>1 else (4*W[0].shape[0]-1))
print('--- (2) 2x2 square: W_Pi - (th_mu P)(P)(th_nu th_mu P)(th_nu P)')
e=0
for m,n in itertools.permutations(range(4),2):
    LPm=mul(W[m],sh(W[m],m));LPn=mul(W[n],sh(W[n],n));w=mul(mul(LPm,sh(LPn,m,2)),cj(mul(LPn,sh(LPm,n,2))))
    if {m,n}=={2,3}: T=tau*rl(tau,1,0)*rl(tau,0,1)*rl(tau,1,1);w=w*T[None,None,:,:,None]
    p=PP(m,n);e=max(e,np.abs(w-m1(th(m,p),p,th(n,th(m,p)),th(n,p))).max())
print(f'   largest difference {e:.1e}')
print('--- (3) six faces')
e=0
for m,n,r in itertools.combinations(range(4),3):
    e=max(e,np.abs(m1(th(m,PP(n,r)),PP(m,r),th(r,PP(m,n)),cj(PP(n,r)),cj(th(n,PP(m,r))),cj(PP(m,n)))-one).max())
print(f'   largest difference {e:.1e}')
print('--- (4) identity (31)')
im=np.array([0,1.,1,1]);K=lambda m,n:PP(m,n)*im
na=lambda m,f:th(m,f)-f;nas=lambda m,f:thi(m,f)-f;ip=lambda a,b:(a*b).sum()
chk=max(np.abs(thi(m,th(m,K(0,1)))-K(0,1)).max() for m in range(4))
g2=sum(ip(na(r,K(m,n)),na(r,K(m,n))) for r in range(4) for m in range(4) for n in range(m+1,4))
DK=0
for m,n,r in itertools.combinations(range(4),3):
    d=na(m,K(n,r))+na(n,K(r,m))+na(r,K(m,n));DK+=ip(d,d)
DS=0
for m in range(4):
    d=sum(nas(n,K(n,m)) for n in range(4) if n!=m);DS+=ip(d,d)
X=0
for t in itertools.combinations(range(4),3):
    for a in range(3):
        m,n,r=t[a],t[(a+1)%3],t[(a+2)%3];f=K(n,r);X+=ip(K(r,m),thi(n,th(m,f))-th(m,thi(n,f)))
print(f'   |nabla K|^2 = {g2:.8f} ; |DK|^2+|D*K|^2-2X = {DK+DS-2*X:.8f}   (inverse of theta: {chk:.0e})')
print('--- (5) y_0(n): direct product of the eigenvalues against the formula with coth')
def logdet(N,n3,n4):
    s=0
    for s1,s2 in ((0,.5),(.5,0),(.5,.5)):
        k1=2*np.pi*(np.arange(N)+s1)/N;k2=2*np.pi*(np.arange(N)+s2)/N;k3=2*np.pi*np.arange(n3)/n3;k4=2*np.pi*np.arange(n4)/n4
        s+=np.log(4*(np.sin(k1/2)[:,None,None,None]**2+np.sin(k2/2)[None,:,None,None]**2+np.sin(k3/2)[None,None,:,None]**2+np.sin(k4/2)[None,None,None,:]**2)).sum()
    return s
def y0(N,n):
    s=0
    for s1,s2 in ((0,.5),(.5,0),(.5,.5)):
        k1=2*np.pi*(np.arange(N)+s1)/N;k2=2*np.pi*(np.arange(N)+s2)/N;k4=np.pi*np.arange(2*n)/n
        w=2*np.arcsinh(np.sqrt(np.sin(k1/2)[:,None,None]**2+np.sin(k2/2)[None,:,None]**2+np.sin(k4/2)[None,None,:]**2));s+=(2*np.log(1/np.tanh(n*w/2))).sum()
    return s
for N in (1,2,3):
    n=2
    while y0(N,n)>0.008: n+=1
    print(f'   N={N}: n=3 : {-2*logdet(N,3,6)+logdet(N,6,6):.10f} against {y0(N,3):.10f} ; smallest n with y_0 <= 0.008: {n}')
print(f'time {time.time()-t0:.1f} s')
