#!/usr/bin/env python3
"""Scale of SU(2) in 2+1 dimensions. From the kvu3d folder:
python3 plans/scale.py

See SCALE.md. To repeat the measurement at β = 6.06, give this β directly to the engine.
"""

from bisect import bisect_left
from math import hypot, isclose, log

# Athenodorou & Teper, JHEP 02 (2017) 015, Table 8 (= arXiv:1609.03873, Table A7).
# bare β, a√σ_f (medium volumes), statistical error, a√σ_f (large volumes).
DATA = (
    (4.5,  0.3524,  0.0013,  0.3557),
    (5.0,  0.3113,  0.0008,  0.3134),
    (6.0,  0.25260, 0.00025, 0.25098),
    (7.0,  0.21214, 0.00025, 0.21217),
    (9.0,  0.16082, 0.00016, 0.16075),
    (12.0, 0.11832, 0.00017, 0.11847),
    (16.0, 0.08743, 0.00011, 0.08760),
    (20.0, 0.06926, 0.00007, 0.06929),
    (23.5, 0.05869, 0.00007, 0.05869),
    (26.5, 0.05186, 0.00007, 0.05194),
    (30.0, 0.04573, 0.00006, 0.04579),
)
_B, _Q, _DQ, _LARGE = zip(*DATA)
_TABLE2 = ((2.6, 4.8344), (2.4, 5.1729), (2.3, 5.3644), (2.2, 5.5733),
           (2.1, 5.8023), (2.0, 6.06))


def _length(n):
    if type(n) is not int or n < 2 or n % 2:
        raise ValueError("n doit être un entier pair >= 2")
    return 2*n


def _segment(n, size, q):
    length = _length(n)
    if not length*q[-1] <= size <= length*q[0]:
        raise ValueError(f"taille hors de [{length*q[-1]}, {length*q[0]}]")
    i = max(0, bisect_left([-length*v for v in q], -size) - 1)
    step = 1/q[i+1] - 1/q[i]
    t = (length/size - 1/q[i])/step
    return i, min(1., max(0., t)), (_B[i+1] - _B[i])/step


def _interpolate(n, size, q):
    i, t, _ = _segment(n, size, q)
    return _B[i] + t*(_B[i+1] - _B[i])


def beta(n, size):
    """Bare β at given s = (2n) a√σ_f. Refuses any extrapolation."""
    return _interpolate(n, size, _Q)


def size_at(n, beta):
    """Size s associated with the bare β. Inverse function of the calibration used here."""
    length = _length(n)
    if not _B[0] <= beta <= _B[-1]:
        raise ValueError(f"β hors de [{_B[0]}, {_B[-1]}]")
    return _size(length, beta, _Q)


def _size(length, b, q):
    j = bisect_left(_B, b)
    if b == _B[j]:
        return length*q[j]
    t = (b - _B[j-1])/(_B[j] - _B[j-1])
    return length/((1-t)/q[j-1] + t/q[j])


def diagnostics(n, size):
    """Standard errors propagated to β and s, then variations of β (see SCALE.md)."""
    i, t, slope = _segment(n, size, _Q)
    dx = hypot((1-t)*_DQ[i]/_Q[i]**2, t*_DQ[i+1]/_Q[i+1]**2)
    b = beta(n, size)
    # Sensitivity to the curvature. Parabola through the two points and
    # the outer neighbour closest to the target in the variable x.
    x = 2*n/size
    j = min((k for k in (i-1, i+2) if 0 <= k < len(DATA)),
            key=lambda k: abs(1/_Q[k] - x))
    x0, x1, x2 = (1/_Q[k] for k in (i, i+1, j))
    divided = ((_B[j]-_B[i+1])/(x2-x1) - slope)/(x2-x0)
    return (slope*dx, size**2*dx/(2*n), _interpolate(n, size, _LARGE)-b,
            divided*(x-x0)*(x-x1))


def main():
    for n in (4, 6):
        for b, q, _, _ in DATA:
            assert isclose(beta(n, 2*n*q), b, rel_tol=1e-14)
            assert size_at(n, b) == 2*n*q
        for k in range(256):
            b = 4.5 + k/10
            assert isclose(beta(n, size_at(n, b)), b, rel_tol=1e-14)
    print("n   taille     β calculé   ET(β)    ET(s)    Δβ grand   Δβ parabole")
    for n in (4, 6):
        for s in (2., 1.9349, 1.9, 1.8, 1.6, 1.4):
            eb, es, large, curve = diagnostics(n, s)
            print(f"{n}   {s:.4f}    {beta(n, s):10.7f}  {eb:.6f}  {es:.6f}"
                  f"  {large:+.6f}  {curve:+.6f}")
    s = size_at(4, 6.06)
    print(f"Rejeu β=6.06, n=4   s={s:.8f} ± {diagnostics(4,s)[1]:.8f}"
          f"   β apparié, n=6   {beta(6,s):.8f}")
    at_threshold = [_size(2*n, beta(n, 1.9349), _LARGE) - 1.9349 for n in (4, 6)]
    print("Δs grands volumes à β fixé pour 1.9349, n=4 et 6",
          *(f"{ds:+.8f}" for ds in at_threshold))
    print("n=4   s    β table 2    β calculé     écart   s(β table 2)")
    for s, b in _TABLE2:
        new = beta(4, s)
        print(f"     {s:.1f}    {b:.4f}     {new:.6f}   {new-b:+.6f}    {size_at(4,b):.7f}")
    print("β recalculé après retrait du point central, écart à la table 8")
    for k in range(2, 6):
        lo, mid, hi = (1/_Q[j] for j in (k-1, k, k+1))
        b = _B[k-1] + (_B[k+1]-_B[k-1])*(mid-lo)/(hi-lo)
        print(f"β={_B[k]:4.1f}   {b:.6f}   {b-_B[k]:+.6f}")
    slope = (0.0227 - 0.0144)/0.1
    t = (log(1.02) - 0.0144)/(0.1*slope)
    error = hypot((1-t)*0.0014, t*0.0017)/slope
    print(f"Seuil α seul, interpolation linéaire en s   {2-.1*t:.8f} ± {error:.6f}")


if __name__ == "__main__":
    main()
