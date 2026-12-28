# table.py : builds the table of Section 6 from the outputs rectangles_b*_s*.out in this directory.
# Usage : python3 -I table.py > table.out
import glob, os, re
R = [(1, 1), (1, 2), (2, 2), (3, 3), (4, 4), (6, 6)]
here = os.path.dirname(os.path.abspath(__file__)); D = {}; L = {}
for f in glob.glob(os.path.join(here, "rectangles_b*_s*.out")):
    t = open(f).read().splitlines(); m = re.match(r"# beta (\S+) s (\d+) torus (\d+)x\d+ replicas (\d+) thermal (\d+) sweeps (\d+) seed (\d+)", t[0])
    b, s, N, rep, th, sw = float(m[1]), int(m[2]), int(m[3]), int(m[4]), int(m[5]), int(m[6])
    for l in t:
        if l.startswith("#") or not l.strip(): continue
        a, c, W, eW, r, e, Ls, Lt = l.split(); D.setdefault((s, b, N, rep, sw), {})[(int(a), int(c))] = (float(r), float(e)); L[(s, int(a), int(c))] = float(Ls)
def fmt(r, e):
    k = 5 if e < 1e-3 else 4
    q = max(1, round(e*10**4)); return "%.4f(%d)" % (r, q)
s0 = None
for key in sorted(D):
    s, b, N, rep, sw = key
    if s0 is not None and s != s0: print("%d & $\\infty$ & & " % s0 + " & ".join("%.4f" % L[(s0, *r)] for r in R) + " \\\\"); print("\\midrule")
    s0 = s; print("%d & %g & $%d^2$ & " % (s, b, N) + " & ".join(fmt(*D[key][r]) for r in R) + " \\\\")
print("%d & $\\infty$ & & " % s0 + " & ".join("%.4f" % L[(s0, *r)] for r in R) + " \\\\")
for key in sorted(D): print("# s=%d beta=%g N=%d replicas=%d sweeps=%d : largest |rate/L_s - 1| on the listed rectangles %.4f" % (*key, max(abs(D[key][r][0]/L[(key[0], *r)]-1) for r in R)))
