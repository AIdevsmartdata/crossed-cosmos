# Proposition 16(a), S_*(1) >= 2: numerical minimisation of the reduced action. Variables u_y = sigma_2(y) in [0,1], theta_b in [0,pi/2],
# F = set of frustrated plaquettes (odd). E = sum_y 2(1-u^2)^2 + sum_b 2 u u' sin^2 theta_b + sum_{q in F} (2 - 2 sin^2(min(Theta_q,pi)/2)). Expected: min E = 2.
# Run: python3 -I check_one_site_proof_minimum.py      (needs numpy and scipy). The printed value is capped at 9, the start value of the search.
import numpy as np,time
from scipy.optimize import minimize
rng=np.random.default_rng(7); t0=time.time()
def run(n,F,starts):
    F=np.array(F); best=9
    def E(z):
        u=.5*(1+np.sin(z[:n*n])).reshape(n,n); th=(np.pi/4*(1+np.sin(z[n*n:]))).reshape(2,n,n)
        L=2*(u*np.roll(u,-1,0)*np.sin(th[0])**2+u*np.roll(u,-1,1)*np.sin(th[1])**2)
        T=th[0]+np.roll(th[0],-1,1)+th[1]+np.roll(th[1],-1,0)
        return 2*np.sum((1-u*u)**2)+L.sum()+np.sum((2-2*np.sin(np.minimum(T,np.pi)/2)**2)[F[:,0],F[:,1]])
    for s in range(starts):
        r=minimize(E,rng.uniform(-np.pi,np.pi,3*n*n),method='L-BFGS-B',options=dict(maxiter=400)); best=min(best,r.fun)
    return best
print('1 frustrated plaquette (3x3 torus):',run(3,[(0,0)],10))
print('3 in a row:',run(3,[(0,0),(1,0),(2,0)],3),'  3 in a corner:',run(3,[(0,0),(1,0),(0,1)],3),'  5 in a cross (4x4):',run(4,[(1,1),(0,1),(2,1),(1,0),(1,2)],1),'  9 (all, 3x3):',run(3,[(i,j) for i in range(3) for j in range(3)],2))
# isolated version: 4 sites, 4 links, random sampling
u=rng.random((1000000,4))**.3; th=rng.random((1000000,4))*np.pi/2*rng.random((1000000,1))
e=2*np.sum((1-u*u)**2,1)+2*np.sum(u*np.roll(u,-1,1)*np.sin(th)**2,1)+2-2*np.sin(np.minimum(th.sum(1),np.pi)/2)**2
print('random sampling, 1 plaquette: min E =',e.min(),f' {time.time()-t0:.1f}s')
