"""Third check of Theorem 7 (Table 3), written from Section 8 of the article, formulas (14) to (21), and not from the other programs.

    python3 independent_table3.py | diff - independent_table3.output.txt      all seven pairs; no output means: equal to the archived output
    python3 independent_table3.py ALPHA PHI J [-v]                            one pair, with J intervals

Written by a large language model that refereed the article without seeing how the other programs work. Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from independent_intervals import *
a, b = Fr(3, 4), Fr(3, 2)
def F(v, z): return (pw(1 + Iv.of(z), v) + pw(1 - Iv.of(z), v)) / 2
def root(D, s, t, what, dig=9):
    """[D]_{s,t}: decimal x in (0,1) with D < d_{s,t}(x): float proposal, rigorous test"""
    D = Iv.of(D); Df = float(Fr(D.hi, ONE)); s0, t0 = float(s), float(t)
    f = lambda x: math.log1p(x**s0) / s0 - math.log1p(x**t0) / t0
    if Df >= f(1.0): raise ArithmeticError('no x<1 for ' + what)
    lo, hi = 0., 1.
    for _ in range(70):
        m = (lo + hi) / 2
        if f(m) > Df: hi = m
        else: lo = m
    n = math.ceil(hi * 10**dig) + 1
    x = Fr(n, 10**dig); assert 0 < x < 1; lt(D, d(s, t, Iv.of(x)), what); return Iv.of(x)
def lemmaD(r, t, L, D, C, G, what):               # formula (16)
    lt(0, D, 'D>0 ' + what); lt(G, L, 'G<L ' + what)
    if C.lo < 0: raise ArithmeticError('C<0 ' + what)
    return root(D + imax(log(1 + C * pw(L, -Fr(r) / t)) / r, -(log(1 - G / L)) / t), r, t, what)
def piece(al, ph, p0, p):
    A = exp(al / 4); q = ph * A
    ha = A - pw(1 - p, a); h0 = pw(1 + p0, a) - A; h0 = Iv(max(0, h0.lo), max(0, h0.hi)); h0 = Iv(h0.lo, h0.lo)
    x0 = root(log(A * A - h0 * h0) / a - log(1 - p * p), a, 1, 'x0'); xs = [x0]
    cB = {}
    def B(w):
        if w not in cB:
            m = d(1, w, x0) / d(a, 1, x0); l = 1 + w * m / a; k = w * (1 + m) / l; lt(1, k, 'k>1'); cB[w] = pw(A, 1 - l) * pw(F(k, p0), l)
        return cB[w]
    def h(w): return p if w == 1 else pw(1 + p, w) - B(w)
    def H(w, i, j):                                  # script H of (19)
        assert i >= 1 and j >= 1 and w >= 1
        z = h(w)
        if z.lo < 0: raise ArithmeticError('h_w<0')
        if i < 2 and j < 2: return K(i * j, z)
        kp = K(w, p); return K(Fr(i * j) / 2, z * z + kp * kp)
    # step 1
    U1 = pw(A, b) * F(b, ph); lt(K(b, q), U1, 'K_b(q)<U1'); U2 = pw(U1, b) * F(b, K(b, q) / U1)
    L = B(b); D = log(U1) / a - log(L); x = lemmaD(a, 1, L, D, K(b, ha), K(b, p), '(b,1)'); xs.append(x)
    mu = d(1, b, x) / d(a, 1, x); L = pw(L * exp(-(mu * D)), b); D = log(U2) / a - log(L)
    x = lemmaD(a, 1, L, D, K(b * b, ha), K(b * b, p), '(b,b)'); xs.append(x)
    r, t = a, Fr(1)
    for (c, u, s) in ((b, Fr(2), Fr(1)), (Fr(2), Fr(5, 2), Fr(5, 4)), (Fr(5, 2), Fr(3), b), (Fr(3), Fr(7, 2), Fr(7, 4)), (Fr(7, 2), Fr(4), Fr(2))):
        hh = u / c
        for v in (c, u):                              # section (c,v) -> (u,v)
            assert v >= 1 and s >= 1 and c < u and r <= s < c and t < u and all((4 * z).denominator == 1 for z in (c, u, s, v, r, t))
            mu = d(t, u, x) / d(r, t, x); M = d(s, u, x)
            if s == t: M = imin(M, mu * D)
            if s == r: M = imin(M, (1 + mu) * D)
            Lp = pw(L * exp(-(t * mu * D)), u / t)
            E = H(c, s, v); U = exp(s * M) * pw(Lp, s / u); lt(E, U, 'E<U')
            D = hh * M + log(F(hh, E / U)) / s; L = Lp
            x = lemmaD(s, c, L, D, H(s, u, v), H(c, u, v), f'({u},{v})'); xs.append(x); r, t = s, c
    assert (r, t) == (2, Fr(7, 2))
    rs = x * x; ell = pw(L, Fr(4, 7)) / (1 + rs)
    h4, h2 = h(Fr(4)), h(Fr(2))
    g1 = h4 * h4 + K(4, p) * K(4, p); g2 = g1 * g1 + K(8, p) * K(8, p); G = g2 * g2 + K(8, h2) * K(8, h2); C = H(Fr(2), Fr(4), Fr(4))
    lt(G + C, ell, 'G+C<l'); return rs + 3 * (G + C) / ell, xs
GRID = (4, 5, 6, 7, 8, 9, 12, 16, 24, 36)
def squares(r):
    """step 4 with (21); r rational"""
    out = []
    for i, j in zip(GRID, GRID[1:]):
        h = Fr(j, i); best = None
        for k in range(2 * i + 1, 4 * i):
            s = Fr(k, 2 * i)
            if s > h: break
            ri = Iv.of(r)
            try:
                lt(1, -log(ri)); lt(pw(ri, 2 - s), (s - 1) / (1 + pw(ri, s)))
                x = root(h * d(s, 2 * h, ri), s, 2, 'x'); y = root(h * d(s, 2 * h, x), s, 2, 'y'); lt(Fr(i, 12), -log(y)); z = pw(y, h)
            except ArithmeticError: continue
            z = Fr(math.floor(float(Fr(z.hi, ONE)) * 10**9) + 2, 10**9); lt(pw(y, h), z)
            if best is None or z < best[0]: best = (z, k, x.f(), y.f())
        if best is None: raise ArithmeticError(f'step 4 fails at N={i}n')
        out.append((i, j) + best[1:] + (float(best[0]),)); r = best[0]
    assert r < Fr('0.00519'); return out
TABLE3 = [('0.040', '0.080', 4), ('0.036', '0.100', 4), ('0.034', '0.110', 16), ('0.031', '0.120', 16), ('0.0297', '0.125', 16), ('0.028', '0.130', 16), ('0.026', '0.135', 16)]
def run(al, ph, J, verbose=False):
    AL, PH = Iv.of(al), Iv.of(ph); Q = K(Fr(4, 3), PH * exp(AL / 4)); lt(Q, 1, 'Q<1')
    worst = Fr(0); out = []
    for j in range(J):
        R, xs = piece(AL, PH, Q * j / J, Q * (j + 1) / J); worst = max(worst, Fr(R.hi, ONE))
        if verbose or j == J - 1:
            q = R.hi * 10**9 // ONE + 1
            bound = f"{q // 10**9}.{q % 10**9:09d}"
            out.append(f'  piece {j+1}/{J}: R_Z < {bound}  x: ' + ' '.join(f'{z.f():.9f}' for z in xs))
    w = Fr(math.floor(float(worst) * 10**9) + 2, 10**9); assert w > worst
    S = squares(w)
    out.append(f'alpha {al} phi {ph} J {J}: PROVED, R_Z < {float(w):.9f}; step 4 rows (N/n, next, 2sN/n, x, y, next r):')
    return '\n'.join(out + [f'    {z}' for z in S])
if __name__ == '__main__':
    a_ = [x for x in sys.argv[1:] if x != '-v']
    if a_: print(run(a_[0], a_[1], int(a_[2]), '-v' in sys.argv))
    else:
        from concurrent.futures import ProcessPoolExecutor
        print(selftest())
        with ProcessPoolExecutor(max_workers=4) as ex:
            for r in ex.map(run, *zip(*TABLE3)): print(r, flush=True)
