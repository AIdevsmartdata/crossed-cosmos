import sys,itertools
from one_loop import *
# jump at lambda=0+ : g(0)-g(0+) = second flux derivative of log det(charged wall Laplacian)/Q (independent check)
for n in (2,4,6):
    G=Geo((n,)*4); al=G.phases('sym')
    W=[i for i,x in enumerate(G.S) if G.inter[i] and any(2*x[m]==n for m in range(4))]; p={w:i for i,w in enumerate(W)}
    def LD(t):
        M=np.zeros((len(W),len(W)),complex)
        for l,(a,b,m) in enumerate(G.L):
            x=G.S[a]
            if not G.touche[l] or not any(mu!=m and 2*x[mu]==n for mu in range(4)): continue
            ph=np.exp(2j*t*al[l])
            for u in (a,b):
                if u in p: M[p[u],p[u]]+=1
            if a in p and b in p: M[p[a],p[b]]-=ph; M[p[b],p[a]]-=np.conj(ph)
        return np.linalg.slogdet(M)[1]
    e=1e-3; d2=(LD(e)+LD(-e)-2*LD(0))/e**2
    g0=calc(G,{},lam0=True)['su2']/G.Q; g1=calc(G,{mu:1e-4 for mu in range(4)})['su2']/G.Q; g2=calc(G,{mu:2e-4 for mu in range(4)})['su2']/G.Q
    print('n',n,'higgs sites',len(W),'d2/Q=%.6f'%(d2/G.Q),'g(0)=%.6f'%g0,'g(0+) extrapole=%.6f'%(2*g1-g2),'g0-g0+=%.6f'%(g0-2*g1+g2))
