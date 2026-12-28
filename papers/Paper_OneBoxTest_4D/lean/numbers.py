"""Chooses the decimals in exact rational arithmetic and writes two files:   python3 -I numbers.py pairs > OneBox4/Pairs.lean   and   python3 -I numbers.py rounds > OneBox4/Rounds.lean
Each number is rounded in the safe direction, then every inequality of `Valid` (OneBox4/Chain.lean) is checked here. This program proves nothing: Lean checks every inequality again by norm_num.
Unit of length n/2. U48_34 is the flux of the plane with the sides 4, 8 on the box with the other sides 3, 4."""
from fractions import Fraction as F
import math, sys
def rd(v, d, s): k = 10**d; return F(math.ceil(F(v)*k) if s > 0 else math.floor(F(v)*k), k)
def up(v, s=4):  # round up to s significant digits
    v = F(v); e = math.floor(math.log10(float(v))); return rd(v, max(0, s-1-e), 1)
def root_up(v, n, d):  # smallest decimal r with r^n >= v
    r = rd(F(float(v)**(1/n)), d, 1); u = F(1, 10**d)
    while r**n < v: r += u
    while (r-u)**n >= v: r -= u
    return r
def root_dn(v, n, d): r = root_up(v, n, d); return r if r**n == v else r-F(1, 10**d)
def V(a, b, c): return 4*a+2*b+c
def S(a, b, c): return 4*a*a+2*b*b+c*c
def capmin(C, d=4):  # smallest decimal x < 1 with C (1+x^4)^3 <= (1+x^3)^4
    lo, hi = 0, 10**d
    if 8*C >= 16: return None
    while hi-lo > 1:
        m = (lo+hi)//2; x = F(m, 10**d)
        if C*(1+x**4)**3 <= (1+x**3)**4: hi = m
        else: lo = m
    return F(hi, 10**d)
def exponent(x, Qmax=20):
    best = None
    for Q in range(1, Qmax):
        for P in range(1, Q+1):
            if P*8+4*Q-3*P <= 8*Q and (1+x**4)**Q <= (1+x**3)**P:
                if best is None or F(P, Q) < F(*best): best = (P, Q)
                break
    return best
def longer(W3, W4, P, Q, d=5):
    n = 4*Q-3*P; R = rd(F(math.exp((Q*8*math.log(W4)-P*8*math.log(W3))/n)), d, 1)
    while W3**(P*8)*R**n > W4**(Q*8): R -= F(1, 10**d)
    return R
def chord(lo, hi, d=5):  # largest decimal a with a + 3/4 y <= y^(3/4) at both ends
    b = F(3, 4); a = rd(min(F(float(lo)**.75)-b*lo, F(float(hi)**.75)-b*hi), d, 1)
    while (a+b*lo)**4 > lo**3 or (a+b*hi)**4 > hi**3: a -= F(1, 10**d)
    return a
def eight(v, W4):  # eta, c, kappa
    eta = rd(V(*v)/W4, 4, 1); c = rd(F(1, 2)+eta/(1-eta), 4, 1); return eta, c, rd(1-c*(8*S(*v)/W4**2), 6, -1)
def chain(A, phi):
    b34 = F(3, 4); N = dict(A=A, φ=phi)
    W3 = N['W3444'] = root_up(A, 4, 5); q = N['U34_44'] = up(phi*W3, 5)
    Q = root_up(8*q**4, 3, 6)
    for i, (u, a0, w) in enumerate((("U44_44''", 'α₀', "U44_34''"), ("U44_44'", "α₀'", "U44_34'"), ('U44_44', 'α₁', 'U44_34'))):   # three passages
        if i: Q = min(Q, root_up(q**3*(q+7*t), 3, 6))
        N[u] = Q; a = N[a0] = chord(1-7*Q, 1+7*Q); t = N[w] = up(W3-(a+b34*(1-Q)))
    e, c, k = eight((Q, Q, Q), F(1)); x = capmin(A**8/k**3); N.update({'η₀': e, 'c₀': c, 'κ₀': k, 'x444': x}); P0 = exponent(x); N['P₀'], N['Q₀'] = P0; l48 = N['l4448'] = longer(W3, F(1), *P0)
    W48 = N['W3448'] = rd(W3**2+S(t, q, q), 5, 1); Wu = N['W4448'] = rd(1+7*Q*Q, 5, 1)
    A48 = N['U48_34'] = up(t*(t+V(t, q, q))); B38 = N['U38_44'] = up(q*(q+V(t, q, q))); E = N['U48_44'] = up(8*Q*Q); G = N['U44_48'] = up((1+Q)**2+12*Q*Q-l48)
    v = (E, E, G); lo, hi = l48-V(*v), Wu+V(*v); a = N['α₂'] = chord(lo, hi); l3 = N['l3448'] = rd(a+b34*l48, 5, -1)
    H = N['U44_38'] = up(W48-(a+b34*(l48-G))); g = N['U34_48'] = up((W3+q)**2+8*t*t+4*q*q-l3)
    x7 = capmin((W48+V(A48, A48, H))**4/lo**3); e, c, k = eight(v, l48); x8 = capmin(W48**32/(l48**8*k)**3) if k > 0 else None
    N['use'] = 7 if x8 is None or (x7 is not None and x7 <= x8) else 8; x = x7 if N['use'] == 7 else x8
    N.update({'η₁': e, 'c₁': c, 'κ₁': k} if N['use'] == 8 else {'η₁': F(0), 'c₁': F(0), 'κ₁': F(0)}); N['x844'] = x; P1 = exponent(x); N['P₁'], N['Q₁'] = P1; l88 = N['l4488'] = longer(W48, l48, *P1)
    vv = (A48, B38, g); W88 = N['W3488'] = rd(W48**2+S(*vv), 5, 1)
    a2 = N['U88_34'] = up(A48*(A48+V(*vv))); b2 = N['U38_48'] = up(g*(g+V(*vv))); d2 = N['U48_38'] = up(H*(H+V(*vv)))
    e2 = N['U88_44'] = up(E*(E+V(*v))); f2 = N['U48_48'] = up(G*(G+V(*v))); k2 = N['U44_88'] = up((Wu+G)**2+12*E*E-l88)
    x = N['x884'] = capmin((W88+V(a2, d2, d2))**4/(l88-V(e2, f2, f2))**3); P2 = exponent(x); N['P₂'], N['Q₂'] = P2; l8 = N['l4888'] = longer(W88, l88, *P2)
    W8 = N['W3888'] = rd(W88**2+S(a2, b2, b2), 5, 1); d3 = N['U88_38'] = up(d2*(d2+V(a2, b2, b2))); f3 = N['U88_48'] = up(f2*(f2+V(e2, f2, f2))); k3 = N['U48_88'] = up(k2*(k2+V(e2, f2, f2)))
    x = N['x888'] = capmin((W8+7*d3)**4/(l8-7*f3)**3); f4 = N['e4'] = up(k3+7*f3); f6 = N['e6'] = up(root_up(f4**3, 2, 12)); L4 = N['L4'] = rd((l8-7*f3)/(1+x**4), 5, -1); L6 = N['L6'] = root_dn(L4**3, 2, 5)
    N['r'] = root_up(x**6+7*f6/L6, 3, 4)
    return N
# ---- the rounds of OneBox4/Larger.lean
def cap(r, a, B, p, d=4):  # smallest decimal x with (1+r^p)^B (1+x^a)^p <= (1+x^p)^a
    C = (1+r**p)**B; lo, hi = 0, 10**d
    if C*2**p >= 2**a: return None
    while hi-lo > 1:
        m = (lo+hi)//2; x = F(m, 10**d)
        if C*(1+x**a)**p <= (1+x**p)**a: hi = m
        else: lo = m
    return F(hi, 10**d)
def step(r, a, B, p):
    out = [r]
    for _ in range(3): out.append(cap(out[-1], a, B, p))
    return out
def factors(rho, d=2):
    out = []; a = F(1)
    for _ in range(3):
        b = a if out else F(1)
        while (8*a**3+3*b**4*rho)*(b**3*rho**3+2) > 8*b**3: b += F(1, 10**d)
        out.append(b); a = b
    return out
def dec(x):  # exact decimal text
    x = F(x); s = ''
    if x.denominator == 1: return str(x.numerator)
    k = 0
    while (x*10**k).denominator != 1: k += 1
    t = str((x*10**k).numerator).rjust(k+1, '0'); return t[:-k]+'.'+t[-k:]
F1 = ['W3444', 'U34_44', "U44_44''", 'α₀', "U44_34''", "U44_44'", "α₀'", "U44_34'", 'U44_44', 'α₁', 'U44_34', 'η₀', 'c₀', 'κ₀', 'x444', 'P₀', 'Q₀', 'l4448']
F2 = ['W3448', 'W4448', 'U48_34', 'U38_44', 'U48_44', 'U44_48', 'α₂', 'l3448', 'U44_38', 'U34_48', 'η₁', 'c₁', 'κ₁', 'x844', 'P₁', 'Q₁', 'l4488']
F3 = ['W3488', 'U88_34', 'U38_48', 'U48_38', 'U88_44', 'U48_48', 'U44_88', 'x884', 'P₂', 'Q₂', 'l4888']
F4 = ['W3888', 'U88_38', 'U88_48', 'U48_88', 'x888', 'e4', 'e6', 'L4', 'L6', 'r']
HEAD = """/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
"""
def pair(name, A, phi, doc):
    N = chain(A, phi); o = []
    o.append('/-- `A = %s`, `φ = %s`. %s The cap of the section `8 4 4` comes from the formula (%d) of the text. -/' % (dec(A), phi, doc, N['use']))
    o.append('def %s : Numbers where\n  A := %s\n  φ := %s' % (name, dec(A), '%d / %d' % (phi.numerator, phi.denominator)))
    for L in (F1, F2, F3, F4): o.append('  '+'; '.join('%s := %s' % (f, N[f] if f[0] in 'PQ' else dec(N[f])) for f in L))
    o.append('\ntheorem %s_valid : Valid %s := by\n  constructor\n  case b13 => %s; norm_num [%s, %s]\n  case a11 => constructor <;> norm_num [%s]\n  case b15 => constructor <;> norm_num [%s]\n  case c10 => constructor <;> norm_num [%s]\n  all_goals norm_num [%s, Seven, Eight]\n'
             % (name, name, 'left' if N['use'] == 7 else 'right', name, 'Seven' if N['use'] == 7 else 'Eight', name, name, name, name))
    print(name, 'A =', dec(A), 'phi =', phi, 'r =', dec(N['r']), file=sys.stderr)
    return '\n'.join(o), N['r']
def rounds(name, r, k, doc, m, target):
    """k rounds 4 -> 6 -> 8 from the ratio r at the scale m (in units of n), then the uniform rounds: the gap is at least 1/(target n)"""
    s = F(r); txt = dec(s); T = []; calls = 'st'; M = 'm'
    for i in range(k):
        u, v = step(s, 4, 6, 3), step(step(s, 4, 6, 3)[-1], 6, 8, 4)
        T.append('theorem %s_%da : Step 4 6 3 (%s) %s := by constructor <;> norm_num' % (name, i+1, txt, ' '.join(dec(x) for x in u[1:])))
        T.append('theorem %s_%db : Step 6 8 4 %s := by constructor <;> norm_num' % (name, i+1, ' '.join(dec(x) for x in v)))
        txt = dec(v[-1])+' ^ 2'; s = v[-1]**2; M = '2 * (%s)' % M if i else '2 * m'
        calls = "(%s.next' h (by omega) %s_%da %s_%db)" % (calls, name, i+1, name, i+1)
    rho = rd(s, 3, 1); c = factors(rho); g = -math.log(float(c[2]**2*s))/float(m*2**k)
    print('%s: r = %s, after %d rounds s = %.5f at the scale %s n, factors %s, c^2 s = %.5f, gap >= %.4f / n (wanted 1/%s = %.4f)' % (name, r, k, float(s), m*2**k, [dec(x) for x in c], float(c[2]**2*s), g, target, 1/target), file=sys.stderr)
    assert g >= 1/target
    T.append('theorem %s_factors : Factors %s %s := by constructor <;> norm_num' % (name, ' '.join(dec(x) for x in c), dec(rho)))
    o = '/-! ### %s -/\n\n' % doc + '\n'.join(T)
    o += '\n\n/-- %d round(s) from the ratio `%s`. -/\ntheorem %s_cut {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) (st : Cut P a b c m %s) : Cut P a b c (%s) (%s) :=\n  %s\n' % (k, dec(F(r)), name, dec(F(r)), M, txt, calls[1:-1])
    return o
def write_pairs():
    PAIRS = [('pair0', F('1.005'), F(1, 64), 'The constants of Theorem 1 of the text.'), ('pair1', F('1.0095'), F(1, 250), 'It contains the pair `(0.0085, 1/250)` of the text.'), ('pair2', F('1.008'), F(1, 100), 'A new pair.'),
             ('pair3', F('1.0066'), F(1, 64), 'It contains the pair `(0.0065, 1/80)` of the text, and the main pair.'), ('pair4', F('1.004'), F(1, 50), 'A new pair.'), ('pair5', F('1.0021'), F(1, 40), 'It contains the pair `(0.002, 1/40)` of the text.')]
    L = [pair(*p) for p in PAIRS]
    print(HEAD+"""import OneBox4.Chain

/-!
# The numbers of the chain, for six pairs of constants

This file is written by `numbers.py`. Each `def` gives the decimal numbers of the chain for one pair `A`, `φ`; each theorem checks the inequalities of `Valid` by `norm_num`, in rational arithmetic.
-/

noncomputable section

namespace OneBox4
""")
    for t, r in L: print(t)
    print('end OneBox4')
    return max(r for t, r in L[1:]), L[0][1]
def write_rounds(r_pairs='0.1563', r_main='0.1284'):
    print(HEAD+"""import OneBox4.Larger

/-!
# The first rounds, with explicit numbers

This file is written by `numbers.py`. The rounds go through the sides `4 m → 6 m → 8 m` (`Cut.next'`). After them the ratio is so small that the uniform rounds of `Larger.lean` apply, with the given factors.
-/

noncomputable section

namespace OneBox4
""")
    print(rounds('free', '0.1582', 3, 'No twist, from `1.014`: the first cube has the side `4 m = 2 n`', F(1, 2), 5))
    print(rounds('first', r_main, 1, 'The main pair: the first cube has the side `4 m = 4 n`', F(1), 3))
    print(rounds('others', r_pairs, 3, 'The other pairs: the first cube has the side `4 m = 4 n`', F(1), 7))
    print('end OneBox4')
if __name__ == '__main__':
    if 'rounds' in sys.argv: write_rounds()
    else: print('largest ratios:', *map(dec, write_pairs()), file=sys.stderr)
