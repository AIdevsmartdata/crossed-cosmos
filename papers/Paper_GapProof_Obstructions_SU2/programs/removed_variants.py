"""Remark 5.6: adding plaquettes of the coupling B can lengthen or shorten the correlation.

(a) the pipe alone; (b) X = the pipe with its handles; (c) X and the central plaquettes [0,1]^2 x {z}, also with the coupling B
(factor e^{B cos theta_z} at every height).
Printed: 2/log(l0/l1), l0 > l1 the two largest eigenvalues of the transfer over two heights; for (c) this is the decay length of the
truncated correlation of cos theta_z.  Grid of angles, double precision; the grid is refined once as a check.
Run: python -I removed_variants.py
"""
import math
import numpy as np
from scipy.special import ive


def spectrum(B, handles, column, N):
    h = math.pi/N; t = (np.arange(N)+.5)*h; n = np.arange(1, 220); q = ive(n, B)/ive(1, B); s = np.sin(np.outer(t, n)); d = np.sin(t)
    k = lambda A: 2/math.pi*(s*q**A)@s.T
    H = (math.pi/2*k(4)*k(28)/np.outer(d, d) if handles else k(4))*h; H = H/H.max()
    v = np.exp(B*(np.cos(t)-1)) if column else np.ones(N); r = k(2)*h
    T = r@(v[:, None]*H*v[None])@r; return np.linalg.eigvalsh((T+T.T)/2)[::-1][:2]


print('    B      pipe alone           X        X and the central plaquettes')
for B in (8, 16, 32, 64, 96):
    row = []
    for a, c in ((0, 0), (1, 0), (1, 1)):
        x = [2/math.log(e[0]/e[1]) for e in (spectrum(B, a, c, N) for N in (300, 420))]; assert abs(x[0]/x[1]-1) < 1e-3; row.append(x[1])
    print(f'{B:5d}  '+'  '.join(f'{x:13.6g}' for x in row))
