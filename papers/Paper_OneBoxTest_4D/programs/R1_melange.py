"""Second controle de bout en bout, sur des modeles exacts qui ne sont PAS des produits sur les plans :
somme directe de deux gaz de tubes (deux "phases"), la seconde avec le poids exp(-eps * volume).
La somme de deux familles qui verifient (S) et (T) les verifie (somme directe des espaces).
Les coefficients mixtes w_h ne sont plus des produits. (Controle, pas une preuve.)"""
import sys, itertools
sys.path.insert(0,__file__.rsplit('/',1)[0])
from R1_moteur import *
import R1_modele as Mo
from mpmath import mp, mpf, log, exp
class Melange(Mo.Modele):
    def __init__(s,phases,N=2):
        Mo.Modele.__init__(s,'0',('0.5',),N); s.ph=[(mpf(e),None if ts is None else [mpf(t) for t in ts]) for e,ts in phases]
        # ts = None : phase plate de l'exemple (iv), Z_kappa = N^3 si kappa est trivial, 0 sinon (flux electrique sans cout)
    def cpm(s,i,Lin,Lout):
        n=Lout[0]*Lout[1]; N=s.N; p=mpf(1); m=mpf(1)
        for t in s.ph[i][1]:
            tau=t**(Lin[0]*Lin[1]); p*=(1+(N-1)*tau)**n; m*=(1-tau)**n
        return (p+(N-1)*m)/N,(N-1)*(p-m)/N,p,m
    def logWi(s,i,L):
        tot=-s.ph[i][0]*L[0]*L[1]*L[2]*L[3]
        if s.ph[i][1] is None: return tot-3*log(mpf(s.N))
        for a,b in itertools.combinations(range(4),2):
            k,l=[q for q in range(4) if q not in (a,b)]
            tot+=log(s.cpm(i,(L[a],L[b]),(L[k],L[l]))[0])
        return tot
    def logW(s,L):
        return log(sum(exp(s.logWi(i,L)) for i in range(len(s.ph))))
    def flux_rel(s,Lin,Lout):
        L=tuple(Lin)+tuple(Lout); num=mpf(0); den=mpf(0)
        for i in range(len(s.ph)):
            w=exp(s.logWi(i,L)); den+=w
            if s.ph[i][1] is None: num+=w*(s.N-1); continue
            cp,cm,_,_=s.cpm(i,Lin,Lout); num+=w*cm/cp
        return num/den
    def secteurs(s,t0,sec,periodique=False):
        """pour chaque m (trivial ou non sur chacun des 3 plans de la section) : liste des (log lambda_i * t0, E_i(t0))."""
        out={}
        for m in itertools.product((0,1),repeat=3):
            L=[]
            for i in range(len(s.ph)):
                ll=-s.ph[i][0]*sec[0]*sec[1]*sec[2]*t0
                if s.ph[i][1] is None:
                    if m==(0,0,0): L.append((ll,mpf(s.N)**3 if periodique else mpf(1)))
                    continue
                for idx,(j,k) in enumerate(((0,1),(0,2),(1,2))):
                    l=[q for q in range(3) if q not in (j,k)][0]
                    _,_,p,mm=s.cpm(i,(sec[j],sec[k]),(sec[l],t0))
                    ll+=log(p if m[idx]==0 else mm)
                E=mpf(1)
                for k in range(3):
                    o=[sec[q] for q in range(3) if q!=k]
                    cp,cm,p,mm=s.cpm(i,(t0,sec[k]),o)
                    E*=p if periodique else cp
                L.append((ll,E))
            out[m]=L
        return out
    def capDR(s,l,sec):
        Sa=s.secteurs(3*l//4,sec); S1=s.secteurs(l,sec); Dm=None; Rm=None
        for m in Sa:
            Xa=sum(exp(ll)*E for ll,E in Sa[m]); X1=sum(exp(ll)*E for ll,E in S1[m])
            D=log(Xa)/mpf('0.75')-log(X1)
            R=Xa/exp(max(ll for ll,E in Sa[m]))-1
            Dm=D if Dm is None or D>Dm else Dm; Rm=R if Rm is None or R>Rm else Rm
        return Dm,Rm
    def RZ(s,t0,sec):
        L=s.secteurs(t0,sec,periodique=True)[(0,0,0)]
        return sum(exp(ll)*E for ll,E in L)/exp(max(ll for ll,E in L))-1
    def trou(s,M):
        L=s.secteurs(1,(M,M,M))[(0,0,0)]
        v=sorted((ll for ll,E in L),reverse=True)
        g=v[0]-v[1] if len(v)>1 else mpf(10)**9
        i0=max(range(len(L)),key=lambda i:L[i][0])
        if s.ph[i0][1] is None: return mpf(0)
        return min(g,min(-M*log(t) for t in s.ph[i0][1]))
def admixtion(t1,t2,r,N=2,n=4):
    """seconde phase presque deconfinee (t2 proche de 1), de poids relatif r dans W sur la boite courte."""
    t2=None if t2=='plate' else (t2,)
    mo=Melange([('0',(t1,)),('0',t2)],N); short=(3*n//2,2*n,2*n,2*n)
    eps=(mo.logWi(1,short)-mo.logWi(0,short)-log(mpf(r)))/(short[0]*short[1]*short[2]*short[3])
    return Melange([('0',(t1,)),(eps,t2)],N)
if __name__=='__main__':
    tot=0; bad=0; passes=0; nc=0
    def un(nom,mo,N,t1):
        global tot,bad,passes,nc
        r=Mo.essai('0',(t1,),4,N,modele=mo); nc+=1
        tot+=r['comparaisons']; bad+=len(r['violations']); passes+=r['passe']
        print(nom,'alpha=%.5f phi=%.5f phi_long=%.2e passe=%s'%(r['alpha'],r['phi'],r['phi_long'],r['passe']),
              ('echelles=%d'%r['echelles'] if r['passe'] else ''),
              'rapports exact/borne max : '+' '.join('%s %.3f'%(k,v) for k,v in sorted(r['pire'].items())),
              'VIOLATIONS %s'%r['violations'][:4] if r['violations'] else '',flush=True)
    for N in (2,3):
        for eps in ('0.0012','0.0016','0.002','0.0025','0.003','0.004'):
            for t1,t2 in (('0.8','0.5'),('0.83','0.6'),('0.83','0.86'),('0.85','0.8'),('0.5','0.86'),('0.86','0.88')):
                un('N=%d eps=%s t=%s,%s'%(N,eps,t1,t2),Melange([('0',(t1,)),(eps,(t2,))],N),N,t1)
    print('--- seconde phase presque deconfinee : le flux electrique vit dans un seul secteur magnetique (cas extreme du lemme 4(c)) ---')
    for N in (2,3):
        for t2 in ('0.99','0.999','plate'):
            for r in ('0.0005','0.002','0.005','0.01','0.02'):
                for t1 in ('0.5','0.83'):
                    un('N=%d deconfinee t=%s,%s poids %s'%(N,t1,t2,r),admixtion(t1,t2,r,N),N,t1)
    print('cas :',nc,' cas ou le test passe :',passes,' comparaisons :',tot,' violations :',bad)
    # mutation : le lemme 4(c) sans son facteur est-il detecte par ces modeles ?
    from R1_mutations import MUTANTS
    for nom,cl in MUTANTS:
        nb=0; nv=0; ex=None
        for t2,r in (('0.99','0.002'),('plate','0.0005'),('plate','0.002'),('plate','0.005'),('plate','0.01')):
            try:
                q=Mo.essai('0',('0.83',),4,2,modele=admixtion('0.83',t2,r),classe=cl)
            except ArithmeticError as e:
                nv+=1; ex=('incoherence detectee par le moteur',str(e)); continue
            nb+=q['comparaisons']; nv+=len(q['violations'])
            if q['violations'] and ex is None: ex=q['violations'][0]
        print('mutation %-28s comparaisons %5d  violations %4d  %s'%(nom,nb,nv,'' if ex is None else 'exemple : %s'%(ex,)),flush=True)
