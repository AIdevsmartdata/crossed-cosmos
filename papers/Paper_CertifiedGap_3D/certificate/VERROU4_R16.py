# python3 -I VERROU4_R16.py
"""Exact integer checks from upper bounds on R_16.

Francescato, hexagon:2612.03348v3, Def. 3.6, Thm. 3.7, Props. 3.10, 5.5.
No floating point operations. Inputs are the first column of R bounds in
the section on rectangles. The second input dominates both extension rows.
"""
from fractions import Fraction as F


S, N, L = 16, 156, 78
D = 10**12


def check(condition):
    if not condition:
        raise ArithmeticError("failed rational comparison")


def power(x, n):
    """Bracket D*(x/D)^((n+1)/n) by integers."""
    check(0 < x <= 2 * D and n >= 1)
    target = x ** (n + 1)
    lo, hi = 0, 4 * D
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if D * mid**n <= target:
            lo = mid
        else:
            hi = mid
    check(D * lo**n <= target <= D * hi**n)
    return lo, hi


def inverse(num, den):
    """Find u on the grid with exp(d(u/D)) >= num/den."""
    check(num > den > 0)
    lo, hi = 0, D // 4
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if (D + mid)**2 * den >= num * (D**2 + mid**2):
            hi = mid
        else:
            lo = mid
    check(0 < 4 * hi <= D and (D + hi)**2 * den >= num * (D**2 + hi**2))
    return hi


def transverse(x, n):
    # exp(T_q(r)) = ((1+r)^q)^2 / (1 + (r^q)^2), q = 1+1/n.
    check(0 < 4 * x <= D)
    upper = power(D + x, n)[1]
    lower = power(x, n)[0]
    return inverse(upper**2, D**2 + lower**2)


def run(R, mu):
    seed = (1 + R)**2
    x = inverse(seed.numerator, seed.denominator)
    rho = {S: F(x, D)}
    for n in range(S, N):
        u = transverse(x, n)
        v = transverse(u, n)
        x = power(v, n)[1]
        check(0 < 4 * x <= D)
        rho[n+1] = F(x, D)
        # (1 - mu)^n <= exp(-mu*n).
        check(0 < mu < 1 and rho[n] <= (1 - mu)**n)
    # For 0 < t <= A, b(t) <= b(A) < B by Lemma 3.9,
    # log(1+A) <= A and log(1000) < 7 since (1+7/512)^512 > 1000.
    A, B = F(1, 1000), F(101, 100)
    check((1 + F(7, 512))**512 > 1000)
    check((1+A)/(1-A)*(1 + A**2 + 7*A) < B)
    a = rho[N]
    check(0 < 2*B < N and 0 < a < a/(1-2*B/N) < A <= F(1, 4))
    # U < A, c < 2*B, a*exp(c/N) < A since exp(t) <= 1/(1-t).
    # a < exp(-K) implies G > N*mu in Proposition 3.10.
    K = N*mu + 2*B*N/(N-1)
    check(0 < K < 4096 and a < (1-K/4096)**4096)
    # All three radii are in the finite part, including its endpoint.
    check(L % 2 == 0 and L >= 2*S and mu*L >= F('2.562'))
    check(rho[L//2] <= F('0.0284') and rho[L] <= F('0.01')
          and rho[2*L] <= F('0.005'))
    print(f"R16 <= {R}, mu = {mu}, L = {L}")
    for n in [S, L//2, 72, L, N]:
        print(f"  rho[{n}] = {rho[n]}")
    print(f"  finite steps = {N-S}, tail and tube checks passed")


if __name__ == "__main__":
    print("python3 -I VERROU4_R16.py")
    run(F('0.04778590'), F(1, 24))
    run(F('0.0521383321'), F('0.036'))
