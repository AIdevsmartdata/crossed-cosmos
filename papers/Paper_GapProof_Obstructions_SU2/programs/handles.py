"""One loop with m handles (Proposition 3.1 of the article).

One vertex, loops V, U_1, ..., U_m with Haar measure on SU(2), weight
    exp( h (1/2) tr V + b sum_i (1/2) tr V U_i V^-1 U_i^-1 ).
Given the angle a of V, the integral over one U_i is e^b g(b sin^2 a), g(y) = (1 - e^{-2y})/(2y), so
    <(1/2) tr V> = int cos(a) w(a) da / int w(a) da,   w(a) = e^{h cos a} sin^2(a) g(b sin^2 a)^m,  0 < a < pi.
The program checks g by a direct Haar average, then prints the mean for m = 0, 1, 2, 3 and growing b.
Limits for b -> infinity: I_2(h)/I_1(h) for m = 0, I_1(h)/I_0(h) for m = 1 (the group U(1)), tanh(h) for m >= 2 (the group Z_2).
Run: python -I handles.py
"""
import mpmath as mp
import numpy as np

mp.mp.dps = 25


def g(y):
    return mp.mpf(1) if y == 0 else -mp.expm1(-2*y)/(2*y)


def mean(h, b, m):
    # the integrand has a boundary layer of width b^{-1/2} at 0 and pi
    e = 1/mp.sqrt(b+1)
    cuts = sorted({mp.mpf(0), *[x for k in (.5, 1, 2, 4, 8, 16, 64) for x in (k*e, mp.pi-k*e) if 0 < x < mp.pi], mp.pi/2, mp.pi})
    w = lambda a: mp.exp(h*mp.cos(a))*mp.sin(a)**2*g(b*mp.sin(a)**2)**m
    return mp.quad(lambda a: mp.cos(a)*w(a), cuts)/mp.quad(w, cuts)


rng = np.random.default_rng(20261228)
x = rng.normal(size=(4, 4000000)); x /= np.linalg.norm(x, axis=0)
for a, b in ((0.7, 1.5), (1.4, 4.0)):
    # V = cos a + i sin a ; (1/2) tr V U V^-1 U^-1 = cos^2 a + sin^2 a (i . Ad(U) i)
    c = x[0]**2+x[1]**2-x[2]**2-x[3]**2
    y = np.exp(b*(np.cos(a)**2+np.sin(a)**2*c-1))
    print(f'check of g: a = {a}, b = {b}: Haar average {y.mean():.5f} +- {y.std()/len(y)**.5:.5f}, formula {float(g(b*np.sin(a)**2)):.5f}')
for h in (mp.mpf(1)/2, mp.mpf(1), mp.mpf(2)):
    i = [mp.besseli(n, h) for n in range(3)]
    print(f'h = {float(h)}: I2/I1 = {float(i[2]/i[1]):.6f}, I1/I0 = {float(i[1]/i[0]):.6f}, tanh = {float(mp.tanh(h)):.6f}')
    for m in (0, 1, 2, 3):
        print(f'   m = {m}: ' + '  '.join(f'b = {b:g}: {float(mean(h, mp.mpf(b), m)):.6f}' for b in ((1,) if m == 0 else (1, 10, 100, 10**4, 10**6))))
