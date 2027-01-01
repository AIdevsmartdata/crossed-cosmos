"""Checks for the square of side three (Section 5): every constant in exact fractions, the profile on 64 tori,
and the bound of one term of the mixture against its majorant. No measurement. Runs in less than a second."""
from fractions import Fraction as F
import math
B = [F(k, 7) for k in range(1, 400)]
poly = lambda c, x: sum(F(a) * x**i for i, a in enumerate(c))

# moment inequality: reserve of the corner, side and central plaquettes
a = [F(35, 11), F(199, 79), F(9, 4)]; x = [9 / (4 * A) for A in a]; w = [2 * x[0], 2 * x[1], x[2] / 4]
print('sum w =', float(sum(w)), '> 3.4507:', sum(w) > F(34507, 10000), '| sum w x / sum w =', float(sum(p * q for p, q in zip(w, x)) / sum(w)), '< 0.83')
print('reserve > 3.4507 b/(b+0.83):', all(sum(p * b / (b + q) for p, q in zip(w, x)) > F(34507, 10000) * b / (b + F(83, 100)) for b in B))

# mixed cost: T + 3T^2/(2 b^2) at the threshold, long periods
def gap(G0, x0, b): G = G0 * b / (b + x0); return G + F(3, 2) * G * G / b**2 - 3 - F(57, 128) * b / (b + 6)
print('polynomial identity:', all(gap(F(69, 20), F(83, 100), b) * 1280000 * (b + F(83, 100))**2 * (b + 6) == poly([121244544, 3560031, -199320, 6000], b) for b in B),
      '| discriminant < 0:', 199320**2 - 4 * 6000 * 3560031 < 0)
# unit periods
G = lambda b: F(7, 2) * b / (b + F(9, 10))
print('unit periods, reserve:', all(18 * b * (1 / (F(34, 3) * b + 9) + 1 / (F(47, 5) * b + 9)) > G(b) for b in B),
      '| margin >= min(b,1)/34:', all(G(b) - min(b, (b + F(3, 2)) / 2, F(21, 8)) >= min(b, 1) / 34 for b in B))

# corner profile 44h = 44, 7, 2, 1, summed over lifts to Z_p x Z_q
h = {(0, 0): F(1)}
for d in ((1, 0), (-1, 0), (0, 1), (0, -1)): h[d] = F(7, 44); h[2 * d[0], 2 * d[1]] = F(1, 44)
for d in ((1, 1), (1, -1), (-1, 1), (-1, -1)): h[d] = F(2, 44)
worst = F(0)
for p in range(2, 10):
    for q in range(2, 10):
        g = {(i, j): F(0) for i in range(p) for j in range(q)}
        for (i, j), v in h.items(): g[i % p, j % q] += v
        n = g[0, 0]; g = {k: v / n for k, v in g.items()}
        worst = max(worst, F(3, 2) * sum(v * v for v in g.values()) + F(1, 2) * sum((g[i, j] - g[(i + 1) % p, j])**2 + (g[i, j] - g[i, (j + 1) % q])**2 for i in range(p) for j in range(q)))
al = F(55, 79)
print('largest A_c for 2 <= p, q <= 9:', float(worst), '<= 35/11:', worst <= F(35, 11), '| A_s =', 1 + al**2 * (F(35, 11) - 1) + 5 * (1 - al)**2)

# one term of the mixture against 3 m_l m_k + r_0 C_k / (4 b), and convexity of r_n
def I(n, z): return sum((z / 2)**(n + 2 * m) / (math.factorial(m) * math.factorial(n + m)) for m in range(60))
C = lambda n: n * (n + 2); low = conv = 1e9
for b in [0.05 * 1.28**i for i in range(26)]:
    r = [I(n + 2, b) / I(n + 1, b) for n in range(32)]; m = [n / b + r[n] for n in range(32)]
    conv = min(conv, min(r[n] - 2 * r[n + 1] + r[n + 2] for n in range(28)) / r[0])
    for j in range(15):
        for k in range(15):
            for l in range(abs(j - k), j + k + 1, 2):
                low = min(low, 3 * m[l] * m[k] + r[0] * C(k) / (4 * b) - (3 * m[l] - C(l) / b) * m[k] - (m[l] - 1 / b) / b * (C(j) - C(l) - C(k)) / 2)
print('mixture term, smallest slack:', low, '| smallest second difference of r_n over r_0:', conv)
