"""Moteur du test a une boite en dimension 4 (piece R1).
Deux modes : flottant (recherche, pas un certificat) et intervalles (mpmath.iv, certificat).
Chaque nombre garde est un majorant (ou un minorant) obtenu par une regle de l'article ;
en mode intervalles on garde l'extremite du bon cote, qui est un rationnel binaire exact.
Usage : voir R1_certificat.py."""
import math, itertools
from fractions import Fraction as Fr

class Flo:
    name='flottant'
    def c(s,x):
        return float(Fr(x)) if isinstance(x,(str,Fr,int)) else x
    def log(s,x): return math.log(x)
    def exp(s,x): return math.exp(x)
    def pw(s,x,e): return x**float(e)
    def up(s,x): return x
    def dn(s,x): return x
    def hi(s,x): return x
    def lo(s,x): return x
    def lt(s,x,y): return x<y
class Itv:
    name='intervalles'
    def __init__(s,dps=40):
        from mpmath import iv
        iv.dps=dps; s.iv=iv
    def c(s,x):
        if isinstance(x,Fr): return s.iv.mpf(x.numerator)/s.iv.mpf(x.denominator)
        if isinstance(x,str): return s.c(Fr(x))
        return s.iv.mpf(x)
    def log(s,x): return s.iv.log(x)
    def exp(s,x): return s.iv.exp(x)
    def pw(s,x,e):
        e=Fr(e)
        if e.denominator==1 and e>=0: return x**int(e)
        return s.iv.exp(s.c(e)*s.iv.log(x))
    def up(s,x): return s.iv.mpf(x.b)
    def dn(s,x): return s.iv.mpf(x.a)
    def hi(s,x): return float(x.b)
    def lo(s,x): return float(x.a)
    def lt(s,x,y): return bool(x<y)

A_=Fr(3,4)
INF=float('inf')

class Moteur:
    def __init__(s,N,B):
        s.N=N; s.G=N**3; s.B=B; s.cN=N*N+N+1
        s.journal=[]; s.espion=None
    # ---- fonctions d ----
    def d(s,ss,b,x):
        B=s.B
        return B.log(1+B.pw(x,ss))/B.c(Fr(ss))-B.log(1+B.pw(x,b))/B.c(Fr(b))
    def inverse(s,ss,b,D,grain=10**9):
        """plus petit x multiple de 1/grain avec D < d(x) certifie ; None si impossible."""
        B=s.B
        if not B.lt(D,s.d(ss,b,B.c(Fr(grain-1,grain)))): return None
        u,v=0,grain-1
        while v-u>1:
            m=(u+v)//2
            if B.lt(D,s.d(ss,b,B.c(Fr(m,grain)))): v=m
            else: u=m
        return Fr(v,grain)
    def mu(s,x,w,ss=A_,b=Fr(1)):
        """d_{b,w}(x)/d_{s,b}(x) : en mode intervalles, un intervalle qui contient la valeur exacte
        (l'expression qui l'emploie est evaluee par intervalles, sans hypothese de signe)."""
        B=s.B; x=B.c(x)
        return s.d(b,w,x)/s.d(ss,b,x)
    # ---- boites : cle = quadruplet trie ; plans = (paire dans le plan, paire hors du plan) ----
    @staticmethod
    def cle(L): return tuple(sorted(L))
    @staticmethod
    def plans(L):
        L=tuple(L); out=set()
        for i,j in itertools.combinations(range(4),2):
            rest=[L[k] for k in range(4) if k not in (i,j)]
            out.add((tuple(sorted((L[i],L[j]))),tuple(sorted(rest))))
        return out
    def nouveau(s):
        s.wu={}; s.wl={}; s.U={}; s.cap={}; s.src={}
    def pose(s,kind,key,val,why):
        """garde val si meilleur ; kind 'wu','U' : majorants ; 'wl' : minorant."""
        B=s.B; tab=getattr(s,kind)
        if kind=='wl':
            if key in tab and not B.lo(val)>B.lo(tab[key]): return False
        else:
            if key in tab and not B.hi(val)<B.hi(tab[key]): return False
        tab[key]=val; s.src[(kind,key)]=why; return True
    def Mplans(s,L,ell):
        """les trois plans qui ne contiennent pas un axe de longueur ell de la boite L."""
        r=list(L); r.remove(ell)
        return [((r[0],r[1]) if r[0]<=r[1] else (r[1],r[0]), tuple(sorted((ell,r[2])))),
                ((r[0],r[2]) if r[0]<=r[2] else (r[2],r[0]), tuple(sorted((ell,r[1])))),
                ((r[1],r[2]) if r[1]<=r[2] else (r[2],r[1]), tuple(sorted((ell,r[0]))))]
    def Eplans(s,L,ell):
        r=list(L); r.remove(ell)
        return [(tuple(sorted((ell,r[k]))),tuple(sorted(r[:k]+r[k+1:]))) for k in range(3)]
    def flux3(s,L,ell):
        v=[s.U.get((L,p)) for p in s.Mplans(L,ell)]
        if any(x is None for x in v): return None
        return sorted(v,key=s.B.hi)
    def V(s,L,ell):
        u=s.flux3(L,ell)
        if u is None: return None
        return s.N**2*u[0]+s.N*u[1]+u[2]
    def S(s,L,ell):
        u=s.flux3(L,ell)
        if u is None: return None
        return s.N**2*u[0]**2+s.N*u[1]**2+u[2]**2
    # ---- regles d'allongement d'un axe de longueur ell en v*ell ----
    def allonge(s,L,ell,v):
        B=s.B; N=s.N; G=s.G; ch=False
        if L not in s.wu: return False
        r=list(L); r.remove(ell); L2=s.cle(r+[ell*v])
        Si=s.S(L,ell); Vi=s.V(L,ell)
        if Si is None: return False
        vv=B.c(v)
        # R2 : majorant de W
        if v<=2:
            wu2=B.up(vv/2*B.log(B.exp(2*s.wu[L])+Si))
        else:
            wu2=B.up(vv*B.log(B.exp(s.wu[L])+Vi))
        ch|=s.pose('wu',L2,wu2,('R2',L,ell,v))
        # R1, R1' : plans qui contiennent l'axe
        for k in range(3):
            p=(tuple(sorted((ell,r[k]))),tuple(sorted(r[:k]+r[k+1:])))
            p2=(tuple(sorted((ell*v,r[k]))),tuple(sorted(r[:k]+r[k+1:])))
            u=s.U.get((L,p))
            if u is None: continue
            g=G*u; h=u+Vi
            base=g if B.hi(g)<B.hi(h) else h
            c1=B.up(u*B.pw(base,Fr(v)-1)) if B.hi(u)>0 else u
            ch|=s.pose('U',(L2,p2),c1,('R1',L,ell,v,p))
        # R3 : plans qui ne contiennent pas l'axe
        if v<=2 and L2 in s.wl:
            for k in range(3):
                others=r[:k]+r[k+1:]
                p=(tuple(sorted(others)),tuple(sorted((ell,r[k]))))
                p2=(tuple(sorted(others)),tuple(sorted((ell*v,r[k]))))
                u=s.U.get((L,p))
                if u is None: continue
                # les deux autres plans magnetiques
                o=[]
                for kk in range(3):
                    if kk==k: continue
                    oth=r[:kk]+r[kk+1:]
                    o.append(s.U[(L,(tuple(sorted(oth)),tuple(sorted((ell,r[kk])))))])
                o.sort(key=B.hi)
                m2=(B.exp(s.wu[L])+u)**2+N**3*o[0]**2+N**2*o[1]**2
                c=B.up(B.pw(m2,Fr(v)/2)-B.exp(s.wl[L2]))
                if B.hi(c)<0: raise ArithmeticError('bornes incoherentes R3')
                ch|=s.pose('U',(L2,p2),c,('R3',L,ell,v,p))
        return ch
    # ---- R8 : minorant de W au temps a depuis le temps 1 (meme section) ; plus generalement t1 -> t0<t1
    def raccourcit(s,L,t1,t0):
        B=s.B
        if L not in s.wl: return False
        Vv=s.V(L,t1); Ss=s.S(L,t1)
        if Vv is None: return False
        W1=B.exp(s.wl[L]); v=B.up(Vv/W1)
        if not B.lt(v,B.c(1)): return False
        e=Fr(t0)/Fr(t1)
        ca=B.c(e*(1-e)/2)*B.pw(1-v,e-2)
        z=1-ca*Ss/W1**2
        if not B.lt(B.c(0),z): return False
        r=list(L); r.remove(t1)
        return s.pose('wl',s.cle(r+[t0]),B.dn(B.c(e)*s.wl[L]+B.log(z)),('R8',L,t1,t0))
    # ---- plafonds par secteur sur la section sig, temps (a,1) ----
    def plafond(s,sig):
        B=s.B; a=A_
        La=s.cle(list(sig)+[a]); L1=s.cle(list(sig)+[Fr(1)])
        if La not in s.wu or L1 not in s.wl: return False
        Va=s.V(La,a); V1=s.V(L1,Fr(1)); S1=s.S(L1,Fr(1))
        if Va is None or V1 is None: return False
        W1=B.exp(s.wl[L1])
        if not B.lt(V1,W1): return False
        D1=B.log(B.exp(s.wu[La])+Va)/B.c(a)-B.log(W1-V1)
        v=B.up(V1/W1)
        if B.hi(v)>0:
            c2=(-B.log(1-v)-v)/v**2
        else: c2=B.c(Fr(1,2))
        D2=s.G*(s.wu[La]/B.c(a)-s.wl[L1]+c2*S1/W1**2)
        D=D1 if B.hi(D1)<B.hi(D2) else D2
        x=s.inverse(a,1,D)
        if x is None: return False
        if sig in s.cap and s.cap[sig]<=x: return False
        s.cap[sig]=x; s.src[('cap',sig)]=('plafond',B.hi(D1),B.hi(D2)); return True
    # ---- R5 : minorant de W au temps w>1 sur la section sig ----
    def prolonge(s,sig,w):
        B=s.B; a=A_
        if sig not in s.cap: return False
        La=s.cle(list(sig)+[a]); L1=s.cle(list(sig)+[Fr(1)])
        m=s.mu(s.cap[sig],w)
        wl=B.dn((1+m)*B.c(w)*s.wl[L1]-m*B.c(Fr(w)/a)*s.wu[La])
        return s.pose('wl',s.cle(list(sig)+[Fr(w)]),wl,('R5',sig,w))
    # ---- une echelle ----
    SECTIONS=[(Fr(1),)*3,(Fr(1),Fr(1),Fr(2)),(Fr(1),Fr(2),Fr(2)),(Fr(2),)*3]
    TEMPS=[A_,Fr(1),Fr(3,2),Fr(2)]
    def echelle(s,alpha,UaE,UaM,Q,x0,wla=None):
        """entree : log W(a)<=alpha/4 avec W(1)=1 sur le cube ; flux absolus au temps a (plans avec ou sans le temps), Q sur le cube ; plafond x0."""
        B=s.B; a=A_; one=Fr(1)
        s.nouveau()
        cube=(one,)*4; court=s.cle([a,one,one,one])
        s.wu[cube]=B.c(0); s.wl[cube]=B.c(0)
        s.U[(cube,((one,one),(one,one)))]=Q
        s.wu[court]=B.up(alpha/4)
        s.U[(court,((a,one),(one,one)))]=UaE
        s.U[(court,((one,one),(a,one)))]=UaM
        s.cap[s.SECTIONS[0]]=x0
        boites=[s.cle(list(sig)+[t]) for sig in s.SECTIONS for t in s.TEMPS]
        for tour in range(40):
            ch=False
            for sig in s.SECTIONS:
                L1=s.cle(list(sig)+[one])
                if L1 in s.wl: ch|=s.raccourcit(L1,one,a)
                ch|=s.plafond(sig)
                for w in (Fr(3,2),Fr(2)): ch|=s.prolonge(sig,w)
            for L in list(s.wu):
                for ell in sorted(set(L)):
                    for v in (Fr(2),Fr(4,3),Fr(3,2)):
                        r=list(L); r.remove(ell); L2=s.cle(r+[ell*v])
                        if L2 in boites: ch|=s.allonge(L,ell,v)
            if not ch: break
        if s.espion: s.espion(s)
        top=s.SECTIONS[3]
        if top not in s.cap: return None
        x3=s.cap[top]
        T=s.cle(list(top)+[Fr(3,2)]); C=s.cle(list(top)+[Fr(2)])
        if T not in s.wu or T not in s.wl or C not in s.wl: return None
        two=Fr(2); th=Fr(3,2)
        pE=((th,two),(two,two)); pM=((two,two),(th,two)); pC=((two,two),(two,two))
        if (T,pE) not in s.U or (T,pM) not in s.U or (C,pC) not in s.U: return None
        Dlin=s.wu[T]/B.c(th)-s.wl[C]/2
        Dcap=s.d(th,2,B.c(x3))
        Dn=Dlin if B.hi(Dlin)<B.hi(Dcap) else Dcap
        al=B.up(6*Dn)
        WT=B.exp(s.wl[T]); WC=B.exp(s.wl[C])
        return dict(alpha=al,qE=B.up(s.U[(T,pE)]/WT),qM=B.up(s.U[(T,pM)]/WT),Q=B.up(s.U[(C,pC)]/WC),x=x3*x3,x3=x3,
                    Dlin=B.hi(Dlin),Dcap=B.hi(Dcap))
    # ---- depart (echelle 0) ----
    def depart(s,alpha,phi,phi2=None):
        B=s.B; a=B.c(A_); N=s.N; G=s.G; cN=s.cN
        alpha=B.c(alpha); phi=B.c(phi)
        A=B.exp(alpha/4); q=B.up(phi*A)
        Q=B.up(B.pw(G*q,Fr(4,3))/G)
        V1=B.up(cN*Q)
        if not B.lt(V1,B.c(1)): return None
        c2=(-B.log(1-V1)-V1)/V1**2 if B.hi(V1)>0 else B.c(Fr(1,2))
        GD=B.up(G*(alpha/3+c2*cN*Q*Q))
        x0=s.inverse(A_,1,GD)
        if x0 is None: return None
        ca=B.c(A_*(1-A_)/2)*B.pw(1-V1,A_-2)
        t=B.up(a*Q+(1+a*V1)*(B.exp(a*GD)-1)/N**2+ca*cN*Q*Q) if N>1 else B.c(0)
        if phi2 is not None:
            t2=B.up(B.c(phi2)*A)
            if B.hi(t2)<B.hi(t): t=t2
        return dict(alpha=alpha,UaE=q,UaM=t,Q=Q,x=x0,GD=B.hi(GD))
    def suite(s,st):
        """etat relatif -> entrees absolues de l'echelle suivante (W(1)=1 sur le nouveau cube)."""
        B=s.B
        A=B.exp(st['alpha']/4)
        return dict(alpha=st['alpha'],UaE=B.up(st['qE']*A),UaM=B.up(st['qM']*A),Q=st['Q'],x=st['x'])
    def RZ(s,e):
        """majorant de R_Z au temps a sur la section cubique (1,1,1) ; None si le niveau dominant n'est pas certifie."""
        B=s.B; N=s.N; a=A_
        # minorant de W(a) : R8 depuis le cube
        V1=s.cN*e['Q']
        if not B.lt(V1,B.c(1)): return None
        ca=B.c(a*(1-a)/2)*B.pw(1-V1,a-2)
        z=1-ca*s.cN*e['Q']**2
        if not B.lt(B.c(0),z): return None
        Wa=B.dn(z)
        Va=s.cN*e['UaM']
        if not B.lt(Va,Wa): return None
        xa=B.pw(B.c(e['x']),a)
        y=(Wa-Va)/(1+xa)
        F=s.G*s.cN*e['UaE']
        if not B.lt(F,y): return None
        return B.up(xa+F/y)
    def chaine(s,alpha,phi,cible,K=8,verbose=False,phi2=None):
        e=s.depart(alpha,phi,phi2)
        if e is None: return None
        B=s.B; out=[]
        for k in range(K):
            r=s.RZ(e)
            out.append(dict(k=k,alpha=B.hi(e['alpha']),UaE=B.hi(e['UaE']),UaM=B.hi(e['UaM']),Q=B.hi(e['Q']),x=float(e['x']),RZ=None if r is None else B.hi(r)))
            if verbose: print(out[-1],flush=True)
            if r is not None and B.lt(r,B.c(cible)): return k,r,out
            if k==K-1: break
            st=s.echelle(e['alpha'],e['UaE'],e['UaM'],e['Q'],e['x'])
            if st is None: return None
            if verbose: print('   ',{kk:(B.hi(v) if kk not in('x','x3','Dlin','Dcap') else float(v)) for kk,v in st.items()},flush=True)
            if B.hi(st['alpha'])>1 or st['x']>Fr(1,4): return None
            e=s.suite(st)
        return None

    # ---- fin periodique : tours de doublement de la section cubique, s=3/2, h=2 ----
    def tour(s,rho):
        """rho >= R_Z(3N/2) sur (2N)^3 ; rend (x,y,z) avec R <= z^(3/2) au temps 3N/2 sur M^3, 2N<=M<=4N."""
        B=s.B; th=Fr(3,2); out=[]
        r=rho
        for _ in range(3):
            D=B.c(Fr(4,3))*B.log(1+r)
            x=s.inverse(th,2,D)
            if x is None: return None
            out.append(x); r=B.up(B.pw(B.c(x),th))
        return out
    def fin(s,rho,seuil,maxi=12):
        """itere les tours jusqu'a rho < seuil. Rend la liste (rho_j,x,y,z)."""
        B=s.B; L=[]
        for j in range(maxi):
            if B.lt(rho,B.c(seuil)): return L,rho
            t=s.tour(rho)
            if t is None: return None
            nxt=B.up(B.pw(B.c(t[2]),3))
            if not B.hi(nxt)<B.hi(rho): return None
            L.append((rho,)+tuple(t)); rho=nxt
        return None
