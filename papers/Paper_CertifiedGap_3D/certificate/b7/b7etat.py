"""B7 : minorant de lambda_0(T_nu) sur une section, par la formule d'insertion etat par etat (programme independant de b7col)."""
import ctypes, numpy as np, os, sys, time, math
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import b7cert
from mpmath import iv
lib=ctypes.CDLL(os.path.join(os.path.dirname(os.path.abspath(__file__)),'libb7etat.so')); dp=np.ctypeslib.ndpointer(dtype=np.float64,flags='C_CONTIGUOUS'); ip=np.ctypeslib.ndpointer(dtype=np.int32,flags='C_CONTIGUOUS')
lib.et_init.argtypes=[ctypes.c_int]*3+[dp]*4+[ctypes.c_double]; lib.et_un.argtypes=[ip,dp,dp]; lib.et_somme.argtypes=[ctypes.c_int]*2+[dp]*3; lib.et_somme.restype=ctypes.c_long; lib.et_noeuds.restype=ctypes.c_long
haut=b7cert.haut
def produit(a,b,n):   # coefficients de caracteres du produit de deux fonctions de classe (listes d'intervalles), tronque a n
    r=[iv.mpf(0)]*(n+1)
    for i,x in enumerate(a):
        if x==0: continue
        for j,y in enumerate(b):
            for k in range(abs(i-j),min(i+j,n)+1,2): r[k]=r[k]+x*y
    return r
class Essai:
    def __init__(s,L1,L2,beta,c1=0.,c2=0.,K=20):
        iv.dps=40; s.P=b7cert.Poids(beta,17); s.V=V=L1*L2; s.L=(L1,L2); s.K=K; M=36; w=[(k+1)*s.P.u[k] for k in range(M+1)]; f=[iv.mpf(1),iv.mpf(float(c1)),iv.mpf(float(c2))]; ch1=[iv.mpf(0),iv.mpf(1)]; ch2=[iv.mpf(0),iv.mpf(0),iv.mpf(1)]
        F=produit(w,f,M); G1=produit(F,ch1,M); G2=produit(F,ch2,M); s.F=F; fl=lambda l:np.array([float(x.mid) for x in l[:K+1]]); s.Ff=fl(F); assert (s.Ff>0).all()
        r1=fl([a/b for a,b in zip(G1,F)][:K+1]); r2=fl([a/b for a,b in zip(G2,F)][:K+1]); s.uf=np.array([float(x.mid) for x in s.P.u])
        # troncature k <= K : |A - A_K| <= fl(s) * [V t (n1)^(V-1)] * (facteur des sources), en norme L1 ; majorant commun aux trois sources (sup |somme chi_j| <= 3V)
        t=haut(sum(((k+1)*abs(F[k]) for k in range(K+1,M+1)),iv.mpf(0)))+1e-25; n1=haut(sum((abs(x)*1 for x in F[:1]),iv.mpf(0)))+t+0*1; n1=max(n1,haut(F[0]))*1.0001+abs(c1)*6+abs(c2)*9   # integrale de |F| <= F_0 + ... (F >= 0 si f >= 0)
        t2=haut(sum((3*(k+3)*abs(F[k]) for k in range(K-1,M+1)),iv.mpf(0))); assert t2<1100*t, t2/t
        s.CK=3*V*V*t*n1**(V-1)*1.01; assert lib.et_init(L1,L2,K,s.Ff,r1,r2,s.uf,s.CK)==0
        g=produit(F,f,M); prod=lambda a,b:produit(a,b,M); one=[iv.mpf(1)]; src=[one,ch1,ch2]; tn=lambda a:[a[n]/(n+1) for n in range(13)]; a=tn(g); B=[None,tn(prod(g,ch1)),tn(prod(g,ch2))]; C={(i,j):tn(prod(prod(g,src[i]),src[j])) for i in (1,2) for j in (1,2)}
        s.N=[]
        for nu in (0,1):
            m=[[iv.mpf(0)]*3 for _ in range(3)]
            for n in range(13):
                e=(-1)**(n*nu); an=a[n]
                m[0][0]+=e*an**V
                for i in (1,2): x=e*V*B[i][n]*an**(V-1); m[0][i]+=x; m[i][0]+=x
                for i in (1,2):
                    for j in (1,2): m[i][j]+=e*(V*C[(i,j)][n]*an**(V-1)+V*(V-1)*B[i][n]*B[j][n]*an**(V-2))
            s.N.append(m)   # n >= 13 : a_n^V < 1e-60, couvert par l'elargissement ci-dessous
    def somme(s,Emin,Emax):
        H=np.zeros((2,3,3,64)); er=np.zeros(64); nb=np.zeros(64); t=time.time(); n=lib.et_somme(Emin,Emax,H,er,nb); return H,er,nb,n,time.time()-t
    def borne(s,H,er,nmax=3,nb=None):
        """minorant rigoureux de lambda_0 pour nu = 0,1 : H sommee sur les niveaux, erreurs en norme de Frobenius.
        Troncature k <= K des fonctions F chi_j (j = 1, 2) : leur queue commence a k = K-1, soit moins de 1100 fois celle de F ; D(s) fl(s)^2 <= 1 donne somme D fl^2 <= nombre d'etats."""
        plus=1100*s.CK*math.sqrt(float(nb.sum()) if nb is not None else 1e8)
        out=[]
        for nu in (0,1):
            h=H[nu].sum(axis=-1)[:nmax,:nmax]; h=(h+h.T)/2; N=np.array([[float(x.mid) for x in r[:nmax]] for r in s.N[nu][:nmax]]); w,v=np.linalg.eigh(N); R=v/np.sqrt(w); l,q=np.linalg.eigh(R.T@h@R); y=R@q[:,-1]; y=y/np.abs(y).max()
            # quotient de Rayleigh pour ce y fixe : num >= (|X y| - |dX| |y|)^2, den <= intervalle
            Y=[iv.mpf(float(x)) for x in y]; den=haut(sum((Y[i]*Y[j]*s.N[nu][i][j] for i in range(nmax) for j in range(nmax)),iv.mpf(0)))*(1+1e-12); eX=(math.sqrt(er.sum())+plus)*float(np.abs(y).sum())*(1+1e-9); num=float(y@h@y)*(1-1e-10); lam=max(0.,math.sqrt(num)-eX)**2/den*(1-1e-12); out.append((lam,y,eX))
        return out
