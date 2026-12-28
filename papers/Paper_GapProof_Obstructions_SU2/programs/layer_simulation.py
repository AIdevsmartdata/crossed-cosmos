"""Theorem 7.1, illustration at a small coupling: Monte Carlo for the layer between two equal planes.

Spins q_r in SU(2) = S^3 on the torus (Z/L)^2, weight exp(beta sum_e q_r . (A_e q_s A_e^-1)). Either A is the field (7.1) with m = 4, or A = 1
(the O(4) model in dimension two). Heat bath of Kennedy and Pendleton on the two sublattices, R independent replicas, half of them started at 1.
Printed: the mean over r of W_{r,L/2} = q_r . q_{r+(L/2,0)} (for the field (7.1) the product of the links from r to r+(L/2,0) is 1, since L/2 is a
multiple of 8), and the mean of (L^-2 sum_r a_r)^2, a_r the scalar part. Standard errors from the replicas.
This is a Monte Carlo illustration, not a proof; the theorem needs beta >= 1.6 10^6.
Run: python -I layer_simulation.py beta L [L ...]
"""
import math
import sys
import numpy as np


def mul(a, b):
    return np.stack([a[0]*b[0]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3], a[0]*b[1]+a[1]*b[0]+a[2]*b[3]-a[3]*b[2], a[0]*b[2]-a[1]*b[3]+a[2]*b[0]+a[3]*b[1], a[0]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[0]])


def inv(a): return np.stack([a[0], -a[1], -a[2], -a[3]])


def rotate(A, q): return mul(mul(A, q), inv(A))


def heat_bath(rng, k):
    """unit quaternions with the density exp(k x0) with respect to Haar measure."""
    k = k.ravel(); n = len(k); x = np.empty(n); todo = np.arange(n)
    while len(todo):
        u = 1-rng.random((3, len(todo))); d = -(np.log(u[0])+np.log(u[1])*np.cos(2*math.pi*rng.random(len(todo)))**2)/k[todo]
        ok = u[2]**2 <= 1-d/2; x[todo[ok]] = 1-d[ok]; todo = todo[~ok]
    v = rng.normal(size=(3, n)); v *= np.sqrt(np.maximum(1-x*x, 0)/(v*v).sum(0)); return np.concatenate([x[None], v])


def run(beta, L, m, R=16, therm=3000, sweeps=6000, seed=1):
    rng = np.random.default_rng(seed); X, Y = np.meshgrid(np.arange(L), np.arange(L), indexing='ij'); A = np.zeros((2, 4, L, L, 1)); A[:, 0] = 1
    if m:
        for d, Z in ((0, X), (1, Y)): t = math.pi/m*(1-2*((Z//m) % 2)); A[d, 0, :, :, 0] = np.cos(t); A[d, 1+d, :, :, 0] = np.sin(t)
    q = rng.normal(size=(4, L, L, R)); q /= np.sqrt((q*q).sum(0)); q[:, :, :, ::2] = np.array([1., 0, 0, 0])[:, None, None, None]
    w, a2, n = np.zeros(R), np.zeros(R), 0
    for s in range(therm+sweeps):
        for p in (0, 1):
            f = sum(rotate(A[d], np.roll(q, -1, 1+d))+np.roll(rotate(inv(A[d]), q), 1, 1+d) for d in (0, 1)); k = np.sqrt((f*f).sum(0)); S = (X+Y) % 2 == p
            q[:, S] = mul(heat_bath(rng, beta*k[S]).reshape(4, -1, R), f[:, S]/k[S])
        if s >= therm and s % 5 == 0: w += (q*np.roll(q, L//2, 1)).sum(0).mean((0, 1)); a2 += q[0].mean((0, 1))**2; n += 1
    return [g for y in (w/n, a2/n) for g in (y.mean(), y.std(ddof=1)/R**.5)]


beta = float(sys.argv[1])
for L in map(int, sys.argv[2:]):
    for name, m in (('field (7.1), m = 4', 4), ('flat planes       ', 0)):
        z = run(beta, L, m)
        print(f'beta = {beta:g}, L = {L:3d}, {name}: mean of W_(r,L/2) {z[0]:.4f} +- {z[1]:.4f}   mean of (average scalar part)^2 {z[2]:.4f} +- {z[3]:.4f}', flush=True)
