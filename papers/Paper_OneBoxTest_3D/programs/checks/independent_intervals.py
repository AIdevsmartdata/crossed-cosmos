"""Interval arithmetic for independent_table1.py and independent_table3.py. Endpoints are integers times 2^-P, every operation rounds outward.
log and exp come from series with an explicit remainder. Python standard library only, mpmath is not used.

Written by a large language model that refereed the article without seeing how the other programs work. Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
from fractions import Fraction as Fr
P = 220
ONE = 1 << P
def _fl(a, b): return a // b                 # floor division, b > 0
def _ce(a, b): return -((-a) // b)           # ceiling division, b > 0
class Iv:
    __slots__ = ('lo', 'hi')
    def __init__(s, lo, hi):
        assert lo <= hi; s.lo = lo; s.hi = hi
    @staticmethod
    def of(x):
        if isinstance(x, Iv): return x
        x = Fr(x)                             # int, Fraction or decimal string: exact
        return Iv(_fl(x.numerator * ONE, x.denominator), _ce(x.numerator * ONE, x.denominator))
    def __add__(s, o): o = Iv.of(o); return Iv(s.lo + o.lo, s.hi + o.hi)
    __radd__ = __add__
    def __neg__(s): return Iv(-s.hi, -s.lo)
    def __sub__(s, o): o = Iv.of(o); return Iv(s.lo - o.hi, s.hi - o.lo)
    def __rsub__(s, o): return Iv.of(o) - s
    def __mul__(s, o):
        o = Iv.of(o); c = (s.lo * o.lo, s.lo * o.hi, s.hi * o.lo, s.hi * o.hi)
        return Iv(min(c) >> P, -((-max(c)) >> P))
    __rmul__ = __mul__
    def inv(s):
        assert s.lo > 0 or s.hi < 0
        n = ONE * ONE
        if s.lo > 0: return Iv(_fl(n, s.hi), _ce(n, s.lo))
        return -((-s).inv())
    def __truediv__(s, o): return s * Iv.of(o).inv()
    def __rtruediv__(s, o): return Iv.of(o) * s.inv()
    def f(s): return float(Fr(s.lo + s.hi, 2 * ONE))
    def __repr__(s):
        scale = 10**13
        def display(a):
            k, m = divmod(abs(a), scale)
            return ('-' if a < 0 else '') + f'{k}.{m:013d}'
        return '[' + display(s.lo * scale // ONE) + ',' + display(-((-s.hi * scale) // ONE)) + ']'
def _atanh2(z):                                # 2 atanh(z) for a thin interval |z| <= 0.34
    m = max(abs(z.lo), abs(z.hi)); assert m * 100 <= 34 * ONE
    z2 = z * z; t = z; S = Iv(0, 0); k = 0
    while max(abs(t.lo), abs(t.hi)) > 4 and k < 400:
        S = S + t / (2 * k + 1); t = t * z2; k += 1
    # remainder: sum_{j>=k} |z|^{2j+1}/(2j+1) <= |t| / (1 - z^2) <= 1.14 |t|
    r = 2 * max(abs(t.lo), abs(t.hi)) + 4
    return 2 * (S + Iv(-r, r))
LOG2 = _atanh2(Iv.of(Fr(1, 3)))
def _logpt(n):                                 # log of the exact number n 2^-P, n > 0
    e = n.bit_length() - 1 - P                 # n 2^-P = 2^e m, m in [1,2)
    m = Fr(n, 1 << (P + e)) if P + e >= 0 else Fr(n << -(P + e))
    if m > Fr(4, 3): m /= 2; e += 1            # m in (2/3, 4/3]
    z = Iv.of((m - 1) / (m + 1))
    return _atanh2(z) + e * LOG2
def log(x):
    x = Iv.of(x); assert x.lo > 0
    a = _logpt(x.lo); b = a if x.lo == x.hi else _logpt(x.hi)
    return Iv(a.lo, b.hi)
def _exppt(n):                                 # exp of the exact number n 2^-P
    t = Fr(n, ONE); k = round(t / Fr(693147, 1000000)); r = Iv(n, n) - k * LOG2      # |r| <= 0.36
    assert max(abs(r.lo), abs(r.hi)) * 10 <= 4 * ONE
    S = Iv.of(1); u = Iv.of(1); j = 1
    while max(abs(u.lo), abs(u.hi)) > 4 and j < 400:
        u = u * r / j; S = S + u; j += 1
    q = 2 * max(abs(u.lo), abs(u.hi)) + 4       # tail <= |u| (|r| + |r|^2 + ...) <= |u|
    S = S + Iv(-q, q)
    return S * Iv.of(Fr(2) ** k)
def exp(x):
    x = Iv.of(x); a = _exppt(x.lo); b = a if x.lo == x.hi else _exppt(x.hi)
    return Iv(a.lo, b.hi)
def pw(x, y):                                  # x^y, x >= 0
    x = Iv.of(x); y = Iv.of(y)
    if x.hi == 0: return Iv(0, 0)
    if x.lo == 0:
        assert y.lo > 0; return Iv(0, exp(y * log(Iv(x.hi, x.hi))).hi)
    return exp(y * log(x))
def lt(a, b, what=''):
    a, b = Iv.of(a), Iv.of(b)
    if not a.hi < b.lo: raise ArithmeticError(f'NOT PROVED {what}: {a} < {b}')
    return float(Fr(b.lo - a.hi, ONE))          # certified margin
def imax(a, b): return Iv(max(a.lo, b.lo), max(a.hi, b.hi))
def imin(a, b): return Iv(min(a.lo, b.lo), min(a.hi, b.hi))
def d(s, b, x): return log(1 + pw(x, s)) / s - log(1 + pw(x, b)) / b
def K(v, c): return pw(2 * Iv.of(c), v) / 2
def selftest():
    import math, random
    R = random.Random(5)
    for _ in range(300):
        x = Fr(R.randint(1, 10**9), R.randint(1, 10**9)); L = log(x); assert abs(L.f() - math.log(x)) < 1e-13 * max(1, abs(math.log(x))), x
        E = exp(L); assert E.lo <= x * ONE <= E.hi and E.hi - E.lo < (1 << 30) * max(1, math.ceil(x)), (x, E.hi - E.lo)
        y = Fr(R.randint(-500, 500), 77); e = exp(y); assert abs(e.f() / math.exp(y) - 1) < 1e-13
    # identities with algebraic numbers: 2^(1/2)^2 = 2, (9/4)^(3/2) = 27/8
    q = pw(2, Fr(1, 2)); q = q * q; assert q.lo <= 2 * ONE <= q.hi
    q = pw(Fr(9, 4), Fr(3, 2)); assert q.lo * 8 <= 27 * ONE <= q.hi * 8 and q.hi - q.lo < 1 << 20
    return 'interval selftest ok, log2 = ' + str(LOG2)
if __name__ == '__main__': print(selftest())
