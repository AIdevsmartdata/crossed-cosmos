"""Independent check of the classification theorem. For each of the 512 choices 0/1 of the nine coefficients with one nonzero w_i in one cut, a linear program looks for 64 real weights d(B)
whose sector coefficients are nonnegative in all four cuts, with coefficient one for the ordinary neutral sector. Expected: 27 feasible choices, one solution each, eight sectors with coefficient one.
Floating point, not part of the proof. Needs numpy and scipy, a few seconds."""
import itertools, time, numpy as np
from scipy.optimize import linprog
K=[(m,q) for m in (0,1) for q in (0,1)]; W=list(itertools.product(range(4),repeat=3)); idx={w:i for i,w in enumerate(W)}; k=lambda m,q:2*m+q
# coefficients d(B) of the 64 twisted partition functions -> coefficients A(m,q) of the sector traces, separately in each cut
planes=[(0,1),(0,2),(0,3),(2,3),(1,3),(1,2)]; B=list(itertools.product((0,1),repeat=6)); bi={b:i for i,b in enumerate(B)}
def cut(t):          # 64x64 matrix d -> A in the cut with time axis t, A(m,q) = sum_e d(e,m)(-1)^{e.q}, pairs 01|23, 02|13, 03|12
    M=np.zeros((64,64)); pairs=[((0,1),(2,3)),((0,2),(1,3)),((0,3),(1,2))]
    for b in B:
        v=dict(zip(planes,b)); e=[];m=[]
        for p,r in pairs:
            inc,sp=(p,r) if t in p else (r,p); e.append(v[inc]); m.append(v[sp])
        for q in itertools.product((0,1),repeat=3): M[idx[tuple(k(m[i],q[i]) for i in range(3))],bi[b]]+=(-1)**sum(x*y for x,y in zip(e,q))
    return M
C=[cut(t) for t in range(4)]; t0=time.time(); ax=[tuple(v if i==j else 0 for j in range(3)) for i in range(3) for v in (1,2,3)]
Aub=-np.vstack(C); bub=np.zeros(256); E0=np.vstack([C[t][idx[(0,0,0)]] for t in range(4)]); rng=np.random.default_rng(1); ok=[]; uniq=True
for pat in itertools.product((0,1),repeat=9):
    Aeq=np.vstack([E0]+[C[0][idx[a]][None] for a in ax]); beq=np.array([1.]*4+list(map(float,pat))); c=rng.normal(size=64)
    r=linprog(c,A_ub=Aub,b_ub=bub,A_eq=Aeq,b_eq=beq,bounds=(None,None),method='highs')
    if r.status==0:
        r2=linprog(-c,A_ub=Aub,b_ub=bub,A_eq=Aeq,b_eq=beq,bounds=(None,None),method='highs'); d=abs(r.fun+r2.fun); uniq&=d<1e-7; T=np.round(C[0]@r.x,6); ok.append((sum(pat),sorted(set(np.abs(T).tolist())),int(round(T.sum()))))
    elif r.status!=2: print('status',r.status,pat)
print('feasible patterns:',len(ok),'of 512 | solution unique in each:',bool(uniq)); print('(number of axial ones, values of A, sum of A):',set((a,tuple(v),s) for a,v,s in ok))
