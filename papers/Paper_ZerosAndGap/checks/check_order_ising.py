# Exact check of Lemma 3 of zeros.tex on small Ising boxes (integers and fractions, variable t = tanh z).
# Run: python3 -I check_order_ising.py
# The gauge case (Z_2, d=3, cubes 4, 5, 6) is in check_order_gauge_z2.py.
import itertools, time
from fractions import Fraction as F
T0=time.time()
def even_subgraph_counts(sides, kmax):
    # generating function sum over even subgraphs t^edges = 2^-N sum_sigma prod(1+t s s') ; transfer along the last side
    base=sides[:-1]; L=sides[-1]
    pts=list(itertools.product(*[range(m) for m in base])); ix={p:i for i,p in enumerate(pts)}; n=len(pts)
    links=[]
    for p in pts:
        for a,m in enumerate(base):
            q=list(p); q[a]=(q[a]+1)%m; links.append((ix[p],ix[tuple(q)]))
    # work with parity vectors: state = set of odd sites (time links crossing), polynomial coefficients
    # slab polynomial A[S] = number of in-slice link sets with boundary S, graded by edges
    from collections import defaultdict
    A={0:[1]+[0]*kmax}
    for (i,j) in links:
        B=defaultdict(lambda:[0]*(kmax+1))
        for S,pol in A.items():
            for k,c in enumerate(pol):
                if c:
                    B[S][k]+=c
                    if k<kmax: B[S^(1<<i)^(1<<j)][k+1]+=c
        A=dict(B)
    # time links: configuration W_t subset of sites between slice t and t+1 with weight t^|W| ; boundary condition W_t xor W_{t-1} = S_t
    pc=[bin(w).count('1') for w in range(1<<n)]
    AA={S:p for S,p in A.items()}
    minA={S:next(k for k,c in enumerate(p) if c) for S,p in AA.items()}
    tot=[0]*(kmax+1)
    for W0 in range(1<<n):
        if pc[W0]>kmax: continue
        cur={W0:[0]*pc[W0]+[1]+[0]*(kmax-pc[W0])}
        for step in range(L-1):
            new={}
            for W,pol in cur.items():
                lo=next(k for k,c in enumerate(pol) if c)
                for S,q in AA.items():
                    V=W^S
                    if lo+minA[S]+pc[V]>kmax: continue
                    r=new.setdefault(V,[0]*(kmax+1))
                    for a,c in enumerate(pol):
                        if c:
                            for b,e in enumerate(q):
                                if e and a+b+pc[V]<=kmax: r[a+b+pc[V]]+=c*e
            cur={W:p for W,p in new.items() if any(p)}
        for W,pol in cur.items():
            q=AA.get(W^W0)
            if q is None: continue
            for a,c in enumerate(pol):
                if c:
                    for b,e in enumerate(q):
                        if e and a+b<=kmax: tot[a+b]+=c*e
    return tot
def logseries(a):
    K=len(a)-1; b=[F(0)]*(K+1)
    for n in range(1,K+1): b[n]=F(a[n])-sum(F(k,n)*b[k]*a[n-k] for k in range(1,n))
    return b
def order(s1,s2,k):
    N1=N2=1
    for m in s1: N1*=m
    for m in s2: N2*=m
    a=[x/N1 for x in logseries(even_subgraph_counts(s1,k))]; b=[x/N2 for x in logseries(even_subgraph_counts(s2,k))]
    return next((i for i in range(k+1) if a[i]!=b[i]),None)
for s1,s2,k in (((3,3),(4,4),5),((3,5),(4,4),5),((4,4),(5,5),6),((4,6),(5,5),6),((5,5),(6,6),6),((4,4),(4,5),6),((3,3,3),(3,3,4),4),((3,3,3),(3,4,4),4)):
    try:
        print(s1,s2,'first difference at order',order(s1,s2,k),' (computed to order %d), smallest side'%k,min(min(s1),min(s2)), 'time %.1f'%(time.time()-T0))
    except MemoryError: print('memory')
    if time.time()-T0>8: break
