"""Exact checks of the rational comparisons in Sections 3-5 of "Switching on the spatial plaquettes".

Python standard library only. Run: python3 -I check_constants.py
The script does not check the proofs.
"""
from fractions import Fraction as Q

if not __debug__:
    raise RuntimeError("Run without -O to enable all checks.")

def exact_checks():
    r = Q(1582, 10000)
    assert Q(1014,1000)*(1+r**4)**3 <= (1+r**3)**4
    c = [Q(1), Q(135,100), Q(19,10)]
    for x,y in zip(c,c[1:]):
        assert (8*x**3+3*y**4*r)*(2+y**3*r**3) < 8*y**3
    assert c[2]**2*r == Q(571102,10**6) < Q(3,5)
    assert r**4 < Q(1,16)
    for a,B,p,nums in ((4,6,3,[1582,1908,2332,2906]),(6,8,4,[2906,3180,3493,3858])):
        seq = [Q(i,10000) for i in nums]
        for x,y in zip(seq,seq[1:]):
            assert (1+x**p)**B*(1+y**a)**p < (1+y**p)**a
    assert seq[-1]**2 < r
    q=Q(1,2**100)
    assert (4*q-3*q*q+q**3)/(1-q)**3 <= 8*q
    assert max(8*q,Q(404,2**105)) < Q(1,2**96)
    assert Q(80**2,2**15) < Q(1,3)
    assert Q(4*384*99,2**48)<Q(14,1014)
    for d in (3,4):
        k=Q(1,2*d)
        M=16*d/k
        N=d*(d-1)//2
        e=k/(16*(d-1))
        q=2**(d-2)
        loss=Q(3,2)*((d-1)/M+1/M)
        assert -3*k/2+loss+Q(6,d)*N*e <= -9*k/8
        assert loss-Q(3,2*d)*(Q(1,4*q)-N*e)<0
    print("Rational comparisons passed for the electric, extension and nonlinear estimates.")


if __name__ == "__main__":
    exact_checks()
    print("All checks passed.")
