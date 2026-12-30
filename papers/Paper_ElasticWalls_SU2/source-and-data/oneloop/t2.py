import sys,time
from one_loop import *
n=int(sys.argv[1]); d=int(sys.argv[2]); T=time.time()
G=Geo((n,)*d); Q=G.Q
for a in sys.argv[3:]:
    if a=='0': o=calc(G,{},lam0=True)
    else: s=float(a); o=calc(G,{mu:s for mu in range(d)})
    print('d=%d n=%d lambda/beta=%-7s g=%.6f u1=%.6f t=%.1f'%(d,n,a,o['su2']/Q,o['u1']/Q,time.time()-T),flush=True)
