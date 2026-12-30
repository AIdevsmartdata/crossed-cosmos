"""python3 -I check.py --check | --replay | --nanoda. No downloads."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
RECORDS = ROOT / 'records'
TARGETS = ['OneSmallBox.' + n for n in
           'A_uniform A_log G_plaquettes signal_iff gap_of_signal gap_of_uniform_signal'.split()]
BASIC = ('Nat String String.mk Char Char.ofNat List eagerReduce optParam autoParam semiOutParam outParam '
         'Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow '
         'Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight Nat.log2 String.ofList').split()

def require(ok, label):
    if not ok:
        raise SystemExit('Check failed: ' + label)

def check():
    files = set()
    for line in (ROOT / 'SHA256SUMS').read_text().splitlines():
        digest, name = line.split('  ', 1)
        p = ROOT / name
        require(p.is_relative_to(ROOT) and '..' not in p.parts and name not in files, name)
        require(hashlib.sha256(p.read_bytes()).hexdigest() == digest, name)
        files.add(name)
    mods = (ROOT / 'modules.txt').read_text().split()
    records = (RECORDS / 'compilation.log').read_text()
    hashes = re.findall(r'^([\w.]+) ([0-9a-f]{64})$', records, re.M)
    require(len(mods) == len(set(mods)) == 23 and mods == [n for n,_ in hashes], 'module list')
    require(mods[-1] == 'DescenteFinale', 'last module')
    seen = {'Mathlib'}
    sources = {}
    for name, digest in hashes:
        path = (ROOT / 'src' / Path(*name.split('.'))).with_suffix('.lean')
        require(hashlib.sha256(path.read_bytes()).hexdigest() == digest, 'compiled hash of ' + name)
        inputs = set(re.findall(r'^(?:public )?import +([\w.]+)', path.read_text(), re.M))
        require(inputs.issubset(seen), 'import order for ' + name)
        seen.add(name)
        sources[name] = path
    require(set(sources.values()) == set((ROOT / 'src').rglob('*.lean')), 'source tree')
    require('replayed 23 modules, 2855 entries' in (RECORDS / 'replay.txt').read_text(), 'replay record')
    require('Checked 47001 declarations with no errors' in (RECORDS / 'nanoda.txt').read_text(), 'Nanoda record')
    statements = (RECORDS / 'nanoda_enonces.txt').read_text()
    require(all(('theorem ' + n + ' ') in statements for n in TARGETS), 'target names')
    print(f'Checked {len(files)} digests, 23 module sources and the reference records.')
    return sources

def run(args, cwd, env):
    proc = subprocess.run(args, cwd=cwd, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True)
    print(proc.stdout, end='', flush=True)
    proc.check_returncode()
    return proc.stdout

def independent(directory, env):
    exporter = os.environ.get('EXPORT_LEAN', 'lean4export')
    checker = os.environ.get('NANODA_BIN', 'nanoda_bin')
    graph = directory / 'A.ndjson'
    with graph.open('wb') as out:
        subprocess.run([exporter, 'DescenteFinale', '--', *BASIC, *TARGETS],
                       cwd=directory, env=env, stdout=out, check=True)
    digest = hashlib.sha256()
    with graph.open('rb') as f:
        for chunk in iter(lambda: f.read(1048576), b''):
            digest.update(chunk)
    print('Export SHA-256', digest.hexdigest())
    opts = dict(export_file_path=str(graph), use_stdin=False, num_threads=2, stack_size_bytes=268435456,
                permitted_axioms=['propext','Classical.choice','Quot.sound'],
                unpermitted_axiom_hard_error=True, nat_extension=True, string_extension=True,
                pp_declars=TARGETS, pp_options=dict(proofs=False,width=120),
                pp_output_path=str(directory / 'statements.txt'), print_success_message=True)
    (directory / 'config.json').write_text(json.dumps(opts))
    (directory / 'statements.txt').touch()
    report = run([checker, 'config.json'], directory, env)
    require('with no errors' in report, 'Nanoda')
    doc = (directory / 'statements.txt').read_text()
    require(all(n in doc for n in TARGETS), 'Nanoda target names')

def replay(sources, with_nanoda):
    with tempfile.TemporaryDirectory(prefix='descent-') as tmp:
        base = Path(tmp).resolve()
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '2'
        paths = [str(Path(p).resolve()) for p in env.get('LEAN_PATH','').split(os.pathsep) if p]
        env['LEAN_PATH'] = os.pathsep.join([str(base), *paths])
        shutil.copyfile(ROOT / 'lean-toolchain', base / 'lean-toolchain')
        version = run(['lean', '--version'], base, env)
        require('version 4.32.0,' in version, 'Lean version')
        logs = []
        for name, path in sources.items():
            dest = path.relative_to(ROOT / 'src')
            (base / dest).parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(path, base / dest)
            log = run(['lean', '-j2', str(dest), '-o', str(dest.with_suffix('.olean'))], base, env)
            require('sorryAx' not in log and 'declaration uses' not in log, name)
            logs.append(log)
        for name in ('G_plaquettes','gap_of_signal','gap_of_uniform_signal'):
            require("'OneSmallBox." + name + "' depends on axioms: [propext, Classical.choice, Quot.sound]"
                    in logs[-1], name)
        shutil.copyfile(ROOT / 'RejeuDescente.lean', base / 'RejeuDescente.lean')
        report = run(['lean','-j2','--run','RejeuDescente.lean','Mathlib','--',*sources], base, env)
        require('replayed 23 modules, 2855 entries' in report, 'kernel replay')
        if with_nanoda:
            independent(base, env)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    for option in ('check','replay','nanoda'):
        group.add_argument('--' + option, action='store_true')
    args = parser.parse_args()
    sources = check()
    if not args.check:
        replay(sources, args.nanoda)

