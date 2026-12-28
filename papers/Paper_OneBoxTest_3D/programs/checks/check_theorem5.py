"""Numerical check of the constants in the proof of Theorem 5 (twist group of order N >= 3), in interval arithmetic, written from the proof.
Needs only mpmath and check_theorem1.py in the same folder.

    python3 check_theorem5.py | diff - check_theorem5.output.txt      no output means: equal to the archived output

u_i = sum of the coefficients with one non-trivial component, at the place i; H = u_0; N u <= q, etc.
k = 2 for N = 3 (two conjugate characters of equal weight), k = 1 for N >= 4 (N0 = 4).
W(2L) <= W^2 + u^2/k ; u_j(vL) <= P_v(N u_j)/N, P_v(z) = k (z/k)^v ; u_j(2L) <= u_j (u_j + u_i) ; |X_nu - W| <= H.
The remarks in check_theorem1.py on what is checked apply here too.

Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import importlib.util, os
from fractions import Fraction as Fr
sp = importlib.util.spec_from_file_location('c', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'check_theorem1.py')); M = importlib.util.module_from_spec(sp); sp.loader.exec_module(M)
iv, mp, mpf, J, haut, bas, sur, d, niveau = M.iv, M.mp, M.mpf, M.J, M.haut, M.bas, M.sur, M.d, M.niveau
a = Fr(3, 4)
def defaut2(s, b, Ws, Hs, Wb, Hb):                 # X_nu - W can have either sign
    sur(Hb, Wb, 'H < W'); return haut(iv.log(Ws + Hs) / J(s) - iv.log(Wb - Hb) / J(b))
def chaineN(N0, k, C, F):
    P = lambda v, z: k * (z / k) ** J(v)
    al = iv.log(1 + J(C) / N0); A = haut(iv.exp(al / 4)); q = haut(A * J(F)); Q = haut(P(Fr(4, 3), q))     # hypotheses: W(a)^4 <= (1 + C/N), N u_1(a) <= F W(a)
    e = haut(Q / N0); sur(e, J('0.05'), 'small')
    # Taylor constants: -log(1+x) <= -x + 0.53 x^2 and (1+x)^(3/4) >= 1 + 3x/4 - 0.1 x^2 for |x| <= 0.05 (Lagrange remainder)
    t = J('0.05'); sur(J(Fr(1, 2)) / (1 - t) ** 2, J('0.5541'), 'crude log remainder')
    #   finer: -log(1+x) + x = x^2/2 - x^3/3 + ..., <= x^2 (1/2 + t/3 + t^2/4/(1-t))
    sur(J(Fr(1, 2)) + t / 3 + t ** 2 / 4 / (1 - t), J('0.53'), 'log remainder')
    sur(J(Fr(3, 32)) * (1 - t) ** J(Fr(-5, 4)), J('0.1'), 'power remainder')
    D0 = haut(J(C) / 3 + J('0.53') * Q * Q / (N0 * k)); x0 = niveau(a, 1, D0)
    h = haut((1 + e) ** J(a) * iv.exp(J(a) * D0) - 1 + J('0.1') * e * e)
    m = lambda x, w: M.facteur(x, w)                # also verifies the condition of Lemma 3
    Bw = lambda w: bas(iv.exp(-J(w) * m(x0, w) * al / 3))
    Hw = lambda w: haut(N0 * ((1 + e) ** J(w) - 1) + J(w) * m(x0, w) * J(C) / 3)                            # upper bound of N H(w; 1,1)
    # (2,1)
    q1 = haut(q / N0); A1 = haut(A * A + q1 ** 2 / k); t1 = haut(h * (h + q1))
    x1 = niveau(a, 1, defaut2(a, 1, A1, t1, Bw(2), P(2, Q) / N0))
    B = bas(Bw(2) ** 2 * iv.exp(-2 * m(x1, 2) * (4 * iv.log(A1) / 3 - iv.log(Bw(2)))))
    # (2,2)
    q2 = haut(P(2, q) / N0); A2 = haut(A1 * A1 + q2 ** 2 / k); t2 = haut(t1 * (t1 + q2))
    x = niveau(a, 1, defaut2(a, 1, A2, t2, B, P(4, Q) / N0))
    s1, s2, T, w, T0 = Fr(2), Fr(2), Fr(1), B, Fr(1)
    for (c0, c1, s, tt) in [(2, 3, Fr(5, 4), 2), (2, 3, Fr(5, 4), 2), (3, 4, 2, 3), (3, 4, 2, 3)]:
        c0, c1, s, tt = map(Fr, (c0, c1, s, tt)); un = s1 == c0 and s1 <= s2; autre = s2 if un else s1; assert (s1 if un else s2) == c0 and T0 <= s < tt == c0
        l = bas((w / (1 + x ** J(T))) ** J(c1 / T)); v = c1 / c0
        E = haut(P(s * autre, Hw(c0)) / N0); U = iv.exp(J(s) * d(s, c1, x)) * l ** J(s / c1); Wn = haut((U * U + E * E / k) ** J(v / 2)); aire = c1 * autre
        x = niveau(s, tt, defaut2(s, tt, Wn, P(aire, Hw(s)) / N0, l, P(aire, Hw(tt)) / N0))
        if un: s1 = c1
        else: s2 = c1
        T, w, T0 = tt, l, s
    assert (s1, s2) == (4, 4)
    queue = haut(x ** 2); top = bas(w ** J(Fr(2) / T) / (1 + queue))
    H4 = Hw(4); b = haut(H4 * (H4 + P(4, Q))); reste = haut((N0 + 1) * P(4, b / N0)); sur(reste, top, 'X_1 dominates')
    R = haut(queue + reste / top); sur(R, J('0.056'), 'R_Z(2;4,4)'); return R
if __name__ == '__main__':
    f = lambda R: mp.nstr(mpf(R.b), 7)
    print('N = 3  (1 + 1/(10N), 1/(4N)): R_Z <', f(chaineN(3, 2, '0.1', '0.25')))
    print('N >= 4 (1 + 1/(10N), 1/(4N)): R_Z <', f(chaineN(4, 1, '0.1', '0.25')))
    for nom, N0, k, C, F in (('negative control N = 3, constants too large', 3, 2, '0.2', '0.35'), ('negative control N = 3 without the factor k = 2', 3, 1, '0.1', '0.25')):
        try: chaineN(N0, k, C, F)
        except SystemExit as e: print(nom, ': fails as expected' if 'too' in nom else ': fails as well (the chain as it stands needs k = 2)', '(' + str(e)[:60] + ')')
        else: raise SystemExit(nom + ': did not fail')
    print('OK')
