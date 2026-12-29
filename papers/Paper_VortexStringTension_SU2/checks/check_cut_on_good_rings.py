# Construction of Lemma 9 under its real hypothesis: random nearly flat fields with thin vortices, sets D whose ring R(D) is made of
# good plaquettes only (S_q <= eta_0); the bound (17) is tested (Lemmas 6, 8, 9).  Run: python3 -I check_cut_on_good_rings.py   (needs numpy)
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
I=np.array([0,1.,0,0]); J=np.array([0,0,1.,0]); ONE=np.array([1.,0,0,0])
def mq(R):
    """rotation matrix -> quaternion"""
    K=np.array([[R[0,0]-R[1,1]-R[2,2],0,0,0],[R[1,0]+R[0,1],R[1,1]-R[0,0]-R[2,2],0,0],[R[2,0]+R[0,2],R[2,1]+R[1,2],R[2,2]-R[0,0]-R[1,1],0],[R[2,1]-R[1,2],R[0,2]-R[2,0],R[1,0]-R[0,1],R.trace()]])/3
    w,v=np.linalg.eigh(K); q=v[[3,0,1,2],-1]; return q
def gauge_site(w1,w2):
    """w1,w2: (N,N,4). Returns g on F (Lemma 6)"""
    N=w1.shape[0]; T=np.zeros((N,N,4)); T[0,0]=ONE
    for a in range(1,N): T[a,0]=qm(T[a-1,0],w1[a-1,0])
    for a in range(N):
        for b in range(1,N): T[a,b]=qm(T[a,b-1],w2[a,b-1])
    O1=qm(qm(T[N-1,0],w1[N-1,0]),I); O2=qm(qm(T[0,N-1],w2[0,N-1]),J)
    e1=O1[1:]/np.linalg.norm(O1[1:]); v=O2[1:]-e1*(e1@O2[1:]); e2=v/np.linalg.norm(v); e3=np.cross(e1,e2)
    u=mq(np.stack([e1,e2,e3])); return qm(np.broadcast_to(u,T.shape),T)
def analyse(W,tau):
    """g_y, V_b, eps_b wherever they are defined, and the S_q"""
    N,_,n3,n4,_=W[0].shape; ay,ab,aq,Sq=local_actions(W,tau)
    g=np.zeros_like(W[0])
    for y3 in range(n3):
        for y4 in range(n4): g[:,:,y3,y4]=gauge_site(W[0][:,:,y3,y4],W[1][:,:,y3,y4])
    gW=[qm(qm(g,W[m]),qc(sh(g,m))) for m in range(4)]
    eps={mu:np.where(gW[mu][...,0].mean((0,1))>=0,1.,-1.) for mu in (2,3)}
    return g,gW,eps,ay,ab,aq,Sq
def cut(W,tau,D,An):
    """D: mask (n3,n4). Returns Phi, S', S_D, S_R, max S_q on R"""
    g,gW,eps,ay,ab,aq,Sq=An; n3,n4=D.shape; r=lambda f,i,j: np.roll(np.roll(f,-i,0),-j,1)
    nb=np.zeros_like(D)
    for i in (-1,0,1):
        for j in (-1,0,1): nb|=r(D,i,j)
    R=nb&~D
    # side (y;3): plaquettes y and y-e4; side (y;4): plaquettes y and y-e3; site y: 4 plaquettes
    side={2:(D,r(D,0,-1)),3:(D,r(D,-1,0))}
    bel={m:side[m][0]|side[m][1] for m in (2,3)}; bd={m:side[m][0]^side[m][1] for m in (2,3)}
    c4=[D,r(D,-1,0),r(D,0,-1),r(D,-1,-1)]; sb=c4[0]|c4[1]|c4[2]|c4[3]; sin_=c4[0]&c4[1]&c4[2]&c4[3]
    G=np.where((sb&~sin_)[None,None,:,:,None],g,ONE)
    chi={m:np.where(bd[m],eps[m],1.) for m in (2,3)}
    Wp=[]
    for m in range(4):
        X=qm(qm(G,W[m]),qc(sh(G,m)))
        if m>=2: X=X*chi[m][None,None,:,:,None]; mask=bel[m]
        else: mask=sb
        Wp.append(np.where(mask[None,None,:,:,None],X,ONE))
    dchi=chi[2]*r(chi[3],1,0)*r(chi[2],0,1)*chi[3]
    tp=np.where(D,tau*dchi,1.)
    Phi=np.prod(tau[D])*np.prod(eps[2][bd[2]])*np.prod(eps[3][bd[3]])
    assert Phi==np.prod(tp)
    return Phi,action(Wp,tp),Sq[D].sum(),Sq[R].sum(),(Sq[R].max() if R.any() else 0),Wp,tp
if __name__=='__main__':
    t0=time.time(); rng=np.random.default_rng(11); tot=0; bad=0; worst=0; maxr={}
    for N in (1,2,3):
        eta0=(60*N*N)**-2.; A2=2145*N**6
        for amp in (.12*eta0**.5/N,.01*eta0**.5/N):
            for rep in range(3 if N>2 else 6):
                n=11; tau=np.ones((n,n)); 
                # a few thin vortices at random places, then random changes of signs and a random gauge
                k=rng.integers(1,4); pos=set(map(tuple,rng.integers(3,8,size=(k,2))))
                for p in pos: tau[p]*=-1
                W=[expq(amp*rng.normal(size=(N,N,n,n,3))) for _ in range(4)]
                chi={m:rng.choice([-1.,1.],size=(n,n)) for m in (2,3)}; r=lambda f,i,j: np.roll(np.roll(f,-i,0),-j,1)
                W[2]=W[2]*chi[2][None,None,:,:,None]; W[3]=W[3]*chi[3][None,None,:,:,None]; tau=tau*chi[2]*r(chi[3],1,0)*r(chi[2],0,1)*chi[3]
                h=rnd((N,N,n,n),rng); W=[qm(qm(h,W[m]),qc(sh(h,m))) for m in range(4)]
                An=analyse(W,tau); Sq=An[-1]; B=Sq>eta0
                for t in range(12):
                    D=np.zeros((n,n),bool); D[2:9,2:9]=rng.random((7,7))<rng.choice([.2,.5,.8]); D|=B
                    Phi,S1,SD,SR,mx,_,tp=cut(W,tau,D,An)
                    assert mx<=eta0 and SR>0; tot+=1
                    inside=sum(p in pos for p in zip(*np.nonzero(D)))
                    assert Phi==(-1)**len(pos)          # all the vortices are in D
                    q=(S1-SD)/SR; maxr[N]=max(maxr.get(N,0),q); bad+= S1>SD+A2*SR
    print('cuts tested:',tot,' violations of (17):',bad,' max (S-S_D)/S_R by N:',{k:round(float(v),3) for k,v in maxr.items()},' (A_2 = 2145 N^6)',f'{time.time()-t0:.1f}s')
