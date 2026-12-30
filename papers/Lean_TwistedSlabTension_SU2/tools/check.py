"""Rebuild one import graph and recheck it with the Lean 4.32 kernel.

Only --sources-only works without Lean. The default assumes the pinned
Lake project in engine/ has already been prepared as described in BUILD.md.
"""
import argparse
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
ENGINE = ROOT / "engine"
PROOFS = ROOT / "proofs"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def filename(module, suffix=".lean"):
    require(re.fullmatch(r"[\w.]+", module) and not module.startswith("."), module)
    return Path(module.replace(".", "/") + suffix)


EDITS_PATH = ROOT / "checks/comment-edits.json"
EDITS_DIGEST = sha(EDITS_PATH)
EDITS = read(EDITS_PATH)


def release_sha(record, module):
    original = record["source_sha256"][module]
    if module not in EDITS:
        return original
    entry = EDITS[module]
    require(entry["checked"] == original and entry["comments"] and
            entry["distributed"] != original, "Invalid source history for " + module)
    return entry["distributed"]


def graph(label):
    record = read(ROOT / "checks" / label / "build.json")
    require(record.get("passed") is True and record["replay"].get("passed") is True,
            "Historical build or replay did not pass")
    imports = record["dependencies"]
    roots = set(record["engine_imports"])
    require(not roots.intersection(imports), "Overlapping module names")
    reached = set()
    todo = list(record["targets"])
    while todo:
        m = todo.pop()
        if m in reached:
            continue
        reached.add(m)
        if m in roots:
            continue
        path = PROOFS / filename(m)
        require(sha(path) == release_sha(record, m), "Changed source " + m)
        deps = set(re.findall(r"^import\s+([\w.]+)", path.read_text(), re.M))
        require(deps == set(imports[m]), "Changed import list in " + m)
        todo.extend(deps)
    require(reached == set(imports) | roots, "Unreachable modules")
    require(sha(ROOT / "tools/Replay.lean") == record["replay"]["script_sha256"],
            "Changed kernel replay program")
    require(set(record["targets"]) <= set(record["leanchecker"]), "Missing target checks")
    print(label, len(imports), "proof modules over", len(roots), "direct imports", flush=True)
    return record


def engine_sources():
    table = read(ROOT / "checks/engine.json")
    imports = (ROOT / "checks/engine-targets.txt").read_text().splitlines()
    roots = set()
    local = set()
    for label in ("slab", "variation"):
        record = read(ROOT / "checks" / label / "build.json")
        roots.update(record["engine_imports"])
        local.update(record["dependencies"])
    require(sorted(roots) == sorted(imports), "Unexpected external import list")
    supplied = {p.relative_to(PROOFS) for p in PROOFS.rglob("*.lean")}
    require(supplied == {filename(m) for m in local}, "Unexpected set of proof files")
    require(set(EDITS) <= local, "Unknown source in the comment table")
    print(len(EDITS), "modules with documented comment changes", flush=True)
    seen = set()
    while roots:
        m = roots.pop()
        if m in seen or m.split(".")[0] in ("Lean", "Mathlib"):
            continue
        require(m in table, "Missing engine import " + m)
        seen.add(m)
        info = table[m]
        p = ENGINE / filename(m)
        data = p.read_bytes()
        require(hashlib.sha256(data).hexdigest() == info["sha256"], "Changed engine source " + m)
        if info["origin"] == "upstream":
            blob = b"blob " + str(len(data)).encode() + b"\0" + data
            require(hashlib.sha1(blob).hexdigest() == info["upstream_git_blob"],
                    "Git blob ID differs for " + m)
        roots.update(re.findall(r"^(?:(?:public|meta)\s+)*import\s+([\w.]+)",
                                data.decode("utf-8"), re.M))
    require(seen == set(table), "Unreachable engine sources")
    print(len(table), "engine sources verified", flush=True)


def rebuild(opt, record):
    out = opt.output.resolve()
    require(not out.exists(), "Use a new output directory")
    manifest = ROOT / "checks" / opt.target / "build.json"
    manifest_digest = sha(manifest)
    require(record == read(manifest), "Changed build manifest")
    driver_digest = sha(Path(__file__))
    prefix = Path(subprocess.check_output(
        ["lake", "env", "lean", "--print-prefix"], cwd=ENGINE, text=True).strip())
    lean, checker = (prefix / "bin" / name for name in ("lean", "leanchecker"))
    version = subprocess.check_output([lean, "--version"], text=True).strip()
    require("version 4.32.0" in version, "Expected Lean 4.32.0")
    libs = sorted((ENGINE / ".lake/packages").glob("*/.lake/build/lib/lean"))
    libs.append(ENGINE / ".lake/build/lib/lean")
    roots = sorted(record["engine_imports"])
    installed = {}
    for m in roots:
        rel = filename(m, ".olean")
        obj = next((p / rel for p in libs if (p / rel).is_file()), None)
        require(obj, "Build the missing Lake dependency " + m)
        installed[m] = sha(obj)
    work, logs = out / "modules", out / "logs"
    logs.mkdir(parents=True)
    work.mkdir()
    deps = record["dependencies"]
    for m in deps:
        rel = filename(m)
        (work / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(PROOFS / rel, work / rel)
        require(sha(work / rel) == release_sha(record, m), "Changed copy " + m)
    # A local YM directory shadows all later YM directories in LEAN_PATH.
    # Supply the engine's sibling packages but never import an old YM.Copies.
    for folder in libs:
        for directory in (Path("."), Path("YM")):
            base = folder / directory
            if not base.is_dir():
                continue
            for src in base.iterdir():
                dst = work / directory / src.name
                if dst.exists() or dst.is_symlink() or src.name == "Copies":
                    continue
                dst.symlink_to(src)
    env = dict(os.environ, LEAN_PATH=str(work), LEAN_NUM_THREADS="2",
               PATH=str(prefix / "bin") + os.pathsep + os.environ.get("PATH", ""))
    def run(args, log):
        with log.open("wb") as stream:
            proc = subprocess.run(args, cwd=work, env=env, stdout=stream, stderr=subprocess.STDOUT)
        require(proc.returncode == 0, "Failed, inspect " + str(log))
        return log.read_text()

    def build(m):
        source, obj = filename(m), filename(m, ".olean")
        require(not (work / obj).exists(), "Unexpected old object " + m)
        log = logs / (m + ".log")
        text = run([lean, source, "-o", obj, "-j2"], log)
        require("sorryAx" not in text and "declaration uses " + chr(96) + "sorry" not in text,
                "Admitted declaration in " + m)
        for group in re.findall(r"depends on axioms:\s*\[([^]]*)\]", text):
            names = {x.strip() for x in group.split(",")}
            require(names <= {"propext", "Classical.choice", "Quot.sound"}, "Unexpected axiom in " + m)
        expected = ROOT / "checks" / opt.target / (m + ".txt")
        if expected.exists():
            for line in expected.read_text().splitlines():
                if "depends on axioms:" in line:
                    require(line in text, "Missing axiom report in " + m)
        return sha(work / obj)

    pending = {m: set(d).intersection(deps) for m, d in deps.items()}
    active, objects = {}, {}
    with ThreadPoolExecutor(max_workers=opt.jobs) as pool:
        while pending or active:
            ready = sorted(m for m, d in pending.items() if not d)
            for m in ready[:opt.jobs - len(active)]:
                active[pool.submit(build, m)] = m
                del pending[m]
            require(active, "Cyclic local dependency")
            done, _ = wait(active, return_when=FIRST_COMPLETED)
            for task in done:
                m = active.pop(task)
                objects[m] = task.result()
                for remaining in pending.values():
                    remaining.discard(m)
                print(len(objects), "/", len(deps), m, flush=True)

    audit = run([lean, "-j2", "--run", ROOT / "tools/Replay.lean",
                 *roots, "--", *sorted(deps)], logs / "replay.txt")
    require("replayed " + str(len(deps)) + " modules," in audit, "Incomplete replay")
    for m in sorted(record["leanchecker"]):
        text = run([checker, "-v", m], logs / (m + ".checker.log"))
        require("replaying " + m in text.splitlines(), "Missing leanchecker result " + m)
    require(set(objects) == set(deps) and set(installed) == set(roots),
            "Incomplete record of compiled objects")
    require(sha(EDITS_PATH) == EDITS_DIGEST and sha(manifest) == manifest_digest and
            sha(Path(__file__)) == driver_digest and
            sha(ROOT / "tools/Replay.lean") == record["replay"]["script_sha256"],
            "Build manifest or verification scripts changed during the run")
    result = {"lean": version, "targets": record["targets"], "replayed": len(deps),
              "replay_passed": True,
              "original_manifest_sha256": record["original_manifest_sha256"],
              "build_manifest_sha256": manifest_digest,
              "check_script_sha256": driver_digest, "comment_edits_sha256": EDITS_DIGEST,
              "source_sha256": {m: release_sha(record, m) for m in deps},
              "replay_script_sha256": record["replay"]["script_sha256"],
              "engine_imports": installed, "object_sha256": objects,
              "leanchecker": sorted(record["leanchecker"]), "replay_sha256": sha(logs / "replay.txt")}
    (out / "result.json").write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    print("Completed", opt.target, "in", out)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--sources-only", action="store_true", help="read files only, no calls to Lean or Lake")
    cli.add_argument("--target", choices=["slab", "variation"], default="slab")
    cli.add_argument("--output", type=Path)
    cli.add_argument("--jobs", type=int, choices=range(1, 5), default=1)
    args = cli.parse_args()
    engine_sources()
    if args.sources_only:
        for part in ("slab", "variation"):
            graph(part)
    else:
        require(args.output, "Supply --output DIR")
        rebuild(args, graph(args.target))
