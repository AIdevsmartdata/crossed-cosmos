# torus_ratio_regression_blocks.py: second program of Section 10, block Cholesky factorization for the larger tori.
# Estimates 2 log G_A - log G_B and log(Z_A^2/Z_B) up to the mixed-sign term, on the tori A = l x 2l and B = 2l x 2l.
# G_D = E_YM,D [ int_{|v|<1} prod d^3v/(2 pi^2 h) exp(-beta/2 sum_e |v_x-R v_y|^2+(h_x-h_y)^2) ].
# U: independent draws from pure Yang-Mills on the m x n torus (rejection and bridge), no Markov chain.
# v: Gaussian proposals of covariance (beta(L_U+tau))^-1 with exact weights. The mean is unbiased for every tau>0.
# Option impair=1: mixture of the two magnetic twists. It is not used in the article.
# Usage: python3 -I torus_ratio_regression_blocks.py beta l n_A n_B impair seed [tau*beta] [seconds]
# The runs of the article use impair=0 and tau*beta=0.3. They stop on the clock, so the sample sizes depend on the machine.
# Words in the output: tore = torus, graine = seed, brut = plain mean, controle = with control variates, jauge pure = log(Y_A^2/Y_B),
# boucles, ecarts/erreur = deviations of the loops from their exact means in standard errors, seuil = threshold.
import numpy as np, sys, time
from scipy.special import ive
from scipy.linalg import cholesky, solve_triangular

def mul(a,b):
    a0,a1,a2,a3=np.moveaxis(a,-1,0); b0,b1,b2,b3=np.moveaxis(b,-1,0)
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3,a0*b1+a1*b0+a2*b3-a3*b2,a0*b2-a1*b3+a2*b0+a3*b1,a0*b3+a1*b2-a2*b1+a3*b0],-1)
def inv(a): return a*np.array([1.,-1,-1,-1])
def haar(rng,sh):
    x=rng.normal(size=sh+(4,)); return x/np.linalg.norm(x,axis=-1,keepdims=True)
def plaq(rng,beta,sh):                                   # law w ~ exp(beta Re g) dg (Kennedy-Pendleton)
    N=int(np.prod(sh)); x0=np.empty(N); reste=np.arange(N)
    while len(reste):
        r=1-rng.random((4,len(reste)))
        d=-(np.log(r[0])+np.cos(2*np.pi*r[1])**2*np.log(r[2]))/beta
        ok=r[3]**2<=1-d/2; x0[reste[ok]]=1-d[ok]; reste=reste[~ok]
    u=rng.normal(size=(N,3)); u/=np.linalg.norm(u,axis=1,keepdims=True)
    return np.concatenate([x0[:,None],np.sqrt(np.clip(1-x0*x0,0,None))[:,None]*u],1).reshape(sh+(4,))

class YM:
    def __init__(s,beta):
        s.b=beta; D=int(12*np.sqrt(beta))+30; d=np.arange(1,D+1); s.d=d; s.q=ive(d,beta)/ive(1,beta)
        s.th=np.linspace(0,np.pi,20001); s.tab={}
    def K(s,r,x0):                                       # r-th convolution of w normalized by its value at 1, function of Re g
        if r not in s.tab:
            c=s.d*s.q**r; keep=c*s.d>1e-18*(c*s.d).sum(); dd=s.d[keep]; cc=c[keep]
            sn=np.sin(s.th); sn[0]=sn[-1]=1
            f=np.zeros_like(s.th)
            for a,b in zip(dd,cc): f+=b*np.sin(a*s.th)/sn
            f[0]=(dd*cc).sum(); f[-1]=(dd*cc*(-1.)**(dd-1)).sum(); s.tab[r]=np.clip(f/f[0],0,None)
        return np.interp(np.arccos(np.clip(x0,-1,1)),s.th,s.tab[r])
    def tirage(s,rng,m,n,N,impair):
        Uxs=[];Uys=[];tot=0;essais=0
        while tot<N:
            B=2000; H=haar(rng,(B,)); one=np.zeros((B,n,4)); one[...,0]=1
            a=one.copy(); a[:,n-1]=H
            P=plaq(rng,s.b,(B,m-1,n)); Uy=np.empty((B,m,n,4)); Uy[:,0]=a
            for x in range(m-1): Uy[:,x+1]=mul(P[:,x],Uy[:,x])
            b=Uy[:,m-1]
            pa=np.empty((B,n+1,4)); pa[:,n]=[1,0,0,0]; pb=pa.copy()     # products a_y...a_{n-1}
            for y in range(n-1,-1,-1): pa[:,y]=mul(a[:,y],pa[:,y+1]); pb[:,y]=mul(b[:,y],pb[:,y+1])
            A0=haar(rng,(B,)); g=mul(mul(A0,mul(pa[:,0],inv(A0))),inv(pb[:,0]))
            k1=s.K(n,g[:,0]); k2=s.K(n,-g[:,0]) if impair else 0*k1
            ok=rng.random(B)*(2 if impair else 1)<k1+k2; essais+=B
            if not ok.any(): continue
            sg=np.where(rng.random(B)*(k1+k2)<k1,1.,-1.)[ok]
            a,b,pa,pb,A0,Uy,g=a[ok],b[ok],pa[ok],pb[ok],A0[ok],Uy[ok],g[ok]*sg[:,None]
            M=len(a); A=np.empty((M,n,4)); A[:,0]=A0
            for y in range(n-1):                                     # bridge: p ~ w(p) K_{n-y-1}(p^-1 g_y)
                p=np.empty((M,4)); r=np.arange(M)
                while len(r):                                        # first accepted candidate among k (k is large for the last ones)
                    k=max(1,4000//len(r)); c=plaq(rng,s.b,(len(r),k)); acc=rng.random((len(r),k))<s.K(n-y-1,mul(inv(c),g[r][:,None])[...,0])
                    j=acc.argmax(1); ok=acc[np.arange(len(r)),j]; p[r[ok]]=c[np.arange(len(r)),j][ok]; r=r[~ok]
                A[:,y+1]=mul(mul(inv(b[:,y]),inv(p)),mul(A[:,y],a[:,y]))
                g=mul(mul(A[:,y+1],mul(pa[:,y+1],inv(A0))),inv(pb[:,y+1]))*sg[:,None]
            Ux=np.zeros((M,m,n,4)); Ux[...,0]=1; Ux[:,m-1]=A
            Uxs.append(Ux);Uys.append(Uy);tot+=M
        return np.concatenate(Uxs),np.concatenate(Uys),tot/essais
    def boucle(s,V,a,impair):                                 # exact <Re W> on a rectangle of a faces
        d=s.d; q=s.q; p=(d%2==1) if impair else np.ones(len(d),bool)
        qm=np.concatenate([[0],q[:-1]]); qp=np.concatenate([q[1:],[0]])
        num=q**(V-a)*((d+1)*qp**a+(d-1)*qm**a)/(2*d); return num[p].sum()/(q[p]**V).sum()
    def Y(s,V,impair):
        p=(s.d%2==1) if impair else np.ones(len(s.d),bool); return np.log((s.q[p]**V).sum())

def Ad(u):
    a,x,y,z=np.moveaxis(u,-1,0)
    return np.stack([np.stack([a*a+x*x-y*y-z*z,2*(x*y-a*z),2*(x*z+a*y)],-1),np.stack([2*(x*y+a*z),a*a-x*x+y*y-z*z,2*(y*z-a*x)],-1),
                     np.stack([2*(x*z-a*y),2*(y*z+a*x),a*a-x*x-y*y+z*z],-1)],-2)

def poids(rng,beta,Ux,Uy,tau,nv):
    # block Cholesky of the cyclic Laplacian (blocks = columns x, size 3n), cost m (3n)^3
    m,n=Ux.shape[:2]; b=3*n; Rx=-Ad(Ux); Ry=-Ad(Uy); iy=np.arange(n); jy=np.roll(iy,-1)
    def diagb(x):
        D=np.zeros((n,3,n,3)); 
        for i in range(3): D[iy,i,iy,i]=4+tau
        np.add.at(D,(iy,slice(None),jy,slice(None)),Ry[x]); np.add.at(D,(jy,slice(None),iy,slice(None)),np.swapaxes(Ry[x],1,2)); return D.reshape(b,b)
    def coup(x):                                                   # block (x,x+1)
        C=np.zeros((n,3,n,3)); C[iy,:,iy,:]=Rx[x]; return C.reshape(b,b)
    G=[];A=[];B=[]; S=diagb(0); W=coup(m-1); der=diagb(m-1); ld=0.
    for x in range(m-1):
        g=cholesky(S,lower=True,check_finite=False); G.append(g); ld+=2*np.log(np.diag(g)).sum()
        if x==m-2: W=W+coup(x).T
        else:
            a=solve_triangular(g,coup(x),lower=True,check_finite=False).T; A.append(a)
        w=solve_triangular(g,W.T,lower=True,check_finite=False).T; B.append(w); der=der-w@w.T
        if x<m-2: S=diagb(x+1)-a@a.T; W=-w@a.T
    g=cholesky(der,lower=True,check_finite=False); G.append(g); ld+=2*np.log(np.diag(g)).sum()
    z=rng.normal(size=(m,b,nv)); v=np.empty((m,b,nv)); v[m-1]=solve_triangular(g,z[m-1],lower=True,trans=1,check_finite=False)
    for x in range(m-2,-1,-1):
        y=z[x]-B[x].T@v[m-1]
        if x<m-2: y=y-A[x].T@v[x+1]
        v[x]=solve_triangular(G[x],y,lower=True,trans=1,check_finite=False)
    r=(v.reshape(m,n,3,nv)**2).sum(2)/beta; dedans=(r<1).all((0,1)); r=np.minimum(r,1-1e-12); h=np.sqrt(1-r)
    e=-np.log(h).sum((0,1))-.5*beta*(((h-np.roll(h,-1,0))**2).sum((0,1))+((h-np.roll(h,-1,1))**2).sum((0,1)))+.5*beta*tau*r.sum((0,1))
    return -.5*ld, np.where(dedans,e,-np.inf)

def hh(U,ax,k): return U if k==1 else mul(U,hh(np.roll(U,-1,ax),ax,k-1))
def bcl(Ux,Uy,a,b): return mul(mul(hh(Ux,1,a),np.roll(hh(Uy,2,b),-a,1)),mul(inv(np.roll(hh(Ux,1,a),-b,2)),inv(hh(Uy,2,b))))[...,0]
def exact(ym,V,a,impair):                                    # exact mean of Re W (or of 4 Re W^2 - 1 if impair) on a faces
    d=ym.d; q=ym.q; D=len(d); p=(d%2==1) if impair else np.ones(D,bool)
    e=lambda k: np.where((d+k>=1)&(d+k<=D),q[np.clip(d+k-1,0,D-1)],0)
    num=((d+1)*e(1)**a+(d-1)*e(-1)**a)/(2*d) if not impair else ((d+2)*e(2)**a+d*e(0)**a*(d>1)+(d-2)*e(-2)**a*(d>2))/d
    return (q[p]**(V-a)*num[p]).sum()/(q[p]**V).sum()

if __name__=='__main__':
    beta=float(sys.argv[1]); l=int(sys.argv[2]); NA,NB=int(sys.argv[3]),int(sys.argv[4]); impair=int(sys.argv[5]); g=int(sys.argv[6])
    tb=float(sys.argv[7]) if len(sys.argv)>7 else .3; sec=.88*float(sys.argv[8]) if len(sys.argv)>8 else 200   # margin before the time limit
    t0=time.time(); rng=np.random.default_rng([36,5,int(beta),l,impair,g]); ym=YM(beta); res=[]; ff=(lambda c:4*c*c-1) if impair else (lambda c:c)
    tailles=[(1,1),(1,2),(2,2),(2,4),(l//2,l//2)]+([(l//2,l)] if l>=6 else [])+([(4,4)] if l>=12 else [])
    for m,n,N,part in ((l,2*l,NA,.42),(2*l,2*l,NB,1.)):
        V=m*n; X=[]; fin=t0+sec*part; ob=[]
        while len(X)<N and time.time()<fin:
            Ux,Uy,acc=ym.tirage(rng,m,n,200 if V<=1024 else 40,impair)
            B=np.stack([.5*(ff(bcl(Ux,Uy,a,b))+ff(bcl(Ux,Uy,b,a))).mean((1,2)) for a,b in tailles]
                       +[(4*hh(Ux,1,m)[:,0,:,0]**2-1).mean(1),(4*hh(Uy,2,n)[:,:,0,0]**2-1).mean(1)],1)   # holonomies of the two cycles, adjoint character
            for i in range(len(Ux)):
                ld,e=poids(rng,beta,Ux[i],Uy[i],tb/beta,96 if V<=128 else 64 if V<=600 else 32); k=e.max()
                X.append((ld,k+np.log(np.exp(e-k).mean()))); ob.append(B[i])
                if time.time()>fin: break
        X=np.array(X); w=X[:,0]+X[:,1]; c=w.max(); W=np.exp(w-c); N=len(W); mu=W.mean(); err=W.std(ddof=1)/np.sqrt(N)/mu
        # control variates: loops with known exact means
        pq=(ym.d%2==1) if impair else np.ones(len(ym.d),bool); hol=(ym.q[pq&(ym.d>1)]**V).sum()/(ym.q[pq]**V).sum()
        ob=np.array(ob)-np.array([exact(ym,V,a*b,impair) for a,b in tailles]+[hol,hol]); z=ob.mean(0)/(ob.std(0,ddof=1)/np.sqrt(N))
        cf=np.linalg.lstsq(np.c_[np.ones(N),ob],W,rcond=None)[0]; r=W-ob@cf[1:]; mc=r.mean(); ec=r.std(ddof=1)/np.sqrt(N-3-len(tailles))/mc
        res.append((np.log(mc)+c,ec,np.log(mu)+c,err))
        print(f'tore {m}x{n} N={N} acceptation {acc:.3f}  log G + cte : brut {np.log(mu)+c:.4f} +- {err:.4f}, avec controle {np.log(mc)+c:.4f} +- {ec:.4f}  '
              f'var(-ld/2)={X[:,0].var():.3f}  E[log E e^R]*beta/site={np.mean(X[:,1])/V*beta:.4f}  boucles, ecarts/erreur {np.round(z,1)}  {time.time()-t0:.0f} s'); sys.stdout.flush()
    A=2*l*l; dY=2*ym.Y(A,impair)-ym.Y(2*A,impair)
    for nom,i in (('brut',2),('controle',0)):
        d=2*res[0][i]-res[1][i]; ed=np.hypot(2*res[0][i+1],res[1][i+1])
        print(f'RES {nom:8s} beta={beta:g} l={l} impair={impair} graine={g} : 2logG_A-logG_B = {d:.4f} +- {ed:.4f} ; jauge pure {dY:.5f} ; '
          +(f'log(P_A^2/P_B) = {dY+d:.4f} (seuil {np.log(1.25):.4f})' if impair else f'log(Z_A^2/Z_B) = {np.log(2)+dY+d:.4f} (seuil {np.log(2.5):.4f})')+f' +- {ed:.4f}')
