# python3 -I cubes_certificate.py > cubes_certificate_output.txt
"""Rational bounds on C(R) and C(2R) - C(R) for 1 <= R <= 15.

This is the finite check for "Doubling the whole box". It uses the two
segment eigenbases and integrates the heat kernels exactly, mode by mode.
Python 3.10 or later is sufficient. Only the standard library is needed.

An integer pair (a, b) encloses a quantity in [a/S, b/S] unless stated
otherwise. The last matrix products use integers with no intermediate
rounding. The two printed columns give outward bounds in units of 10^-10.
"""
from fractions import Fraction as F
from collections import Counter

if not __debug__:
    raise SystemExit("Run with assertions enabled (omit -O and -OO).")

S = 10**23


def ceil_ratio(x, y):
    return -((-x) // y)


def atan_rec(q):
    # Bound atan(1/q) by 32 and 33 terms of its alternating series.
    x = sum(F((-1)**k, (2*k+1)*q**(2*k+1)) for k in range(32))
    return x, x + F(1, 65*q**65)


a, b = atan_rec(5)
c, d = atan_rec(239)
# Machin's identity gives pi = 16 atan(1/5) - 4 atan(1/239).
pl, ph = (16*a-4*d)*S, (16*b-4*c)*S
PL = pl.numerator // pl.denominator
PH = ceil_ratio(ph.numerator, ph.denominator)


def cos_pi(k, h):
    # Reduce cos(pi k/h) to [0, pi]. Use the degree-41 Taylor polynomial.
    # The first unused term bounds the absolute error by |x|^42 / 42!.
    k %= 2*h
    k = min(k, 2*h-k)
    low, high = (k*PL)**2, (k*PH)**2
    t, u = S, S
    lo, hi = S, S
    for j in range(1, 22):
        den = (h*S)**2 * (2*j) * (2*j-1)
        t, u = t*low//den, ceil_ratio(u*high, den)
        if j == 21:
            return lo-u, hi+u
        if j % 2:
            lo, hi = lo-u, hi-t
        else:
            lo, hi = lo+t, hi+u


def plus(x, y):
    return x[0]+y[0], x[1]+y[1]


def mult(x, y):
    a, b = x
    c, d = y
    w = (a*c, a*d, b*c, b*d)
    return min(w)//S, ceil_ratio(max(w), S)


def overlap(x, y, num, den):
    """Enclose (num/den) times the squared scalar product of x and y."""
    lo = hi = 0
    for a, b in zip(x, y, strict=True):
        u, v = mult(a, b)
        lo += u
        hi += v
    # The squared interval has lower endpoint zero if it contains zero.
    small = max(0, lo, -hi)
    large = max(abs(lo), abs(hi))
    return num*small**2//(S*den), ceil_ratio(num*large**2, S*den)


def matrices(n):
    """Return segment eigenvalues and squared overlaps U, W, H."""
    # The cosine and sine rows are unnormalized. Factor their norms
    # into the squared overlaps below. Dirichlet rows include both ends.
    z = [cos_pi(k, 2*n) for k in range(4*n)]
    lam = [(max(0, 2*S-2*z[2*i][1]), 2*S-2*z[2*i][0]) for i in range(n)]
    N = [[z[(i*(2*x+1)) % (4*n)] for x in range(n)] for i in range(n)]
    D = [[z[(n-2*j*x) % (4*n)] for x in range(n+1)] for j in range(1, n)]
    P = [[plus(row[x], row[x+1]) for x in range(n)] for row in D]
    # Y uses twice the link midpoint. Divide the squared overlaps by 4.
    Y = [[((2*x+1)*lo, (2*x+1)*hi) for x, (lo, hi) in enumerate(row)] for row in N]
    w = [1] + [2]*(n-1)
    # U has Neumann rows i = 0,...,n-1 and Dirichlet columns j = 1,...,n-1.
    U = [[overlap(N[i], row, 2*w[i], n*n) for row in P] for i in range(n)]
    # W[j, k] = lambda_j U[j, k] = |<w_j, J w_k>|^2 is symmetric.
    W = [[mult(lam[i], e) for e in U[i]] for i in range(1, n)]
    # Diagonal entries cancel from the difference of the two orbital terms.
    H = [[overlap(N[i], Y[k], w[i]*w[k], 4*n*n) if k != i else (0, 0)
          for k in range(n)] for i in range(n)]
    return lam, U, W, H


def row_products(A, B):
    """Compute A times the transpose of B using exact integer products."""
    return [[sum(map(int.__mul__, a, b)) for b in B] for a in A]


def component(M, side):
    return [[x[side] for x in row] for row in M]


def pieces(lam, U, W, H, L, side):
    """Bound the positive and negative parts separately at scale 2*S^4.

    Each part is a polynomial with nonnegative coefficients in nonnegative
    entries. Select all lower endpoints for side 0, all upper ones for 1.
    """
    U, W, H, L = (component(M, side) for M in (U, W, H, L))
    # T is twice the integral of the two cosine terms, scaled by S^2.
    T = sum((4*S+x[side])*v for row in L for x, v in zip(lam[1:], row, strict=True))
    # The spin integral is the trace of (U L^T)^2.
    M = row_products(U, L)
    spin = sum(e*M[j][i] for i, row in enumerate(M) for j, e in enumerate(row))
    # A = L W^T and B = H L. The orbital contribution is
    # -4 sum_{i, k} A[i, k] (L[i, k] sum_l H[i, l] - B[i, k]).
    A = row_products(L, W)
    B = row_products(H, list(zip(*L)))
    pos = sum(sum(h)*sum(map(int.__mul__, a, l))
              for h, a, l in zip(H, A, L, strict=True))
    neg = sum(sum(map(int.__mul__, a, b)) for a, b in zip(A, B, strict=True))
    return S*S*T + 2*spin + 8*neg, 8*pos


def cube(n):
    """Enclose C(n) for a square of side n with two periods n."""
    # At n = 1 all links are frozen and the one-loop correction vanishes.
    if n == 1:
        return F(0), F(0)
    lam, U, W, H = matrices(n)
    # Fold the torus indices by symmetry. For even n the mode i = n/2
    # has eigenvalue exactly 4. Count every ordered pair of torus modes.
    corr = [lam[2*min(i, n-i)] if 2*min(i, n-i) < n else (4*S, 4*S)
            for i in range(n)]
    modes = Counter(plus(x, y) for x in corr for y in corr)
    lo = hi = 0
    for (a, b), count in modes.items():
        # L[i, j] = 1/(omega + lambda_i + lambda_j). The Dirichlet
        # index j starts at 1, so each denominator is strictly positive.
        # Taking the reciprocal reverses the order of the endpoints.
        L = [[(S*S//(b+q+t), ceil_ratio(S*S, a+p+r)) for r, t in lam[1:]]
             for p, q in lam]
        p0, m0 = pieces(lam, U, W, H, L, 0)
        p1, m1 = pieces(lam, U, W, H, L, 1)
        # Subtract the upper bound of the negative part for a lower bound.
        lo += count*(p0-m1)
        hi += count*(p1-m0)
    # The factor 2/n^4 cancels the 2 in the scale of pieces().
    return F(lo, n**4*S**4), F(hi, n**4*S**4)


def enclosure(lo, hi):
    """Round outwards to integers in units of 10^-10."""
    digits = 10**10
    x = lo*digits
    y = hi*digits
    lower = x.numerator // x.denominator
    upper = ceil_ratio(y.numerator, y.denominator)
    assert 0 <= upper - lower <= 1
    return str((lower, upper))


def main():
    vals = {}
    print("R   10^10 C(R)                 10^10 (C(2R)-C(R))")
    for n in range(1, 16):
        for r in (n, 2*n):
            if r not in vals:
                vals[r] = cube(r)
        a, b = vals[n]
        c, d = vals[2*n]
        assert a <= b and c <= d
        assert F(284, 1000) < c-b <= d-a < F(727, 1000)
        if n <= 7:
            assert c-b > F(312, 1000)
        print(f"{n:2d}  {enclosure(a, b):29s} {enclosure(c-b, d-a)}", flush=True)
    lo, hi = vals[2]
    # At n = 2 the only Dirichlet mode is j = 1. Its U column is (2, 0)
    # in Neumann order, and W vanishes.
    # The torus eigenvalues are 0, 4, 4, 8, including multiplicity.
    exact = sum(F(3, w+2) + F(3, w+4) + F(4, (w+2)**2)
                for w in (0, 4, 4, 8)) / 8
    assert exact == F(5231, 7200)
    assert lo <= exact <= hi


if __name__ == "__main__":
    main()
