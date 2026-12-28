"""B7 : briques du certificat (toutes les erreurs sont majorees). Voir pont/eventail/B7.md pour les enonces.
Conventions : section L1 x L2, sites (i,j) numerotes i*L2+j ; etiquettes n = 2j par site : E (lien vers x+1), N (lien vers y+1), X (lien virtuel).
Une amplitude A_nu(s) = <s|W_nu|s'> est connue sous la forme x_nu(s) +- [ r(s) + fl(s)*Cs ], fl(s) = prod_l sqrt(n_l+1) >= sup|s(U)|."""
import numpy as np, os, sys, time, json, itertools, math
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import b7col
from mpmath import iv, mp
ICI=os.path.dirname(os.path.abspath(__file__)); CACHE=os.path.join(ICI,'..','B7_cache')
G=1+1e-10   # facteur de surete pour les sommes flottantes de termes positifs (au plus 1e5 termes par somme partielle, erreur < 1e5*2^-53*qq)
# ---------- fonctions de Bessel en intervalles ----------
def bessel_iv(n,x):   # I_n(x), x intervalle mpmath, serie entiere avec reste geometrique
    iv.dps=40; h=x/2; t=iv.mpf(1)
    for k in range(1,n+1): t=t*h/k
    s=t; k=0
    while True:
        k+=1; t=t*h*h/(k*(k+n)); s=s+t
        if k>10 and t.b<iv.mpf(10)**(-38)*s.a and (h*h/((k+1)*(k+1+n))).b<0.5: break
    return s+iv.mpf([0,1])*t*2
class Poids:
    """coefficients du poids w(U) = exp(beta/2 tr U)/c0 = somme (k+1) u_k chi_k(U)"""
    def __init__(s,beta,K=17):
        iv.dps=40; b=iv.mpf(str(beta)); s.beta=str(beta); s.K=K
        i1=bessel_iv(1,b); s.u=[bessel_iv(k+1,b)/i1 for k in range(40)]; s.c0=2*i1/b
        s.wmax=iv.exp(b)/s.c0                               # w(1) = sup w
        s.m2=2*bessel_iv(1,2*b)/(2*b)/s.c0**2                # integrale de w^2
        s.tK=sum(((k+1)**2*s.u[k] for k in range(K+1,40)),iv.mpf(0))+iv.mpf([0,1])*s.u[39]*iv.mpf(10)**5
        s.cf=np.array([float(((k+1)*s.u[k]).mid) for k in range(K+1)]); s.uf=np.array([float(x.mid) for x in s.u])
        # verification : le flottant est a moins de 2^-52 en valeur relative
        for k in range(K+1): assert abs(iv.mpf(float(s.cf[k]))/((k+1)*s.u[k])-1).b<2**-51.9
def haut(x): return float(iv.mpf(x).b)*(1+2**-50) if not isinstance(x,float) else x
# ---------- geometrie ----------
class Section:
    def __init__(s,L1,L2,beta,K=17,poids=None):
        s.L1,s.L2,s.V=L1,L2,L1*L2; s.P=poids or Poids(beta,K); s.beta=str(beta)
        s.C=b7col.Colonnes(L1,L2,beta,K); s.C.cf=s.P.cf; assert K==17; assert s.C.lib.col_init(L1,L2,K,s.P.cf)==0
        s.liens=np.array([e for e in range(3*s.V) if e%3!=2])
    def site(s,i,j): return (i%s.L1)*s.L2+(j%s.L2)
    def perm(s,a,b):   # translation g=(a,b) : etiquette de gs en e = etiquette de s en g^-1 e ; renvoie l'indice source
        p=np.empty(3*s.V,int)
        for i in range(s.L1):
            for j in range(s.L2):
                for c in range(3): p[3*s.site(i+a,j+b)+c]=3*s.site(i,j)+c
        return p
    def chemin(s,a,b): # liens dont le signe deplace la torsion de p0=(0,0) vers (a,b)
        return [3*s.site(i,0)+1 for i in range(1,a+1)]+[3*s.site(a,j)+0 for j in range(1,b+1)]
    def D(s,lab):    # erreur relative <= 80*2^-53 ; boucle sur les liens pour economiser la memoire
        d=np.ones(len(lab))
        for e in s.liens: d*=s.P.uf[lab[:,e]]
        return d
    def E(s,lab): return lab[:,s.liens].astype(np.int64).sum(axis=1)
    def fl(s,lab):
        d=np.ones(len(lab))
        for e in s.liens: d*=lab[:,e]+1.0
        return np.sqrt(d)
    # enumeration complete des reseaux de spins d'energie <= Es dans le secteur de flux (px,py)
    def etats(s,Es,px,py):
        V=s.V; leg=[]
        for i in range(s.L1):
            for j in range(s.L2): leg.append((2*s.site(i,j),2*s.site(i,j)+1,2*s.site(i-1,j),2*s.site(i,j-1)+1))
        last={}
        for v,l in enumerate(leg): last.setdefault(max(l),[]).append(v)
        res=[]; n=[0]*(2*V)
        def ferme():
            if sum(n[2*s.site(0,j)] for j in range(s.L2))%2!=px or sum(n[2*s.site(i,0)+1] for i in range(s.L1))%2!=py: return
            R=[range(max(abs(n[l[0]]-n[l[1]]),abs(n[l[2]]-n[l[3]])),min(n[l[0]]+n[l[1]],n[l[2]]+n[l[3]])+1,2) for l in leg]
            for X in itertools.product(*R):
                lab=[]
                for v in range(V): lab+=[n[2*v],n[2*v+1],X[v]]
                res.append(lab)
        def rec(l,e):
            if l==2*V: ferme(); return
            for x in range(0,Es-e+1):
                n[l]=x; ok=True
                for v in last.get(l,[]):
                    q=[n[a] for a in leg[v]]; t=sum(q)
                    if t%2 or 2*max(q)>t: ok=False; break
                if ok: rec(l+1,e+x)
            n[l]=0
        rec(0,0); a=np.array(res,np.int32).reshape(-1,3*V); return a[np.lexsort(a.T[::-1])]
    def orbites(s,etats):   # representants par translation : liste (rep, [(a,b)]) couvrant chaque etat une fois
        vus={}; reps=[]
        idx={tuple(x):i for i,x in enumerate(etats)}
        for x in etats:
            t=tuple(x)
            if t in vus: continue
            im=[]
            for a in range(s.L1):
                for b in range(s.L2):
                    y=tuple(np.array(x)[s.perm(a,b)])
                    if y not in vus: vus[y]=(len(reps),a,b); im.append((a,b,y))
            reps.append((x,im))
        assert len(vus)==len(etats) and all(k in idx for k in vus); return reps
    def colonne(s,src,Ef,tau,tauk=None,tranches=((0,1000),)):
        """renvoie etiquettes finales, x0, x1, erreur(s) majoree"""
        # choix de l'ordre des portes (rangee de depart, sens) : essai rapide a faible coupure, sans influence sur la validite
        best=None
        for d in range(s.L2):
            for sens in (1,-1):
                o=np.array([s.site(i,d+sens*j) for j in range(s.L2) for i in range(s.L1)],np.int32); s.C.ordre=o; s.C.colonne(src,min(Ef,8 if s.V>4 else 10),1e-6,1e-6); c=int(s.C.lib.col_pic())
                if best is None or c<best[0]: best=(c,o)
        s.C.ordre=best[1]
        P=s.P; V=s.V; morceaux=[]
        for t0,t1 in tranches:
            s.C.lib.col_tranche(t0,t1); morceaux.append(s._col1(src,Ef,tau,tauk))
        s.C.lib.col_tranche(0,1000)
        if len(morceaux)==1: return morceaux[0]
        return tuple(np.concatenate([m[i] for m in morceaux]) for i in range(4))+(max(m[4] for m in morceaux),)
    def _col1(s,src,Ef,tau,tauk):
        k,x0,x1,r,eta,el,pic=s.C.colonne(src,Ef,tau,tauk or tau); lab=s.C.etiquettes(k); P=s.P; V=s.V
        m=math.sqrt(haut(P.m2))*(1+1e-14)
        C=sum((eta[g]+el[g])*(1+1e-9)*m**(V-1-g) for g in range(V))
        sup=float(np.sqrt(np.prod(np.array(src)[s.liens]+1.0)))*(1+1e-14); t=haut(P.tK)
        C+=sup*V*t*(1+t)**V          # troncature du poids a k<=K (norme L1)
        return lab,x0,x1,(r+s.fl(lab)*C)*(1+1e-12),pic
def hache(lab):
    h=np.zeros(len(lab),np.uint64); x=np.uint64(0x9E3779B97F4A7C15)
    m=np.uint64(1)
    with np.errstate(over='ignore'):
        for e in range(lab.shape[1]):
            m=m*x+np.uint64(2*e+1); m=m|np.uint64(1); z=(lab[:,e].astype(np.uint64)+np.uint64(1))*m; h=h+(z^(z>>np.uint64(29)))*np.uint64(0xBF58476D1CE4E5B9)
    return h
class Base:   # base finale ordonnee, recherche par hachage verifiee
    def __init__(s,lab):
        h=hache(lab); o=np.argsort(h); s.h=h[o]; s.lab=lab[o]; assert len(np.unique(s.h))==len(s.h),'collision'
    def indice(s,lab):
        i=np.searchsorted(s.h,hache(lab)); i=np.minimum(i,len(s.h)-1); ok=(s.lab[i]==lab).all(axis=1); return np.where(ok,i,-1)
# ---------- matrice des amplitudes B[s,j] pour une famille de sources, par translation des representants ----------
def fichier(L1,L2,beta,Ef,tau,src): 
    return os.path.join(CACHE,'c%d%d_K17_b%s_E%d_t%.0e_'%(L1,L2,beta,Ef,tau)+''.join('%x'%x for x in src)+'.npz')
def colonnes(S,reps,Ef,tau,limite=None,tranches=((0,1000),)):
    """calcule (ou relit) les colonnes des representants ; s'arrete proprement apres `limite` secondes ; renvoie True si tout est la"""
    os.makedirs(CACHE,exist_ok=True); t0=time.time(); n=0
    for x in reps:
        f=fichier(S.L1,S.L2,S.beta,Ef,tau,x)
        if os.path.exists(f): continue
        if limite and time.time()-t0>limite: return False
        t=time.time(); lab,x0,x1,e,pic=S.colonne(x,Ef,tau,tranches=tranches); np.savez(f+'.tmp.npz',lab=lab.astype(np.uint8),x0=x0,x1=x1,e=e); os.replace(f+'.tmp.npz',f); n+=1
        print(f'colonne {S.L1}x{S.L2} b={S.beta} Ef={Ef} E(source)={int(np.array(x)[S.liens].sum())} N={len(lab)} pic={pic} err max={e.max():.1e} {time.time()-t:.1f}s',flush=True)
    return True
def lit(S,x,Ef,tau):
    z=np.load(fichier(S.L1,S.L2,S.beta,Ef,tau,x)); return z['lab'],z['x0'],z['x1'],z['e']
def absents(S,lab,e):
    """e(s) = r(s) + fl(s) C : majorant de C. Un etat d'arrivee absent de la liste (amplitude ecartee) a une amplitude vraie <= fl(s) C.
    Si la colonne a ete calculee par tranches, C differe d'une tranche a l'autre : on prend le maximum de e/fl, qui majore chaque C."""
    return float((e/S.fl(lab)).max())*(1+1e-12)
def matrice(S,sources,Ef,tau,base=None):
    """B[nu][s,j], e[s,j] pour toutes les translatees ; sources : liste (rep, images)"""
    cols=[]; labs=[]
    for x,im in sources: cols.append(lit(S,x,Ef,tau))
    if base is None:
        # union des arrivees de toutes les translatees
        vus=None; labs=None
        for (x,im),c in zip(sources,cols):
            for a,b,y in im:
                g=c[0][:,S.perm(a,b)].astype(np.uint8); h=hache(g)
                if vus is None: o=np.argsort(h); vus,labs=h[o],g[o]; assert len(np.unique(vus))==len(vus); continue
                q=np.minimum(np.searchsorted(vus,h),len(vus)-1); nouv=vus[q]!=h; assert (labs[q[~nouv]]==g[~nouv]).all(),'collision'
                if nouv.any(): vus=np.concatenate([vus,h[nouv]]); labs=np.concatenate([labs,g[nouv]]); o=np.argsort(vus); vus,labs=vus[o],labs[o]; assert len(np.unique(vus))==len(vus)
        base=Base(labs.astype(np.int32))
    n=sum(len(im) for x,im in sources); N=len(base.lab); B=[np.zeros((N,n)),np.zeros((N,n))]; e=np.zeros((N,n)); liste=[]; j=0; flb=S.fl(base.lab)
    for (x,im),(lab,x0,x1,er) in zip(sources,cols):
        Cx=absents(S,lab,er)
        for a,b,y in im:
            e[:,j]=flb*Cx
            g=lab[:,S.perm(a,b)]; i=base.indice(g); assert (i>=0).all()
            P=S.chemin(a,b); sg=1-2*(g[:,P].astype(np.int64).sum(axis=1)%2) if P else 1; sy=1-2*(sum(y[l] for l in P)%2) if P else 1
            B[0][i,j]=x0; B[1][i,j]=x1*sg*sy; e[i,j]=er; liste.append(y); j+=1
    return base,B,e,np.array(liste,np.int32)
def affine(S,sources,Es,base,B,e,tau=1e-16):
    """remplace les lignes E(s)<=Es de B (donc la matrice N) par un calcul plus precis, coupure Es"""
    pos=np.where(S.E(base.lab)<=Es)[0]; sub=Base(base.lab[pos]); inv=base.indice(sub.lab); flb=S.fl(base.lab); j=0
    for x,im in sources:
        f=fichier(S.L1,S.L2,S.beta,Es,tau,x)
        if not os.path.exists(f):
            lab,x0,x1,er,pic=S.colonne(x,Es,tau); np.savez(f+'.tmp.npz',lab=lab.astype(np.uint8),x0=x0,x1=x1,e=er); os.replace(f+'.tmp.npz',f)
        lab,x0,x1,er=lit(S,x,Es,tau); Cx=absents(S,lab,er)
        for a,b,y in im:
            g=lab[:,S.perm(a,b)]; i=sub.indice(g); ok=i>=0; assert ok.all() or (np.abs(x0[~ok]).max()<1e-9); P=S.chemin(a,b); sg=1-2*(g[:,P].astype(np.int64).sum(axis=1)%2) if P else np.ones(len(g)); sy=1-2*(sum(y[l] for l in P)%2) if P else 1
            for nu,v in ((0,x0),(1,x1*sg*sy)):
                col=np.zeros(len(sub.lab)); col[i[ok]]=v[ok]; assert np.all(np.abs(col-B[nu][inv,j])<=1.0001*(e[inv,j]+flb[inv]*Cx+er.max())),'deux calculs incompatibles'; B[nu][inv,j]=col
            ee=flb[inv]*Cx; ee[i[ok]]=er[ok]; e[inv,j]=ee; j+=1
# ---------- valeurs propres : minorants rigoureux ----------
def gam(n): return 1.01*n*2.0**-53
def ritz(S,base,B,e,srcs,Y=None,Ef=None):
    """minorants mu_1>=mu_2>=... des plus grandes valeurs propres de T_nu dans le secteur, espace d'essai W^{1/2} vect(Y).
    B : amplitudes (N,n) ; srcs : etiquettes des sources (n) ; Y : combinaisons (n,m) ou None."""
    D=S.D(base.lab); pos=base.indice(srcs); assert (pos>=0).all()
    if Ef is not None: D=np.where(S.E(base.lab)<=Ef,D,0.)
    sq=np.sqrt(D)[:,None]; X=sq*B; eX=float(np.sqrt(((sq*e)**2).sum()))*G+float(np.sqrt((X**2).sum()))*1e-13
    N=B[pos]; eN=float(np.sqrt((e[pos]**2).sum()))*G
    if Y is not None:
        nY=float(np.linalg.norm(Y))*G; X1=X@Y; eX=eX*nY+gam(Y.shape[0]+2)*float(np.linalg.norm(X))*nY; N1=Y.T@(N@Y); eN=eN*nY**2+2*gam(Y.shape[0]+2)*float(np.linalg.norm(N))*nY**2; X,N=X1,N1
    N=(N+N.T)/2; nX=float(np.linalg.norm(X))*G; H=X.T@X
    w,v=np.linalg.eigh(N); assert w[0]>10*eN+1e-9,('N mal conditionnee',w[0],eN); R=v/np.sqrt(w)
    w2,v2=np.linalg.eigh(R.T@H@R); R=R@v2[:,::-1]
    # congruence finale, erreurs majorees. Norme d'operateur de R : ||R||^2 = ||M||, M = R^T R, ||M||^8 <= ||M^4||_F^2
    n=len(w); nR=float(np.linalg.norm(R))*G; M=R.T@R; M2=M@M; M4=M2@M2; r2=(float(np.linalg.norm(M4))*(1+1e-6))**0.25; r1=math.sqrt(r2)*(1+1e-12)
    # (les arrondis du calcul de M^4 sont < 1e-10 en valeur relative de ||M||_F^4 ; facteur 1+1e-6 verifie ci-dessous)
    assert 8*gam(n+2)*(float(np.linalg.norm(M)))**4<1e-7*float(np.linalg.norm(M4))
    H1=R.T@(H@R); N1=R.T@(N@R); d=np.diag(H1).copy()
    aH=(gam(len(X)+4)*nX**2)*r2+3*gam(n+2)*nR**2*float(np.linalg.norm(H))*G; aN=3*gam(n+2)*nR**2*float(np.linalg.norm(N))*G
    offc=float(np.linalg.norm(H1-np.diag(d)))*G+aH          # valeurs propres de R^T X^T X R : celles de diag(d) a offc pres (Weyl)
    b=float(np.linalg.norm(N1-np.eye(n)))*G+r2*eN+aN; assert b<0.5
    # valeurs singulieres : sigma_i((X+dX)R) >= sigma_i(XR) - |dX R|, |dX R| <= r1 eX ; puis lambda_i(H,N) >= sigma_i^2/(1+b)
    sg=np.sqrt(np.maximum(np.sort(d)[::-1]-offc,0))*(1-1e-14)-r1*eX*(1+1e-12); mu=np.maximum(sg,0)**2/(1+b)*(1-1e-12)
    return mu,dict(offc=offc,sing=r1*eX,b=b,eX=eX,eN=eN,Nmin=float(w[0]))

class _W2:   # poids w(U)^2 : coefficients c2 (k+1) u_k(2 beta)
    def __init__(s,P,K=17):
        iv.dps=40; b2=2*iv.mpf(P.beta); i1=bessel_iv(1,b2); u2=[bessel_iv(k+1,b2)/i1 for k in range(40)]; c2=P.m2; s.K=K; s.cf=np.array([float(((k+1)*u2[k]*c2).mid) for k in range(K+1)])
        i4=bessel_iv(1,4*iv.mpf(P.beta)); s.m2=2*i4/(4*iv.mpf(P.beta))/P.c0**4; s.tK=haut(sum(((k+1)**2*u2[k] for k in range(K+1,40)),iv.mpf(0))*c2)+1e-15; s.sup=haut(P.wmax)**2
def diagW2(S,liste,tau=1e-9):
    """majorants de <s|W_nu^2|s>, nu = 0,1 (meme moteur, poids w^2, arrivee imposee)"""
    w=_W2(S.P); L=S.C.lib; assert L.col_init(S.L1,S.L2,w.K,w.cf)==0; m4=math.sqrt(haut(w.m2))*(1+1e-14); V=S.V; r=np.empty((len(liste),2)); S.C.ordre=np.array([S.site(i,j) for j in range(S.L2) for i in range(S.L1)],np.int32)
    for q,x in enumerate(liste):
        k,y0,y1,rr,eta,el,_=S.C.colonne(x,10**6,tau,tau,0,x); f=float(np.prod(np.array(x)[S.liens]+1.0)); C=sum((eta[g]+el[g])*(1+1e-9)*m4**(V-1-g) for g in range(V))
        e=(rr[0] if len(rr) else 0)+math.sqrt(f)*C+f*V*w.tK*(haut(S.P.m2)+w.tK)**(V-1); r[q]=[(abs(y0[0]) if len(y0) else 0)+e,(abs(y1[0]) if len(y1) else 0)+e]   # troncature en k : norme sup sur une plaquette, integrale m2 sur les V-1 autres (independantes)
    assert L.col_init(S.L1,S.L2,S.P.K,S.P.cf)==0; return r*(1+1e-9)

def somme_Dfl2(S,nm=24):
    """somme de D(s) prod(n_l+1) sur TOUS les reseaux de spins de la section 2 x L2 (tous flux), par matrice de transfert des sommets ; etiquettes <= nm.
    Reste n > 24 : <= 4V (somme_{n>24}(n+1)^2 u_n)(somme_n (n+1)^2 u_n)^(2V-1) < 1e-15, couvert par le facteur 1+1e-9."""
    assert S.L1==2; n=nm+1; u=np.array([float(S.P.u[k].b) for k in range(n)])*(1+1e-14); w=u*(np.arange(n)+1.0); a=np.arange(n); sm=a[:,None]+a[None,:]; df=np.abs(a[:,None]-a[None,:])
    lo=np.maximum(df[:,:,None,None],df[None,None,:,:]); hi=np.minimum(sm[:,:,None,None],sm[None,None,:,:]); mu=np.where((sm[:,:,None,None]+sm[None,None,:,:])%2==0,np.maximum(0,(hi-lo)//2+1),0).astype(float)
    A=mu*w[:,None,None,None]*w[None,:,None,None]; B=(A.transpose(1,3,0,2).reshape(n*n,n*n)@A.transpose(2,0,1,3).reshape(n*n,n*n)).reshape(n,n,n,n).transpose(0,2,1,3).reshape(n*n,n*n)
    return float(np.trace(np.linalg.matrix_power(B,S.L2)))*(1+1e-9)
