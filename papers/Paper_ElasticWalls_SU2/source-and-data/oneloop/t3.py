import sys,time
from one_loop import *
T=time.time()
# slope dg/ds on a fine grid, n=2 and 4
for n in (2,4):
    G=Geo((n,)*4); s=np.concatenate([[1e-3],np.logspace(-2,4,61)])
    g=np.array([calc(G,{mu:x for mu in range(4)})['su2'] for x in s])/G.Q
    d=np.diff(g); print('n',n,'points',len(s),'max increment de g',d.max(),'-> decroissante' if d.max()<0 else 'NON',time.time()-T,flush=True)
