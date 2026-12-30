"""The example of Proposition 9: for two coupled integrated links the comparison fails.
After integration over g_1 the integral over g_2 = (x0, x1, x2, x3) is one-dimensional:
Z(D) = (2/pi) int sqrt(1-t^2) z(sqrt(2+2t)) exp(-t d1) sinhc(sqrt(1-t^2) sqrt(delta^2+d_perp^2)) dt,  t = x1, D = d1 i + d_perp."""
import numpy as np
from scipy.special import iv
z = lambda t: 2*iv(1, t)/t
sinhc = lambda y: np.where(np.abs(y) < 1e-6, 1+y*y/6, np.sinh(y)/np.where(np.abs(y) < 1e-6, 1, y))
th, w = np.polynomial.legendre.leggauss(200); th = (th+1)*np.pi/2; w = w*np.pi/2; t = np.cos(th); s = np.sin(th)
def Z(d1, dp, delta): return (w*2/np.pi*s*s*z(np.sqrt(np.maximum(2+2*t, 1e-14)))*np.exp(-t*d1)*sinhc(s*np.hypot(delta, dp))).sum()
u, wu = np.polynomial.legendre.leggauss(60)
for delta, c in ((2**-9, 2**-7), (0.05, 0.05), (0.2, 0.2)):
    F = [-np.log(Z(2*c*(1-x*x), 2*c*abs(x)*np.sqrt(1-x*x), delta)) for x in u]
    print('delta = %.6f, c = %.6f :  int F(h^r K) dr - [F(h)+F(K)-F(1)] = %.4e' % (delta, c, (wu/2*np.array(F)).sum()+np.log(Z(0., 0., delta))))
print('lower bound of the text for the first line: %.4e' % 2**-14)
