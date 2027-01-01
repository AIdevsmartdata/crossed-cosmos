# python3 -I cubes_constants.py > cubes_constants_output.txt
"""Check the numerical inequalities in "Doubling the whole box".

All computations use integers or fractions from the Python standard
library. Each decimal in an inequality denotes its exact rational value.
"""
from fractions import Fraction as F
from math import factorial as fac

if not __debug__:
    raise SystemExit("Run with assertions enabled (omit -O and -OO).")


def atan_rec(q):
    # Bound atan(1/q) by 32 and 33 terms of its alternating series.
    x = sum(F((-1)**k, (2*k+1)*q**(2*k+1)) for k in range(32))
    return x, x + F(1, 65*q**65)


# Machin's identity bounds pi between p and P, and sqrt(pi) between s and S.
a, b = atan_rec(5)
c, d = atan_rec(239)
p, P = F('3.14159265358'), F('3.14159265360')
assert p < 16*a-4*d < 16*b-4*c < P
s, S = F('1.7724538508'), F('1.7724538510')
assert s*s < p < P < S*S


def exp_bounds(x):
    """Enclose exp(x) using 96 Taylor terms and a geometric tail."""
    x = F(x)
    assert 0 < x < 97
    v = sum(x**j/fac(j) for j in range(96))
    return v, v + x**96/fac(96)/(1-x/97)


def em(x):
    """Return an upper bound on exp(-x)."""
    return 1/exp_bounds(x)[0]


def cosh_upper(x):
    low, high = exp_bounds(x)
    return (high + 1/low)/2


def bessel(t, m):
    """Enclose I_m(2t) for m = 0 or 1 using a geometric tail."""
    assert 1 <= t <= 8
    v = sum(F(t**(2*j+m), fac(j)*fac(j+m)) for j in range(40))
    return v, v + F(t**(80+m), fac(40)*fac(40+m))/(1-F(t*t, 41*(41+m)))


# Let p(t) and i(t) denote exp(-2t) times I_0(2t) and I_1(2t), and set
# f(t) = sqrt(4 pi t) p(t). The code uses lowercase p for a bound on pi.
assert 4*bessel(1, 1)[1] < 3*bessel(1, 0)[0]
assert 4*P*(em(2)*bessel(1, 0)[1])**2 < F('1.2')
assert 32*P*(em(16)*bessel(8, 0)[1])**2 < F('1.009')**2
print("Bessel. i(1)/p(1) < 3/4, f(1)^2 < 1.2, f(8) < 1.009.")

# Sum (j^2+k^2)^(-2) over a square, rounding up term by term.
# Two strip integrals bound the omitted tail by pi/(4 n^2).
n, scale = 400, 10**15
u = sum(1+scale//(j*j+k*k)**2 for j in range(1, n+1) for k in range(1, n+1))
upper = F(u, scale) + P/(4*n*n)
assert F(2, 3)*upper/p**4 < F('0.0029045')
assert 1/(24*p*p) < F('0.00423')
assert 4*F('0.0029045') < F('0.01162')
assert F(3, 8) + F('0.00423') < F('0.3793')
print("Volume. X_n < 0.0029045 n^4 + 0.00423 n^2.")

# Torus, t >= R^2/20. At R = 8, 4 R^2 sin^2(pi/R) = 64 (2-sqrt(2)).
# For s = t/R^2 = 1/20 the even tail from j = 2 has ratio at most exp(-4).
assert F('1.414214')**2 > 2 and 64*(2-F('1.414214')) > F('37.4')
assert 3*em('1.87')+2*em('3.2')/(1-em(4)) < F('0.546')
assert 1/exp_bounds(P*P/20)[1] > F('0.610')

# Torus, t <= R^2/20. Set w^2 = R^2/max(t, 1).
# The three tilts are R/(2t), 5/4 and 2, in order of decreasing t.
assert (cosh_upper('1.25')-1)/(2*F('1.25')**2) < F('0.2843')
assert 2*(cosh_upper('1.25')-1) < F('1.777')
assert 2*(cosh_upper(2)-1) < F('5.53')
assert F('1.2')/p/(1-em(20)) < F('0.41')
assert 4/(1-em(20)) < F('4.1')
assert 4*F('1.2')/p/(1-em(20))**2 < F('1.24')**2
# The first endpoint has w^2 = 20. The next two are t = 1 and
# t = 2R/5 at R = 8. The pairs are (w^2, lower bound on -log B).
for w2, x in [(20, '4.314'), (64, '8.223'), (20, '4.3136')]:
    assert F('0.41')*w2*em(x) < F('0.11')
    assert F('1.24')**2*w2*em(x)**2 < F('0.1')**2
# For t <= 1 use p(t) <= 1 and B <= exp(5.53 - 2R).
assert F('4.1')*64*em('10.47') < F('0.01')
assert F('4.1')*8*em('10.47') < F('0.1')
print("Torus. Long-time bound verified, E delta < 0.11 and delta < 0.1 at short times.")

# Cutting the rectangle. Bound the image correction epsilon for t <= R,
# then for R <= t <= R^2/4. The second exponent is largest at R = 8, t = 16.
assert 2*(cosh_upper(1)-1)-2 < -F('0.9138')
assert 32*em(8*F('0.9138'))/(1-em(32)) < F('0.046')
assert -8+32*(cosh_upper('0.5')-1) < -F('3.9159')
assert 4*F('1.009')/s*em('3.9159')/(1-em(16)) < F('0.046')
# Use t >= 1 in the estimates on the integral Y and the ratio r.
assert (1-em(4))/8 > F('0.1227')
assert 2-F(6, 7)*(1-em(4))/(1+em(4)) < F('1.18')
assert 4*F('0.1227')+2*F('0.454')-1 > F('0.398')
assert F('0.1227')+(1-F('0.454'))/4 < F('0.260')
assert F('0.398')-F('0.260')*F('1.18') > 0
print("Cut. epsilon < 0.046 and r < 1.18 on the stated intervals.")

# Round positive and negative terms of the leading coefficient A in
# opposite directions to obtain a lower bound before multiplying by 0.227.
A = 2/(P*S)-3/(8*p)-1/(6*s)+F(3, 64)
assert F('0.227')*A > F('0.04373')
assert F('0.227')*9/(2*p*s) < F('0.1835')
assert F('0.227')*3/4 < F('0.171')
assert F('0.04373')-F('0.01162') > F('0.0321')


def bound(R):
    return F('0.0321')-F('0.1835')/R-F('0.3793')/R**2


# The bound increases for R >= 8. The separate finite certificate
# checks every R below 16.
assert bound(8) > F('0.0032')
assert bound(16) > F('0.019')
print("Integral. 0.227 A > 0.04373, bound(8) > 0.0032, bound(16) > 0.019.")
