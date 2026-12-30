"""Elastic walls at one loop (30 December 2026). Box n0 x ... x n_{d-1}, fixed faces, uniform flux in the plane (0,1).
Gauge: Higgs field equal to one on the wall sites (the wall term becomes s|z_l|^2, independent of t), spanning forest on the other sites.
s = None : lambda = 0 (Higgs decoupled) ; s = inf : wall links fixed ; 0 < s < inf : lambda = beta s.
G = -Gamma_1''(0) (exact second derivative of the determinants) ; g = G/Q."""
import numpy as np, itertools, scipy.sparse as sp
from scipy.linalg import lapack
INF=np.inf

class Geo:
    def __init__(o,n):
        d=o.d=len(n); o.n=n
        o.S=list(itertools.product(*[range(k+1) for k in n])); o.idx={s:i for i,s in enumerate(o.S)}
        o.inter=[all(0<s[m]<n[m] for m in range(d)) for s in o.S]
        o.L=[];lid={}
        for s in o.S:
            for m in range(d):
                if s[m]<n[m]:
                    t=list(s);t[m]+=1; lid[(s,m)]=len(o.L); o.L.append((o.idx[s],o.idx[tuple(t)],m))
        touche=[o.inter[a] or o.inter[b] for a,b,m in o.L]; o.touche=touche
        P=[];typ=[]
        for s in o.S:
            for m,k in itertools.combinations(range(d),2):
                if s[m]<n[m] and s[k]<n[k]:
                    sm=list(s);sm[m]+=1; sk=list(s);sk[k]+=1
                    p=(lid[(s,m)],lid[(tuple(sm),k)],lid[(tuple(sk),m)],lid[(s,k)])
                    if any(touche[l] for l in p):
                        P.append(p); typ.append(0 if (m,k)==(0,1) else (2 if m>=2 else 1))
        o.P=np.array(P); o.typ=np.array(typ)
        o.Q=n[0]*n[1]*int(np.prod([k-1 for k in n[2:]]))
    def phases(o,jauge):
        al=np.zeros(len(o.L))
        for l,(a,b,m) in enumerate(o.L):
            x=o.S[a]
            if jauge=='x0':     al[l]= x[0] if m==1 else 0
            elif jauge=='x1':   al[l]=-x[1] if m==0 else 0
            elif jauge=='sym':  al[l]= x[0]/2 if m==1 else (-x[1]/2 if m==0 else 0)
        return al

class Syst:
    """walls : dict {mu: strength} ; strength in (0,inf] ; lam0=True : lambda = 0."""
    def __init__(o,G,murs,lam0=False,jauge='x0'):
        n=G.n; o.G=G
        force=np.zeros(len(G.L))
        for l,(a,b,m) in enumerate(G.L):
            if not G.touche[l]: continue
            x=G.S[a]
            for mu,s in murs.items():
                if mu!=m and 2*x[mu]==n[mu]: force[l]=max(force[l],s)
        higgs=np.zeros(len(G.S),bool)
        if not lam0:
            for i,x in enumerate(G.S):
                higgs[i]=G.inter[i] and any(2*x[mu]==n[mu] and s>0 for mu,s in murs.items())
        else: force[:]=0
        # spanning forest : roots = boundary and Higgs sites
        par=list(range(len(G.S)))
        def f(x):
            while par[x]!=x: par[x]=par[par[x]]; x=par[x]
            return x
        rac=[i for i in range(len(G.S)) if (not G.inter[i]) or higgs[i]]
        for r in rac[1:]: par[f(r)]=f(rac[0])
        fixe=set()
        for l,(a,b,m) in sorted(enumerate(G.L),key=lambda e:0 if (G.inter[e[1][0]] and G.inter[e[1][1]]) else 1):
            if G.touche[l] and f(a)!=f(b): par[f(a)]=f(b); fixe.add(l)
        assert all(force[l]==0 for l in fixe)
        libre=[l for l in range(len(G.L)) if G.touche[l] and l not in fixe and force[l]!=INF]
        pos=-np.ones(len(G.L),int); pos[libre]=np.arange(len(libre)); o.m=len(libre)
        o.force=force[libre]
        al=G.phases(jauge); a=al[G.P]                       # (np,4)
        th=np.stack([a[:,0],a[:,0]+a[:,1],a[:,0]+a[:,1],a[:,0]+a[:,1]-a[:,2]],1)
        o.f=a[:,0]+a[:,1]-a[:,2]-a[:,3]; o.th=th; o.v=pos[G.P]; o.sg=np.array([1,1,-1,-1.])
    def mats(o):
        rows=[];cols=[];m0=[];A=[];M2=[];N2=[];tp=[]
        v,th,fl,sg,typ=o.v,o.th,o.f,o.sg,o.G.typ
        for x in range(4):
            for y in range(4):
                k=(v[:,x]>=0)&(v[:,y]>=0); c=sg[x]*sg[y]
                rows.append(v[k,x]); cols.append(v[k,y]); tp.append(typ[k]); m0.append(np.full(k.sum(),c)); N2.append(-c*fl[k]**2)
                if x==y: A.append(np.zeros(k.sum())); M2.append(-fl[k]**2)
                else:
                    u,w=min(x,y),max(x,y); ka=2*(th[k,w]-th[k,u])-fl[k]
                    A.append(c*ka*(1 if x<y else -1)); M2.append(-c*ka**2)
        r,cc,tp,m0,A,M2,N2=[np.concatenate(z) for z in (rows,cols,tp,m0,A,M2,N2)]
        return r,cc,tp,m0,A,M2,N2

def calc(G,murs,lam0=False,jauge='x0',types=False,u1=False):
    """returns dict : su2 = total G, u1 = neutral part (= Wilson U(1)) ; split by plaquette type if types"""
    o=Syst(G,murs,lam0,jauge); m=o.m
    if m==0: return dict(su2=0.,u1=0.,typ=np.zeros(3),typu=np.zeros(3))
    r,c,tp,m0,A,M2,N2=o.mats()
    K=np.zeros((m,m),order='F'); np.add.at(K,(r,c),m0)
    fin=np.where(np.isfinite(o.force),o.force,0.); K[np.diag_indices(m)]+=fin
    K,info=lapack.dpotrf(K,lower=1,overwrite_a=1); assert info==0
    Ki,info=lapack.dpotri(K,lower=1,overwrite_c=1); assert info==0
    Ki=np.tril(Ki)+np.tril(Ki,-1).T
    k=Ki[r,c]
    u1val=-0.5*np.dot(k,N2)
    out=dict(u1=u1val)
    if u1: out['su2']=None; return out
    As=sp.csr_matrix((A,(r,c)),shape=(m,m)); Y=As@Ki            # Y = A Ki
    if types:
        Z=Ki@Y                                                   # Ki A Ki
        z=Z[c,r]                                                 # tr(A_tau Z) = sum A[r,c] Z[c,r]
        out['typ']=np.array([-(np.dot(k[tp==i],M2[tp==i])+np.dot(A[tp==i],z[tp==i])+0.5*np.dot(k[tp==i],N2[tp==i])) for i in range(3)])
        out['typu']=np.array([-0.5*np.dot(k[tp==i],N2[tp==i]) for i in range(3)])
        out['su2']=out['typ'].sum()
    else:
        trAA=np.einsum('ij,ji->',Y,Y)
        out['su2']=-(np.dot(k,M2)+trAA+0.5*np.dot(k,N2))
    return out
