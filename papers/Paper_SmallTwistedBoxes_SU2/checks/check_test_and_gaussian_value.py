# Theorem 2 (test on one box): iterates the doubling recursion numerically (not the proof; its threshold is not the 0.1165 of the theorem), and prints the numbers of its proof.
# Lemma 14, formula (33): Gaussian value y_G of y on the twisted box N x N x L x 2L, two polarisations, three colours.
# Run: python3 -I check_test_and_gaussian_value.py   (needs numpy)
import numpy as np
from math import log,exp,sqrt
phi=lambda e: e/(1+sqrt(1-e*e))
psi=lambda x: 2*log(1+phi(exp(x)-1)**2)
def suite(y,k=60):
    L=[y]
    for _ in range(k):
        if y>=log(2): return None
        z=2*y+psi(y)
        if z>=log(2): return None
        y=psi(z); L.append(y)
        if y<1e-280: break
    return L
lo,hi=0.1,0.3
for _ in range(60):
    m=(lo+hi)/2; s=suite(m); ok = s is not None and s[-1]<1e-6
    lo,hi=(m,hi) if ok else (lo,m)
print(f"threshold of the iterated test: y < {lo:.6f}")
for y0 in (0.2,0.1,0.07):
    s=suite(y0); g=[-log(phi(exp(y)-1))/2**k for k,y in enumerate(s) if y>1e-13]
    # beyond: a_{k+1} >= 2 a_k - log 4 - small
    print(f"y0={y0}: gap x L on the cross-sections 2L,4L,... >= {min(g):.3f}, then limit >= {(g[-1]*2**(len(g)-1)-1.39)/2**(len(g)-1):.3f}")
def yG(N,L):
    k3=2*np.pi*np.arange(2*L)/(2*L); tot=0.0
    for s1,s2 in ((0,.5),(.5,0),(.5,.5)):
        k1=2*np.pi*(np.arange(N)+s1)/N; k2=2*np.pi*(np.arange(N)+s2)/N
        h=(4*np.sin(k1/2)**2)[:,None,None]+(4*np.sin(k2/2)**2)[None,:,None]+(4*np.sin(k3/2)**2)[None,None,:]
        w=2*np.arcsinh(np.sqrt(h)/2); tot+=2*np.sum(-np.log(np.tanh(w*L/2)))
    return tot
print(" N   y_G for L = N, 3N/2, 2N, 3N")
for N in (1,2,4,6,8,12,16,24):
    print(f"{N:3d}", *(f"{yG(N,L):9.5f}" if L==int(L) else "    -    " for L in (N,)), *( [f"{yG(N,3*N//2):9.5f}"] if N%2==0 else ["    -    "]), f"{yG(N,2*N):9.5f}", f"{yG(N,3*N):9.5f}")
# numbers in the proof of Theorem 2
Y = 0.1165; e = exp(Y)-1; g = lambda r: 2*r/(1+r*r)
print("proof of Theorem 2: e^y-1 =", round(e, 5), "<", round(g(1/16), 5), "= 2r/(1+r^2) at 1/16 ; threshold for Q:", round(1-exp(-Y), 5))
print("    x0 <=", round((1+1/256)/2*e/Y, 4), "y ; 5.02*0.533 =", round(5.02*.533, 4), "; ln(1/(2.7*0.1165)) =", round(log(1/(2.7*Y)), 4), "; 5.02/16 =", 5.02/16)
d = (17/16)**4-1; r = (1-sqrt(1-d*d))/d; print("    (1+1/16)^4-1 =", round(d, 5), "=", round(16*d, 4), "x ; r <=", round(16*d/2*(1+r*r), 4), "x ; r^2 <=", round((16*d/2*(1+r*r))**2, 4), "x^2 (5.02), 5.02/256 =", round(5.02/256, 4))
z = 1/256; q = ((1+5.02*z)*(1+z))**2-1; r = (1-sqrt(1-q*q))/q; print("    any length: r <=", round(q/z/2*(1+r*r), 4), "x^2 ; /5.02^2 =", round(q/z/2*(1+r*r)/5.02**2, 4))
