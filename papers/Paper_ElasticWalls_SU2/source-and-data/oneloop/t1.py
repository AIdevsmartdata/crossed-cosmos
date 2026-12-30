import sys,time
from one_loop import *
t=time.time()
for n in (2,4):
    G=Geo((n,)*4); Q=G.Q
    w={mu:1. for mu in range(4)}
    print('n',n,'Q',Q,'lambda=0 g=%.6f'%(calc(G,{},lam0=True)['su2']/Q))
    for jg in ('x0','x1','sym'):
        print('  jauge',jg,[round(calc(G,{mu:s for mu in range(4)},jauge=jg)['su2']/Q,8) for s in (1.0,)])
    for s in [1e-7,1e-4,1e-2,.03,.1,.2,.3,.5,.7,1,1.5,2,3,5,10,30,100,1e3,1e5,INF]:
        o=calc(G,{mu:s for mu in range(4)})
        print('  s=%-8g g=%.6f  u1=%.6f'%(s,o['su2']/Q,o['u1']/Q))
print('16*4*g2/144',64*calc(Geo((2,)*4),{},lam0=True)['su2']/4/144,time.time()-t)
