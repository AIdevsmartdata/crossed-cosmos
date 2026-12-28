# Plans and analysis

All commands start from the folder kvu3d-1.0.0. Python 3.10 or later with NumPy is enough. The scripts only prepare and read files. The engine runs only when you execute the file `run.sh` which `commands.py` has written.

| Script | Purpose |
|---|---|
| `plan.py` | writes the plans of the eleven paths and `manifest.json` for given n and β (or size) |
| `geometry.py` | the boxes, the twists and the connections of the path F; used by `plan.py` |
| `scale.py` | β as a function of n and of the size s, see [SCALE.md](../SCALE.md) |
| `commands.py` | writes the commands of a pilot or of a main run, with `run.json` and the offsets `*.b` |
| `budget.py` | numbers of chains for given standard errors of α and φ, from the report of a pilot |
| `analyse.py` | checks the outputs of a run and computes α, φ, all w_h/W and their covariance |
| `bennett.py` | Bennett's estimate from the series `--voisins` (pilot) |
| `fixed.py` | the estimate with fixed offsets from the means `--pont` (main run) |
| `sectors.py` | from the eleven logarithms of ratios to α and φ; the checks by closed loops and by the inequalities (6)–(9) of the article |
| `diagnostics.py`, `output_checks.py` | cold against hot starts, first against second half; text files against the means per chain |
| `demi.py` | prepares several points at once. It was used for the plans and the pilots of the sizes 1.9, 1.8, 1.6 and 1.4 |
| `test_*.py` | 40 tests without the engine |

## Options

`--help` lists the options, but explains only some of them, and in French.

`plan.py FOLDER` writes the plans into a new folder:

| Option | Meaning |
|---|---|
| `--n N` | the number n, even, default 4 |
| `--beta B`, `--size S` | the coupling β, or the size s from which β is computed. Default: β = 6.06 |
| `--temporal` | for the path F, list the links of the local steps (see the next section) |
| `--only s0 F` | only some of the paths |
| `--method gauss` | points for a numerical integration, not used for the article |

`commands.py PLANS OUTPUT` writes the commands into a new folder:

| Option | Meaning |
|---|---|
| `--exe FILE` | the engine. Always give it: the default, also in `demi.py`, is a path of the original folder which does not exist here |
| `--phase P` | `pilot` (default), `main`, or `check`. The last one is a pilot run with other random numbers; the test T13 uses it |
| `--steps S` | for a pilot run: number of steps with measurements, even, default 4096 |
| `--locals3 A B C` | for a pilot run: number of local steps after each full step on the paths s0 to s6, on c0 to c2 and on F. Default: 0 0 0 |
| `--batch B` | a number which enters the seeds, default 0. Another number gives other random numbers |
| `--pilot FILE`, `--allocation FILE` | for a main run, required: the report of the pilot run and the output of `budget.py`. The numbers of steps are those of the pilot run |
| `--cap U` | largest number of link updates allowed, for example `1e11`. Required for a main run |
| `--lot N` | points per batch. No influence on the results |
| `--series` | also write the raw sums of every measurement |
| `--spec V` | commands for an older interface of the engine, see [FORMAT.md](../FORMAT.md) |

A pilot run has 32 chains per point and 1024 steps before the measurements. These two numbers are not options. They are the entries `R` and `T` of `PILOT` in `budget.py`.

`budget.py --pilot FILE --alpha A --phi P`: the report of the pilot run and the standard errors wanted, by default 0.0015 and 0.001. Without `--pilot` the script prints a first cost estimate. This needs an output of an early test which is not in this package.

## The plans in this package

| Folder | n | β | Command which writes it |
|---|---|---|---|
| `n4b606_temporel` | 4 | 6.06 | `python3 plans/plan.py FOLDER --n 4 --beta 6.06 --temporal` |
| `demi_temporel/s19/plans` | 4 | 6.3333573… | `python3 plans/plan.py FOLDER --n 4 --size 1.9 --temporal` |
| `demi_temporel/s18/plans` | 4 | 6.6431662… | the same with `--size 1.8` |
| `demi_temporel/s16/plans` | 4 | 7.3804276… | the same with `--size 1.6` |
| `demi_temporel/s14/plans` | 4 | 8.3301090… | the same with `--size 1.4` |
| `nuit/s26` | 4 | 4.8192820… | `python3 plans/plan.py FOLDER --n 4 --size 2.6 --temporal` |
| `nuit/n6s26` | 6 | 6.8695650… | `python3 plans/plan.py FOLDER --n 6 --size 2.6 --temporal` |
| `nuit/phi6` | 6 | 8.7099816… | size 2.0, the paths s0 to s6 only: φ without α |
| `nuit/phi8` | 8 | 11.3933491… | size 2.0, the paths s0 to s6 only: φ without α |
| `n4b606/F.plan` | 4 | 6.06 | the path F without `--temporal`. No measurement used it; the check T8 reads it. |

`--temporal` adds to the plan of F the list of the links in the time direction at the six places where the connections change (768 links for n = 4). The local steps update only these links.

## Points of a path

The parameter t goes from 0 to 1 with u = i/H, i = 0..H: t = ½(1 + sinh(2.5(2u − 1))/sinh 2.5) for the twists and t = ½(1 − cos πu) for F. At n = 4 and β = 6.06, H = 16 and 96. For other values these numbers are multiplied by max(1, β/6.06) and by √(n/4) for the twists, n/4 for F, and rounded up to an even number.

## Rules of the archived runs

They were fixed before the runs.

- Pilot: 32 chains per point, 1024 + 16384 steps, one overrelaxation sweep per step, one measurement per step, and on F eight local steps after each full step. The local steps are counted in the 1024 + 16384 steps, so F has 1935 full steps in all. For n = 6 and n = 8: 4096 + 16384 steps, of which 2276 are full steps on F (F was used for n = 6 only).
- Main run: the same numbers of steps as the pilot run. The numbers of chains are computed by `budget.py` from the pilot: the smallest number of link updates for which the predicted standard errors reach the targets, rounded up to a multiple of 4, at least 32. The offsets are those of the pilot.
- One main run for each point. An unwelcome result is no reason to repeat it.
- An alarm (list in the main README) other than the one on the precision stops the sequence until it is understood. The data are kept.
- Seeds: (((100000001 n + round(10⁶ β))·3 + phase)·100000 + batch)·11 + j, with j = 0..10 for s0..s6, c0..c2, F, phase 0 for pilot, 1 for main run, 2 for tests. `batch` is 1 for the archived pilots and 0 for the main runs; it is recorded in `run.json`. Pilot and main run never share a random number.

The 4096 steps for n = 6 and n = 8 were decided after the main run at β = 6.06 and before any run at n = 6 or n = 8, on the advice of a review of the engine. The commands of such a pilot run are written in this way; the main run takes over the numbers of steps:

```sh
python3 - plans/nuit/n6s26 work/pilot6 --exe bin/kvu3d_cuda_f32 --steps 16384 --locals3 0 0 8 --batch 1 <<'END'
import runpy, sys
sys.path.insert(0, 'plans')
import budget
budget.PILOT['T'] = 4096
runpy.run_path('plans/commands.py', run_name='__main__')
END
```
