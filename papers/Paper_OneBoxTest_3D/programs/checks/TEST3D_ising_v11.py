"""Run: python3 -I TEST3D_ising_v11.py (Python 3.9+, GCC or Clang with __uint128_t).
Place TEST3D_ising_v11.c next to this file.
All bounds use integer arithmetic. No numerical library is required.
"""
from fractions import Fraction as R
from pathlib import Path
import subprocess
import tempfile

if not __debug__:
    raise RuntimeError("Run without -O so that all checks are active.")
Q = 2**50


def floor(x):
    return x.numerator // x.denominator


def ceil(x):
    return -floor(-x)


def enclosure(lo, hi, places=9):
    den = 10**places
    def fmt(n):
        return f"{n//den}.{n%den:0{places}d}"
    return f"[{fmt(floor(den*lo))}, {fmt(ceil(den*hi))}]"


def log_interval(r):
    # log r = 2 atanh((r-1)/(r+1)), r >= 1
    assert r >= 1
    y = (r - 1) / (r + 1)
    p = sum(2 * y**(2*i+1) / (2*i+1) for i in range(10))
    return p, p + 2 * y**21 / (21 * (1-y*y))


def tanh_bounds():
    x = R(23, 20)  # 2 beta
    total = term = R(1)
    for k in range(1, 25):
        term *= x/k
        total += term
    # Terms after the first omitted one have successive ratios <= x/26.
    above = total + term*x/25/(1-x/26)
    lo = floor(Q*(total-1)/(total+1))
    hi = ceil(Q*(above-1)/(above+1))
    assert 0 < lo < hi <= Q*53//100
    return lo, hi


def small_check(values, lo, hi):
    # Direct spin enumeration on 2 x 2 x 4, including every forward bond.
    hist = [[0]*49 for _ in range(2)]
    for config in range(2**16):
        def spin(i,j,k):
            return (config >> (i+2*j+4*k)) & 1
        e = seam = 0
        for k in range(4):
            for j in range(2):
                for i in range(2):
                    s = spin(i,j,k)
                    e += s ^ spin(i^1,j,k)
                    e += s ^ spin(i,j^1,k)
                    if k < 3:
                        e += s ^ spin(i,j,k+1)
                    else:
                        seam += s ^ spin(i,j,0)
        hist[0][e+seam] += 1
        hist[1][e+4-seam] += 1
    for twist in range(2):
        def exact(t):
            return sum(c*R(t,Q)**i for i,c in enumerate(hist[twist]))
        assert values[2,0][twist] <= exact(lo) <= exact(hi) <= values[2,1][twist]
    print("Direct check on 2 x 2 x 4 (two twists): passed")


def main():
    lo, hi = tanh_bounds()
    print(f"tanh(23/40) in [{lo}, {hi}] / {Q}")
    with tempfile.TemporaryDirectory() as tmp:
        exe = Path(tmp)/"slices"
        source = Path(__file__).with_suffix(".c")
        subprocess.run(["cc", "-O3", "-std=c99", "-Wall", "-Wextra",
                        str(source), "-o", str(exe)],check=True)
        result = subprocess.check_output([str(exe), str(lo), str(hi)],text=True)
    values = {}
    print("sides, upper (0/1), orbits, Q times the two spin sums (periodic, flipped)")
    for row in result.splitlines():
        print(row)
        a,b,u,reps,p,f = map(int,row.split())
        assert (a,b) in {(2,2),(3,4),(4,4)} and (a,u) not in values
        values[a,u] = R(p,Q),R(f,Q)
    small_check(values,lo,hi)
    # Both w and W have an overall 1/2 for the global spin flip.
    # The plaquette normalization cancels because 4*48 = 3*64.
    ps, fs = values[3,0]
    Ps, Fs = values[3,1]
    pl, _ = values[4,0]
    Pl, _ = values[4,1]
    assert 0 < ps <= Ps and 0 < pl <= Pl and 0 < fs <= Fs
    ratio = (ps**4/(2*Pl**3), Ps**4/(2*pl**3))
    phi = fs/Ps, Fs/ps
    alpha = log_interval(ratio[0])[0], log_interval(ratio[1])[1]
    print("exp(alpha) in", enclosure(*ratio))
    print("alpha in", enclosure(*alpha))
    print("phi in", enclosure(*phi))
    assert ratio[1] < R(1026,1000)
    assert phi[1] < R(1,10)
    print("Both inequalities certified.")


if __name__ == "__main__":
    main()
