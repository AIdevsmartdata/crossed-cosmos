#!/usr/bin/env python3
"""larger_constants.py: interval-arithmetic part of the proof of Section 8 (Theorem 7, larger constants).

    python3 larger_constants.py --full | diff - larger_constants.output.txt      no output means: equal to the archived output

Usage:  python3 larger_constants.py [alpha phi J] [--full]
Without arguments all pairs of Table 3 are checked. With --full every number x is printed.

Unit of length 2n, a = 3/4, b = 3/2. All quantities are mpmath intervals (40 digits, outward rounding).
Every decimal x that replaces a number [D]_{s,t} of the text is found by bisection in floating point.
It is accepted only if the interval comparison D < d_{s,t}(x) holds. The program stops at the first
comparison that is not certain. Needs Python 3 and mpmath only. All pairs with --full: about five minutes.

The program checks numbers. That these are the inequalities of the article has to be verified by reading.
Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import math
import sys
from mpmath import iv

iv.dps = 40
I = iv.mpf
log, exp = iv.log, iv.exp
PAIRS = [("0.040", "0.080", 4), ("0.036", "0.100", 4), ("0.034", "0.110", 16), ("0.031", "0.120", 16),
         ("0.0297", "0.125", 16), ("0.028", "0.130", 16), ("0.026", "0.135", 16)]
MOVES = [("1.5", "2", "1"), ("2", "2.5", "1.25"), ("2.5", "3", "1.5"), ("3", "3.5", "1.75"), ("3.5", "4", "2")]
GRID = (4, 5, 6, 7, 8, 9, 12, 16, 24, 36)


class Fails(Exception):
    pass


def less(u, v, what):
    """Certain strict inequality u < v between intervals."""
    if (u < v) is not True:
        raise Fails(what)


def top(u):
    return I(u.b)


def larger(u, v):
    u, v = top(u), top(v)
    return u if (u >= v) is True else v


def smaller(u, v):
    """Both arguments are valid upper bounds; return one of them."""
    u, v = top(u), top(v)
    return u if (u <= v) is True else v


def d(s, t, x):
    return log(1 + x**s)/s - log(1 + x**t)/t


def K(v, c):
    return (2*c)**v/2


def F(h, z):
    return ((1 + z)**h + (1 - z)**h)/2


def radius(s, t, D, what, digits=9):
    """[D]_{s,t}: a decimal x < 1 with D < d_{s,t}(x)."""
    D = top(D)
    s0, t0, target = float(s.mid), float(t.mid), float(D.mid)
    f = lambda x: math.log1p(x**s0)/s0 - math.log1p(x**t0)/t0
    if target >= f(1.0):
        raise Fails(what)
    lo, hi = 0.0, 1.0
    for _ in range(60):
        mid = (lo + hi)/2
        lo, hi = (lo, mid) if f(mid) > target else (mid, hi)
    for j in range(8):
        x = I(f"{math.ceil(hi*10**digits) + 1 + j}e-{digits}")
        if (x < 1) is True and (D < d(s, t, x)) is True:
            return x
    raise Fails(what)


def show(x):
    return f"{float(x.mid):.9f}"


def up(v, digits):
    """Decimal upper bound of an interval, for printing."""
    q = math.floor(float(v.b)*10**digits) + 1
    assert (v < I(f"{q}e-{digits}")) is True
    return f"{q/10**digits:.{digits}f}"


def piece(al, ph, p0, p, out):
    """Bound of R_Z(2;4,4) when H(1;1,1) lies in [p0,p]. Steps 0 to 3."""
    a, b, one = I(3)/4, I(3)/2, I(1)
    A = exp(al/4)
    q = ph*A
    # step 0
    ha = A - (1 - p)**a
    low = (1 + p0)**a - A
    ha0 = I(low.a) if (low > 0) is True else I(0)
    x0 = radius(a, one, log(A**2 - ha0**2)/a - log(1 - p**2), "x0")
    out.append(("x0", x0))

    def B(w):
        m = d(one, w, x0)/d(a, one, x0)
        l = 1 + w*m/a
        k = w*(1 + m)/l
        less(one, k, "k > 1")
        return A**(1 - l)*F(k, p0)**l

    def h_(w):
        return p if (w == 1) is True else (1 + p)**w - B(w)

    def flux(w, i, j):
        if (i >= 2) is True or (j >= 2) is True:
            return K(i*j/2, h_(w)**2 + K(w, p)**2)
        return K(i*j, h_(w))

    def new_radius(r, t, L, D, C, G, what):            # formula (16)
        less(I(0), D, "D > 0 " + what)
        less(G, L, "G < L " + what)
        x = radius(r, t, D + larger(log(1 + C/L**(r/t))/r, -log(1 - G/L)/t), "radius " + what)
        out.append((what, x))
        return x

    # step 1
    U1 = A**b*F(b, ph)
    less(K(b, q), U1, "K_b(q) < U1")
    U2 = U1**b*F(b, K(b, q)/U1)
    L = B(b)
    D = log(U1)/a - log(L)
    x = new_radius(a, one, L, D, K(b, ha), K(b, p), "(3/2,1)")
    L = (L*exp(-d(one, b, x)/d(a, one, x)*D))**b
    D = log(U2)/a - log(L)
    x = new_radius(a, one, L, D, K(b*b, ha), K(b*b, p), "(3/2,3/2)")
    r, t = a, one
    # step 2
    for c, u, s in MOVES:
        cn, un = c, u
        c, u, s = I(c), I(u), I(s)
        h = u/c
        for v, vn in ((c, cn), (u, un)):
            if not ((r <= s) is True and (s < c) is True and (t < u) is True):
                raise Fails("order of the times")
            mu = d(t, u, x)/d(r, t, x)
            M = d(s, u, x)
            if (s == t) is True:
                M = smaller(M, mu*D)
            if (s == r) is True:
                M = smaller(M, (1 + mu)*D)
            L = (L*exp(-t*mu*D))**(u/t)
            E = flux(c, s, v)
            U = exp(s*M)*L**(s/u)
            less(E, U, "E < U")
            D = h*M + log(F(h, E/U))/s
            x = new_radius(s, c, L, D, flux(s, u, v), flux(c, u, v), f"({un},{vn})")
            r, t = s, c
    # step 3
    rs = x**2
    ell = L**(2/t)/(1 + rs)
    g1 = h_(I(4))**2 + K(4, p)**2
    g2 = g1**2 + K(8, p)**2
    G = g2**2 + K(8, h_(I(2)))**2
    C = flux(I(2), I(4), I(4))
    less(G + C, ell, "G + C < l")
    return rs + 3*(G + C)/ell


def larger_squares(R, grid=GRID):
    """Step 4. Condition (21) is required on every row. Returns the rows (N/n, next N/n, 2sN/n, x, y, next r)."""
    r, rows = top(R), []
    for i, j in zip(grid, grid[1:]):
        h, best = I(j)/i, None
        for k in range(2*i + 1, min(2*j, 4*i - 1) + 1):
            s = I(k)/(2*i)
            if not ((log(r) < -1) is True and ((s - 1)/(1 + r**s) > r**(2 - s)) is True):     # (21)
                continue
            try:
                x = radius(s, I(2), h*d(s, 2*h, r), "x")
                y = radius(s, I(2), h*d(s, 2*h, x), "y")
            except Fails:
                continue
            if (-log(y) > I(i)/12) is True and (best is None or (top(y**h) < best[-1]) is True):
                best = (i, j, k, x, y, top(y**h))
        if best is None:
            raise Fails(f"step 4 at N = {i}n")
        rows.append(best)
        r = best[-1]
    less(r, I("0.00519"), "last row")
    return rows


def check(al, ph, J, full=False):
    al, ph = I(al), I(ph)
    Q = K(I(4)/3, ph*exp(al/4))
    less(Q, I(1), "Q < 1")
    worst = None
    for j in range(J):
        out = []
        v = top(piece(al, ph, Q*j/J, Q*(j + 1)/J, out))
        worst = v if worst is None else larger(worst, v)
        if full:
            print(f"  interval {j + 1}/{J}: " + ", ".join(f"{n} {show(x)}" for n, x in out) + f"; R_Z < {up(v, 7)}")
    rows = larger_squares(worst)
    if full:
        for i, j, k, x, y, r in rows:
            print(f"  N = {i}n to {j}n: sN = {k}n/2, x = {show(x)}, y = {show(y)}, next r < {up(r, 8)}")
    return worst


if __name__ == "__main__":
    args = [z for z in sys.argv[1:] if z != "--full"]
    ok = True
    for al, ph, J in ([(args[0], args[1], int(args[2]))] if args else PAIRS):
        try:
            w = check(al, ph, J, "--full" in sys.argv)
            print(f"alpha <= {al}, phi <= {ph}: proved with {J} intervals, R_Z < {up(w, 7)} at time 4n on the square of side 8n", flush=True)
        except Fails as e:
            ok = False
            print(f"alpha <= {al}, phi <= {ph}: NOT proved with {J} intervals, stops at: {e}", flush=True)
    sys.exit(0 if ok else 1)
