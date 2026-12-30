"""usage: t5.py d n"""
import sys,time,itertools
from one_loop import *
d=int(sys.argv[1]); n=int(sys.argv[2]); T=time.time()
G=Geo((n,)*d); Q=G.Q; h=n//2
res={}
for a in range(3):
    for b in range(d-1):
        S=[0,1][a:]+list(range(2,d))[b:]
        o=calc(G,{mu:INF for mu in S},lam0=not S,types=True,jauge='sym')
        ox=calc(G,{mu:INF for mu in S},lam0=not S,types=True,jauge='x0')
        # elongated box without walls, sides h (walls) or n (released)
        sides=tuple(h if mu in S else n for mu in range(d))
        B=Geo(sides); e=calc(B,{},lam0=True) if min(sides)>=2 else None
        allonge=2**len(S)*e['su2']/Q
        res[a,b]=dict(g=o['su2']/Q,u=o['u1']/Q,ty=o['typ']/Q,tx=ox['typ']/Q,tu=o['typu']/Q,al=allonge,sides=sides,G=e['su2'],Gu=e['u1'],QB=B.Q,V=int(np.prod(sides)))
        r=res[a,b]
        print('(a,b)=(%d,%d) cotes %s g=%.6f [allonge %.6f] u1=%.6f types sym 01/mix/23 %s  x0 %s u1types %s | G=%.5f Q=%d g_bloc=%.5f Gu=%.5f  J~perte=G/V=%.6f Gu/V=%.6f t=%.1f'%(
          a,b,sides,r['g'],allonge,r['u'],np.round(r['ty'],5),np.round(r['tx'],5),np.round(r['tu'],5),r['G'],B.Q,r['G']/max(B.Q,1),r['Gu'],r['G']/r['V'],r['Gu']/r['V'],time.time()-T),flush=True)
print('--- relachements : g(apres)-g(avant), positif = perte de raideur')
for (a,b),r in res.items():
    for (a2,b2) in ((a+1,b),(a,b+1)):
        if (a2,b2) in res:
            s=res[a2,b2]; lab='plan' if a2>a else 'transverse'
            print('(%d,%d)->(%d,%d) %-10s SU2 %+.6f  U1 %+.6f  charge %+.6f | types sym %s x0 %s'%(a,b,a2,b2,lab,s['g']-r['g'],s['u']-r['u'],(s['g']-s['u'])-(r['g']-r['u']),np.round(s['ty']-r['ty'],5),np.round(s['tx']-r['tx'],5)))
