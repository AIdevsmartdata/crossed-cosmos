# Section 9, thresholds: beta from which the explicit bound of Proposition 12 (torus M=t=8 N^2 n beta, constants of the article)
# is below 1, and below exp(-beta S/2).  Run: python3 -I thresholds_of_the_proof.py      (standard library only)
import math
def lhs(N,b,n,S):
    A2=2145*N**6; K0=math.ceil((2*N*N+1)*(60*N*N)**2); m=2+math.floor(A2*math.log(b)); lA1=math.log(2)+4*N*N*math.log(12)+48*N*N
    return math.log(2*(8*N*N*n*b)**2*K0)+4*K0*math.log(4*m+1)+K0*(2*m+1)**2*(lA1+6*N*N*math.log(b))+2*N*N*A2
for N,n,S in ((1,5,2.),(2,7,6.6735),(3,9,9.0725)):
    f=lambda b,th: lhs(N,b,n,S)<th*b*S
    out=[]
    for th in (1.,.5):
        lo,hi=1.,80.
        while hi-lo>1e-3:
            x=(lo+hi)/2; lo,hi=(lo,x) if f(math.e**x,th) else (x,hi)
        out.append(math.exp(hi))
    print(f'N={N}: K_0={math.ceil((2*N*N+1)*(60*N*N)**2)}, A_2={2145*N**6}, log A_1={math.log(2)+4*N*N*math.log(12)+48*N*N:.1f} ; bound < 1 from beta = {out[0]:.1e}, bound < exp(-beta S/2) from beta = {out[1]:.1e}')
