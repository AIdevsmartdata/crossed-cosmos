"""Check this B2 directory with python3 -I rejouer.py --check or --compile."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
RECEIPTS = ROOT / "recus"
CHECKER = "controle/RejeuB2.lean"


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def lines(path):
    return path.read_text(encoding="utf-8").splitlines()


def hashes(path):
    result = {}
    for row in lines(path):
        digest, name = row.split("  ", 1)
        require(re.fullmatch(r"[a-f0-9]{64}", digest) and name not in result
                and name and not Path(name).is_absolute() and ".." not in Path(name).parts,
                f"Invalid entry in {path.name}")
        result[name] = digest
    return result


def check():
    manifest = hashes(ROOT / "SHA256SUMS")
    for name, digest in manifest.items():
        require(sha256((ROOT / name).read_bytes()).hexdigest() == digest,
                f"Checksum mismatch for {name}")
    objects = lines(RECEIPTS / "replay.modules")
    imports = lines(SRC / "replay.imports")
    require(len(objects) == len(set(objects)) == 66
            and all(re.fullmatch(r"[A-Za-z0-9_]+(/[A-Za-z0-9_]+)*\.olean", x)
                    for x in objects)
            and objects == list(hashes(RECEIPTS / "objects.sha256")),
            "Invalid local module list")
    require(len(imports) == len(set(imports)) == 19, "Invalid import list")
    require(objects[-1] == "B2Conclusion.olean", "Wrong final module")
    sources = [x[:-6] + ".lean" for x in objects]
    for receipt, group in [("origins.sha256", sources[:61]), ("sources.sha256", sources[61:])]:
        require(hashes(RECEIPTS / receipt) == {x: manifest["src/" + x] for x in group},
                f"Source hashes differ from {receipt}")
    modules = [x[:-6].replace("/", ".") for x in objects]
    external = set()
    for i, source in enumerate(sources):
        for line in lines(SRC / source):
            match = re.match(r"^(?:public )?import +([\w.]+)", line)
            if match and match[1] not in modules[:i]:
                external.add(match[1])
    require(external == set(imports), "Unexpected imports or wrong compilation order")
    print(f"Checked {len(manifest)} checksums, 66 source receipts and 19 external imports.",
          flush=True)
    return sources, objects, imports, modules


def compile_and_replay(work, sources, objects, imports, modules):
    env = os.environ.copy()
    search = [str(Path(p).resolve()) for p in env.get("LEAN_PATH", "").split(os.pathsep) if p]
    require(search, "Run this command through lake env in the prepared upstream checkout.")
    env["LEAN_PATH"] = os.pathsep.join([str(work)] + search)
    shutil.copyfile(ROOT / "lean-toolchain", work / "lean-toolchain")
    for source in sources + [CHECKER]:
        (work / source).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(SRC / source, work / source)

    def lean(*args):
        result = subprocess.run(["lean", "-j2", *args], cwd=work, env=env, encoding="utf-8",
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        print(result.stdout, end="", flush=True)
        require(result.returncode == 0, f"Lean failed on {args[0]}")
        require("sorryAx" not in result.stdout and "declaration uses" not in result.stdout,
                f"Admitted declaration in {args[0]}")
        return result.stdout.splitlines()

    require(re.search(r"\bversion 4\.32\.0(?:\s|,|\))", " ".join(lean("--version"))),
            "Expected Lean 4.32.0")
    for i, (source, obj) in enumerate(zip(sources, objects), 1):
        print(f"{i}/66 {source}", flush=True)
        output = lean(source, "-o", obj)
        require((work / obj).is_file(), f"Missing {obj}")
        axioms = [line for line in output if " depends on axioms:" in line]
        require(all(line.endswith("[propext, Classical.choice, Quot.sound]") for line in axioms),
                f"Unexpected axioms in {source}")
        if i > 61:
            require(axioms == lines(RECEIPTS / (source[:-5] + ".log")),
                    f"Axiom report differs for {source}")
    replay = lean("--run", CHECKER, *imports, "--", *modules)
    require(replay == lines(RECEIPTS / "replay.log"), "Replay differs from the recorded trace")
    print("B2 compilation and Lean replay succeeded.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", "--verifier", action="store_true")
    mode.add_argument("--compile", "--compiler", action="store_true")
    options = parser.parse_args()
    inputs = check()
    if options.compile:
        with TemporaryDirectory(prefix="b2-") as directory:
            compile_and_replay(Path(directory).resolve(), *inputs)
