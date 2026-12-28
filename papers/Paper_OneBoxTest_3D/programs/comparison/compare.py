#!/usr/bin/env python3
"""Recomputes log(Z_100/Z_000) on the box 8 x 8 x 8 at two couplings from the archived means, for the comparison with public values.

    python3 compare.py        run it in this folder; the folder kvu3d-1.0.0 is expected one level up. Needs NumPy.

The estimate integrates the derivative of log Z along the path c0 (field "integral" of plans/analyse.py). The public values are
those of the file coverage-map/out8_twist_analyze.txt of the repository altair-veyr/su2-3d-lattice-gap, commit d8da809.
Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'kvu3d-1.0.0' / 'plans'))
import analyse
import plan

PUBLIC = {'4.7283': '0.0032(11)', '5.3093': '0.0193(11)'}
for beta, public in PUBLIC.items():
    job = plan.read(HERE / f'plan_{beta}')['jobs'][0]
    means = analyse.mapped(HERE / f'alt_{beta}.out.repl.f64', (job['Q'], 1024, 2, 2, job['C']))
    r = analyse.ti(job, means)
    print(f"beta = {beta}: -log(Z_100/Z_000) = {-r['value']:.5f} +- {r['se']:.5f}, public value {public}")
