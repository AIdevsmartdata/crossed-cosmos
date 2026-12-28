"""C3b : section 3x4, minorants de lambda_0(T_nu) par la formule d'insertion (b7etat), niveau par niveau, avec reprise.
usage : c3b.py beta L1 L2 c1 c2 Emax limite_s"""
import sys, os, time; sys.path.insert(0,'.')
import numpy as np, b7etat, b7cert
beta=sys.argv[1]; L1,L2=map(int,sys.argv[2:4]); c1,c2=map(float,sys.argv[4:6]); Em=int(sys.argv[6]); lim=float(sys.argv[7]); t0=time.time(); e=b7etat.Essai(L1,L2,beta,c1,c2); os.makedirs(b7cert.CACHE,exist_ok=True)
nom=lambda E:os.path.join(b7cert.CACHE,f'et{L1}{L2}_b{beta}_c{c1}_{c2}_E{E}.npz'); Ht=np.zeros((2,3,3,64)); et=np.zeros(64); nt=np.zeros(64); dernier=0
for E in range(0,Em+1,2):
    f=nom(E)
    if not os.path.exists(f):
        if E and time.time()-t0+8*dernier>lim: print('a poursuivre au niveau',E); sys.exit(3)
        H,er,nb,n,dt=e.somme(E,E); np.savez(f,H=H,er=er,nb=nb,n=n,dt=dt); dernier=dt
    z=np.load(f); Ht+=z['H']; et+=z['er']; nt+=z['nb']
    if E>=8: r=e.borne(Ht,et,nb=nt); print(f'E<={E}: {int(nt.sum())} etats, niveau {int(z["n"])} orbites en {float(z["dt"]):.1f}s, lambda0 >= {r[0][0]:.7f} (nu=0), {r[1][0]:.7f} (nu=1), err {r[0][2]:.1e}',flush=True)
np.savez(f'../B7_spectres/etat_b{beta}_{L1}{L2}.npz',mu0=np.array([r[0][0]]),mu1=np.array([r[1][0]]),Emax=Em)
