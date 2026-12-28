"""Upper bounds for two omitted SU(2) transfer operator norms on 2 by 2.
Run the examples with python3 -I cond.py. See METHODE.md for the proof.
"""
from decimal import Decimal as D, localcontext, ROUND_CEILING, ROUND_FLOOR
from functools import lru_cache
import math


def _c(beta, k, upper):
    """Enclose 2 I_(k+1)(beta)/beta from above or below by a positive series."""
    with localcontext() as ctx:
        ctx.rounding = ROUND_CEILING if upper else ROUND_FLOOR
        x = beta / 2
        t = D(1)
        for j in range(1, k+1):
            t = t*x/(j+1)
        z = t
        for j in range(1, 49):
            t = t*x*x/(j*(j+k+1))
            z += t
        # The next ratio and all later ratios are at most 9/(49*50).
        return z + t if upper else z


def _positive_bound(A, R):
    """Collatz upper bound for (A tensor A) diag(R), A symmetric.

    The iterates need no accuracy guarantee. Every final row quotient
    is rounded upward in Decimal. All entries of the trial vector stay
    strictly positive when beta>0. Columns and rows are paired indices.
    """
    n = len(A)
    v = [[D(1)]*n for _ in range(n)]
    best = D('Infinity')
    for _ in range(14):
        T = [[r*x for r, x in zip(row, vec)] for row, vec in zip(R, v)]
        def apply(rows):
            cols = list(zip(*rows))
            return [[sum(map(_mul, a, col)) for col in cols] for a in A]
        # w = [A (A T)^t]^t = A T A^t.
        w = list(zip(*apply(list(zip(*apply(T))))))
        largest = max(z/x for row, vec in zip(w, v) for z,x in zip(row, vec))
        best = min(best, largest)
        scale = max(map(max, w))
        v = [[z/scale for z in row] for row in w]
    return best


_mul = D.__mul__


@lru_cache(maxsize=256)
def norms(beta, e, f):
    """Return floats (b,g) rounded up for energies > e, > f, respectively."""
    if not (isinstance(beta, D) and D(0) <= beta <= D(3) and
            0 <= e <= f <= 36 and e % 2 == f % 2 == 0):
        raise ValueError('Expected Decimal 0<=beta<=3 and even 0<=e<=f<=36')
    if not beta:
        return (0., 0.)
    with localcontext() as ctx:
        ctx.prec = max(52, len(beta.as_tuple().digits)+8)
        ctx.rounding = ROUND_CEILING
        # n and m label the two horizontal links in the first row.
        # At n>=N or m>=N simply use sup(W) u_N.
        N = 16
        lo = _c(beta, 0, False)
        u = [_c(beta,k,True)/lo for k in range(max(N, f+2)+1)]
        # Decimal.exp rounds to nearest regardless of context rounding.
        sup = beta.exp().next_plus()/lo
        sup = sup*sup
        sup = sup*sup
        coeff = [(k+1)*_c(2*beta,k,True)/lo/lo for k in range(2*N-1)]
        A = [[sum(coeff[abs(i-j):i+j+1:2]) for j in range(N)] for i in range(N)]
        # Maximum bound on a product for six labels of prescribed sum.
        M = u[:f+3]
        for _ in range(5):
            M = [max(u[i]*M[t-i] for i in range(t+1)) for t in range(f+3)]
        def bound(cut):
            R = [[u[i]*u[j]*M[max(0,cut+2-i-j)] for j in range(N)] for i in range(N)]
            z = _positive_bound(A, R) + sup*u[N]
            # The simpler unconditioned bound can be better near beta=0.
            L = M
            for _ in range(2):
                L = [max(u[i]*L[t-i] for i in range(t+1)) for t in range(cut+3)]
            z = min(z, sup*L[cut+2])
            return math.nextafter(float(z), math.inf)
        return bound(e), bound(f)


if __name__ == '__main__':
    for s in ('0', '0.5', '2.0', '2.4', '2.6', '2.8', '3.0'):
        print(s, 'e=10 f=16', *norms(D(s), 10, 16))
