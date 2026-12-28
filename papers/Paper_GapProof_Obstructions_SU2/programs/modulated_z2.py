"""Theorem 6.1: the Z_2 gauge theory as a limit of SU(2) theories with periodic couplings, on columns of coarse cubes.

A coarse plaquette is an M x M square: the central plaquette has the coupling beta0, the M^2-1 others R. On each side of it a pipe
(4 plaquettes per height, R) and between the heights 1 and 2 a ring of 28 plaquettes: 16 with R and 12 with b.
Exact reduction (chi_n of dimension n, q_n(R) = I_n(R)/I_1(R)): the pipe with its ring gives, as a function of the holonomy u of the
central plaquette, h(u) = sum_n q_n(R)^4 chi_n(u) <chi_n, w>, w(u) = sum_k q_k(R)^20 q_k(b)^12 chi_k(u)^2, and the coarse plaquette has the
character coefficients F_n = q_n(R)^{M^2-1} <chi_n, e^{beta0 cos} h^c>, c = number of rings (2; c = 1 is a variant that must fail).
Column of nc cubes (1 x 1 x nc): transfer from one horizontal coarse plaquette to the next through the four lateral ones.
Printed: <s0 sn> for the two end plaquettes of the column, and <s0>, for SU(2) (s = (1/2)tr U) and for the Z_2 theory with the weight
exp(beta0 sum s) (2 x 2 matrices). beta0 = 0.7614 is close to the critical coupling of the infinite Z_2 theory.
Run: python -I modulated_z2.py
"""
import math
import numpy as np
from scipy.special import ive


def grid(b):
    x, w = np.polynomial.legendre.leggauss(32); L = min(.75, 50/math.sqrt(b))
    ed = np.unique(np.concatenate([np.linspace(0, L, 60), np.linspace(L, math.pi-L, 90), np.linspace(math.pi-L, math.pi, 60)]))
    t = (ed[:-1, None]+(ed[1:]-ed[:-1])[:, None]*(x+1)/2).ravel()
    return t, ((ed[1:]-ed[:-1])[:, None]*w/2).ravel()*2/math.pi*np.sin(t)**2


def su2(b, b0, rings, nc, R=None, M=9):
    t, mu = grid(b); N = int(min(1400, 60+12*math.sqrt(b))); n = np.arange(1, N+1); chi = np.sin(np.outer(t, n))/np.sin(t)[:, None]; c = np.cos(t)
    qR = np.ones(N) if R is None else ive(n, R)/ive(1, R); qb = ive(n, b)/ive(1, b)
    w = (chi**2)@(qR**20*qb**12); w /= w.max(); h = w if R is None else chi@(qR**4*(chi.T@(mu*w)))
    g = np.exp(b0*(c-1))*np.maximum(h, 0)**rings; F = qR**(M*M-1)*(chi.T@(mu*g)); phi = g if R is None else chi@F
    # A: orthonormal basis of class functions; D: the four lateral plaquettes of a cube; P: a horizontal plaquette; v: an end of the column
    A = chi*np.sqrt(mu)[:, None]; D = (F/F[0]/n)**4; P = A.T@(phi[:, None]*A); v = A.T@(np.sqrt(mu)*phi); v1 = A.T@(np.sqrt(mu)*c*phi)
    def Z(first, last):
        x = first
        for i in range(1, nc+1): x = P@(D*x) if i < nc else (D*x)@last
        return float(x)
    z = Z(v, v); return Z(v1, v1)/z, Z(v1, v)/z


def z2(b0, nc):
    s = np.array([1, -1]); f = np.exp(b0*(s-1)); F = np.array([f.sum(), f@s])/2; X = np.array([[1, 1], [1, -1]]); T = (X*F**4)@X.T
    def Z(first, last):
        x = first
        for i in range(1, nc+1): x = (T@x)*(f if i < nc else last)
        return x.sum()
    z = Z(f, f); return Z(f*s, f*s)/z, Z(f*s, f)/z


show = lambda v: '  '.join(f'{x:.5f}' for x in v)
for b0 in (.7614, 1.5):
    for nc in (1, 2, 5):
        print(f'beta0 = {b0}, {nc} cube(s):  Z_2 exact       {show(z2(b0, nc))}')
        for b in (100, 1000, 10000, 40000): print(f'      SU(2), R = infinity, b = {b:6d}     {show(su2(b, b0, 2, nc))}')
        print(f'      one ring only,       b =  10000     {show(su2(10000, b0, 1, nc))}   (must fail)')
print('finite R, M = 9, beta0 = 0.7614, 2 cubes, b = 100')
for R in (1e3, 1e4, 1e5, 1e6, None): print(f'      R = {"infinity" if R is None else format(R, "g"):8s}   {show(su2(100, .7614, 2, 2, R=R))}')
