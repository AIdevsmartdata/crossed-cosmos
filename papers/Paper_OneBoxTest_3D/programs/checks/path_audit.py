"""Reconstruct the diagnostics of Section 5 from the nine public main reports.
Run python3 -I path_audit.py /path/to/data > path_audit.csv
Add --tex for the three panels in the article. Uses only Python's standard library.
"""
import csv
import json
import math
from pathlib import Path
import sys

runs = 's26 n6s26 b606 phi6 phi8 s19 s18 s16 s14'.split()
labels = 's0 s1 s2 s3 s4 s5 s6 c0 c1 c2 F'.split()
keys = 'cycle_1 cycle_2 s010 s011 s100 s110 s111 c100 c110 c111'.split()
panels = [[], [], []]


def reconstruct(s):
    # Subtract C^T (C C^T)^(-1) C s for the two oriented cycles.
    a = s[0] + s[5] - s[2] - s[4]
    b = s[1] + s[6] - s[3] - s[5]
    u, v = (4*a + b)/15, (a + 4*b)/15
    x = s[0] - u
    y = s[4] + u
    z = y + s[2] + u
    logs = [a, b, x, x + s[1] - v, y, z, z + s[3] + v]
    if len(s) == 11:
        logs.extend([sum(s[7:i]) for i in [8, 9, 10]])
    return logs


def check_run(name, report, writer):
    assert report["complete"] and report["phase"] == "main"
    paths = report['paths']
    m = len(paths)
    assert m in (7, 11) and set(paths) == set(labels[:m])
    data = [paths[k] for k in labels[:m]]
    beta, n = report["beta"], report["n"]
    for k, p in zip(labels, data):
        assert p["config"]["R"] == p["shape"][1]
        writer.writerow([name, beta, n, k, p["shape"][0], p["config"]["R"], p["value"], p["se"]])
    vals = reconstruct([p["value"] for p in data])
    jac = [reconstruct([int(i == j) for i in range(m)]) for j in range(m)]
    errors = [math.hypot(*(col[j]*p["se"] for col, p in zip(jac, data))) for j in range(len(vals))]
    for j, (key, val, se) in enumerate(zip(keys, vals, errors)):
        writer.writerow([name, beta, n, key, "", "", val, se])
        if j < 2:
            check = report["sectors"]["checks"][key]
            assert abs(val - check["value"]) < 1e-12 and abs(se - check["se"]) < 1e-12
    x, y, z, q, t = map(math.exp, vals[2:7])
    short = (1 + 2*x + y + z + 2*q + t)/8
    phi = (1 - y + z - t)/(8*short)
    stats = dict(zip(report['sectors']['names'], report['sectors']['values']))
    assert abs(phi - stats["phi"]) < 1e-11
    if m == 11:
        g, h, k = map(math.exp, vals[7:])
        cube = (1 + 3*g + 3*h + k)/8
        alpha = paths['F']['value'] + 4*math.log(short) - 3*math.log(cube)
        assert abs(alpha - stats["alpha"]) < 1e-11
    b = f"{beta:.4f}"
    panels[0].append([b] + [str(p['config']['R']) for p in data] + ['--']*(11-m))
    panels[1].append([b] + [f"${x:.4f}$" for x in vals[2:]] + ['--']*(3 if m == 7 else 0))
    row = [b] + [f"${vals[i]/errors[i]:.2f}$" for i in (0, 1)]
    if m == 11:
        p = paths['F']
        row.append(f"${p['value']:.5f}" + r"\pm" + f"{p['se']:.5f}$")
    panels[2].append(row + ['--']*(m==7))


if __name__ == '__main__':
    tex = '--tex' in sys.argv
    if tex:
        import io
        stream = io.StringIO()
    else:
        stream = sys.stdout
    writer = csv.writer(stream, lineterminator='\n')
    writer.writerow(['run', 'beta', 'n', 'quantity', 'points', 'chains_per_point', 'estimate', 'se'])
    for run in runs:
        check_run(run, json.loads((Path(sys.argv[1])/run/'main/report.json').read_text()), writer)
    if tex:
        for panel in panels:
            for row in panel:
                print(' & '.join(row), r'\\')
            print()
