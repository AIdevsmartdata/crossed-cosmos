"""Repeats a few chains of an archived run on the processor and compares the means with the archive, bit by bit.

    python3 tests/replay.py PLANS RUN PATH [--chains 4] [--exe bin/kvu3d_cpu_f32]
    python3 tests/replay.py plans/n4b606_temporel ../data/b606/main s0      needs the folder data/ of the measurements

The random numbers of a chain depend only on the seed and on its number, point * R + replica. So the first chains of the point 0 can be
repeated alone: the plan is cut after its second point, and all chains start cold, like the first half of the chains of the archive.
Compared are the means of all classes, raw and integrated, for the two halves of the measurements and, for a main run, the means of --pont.
This file was written for the package. It is not a part of the program used for the measurements. Exit code 1 if a value differs.
"""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import time

import numpy as np


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("plans", type=Path)
    p.add_argument("run", type=Path)
    p.add_argument("path", help="s0 to s6, c0 to c2 or F")
    p.add_argument("--chains", type=int, default=4, help="an even number, at most half of the chains of the archive")
    p.add_argument("--exe", type=Path, default=Path(__file__).resolve().parents[1] / "bin/kvu3d_cpu_f32")
    a = p.parse_args()
    job = next(j for j in json.loads((a.plans / "manifest.json").read_text())["jobs"] if j["id"] == a.path)
    cfg = json.loads((a.run / "run.json").read_text())["jobs"][a.path]
    main_run, k = "b_sha256" in cfg, a.chains
    if k < 2 or k % 2 or k > cfg["R"] // 2:
        p.error("--chains must be even, and at most R/2")
    text = (a.plans / f"{a.path}.plan").read_text()
    head, rest = text.split("\npoints\n")
    rows, local = rest.split("locaux")[0].splitlines(), rest[rest.find("locaux"):] if "locaux" in rest else ""
    short = head.replace(f"npoints {job['Q']}\n", "npoints 2\n") + "\npoints\n" + "\n".join(rows[:2]) + "\n" + local
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        (d / "plan").write_text(short)
        c = [a.exe, "--plan", d / "plan", "--sortie", d / "out", "--repliques", k, "--therm", cfg["T"], "--pas", cfg["S"], "--mesure", cfg["m"],
             "--nor", cfg["k"], "--depart", "froid", "--graine", cfg["seed"], "--locaux", cfg["local"]]
        if main_run:
            (d / "b").write_text((a.run / f"{a.path}.b").read_text().split("\n")[0] + "\n")
            c += ["--pont", d / "b"]
        start = time.time()
        subprocess.run([str(x) for x in c], check=True, stderr=subprocess.DEVNULL)
        shapes = {".repl.f64": (2, 2, job["C"]), **({".pont.f64": (2, 2)} if main_run else {})}
        same = True
        for suffix, shape in shapes.items():
            new = np.fromfile(d / f"out{suffix}", "<f8").reshape(2, k, *shape)[0]
            old = np.memmap(a.run / f"{a.path}.out{suffix}", "<f8", "r", shape=(job["Q"], cfg["R"], *shape))[0, :k]
            equal = new.tobytes() == old.tobytes()
            same &= equal
            print(f"{a.path}{suffix}, point 0, chains 0 to {k - 1}: {new.size} numbers, " + ("all bits equal" if equal else f"DIFFERENT, largest difference {np.abs(new - old).max():.3g}"))
    print(f"{cfg['T'] + cfg['S']} steps per chain, {time.time() - start:.0f} s")
    sys.exit(not same)


if __name__ == "__main__":
    main()
