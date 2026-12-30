#!/usr/bin/env python3
"""Regenerate the Wilson slope table from chain summaries. No simulation runs here."""
import argparse
import collections
import csv
from decimal import Decimal, getcontext
import hashlib
import io
from pathlib import Path
import zipfile


HERE = Path(__file__).resolve().parent
getcontext().prec = 50
INPUTS = {4: 'data/wilson4.txt', 8: 'data/wilson8.txt', 12: 'data/wilson12.txt'}
SOURCE = {4: 'plafond_boite4/tout5.txt', 8: 'pente8/res8.txt', 12: 'pente12/final/res12.txt'}
GRID = {4: tuple(range(60, 241, 10)),
        8: (250, 240, 260, 230, 280, 220, 320, 270),
        12: (240, 246, 252, 258, 266, 278)}
SIMULATOR_SHA256 = '1d1980f1bf5425a77a6fd62fee29106c456b8e3f1a450c6bd840464109798c90'


def check(ok, text):
    if not ok:
        raise ValueError(text)


def beta(k):
    return f'{k / 100:.2f}'


def parse(raw, n):
    lines = raw.decode('ascii').splitlines()
    if n == 8:
        check(lines and lines.pop() == 'FINI', 'Missing completion marker for N=8')
    seen = set()
    rows = collections.defaultdict(list)
    for i, line in enumerate(lines, 1):
        col = line.split()
        error = f'N={n}, row {i}'
        check(len(col) == 9, f'Expected nine fields in {error}')
        t, x, y, z = map(int, col[:4])
        coupling, action, err = map(Decimal, col[4:7])
        sweeps, plaquette = int(col[7]), Decimal(col[8])
        k = round(100 * coupling)
        check(x == y == z == n and k in GRID[n] and coupling * 100 == k, error)
        check(err.is_finite() and err > 0 and abs(plaquette) <= 1, error)
        check(0 < sweeps <= 64 * 4000000 and sweeps % 1024 == 0, error)
        check(abs(action / (6*t*n**3) - plaquette) < Decimal('5.2e-8'), error)
        check(tuple(col) not in seen, f'Duplicate in {error}')
        seen.add(tuple(col))
        if n == 4:
            batch = (i - 1) // 57 + 1
        elif n == 12:
            batch = (i - 1) // 84 + 1
        else:
            batch = 1
        rows[batch, k, t].append((i, action, err, sweeps))
    expected = {}
    if n == 4:
        batches = 5
    elif n == 12:
        batches, extra = divmod(len(lines), 84)
        check(not extra and 1 <= batches <= 3,
              'N=12 must contain one, two or three complete batches of 84 rows')
    else:
        batches = 1
    for b in range(1, batches+1):
        for k in (range(100, 200, 10) if n == 4 and b == 5 else GRID[n]):
            times = (2, 3, 4) if n == 4 and b < 5 else (3*n//4, n)
            for t in times:
                expected[b, k, t] = 7 if n == 12 else 1
    check({key: len(v) for key, v in rows.items()} == expected,
          f'Incomplete, duplicated or misplaced batch at N={n}')
    return rows, batches


def summarize(rows):
    x = [r[1] for r in rows]
    s = [r[2] for r in rows]
    weights = [1 / a**2 for a in s]
    total = sum(weights)
    iv = sum(w*y for w, y in zip(weights, x)) / total
    size = len(x)
    equal = sum(x)/size
    between = None
    if size > 1:
        between = (sum((y - equal)**2 for y in x) / (size*(size-1))).sqrt()
    return (iv, 1/total.sqrt(), equal, between, sum(u**2 for u in s).sqrt()/size)


def slope_error(short, long):
    return (16*short**2 + 9*long**2).sqrt()


def points(n, grouped):
    data = collections.defaultdict(list)
    for (_, k, t), rows in grouped.items():
        data[k, t].extend(rows)
    out = []
    for k in sorted(GRID[n]):
        u, v = data[k, 3*n//4], data[k, n]
        check(len(u) == len(v), 'Unequal sample counts in this design')
        a, c = summarize(u), summarize(v)
        between = slope_error(a[3], c[3]) if len(u) > 1 else None
        slope = (4*a[0]-3*c[0], slope_error(a[1], c[1]),
                 4*a[2]-3*c[2], between, slope_error(a[4], c[4]))
        out.append((k, len(u), *slope))
    d0, d1 = out[0][2], out[1][2]
    first = Decimal(out[1][0] - out[0][0]) / 100
    slope_rate = (d1/d0).ln()/first if 0 < d0 < d1 else 10
    area = Decimal(0) if n == 4 else d0 / slope_rate
    for i, row in enumerate(out):
        if i:
            area += (row[0]-out[i-1][0]) * (row[2]+out[i-1][2]) / 200
        yield (n, *row, area)


def csv_bytes(rows):
    body = io.StringIO(newline='')
    writer = csv.writer(body, lineterminator='\n')
    for row in rows:
        writer.writerow(['' if v is None else format(v, '.12g') if isinstance(v, Decimal)
                         else v for v in row])
    return body.getvalue().encode('ascii')


def plan(n, grouped):
    """Match jobs to a batch and geometry, never to an arbitrary finish order."""
    for (batch, k, t), rows in sorted(grouped.items()):
        candidates = '|'.join(str(r[0]) for r in rows)
        if n == 8:
            jobs = [(1, 1000*t + k, 4100)]
        elif n == 12:
            jobs = [(g, 100000*batch + 1000*g + 10*t + k, 4080) for g in range(1, 8)]
        elif n == 4 and batch <= 4:
            j = (k - 60) // 10
            jobs = [(1, 1000*batch + 3*j + t - 1, 55 if batch == 1 else 230)]
        else:
            jobs = [(1, None, None)]
        for replica, seed, seconds in jobs:
            exact_sweeps = rows[0][3] if len(rows) == 1 else None
            yield [n, t, beta(k), batch, replica, seed, seconds, candidates, exact_sweeps]


def latex(all_points, n12):
    lines = [r'\begin{tabular}{rrrrrrrr}', r'\hline',
             r'$N$ & $\beta$ & $n$ & $\widehat G^\prime_{\rm IV}$ & $s_{\rm block}$ & '
             r'$\widehat G^\prime_{\rm eq}$ & $s_{\rm chain}$ & $\widehat G_{\rm trap}$ \\',
             r'\hline']
    if n12 < 3:
        lines.append(r'\multicolumn{8}{c}{Preliminary data, $N=12$ includes '
                     + f'{n12} of 3 batches' + r'} \\')
    prev = None
    for n, k, count, iv, sigma, eq, between, _, area in all_points:
        if n == 4 and k < 180:
            continue
        if prev is not None and prev != n:
            lines.append(r'\hline')
        spread = '$%.2f$' % between if between is not None else r'--'
        lines.append(r'%d & %.2f & %d & $%.2f$ & %.2f & $%.2f$ & %s & $%.3f$ \\'
                     % (n, k/100, count, iv, sigma, eq, spread, area))
        prev = n
    return ('\n'.join(lines + [r'\hline', r'\end{tabular}', ''])).encode('ascii')


def rebuild(args):
    if args.refresh:
        src = HERE.parents[2] / 'mesures' if args.refresh == 'default' else Path(args.refresh)
        initial = {n: (src / name).read_bytes() for n, name in SOURCE.items()}
    else:
        initial = {n: (HERE / name).read_bytes() for n, name in INPUTS.items()}
    files = {INPUTS[n]: raw for n, raw in initial.items()}
    parsed = {n: parse(raw, n) for n, raw in initial.items()}
    n12 = parsed[12][1]
    if args.require_complete or args.archive:
        check(n12 == 3, 'Only a partial N=12 data set is present')
    seeds = [['N','time_extent','beta','batch','replica','seed','wall_seconds',
              'possible_raw_line_numbers','single_row_sweeps']]
    all_points = []
    for n, (grouped, _) in parsed.items():
        all_points.extend(points(n, grouped))
        seeds.extend(plan(n, grouped))
    known = [r[5] for r in seeds[1:] if r[5] is not None]
    check(len(known) == len(set(known)), 'Unexpected repeated scheduled seed')
    header = ['N','beta','chains_per_extent','slope_iv','se_iv_block','slope_equal',
              'se_equal_between','se_equal_block','G_trap']
    files['summary.csv'] = csv_bytes([header] + [[r[0],beta(r[1]),*r[2:]] for r in all_points])
    first_four = {key:val for key,val in parsed[4][0].items() if key[0] <= 4}
    files['side4_first_four.csv'] = csv_bytes([header] + [
        [r[0], beta(r[1]), *r[2:]] for r in points(4, first_four)])
    check(sum(r[5] is None for r in seeds[1:])==20, 'Unanticipated number of unknown seeds')
    files['jobs.csv'] = csv_bytes(seeds)
    files['table.tex'] = latex(all_points, n12)
    status = 'complete' if n12 == 3 else 'preliminary'
    files['status.txt'] = (f'Wilson data, {status}\n'
                           f'N=12 contains {n12} of 3 scheduled batches.\n'
                           f'The table uses {7*n12} chains per extent and coupling at N=12.\n'
                           'See README.md for the limits of seed provenance and uncertainty estimates.\n').encode()
    for path in ('README.md','su2_4d.c','rebuild.py','fixed_count.c',
                 'data/mixed8.txt','grid12.txt','grid_mixed8.txt','read_grid.py','mixed.c'):
        files[path] = (HERE / path).read_bytes()
    check(hashlib.sha256(files['su2_4d.c']).hexdigest() == SIMULATOR_SHA256,
          'Archived simulator does not match the recorded source digest')
    files['SHA256SUMS'] = ''.join(f'{hashlib.sha256(files[p]).hexdigest()}  {p}\n'
                                  for p in sorted(files)).encode('ascii')
    if args.verify:
        for name, contents in files.items():
            check((HERE / name).read_bytes() == contents, f'Stale or changed file {name}')
    else:
        for name, contents in files.items():
            path = HERE / name
            if not path.exists() or path.read_bytes() != contents:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(contents)
    if args.archive:
        with zipfile.ZipFile(HERE / 'measurements.zip', 'w') as bundle:
            for name in sorted(files):
                member = zipfile.ZipInfo('measurements/' + name, (1980,1,1,0,0,0))
                member.create_system = 3
                member.external_attr = 0o100644 << 16
                bundle.writestr(member, files[name])
    print(f'Wilson data {status}, N=12 batches {n12}/3, {len(all_points)} rows in summary.csv.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument('--refresh', nargs='?', const='default', metavar='DATA_FOLDER',
                        help='Import the original files from a collection folder')
    source.add_argument('--verify', action='store_true', help='Check files without updating them')
    parser.add_argument('--require-complete', action='store_true', help='Require all three N=12 batches')
    parser.add_argument('--archive', action='store_true', help='Create measurements.zip from a complete set')
    rebuild(parser.parse_args())

