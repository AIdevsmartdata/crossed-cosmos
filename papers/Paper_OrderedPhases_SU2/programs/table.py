"""Rebuilds the table of Section 10 from the two archived outputs. Usage: python3 -I table.py   (run in this directory)"""
import math, re
def S(u): return sum(math.exp(-u*(d*d-1)) for d in range(1, 40))
def limit(k): return math.log(2*S(k*k)**2/S(2*k*k))
first, second = {}, {}
for line in open("torus_ratio_radial.out", encoding="utf-8"):
    m = re.match(r"beta (\d+) l (\d+) .* N (\d+) (\d+) graine \d+ : defaut de G (\S+) ± (\S+) ; jauge pure (\S+) ; total (\S+) ", line)
    if m: first[int(m[1]), int(m[2])] = (int(m[3]), int(m[4]), float(m[5]), float(m[6]), float(m[8]))
runs = {}
for block in open("torus_ratio_regression.out", encoding="utf-8").read().split("== ")[1:]:
    N = [int(x) for x in re.findall(r"^tore \S+ N=(\d+)", block, re.M)]
    m = re.search(r"RES controle beta=(\d+) l=(\d+) impair=0 graine=\d+ : 2logG_A-logG_B = (\S+) \+- (\S+) ; jauge pure (\S+) ; log\(Z_A\^2/Z_B\) = (\S+) ", block)
    runs.setdefault((int(m[1]), int(m[2])), []).append((N[0], N[1], float(m[3]), float(m[4]), float(m[5]), float(m[6])))
for p, v in runs.items():
    w = [1/r[3]**2 for r in v]; x = sum(r[2]*u for r, u in zip(v, w))/sum(w)
    second[p] = (sum(r[0] for r in v), sum(r[1] for r in v), x, sum(w)**-.5, v[0][5] if len(v) == 1 else math.log(2)+v[0][4]+x)
print("theta beta   l     N_A     N_B   2logG_A-logG_B      R_+  (error)   other program   difference in combined errors")
for k, main, other in ((2, first, second), (1, second, first)):
    for p in sorted(q for q in main if q[1]**2 == k*k*q[0]):
        a = main[p]; b = other.get(p); s = "%5d %4d %3d %7d %7d   %14.4f   %6.4f (%.4f)" % (k, *p, a[0], a[1], a[2], a[4], a[3])
        print(s + ("   %.4f (%.4f)   %5.2f" % (b[4], b[3], (a[4]-b[4])/math.hypot(a[3], b[3])) if b else ""))
v = [first[p] for p in ((16, 8), (36, 12), (64, 16))]; w = [1/r[3]**2 for r in v]
print("limits: theta=2 %.5f, theta=1 %.5f, threshold log(5/2) = %.4f" % (limit(2), limit(1), math.log(2.5)))
print("theta=2, weighted mean of the main values: %.4f (%.4f)" % (sum(r[4]*u for r, u in zip(v, w))/sum(w), sum(w)**-.5))
print("theta=1, -log(R_+ - limit)/sqrt(log beta):", " ".join("%.3f" % (-math.log(second[p][4]-limit(1))/math.sqrt(math.log(p[0]))) for p in sorted(second) if p[1]**2 == p[0]))
