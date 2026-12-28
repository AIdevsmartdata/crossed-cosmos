#!/usr/bin/env python3
"""Collects the files of the measurements for publication, and checks them.

    python3 collect_data.py SOURCE                 copies the complete points into data/<point>/{pilot,main}/
    python3 collect_data.py SOURCE --pilots-only   also accepts points whose main run is missing (for tests)
    python3 collect_data.py --verify data          recomputes the reports in data/ with plans/analyse.py

SOURCE is the folder of the results: one folder per run, with the report of plans/analyse.py beside it as <folder>.json, and
allocation_<point>.json. The package kvu3d-1.0.0 is expected beside this script (option --kvu3d). Python 3.10 or later; --verify needs NumPy.

A point is complete if its pilot and its main run are complete. A run is complete if run.json, the text files of all
paths, the binary files and the report are there, if the sizes, seeds, plans and offsets agree with run.json, and if the report belongs
to these files. Incomplete points are skipped with a message. Alarms in a report do not stop the copy; they appear in the table.

Every file is copied byte by byte. Nothing at all is written if one file contains an IPv4 address, an e-mail address or
user@host, a domain name, an absolute path, a key, the name of the source folder or a part of this name, or a word given with
--forbid (for example the name of a machine).
Exit codes: 0 done, 1 a file was refused or a check failed, 3 nothing to copy.

Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
import argparse
import hashlib
import json
import math
import mmap
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
IDS = [f's{i}' for i in range(7)] + [f'c{i}' for i in range(3)] + ['F']
# name of the point: folder of the pilot, folder of the plans, size s = 2n a sqrt(sigma) (see SCALE.md)
POINTS = {
    's26': ('pilote_s26', 'plans/nuit/s26', '2.6'),
    'n6s26': ('pilote_n6s26', 'plans/nuit/n6s26', '2.6'),
    'b606': ('pilote606', 'plans/n4b606_temporel', '1.998'),
    'phi6': ('pilote_phi6', 'plans/nuit/phi6', '2.0'),
    'phi8': ('pilote_phi8', 'plans/nuit/phi8', '2.0'),
    's19': ('pilote_s19', 'plans/demi_temporel/s19/plans', '1.9'),
    's18': ('pilote_s18', 'plans/demi_temporel/s18/plans', '1.8'),
    's16': ('pilote_s16', 'plans/demi_temporel/s16/plans', '1.6'),
    's14': ('pilote_s14', 'plans/demi_temporel/s14/plans', '1.4'),
}
BINARY = ('.f64', '.f32')


class Incomplete(Exception):
    pass


class Refused(Exception):
    pass


def digest(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        while block := f.read(1 << 20):
            h.update(block)
    return h.hexdigest()


# ---- Private information ------------------------------------------------------------------------------------------
IPV4 = re.compile(rb'(?<![\d.])(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)(?![\d.])')
TEXT = {
    'an e-mail address or user@host': re.compile(rb'[\w.+-]+@[\w-]+'),
    'a domain name': re.compile(rb'(?i)(?<![\w.-])(?:[a-z0-9-]+\.)+(?:ai|app|cloud|com|dev|edu|eu|fr|gov|host|io|net|org|xyz)(?![\w-])'),
    'an absolute path': re.compile(rb'(?<![\w.*)\]/!-])/[A-Za-z][\w.-]*'),
    'a home folder': re.compile(rb'(?i)/(?:root|home|users|workspace)\b'),
    'a key': re.compile(rb'(?i)PRIVATE KEY|ssh-(?:rsa|dss|ed25519)|api.?key|password'),
}
DATA = {'a home folder': re.compile(rb'/(?:root|home|Users|workspace)\b'), 'a key': re.compile(rb'PRIVATE KEY')}


def scan(path, source_name, forbidden=()):
    """Raises Refused if the file contains private information. The text found is not printed."""
    if path.stat().st_size == 0:
        return
    binary = path.suffix in BINARY
    words = {source_name, *re.split(r'[^A-Za-z0-9]+', source_name)}
    words = [w for w in words if len(w) >= (8 if binary else 4)]
    rules = dict(DATA if binary else TEXT)
    rules['an IPv4 address'] = IPV4
    if words:
        rules['the name of the source folder'] = re.compile(b'|'.join(re.escape(w.encode()) for w in words), re.I)
    if forbidden:
        rules['a word given with --forbid'] = re.compile(b'|'.join(re.escape(w.encode()) for w in forbidden), re.I)
    with path.open('rb') as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as text:
        start = len(b'#!/bin/sh') if text[:9] == b'#!/bin/sh' else 0
        for what, rule in rules.items():
            if found := rule.search(text, start):
                line = text[:found.start()].count(b'\n') + 1
                raise Refused(f'{path.name} in {path.parent.name}: contains {what}' + ('' if binary else f' (line {line})'))


# ---- Is a run complete? -------------------------------------------------------------------------------------------
def need(condition, message):
    if not condition:
        raise Incomplete(message)


def load(path):
    need(path.is_file(), f'no file {path.name}')
    try:
        return json.loads(path.read_text(encoding='utf-8'))
    except ValueError:
        raise Incomplete(f'{path.name} is not complete JSON') from None


def header(path):
    """The lines '# key = value' at the top of an output text of the engine."""
    lines = []
    with path.open(encoding='utf-8') as f:
        for line in f:
            if line.strip() and not line.startswith('#'):
                break
            lines.append(line)
    return ''.join(lines), dict(re.findall(r'(?m)^#\s*(\w+)\s*=\s*(.*?)\s*$', ''.join(lines)))


def run_files(folder, report, phase, plans):
    """Checks one run and returns the list (source file, name in data/). Raises Incomplete."""
    need(folder.is_dir(), f'no folder {folder.name}')
    need(not list(folder.glob('*.partiel')), 'the engine is still writing (*.partiel)')
    run, rep = load(folder / 'run.json'), load(report)
    need(run['phase'] == phase, f"run.json belongs to the phase {run['phase']}")
    manifest = load(plans / 'manifest.json')
    ids = [job['id'] for job in manifest['jobs']]
    need(ids in (IDS, IDS[:7]) and list(run['jobs']) == ids, 'run.json does not contain the paths of the plans')
    need(run['manifest'] == rep['manifest'] == digest(plans / 'manifest.json'), f'other plans than {plans.name} of the package')
    need(rep['phase'] == phase and rep['batch'] == run['batch'] and rep['total'] == run['total'], 'the report belongs to another run')
    need(rep['complete'] and list(rep['paths']) == ids and 'tests' in rep, 'the report is not complete')
    files = [(folder / 'run.json', 'run.json'), (report, 'report.json')]
    if (folder / 'run.sh').is_file():
        files.append((folder / 'run.sh', 'run.sh'))
    for job in manifest['jobs']:
        name, cfg = job['id'], run['jobs'][job['id']]
        q, r, c = job['Q'], cfg['R'], job['C']
        out, wanted = folder / f'{name}.out', {'.repl.f64': 32 * q * r * c}
        need(out.is_file(), f'no file {out.name}')
        text, key = header(out)
        need(key.get('graine') == str(cfg['seed']) and key.get('sha256_plan') == job['sha256'], f'{out.name}: other seed or plan than in run.json')
        need((key.get('Q'), key.get('R'), key.get('maj_liens')) == (str(q), str(r), str(cfg['updates'])), f'{out.name}: other size than in run.json')
        need(rep['paths'][name]['header'] == text, f'{out.name}: the report was made from another file')
        if phase == 'main':
            offsets = folder / f'{name}.b'
            need(offsets.is_file() and digest(offsets) == cfg['b_sha256'] == key.get('sha256_pont'), f'{offsets.name}: missing, or other offsets than used')
            files.append((offsets, offsets.name))
            wanted['.pont.f64'] = 32 * q * r
        files.append((out, out.name))
        for suffix, size in wanted.items():
            data = folder / (out.name + suffix)
            need(data.is_file() and data.stat().st_size == size, f'{data.name}: missing or of wrong size')
            files.append((data, data.name))
    return files, run, rep


# ---- Collection ---------------------------------------------------------------------------------------------------
def pm(test):
    if not test or test.get('value') is None:
        return '–'
    digits = max(0, 1 - math.floor(math.log10(test['se']))) if test['se'] else 5
    return f"{test['value']:.{digits}f} ± {test['se']:.{digits}f}"


def collect(source, out, kvu3d, points, pilots_only=False, forbidden=(), table=POINTS):
    chosen, rows = {}, []
    for point in points:
        pilot, plans, size = table[point]
        got = {}
        for phase, folder in (('pilot', pilot), ('main', f'principal_{point}')):
            try:
                files, run, rep = run_files(source / folder, source / f'{folder}.json', phase, kvu3d / plans)
                if phase == 'main':
                    allocation = load(source / f'allocation_{point}.json')
                    need(allocation['R'] == [x['R'] for x in run['jobs'].values()], f'allocation_{point}.json: other numbers of chains')
                    files.append((source / f'allocation_{point}.json', 'allocation.json'))
                    need(run['pilot_sha256'] == digest(source / f'{pilot}.json'), 'the main run used another report of the pilot')
                got[phase] = files, run, rep
                print(f'{point:5} {phase:5} complete: {len(files)} files, alarms: {", ".join(rep["alarms"]) or "none"}')
            except Incomplete as reason:
                print(f'{point:5} {phase:5} NOT COMPLETE: {reason}')
        if len(got) < 2 and not (pilots_only and 'pilot' in got):
            print(f'{point:5} SKIPPED: a point is copied only if its pilot and its main run are complete')
            continue
        for phase, (files, run, rep) in got.items():
            chosen.update({Path(point) / phase / name: path for path, name in files})
            rows.append((point, phase, plans, size, run, rep))
    if not chosen:
        print('Nothing to copy.')
        return 3
    try:
        for path in chosen.values():
            scan(path, source.name, forbidden)
    except Refused as reason:
        print(f'REFUSED: {reason}. Nothing was written.')
        return 1
    if out.exists() and any(out.iterdir()):
        print(f'REFUSED: the folder {out.name} is not empty. Nothing was written.')
        return 1
    sums = {}
    for name, path in sorted(chosen.items()):
        target = out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
        sums[name.as_posix()] = digest(target)
        if sums[name.as_posix()] != digest(path):
            print(f'The copy of {path.name} differs from the original.')
            return 1
    (out / 'README.md').write_text(readme(rows), encoding='utf-8')
    sums['README.md'] = digest(out / 'README.md')
    (out / 'SHA256SUMS').write_text(''.join(f'{h}  {name}\n' for name, h in sorted(sums.items())), encoding='ascii')
    size = sum((out / x).stat().st_size for x in sums)
    print(f'{len(sums)} files, {size / 1e6:.1f} MB, written to {out.name}/ with SHA256SUMS')
    return 0


README = '''# Data of the measurements

Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Monte Carlo data for the SU(2) lattice gauge theory in three dimensions with the Wilson action, on the boxes 3n/2 × 2n × 2n and
2n × 2n × 2n. The quantities, the method and the limits are described in `kvu3d-1.0.0/README.md`, the file formats in
`kvu3d-1.0.0/FORMAT.md`, the choice of the couplings in `kvu3d-1.0.0/SCALE.md`.

- α = 4 log W(3n/2, 2n, 2n) − 3 log W(2n, 2n, 2n)
- φ = w_010 / W on the box 3n/2 × 2n × 2n

The errors are statistical standard errors, computed from independent chains. A measurement proves no inequality.

{table}

Size s = 2n√σ with the string tension σ in lattice units. Steps: for every chain, without + with measurements. On the path F the local
steps are counted in these numbers; the header of `F.out` gives the numbers of full steps (`pas_complets`) and of local steps
(`pas_locaux`). Targets: the standard errors requested for α and φ before the main run.
The pilot run fixed the offsets and the numbers of chains of the main run. It has other random numbers. **The results are those of
the main runs.** The values of the pilots are given for completeness and are not used in the results.
Alarms have the names given by `plans/analyse.py` (explained in README.md of kvu3d).

## Files

`<point>/pilot/` and `<point>/main/` contain for each of the eleven paths s0..s6, c0..c2, F (at phi6 and phi8 only s0..s6, so that α is not measured):

- `<path>.out`: text output of the engine; its header has the command, the seed and the SHA-256 of the plan;
- `<path>.out.repl.f64`: means for each chain and each half of the measurements;
- `<path>.out.pont.f64` (main runs): means which give the ratios of partition functions;
- `<path>.b` (main runs): the offsets fixed by the pilot;

and for the whole run:

- `run.json`: settings, seeds, SHA-256 of the plans and of the offsets; `run.sh`, if present: the commands;
- `report.json`: output of `plans/analyse.py`, made on the machine of the measurement;
- `allocation.json` (main runs): output of `plans/budget.py`.

`SHA256SUMS` lists all files: `sha256sum -c SHA256SUMS`.

## Recomputing α and φ

Needed: Python 3.10 or later with NumPy, the folder `kvu3d-1.0.0/plans/` (the scripts and the plans of the point) and
`<point>/main/` with run.json, *.b, *.out, *.out.repl.f64 and *.out.pont.f64. From the folder that contains `kvu3d-1.0.0/` and `data/`:

{commands}

Each command prints a report like `report.json`; α and φ are in the field `tests`. The program ends with code 2 if there is an alarm.
The last digits may differ, because they depend on the version of NumPy and on the processor; expect differences below 10⁻¹³ in α and φ.

A pilot cannot be recomputed completely from these files. Its estimate uses the series `<path>.out.voisins.f32` of all measurements
(more than one gigabyte per point), which were not kept. They can be produced again: the command is in the header of each `.out` file, and
the same seed gives the same bytes. From the files kept one can recompute the text files (from `.repl.f64`), the estimate `integral` of
each path, and α and φ from the results of the paths in `report.json`. The main run takes from the pilot only the offsets and the
numbers of chains. They influence its precision, but not the validity of the identity which it uses.

If `collect_data.py` is present, `python3 collect_data.py --verify data` does all this and compares the results with the reports.
A few chains can be repeated on a processor and compared bit by bit, see `kvu3d-1.0.0/tests/replay.py`.
'''


def readme(rows):
    head = ('point', 'run', 'n', 'β', 'size s', 'α', 'φ', 'targets (α, φ)', 'steps', 'link updates', 'seeds', 'alarms')
    lines = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    commands = []
    for point, phase, plans, size, run, rep in rows:
        seeds = [x['seed'] for x in run['jobs'].values()]
        targets = ', '.join('–' if x >= 1 else f'{x:g}' for x in run['targets']) if 'targets' in run else '–'
        steps = ', '.join(f'{a} + {b}' for a, b in sorted({(x['T'], x['S']) for x in run['jobs'].values()}))
        lines.append('| ' + ' | '.join((point, phase, str(run['n']), repr(run['beta']), size, pm(rep['tests'].get('alpha')), pm(rep['tests']['phi']),
                                        targets, steps, f"{run['total']:.4g}", f'{seeds[0]} to {seeds[-1]}', ', '.join(rep['alarms']) or 'none')) + ' |')
        if phase == 'main':
            commands.append(f'    python3 kvu3d-1.0.0/plans/analyse.py kvu3d-1.0.0/{plans} data/{point}/main')
    return README.format(table='\n'.join(lines), commands='\n'.join(commands) or '    (no main run in this folder)')


# ---- Verification -------------------------------------------------------------------------------------------------
def compare(a, b, found, path=''):
    """Counts the values of two reports; found receives (path, a, b) where they differ."""
    if isinstance(a, dict) and isinstance(b, dict) and a.keys() == b.keys():
        return sum(compare(a[k], b[k], found, f'{path}/{k}') for k in a)
    if isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        return sum(compare(x, y, found, f'{path}[{i}]') for i, (x, y) in enumerate(zip(a, b)))
    if a != b:
        found.append((path, a, b))
    return 1


def verify(data, kvu3d, table=POINTS):
    """Recomputes the main reports, and for the pilots the parts which do not need the series of all measurements."""
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(kvu3d / 'plans'))
    import analyse
    import output_checks
    import plan
    wrong = 0
    for name, digest_wanted in (reversed(x.split(maxsplit=1)) for x in (data / 'SHA256SUMS').read_text().splitlines()):
        if digest(data / name) != digest_wanted:
            print(f'{name}: SHA-256 differs')
            wrong += 1
    for point in table:
        for phase in ('pilot', 'main'):
            folder, plans = data / point / phase, kvu3d / table[point][1]
            if not folder.is_dir():
                continue
            old = json.loads((folder / 'report.json').read_text())
            try:
                if phase == 'main':
                    new = analyse.analyse(plans, folder)
                else:
                    run, new, short = json.loads((folder / 'run.json').read_text()), {'paths': {}}, {}
                    for job in plan.read(plans)['jobs']:
                        x, cfg = job['id'], run['jobs'][job['id']]
                        repl = analyse.mapped(folder / f'{x}.out.repl.f64', (job['Q'], cfg['R'], 2, 2, job['C']))
                        new['paths'][x] = dict(header=analyse.header(folder / f'{x}.out', job, cfg), integral=analyse.ti(job, repl),
                                               verified=output_checks.check_text(folder / f'{x}.out', job, repl))
                        short[x] = {k: old['paths'][x][k] for k in new['paths'][x]}
                    new.update(tests=analyse.summarize(run, old['paths'])['tests'])
                    old = dict(paths=short, tests=old['tests'])
            except (OSError, ValueError) as reason:
                print(f'{point} {phase}: NOT ACCEPTED by plans/analyse.py: {reason}')
                wrong += 1
                continue
            found = []
            count = compare(json.loads(json.dumps(new)), old, found)
            worst = max((abs(a - b) for _, a, b in found if isinstance(a, float) and isinstance(b, float)), default=0.)
            other = [p for p, a, b in found if not (isinstance(a, float) and isinstance(b, float))]
            bad = bool(other) or worst > 1e-9
            wrong += bad
            t = new['tests']
            print(f"{point} {phase}: {count} values, {len(found)} not identical, largest difference {worst:.1e}{' DIFFERENT ' + str(other[:3]) if bad else ''}; "
                  f"alpha {t.get('alpha', {}).get('value')!r}, phi {t['phi']['value']!r}, in the report {old['tests'].get('alpha', {}).get('value')!r}, {old['tests']['phi']['value']!r}"
                  + ('' if phase == 'main' else ' (from the values per path in the report; the series of the pilot are not kept)'))
    print('verified' if not wrong else f'{wrong} PROBLEMS')
    return int(bool(wrong))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('source', type=Path, nargs='?', help='folder of the results')
    p.add_argument('--out', type=Path, default=HERE / 'data', help='folder to create, by default data/ beside this script')
    p.add_argument('--kvu3d', type=Path, default=HERE / 'kvu3d-1.0.0', help='folder of the package')
    p.add_argument('--points', nargs='+', choices=POINTS, default=list(POINTS))
    p.add_argument('--pilots-only', action='store_true', help='also copy points whose main run is not complete')
    p.add_argument('--forbid', nargs='+', default=[], metavar='WORD', help='further words which must not occur in any file')
    p.add_argument('--verify', type=Path, metavar='DATA', help='recompute the reports of a collected folder')
    a = p.parse_args()
    if a.verify:
        return verify(a.verify.resolve(), a.kvu3d.resolve())
    if not a.source or not a.source.is_dir():
        p.error('a source folder is required')
    return collect(a.source.resolve(), a.out.resolve(), a.kvu3d.resolve(), a.points, a.pilots_only, a.forbid)


if __name__ == '__main__':
    sys.exit(main())
