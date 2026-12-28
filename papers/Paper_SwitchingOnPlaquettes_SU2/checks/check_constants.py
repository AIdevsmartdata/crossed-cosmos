"""Rational comparisons for Sections 3-5 of "Switching on the spatial plaquettes".

Python standard library only. Run: python3 -I check_constants.py
The script does not check the proofs.
"""
from fractions import Fraction as Q

if not __debug__:
    raise RuntimeError("Run without -O to enable all checks.")

def exp_sum(x, order):
    term = total = Q(1)
    for i in range(1, order + 1):
        term *= Q(x, i)
        total += term
    return total


def electric_checks():
    # Section 3. Use alpha^h <= 1/4, D >= 4h and y = alpha^D.
    z = Q(1, 4)**4
    delta = (1 + z)/(1 - z)**3 - 1
    p = Q(1, 16)
    assert 0 < delta < 1 and 4*delta/(1 + delta)**2 < p
    # Each row gives the dimension, bound on D|b|, weight and decay.
    # The first two rows are the theorem, the last two the wider variant.
    for d, limit, w, theta in (
        (3, Q(1, 64),  Q(17, 3), Q(4, 5)),
        (4, Q(1, 175), Q(15, 2), Q(4, 5)),
        (3, Q(5, 256), Q(23, 4), Q(97, 100)),
        (4, Q(1, 140), Q(15, 2), Q(97, 100)),
    ):
        nu, f = 2*(d-2), 4*limit
        assert w >= 1
        assert p + nu*f*w <= theta
        assert 10*p + (10*nu-9)*f*w <= theta*w
        assert p + nu*f*w/4 <= Q(3, 10)*theta
        # -log(theta) >= 2(1-theta)/(1+theta), for 0 < theta <= 1.
        j0 = 14 if theta == Q(4, 5) else 100
        assert 3*j0*2*(1-theta)/(1+theta) >= 9

    # At N = 3 ceil(j0(1+log n)) the crossing bound is at most
    # (3/10) * 24 n^3 * exp(-9) n^(-9) with n >= 1.
    assert exp_sum(3, 8) > 20
    assert Q(3, 10)*24/20**3 < Q(1, 1000)
    assert (1-Q(1, 1000))**(-4) < Q(1014, 1000)
    assert 4*(14+1)*5 == 300
    assert 4*(100+1)*5 == 2020
    assert 64*5 == 320 and 175*5 == 875
    assert 5*Q(1, 256) == Q(5, 256) and 5*Q(1, 700) == Q(1, 140)
    # Comparison with Rajabu, Theorem 3.1, profile A, on the cubes of v1.0.
    # For beta >= 3/2, ell <= 5 beta, ell b <= 5*2^-105.
    # Use log(4)>1 and j >= 14(1+log n) for the trace bound.
    assert 5*Q(1, 2**105) < Q(1, 800)
    assert 4*Q(8, 5)*8*Q(1, 4)**41 < Q(14, 1000) - Q(14, 1000)**2/2
    assert 300 < 13332


def extension_checks():
    r = Q(1582, 10000)
    assert Q(1014,1000)*(1+r**4)**3 <= (1+r**3)**4
    c = [Q(1), Q(135,100), Q(19,10)]
    for x,y in zip(c,c[1:]):
        assert (8*x**3+3*y**4*r)*(2+y**3*r**3) < 8*y**3
    assert c[2]**2*r == Q(571102,10**6) < Q(3,5)
    # exp(1/2) <= 1+1/2+(1/8)/(1-1/6) < 5/3 by summing a geometric tail.
    assert exp_sum(Q(1, 2), 1) + Q(1, 8)/(1-Q(1, 6)) < Q(5, 3)
    assert r**4 < Q(1,16)
    for a,B,p,nums in ((4,6,3,[1582,1908,2332,2906]),(6,8,4,[2906,3180,3493,3858])):
        seq = [Q(i,10000) for i in nums]
        for x,y in zip(seq,seq[1:]):
            assert (1+x**p)**B*(1+y**a)**p < (1+y**p)**a
    assert seq[-1]**2 < r


def other_weights_checks():
    # Villain (Section 4) and the uniform start for the modified action.
    total = exp_sum(5, 8)
    assert total > 129 and 2/(total-1) < Q(1,64)
    assert 4*Q(1,64)/(1+Q(1,64))**2 < Q(1, 16)
    assert 12*11*Q(1, 2112) == Q(1, 16) == 4*Q(1, 64)
    assert 4*(14+1)*11 == 660
    assert Q(2, 88) < Q(4, 175) < Q(4, 64)
    assert 4*(14+1) == 60
    for d in (3,4):
        k=Q(1,2*d)
        M=16*d/k
        N=d*(d-1)//2
        e=k/(16*(d-1))
        q=2**(d-2)
        loss=Q(3,2)*((d-1)/M+1/M)
        assert -3*k/2+loss+Q(6,d)*N*e <= -9*k/8
        assert loss-Q(3,2*d)*(Q(1,4*q)-N*e)<0


if __name__ == "__main__":
    electric_checks()
    extension_checks()
    other_weights_checks()
    print("Rational comparisons passed for the electric, extension and nonlinear estimates.")
    print("All checks passed.")
