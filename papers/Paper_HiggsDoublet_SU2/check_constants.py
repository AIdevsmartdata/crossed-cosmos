"""Interval arithmetic check of the numbers in Section 9 (dimension three) of the note
"Mass gap for the SU(2) lattice gauge theory with a frozen doublet Higgs field at coupling K >= C (beta ln beta)^(1/2)".

Every inequality between numbers used in the proof of Theorem 1.2 is checked with mpmath intervals (35 digits), and the rational
identities are checked exactly. The monotonicity arguments and the general count of the plaquettes are in the note; the last part
enumerates the mixed plaquettes on small tori as a test of that count. This is a check of the numbers, not a formal proof.

Usage: python check_constants.py        (requires mpmath; stops with an error if a check fails)
"""
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb

from mpmath import iv

iv.dps = 35
I = iv.mpf
log, sqrt, exp = iv.log, iv.sqrt, iv.exp
total = 0


def interval(x):
    if isinstance(x, Q):
        return I(x.numerator) / x.denominator
    return I(x)


def strict(name, left, right):
    """Proves left < right in the sense of intervals."""
    global total
    a, b = interval(left), interval(right)
    if not a.b < b.a:
        raise ArithmeticError((name, a, b))
    print(f"OK  {name}   {a} < {b}")
    total += 1


def exact(name, value, expected):
    global total
    if value != expected:
        raise ArithmeticError((name, value, expected))
    print(f"OK  {name} = {value}")
    total += 1


d = 3
C0 = 500_000
C1, C2 = Q("2.02"), Q("4.26")
K0 = 410_000
r0 = Q(1, 8)
A = 4 * (2 * d + 3)
M = A // 2 + 3 * d + 1
R = 2 ** (d - 1) * M  # beta rho^2 = R ln n
inv_c1 = 16 * (d - 1) * C1**2
inv_c2 = 48 * (d - 1) * C2
link_cost = 2 ** (d + 1) * M / r0**2
curvature = Q("4328.026")
orientations = comb(d, 2)
incidence = 2 * (d - 1)

print("d = 3, C0 = 500000, K >= 410000, intervals with 35 digits")
print("\nSections 4 and 5: the extension and its Hessian")
strict("h'", sqrt(I(64) / 63), Q("1.01"))
strict("h''", sqrt(I(64) / 63) ** 3 / 16, Q("0.065"))
strict("D^2 W", Q("1.01") ** 2 + Q(5, 2) * Q("0.065"), Q("1.19"))
exact("C1", 2 * Q("1.01"), C1)
exact("bound of D^2 F", Q("1.19") + 3 * Q("1.01") ** 2, Q("4.2503"))
strict("D^2 F", Q("4.2503"), C2)
strict("exp(1/2) - 1", exp(I(1) / 2) - 1, 1)
strict("2e", 2 * exp(1), 6)
exact("1/c1", inv_c1, Q("130.5728"))
exact("1/c2", inv_c2, Q("408.96"))
exact("loss of the weights / K", 2 * incidence * C1**2 / inv_c1, Q(1, 4))
exact("loss of the curvature / K", 6 * incidence * C2 / inv_c2, Q(1, 4))

print("\nLemma 7.1: conditions on K, beta and l")
exact("A, M, R", (A, M, R), (36, 28, 112))
strict("lower bound of K", K0, 416_277)
strict("C0 sqrt(ln 2)", 416_277, C0 * sqrt(log(2)))
strict("Gaussian integral of a link", 4 * iv.pi, K0)
exact("coefficient of ln n", link_cost, 28_672)
strict("coefficient of sqrt(beta ln n)", interval(inv_c2) * sqrt(R), curvature)
strict("K <= (2+beta)^2, links", 3 * link_cost, C0)
strict("K <= (2+beta)^2, plaquettes", sqrt(3) * interval(curvature), C0)
# K > (2+beta)^2: the two ratios below increase if ln(2K) > 1.
strict("monotonicity of the ratios", 1, log(2 * K0))
strict("K/(28672 ln(2K)) at K = 410000", Q("1.05"), K0 / (interval(link_cost) * log(2 * K0)))
strict("K^(3/4)/(4328.026 sqrt(ln(2K))) at K = 410000", Q("1.014"),
       sqrt(sqrt(I(K0) ** 3)) / (interval(curvature) * sqrt(log(2 * K0))))
# l/n <= 2A sqrt(1/(c1 K0)) (ln n)/sqrt(n), and the last factor decreases.
strict("monotonicity of (ln n)/sqrt(n)", 2, log(K0))
strict("smallest l", 8, A * log(K0))
strict("l/n", 2 * A * sqrt(interval(inv_c1)) * log(K0) / K0, Q("0.026"))
strict("l < n", Q("0.026"), 1)

print("\nProposition 7.2, step 1: the modified partition functions")
exact("plaquettes per site", orientations, 3)
exact("plaquettes per link", incidence, 4)
D_factor = 2 * d * (d - 1)
exact("coefficient of (l-1)(l-2) in |D|", D_factor, 12)
# 2/K in (6.1), two gradients 2 rho C1, multiplicity sqrt(4)
cov_factor = 2 * 2 * 2 * 2
exact("square of the covariance factor", cov_factor**2, (2 * 2 * 2) ** 2 * incidence)
Z_factor = 2**d * orientations * 2 * cov_factor
exact("factor of the two interpolations", Z_factor, 768)
prefactor = Z_factor * exp(2) * interval(C1) ** 2 * sqrt(D_factor) * R
strict("coefficient of beta (ln n) l^4/K", prefactor, 9_000_000)
power = d + (d - 1) // 2 + 2
exact("power of n, with beta, ln n, l <= n and K >= 1", power, 6)
exact("power absorbed", Q(A, 4) - power, 3)
strict("9*10^6/n^3", Q(9_000_000, K0**3), Q(1, 2))

print("\nProposition 7.2, step 2: true and modified partition functions")
strict("radius 1/(2 sqrt(n))", 1 / (2 * sqrt(K0)), r0)
strict("Haar measure in the chart", Q(1, 6), sqrt(3) / (3 * iv.pi))
exact("volume per link, denominator without n^(3/2)", 6 * 2**3, 48)
strict("cost of the links before t^2", Q(d, 2), 24)
exact("cost of the plaquettes before t^2", orientations * Q(4**2, 2), 24)
exact("cost of the action per site", Q(24, 4), 6)
strict("Gaussian integral for K >= 4 pi", 1 / (2 * iv.pi**2), 1)
exact("exponent of the links", link_cost * r0**2 / 2 ** (d + 1), M)
exact("exponent of the plaquettes", Q(R, 2 ** (d - 1)), M)
exact("events per site", d + orientations, 6)
exact("power of n for the complement of Gamma", d + Q(3 * d, 2) - M, Q(-41, 2))
exact("power available", M - d - Q(3 * d, 2) - Q(A, 2), Q(5, 2))
chessboard = 16 * (d + orientations) * 2**d * 48**d * exp(6)
strict("16*48^4 e^6", chessboard, 34_300_000_000)
strict("absorbed by n^(5/2)", 34_300_000_000, K0**2 * sqrt(K0))
strict("domain of the bound of the logarithm", Q(1, 16), Q(1, 2))
exact("total for the true partition functions", Q(1, 2) + (2 + 1) * Q(2, 16), Q(7, 8))

print("\nSection 8: doubling and spectral rate")
strict("exp(1/5) - 1", exp(I(1) / 5) - 1, Q("0.2215"))
strict("fraction", Q("1.9"), 2 / (1 + Q("0.2215") ** 2))
strict("range of the chord", Q("1.9") * Q("0.2215"), Q("0.421"))
strict("slope of the chord", Q("0.83"), log(I("1.421")) / I("0.421"))
strict("lower bound of D/s", Q(3, 2), Q("1.9") * Q("0.83"))
strict("contraction", 2 / Q("1.5") ** 2, 1)
exact("exponent A/4", Q(A, 4), 9)
strict("start, 405 n^-9", Q(5 * 9 ** (d - 1), K0**9), 1)
strict("loss of rate", 8 * (d - 1) * log(9), A * log(K0))
strict("side of the dyadic sections", 4 * A, C0)


def count_mixed_plaquettes(ell, period):
    """Enumerates corners and inner links, without the count by faces."""
    sides = (period, 2 * ell, 2 * ell)

    def shift(x, i):
        y = list(x)
        y[i] = (y[i] + 1) % sides[i]
        return tuple(y)

    def inside(x):
        return all(min(a, side - a) < ell // 2 for a, side in zip(x, sides))

    count = 0
    for x in product(*(range(side) for side in sides)):
        for i, j in combinations(range(d), 2):
            y, z = shift(x, i), shift(x, j)
            corners = [inside(p) for p in (x, y, shift(y, j), z)]
            inner = sum(corners[k] and corners[k - 1] for k in range(4))
            if inner and not all(corners):
                if inner != 1:
                    raise ArithmeticError((sides, x, i, j, inner))
                count += 1
    exact(f"|D| on {sides}", count, D_factor * (ell - 1) * (ell - 2))
    strict(f"upper bound of |D| on {sides}", count, 12 * ell**2)


print("\nDirect count of the mixed plaquettes")
for ell in (8, 16):
    for period in (ell, 2 * ell):
        count_mixed_plaquettes(ell, period)

print("\nRemark 10.1: K < beta")
strict("uniform condition at beta = 7.5*10^12", C0**2 * (1 + I("7.5e12")) * log(2 + I("7.5e12")), I("7.5e12") ** 2)
strict("curvature condition at beta = 3.9*10^8", interval(Q("4328.03")) ** 2 * log(2 * I("3.9e8")), I("3.9e8"))
strict("link condition at beta = 3.9*10^8", 28_672 * log(2 * I("3.9e8")), I("3.9e8"))

print(f"\n{total} checks passed, no failure.")
