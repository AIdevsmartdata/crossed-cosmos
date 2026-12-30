"""releases without splitting by type. usage: t6.py d n"""
import sys,time
from one_loop import *
d=int(sys.argv[1]); n=int(sys.argv[2]); T=time.time(); G=Geo((n,)*d); res={}
for a in range(3):
    for b in range(d-1):
        S=[0,1][a:]+list(range(2,d))[b:]
        o=calc(G,{mu:INF for mu in S},lam0=not S); res[a,b]=(o['su2']/G.Q,o['u1']/G.Q)
        print('d=%d n=%d (%d,%d) g=%.6f u1=%.6f t=%.1f'%(d,n,a,b,*res[a,b],time.time()-T),flush=True)
for (a,b),r in res.items():
    for p in ((a+1,b),(a,b+1)):
        if p in res: print((a,b),'->',p,'SU2 %+.6f U1 %+.6f'%(res[p][0]-r[0],res[p][1]-r[1]))
