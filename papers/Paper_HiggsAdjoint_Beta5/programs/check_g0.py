"""Interval arithmetic check of the bounds (10) of the article
"Mass gap for the three-dimensional SU(2) lattice gauge theory with a frozen adjoint Higgs field of strength K >= C beta^5":

    g0 = 1/2 int_0^oo (exp(-s) I0(s))^3 ds,    0.25273 < g0 < 0.25274,    2.494 < pi^2 g0 < 2.495.

The integral is split at S = 100. All coefficients are exact rational numbers; the only integrals are those of monomials, in closed form.

1. 0 <= s <= S. The coefficient of (s/2)^(2n) in I0(s)^3 is C_n/(n!)^2, where C_n = sum_k binom(n,k)^2 binom(2k,k) is the sum of the
squares of the trinomial coefficients of order n. So this part of g0 is
    sum_{n>=0} C_n binom(2n,n)/(6*36^n) * (1 - exp(-3S) sum_{k<=2n} (3S)^k/k!).
C_n <= 9^n, so the coefficients of I0(s)^3 are at most those of cosh(3s). Hence the terms n > 500 are positive and their sum is at most
    (S/2) * (3S)^1002/1002! / (1 - (3S)^2/(1003*1004)) < 10^(-85).

2. s >= S. Put F(s) = sqrt(2 pi s) exp(-s) I0(s). The substitution t = s(1 - cos theta) in I0(s) = (1/pi) int_0^pi exp(s cos theta) d theta gives
    F(s) = pi^(-1/2) int_0^{2s} exp(-t) t^(-1/2) (1 - t/(2s))^(-1/2) dt.
For 0 <= t <= s and x = t/(2s) <= 1/2 the binomial series of (1-x)^(-1/2) has the coefficients binom(2k,k)/4^k <= 1. So the remainder after
the degree 11 is between 0 and 2x^12. Let (1/2)_k be the rising factorial and
    P(s) = sum_{k<=11} binom(2k,k) (1/2)_k/(8s)^k,
the integral of the polynomial over all t > 0. The part of this integral with t > s is at most sqrt(2) exp(-s/2)/(1 - 12/s), because
exp(-t) <= exp(-s/2) exp(-t/2) there and (1/2)_k <= 12^k. The part of F(s) with t > s is at most sqrt(2 pi s) exp(-s). Both decrease in s
and are less than 10^(-20) at s = S. Therefore, for s >= S,
    P(s) - 10^(-20) <= F(s) <= P(s) + 10^(-20) + 2 (1/2)_12/(2s)^12.
The two outer terms are positive. We take the cubes, multiply by (2 pi)^(-3/2) s^(-3/2)/2 and integrate each monomial over s >= S.

This is a check of the numbers, not a formal proof.
Usage: python check_g0.py        (requires mpmath; stops with an error if a check fails)
"""
from fractions import Fraction as Q
from math import comb, factorial

from mpmath import iv

iv.dps = 65
I = iv.mpf
S, ORDER, LAST = 100, 12, 500


def check(ok, name):
    if not ok:
        raise ArithmeticError(name)


def ball(q):
    """Interval which contains the rational number q."""
    return I(q.numerator) / q.denominator


def first_part():
    central = [comb(2 * k, k) for k in range(LAST + 1)]
    x = 3 * S
    decay = iv.exp(-x)
    term = partial = I(1)  # partial = sum_{k<=2n} x^k/k!
    total = I(0)
    for n in range(LAST + 1):
        if n:
            for j in (2 * n - 1, 2 * n):
                term = term * x / j
                partial = partial + term
        c = sum(comb(n, k) ** 2 * central[k] for k in range(n + 1))
        check(c <= 9**n, "C_n <= 9^n")
        total += I(c * central[n]) / (6 * 36**n) * (1 - decay * partial)
    j = 2 * LAST + 2
    rest = Q(S, 2) * Q(x**j, factorial(j)) / (1 - Q(x * x, (j + 1) * (j + 2)))
    check(0 < rest < Q(1, 10**85), "terms n > 500")
    return total + I([0, 1]) * ball(rest)


def half_integral_of_cube(a):
    """1/2 int_S^oo s^(-3/2) (sum_j a_j s^(-j))^3 ds, exactly; the square root of S = 100 is 10."""
    return sum(
        a[i] * a[j] * a[k] / ((2 * (i + j + k) + 1) * 10 * S ** (i + j + k))
        for i in range(len(a)) for j in range(len(a)) for k in range(len(a))
    )


def second_part():
    small = Q(1, 10**20)
    check(iv.sqrt(2) * iv.exp(-I(S) / 2) / (1 - I(ORDER) / S) < ball(small), "polynomial beyond t = s")
    check(iv.sqrt(2 * iv.pi * S) * iv.exp(-S) < ball(small), "exact integrand beyond t = s")
    p, rising = [], Q(1)
    for k in range(ORDER):
        p.append(Q(comb(2 * k, k), 8**k) * rising)
        rising *= Q(2 * k + 1, 2)
    check(p[:3] == [1, Q(1, 8), Q(9, 128)], "first coefficients of F")
    low = half_integral_of_cube([p[0] - small] + p[1:])
    high = half_integral_of_cube([p[0] + small] + p[1:] + [2 * rising / 2**ORDER])
    check(0 < low < high, "order of the two bounds")
    return (ball(low) + I([0, 1]) * ball(high - low)) / (2 * iv.pi * iv.sqrt(2 * iv.pi))


def show(name, value, places=18):
    k = int((value * 10**places).a)
    check(I(k) / 10**places < value and value < I(k + 1) / 10**places, "decimal enclosure of " + name)
    digits = lambda n: f"{n // 10**places}.{n % 10**places:0{places}d}"
    print(f"{digits(k)} < {name} < {digits(k + 1)}")


if __name__ == "__main__":
    a, b = first_part(), second_part()
    g0 = a + b
    m = iv.pi**2 * g0
    check(I("0.25273") < g0 and g0 < I("0.25274"), "g0 in (10)")
    check(I("2.494") < m and m < I("2.495"), "pi^2 g0 in (10)")
    show("part 0 <= s <= 100", a)
    show("part s >= 100", b)
    show("g0", g0)
    show("pi^2 g0", m)
    print("The bounds (10) hold.")
