"""Optionally export the three spectral statements and run a separate checker.

Run after tools/check.py --target slab. The user supplies both binaries.
This tool performs no installation and does not fetch files.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[1]
cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument("--slab", type=Path, required=True)
cli.add_argument("--lean4export", type=Path, required=True)
cli.add_argument("--nanoda", type=Path, required=True)
cli.add_argument("--output", type=Path, required=True)
cli.add_argument("--threads", type=int, default=4, choices=range(1, 25))
a = cli.parse_args()
out = a.output.resolve()
slab = a.slab.resolve()
work = slab / "modules"
exporter, checker = a.lean4export.resolve(), a.nanoda.resolve()
record_path = slab / "result.json"
record_bytes = record_path.read_bytes()
record = json.loads(record_bytes)
manifest_bytes = (root / "checks/slab/build.json").read_bytes()
manifest = json.loads(manifest_bytes)
config = json.loads((root / "checks/nanoda/config.json").read_text())
names = config["pp_declars"]


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def require(ok, text):
    if not ok:
        raise SystemExit(text)


def verify_record():
    require(record["targets"] == manifest["targets"] == ["NuitSignTotal"],
            "Use the slab output directory")
    require(manifest.get("passed") is True and manifest["replay"].get("passed") is True,
            "Historical slab check did not pass")
    require(record.get("original_manifest_sha256") == manifest["original_manifest_sha256"] and
            record.get("build_manifest_sha256") == hashlib.sha256(manifest_bytes).hexdigest(),
            "Different slab build manifest")
    require(record.get("check_script_sha256") == sha(root / "tools/check.py") and
            record.get("replay_script_sha256") == manifest["replay"]["script_sha256"] ==
            sha(root / "tools/Replay.lean"), "Different build or replay program")
    edits = root / "checks/comment-edits.json"
    require(record.get("comment_edits_sha256") == sha(edits), "Different comment table")
    expected = set(manifest["dependencies"])
    require(record.get("source_sha256") == {
        m: sha(work / (m.replace(".", "/") + ".lean")) for m in expected
    }, "Source files differ from the build")
    imports = set(manifest["engine_imports"])
    require(len(expected) == manifest["compiled_module_count"] == 637 and
            isinstance(record.get("object_sha256"), dict) and
            set(record["object_sha256"]) == expected, "Unexpected slab object list")
    require(len(imports) == 38 and isinstance(record.get("engine_imports"), dict) and
            set(record["engine_imports"]) == imports, "Unexpected engine import list")
    require(record.get("replay_passed") is True and record.get("replayed") == len(expected) and
            record.get("leanchecker") == sorted(manifest["leanchecker"]),
            "Incomplete slab replay or individual checks")
    require(record.get("replay_sha256") == sha(slab / "logs/replay.txt"),
            "Changed slab replay log")


verify_record()
for key in ("object_sha256", "engine_imports"):
    for name, digest in record[key].items():
        obj = work / (name.replace(".", "/") + ".olean")
        require(sha(obj) == digest, "Changed object " + name)
for path in (exporter, checker):
    require(path.is_file() and os.access(path, os.X_OK), "Missing executable " + str(path))
prefix = Path(subprocess.check_output(
    ["lake", "env", "lean", "--print-prefix"], cwd=root / "engine", text=True).strip())
version = subprocess.check_output([prefix / "bin/lean", "--version"], text=True).strip()
require(version == record["lean"], "Lean version differs from the slab build")
env = dict(os.environ, LEAN_PATH=str(work), LEAN_NUM_THREADS=str(a.threads),
           PATH=str(prefix / "bin") + os.pathsep + os.environ.get("PATH", ""))
out.mkdir(parents=True, exist_ok=False)
declarations = out / "declarations.ndjson"
statements = out / "statements.txt"
statements.touch()
config.update(export_file_path=str(declarations), pp_output_path=str(statements),
              print_axioms=True, pp_to_stdout=False, num_threads=a.threads)
request = out / "request.json"
request.write_text(json.dumps(config, indent=2) + "\n")
request_digest = sha(request)
builtins = """Nat String String.mk Char Char.ofNat List eagerReduce optParam autoParam
semiOutParam outParam Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice
Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor
Nat.xor Nat.shiftLeft Nat.shiftRight Nat.log2 String.ofList""".split()
with declarations.open("wb") as stream, (out / "export.log").open("wb") as err:
    subprocess.run([exporter, "NuitSignTotal", "--", *builtins, *names], env=env, cwd=work,
                   stdout=stream, stderr=err, check=True)
require(declarations.stat().st_size, "Empty export")
digest = sha(declarations)
log = out / "nanoda.log"
with log.open("wb") as stream:
    subprocess.run([checker, request], cwd=out, env=env, stdout=stream,
                   stderr=subprocess.STDOUT, check=True)
message = re.search(r"Checked ([1-9][0-9]*) declarations with no errors", log.read_text())
require(message, "No success report in nanoda.log")
for name in names:
    require(re.search(r"^theorem\s+" + re.escape(name) + r"\s*:", statements.read_text(), re.M),
            "Missing theorem " + name)
require(sha(declarations) == digest, "Changed export")
require(sha(request) == request_digest, "Changed Nanoda request")
record_digest = hashlib.sha256(record_bytes).hexdigest()
require(sha(record_path) == record_digest, "Changed build record")
receipt = {"lean": version, "theorems": names, "checked": int(message.group(1)),
           "lean4export_sha256": sha(exporter), "nanoda_sha256": sha(checker),
           "export_sha256": digest, "statements_sha256": sha(statements),
           "request_sha256": request_digest, "nanoda_log_sha256": sha(log),
           "export_script_sha256": sha(Path(__file__)),
           "build_record_sha256": record_digest}
(out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(message.group(0))
