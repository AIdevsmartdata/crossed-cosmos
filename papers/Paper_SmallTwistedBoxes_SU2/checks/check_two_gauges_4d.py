# Constant in (22), Lemma 10 and Proposition 13: (1/2) Z_0 exp(-N) at finite beta, in the Landau gauge of the text and independently in a tree gauge with exact Haar measure.
# Boxes with 1, 3 and 4 sites; sampling is time-limited (results vary slightly between machines). Any argument runs a longer 16-site case instead.
# Run: python3 -I check_two_gauges_4d.py   (needs numpy)
import sys,os,time
# --- twisted SU(2) fields on F = prod [0,n_nu), quaternions (a0,a1,a2,a3) ---
import numpy as np
GAM = np.array([[0,1,0,0],[0,0,1,0],[1,0,0,0],[1,0,0,0]], float)      # i, j, 1, 1
CJ  = np.array([[1,1,-1,-1],[1,-1,1,-1],[1,1,1,1],[1,1,1,1]], float)  # signs of q -> Gamma q Gamma^-1
ONE = np.array([1.,0,0,0])
def mul(a,b):
    a0,a1,a2,a3=(a[...,i] for i in range(4)); b0,b1,b2,b3=(b[...,i] for i in range(4))
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3, a0*b1+a1*b0+a2*b3-a3*b2,
                     a0*b2-a1*b3+a2*b0+a3*b1, a0*b3+a1*b2-a2*b1+a3*b0],-1)
def inv(a): return a*np.array([1.,-1,-1,-1])
def d2(a,b=ONE): return np.sum((a-b)**2,-1)
def unit(q): return q/np.linalg.norm(q,axis=-1,keepdims=True)
def decale(f, mu, z=(1,1)):
    """f(x+e_mu) for f of shape n+(4,), with f(x+n e_nu)=z_nu Gamma f Gamma^-1"""
    r=np.roll(f,-1,axis=mu).copy()
    s=[slice(None)]*4; s[mu]=-1
    r[tuple(s)]=r[tuple(s)]*CJ[mu]*(1 if mu<2 else z[mu-2])
    return r
def translate(f, y):
    for mu in range(4):
        for _ in range(y[mu]): f=decale(f,mu)
    return f
def plaquettes(W):
    P={}
    for m in range(4):
        for v in range(m+1,4):
            P[m,v]=mul(mul(W[m],decale(W[v],m)),mul(inv(decale(W[m],v)),inv(W[v])))
    return P
def signes(n, s, y=(0,0,0,0)):
    """sign of P_p in the 34 plane, moved by the translation y"""
    e=np.ones(n)
    if s:
        i=(n[2]-1-y[2])%n[2]; j=(n[3]-1-y[3])%n[3]; e[:,:,i,j]=-1
    return e
def F(W, s, y=(0,0,0,0)):
    P=plaquettes(W); n=W.shape[1:5]
    f={}
    for k,p in P.items():
        q=p*signes(n,s,y)[...,None] if k==(2,3) else p
        f[k]=d2(q)
    return f
def action(W,s=0): return 0.5*sum(v.sum() for v in F(W,s).values())
def etend(W):
    """W on the closed box [0,n_nu]"""
    n=W.shape[1:5]; E=[]
    for m in range(4):
        A=W[m]
        for v in range(4):
            s=[slice(None)]*4; s[v]=slice(0,1)
            A=np.concatenate([A,A[tuple(s)]*CJ[v]],axis=v)
        E.append(A)
    return E
def peigne(W):
    """g0(x) on the closed box: transport from 0 to x along the axes 1,2,3,4"""
    n=W.shape[1:5]; E=etend(W); g=np.zeros(tuple(k+1 for k in n)+(4,)); g[0,0,0,0]=ONE
    for m in range(4):
        for k in range(n[m]):
            a=[slice(None)]*m+[k]+[0]*(3-m); b=[slice(None)]*m+[k+1]+[0]*(3-m)
            g[tuple(b)]=mul(g[tuple(a)],E[m][tuple(a)])
    return g
def sommes(f):
    """f_0(rectangle), f_0(strip), f_0(surface) at base point 0"""
    n=f[0,1].shape; idx=np.indices(n)
    rect={}
    for (m,v),a in f.items():
        s=[0]*4; s[m]=slice(None); s[v]=slice(None); rect[m,v]=n[m]*n[v]*a[tuple(s)].sum()
    bande=[]; surf=[]
    for m in range(4):
        tot=np.zeros(n); nb=np.zeros(n)
        for v in range(m+1,4):
            # base (x_1..x_{v-1},k,0..0), k<x_v
            s=[slice(None)]*(v+1)+[0]*(3-v); a=f[m,v][tuple(s)]
            c=np.concatenate([np.zeros(a.shape[:-1]+(1,)),np.cumsum(a,-1)[...,:-1]],-1)
            tot+=c.reshape(c.shape+(1,)*(3-v)); nb+=idx[v]
        bande.append(nb*tot)
        tot=np.zeros(n); nb=np.zeros(n)
        for v in range(m):
            # base (x_1..x_{v-1},k,0..,l in m,0..), k<x_v, l<n_m
            s=[slice(None)]*(v+1)+[0]*(3-v); s[m]=slice(None)
            a=f[v,m][tuple(s)].sum(-1)
            c=np.concatenate([np.zeros(a.shape[:-1]+(1,)),np.cumsum(a,-1)[...,:-1]],-1)
            tot+=c.reshape(c.shape+(1,)*(3-v)); nb+=n[m]*idx[v]
        s=[slice(None)]*4; s[m]=slice(n[m]-1,n[m]); surf.append((nb*tot)[tuple(s)])
    return rect,bande,surf
def rot(u,q): return mul(mul(u,q),inv(u))
def aligne(O1,O2):
    """u with u O1 u^-1 close to i and u O2 u^-1 close to j"""
    v1=O1[1:]/np.linalg.norm(O1[1:]); v2=O2[1:]-np.dot(O2[1:],v1)*v1; v2/=np.linalg.norm(v2)
    R=np.array([v1,v2,np.cross(v1,v2)])   # R v1 = e1, R v2 = e2
    # quaternion of the rotation R
    t=np.trace(R); K=np.zeros((4,4))
    K[0,0]=t; K[0,1:]=K[1:,0]=[R[2,1]-R[1,2],R[0,2]-R[2,0],R[1,0]-R[0,1]]
    K[1:,1:]=R+R.T-t*np.eye(3)
    w,V=np.linalg.eigh(K); u=V[:,-1]
    return u
def jauge(W,g,z):
    return np.stack([mul(mul(g,W[m]),inv(decale(g,m,z))) for m in range(4)])
def Phi(W): return d2(W).sum()
def champ(n,genre,t,rng):
    A=np.zeros((4,)+n+(4,))
    if genre=='noise': A[...,1:]=rng.normal(size=A[...,1:].shape)
    elif genre=='link':
        m=rng.integers(4); x=tuple(rng.integers(k) for k in n); A[(m,)+x][1:]=rng.normal(size=3)
    elif genre=='plane':                                  # everything in a single plane of plaquettes
        m=rng.integers(4); c=rng.integers(1,4); x=np.indices(n); v=rng.integers(4); A[m][...,c]=np.cos(2*np.pi*x[v]/n[v]+rng.random())
    elif genre=='wave':                                  # lowest twisted eigenmode
        x=np.indices(n)
        for c,(a,b) in {1:(0,1),2:(1,0),3:(1,1)}.items():
            for m in range(4): A[m][...,c]=rng.normal()*np.cos(np.pi*(a*x[0]/n[0]+b*x[1]/n[1])+rng.random()*6)
    W=ONE*1.; W=unit(np.broadcast_to(ONE,A.shape)+t*A); return W
# --- Gaussian sampler and gradient of the action ---
class Gauss:
    def __init__(s,n):
        s.n=n; V=s.V=int(np.prod(n)); I=np.eye(V).reshape(n+(V,)); s.D={}; s.Li={}; s.Lh={}; s.sh={}
        for c in (1,2,3):
            D=[]; 
            for m in range(4):
                r=np.roll(I,-1,axis=m).copy(); k=[slice(None)]*4; k[m]=-1; r[tuple(k)]*=CJ[m][c]; D.append(r.reshape(V,V)-np.eye(V))
            L=sum(d.T@d for d in D); w,U=np.linalg.eigh(L); s.D[c]=D; s.Li[c]=(U/w)@U.T; s.Lh[c]=(U/np.sqrt(w))@U.T
        s.theta=max(s.Li[c].diagonal().max() for c in (1,2,3))
        s.pi=np.stack([sum((s.D[c][m]@s.Li[c]@s.D[c][m].T).diagonal() for c in (1,2,3)) for m in range(4)])
    def tire(s,rng):
        a=np.zeros((4,s.V,4))
        for c in (1,2,3):
            x=[s.Lh[c]@rng.normal(size=s.V) for m in range(4)]; w=s.Li[c]@sum(s.D[c][m].T@x[m] for m in range(4))
            for m in range(4): a[m,:,c]=x[m]-s.D[c][m]@w
        return a.reshape((4,)+s.n+(4,))
    def J2(s,a):
        """quadratic part of log J"""
        V=s.V; b=a.reshape(4,V,4)[...,1:]; M=np.zeros((3*V,3*V))
        for m in range(4):
            # L1 omega = -(omega(x)+omega(x+e))x a ; component i: -eps_{ijk} o_j a_k
            T=np.zeros((3*V,3*V))
            for i,j,k,e in [(0,1,2,1),(1,2,0,1),(2,0,1,1),(0,2,1,-1),(1,0,2,-1),(2,1,0,-1)]:
                T[i*V:(i+1)*V,j*V:(j+1)*V]=-e*b[m,:,k][:,None]*(s.D[j+1][m]+2*np.eye(V))
            for i in range(3): M[i*V:(i+1)*V]+=s.Li[i+1]@s.D[i+1][m].T@T[i*V:(i+1)*V]
        n2=np.sum(b*b,-1)
        return -0.5*np.sum(M*M.T)-0.5*np.sum(n2*s.pi)+0.5*n2.sum()
def recule(f,mu):     # adjoint of decale (z=1)
    r=f.copy(); s=[slice(None)]*4; s[mu]=-1; r[tuple(s)]=r[tuple(s)]*CJ[mu]; return np.roll(r,1,axis=mu)
def Sgrad(v,n,s):
    q=v.reshape((4,)+n+(4,)); nn=np.linalg.norm(q,axis=-1,keepdims=True); W=q/nn; G=np.zeros_like(W); S=0.; e=signes(n,s)
    for m in range(4):
        for k in range(m+1,4):
            A=W[m];B=decale(W[k],m);C=decale(W[m],k);D=W[k]; P=mul(mul(A,B),mul(inv(C),inv(D)))
            w=e if (m,k)==(2,3) else np.ones(n); S+=(1-w*P[...,0]).sum(); w=w[...,None]
            G[m]-=w*mul(mul(D,C),inv(B)); G[k]-=recule(w*mul(inv(A),mul(D,C)),m)
            G[m]-=recule(w*mul(inv(D),mul(A,B)),k); G[k]-=w*mul(mul(A,B),inv(C))
    G=(G-np.sum(G*W,-1,keepdims=True)*W)/nn
    return S,G.ravel()

# --- the check ---
def W_de(a): W=a.copy(); W[...,0]=np.sqrt(1-np.sum(a[...,1:]**2,-1)); return W
def calN(n,beta):
    V=int(np.prod(n)); L=0.
    for tw in ((0,1,0,0),(1,0,0,0),(1,1,0,0)):
        k=[2*np.pi/n[m]*(np.arange(n[m])+0.5*tw[m]) for m in range(4)]; K=sum(4*np.sin(x/2)**2 for x in np.meshgrid(*k,indexing='ij')); L+=np.log(K).sum()
    return V*(-3*np.log(2*np.pi**2)+4.5*np.log(2*np.pi/beta))-L
def logJ(G,a):
    V=G.V; b=a.reshape(4,V,4)[...,1:]; n2=np.sum(b*b,-1); w0=np.sqrt(1-n2); M=np.zeros((3*V,3*V)); I=np.eye(V)
    for m in range(4):
        T=np.zeros((3*V,3*V))
        for i in range(3): T[i*V:(i+1)*V,i*V:(i+1)*V]=-(1-w0[m])[:,None]*G.D[i+1][m]
        for i,j,k,e in [(0,1,2,1),(1,2,0,1),(2,0,1,1),(0,2,1,-1),(1,0,2,-1),(2,1,0,-1)]:
            T[i*V:(i+1)*V,j*V:(j+1)*V]-=e*b[m,:,k][:,None]*(G.D[j+1][m]+2*I)
        for i in range(3): M[i*V:(i+1)*V]+=G.Li[i+1]@G.D[i+1][m].T@T[i*V:(i+1)*V]
    return np.linalg.slogdet(np.eye(3*V)+M)[1]-np.log(w0).sum()
def landau(n,beta,k,rng,tmax):
    G=Gauss(n); X=[]; t0=time.time()
    for _ in range(k):
        a=G.tire(rng)/np.sqrt(beta); da=sum(np.sum((a[m]+decale(a[v],m)-decale(a[m],v)-a[v])**2) for m in range(4) for v in range(m+1,4)); x=0
        for s in (1,-1): x+=0.5*np.exp(-beta*(action(W_de(s*a))-0.5*da)+logJ(G,s*a))
        X.append(x)
        if time.time()-t0>tmax: break
    X=np.array(X); return X.mean(),X.std()/len(X)**.5
def arbre(n,beta,k,rng,tmax):
    V=int(np.prod(n)); sites=list(np.ndindex(*n)); vu={sites[0]}; T=set(); pile=[sites[0]]
    while pile:                                        # spanning tree that does not cross the edges
        x=pile.pop()
        for m in range(4):
            y=list(x); y[m]+=1; y=tuple(y)
            if y[m]<n[m] and y not in vu: vu.add(y); T.add((m,)+x); pile.append(y)
    libre=[(m,)+x for m in range(4) for x in sites if (m,)+x not in T]; L=len(libre); assert L==3*V+1
    ix=tuple(np.array(libre).T)
    def champ(v):
        a=np.zeros((4,)+n+(4,)); a[ix+(slice(1,4),)]=v.reshape(L,3); return a
    def Gr(v):                                         # gradient of S_0 in the chart a (imaginary part)
        W=W_de(champ(v)); q=W.ravel()
        S,g=Sgrad(q,n,0); g=g.reshape(W.shape); w=W[ix]; gg=g[ix]
        return (gg[:,1:]-gg[:,:1]*w[:,1:]/w[:,:1]).ravel()
    d=3*L; h=1e-4; H=np.array([(Gr(h*e)-Gr(-h*e))/(2*h) for e in np.eye(d)]); H=(H+H.T)/2
    def act(v):                                        # infinitesimal action of the constant gauge omega on the free links
        W=W_de(champ(v)); A=np.zeros((d,3))
        for c in range(3):
            om=np.zeros((V,4)); om[:,c+1]=1; om=om.reshape(n+(4,)); D=np.stack([mul(om,W[m])-mul(W[m],decale(om,m)) for m in range(4)]); A[:,c]=D[ix][:,1:].ravel()
        return A
    A0=act(np.zeros(d)); E,_=np.linalg.qr(A0); w,U=np.linalg.eigh(H); assert np.allclose(w[:3],0,atol=1e-6) and w[3]>1e-3,w[:5]
    U=U[:,3:]; w=w[3:]                                 # directions orthogonal to the orbit (kernel of H = tangent)
    assert np.abs(E.T@U).max()<1e-6
    c0=np.log(2)+np.log(0.5*2*np.pi**2)-L*np.log(2*np.pi**2)+0.5*len(w)*np.log(2*np.pi/beta)-0.5*np.log(w).sum()   # 1/2 * 4 classes * tube
    X=[]; t0=time.time()
    for _ in range(k):
        v=U@(rng.normal(size=len(w))/np.sqrt(beta*w)); q=0.5*beta*(v@(H@v)); x=0
        for s in (1,-1):
            W=W_de(champ(s*v)); x+=0.5*np.exp(-beta*action(W)+q-np.log(W[ix][:,0]).sum())*abs(np.linalg.det(E.T@act(s*v)))
        X.append(x)
        if time.time()-t0>tmax: break
    X=np.array(X); e=np.exp(c0-calN(n,beta)); return e*X.mean(),e*X.std()/len(X)**.5
if __name__=='__main__':
    rng=np.random.default_rng(11)
    cas=[((1,1,1,1),40.),((1,1,1,1),100.),((1,1,1,3),100.),((1,1,2,2),150.)] if len(sys.argv)<2 else [((2,2,2,2),800.)]
    for n,beta in cas:
        V=int(np.prod(n)); t=0.8 if V<16 else 3.
        a=landau(n,beta,10**6,rng,t); b=arbre(n,beta,10**6,rng,t)
        print(n,'beta=%g'%beta,' Landau %.5f +- %.5f   tree %.5f +- %.5f   (ratio-1)*beta/V: %.3f and %.3f'%(a+b+((a[0]-1)*beta/V,(b[0]-1)*beta/V)))
