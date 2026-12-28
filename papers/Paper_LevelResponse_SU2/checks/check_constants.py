"""Check the scalar estimates for the discrete Wilson transfer.

Run with Python 3.8 or later: python3 -I check_constants.py
Only the standard library is needed. All comparisons use exact fractions
and outward bounds. This checks the constants, not the operator estimates.
"""

from fractions import Fraction as Q
from math import factorial, isqrt


SCALE = 10**30


def round_down(x):
    return Q((x.numerator * SCALE) // x.denominator, SCALE)


def round_up(x):
    return -round_down(-x)


def exp_bounds(x):
    """Enclose exp(x) using range reduction, a Taylor sum and squaring."""
    x = Q(x)
    if x < 0:
        lo, hi = exp_bounds(-x)
        return 1 / hi, 1 / lo
    steps = 0
    while x > 1:
        x /= 2
        steps += 1
    lo = sum(x**j / factorial(j) for j in range(12))
    # From degree 12 onward, consecutive terms have ratio at most x/13.
    hi = lo + x**12 / factorial(12) / (1 - x / 13)
    for _ in range(steps):
        lo, hi = round_down(lo * lo), round_up(hi * hi)
    return round_down(lo), round_up(hi)


def exp_hi(x):
    return exp_bounds(x)[1]


def sqrt_hi(x):
    x = Q(x)
    return Q(isqrt((x.numerator * SCALE**2) // x.denominator) + 1, SCALE)


def check(label, lhs, rhs, *, strict=False):
    if not all(isinstance(value, (int, Q)) for value in (lhs, rhs)):
        raise TypeError("Non-rational input to " + label)
    if lhs > rhs or (strict and lhs == rhs):
        relation = "<" if strict else "<="
        raise ArithmeticError(f"{label}: expected {lhs} {relation} {rhs}")
    print("ok  " + label)


def main():
    # Worst endpoints throughout: beta >= 500, 0 <= lambda <= 1/6.
    beta, lam, g = Q(500), Q(1, 6), Q("1.49")
    b = lam / beta
    speed, response, deformation = Q("4.65"), 16000, 11230
    check("electric decay", g, Q("1.5") - Q("1.125") / beta)
    check("gap coefficient", Q("2.86"), 4 * (g - speed * lam))
    check("integrated response exponent", response * lam, 2667, strict=True)

    print("Local field and one period")
    r, M = Q(".18"), Q(".10")
    a, left = Q("1.23"), Q("1.65")
    u2 = (1 + M)**2
    # For j=1, the square of 2*A_1 is exp(6r)+(1+M)^2 exp(4r).
    a1 = exp_hi(3 * r) * sqrt_hi(1 + u2 * exp_hi(-2 * r)) / 2
    check("A_1", a1, Q("1.17"), strict=True)
    check("A_1 envelope", Q("1.17"), a)
    for j in (2, 3, 4):
        aj = exp_hi((4 - j) * r) * sqrt_hi((1 + u2)**j) / (1 if j == 4 else 2)
        check(f"A_{j}", aj, a * j, strict=True)
    for j in range(1, 5):
        lj = exp_hi(max(3 - j, 0) * r) * sqrt_hi((1 + u2)**(j - 1)) / 2
        check(f"L_{j}", lj, left)
    marked = M * (1 + M)**3
    right = (1 + M)**3 + 3 * M * (1 + M)**2
    field, moment = Q(".85"), Q("3.1")
    check("field", exp_hi(4 * r) / 4 + 2 * a * marked, field, strict=True)
    check("variation", 2 * (a * right + left * marked), speed, strict=True)
    check("marked field", exp_hi(4 * r) + 6 * a * marked, moment, strict=True)
    safe = Q(".177")
    check("end radius", safe, r - g / beta)
    check("period drift", speed * lam, g, strict=True)
    check("maximum over one period", field * lam / g + moment * b, M, strict=True)

    print("Vacuum correction")
    base, outer = Q(".126"), Q(".128")
    check("transported radius", base + speed * b, outer)
    delta = safe - outer
    m, mp, mf = Q(".083"), Q(".76"), Q("6.64")
    check("M at radius .128", M * exp_hi(-4 * delta), m, strict=True)
    check("M' at radius .128", M * exp_hi(-1) / delta, mp, strict=True)
    check("M of the field", moment + speed * mp, mf)
    # For 0 <= h = 4.65*b <= speed*b_max the shifted exponent per link
    # is h - 2*(base + h - m) = -2*(base - m) - h.
    decay = Q(".086")
    check("annihilation radius", m, base, strict=True)
    check("unshifted exponent", decay, 2 * (base - m))
    for h in (Q(0), speed * b):
        check(f"shifted exponent at h={h}", h - 2 * (base + h - m), -decay)
    # For every k >= 4, both 1/k and exp(-decay*k) decrease with k.
    check("annihilation prefactor", Q(1, 4) + 2 * m, Q(".416"))
    check("annihilation exponential", exp_hi(-4 * decay), Q(".71"), strict=True)
    factor = lam / g * Q(".416") * Q(".71")
    costs = (speed * lam / g, m, mf * factor, speed * mp * factor)
    contraction = Q(".95")
    check("four Neumann terms", sum(costs), contraction, strict=True)
    w = 17
    check("norm of w", field / (1 - contraction), w)

    print("Dominance and response")
    small, m0 = Q(".004"), Q(".051")
    check("vacuum moment", M * exp_hi(-4 * (safe - small)), m0, strict=True)
    check("plaquette multiplier", 4 * exp_hi(4 * small), 5)
    check("commutator exponential", exp_hi(6 * m0), Q("1.4"))
    eta_ratio = Q(".004667")
    check("eta_k / k", 14 * b, eta_ratio)
    check("exponent per link", small + 2 * m0 + eta_ratio, Q(".111"))
    # Divide the bracket by k. For all k >= 4, (k+3)/k <= 1+3/4.
    bracket = Q("6.6")
    check("bracket for every k >= 4",
          1 + 3 * eta_ratio + 28 * lam / g * Q(7, 4), bracket)
    slack = Q(".015")
    check("remaining radius", slack, base - Q(".111"))
    # The maximum of x*exp(-slack*x) on x >= 0 is 1/(e*slack).
    check("weighted support size for every k", exp_hi(-1) / slack, 25)
    check("deformation speed", speed + 4 * bracket * 25 * w, deformation)
    start, loss, extra = Q(".40"), speed * lam / 2, Q(deformation, response)
    # Radii multiplied by beta. The minimum follows the first V and the
    # maximum follows K. The second V and the deformation return to start.
    check("minimum radius is positive", loss, start, strict=True)
    check("maximum scaled radius", start + loss + extra, Q("1.50"), strict=True)
    check("maximum radius in the small interval", Q("1.50") / beta, small)
    check("strict return contraction", 2 * loss + extra, g, strict=True)

    print("Block operator norms and trace")
    low, high, block_speed = Q(".17"), safe, Q("6.15")
    check("exp(.177)", exp_hi(high), Q("1.194"))
    check("exp(-.17)", exp_hi(-low), Q(".845"))
    u = Q("1.930")
    check("1 + u in the block bounds", 1 + exp_hi(-low) * (1 + M), u)
    for j in range(1, 5):
        ahat = exp_hi((4 - j) * high) * (u**j + int(j == 4)) / 2
        check(f"Ahat_{j} basic", ahat, 2 * j)
        if j == 1:
            check("Ahat_1 refined", ahat, Q("1.65"), strict=True)
        else:
            check(f"Ahat_{j} refined", ahat, Q("2.7") * (j - 1))
        endpoint = high if j <= 3 else low
        lhat = exp_hi((3 - j) * endpoint) * u**(j - 1) / 2
        check(f"Lhat_{j}", lhat, Q("3.1"))
    per_link = Q("2.64")
    check("one marked link", Q("1.65") + Q("2.7") * 3 * M * (1 + M)**2, per_link)
    check("at least two marked links", 2 * ((1 + M)**2 + M * (1 + M)), per_link)
    check("block speed", 2 * (per_link + Q("3.1") * marked), block_speed, strict=True)
    check("block transport radius", low + block_speed * b, high, strict=True)
    power = Q(13, 2)
    check("trace exponent", power, 15 * (g - block_speed * lam), strict=True)
    # n >= 4, hence n^(13/2) >= 2^13. The series divided by y has
    # nonnegative coefficients, so it suffices to check y = 1/100.
    y = Q(1, 100)
    check("series range", exp_hi(-power) / 2**13, y, strict=True)
    check("sum of (ell+1)^2 y^ell for ell >= 1", (1 + y) / (1 - y)**3 - 1, 5 * y)
    target = Q("1.014")
    check("exponential tail", exp_hi(-power), Q(1, 400), strict=True)
    # N <= 24*n^3, hence 20*N*y <= 480*exp(-13/2)/n^(7/2).
    check("direct trace bound", exp_hi(480 * exp_hi(-power) / 128), target, strict=True)
    check("rounded trace bound", exp_hi(Q(480, 400 * 128)), target, strict=True)
    # The ceiling in J adds at most 4 to 4J and 1+log(n) >= 1.
    check("time coefficient", 20 + 4 / beta, 21)
    check("1.014 * (.014)^(1/3) < 1", target**3 * (target - 1), 1, strict=True)
    print("All scalar comparisons passed.")


if __name__ == "__main__":
    main()
