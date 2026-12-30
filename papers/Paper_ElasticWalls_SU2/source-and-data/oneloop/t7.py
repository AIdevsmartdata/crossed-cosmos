import sys,time,itertools
from one_loop import *
T=time.time(); G=Geo((4,)*4); Q=G.Q
def g(w): return calc(G,w)['su2']/Q if w else calc(G,{},lam0=True)['su2']/Q
grille=np.concatenate([[1e-3],np.logspace(-2,4,25)])
print('A. un mur de force s, les autres infinis (a,b = murs deja relaches)')
for a in range(3):
    for b in range(3):
        for mu,nom in (([0,1][a:][:1],'plan'),([2,3][b:][:1],'transverse')):
            if not mu: continue
            mu=mu[0]; autres={m:INF for m in [0,1][a:]+[2,3][b:] if m!=mu}
            v=np.array([g({**autres,mu:s}) for s in grille]); fin=g({**autres,mu:INF})
            z=2*g({**autres,mu:1e-4})-g({**autres,mu:2e-4})
            print('(%d,%d) %-10s g(inf)=%.6f g(0+)=%.6f g(retire)=%.6f saut=%.6f max increment %.2e %.1f'%(a,b,nom,fin,z,g(autres),g(autres)-z,max(np.diff(v).max(),fin-v[-1]),time.time()-T),flush=True)
print('B. forces anisotropes au hasard : derivee de g par rapport a chaque mur')
rng=np.random.default_rng(1); pire=-1e9; N=0
while time.time()-T<20:
    s=10**rng.uniform(-2,3,4)
    for mu in range(4):
        hi=s.copy(); lo=s.copy(); hi[mu]*=1.02; lo[mu]/=1.02
        der=(g(dict(enumerate(hi)))-g(dict(enumerate(lo))))/(2*np.log(1.02)); pire=max(pire,der); N+=1
print('points',N//4,'max de dg/dlog s_mu :',pire,'(negatif = integrande positive mur par mur)')
