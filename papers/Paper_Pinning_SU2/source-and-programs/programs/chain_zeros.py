"""Lemma 7.  (1) zeros, as a function of c = Re g, of convolutions of exp(b_i Re g) on SU(2): real and at most -1.  (2) direct test of (b) on random angles.  usage: python chain_zeros.py SEED"""
import random, sys
import mpmath as mp
import numpy as np
from scipy.special import ive
np.seterr(divide='ignore'); mp.mp.dps = 60; random.seed(int(sys.argv[1])); big = -9.; imag = 0.; number = 0
for t in range(4):
    bs = [mp.mpf(random.uniform(.5, 8)) for _ in range(random.choice([2, 3, 4]))]; N = 24
    c = [mp.mpf(0)]+[n*mp.fprod(2*mp.besseli(n, b)/b for b in bs) for n in range(1, N+1)]
    A, B, P = [mp.mpf(1)], [mp.mpf(0), mp.mpf(2)], [mp.mpf(0)]*N          # sum c_n U_{n-1}(c) in powers of c
    for n in range(1, N+1):
        for i, x in enumerate(A): P[i] += c[n]*x
        C = [mp.mpf(0)]*(len(B)+1)
        for i, x in enumerate(B): C[i+1] += 2*x
        for i, x in enumerate(A): C[i] -= x
        A, B = B, C
    r = sorted(mp.polyroots(P[::-1], maxsteps=300, extraprec=300), key=abs)[:5]   # the smallest zeros, insensitive to the truncation
    big = max(big, max(float(z.real) for z in r)); imag = max(imag, max(float(abs(z.imag/z)) for z in r)); number += len(r)
print('zeros examined: %d; largest real part %.4f; largest relative imaginary part %.1e' % (number, big, imag))
rng = np.random.default_rng(int(sys.argv[1])); x, w = np.polynomial.legendre.leggauss(60); worst = 9.
for t in range(3000):
    bs = 10**rng.uniform(-.7, 1.2, rng.integers(1, 7)); n = np.arange(1, 120); lc = np.log(n)+sum(np.log(2*ive(n, b)/b) for b in bs); ok = np.isfinite(lc); n = n[ok]; cc = np.exp(lc[ok]-lc[ok].max())
    F = lambda c: -np.log((cc[:, None]*np.sin(n[:, None]*np.arccos(c)[None])/np.sin(np.arccos(c))[None]).sum(0))
    a, b = rng.uniform(.02, 3.0, 2); v = F(np.cos(a)*np.cos(b)-x*np.sin(a)*np.sin(b)); f = F(np.array([np.cos(a), np.cos(b), np.cos(1e-4)]))
    if np.isfinite(v).all() and np.isfinite(f).all(): worst = min(worst, (f[0]+f[1]-f[2]-(v*w/2).sum())/max(1e-9, min(f[0]-f[2], f[1]-f[2])))
print('random angles and couplings: min [F(h)+F(K)-F(1) - mean of F(h^r K)] / min(costs) = %.5f' % worst)
