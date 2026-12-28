"""Theorem 5.1 and Table 1: the correlation length on the set X (a pipe with handles), in the basis of the characters of SU(2).

Class functions f = sum_k f_k chi_k, k = 1, 2, 3, ... the dimension; q_k = I_k(B)/I_1(B).
  step with the pipe only (4 plaquettes):             the diagonal matrix q_k^4;
  step with the pipe and a handle (4 and 28):         P_{kk'} = sum_{n,m} q_n^4 q_m^28 [k in n x m] [k' in n x m],
where chi_n chi_m = sum of chi_k over k = |n-m|+1, |n-m|+3, ..., n+m-1.
Transfer over two heights: S = D^{1/2} P D^{1/2}, D = diag(q_k^4). Odd k: functions which are even under U -> -U; even k: odd functions.
l+ and l- are the largest eigenvalues of the two blocks, and xi = 2/log(l+/l-). Arithmetic with many digits (mpmath), because l+ - l- is very small.
Also printed: the pipe alone, xi = 1/(4 log(I_1/I_2)); U(1) on X, xi = -2/log(r_1^4 rho); the bound sqrt(B^2+1/4) of the theorem for U(1);
  G = sum_n n^2 q_n^28;  the semi-classical estimate (not proved)
  S(B) = 2 sqrt(B/15) int_0^pi sqrt( log( B sin^2(t) (l+/G) / (14 sqrt(7/8)) )_+ ) dt,  with S(B)/sqrt(B log B) -> 2 pi/sqrt(15).
Run: python -I removed_characters.py B [B ...]
"""
import math
import sys
import time
import mpmath as mp
import numpy as np


def ratios(B, digits):
    """q[n] = I_n(B)/I_1(B), by downward recursion."""
    M = int(math.sqrt(2*B*(digits+20)*math.log(10)))+60
    v = [mp.mpf(0)]*(M+2); v[M] = mp.mpf(1); b = mp.mpf(B)
    for n in range(M, 0, -1): v[n-1] = v[n+1]+2*n/b*v[n]
    return [x/v[1] for x in v[:M+1]]


def blocks(q, S, digits):
    """P restricted to odd k (index (k-1)/2) and to even k (index k/2-1), both of size S.
    Every pair (n, m) adds a constant on a square of indices: store the corners, then sum."""
    eps = mp.mpf(10)**(-digits-10); a = [x**4 for x in q]; b = [x**28 for x in q]
    E = [np.full((S+1, S+1), mp.mpf(0), dtype=object) for _ in range(2)]
    for n in range(1, len(q)):
        if a[n] < eps: break
        for m in range(1, len(q)):
            w = a[n]*b[m]
            if w < eps: break
            lo, hi = abs(n-m)+1, n+m-1; p = 0 if lo % 2 else 1
            i, j = (lo-1-p)//2, min((hi-1-p)//2+1, S)
            if i >= S: continue
            F = E[p]; F[i, i] += w; F[i, j] -= w; F[j, i] -= w; F[j, j] += w
    return [np.cumsum(np.cumsum(F, axis=0), axis=1)[:S, :S] for F in E]


def solve(A, b):
    A = A.copy(); x = b.copy(); n = len(b)
    for k in range(n-1):
        p = k+int(np.argmax([abs(z) for z in A[k:, k]]))
        if p != k: A[[k, p]] = A[[p, k]]; x[[k, p]] = x[[p, k]]
        f = A[k+1:, k]/A[k, k]; A[k+1:, k+1:] -= np.outer(f, A[k, k+1:]); x[k+1:] -= f*x[k]
    for k in range(n-1, -1, -1): x[k] = (x[k]-(A[k, k+1:]@x[k+1:] if k < n-1 else 0))/A[k, k]
    return x


def largest(T, digits):
    """largest eigenvalue: double precision start, then Rayleigh quotient iteration."""
    e, v = np.linalg.eigh(np.array(T, dtype=float)); x = np.array([mp.mpf(float(z)) for z in v[:, -1]], dtype=object)
    x /= mp.sqrt(x@x); mu = x@(T@x); old = mu+1; one = np.eye(len(x), dtype=int).astype(object)
    while abs(mu-old) > abs(mu)*mp.mpf(10)**(-digits+5):
        y = solve(T-mu*one, x); x = y/mp.sqrt(y@y); old, mu = mu, x@(T@x)
    return mu


def semiclassical(B, r):
    c = 14*mp.sqrt(mp.mpf(7)/8)/(B*r)
    if c >= 1: return mp.mpf(0)
    f = lambda t: mp.sqrt(max(mp.log(mp.sin(t)**2/c), 0)); t0 = mp.asin(mp.sqrt(c))
    return 2*mp.sqrt(mp.mpf(B)/15)*2*mp.quad(f, [t0, (t0+mp.pi/2)/2, mp.pi/2])


print('     B   xi, SU(2) on X      log xi   log xi/sqrt(B log B)    S(B)    log xi - S(B)   pipe alone   U(1) on X   sqrt(B^2+1/4)   l+/G     G/B^(3/2)   seconds')
for B in map(float, sys.argv[1:]):
    t0 = time.time(); digits = max(30, int(1.3*math.sqrt(B*math.log(B)+1))+25); mp.mp.dps = digits+20; q = ratios(B, digits)
    S = min(int(math.sqrt(B*(digits+5)*math.log(10)/2))//2+6, len(q)//2-1); P = blocks(q, S, digits)
    root = [np.array([q[2*i+1+p]**2 for i in range(S)], dtype=object) for p in (0, 1)]
    lp, lm = [largest(root[p][:, None]*P[p]*root[p][None], digits) for p in (0, 1)]
    xi = 2/mp.log(lp/lm); G = mp.fsum(n*n*q[n]**28 for n in range(1, len(q)))
    r = [x/q[0] for x in q]                                             # I_n/I_0, for U(1)
    rho = 2*mp.fsum(r[n]**4*r[n+1]**28+r[n+1]**4*r[n]**28 for n in range(len(q)-1))/(2*(1+2*mp.fsum(z**32 for z in r[1:])))
    xu = -2/mp.log(r[1]**4*rho); pipe = 1/(4*mp.log(1/q[2])); s = semiclassical(B, lp/G); f = mp.nstr
    print(f'{B:6g}  {f(xi, 6):>14s}  {f(mp.log(xi), 6):>10s}  {f(mp.log(xi)/mp.sqrt(B*mp.log(B)), 4):>14s}  {f(s, 6):>14s}  {f(mp.log(xi)-s, 4):>10s}  {f(pipe, 6):>14s}  {f(xu, 6):>10s}  {f(mp.sqrt(mp.mpf(B)**2+mp.mpf(1)/4), 7):>12s}  {f(lp/G, 4):>8s}  {f(G/mp.mpf(B)**1.5, 5):>10s}  {time.time()-t0:7.1f}', flush=True)
