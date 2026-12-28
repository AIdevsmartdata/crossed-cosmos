"""Numerical check of the constants in the proof of Theorem 1 (group SU(2)), written from the proof. Needs only mpmath.

    python3 check_theorem1.py | diff - check_theorem1.output.txt      no output means: equal to the archived output

Part A: the comparison with two levels (Lemma 2) tried on random sequences, with a negative control. This is a test, not a proof.
        For two levels both sides are equal, so rounding gives deviations of either sign. The largest one is printed, and the program
        stops if it is larger than 10^-30, or if the negative control is never violated.
Part B: the chain of inequalities of the proof (steps 0 to 5), in interval arithmetic; every bound is rounded to the unfavourable side.
Part C: step 6, from the section 8n to all larger sections.
The program checks numbers. That these are the inequalities of the article has to be verified by reading. It relies on the interval
functions of mpmath. Lengths in units of 2n. X = W +- H, H = w_100 >= 0, e = flux along the side that is enlarged.

French names: haut, bas = upper and lower end of an interval; sur(a, b) stops unless a < b is certain; essais = trials; niveau = level x;
defaut = defect D; facteur = factor mu; chaine, chemin = chain, path of the sections; cible = target; cote, autre, aire = side, other side,
area; queue = tail; grandes_sections = large sections; etapes = steps; marge = margin; temoin = control; graine = seed.

Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import random
from fractions import Fraction as Fr
from mpmath import iv, mp, mpf
iv.dps = 50; mp.dps = 50
J = lambda s: iv.mpf(str(s)) if not isinstance(s, Fr) else iv.mpf(s.numerator) / s.denominator
haut = lambda x: iv.mpf(x.b)          # replaces an interval by its upper end (exact)
bas = lambda x: iv.mpf(x.a)
def sur(a, b, quoi):
    if not (a.b < b.a): raise SystemExit(f'FAILED {quoi}: {a} < {b}')
def lg1(x, s): return iv.log(1 + x ** J(s)) / J(s)
def d(s, b, x): return lg1(x, s) - lg1(x, b)

# ------------------------------------------------------------------------------------------------ A. lemmas
def essais(n=4000, graine=20261227):
    rnd = random.Random(graine); L = mp.log; pire = mpf('-inf'); temoin = 0; rap = 0
    def D(y, s, b): return L(sum(v ** s for v in y)) / s - L(sum(v ** b for v in y)) / b
    def dd(s, b, x): return L(1 + x ** s) / s - L(1 + x ** b) / b
    mp.dps = 60                                          # 30 digits are not enough: the cases of equality (two levels) are badly conditioned
    for _ in range(n):
        s = mpf(rnd.uniform(0.2, 2)); b = s * mpf(rnd.uniform(1.05, 3)); w = b * mpf(rnd.uniform(1.05, 4))
        k = rnd.randint(1, 7); c = mpf(rnd.choice([0.05, 0.3, 0.8]))
        y = [mpf(1)] + [c * mpf(rnd.random()) ** rnd.choice([1, 3]) for _ in range(k)]
        v = D(y, s, b)
        if not v < dd(s, b, mpf(1)): continue
        lo, hi = mpf(0), mpf(1)                         # z with D_{s,b}(f) = d_{s,b}(z)
        for _ in range(240):
            m = (lo + hi) / 2
            if dd(s, b, m) < v: lo = m
            else: hi = m
        z = hi
        assert sum(t ** s for t in y[1:]) <= z ** s * (1 + mpf(10) ** -30)                 # Lemma 2(a)
        e = D(y, b, w) - dd(b, w, z); pire = max(pire, e / dd(b, w, z))                     # Lemma 2(b)
        t = b * mpf(rnd.uniform(1, 2)); u = t * mpf(rnd.uniform(1.01, 3))
        assert D(y, t, u) <= dd(t, u, z) * (1 + mpf(10) ** -30)                             # later times
        x1, x2 = sorted((mpf(rnd.random()), mpf(rnd.random())))                             # the ratio increases
        r1, r2 = dd(b, w, x1) / dd(s, b, x1), dd(b, w, x2) / dd(s, b, x2)
        assert r1 <= r2 * (1 + mpf(10) ** -25); rap += 1
        if D(y, s / 2, s) > dd(s / 2, s, z): temoin += 1                                    # false towards shorter times
    mp.dps = 50
    if pire > mpf(10) ** -30: raise SystemExit(f'FAILED two-level lemma: relative deviation {mp.nstr(pire, 3)}')
    if not temoin: raise SystemExit('negative control of part A: did not fail')
    print(f'A. {rap} sequences: no violation of the two-level lemma found beyond rounding, largest relative deviation {mp.nstr(pire, 3)} (must be <= 0 up to rounding; equality for two levels); '
          f'negative control (shorter times, false statement) violated {temoin} times')

# ------------------------------------------------------------------------------------------------ B. the chain
def niveau(s, b, borne):
    """smallest x (to 10^-7) for which borne < d_{s,b}(x) is certified; then R(tau) <= x^tau for tau >= s."""
    lo, hi = 0, 10 ** 7
    while hi - lo > 1:
        m = (lo + hi) // 2
        if borne.b < d(s, b, J(Fr(m, 10 ** 7))).a: hi = m
        else: lo = m
    if hi == 10 ** 7: raise SystemExit('no x < 1')
    x = J(Fr(hi, 10 ** 7)); sur(borne, d(s, b, x), 'level'); return x
def defaut(s, b, Ws, Hs, Wb, Hb):
    """common upper bound of D_{s,b}(W+H) and D_{s,b}(W-H): W(s) <= Ws, 0 <= H(s) <= Hs, W(b) >= Wb, 0 <= H(b) <= Hb < Wb."""
    sur(Hb, Wb, 'H < W')
    u = iv.log(Ws + Hs) / J(s) - iv.log(Wb) / J(b); v = iv.log(Ws) / J(s) - iv.log(Wb - Hb) / J(b)
    return iv.mpf(max(u.b, v.b))
def K(v, c): return (2 * c) ** J(v) / 2
def facteur(x, w):
    m = d(1, w, x) / d(Fr(3, 4), 1, x)
    sur(m, (1 - 1 / J(w)) / J(Fr(1, 3)), 'condition of Lemma 3'); return haut(m)

def chaine(alpha, phi, chemin, cible):
    """chemin: list of (initial side, final side, short time, long time); axes 1 and 2 are enlarged in turn."""
    al, ph = J(alpha), J(phi)
    A = haut(iv.exp(al / 4)); q = haut(ph * A); Q = haut(K(Fr(4, 3), q))
    H34 = haut(A - (1 - Q) ** J(Fr(3, 4)))
    x0 = niveau(Fr(3, 4), 1, 2 * al / 3 - iv.log(1 - Q * Q))
    Wcube = lambda t: bas(iv.exp(-J(t) * facteur(x0, t) * al / 3))          # W(t;1,1) >=
    Hcube = lambda t: haut((1 + Q) ** J(t) - Wcube(t))                       # H(t;1,1) <=
    # section (2,1)
    W1 = haut(A * A + q * q)
    x1 = niveau(Fr(3, 4), 1, defaut(Fr(3, 4), 1, W1, 2 * H34 ** 2, Wcube(2), 2 * Q * Q))
    B = bas(Wcube(2) ** 2 * iv.exp(-2 * facteur(x1, 2) * (4 * iv.log(W1) / 3 - iv.log(Wcube(2)))))   # W(1;2,2) >=
    # section (2,2)
    W2 = haut(W1 * W1 + 4 * q ** 4)
    x = niveau(Fr(3, 4), 1, defaut(Fr(3, 4), 1, W2, K(4, H34), B, K(4, Q)))
    # invariant: on the section (a,b), W(T) >= wT and R_X(tau) <= x^tau for tau >= T0
    a, b, T, wT, T0 = Fr(2), Fr(2), Fr(1), B, Fr(1)
    for (c0, c1, s, t) in chemin:
        cote = 1 if (a == c0 and a <= b) else 2
        if cote == 1: assert a == c0
        else: assert b == c0
        autre = b if cote == 1 else a
        assert T0 <= s < t <= c1 and T0 <= T <= c1 and s < c1
        # W(c1; a,b) >= (mean of the p^T)^(c1/T), and by (S) this is W at the time c0 on the enlarged section: t must be the side c0
        l = bas((wT / (1 + x ** J(T))) ** J(c1 / T))
        assert t == c0                                                          # W(t=c0; c1, autre) = W(c1; c0, autre)
        v = c1 / c0; assert 1 <= v <= 2
        e = haut(K(s * autre, Hcube(c0)))                                       # flux along the enlarged side at (s; a,b)
        Ws = iv.exp(J(s) * d(s, c1, x)) * l ** J(s / c1)                         # W(s; a,b) as a function of l = W(c1; a,b)
        Wn = haut((Ws * Ws + e * e) ** J(v / 2))                                # W(s; enlarged section)
        aire = c1 * autre
        x = niveau(s, t, defaut(s, t, Wn, K(aire, Hcube(s)), l, K(aire, Hcube(t))))
        if cote == 1: a = c1
        else: b = c1
        T, wT, T0 = t, l, s
        assert T0 <= 2 or T0 <= T
    assert (a, b) == (4, 4) and T0 <= 2
    queue = haut(x ** 2)
    top = bas(wT ** J(Fr(2) / T) / (1 + queue))                                 # p_+^2 >= W(T)^(2/T) / (1 + R_X(2))
    H4 = Hcube(4); g = H4 ** 2 + K(4, Q) ** 2                                   # H(4;2,1)
    g = g ** 2 + K(8, Q) ** 2                                                   # H(4;2,2)
    g = haut(g ** 2 + K(8, Hcube(2)) ** 2); h = haut(K(16, Hcube(2)))           # H(4;2,4) = w_010(2;4,4), H(2;4,4)
    sur(g + h, top, 'largest eigenvalue in X+')
    R = haut(queue + 3 * (g + h) / top); sur(R, J(cible), 'R_Z(2) on (4,4)')
    return R

def grandes_sections(r0):
    """from N = 4n to all sections M >= 8n; h = factor of enlargement, s = short time."""
    N, r = Fr(4), J(r0); etapes = [(Fr(3, 2), Fr(5, 4)), (Fr(3, 2), Fr(5, 4)), (Fr(2), Fr(3, 2)), (Fr(2), Fr(3, 2)), (Fr(2), Fr(3, 2))]
    for i, (h, s) in enumerate(etapes):
        for L in (N * s, N * 2, N * h * 2, N):                                   # lengths used: even integers if 4 | n
            assert (4 * L).denominator == 1 and (4 * L).numerator % 2 == 0, L
        x = niveau(s, 2, J(h / s) * iv.log(1 + r ** J(s))); y = niveau(s, 2, J(h / s) * iv.log(1 + x ** J(s)))
        marge = -iv.log(y) - J(N / 12); assert marge.a > 0, N
        print(f'   N = {str(N):>3} n, sections from {str(2*N)} n to {str(2*N*h)} n: R <= {mp.nstr(mpf(r.b), 6)}, x = {mp.nstr(mpf(x.b), 6)}, y = {mp.nstr(mpf(y.b), 6)}, N log(l0/l1) - N/12n >= {mp.nstr(mpf(marge.a), 4)}')
        dernier = (N, r, x, y); N, r = N * h, haut(y ** J(h))
    # recursion for N >= 36 n: R <= eta r => y <= eta y0 (d_{3/2,2}(x)/x^{3/2} decreases), R' <= y^2
    N0, r, x, y = dernier; assert N0 == 36
    x = niveau(Fr(3, 2), 2, J(Fr(4, 3)) * r ** J(Fr(3, 2))); y = niveau(Fr(3, 2), 2, J(Fr(4, 3)) * x ** J(Fr(3, 2)))
    c = haut(y * y / r); m = iv.mpf(max(c.b, y.b)); sur(iv.mpf(3), -iv.log(m), 'recursion')
    print(f'   recursion from N = 36 n: sigma_0 = {mp.nstr(mpf((-iv.log(m)).a), 5)} >= 3, then sigma doubles with N')

if __name__ == '__main__':
    essais()
    P2 = [(2, 4, Fr(3, 2), 2), (2, 4, Fr(3, 2), 2)]
    P3 = [(2, 3, Fr(5, 4), 2), (2, 3, Fr(5, 4), 2), (3, 4, Fr(2), 3), (3, 4, Fr(2), 3)]
    conv = lambda P: [tuple(Fr(z) for z in e) for e in P]
    print('B. chain in intervals: upper bound of R_Z(2) on the section (4,4)')
    for nom, P, liste in (('2->4->4', P2, [('0.0235', '0.1'), ('0.024', '0.098'), ('0.01980263', '0.11')]),
                          ('2->3->4', P3, [('0.0258', '0.1'), ('0.024', '0.105'), ('0.023', '0.107'), ('0.01980263', '0.115')])):
        for al, ph in liste:
            print(f'   {nom} alpha <= {al:<11} phi <= {ph:<6}: R_Z < {mp.nstr(mpf(chaine(al, ph, conv(P), "0.056").b), 7)}')
    print('C. large sections'); grandes_sections('0.056')
    print('log 1.026 =', mp.nstr(mp.log(mpf('1.026')), 8), '<= 0.0258 ; log 1.02 =', mp.nstr(mp.log(mpf('1.02')), 8), '<= 0.01980263')
    print('OK')
