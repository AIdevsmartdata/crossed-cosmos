"""Exact checks of the numerical comparisons in "From a certified gap in three
dimensions to a gap in four dimensions with one weakly coupled axis".

Second implementation, written independently of check_constants.mjs. Python
standard library only. Run: python3 -I check_constants.py
The bounds R16 and R72 for the three-dimensional layer are inputs taken from
Section 7 of the three-dimensional certificate. The script does not check the
proofs and does not rerun that certificate.
"""
from fractions import Fraction as Q

if not __debug__:
    raise RuntimeError("Run without -O to enable the checks.")

H_LO = Q(14, 1000) - Q(14, 1000) ** 2 / 2                 # below log(1.014)
H_HI = H_LO + Q(14, 1000) ** 3 / 3                        # above log(1.014)


def exp_bounds(x):
    """Rational lower and upper bounds for exp(x), 0 <= x < 15."""
    assert 0 <= x < 15
    term = total = Q(1)
    for i in range(1, 61):
        term *= x / i
        total += term
    return total, total + term * x / 61 / (1 - x / 62)


def coefficient(t):
    """The explicit activity bound C(t) of Section 3, valid for t <= 1/750."""
    return (Q(47, 1000) + 5 * Q(6, 4) ** 6 * t ** 2
            + t ** 4 / 6 * (14 * 17 ** 7 + Q(17 ** 8) / (1 - 17 * t)))


def cost(n, d, c=None):
    t = Q(1, d)
    return 192 * (coefficient(t) if c is None else c) * (n * t) ** 4


# Section 3: cycle sums and activity per site.
s = Q(1, 750) / 4
for k, bound in ((4, Q(47, 1000) * Q(1, 750) ** 4 / 3), (6, 5 * s ** 6)):
    z = s ** k
    assert z * (4 - 3 * z + z * z) / (1 - z) ** 3 < bound
assert coefficient(Q(1, 820)) < Q(52, 1000)
print("activity per site / t^4 at t=1/820 <=", float(coefficient(Q(1, 820))))

# Theorem 1: the three rows.
for n, d, R72, a, G in ((224, 1500, None, None, None),
                        (164, 940, Q(51892176, 10 ** 10), Q(525, 10 ** 5), Q(311, 100)),
                        (144, 820, Q(348112, 10 ** 8), Q(350, 10 ** 5), Q(352, 100))):
    if a is None:
        x, target = Q(14), Q(1, 100)
    else:
        assert 2 * R72 < 2 * a - 2 * a * a and a <= Q(1, 180)
        assert a * exp_bounds(G + Q(210 * 72, 100 * 71))[1] < 1      # G <= -log a - 2.10*72/71
        x, target = Q(315, 100) + G * n / 48, Q(135, 10 ** 4)
    left = 24 * n / exp_bounds(x)[0] + cost(n, d, Q(52, 1000))
    assert left < target < H_LO
    print(f"row b_max, t=1/{d}, n={n}: left side <= {float(left):.9f}")

# Section 4: optimisation of the analytic bound.
for G, best, d in ((Q(352, 100), 144, 809), (Q(311, 100), 164, 918)):
    ok = lambda n, D, i: 24 * n / exp_bounds(Q(315, 100) + G * n / 48)[i] + cost(n, D)
    assert ok(best, d, 0) < H_LO
    for n in range(72, 400, 4):
        if G * n / 48 + Q(315, 100) < 15:
            assert ok(n, d - 1, 1) > H_HI
        else:
            assert cost(n, d - 1) > H_HI
    print(f"analytic optimum t in [1/{d}, 1/{d - 1}) at n={best}")

# Section 4: finite recurrence with upward rounding on the grid 1/D.
D = 10 ** 12


def J(num, den):
    """First grid point y/D in (0, 1/4] with (1+y)^2 >= (num/den)(1+y^2)."""
    good = lambda y: den * (D + y) ** 2 >= num * (D * D + y * y)
    lo, hi = 0, D // 4
    assert not good(lo) and good(hi)
    while hi - lo > 1:
        mid = (lo + hi) // 2
        lo, hi = (lo, mid) if good(mid) else (mid, hi)
    return hi


def root_power(x, k):
    """Integer l with (l/D)^k <= (x/D)^(k+1) < ((l+1)/D)^k."""
    target, lo, hi = x ** (k + 1), 0, 3 * D
    assert D * hi ** k > target
    while hi - lo > 1:
        mid = (lo + hi) // 2
        lo, hi = (mid, hi) if D * mid ** k <= target else (lo, mid)
    return lo


def sequence(R, start, last=224):
    x, out = J((D + R) ** 2, D * D), {}
    out[start] = x
    for k in range(start, last):
        for _ in range(2):
            x = J((root_power(D + x, k) + 1) ** 2, D * D + root_power(x, k) ** 2)
        x = root_power(x, k) + 1
        assert 0 < x <= D // 4
        out[k + 1] = x
    return out


r = sequence(52_140_000_000, 16)
assert (24 * 224) ** 2 * Q(r[224], D) ** 3 < Q(88, 10 ** 5) ** 2
print(f"R16 <= 0.05214: rho_224 <= {r[224]}/10^12, alpha(0) < 0.00088")

for r16, r72, best, d in ((47_785_900_000, 3_481_120_000, 140, 793),
                          (50_352_650_000, 5_035_660_000, 156, 886),
                          (52_138_332_100, 5_189_217_600, 160, 894)):
    for start, R in ((16, r16), (72, r72)):
        rho = sequence(R, start)
        for n in range(start, 225, 4):
            layer = (24 * n) ** 2 * Q(rho[n], D) ** 3
            room = H_LO - cost(n, d)
            if start == 72 and n == best:
                assert room > 0 and layer < room ** 2
                print(f"R72 <= {R}/10^12: t=1/{d} passes at n={n}, rho_n <= {rho[n]}/10^12")
            room = H_HI - cost(n, d - 1)
            assert room <= 0 or layer > room ** 2           # 1/(d-1) never passes
    assert 192 * Q(47, 1000) * Q(224, d) ** 4 > H_HI        # nor does any n >= 224
print("All checks passed.")
