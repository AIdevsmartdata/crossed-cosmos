"""Zeros of the partition function Z(h) of the cylinder [0,2]x[0,2] x Z_2 (three dimensions, two transverse sites) with flat lateral walls of holonomy h, as a function of c = Re h.
Exact sum Z(h) = sum_n c_n chi_n(h) over sectors (J_left, J_right), truncated at 2j <= N.  With two sites r0, r1 per ray and the transverse links integrated,
T = exp(b l X/2) D exp(b l X/2), X = Re(r0^-1 r1), D = c(j1) c(j2), c(j) = 2 I_{2j+1}(b)/b, l = |U + U'|, and Z = E_l Tr T^4 R_h.
Prints the first weights p_n, K = sum p_n (n^2-1)/3, (1/2) log Z(1)/Z(-1) and the zeros in c closest to 0.  usage: python cylinder_zeros.py N beta1 beta2 ..."""
import numpy as np, sys, time
from math import lgamma, exp, sqrt
from scipy.special import iv
from functools import lru_cache
t0=time.time(); N=int(sys.argv[1]); betas=[float(x) for x in sys.argv[2:]]
lf=lambda n: lgamma(n+1)
def tri(a,b,c): return a+b>=c and b+c>=a and a+c>=b and (a+b+c)%2==0      # integers 2j
def dl(a,b,c): return .5*(lf((a+b-c)//2)+lf((a-b+c)//2)+lf((-a+b+c)//2)-lf((a+b+c)//2+1))
@lru_cache(None)
def sixj(a,b,c,d,e,f):      # {a b c; d e f}, arguments 2j
    if not(tri(a,b,c) and tri(a,e,f) and tri(d,b,f) and tri(d,e,c)): return 0.
    p=dl(a,b,c)+dl(a,e,f)+dl(d,b,f)+dl(d,e,c); s=0.
    for t in range(max(a+b+c,a+e+f,d+b+f,d+e+c)//2,min(a+b+d+e,b+c+e+f,a+c+d+f)//2+1):
        s+=(-1)**t*exp(p+lf(t+1)-lf(t-(a+b+c)//2)-lf(t-(a+e+f)//2)-lf(t-(d+b+f)//2)-lf(t-(d+e+c)//2)-lf((a+b+d+e)//2-t)-lf((b+c+e+f)//2-t)-lf((a+c+d+f)//2-t))
    return s
sect={}
for JL in range(0,2*N+1):
    for JR in range(JL%2,2*N+1,2):
        B=[(a,b) for a in range(N+1) for b in range(N+1) if tri(a,b,JL) and tri(a,b,JR)]
        if not B: continue
        ix={p:i for i,p in enumerate(B)}; X=np.zeros((len(B),)*2)
        for (a,b),i in ix.items():
            for a2 in (a-1,a+1):
                for b2 in (b-1,b+1):
                    if (a2,b2) in ix: X[ix[(a2,b2)],i]=.5*sqrt((a+1)*(b+1)*(a2+1)*(b2+1))*(-1)**((a+b)+(JL+JR)//2)*sixj(a,b,JL,b2,a2,1)*sixj(a,b,JR,b2,a2,1)
        assert abs(X-X.T).max()<1e-9; w,V=np.linalg.eigh(X); sect[JL,JR]=(B,w,V)
print('sectors',len(sect),'spectrum of X in [%.3f, %.3f]'%(min(s[1][0] for s in sect.values()),max(s[1][-1] for s in sect.values())),'%.1fs'%(time.time()-t0))
g=(np.arange(1,25)-.0)*np.pi/25; wg=np.sin(g)**2*2/25; lam=2*np.cos(g/2)
for be in betas:
    c=np.zeros(2*N+2)
    for (JL,JR),(B,w,V) in sect.items():
        D=np.array([2*iv(a+1,be)/be*2*iv(b+1,be)/be for a,b in B])
        for l,q in zip(lam,wg):
            E=(V*np.exp(be*l/2*w))@V.T; T=(E*D)@E; T2=T@T; c[JR+1]+=(JL+1)*q*(T2*T2.T).sum()
    n=np.arange(1,2*N+2); c=c[1:]; p=n*c/ (n*c).sum(); K=(p*(n*n-1)/3).sum(); Zm=(p*(-1.)**(n-1)).sum()
    P=np.zeros(1); A=np.array([1.]); Bq=np.array([0.,2.])
    for i in n:
        P=np.pad(P,(0,max(0,len(A)-len(P)))); P[:len(A)]+=c[i-1]*A; C=np.zeros(len(Bq)+1); C[1:]+=2*Bq; C[:len(A)]-=A; A,Bq=Bq,C
    k=min(len(P),2*N+1); r=np.roots(P[:k][::-1]); r=r[np.argsort(abs(r))][:4]
    print('beta %.2f : p_n ='%be,np.array2string(p[:5],precision=5),'K = %.5f ; (1/2)log Z(1)/Z(-1) = %.5f ; zeros in c closest to 0:'%(K,-.5*np.log(Zm)),np.array2string(r,precision=4))
