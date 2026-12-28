"""Certificat par intervalles du test a une boite en dimension 4.
  python -I R1_certificat.py            : toutes les lignes de l'article
  python -I R1_certificat.py N a b      : une ligne, groupe d'ordre N, alpha <= a, phi <= b (fractions)
Sortie : une ligne par echelle, puis les tours periodiques, la constante du trou et la taille M0/n."""
import sys, time
sys.path.insert(0,__file__.rsplit('/',1)[0])
from R1_moteur import *
RHO0=Fr(1,1000)
def queue(M):
    """tour de reference pour la queue : second membre lineaire, rho0 = 1/1000."""
    B=M.B; th=Fr(3,2); r=B.c(RHO0); xs=[]
    for _ in range(3):
        x=M.inverse(th,2,B.c(Fr(4,3))*r); xs.append(x); r=B.up(B.pw(B.c(x),th))
    z0=B.c(xs[2])
    kappa=B.up(z0**2/B.pw(B.c(RHO0),Fr(2,3)))
    assert B.lt(kappa,B.c(1)) and xs[2]<Fr(1,2) and B.lt(z0,kappa)
    m=kappa if B.hi(kappa)>B.hi(z0) else z0
    return xs,kappa,B.dn(-B.log(m))
def fr(x): return str(x) if x.denominator>1 else str(x.numerator)
def liste(M,out,ech=[0]):
    B=M.B
    out.write('=== echelle %d : bornes gardees a la fin des regles (unite = cote du cube de cette echelle) ===\n'%ech[0]); ech[0]+=1
    def boite(L): return '('+','.join(fr(x) for x in L)+')'
    def src(k):
        v=M.src.get(k)
        if v is None: return 'donnee de l etat'
        if v[0] in ('R1',"R1'",'R2','R3'): return '%s : cote %s x %s depuis %s'%({'R1':'lemme 4(c)','R2':'lemme 4(b)','R3':'lemme 4(d)'}[v[0]],fr(v[2]),fr(v[3]),boite(v[1]))
        if v[0]=='R8': return 'lemme 4(e) depuis %s'%boite(v[1])
        if v[0]=='R5': return '(6) avec le plafond de la section %s, temps %s'%(boite(v[1]),fr(v[2]))
        if v[0]=='plafond': return 'plus petit de (7) = %.6e et (8) = %.6e'%(v[1],v[2])
        return str(v)
    for L in sorted(M.wu):
        out.write('boite %s : log W <= %.12e [%s]'%(boite(L),B.hi(M.wu[L]),src(('wu',L))))
        if L in M.wl: out.write(' ; log W >= %.12e [%s]'%(B.lo(M.wl[L]),src(('wl',L))))
        out.write('\n')
        for (LL,(pi,po)) in sorted(k for k in M.U if k[0]==L):
            out.write('    plan de cotes %s, cotes hors du plan %s : u <= %.12e [%s]\n'%(boite(pi),boite(po),B.hi(M.U[(LL,(pi,po))]),src(('U',(LL,(pi,po))))))
    for sig in sorted(M.cap):
        out.write('plafond de la section %s : x = %s [%s]\n'%(boite(sig),fr(M.cap[sig]),src(('cap',sig))))
def ligne(N,alpha,phi,B,K=8,detail=True,fichier=None):
    t0=time.time()
    M=Moteur(N,B)
    if fichier:
        out=open(fichier,'w'); out.write('N=%d alpha<=%s phi<=%s, %s\n'%(N,alpha,phi,B.name)); M.espion=lambda Mt: liste(Mt,out,[0] if not hasattr(M,'_e') else M._e)
        M._e=[0]
    xs,kappa,lq=queue(M)
    if detail: print('  tour de reference : x0,y0,z0 = %s %s %s  kappa<=%.6f  -log kappa >= %.6f'%(float(xs[0]),float(xs[1]),float(xs[2]),B.hi(kappa),B.lo(lq)))
    res=M.chaine(Fr(alpha),Fr(phi),Fr(33,10000),K=K)
    if res is None:
        print('ECHEC N=%d alpha<=%s phi<=%s'%(N,alpha,phi)); return None
    k,rho,hist=res
    print('N=%d  alpha<=%s  phi<=%s  [%s]'%(N,alpha,phi,B.name))
    if detail:
        for h in hist:
            print('  echelle %d : alpha_k<=%.6e  flux(a) %.3e %.3e  Q<=%.3e  x<=%.6e  R_Z(a)<=%s'%(h['k'],h['alpha'],h['UaE'],h['UaM'],h['Q'],h['x'],'-' if h['RZ'] is None else '%.6e'%h['RZ']))
    f=M.fin(rho,RHO0)
    if f is None: print('ECHEC fin periodique'); return None
    tours,rho_fin=f
    # constante : log(l0/l1) >= c/n, c = min sur les tours de -log(z_j)/2^(k+j), puis la queue
    cs=[]
    for j,(r,x,y,z) in enumerate(tours):
        c=B.dn(-B.log(B.c(z))/2**(k+j)); cs.append(c)
        if detail: print('  tour %d : N_j=%d n  rho<=%.6e  x,y,z = %s %s %s  -log z / 2^%d >= %.5f'%(j,2**(k+j),B.hi(r),float(x),float(y),float(z),k+j,B.lo(c)))
    j=len(tours)
    cq=B.dn(lq/2**(k+j)); cs.append(cq)
    if detail: print('  queue depuis N=%d n : rho<=%.3e < 1/1000 ; kappa<=%.5f ; constante >= %.5f'%(2**(k+j),B.hi(rho_fin),B.hi(kappa),B.lo(cq)))
    c=min(B.lo(x) for x in cs)
    if fichier: out.close()
    print('  => trou >= %.5f/n = 1/(%.3f n) pour tout M pair >= %d n   (%.1f s)'%(c,1/c,2**(k+1),time.time()-t0),flush=True)
    return k,c
def temoin_libre(B,J=14):
    """minorant de 4 log P(3/4) - 3 log P(1), P(tau) = prod_{j,k,l>=0} (1+exp(-2 pi tau |(j+1/2,k+1/2,l+1/2)|))."""
    iv=B.iv; pi=iv.pi
    def logP(tau):
        tot=iv.mpf(0)
        for j in range(J):
            for k in range(J):
                for l in range(J):
                    r=iv.sqrt(iv.mpf((2*j+1)**2+(2*k+1)**2+(2*l+1)**2))/2
                    tot+=iv.log(1+iv.exp(-2*pi*tau*r))
        c=2*pi*tau/iv.sqrt(iv.mpf(3)); x=iv.exp(-c)
        queue=iv.exp(-c*3/2)*x**J*((J+2)*(J+1)//2)/(1-x)**3
        return tot,queue
    a,qa=logP(iv.mpf(3)/4); b,qb=logP(iv.mpf(1))
    lo=4*a-3*(b+qb); hi=4*(a+qa)-3*b
    print('temoin libre sans masse : %.7f <= alpha_infini <= %.7f ; exp : %.6f ; log P(3/4) = %.7f, log P(1) = %.7f'%(float(lo.a),float(hi.b),float(iv.exp(lo).a),float(a.a),float(b.a)))
    assert lo>iv.mpf(58)/1000
LIGNES=[(1,'11/1000','0'),
        (2,'1/200','1/64'),(2,'17/2000','1/250'),(2,'13/2000','1/80'),(2,'1/500','1/40'),
        (3,'1/675','1/216'),(4,'1/1600','1/512'),(5,'1/3125','1/1000'),(6,'1/5400','1/1728'),(7,'1/8575','1/2744')]
if __name__=='__main__':
    B=Itv(40) if '--flottant' not in sys.argv else Flo()
    a=[x for x in sys.argv[1:] if not x.startswith('--')]
    if len(a)==3: ligne(int(a[0]),a[1],a[2],B,fichier='--liste' in sys.argv and __file__.rsplit('/',1)[0]+'/R1_liste_N%s.txt'%a[0])
    elif len(a)==2:
        for N in range(int(a[0]),int(a[1])+1): ligne(N,Fr(1,25*N**3),Fr(1,8*N**3),B,detail=False)
    else:
        if B.name=='intervalles':
            iv=B.iv
            assert iv.log(iv.mpf('1.011'))<iv.mpf('0.011') and iv.log(iv.mpf('1.0085'))<iv.mpf('0.0085') and iv.log(iv.mpf('1.0065'))<iv.mpf('0.0065')
            print('log 1.011 < 0.011, log 1.0085 < 0.0085, log 1.0065 < 0.0065 : verifie ; log(1+y) <= y pour les autres lignes')
        for N,al,ph in LIGNES: ligne(N,al,ph,B)
        if B.name=='intervalles': temoin_libre(B)
