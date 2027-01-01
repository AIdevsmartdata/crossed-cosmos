"""Exact small inequalities for Theorems A and B. Run with python3 -I constants.py."""
from fractions import Fraction as F
from math import factorial


def check(condition):
    if not condition:
        raise ArithmeticError("bound failed")


q = F(27, 40)
z = F(9, 16)**2
check(z <= 12*(q/(1+4*q+q*q))**2)
check(200*(1+q)/(1-q)*q**18/(1-q**36) < F(873, 1000))
check(2*F(9, 16)*(1+q)/(1-q)/(1-q**4) < 8)
check(z*(10+F(26, 4))*3 < 16)
check(13*z/(16+13*z) < F(21, 100))
check((F(37, 100)-F(9, 64))**2 > F(21, 400))
check(max(F((d+2)**2//4, 2*d) for d in range(2, 18)) == F(90, 34))
check(F(37, 100)*F(90, 34) < F(98, 100))
print("A: cycle, short boxes and finite-angle constants verified")
r = F(2, 3)
check(r**2*(1+r**6)/(1-r**6)**3 < r)
check(1+sum(F(j, j+1)+j*j/(6*(j+1)+F(15, 8)*j) for j in range(2, 6)) > F(11, 2))


def D(n):
    return F(33, 4) + sum((j+5-F(5, j+1))/4 for j in range(6, n))


def margin(n):
    return D(2*n+4)-F(222, 23)-F(160, 23)*(2*n-8)


check(D(8) > 13 and D(10)-D(8) > 6)
check(margin(9) > margin(10) < margin(11))
check(sum(F(4, 3)**j/factorial(j) for j in range(6)) > F(49, 13))
check(margin(10) > F(6, 5))
print("B: the minimum lower bound at width four is", margin(10), "> 6/5")
