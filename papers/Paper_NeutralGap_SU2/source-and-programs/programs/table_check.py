"""Exact rational check of the decimal choices in the proof of the corollary on the signed test. Standard library only, a fraction of a second."""
from fractions import Fraction as F
f = lambda u, a, x: (1+x**u)**a/(1+x**a)**u
step = lambda R, x, a, A, u: (1+R**u)**A*(1+x**a)**u <= (1+x**u)**a          # inequality (step) of the text
print('f_{3,4}(0.1582) > 1.01402:', f(3, 4, F('0.1582')) > F('1.01402'), float(f(3, 4, F('0.1582'))))
T = [(4, 6, 3, '0.1582', 1, '0.1908', '0.2332', '0.2906'), (6, 8, 4, '0.2906', 1, '0.3180', '0.3493', '0.3858'), (4, 6, 3, '0.3858', 2, '0.1789', '0.2176', '0.2691'),
     (6, 8, 4, '0.2691', 1, '0.2936', '0.3214', '0.3533'), (4, 6, 3, '0.3533', 2, '0.1487', '0.1787', '0.2173'), (6, 8, 4, '0.2173', 1, '0.2358', '0.2563', '0.2792')]
ok = True
for a, A, u, R, p, *xs in T:
    R = F(R)**p
    for x in map(F, xs): ok &= step(R, x, a, A, u); R = x
print('the 18 steps of the table:', ok)
rho, c = F('0.078'), F(9, 4); m = [F(1), F('1.3'), F('1.7'), c]
print('0.2792^2 < 0.078:', F('0.2792')**2 < rho)
print('(8 alpha^3+3 eta^4 rho)(2+eta^3 rho^3) <= 8 eta^3:', all((8*a**3+3*e**4*rho)*(2+e**3*rho**3) <= 8*e**3 for a, e in zip(m, m[1:])))
print('step for (a,A,u)=(4,8,3) at sample radii up to 0.078:', all(step(a*R, e*R, 4, 8, 3) for a, e in zip(m, m[1:]) for R in [F(i, 1000)*rho for i in range(1, 1001, 27)]))
print('(9/4)^2 * 0.2792^2 <= (39/40)^32:', c**2*F('0.2792')**2 <= F(39, 40)**32)
