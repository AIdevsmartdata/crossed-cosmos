#!/usr/bin/env bash
# Bash entry point. Run only on a host intended for the full column computations.
set -euo pipefail
if (( $# )); then echo 'Usage: bash replay_large.sh' >&2; exit 2; fi
cd -- "$(dirname -- "$0")"
unset COND PROFCUT PARTS PYTHONOPTIMIZE PYTHONPATH PYTHONHOME OMP_THREAD_LIMIT
export LC_ALL=C OMP_DYNAMIC=FALSE OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1
sha256sum --strict --quiet -c SHA256SUMS

exec python3 -I -B -u - <<'PY'
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from decimal import Decimal, getcontext

getcontext().prec = 128
base = Path.cwd()
work = Path(tempfile.mkdtemp(prefix="ym55-replay-", dir=os.environ.get("TMPDIR") or None)).resolve()
print("Retained work directory", work)
os.environ["TMPDIR"] = str(work)
stage = work / "run"
report = (work / "comparison.txt").open("w", buffering=1)
new_hashes = (work / "regenerated.sha256").open("w", buffering=1)
changes = []


def say(*items):
    print(*items)
    print(*items, file=report)


def require(condition, message):
    if not condition:
        say("ERROR", message)
        raise SystemExit(1)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def hashes(path):
    result = {}
    for line in path.read_text().splitlines():
        match = re.fullmatch(r"([0-9a-f]{64})  (.+)", line)
        if match:
            digest, key = match.groups()
            key = str(Path(key))
            require(key not in result, f"duplicate checksum for {key} in {path}")
            result[key] = digest
    return result


def run(folder, script, log):
    # Read through EOF, including the output of the archived lot.sh's tee.
    say("Running", script, "in", folder)
    with log.open("wb") as stream, subprocess.Popen(
            ["bash", script], cwd=folder, stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT) as proc:
        for line in proc.stdout:
            stream.write(line)
            sys.stdout.buffer.write(line)
        require(proc.wait() == 0, f"{script} failed, see {log}")


def table(path, width):
    rows = json.loads(path.read_text())
    require(isinstance(rows, list) and len(rows) == 2, f"wrong sectors in {path}")
    values = []
    for row in rows:
        require(isinstance(row, list) and len(row) == width, f"wrong rank in {path}")
        require(all(isinstance(x, str) for x in row), f"non-string entries in {path}")
        nums = list(map(Decimal, row))
        require(all(x.is_finite() and x >= 0 for x in nums), f"bad entries in {path}")
        if width == 2:
            require(nums[0] <= nums[1], f"inverted C1 interval in {path}")
        else:
            require(all(x >= y for x, y in zip(nums, nums[1:])), f"unsorted C2 in {path}")
        values.append(nums)
    return values


def compare_table(old, new, width):
    reference, replay = table(old, width), table(new, width)
    if width == 2:
        for a, b in zip(reference, replay):
            require(max(a[0], b[0]) <= min(a[1], b[1]), f"disjoint C1 intervals in {new}")
    diffs = [(abs(x-y), sector, i) for sector, (a, b) in enumerate(zip(reference, replay))
             for i, (x, y) in enumerate(zip(a, b)) if x != y]
    if diffs:
        delta, sector, i = max(diffs)
        say("  changed values", len(diffs), "max absolute change", delta,
            "at [sector,index]", (sector, i), "old", reference[sector][i], "new", replay[sector][i])
    else:
        say("  decimal values identical, serialization differs")


def merged_hashes(path, fresh=False):
    result = {}
    for line in path.read_text().splitlines():
        if not line.startswith("SHA256 "):
            continue
        _, digest, filename = line.split(maxsplit=2)
        name = Path(filename).name
        if name.startswith("final_") and name.endswith(".json"):
            require(result.setdefault(name, digest) == digest, f"conflicting hashes in {path}")
            if fresh:
                require(sha(stage / filename) == digest, f"wrong merged digest for {filename}")
    return result


manifest = hashes(base / "SHA256SUMS")
say("Verified bundle manifest", sha(base / "SHA256SUMS"))
with (work / "libraries.txt").open("w") as config:
    subprocess.run(["python3", "-I", "-B", "-c",
                    "import numpy, scipy; numpy.show_config(); scipy.show_config()"],
                   stdout=config, stderr=subprocess.STDOUT, check=True)
checks = {"check27.sh": "2.6 2.7", "check273.sh": "2.7 2.73", "check275.sh": None}
# Only manifest-listed inputs enter the new tree. No archived target outputs are copied.
for key in manifest:
    if key in checks or key.startswith(("haut/", "bas/", "seuil/", "intervalle/",
                                        "resultats/ind26/", "resultats/ind30/")):
        dest = stage / key
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(base / key, dest)
for script in checks:
    require((stage / script).is_file(), f"missing check script {script}")

common = "2.55 2.6 2.65 2.7 2.75 2.8 3.0"
jobs = {
    "large": ({"c2": 341}, "2.45 2.5 2.55 2.6 2.65 2.7 2.8 3.0"),
    "huge":  ({"c2": 1509}, common),
    "full":  ({"c10": 2, "c11": 2}, common),
}
for name, (parts, grid) in jobs.items():
    cwd = work / name
    out = cwd / "sortie"
    out.mkdir(parents=True)
    src = cwd / "verifications/YM55/haut"
    src.mkdir(parents=True)
    for key in manifest:
        if key.startswith(f"archives/{name}/"):
            shutil.copyfile(base / key, src / Path(key).name)
    ref = base / "resultats" / name
    original = hashes(ref / "haut.txt")
    expected = {f"{part}_{beta}.json": width for part, width in parts.items() for beta in grid.split()}
    require({x.name for x in ref.glob("*.json")} == set(expected), f"reference grid {name}")
    run(cwd, "verifications/YM55/haut/commande.sh", cwd / "command.log")
    recorded = hashes(out / "haut.txt")
    require(set(original) == set(recorded), f"incomplete or unexpected SHA256 log in {name}")
    for key, old in sorted(original.items()):
        if key == "porte" or key.startswith("sortie/"):
            continue
        new = recorded[key]
        if re.fullmatch(r"c(?:2|10|11)/B[0-9]+\.bin", key):
            # lot.sh hashes the binary columns before removing them.
            if old != new:
                changes.append(f"{name}/{key}")
                say("COLUMN DIFF", name, key, old, new)
        else:
            require(old == new == sha(cwd / key), f"source or structural data changed: {name}/{key}")
    require({x.name for x in out.glob("*.json")} == set(expected), f"incomplete replay grid {name}")
    dest = stage / "resultats" / name
    dest.mkdir()
    for filename, width in sorted(expected.items()):
        relative = f"resultats/{name}/{filename}"
        old = manifest[relative]
        new = sha(out / filename)
        require(old == original["sortie/" + filename], f"inconsistent archived digest: {relative}")
        require(new == recorded["sortie/" + filename], f"inconsistent replay digest: {relative}")
        shutil.copyfile(out / filename, dest / filename)
        require(sha(dest / filename) == new, f"copy changed {relative}")
        print(new, " " + relative, file=new_hashes)
        if new == old:
            say("JSON MATCH", relative, new)
        else:
            changes.append(relative)
            say("JSON DIFF", relative, old, new)
            compare_table(ref / filename, dest / filename, width)

subprocess.run(["sha256sum", "--strict", "--quiet", "-c", str(work / "regenerated.sha256")],
               cwd=stage, check=True)
for script, span in checks.items():
    log = work / (script[:-3] + ".log")
    run(stage, script, log)
    text = log.read_text().splitlines()
    old = merged_hashes(base / "resultats" / ("certificat" + script[5:-3] + ".txt"))
    new = merged_hashes(log, fresh=True)
    require(len(old) == (4 if script == "check27.sh" else 7) and old.keys() == new.keys(),
            f"incomplete merged grid in {log}")
    for filename in sorted(old):
        if old[filename] != new[filename]:
            changes.append(f"{script}/{filename}")
            say("MERGED DIFF", script, filename, old[filename], new[filename])
    if span is None:
        require("Closed interval [2.73,2.75] PASS 1/24" in text, f"missing final verdict in {log}")
    else:
        require(any(line.startswith("TOTAL " + span + " ") and line.endswith(" PASS 1/24")
                    for line in text), f"missing final verdict in {log}")
    for line in text:
        if line.startswith(("TOTAL ", "Closed interval ")):
            say(script, line)

if changes:
    say("REVIEW REQUIRED: interval checks passed but SHA256 differences remain in", len(changes),
        "files. See", report.name)
    sys.exit(3)
say("MATCH: all three batches, 29 numerical JSON files, columns, merged tables and interval checks.")
PY
