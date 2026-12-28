"""Theorem 4.1: SU(2) with added cells against U(1), on a small complex, by quadrature (no random numbers).

Complex K: one vertex, two links a, b, four cells a, b, ab, a b^-1 with couplings B and signs eps.
Added: a loop h with the cell h^4 (coupling s), and the cells h a h^-1 a^-1, h b h^-1 b^-1 (coupling t).
In the basis where h is diagonal with angle x (weight (2/pi) sin^2 x), a = [[sqrt(1-v) e^{ia}, sqrt(v) e^{ip}], [.., ..]] with v uniform in
[0,1] and the phases uniform, and (1/2) tr h a h^-1 a^-1 = 1 - 2 v sin^2 x.
Limit: first s -> infinity, then t -> infinity; here s = 100 t^3. The last lines take s = t: then the limit is not U(1).
Second part: one plaquette with four links at s = infinity, exact one-dimensional formula, and the bound (4.3) of the article.
Run: python -I u1_limit.py
"""
import math
import numpy as np
import mpmath as mp
from scipy.special import ive

B = (1.3, .7, 2.0, .9)


def u1(eps, N=256):
    x = 2*np.pi*np.arange(N)/N
    A, C = np.meshgrid(x, x, indexing='ij')
    w = np.exp(eps[0]*B[0]*np.cos(A)+eps[1]*B[1]*np.cos(C)+eps[2]*B[2]*np.cos(A+C)+eps[3]*B[3]*np.cos(A-C))
    return [float(w.mean())]+[float((w*f).sum()/w.sum()) for f in (np.cos(A), np.cos(A+C), np.cos(2*A+C))]


def leg(m, a=0., b=1.):
    x, w = np.polynomial.legendre.leggauss(m)
    return a+(b-a)*(x+1)/2, w*(b-a)/2


def su2(s, t, eps, nx=48, nv=10, na=20):
    """partition function divided by N_s N_t^2, and three means."""
    tot = np.zeros(4); al = 2*np.pi*np.arange(na)/na; r = min(8/math.sqrt(s), math.pi/4) if s > 0 else math.pi/4
    pieces = [(0, r), (math.pi/2-r, math.pi/2+r), (math.pi-r, math.pi)]
    if s < 200: pieces = [(k*math.pi/6, (k+1)*math.pi/6) for k in range(6)]
    ns = 0.
    for lo, hi in pieces:
        for x, wx in zip(*leg(nx, lo, hi)):
            c = 2*t*math.sin(x)**2; y, wy = leg(nv)
            # v has the density c e^{-c v}/(1-e^{-c}); substitution v = -log(1-y(1-e^{-c}))/c
            m0 = -math.expm1(-c)/c if c > 1e-12 else 1.
            v = -np.log1p(y*math.expm1(-c))/c if c > 1e-12 else y
            va, vb, A, C, P = np.meshgrid(v, v, al, al, al, indexing='ij', sparse=True)
            W = wy[:, None, None, None, None]*wy[None, :, None, None, None]/na**3
            a0, a3, b0, b3 = np.sqrt(1-va)*np.cos(A), np.sqrt(1-va)*np.sin(A), np.sqrt(1-vb)*np.cos(C), np.sqrt(1-vb)*np.sin(C)
            o = np.sqrt(va*vb)*np.cos(P); ab, abi = a0*b0-a3*b3-o, a0*b0+a3*b3+o; aab = 2*a0*ab-b0
            w = W*np.exp(eps[0]*B[0]*a0+eps[1]*B[1]*b0+eps[2]*B[2]*ab+eps[3]*B[3]*abi)
            f = wx*(2/math.pi)*math.sin(x)**2*math.exp(s*(math.cos(4*x)-1)); ns += f; f *= m0**2
            tot += f*np.array([w.sum(), (w*a0).sum(), (w*ab).sum(), (w*aab).sum()])
    nt = -math.expm1(-2*t)/(2*t) if t > 0 else 1.
    return [float(tot[0]/(ns*nt**2))]+[float(z) for z in tot[1:]/tot[0]]


print('columns: Z/(N_s N_t^2), <(1/2)tr a>, <(1/2)tr ab>, <(1/2)tr aab>')
for eps in ((1, 1, 1, 1), (1, -1, 1, 1)):
    e = u1(eps); print(f'signs {eps}: U(1) exact             ', *(f'{x:.6f}' for x in e))
    for s, t in ((0, 0), (100*3**3, 3), (100*30**3, 30), (100*300**3, 300), (100*3000**3, 3000), (100*30000**3, 30000), (300, 300), (30000, 30000)):
        r = su2(s, t, eps); print(f'   SU(2), s = {s:7g}, t = {t:6g}     ', *(f'{x:.6f}' for x in r), f'  largest difference of the three means {max(abs(x-y) for x, y in zip(r[1:], e[1:])):.1e}')

print('one plaquette with four links, coupling beta, s = infinity: rho(t) = log(Z/(N_t^4 I_0(beta))) and the bound -4 log(1-1.375 beta/t); mean of (1/2) tr U_p')
mp.mp.dps = 30


def plaquette(beta, t):
    # Legendre coefficients c_l = i_l(t)/i_0(t) of the law of 1-2v on one link; four links: c_l^4
    lmax = int(6*math.sqrt(t)+20); i = [mp.sqrt(mp.pi/(2*mp.mpf(t)))*mp.besseli(l+mp.mpf(1)/2, t) for l in range(lmax)]
    c = [(x/i[0])**4 for x in i]
    dens = lambda v: mp.fsum((2*l+1)*c[l]*mp.legendre(l, 1-2*v) for l in range(lmax))
    cuts = [0]+[mp.mpf(k)/t for k in (1, 3, 6, 12, 25) if k < t]+[1]
    z = mp.quad(lambda v: dens(v)*mp.besseli(0, beta*mp.sqrt(1-v)), cuts)
    m = mp.quad(lambda v: dens(v)*mp.sqrt(1-v)*mp.besseli(1, beta*mp.sqrt(1-v)), cuts)/z
    return mp.log(z/mp.besseli(0, beta)), m


beta = mp.mpf(2); print(f'   beta = 2: SU(2) without added cells I2/I1 = {float(mp.besseli(2, beta)/mp.besseli(1, beta)):.6f},  U(1) I1/I0 = {float(mp.besseli(1, beta)/mp.besseli(0, beta)):.6f}')
for t in (3, 10, 30, 100, 300):
    rho, m = plaquette(beta, t); bound = -4*mp.log(1-mp.mpf('1.375')*beta/t); assert abs(rho) <= bound
    print(f'   t = {t:4d}: mean {float(m):.6f}   rho {float(rho):+.6f}   bound {float(bound):.6f}')
