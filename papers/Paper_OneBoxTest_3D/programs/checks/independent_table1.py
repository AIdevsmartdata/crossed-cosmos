"""Third check of Table 1, written from Sections 4 and 6 of the article and not from the other programs. The displayed x_i, r_i, r, x, y are exact inputs.
Every comparison is certified, and the program stops with an error if one of them fails.

    python3 independent_table1.py | diff - independent_table1.output.txt      no output means: equal to the archived output

Written by a large language model that refereed the article without seeing how the other programs work. Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from independent_intervals import *
print(selftest())
a = Fr(3, 4)
T1 = [('0.0258', '0.100', (5314, 15463, 61640, 94591, 151581, 80700, 113355), '0.0550425'),
      ('0.024', '0.105', (5043, 15895, 61377, 94389, 151220, 80427, 112935), '0.0548949'),
      ('0.023', '0.107', (4872, 15948, 60466, 92988, 148654, 78265, 109602), '0.0528191'),
      ('0.01980263', '0.115', (4418, 16738, 59951, 92731, 148220, 78086, 109340), '0.0530794')]
def m_(x, w): return d(1, w, x) / d(a, 1, x)
MOV = [(3, Fr(1), Fr(3, 2), Fr(5, 4), 2), (4, Fr(1), Fr(3, 2), Fr(5, 4), 3), (5, Fr(3, 2), Fr(4, 3), Fr(4, 3), 3), (6, Fr(3, 2), Fr(4, 3), Fr(4, 3), 4)]
def moves(B, x2, rr, flux, Dcal, k):
    """steps 3,4; flux(v, w) = upper bound of a one-bit flux of the elementary box at time w after lengthening by the factor v; k only for Section 6"""
    out = []
    L = {}
    r3, r4, r5, r6 = rr
    L[3] = pw(B / (1 + x2), 3); L[4] = pw(L[3] / (1 + r3 * r3), Fr(3, 2)); L[5] = pw(L[4] / (1 + r4 * r4), 2); L[6] = pw(L[5] / (1 + r5 * r5), Fr(4, 3))
    inc = {3: x2, 4: r3, 5: pw(r4, Fr(3, 2)), 6: r5}
    new = {3: r3, 4: r4, 5: r5, 6: r6}
    for (i, c, h, s, v) in MOV:
        U = exp(s * d(s, 2 * h, inc[i])) * pw(L[i], s / (2 * h))
        E = flux(c * s * v, 2 * c)
        Anew = pw(U * U + E * E / k, h / 2)
        J = 2 * c * h * v
        D = Dcal(s, 2, Anew, flux(J, c * s), L[i], flux(J, 2 * c))
        out.append(lt(D, d(s, 2, new[i]), f'r_{i}'))
    if x2.lo == Iv.of(Fr(61640, 1000000)).lo:
        print("     Steps 3-4, L3 to L6:", *L.values())
    return L[6], out
def row(al, ph, xs, RZ):
    x0, x1, x2, r3, r4, r5, r6 = [Iv.of(Fr(t, 10**6)) for t in xs]
    al, ph = Iv.of(al), Iv.of(ph)
    A = exp(al / 4); q = ph * A; Q = K(Fr(4, 3), q); lt(Q, 1, 'Q<1')
    ha = A - pw(1 - Q, a)
    mar = [lt(2 * al / 3 - log(1 - Q * Q), d(a, 1, x0), 'x0')]
    Bw = {w: exp(-(w * m_(x0, w) * al / 3)) for w in (Fr(5, 4), 2, 3, 4)}
    hw = {w: pw(1 + Q, w) - Bw[w] for w in Bw}
    def Dcal(s, b, Aa, C, Bb, G):
        lt(G, Bb, 'G<B'); return imax(log(Aa + C) / s - log(Bb) / b, log(Aa) / s - log(Bb - G) / b)
    A1 = A * A + q * q
    mar.append(lt(Dcal(a, 1, A1, K(2, ha), Bw[2], K(2, Q)), d(a, 1, x1), 'x1'))
    B = Bw[2] * Bw[2] * exp(-(2 * m_(x1, 2) * (log(A1) / a - log(Bw[2]))))
    k2q = K(2, q); A2 = A1 * A1 + k2q * k2q
    mar.append(lt(Dcal(a, 1, A2, K(4, ha), B, K(4, Q)), d(a, 1, x2), 'x2'))
    L6, mm = moves(B, x2, (r3, r4, r5, r6), lambda v, w: K(v, hw[w]), Dcal, 1); mar += mm
    rs = pw(r6, Fr(4, 3)); ell = pw(L6, Fr(2, 3)) / (1 + rs)
    g1 = hw[4] * hw[4] + K(4, Q) * K(4, Q); g2 = g1 * g1 + K(8, Q) * K(8, Q); G = g2 * g2 + K(8, hw[2]) * K(8, hw[2]); C = K(16, hw[2])
    lt(G + C, ell, 'G+C<l')
    R = rs + 3 * (G + C) / ell
    lt(R, RZ, 'R_Z column'); lt(R, '0.056', '0.056')
    if xs == T1[0][2]:
        print("     Step 0, A, q, Q, h_a:", A, q, Q, ha)
        print("     Step 0, B_w:", *Bw.values())
        print("     Step 0, h_w:", *hw.values())
        print("     Steps 1-2, A1, A2, B:", A1, A2, B)
        print("     Step 5, ell, G, C:", ell, G, C)
    # Hoelder condition of Lemma 3 is a theorem (bound on mu), verified here as a control
    for w in Bw: lt(m_(x0, w), (1 - 1 / Fr(w)) / (1 / a - 1), 'mu bound')
    return R, mar, dict(Q=Q.f(), ha=ha.f(), B2=Bw[2].f(), h2=hw[2].f(), h54=hw[Fr(5, 4)].f(), h3=hw[3].f(), h4=hw[4].f(), B=B.f(), L6=L6.f(), ell=ell.f(), G=G.f(), C=C.f(), rs=rs.f())
print('--- upper panel, first four rows (margins d(x)-D, all certified > 0)')
for t in T1:
    R, mar, info = row(*t)
    print(t[0], t[1], 'R_Z in', R, 'column', t[3], 'OK; margins', ' '.join(f'{z:.2e}' for z in mar)); print('    ', ' '.join(f'{k}={v:.7g}' for k, v in info.items()))
# ------------------------------------------------------------------ Section 6 rows
T5 = [(3, 2, (11581, 18739, 59468, 90433, 143958, 74246, 103447), '0.0487622'), (4, 1, (12586, 16048, 40216, 60653, 92411, 37373, 49722), '0.0208723')]
def row6(N0, k, xs, RZ, k_in_moves):
    x0, x1, x2, r3, r4, r5, r6 = [Iv.of(Fr(t, 10**6)) for t in xs]
    Pv = lambda v, z: k * pw(Iv.of(z) / k, v)
    C = Fr(1, 10); al = log(1 + C / N0); A = exp(al / 4); q = A / 4; Q = Pv(Fr(4, 3), q); e = Q / N0; lt(e, '0.05', 'Q/N0')
    D0 = C / 3 + Fr(53, 100) * Q * Q / (N0 * k)
    mar = [lt(D0, d(a, 1, x0), 'x0')]
    h = pw(1 + e, a) * exp(a * D0) - 1 + Fr(1, 10) * e * e
    Bw = lambda w: exp(-(w * m_(x0, w) * al / 3))
    Hw = {w: N0 * (pw(1 + e, w) - 1) + w * m_(x0, w) * C / 3 for w in (Fr(5, 4), 2, 3, 4)}
    def Dst(s, b, Aa, CC, Bb, G):
        lt(G, Bb, 'G<B'); return log(Aa + CC) / s - log(Bb - G) / b
    q1 = Pv(1, q) / N0; A1 = A * A + q1 * q1 / k; t1 = h * (h + q1); B2 = Bw(2)
    mar.append(lt(Dst(a, 1, A1, t1, B2, Pv(2, Q) / N0), d(a, 1, x1), 'x1'))
    q2 = Pv(2, q) / N0; A2 = A1 * A1 + q2 * q2 / k; t2 = t1 * (t1 + q2)
    B = B2 * B2 * exp(-(2 * m_(x1, 2) * (log(A1) / a - log(B2))))
    mar.append(lt(Dst(a, 1, A2, t2, B, Pv(4, Q) / N0), d(a, 1, x2), 'x2'))
    L6, mm = moves(B, x2, (r3, r4, r5, r6), lambda v, w: Pv(v, Hw[w]) / N0, Dst, k if k_in_moves else 1); mar += mm
    rs = pw(r6, Fr(4, 3)); ell = pw(L6, Fr(2, 3)) / (1 + rs)
    b = Hw[4] * (Hw[4] + Pv(4, Q)); rest = (N0 + 1) * Pv(4, b / N0); lt(rest, ell, 'rest<l')
    R = rs + rest / ell; lt(R, RZ, 'R_Z column'); lt(R, '0.056', '0.056')
    return R, mar
print('--- upper panel, rows of Section 6')
for (N0, k, xs, RZ) in T5:
    for kk in ((True, False) if k != 1 else (True,)):
        R, mar = row6(N0, k, xs, RZ, kk); print(f'N0={N0} k={k} with E^2/k in the four moves: {kk}: R_Z in', R, 'column', RZ, 'OK; margins', ' '.join(f'{z:.2e}' for z in mar))
# Taylor constants of step 0 of Section 6 on |delta| <= 1/20
t = Fr(1, 20)
print('Taylor constants: log', float(Fr(1, 2) + t / 3 + t * t / 4 / (1 - t)), '<= 0.53 ; power', (Fr(3, 32) * pw(1 - t, Fr(-5, 4))).f(), '<= 0.1', lt(Fr(3, 32) * pw(1 - t, Fr(-5, 4)), '0.1', 'power'))
# ------------------------------------------------------------------ lower panel
print('--- lower panel')
LP = [(4, Fr(5, 4), Fr(3, 2), '0.056', '0.08490', '0.13472', '0.04945'), (6, Fr(5, 4), Fr(3, 2), '0.04945', '0.07423', '0.11577', '0.03940'),
      (9, Fr(3, 2), Fr(2), '0.03940', '0.07313', '0.14813', '0.02195'), (18, Fr(3, 2), Fr(2), '0.02195', '0.03884', '0.07198', '0.00519'),
      (36, Fr(3, 2), Fr(2), '0.00519', '0.00865', '0.01464', '0.00021433')]
nxt = 4
for j, (N, s, h, r, x, y, yh) in enumerate(LP):
    last = j == 4
    Fb = (lambda t: h / s * pw(t, s)) if last else (lambda t: h / s * log(1 + pw(t, s)))
    m1 = lt(Fb(r), d(s, 2, x), 'x'); m2 = lt(Fb(x), d(s, 2, y), 'y'); m3 = lt(pw(y, h), yh, 'y^h'); m4 = lt(Fr(N, 12), -log(y), 'gap')
    assert N == nxt and s <= h and 1 < s < 2; nxt = N * h
    if j + 1 < len(LP): assert Fr(LP[j + 1][3]) >= Fr(yh)
    print(N, 's', s, 'h', h, f'margins {m1:.2e} {m2:.2e} {m3:.2e}; -log y - N/12n = {m4:.4f}; interval M/n in [{2*N},{2*N*h}]')
yy = Fr('0.01464') ** 2 / Fr('0.00519'); print('y^2/r =', float(yy), '< 0.042', yy < Fr(42, 1000), '; -log 0.042 - 3 =', lt(3, -log('0.042'), 'log 0.042'))
print('log 1.026 < 0.0258 margin', lt(log('1.026'), '0.0258'), '; log 1.02 < 0.01980263 margin', lt(log('1.02'), '0.01980263'))
