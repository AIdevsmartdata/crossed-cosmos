"""Le controle sur modele exact detecte-t-il une regle fausse ? On fausse une regle a la fois
et on compte les violations sur quelques cas. (Controle du controle, pas une preuve.)"""
import sys
sys.path.insert(0,__file__.rsplit('/',1)[0])
from R1_moteur import *
import R1_modele as Mo
class SansCroissance(Moteur):      # lemme 4(d) remplace par "le flux transverse ne change pas"
    def allonge(s,L,ell,v):
        B=s.B; ch=Moteur.allonge(s,L,ell,v)
        if L not in s.wu: return ch
        r=list(L); r.remove(ell); L2=s.cle(r+[ell*v])
        for k in range(3):
            others=r[:k]+r[k+1:]
            p=(tuple(sorted(others)),tuple(sorted((ell,r[k])))); p2=(tuple(sorted(others)),tuple(sorted((ell*v,r[k]))))
            if (L,p) in s.U: ch|=s.pose('U',(L2,p2),s.U[(L,p)],('faux',))
        return ch
class CarreSansG(Moteur):          # lemme 4(c) remplace par u^v
    def allonge(s,L,ell,v):
        B=s.B; ch=Moteur.allonge(s,L,ell,v)
        if L not in s.wu: return ch
        r=list(L); r.remove(ell); L2=s.cle(r+[ell*v])
        for k in range(3):
            p=(tuple(sorted((ell,r[k]))),tuple(sorted(r[:k]+r[k+1:]))); p2=(tuple(sorted((ell*v,r[k]))),tuple(sorted(r[:k]+r[k+1:])))
            if (L,p) in s.U and s.U[(L,p)]>0: ch|=s.pose('U',(L2,p2),s.U[(L,p)]**float(v),('faux',))
        return ch
class MuNul(Moteur):               # (6) avec mu = 0
    def mu(s,x,w,ss=A_,b=Fr(1)): return 0.0
class SansS(Moteur):               # lemme 4(b) sans le terme S_i
    def S(s,L,ell):
        u=s.flux3(L,ell)
        return None if u is None else 0.0
class PlafondSansV(Moteur):        # (7) sans les ecarts V
    def V(s,L,ell):
        u=s.flux3(L,ell)
        return None if u is None else 0.0
MUTANTS=(('moteur exact',Moteur),('flux transverse constant',SansCroissance),('puissance sans N^3',CarreSansG),('mu = 0',MuNul),('sans S_i',SansS),('sans V_i',PlafondSansV))
if __name__=='__main__':
    cas=[('0.6',('0.83',)),('0.6',('0.85',)),('0.5',('0.86',)),('0.65',('0.8',)),('0',('0.86',))]
    for nom,cl in MUTANTS:
        nb=0; bad=0; ex=None
        for c,ts in cas:
            try:
                r=Mo.essai(c,ts,4,2,classe=cl)
            except ArithmeticError as e:
                bad+=1; ex=('incoherence detectee par le moteur',str(e)); continue
            nb+=r['comparaisons']; bad+=len(r['violations'])
            if r['violations'] and ex is None: ex=r['violations'][0]
        print('%-28s comparaisons %5d  violations %4d  %s'%(nom,nb,bad,'' if ex is None else 'exemple : %s'%(ex,)),flush=True)
