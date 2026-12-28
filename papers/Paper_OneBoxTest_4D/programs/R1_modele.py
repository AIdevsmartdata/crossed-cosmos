"""Controle de bout en bout sur un modele exact qui verifie (S) et (T) (pas une preuve).
Modele, groupe cyclique d'ordre N : Z_kappa(L) = Zlibre(L) * prod_{plans p=(i,j)} prod_{t} f(kappa_p)^(L_k L_l),
 f(0) = 1 + (N-1) t^(L_i L_j), f(kappa) = 1 - t^(L_i L_j) sinon (N = 2 : 1 + (-1)^kappa t^(L_i L_j)).
 - Zlibre : champ libre massif de l'article (produit des 1 - c x y z w), sans flux ;
 - second facteur : gaz de tubes de flux independants, un par position transverse.
On donne au moteur des hypotheses a peine plus grandes que les valeurs exactes, et on compare
CHAQUE borne gardee par le moteur (log W, flux, plafonds, R_Z, trou) a la valeur exacte."""
import sys, itertools
sys.path.insert(0,__file__.rsplit('/',1)[0])
from R1_moteur import *
from mpmath import mp, mpf, log, exp, cos, pi, sqrt
mp.dps=60
def Dset(a): return [cos(pi*(2*j+1)/(2*a))**2 for j in range(a//2)]
class Modele:
    def __init__(s,c,ts,N=2): s.c=mpf(c); s.ts=[mpf(t) for t in ts]; s.N=N; s.memo={}
    def logZlibre(s,L):
        key=tuple(sorted(L))
        if key not in s.memo:
            Ds=[Dset(int(l)//2) for l in key]
            tot=mpf(0)
            for x in Ds[0]:
                for y in Ds[1]:
                    xy=s.c*x*y
                    for z in Ds[2]:
                        for w in Ds[3]: tot+=log(1-xy*z*w)
            s.memo[key]=tot
        return s.memo[key]
    def plan(s,Lin,Lout):
        n=Lout[0]*Lout[1]; N=s.N; p=mpf(1); m=mpf(1)
        for t in s.ts:
            tau=t**(Lin[0]*Lin[1]); p*=(1+(N-1)*tau)**n; m*=(1-tau)**n
        return (p+(N-1)*m)/N,(N-1)*(p-m)/N
    def logW(s,L):
        tot=s.logZlibre(L)
        for i,j in itertools.combinations(range(4),2):
            k,l=[q for q in range(4) if q not in (i,j)]
            tot+=log(s.plan((L[i],L[j]),(L[k],L[l]))[0])
        return tot
    def flux_rel(s,Lin,Lout):
        cp,cm=s.plan(Lin,Lout); return cm/cp
    def R(s,t0,sec):
        """R des traces neutres (tous secteurs magnetiques) au temps t0 sur la section sec (pas de reseau)."""
        r=mpf(1)
        for y in Dset(int(sec[0])//2):
            for z in Dset(int(sec[1])//2):
                for w in Dset(int(sec[2])//2):
                    sg=s.c*y*z*w; q=sqrt(1-sg); r*=1+((1-q)/(1+q))**(mpf(t0)/2)
        for k in range(3):
            o=[sec[q] for q in range(3) if q!=k]
            r*=s.plan((t0,sec[k]),o)[0]
        return r-1
    def capDR(s,l,sec):
        """(max sur m de D_{a,1}(X^m), max sur m de R_{X^m}(a)) sur la section sec, unite l."""
        Ra=s.R(3*l//4,sec); R1=s.R(l,sec)
        return log(1+Ra)/mpf('0.75')-log(1+R1),Ra
    def RZ(s,t0,sec):
        r=mpf(1)
        for y in Dset(int(sec[0])//2):
            for z in Dset(int(sec[1])//2):
                for w in Dset(int(sec[2])//2):
                    sg=s.c*y*z*w; q=sqrt(1-sg); r*=1+((1-q)/(1+q))**(mpf(t0)/2)
        for k in range(3):
            o=[sec[q] for q in range(3) if q!=k]
            for t in s.ts: r*=(1+(s.N-1)*t**(t0*sec[k]))**(o[0]*o[1])
        return r-1
    def trou(s,M):
        sg=s.c*cos(pi/M)**6; q=sqrt(1-sg)
        g=min(-M*log(t) for t in s.ts)
        return g if q==1 else min(log((1+q)/(1-q))/2, g)
def essai(c,ts,n,N=2,marge=1.0001,verbose=False,classe=Moteur,modele=None):
    mo=modele if modele is not None else Modele(c,ts,N); ell=[2*n]
    short=(3*n//2,2*n,2*n,2*n); cube=(2*n,)*4
    alpha=4*mo.logW(short)-3*mo.logW(cube)
    phi=mo.flux_rel((short[0],short[1]),(short[2],short[3]))
    phil=mo.flux_rel((short[1],short[2]),(short[0],short[3]))
    M=classe(N,Flo()); viol=[]; nb=[0]; pire={}
    def cmp(nom,exact,borne,sens):
        nb[0]+=1
        e=float(exact); b=float(borne)
        bad=(e>b+1e-13*(1+abs(b))) if sens=='<=' else (e<b-1e-13*(1+abs(b)))
        if sens=='<=' and b>0 and e>0 and nom[0] in ('U','cap R','RZ','alpha_k','tour'): pire[nom[0]]=max(pire.get(nom[0],0),e/b)
        if nom[0]=='wu' and b>0: pire['wu']=max(pire.get('wu',0),e/b)
        if bad: viol.append((nom,e,sens,b))
    def espion(Mt):
        l=ell[0]; w0=mo.logW((l,)*4); v0=mpf(l)**4
        def lat(L): return tuple(int(x*l) for x in L)
        for L,b in Mt.wu.items():
            LL=lat(L); vol=mpf(LL[0]*LL[1]*LL[2]*LL[3])/v0
            cmp(('wu',L),mo.logW(LL)-vol*w0,b,'<=')
        for L,b in Mt.wl.items():
            LL=lat(L); vol=mpf(LL[0]*LL[1]*LL[2]*LL[3])/v0
            cmp(('wl',L),mo.logW(LL)-vol*w0,b,'>=')
        for (L,(pin,pout)),b in Mt.U.items():
            LL=lat(L); vol=mpf(LL[0]*LL[1]*LL[2]*LL[3])/v0
            u=mo.flux_rel(lat(pin),lat(pout))*exp(mo.logW(LL)-vol*w0)
            cmp(('U',L,pin,pout),u,b,'<=')
        for sig,x in Mt.cap.items():
            sec=lat(sig); D,Ra=mo.capDR(l,sec)
            cmp(('cap D',sig),D,Mt.d(A_,1,float(x)),'<=')
            cmp(('cap R',sig),Ra,float(x)**0.75,'<=')
        ell[0]*=2
    M.espion=espion
    res=M.chaine(float(alpha)*marge,float(phi)*marge,0.0033,K=6)
    out=dict(alpha=float(alpha),phi=float(phi),phi_long=float(phil),passe=res is not None,comparaisons=nb[0],violations=viol,pire=pire)
    if res is not None:
        k,rho,hist=res
        # etats successifs
        for h in hist:
            l=2*n*2**h['k']; sec=(l,l,l)
            ak=4*mo.logW((3*l//4,l,l,l))-3*mo.logW((l,)*4)
            cmp(('alpha_k',h['k']),ak,h['alpha'],'<=')
            if h['RZ'] is not None: cmp(('RZ',h['k']),mo.RZ(3*l//4,sec),h['RZ'],'<=')
        f=M.fin(rho,1e-3)
        Nk=2**k*n; c0=1e9
        if f is not None:
            for j,(r,x,y,z) in enumerate(f[0]): c0=min(c0,-math.log(z)/2**(k+j))
            c0=min(c0,1.2412/2**(k+len(f[0])))
            for Mm in (2**(k+1)*n,2**(k+1)*n+2,2**(k+2)*n,2**(k+5)*n,10**6):
                cmp(('trou',Mm),mo.trou(Mm)*n,c0,'>=')
            # R_Z apres chaque tour, aux cotes 2N_j et 4N_j, temps 3N_j/2
            rr=rho
            for j,(r,x,y,z) in enumerate(f[0]):
                Nj=2**(k+j)*n
                for Mm in (2*Nj,3*Nj,4*Nj):
                    cmp(('tour',j,Mm),mo.RZ(3*Nj//2,(Mm,Mm,Mm)),z**1.5,'<=')
        out.update(echelles=k,c=c0,trou_exact_n=float(mo.trou(10**6)*n),comparaisons=nb[0])
    return out
if __name__=='__main__':
    tot=0; bad=0; passes=0
    cas=[]
    for N in (2,3,5):
        for c in ('0','0.5','0.6','0.65','0.7','0.72','0.74'):
            for ts in (('0.5',),('0.8',),('0.83',),('0.85',),('0.86',),('0.87',),('0.88',),('0.8','0.84'),('0.86','0.86')):
                cas.append((N,c,ts))
    for N,c,ts in cas:
        r=essai(c,ts,4,N)
        tot+=r['comparaisons']; bad+=len(r['violations']); passes+=r['passe']
        print('N=%d c=%s t=%s alpha=%.5f phi=%.5f phi_long=%.2e passe=%s'%(N,c,','.join(ts),r['alpha'],r['phi'],r['phi_long'],r['passe']),
              ('echelles=%d c_trou=%.4f trou_exact*n=%.3f'%(r['echelles'],r['c'],r['trou_exact_n']) if r['passe'] else ''),
              'rapports exact/borne max : '+' '.join('%s %.3f'%(k,v) for k,v in sorted(r['pire'].items())),
              'VIOLATIONS %s'%r['violations'][:4] if r['violations'] else '',flush=True)
    print('cas :',len(cas),' cas ou le test passe :',passes,' comparaisons :',tot,' violations :',bad)
