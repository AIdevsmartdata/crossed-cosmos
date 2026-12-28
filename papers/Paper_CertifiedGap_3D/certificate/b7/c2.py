"""C2 : section L1xL2, secteur (px,py) : colonnes des sources E<=Es, puis minorants des valeurs propres.
usage : c2.py beta L1 L2 px py Es Ef tau [limite_s]   (reprendre jusqu'a ce que tout soit calcule)"""
import sys; sys.path.insert(0,'.')
import numpy as np, b7cert, time, json, os
beta=sys.argv[1]; L1,L2,px,py,Es,Ef=map(int,sys.argv[2:8]); tau=float(sys.argv[8]); lim=float(sys.argv[9]) if len(sys.argv)>9 else 200
S=b7cert.Section(L1,L2,beta); et=S.etats(Es,px,py); rep=S.orbites(et); rep.sort(key=lambda r:S.E(np.array([r[0]]))[0]); print('sources',len(et),'representants',len(rep),flush=True)
tr=((0,1000),) if S.V<12 or Ef<16 else ((0,0),(1,2),(3,3),(4,4),(5,6),(7,1000))   # decoupage exact pour tenir en memoire
if len(sys.argv)>10 and sys.argv[10]=='partiel':   # sous-espace d'essai : seulement les representants deja calcules (toujours valable)
    rep=[r for r in rep if os.path.exists(b7cert.fichier(L1,L2,beta,Ef,tau,r[0]))]; print('sous-espace :',len(rep),'representants',[int(S.E(np.array([x]))[0]) for x,im in rep])
if not b7cert.colonnes(S,[x for x,im in rep],Ef,tau,lim,tr): print('a poursuivre'); sys.exit(3)
base,B,e,src=b7cert.matrice(S,rep,Ef,tau); b7cert.affine(S,rep,Es,base,B,e); out={}
for nu in (0,1):
    mu,inf=b7cert.ritz(S,base,B[nu],e,src); out[f'mu{nu}']=mu; print(f'nu={nu} l0>={mu[0]:.7f} Tr2,3,4 >= {(mu**2).sum():.6f} {(mu**3).sum():.6f} {(mu**4).sum():.6f}',inf)
np.savez(f'../B7_spectres/ritz_b{beta}_{L1}{L2}_{px}{py}_s{Es}_f{Ef}.npz',**out)
