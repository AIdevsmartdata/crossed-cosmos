# Check of Theorem 3 of zeros.tex (kappa = 4) in a solvable gauge case: d = 2, groups SU(2) and U(1), Wilson action.
# On the torus with A plaquettes Z = sum_m c_m(z)^A with c_m = 2 I_m(z)/z, m >= 1 (SU(2)) and c_m = I_m(z), m in Z (U(1)).
# Run: python3 -I check_two_dimensional_gauge.py (needs numpy and scipy)
import numpy as np
from scipy.special import iv
pi = np.pi
def terms(z, A, group):
    """logarithms of the terms c_m^A, complex"""
    z = np.asarray(z, complex)
    m = np.arange(1, 26) if group == "SU(2)" else np.arange(0, 26)
    c = np.array([iv(k, z) * (2 / z if group == "SU(2)" else 1) for k in m])
    w = np.ones(len(m)) if group == "SU(2)" else np.where(m == 0, 1.0, 2.0)
    return A * np.log(c), w
def winding(R, A, group, M=6000):
    z = R * np.exp(2j * pi * (np.arange(M) + 0.5) / M)
    l, w = terms(z, A, group)
    top = l.real.max(0)
    v = (w[:, None] * np.exp(l - top)).sum(0)
    return np.angle(np.roll(v, -1) / v).sum() / (2 * pi)
def logZ(b, A, group):
    l, w = terms(b, A, group)
    top = l.real.max()
    return top + np.log((w * np.exp(l - top)).sum().real)
def tail(b, t, side, group):
    l, w = terms(b, t * side, group)
    r = np.exp(l - l[0]).real
    return float((w[1:] * r[1:]).sum())
bad = 0
for group in ("SU(2)", "U(1)"):
    for n in (4, 6):
        rad = []
        for L in (n, 2 * n):
            lo, hi = 0.3, 6.0
            for _ in range(22):
                mid = 0.5 * (lo + hi)
                lo, hi = (mid, hi) if abs(winding(mid, L * L, group)) < 0.5 else (lo, mid)
            rad.append(lo)
        R = min(rad)
        for b in (0.1, 0.3, 0.6, 1.0, 1.5):
            if b >= R:
                continue
            D = 4 * logZ(b, n * n, group) - logZ(b, 4 * n * n, group)
            bound = (2 * n) ** 2 * (b + 4 * R) ** 2 / (2 * R) * (b / R) ** (4 * n)
            q = tail(b, n, 2 * n, group)
            good = -1e-13 <= D <= bound and q <= np.expm1(D) + 1e-13
            bad += not good
            print("%-5s n=%d R=%.4f beta=%.1f  D_n=%.3e  bound (5)=%.3e  q_n=%.3e  %s" % (group, n, R, b, D, bound, q, "ok" if good else "FAIL"))
print("failures:", bad)
