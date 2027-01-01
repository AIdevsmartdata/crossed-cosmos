"""Run with python3 -I cut_certificate.py (Python 3.10 or later).

Rational certificate for the width-three cut. Each graph row gives its
edge weights, cycle length (1 means no cycle), tangent point z, upper
bounds a and c for the tangent coefficients, and endpoint bound U.
"""
from fractions import Fraction as F
from math import factorial


ROWS = {
    2: [((1,), 4, '2.5', '.06582', '.20288', '3.636'),
        ((1, 2), 4, '4', '.26900', '.16452', '14.292'),
        ((1, 2), 1, '2.6', '.07475', '.20014', '2.166')],
    4: [((1,), 4, '1.8', '.02141', '.22188', '2.182'),
        ((1, 2), 4, '2.9', '.10559', '.19199', '8.626'),
        ((1, 2, 2), 1, '3', '.11722', '.18931', '4.800')],
}


def require(condition):
    if not condition:
        raise ArithmeticError("Certificate failed")


def exp_sum(x):
    return sum(x**k / factorial(k) for k in range(21))


def check_tangent(z, a, c):
    # W(z) and W'(z)/z are bracketed by their sums through k=20
    # and those same sums plus an upper bound on the positive tail.
    require(0 < z <= 4)
    terms = [(z*z/4)**k / (factorial(k)*factorial(k+1)) for k in range(21)]
    tail = F(4**21, factorial(21)*factorial(22)) / (1 - F(4, 22*23))
    lo, hi = sum(terms), sum(terms) + tail
    d = sum(term/(2*k+4) for k, term in enumerate(terms))
    require(d + tail <= c*lo)
    # log W(z) <= a + z W'(z)/(2 W(z)).
    require(exp_sum(a + z*z*d/(2*hi)) >= hi)


def up(x):
    """Round a nonnegative rational upwards on the indicated grid."""
    return F(-(-x * 10**10 // 1), 10**10)


def graph(t, weights, p, z, a, c, upper):
    check_tangent(z, a, c)
    size = 1 << len(weights)
    n = p*size
    h = [t]*n
    J = [[F(0)]*n for i in range(n)]
    for i in range(n):
        for bit, weight in enumerate(weights):
            J[i][i ^ (1 << bit)] = t*weight
        if p == 4:
            J[i][(i+size) % n] = J[i][(i-size) % n] = t

    def parity(i):
        return (i//size + (i % size).bit_count()) % 2

    value = n*a
    for i in sorted(range(n), key=parity):
        neighbors = [j for j in range(n) if J[i][j]]
        value += c*(h[i]**2 + sum(J[i][j]**2 for j in neighbors))/2
        for index, j in enumerate(neighbors):
            h[j] = up(h[j] + c*h[i]*J[i][j])
            for k in neighbors[index+1:]:
                J[j][k] = J[k][j] = up(J[j][k] + c*J[i][j]*J[i][k])
        for j in neighbors:
            J[i][j] = J[j][i] = F(0)
    require(value <= upper)
    return n*a, upper


def verify(m, t):
    constant = endpoint = F(0)
    for label, weight, row in zip("ABQ", [F(m, 4), F(m, 8), F(1, 2)], ROWS[m]):
        edges, p, *data = row
        start, end = graph(t, edges, p, *map(F, data))
        constant += weight*start
        endpoint += weight*end
        print(f"m={m} {label}: z={data[0]}, a={data[1]}, c={data[2]}, U={data[3]} verified")
    # Interpolate the unrounded polynomial in beta, which has no linear
    # term and has nonnegative coefficients in every higher degree.
    f2 = F('4.98') if m == 2 else F(185, 16)
    require(constant <= F(3, 2) and endpoint <= F(3, 2) + f2*t*t)
    print(f"m={m} F(0) <= {constant}, F({t}) <= {endpoint}")

    # Bound log(alpha/(beta/4)^3) by an increasing polynomial.
    if m == 2:
        c2 = f2 - F(19 + 4*4, 8)
        c3 = -4*F(3, 7)**2
        c4 = F(19 + 4*16, 384)
        require(c4 >= 0 and c3 <= 0 and 2 + 2*c2 + 3*c3 > 0)
        value = F(3, 2) + 2 + c2 + c3 + c4
        bound = F('3.6')
    else:
        c2 = f2 - F(62, 8)
        require(c2 >= 0)
        value = F(3, 2) + c2*t**2 + F(62, 384)*t**4
        bound = F('4.01')
    require(value <= bound < 22)
    exp_upper = exp_sum(bound) + bound**21/factorial(21)/(1 - bound/22)
    require((t/4)**3 * exp_upper < F(3, 5))
    print(f"m={m} log(alpha/(beta/4)^3) <= {bound}, alpha < 3/5")


if __name__ == "__main__":
    verify(2, F(1))
    verify(4, F(4, 5))
