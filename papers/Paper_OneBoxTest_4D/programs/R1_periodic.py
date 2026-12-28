"""Exact rational certificates for the ordinary 4D box.
Run: python3 -I R1_periodic.py. No floating point arithmetic or packages.
The operator estimates and the physical one-box hypothesis are inputs.
"""
from fractions import Fraction as Q
from math import factorial


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


r = Q(".1582")
require(Q("1.014")*(1+r**4)**3 <= (1+r**3)**4, "initial section")
rows = [
    (4, 6, 3, ".1908 .2332 .2906"),
    (6, 8, 4, ".3180 .3493 .3858"),
    (4, 6, 3, ".1789 .2176 .2691"),
    (6, 8, 4, ".2936 .3214 .3533"),
    (4, 6, 3, ".1487 .1787 .2173"),
    (6, 8, 4, ".2358 .2563 .2792"),
]
for row, (a, B, p, entries) in enumerate(rows, start=1):
    for x in map(Q, entries.split()):
        require(0 < r <= x < 1, (row, r, x))
        require((1+r**p)**B * (1+x**a)**p <= (1+x**p)**a, (row, r, x))
        r = x
    if B == 8:
        r = r**2
print("Initial section and 18 changes of a side verified.")
rho = Q(".078")
require(r <= rho, "entry into the uniform regime")
factors = list(map(Q, "1 1.3 1.7 2.25".split()))
for a, c in zip(factors, factors[1:]):
    require(1 <= a <= c and c*rho < 1, "ordering")
    require((8*a**3 + 3*c**4*rho)*(2+c**3*rho**3) <= 8*c**3, (a, c))
require(factors[-1]**2 * r < Q(".395"), "contraction")
# Taylor polynomial of odd degree is a lower bound at a negative argument.
require(Q(".395") < sum(Q(-4, 5)**k/factorial(k) for k in range(6)), "gap")
print("Three uniform factors and the rate 1/(5n) verified.")
q = Q(3, 121)
t = Q(".158")
require(q < t*t, "square root bound")
require((1+q*t)**4 < Q("1.014")*(1+q*q)**3, "binary threshold")
require(2*(1-31*q) > Q(".45")*(1+t/30), "slope lower bound")
require(Q(4, 62) < Q(".45")**2, "slope upper bound")
require(30*q + Q(31, 3)*q == 1, "mass constraint")
print("Rational comparisons for I <= 1/31 and S <= h(3/124) verified.")

# Auxiliary cubic rounds in the lower half of Table 1.
rows = """1 0.003093 0.1936 0.2631 0.3726 0.002676
2 0.002676 0.1840 0.2489 0.3491 0.001811
4 0.001811 0.1604 0.2146 0.2949 0.000658
2 0.003107 0.1940 0.2637 0.3736 0.002720
4 0.002720 0.1850 0.2504 0.3516 0.001890
8 0.001890 0.1628 0.2180 0.3002 0.000732
4 0.002266 0.1735 0.2335 0.3244 0.001166
8 0.001166 0.1376 0.1822 0.2462 0.000223
4 0.002490 0.1794 0.2421 0.3381 0.001494
8 0.001494 0.1500 0.1997 0.2723 0.000408""".splitlines()
result = None
for line in rows:
    scale, r, a, b, c, after = map(Q, line.split())
    if result is not None and result > Q(".001"):
        require(r == result and scale == 2*previous_scale, "chained input")
    for v in (a, b, c):
        require((1+v**3)**4 > (1+v**4)**3*(1+r)**8, (r,v))
        r = v**3
    require(r**2 <= after and c < Q(".4"), line)
    result, previous_scale = after, scale
require(result <= Q(".001"), "last row")
r = Q(".001")
for v in map(Q, ".130445 .172277 .23192".split()):
    require(v**3 * (Q(2,3) - v/2 - v**3/3) > Q(4,3)*r, v)
    r = v**3
require(100*v**4 < Q(".28931"), "reference round")
require(Q(".28931") < sum(Q(-124,100)**k/factorial(k) for k in range(12)),
        "reference exponent")
print("30 exact cubic comparisons and uniform reference round verified.")
