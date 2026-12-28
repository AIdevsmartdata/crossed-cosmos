# File formats and definitions

This is a short English version of the specification of kvu3d, interface version 1.4. The program messages call it `SPEC.md`. Where they mention `SPEC 1.1`, `SPEC 1.2` or `SPEC 1.4` they mean the versions of the interface described here:

- 1.1: `--series`, `--voisins`;
- 1.2: adds `--pont`;
- 1.3 and 1.4: add `--locaux` and the section `locaux` of the plan. The archived measurements use 1.4.

## 1. Model

The variables are U_e in SU(2), one for each link e = 1..N, with the normalised Haar measure. The weight is

    exp( sum over p of K[c(p)] P_p ),     P_p = ½ tr( U_e0 U_e1 U_e2 U_e3 ).

A link is a signed non-zero integer. A negative number means the inverse of the matrix. On a lattice the plaquette at x in the plane (i, j) is `[e(x,i), e(x+i,j), -e(x+j,i), -e(x,j)]`. c(p) is the *class* of the plaquette p. K is a table of couplings, one row for each *point* and one column for each class. Couplings may be positive, zero or negative. The four links of a plaquette are distinct. Apart from this the graph is arbitrary: a torus, a torus with a twist, or several boxes glued together.

## 2. Plan (input file, text)

    kvu3d-plan 1
    nliens N                       number of links
    nplaq P                        number of plaquettes
    nclasses C                     number of classes
    npoints Q                      number of points
    plaquettes
    e0 e1 e2 e3 class touched      P lines; class from 0 to C-1; touched = position 0..3 of the link which is integrated exactly, or -1
    points
    K_0 K_1 ... K_(C-1)            Q lines
    locaux n                       optional section: n distinct link numbers, positive, separated by blanks or line ends
    e_1 e_2 ... e_n

The keywords are written as shown. The explanations on the right are not part of the file. Empty lines and lines starting with `#` are ignored. The engine refuses an inconsistent plan (index out of range, link repeated in a plaquette, NaN, wrong number of lines).

## 3. What the engine computes

For each point there are R independent replicas (Markov chains). One step is one sweep of heat bath, then `--nor` sweeps of overrelaxation, colour by colour: two links of the same colour are never in the same plaquette. There is one measurement every `--mesure` steps, after `--therm` steps.

For each class c:

- raw sum O_c = sum of P_p over the plaquettes p of the class;
- integrated sum O\*_c = sum of E[ P_p | all links except the touched link of p ]. If V = sum of K[c(p)] v_p is the field of the touched link q, where P_p = q·v_p, then E[ P_p | … ] = (v_p·V/|V|) I₂(|V|)/I₁(|V|), and 0 if V = 0. For a plaquette without touched link, O\* = O.

O and O\* have the same expectation. O\* has the smaller variance.

## 4. Command line and output files

    kvu3d --plan f --sortie f --repliques R --therm T --pas S --mesure m --nor k --graine s
          --depart froid|chaud|mixte [--series] [--voisins] [--pont file] [--locaux k] [--lot Q'] [--bench]

| Option | Meaning |
|---|---|
| `--plan f`, `--sortie f` | plan to read, text file to write. An existing output is not overwritten, except with `--bench`. |
| `--repliques R` | independent chains per point, an even number |
| `--therm T`, `--pas S`, `--mesure m` | T steps before the measurements, S steps with measurements, one measurement every m steps. M = S/m must be an integer and even. |
| `--nor k` | overrelaxation sweeps after each heat bath sweep |
| `--graine s` | seed, an integer from 0 to 2⁶⁴ − 1 |
| `--depart` | start: `froid` (cold, all links equal to 1), `chaud` (hot, Haar) or `mixte` (replicas 0..R/2−1 cold, R/2..R−1 hot) |
| `--series` | also write the raw sums of every measurement |
| `--voisins` | also write the log-weight differences to the neighbouring points, for every measurement |
| `--pont f` | also write the means which give the ratios of partition functions, with the offsets read in f |
| `--locaux k` | k steps restricted to the local links after each full step. They count in T and S. |
| `--lot n` | number of points treated at a time. By default as many as the memory allows. No influence on the results. |
| `--bench` | measure the speed instead of computing. `--sortie` is then optional. If it is given, the speeds replace this file without a warning, even if it is a finished result. So do not add `--bench` to the command of a finished run. |

Exit codes: 0 success, 1 corrupted computation, 2 option refused, 3 plan or offsets refused, 4 not enough memory, 5 file, 6 card.

Environment: `OMP_NUM_THREADS` sets the number of threads on the processor. `KVU3D_PAQUET` sets the number of copies which advance together. Neither changes a bit of the results.

**Random numbers.** Philox4x32-10. The key is the seed, the counter contains the copy (point·R + replica), the link, the step and the index of the draw. So two points or two replicas never share a draw, whatever the division into batches.

**`f`, text.** First a header with lines `# key = value` (table in README.md). Then for each point:

    point q
    couplages K_0 ... K_(C-1)             couplings
    brut ...                              means of O_0..O_(C-1)
    integre ...                           means of O*_0..O*_(C-1)
    err_brut ...                          standard errors
    err_integre ...
    covariance                            2C lines: covariance matrix of the means for (O_0..O_(C-1), O*_0..O*_(C-1))
    moitie0_brut ... moitie0_err_integre  the same four lines for the first half of the measurements
    moitie1_...                           second half
    froid_...                             replicas with a cold start
    chaud_...                             replicas with a hot start

All errors are computed from the R means of the replicas. They contain the autocorrelation inside each chain, provided that the chains have forgotten their start. All files are written under a name ending in `.partiel` and get their final names at the end, the text file last. So the presence of the text file means that the run was completed.

**Binary files**, little-endian, without header, last index fastest:

| File | Type | Shape | Content |
|---|---|---|---|
| `f.repl.f64` | float64 | [Q][R][2 halves][2: raw, integrated][C] | means per replica |
| `f.series.f32` (`--series`) | float32 | [Q][R][M][C] | raw sums O of each measurement |
| `f.voisins.f32` (`--voisins`) | float32 | [Q][R][M][2: left, right] | log-weight differences Δ of each measurement |
| `f.pont.f64` (`--pont`) | float64 | [Q][R][2 halves][2: left, right] | means of the logistic functions defined below |

**`--voisins`.** Let T be the set of the touched links, and J(x) = 2 I₁(x)/x. After the exact integration of the links of T, the logarithm of the weight at the neighbouring point minus the one at the current point is

    Δ = Σ over e in T of [ log J(|V_e(neighbour)|) − log J(|V_e|) ]  +  Σ over p without a link of T of (K' − K)[c(p)] P_p ,

where V_e is the field of the link e with the couplings of the point named. Left is the point q−1, right the point q+1. Δ is 0 where there is no neighbour. The engine refuses the option if a plaquette contains two links of T.

**`--pont file`.** The file has Q−1 numbers b[q], one per line: fixed approximate values of log Z(q+1) − log Z(q). With g(x) = 1/(1 + exp(−x)) the engine averages

    left  = g(Δ_left + b[q−1])   (0 if q = 0),        right = g(Δ_right − b[q])   (0 if q = Q−1).

For every choice of b,

    Z(q+1)/Z(q) = exp(b[q]) · E_q[right] / E_(q+1)[left].

**`--locaux k`.** After each full step there are k local steps: the same kernels in the same order of colours, but only on the local links. These are the links of the section `locaux` of the plan if there is one, and otherwise all links of the plaquettes whose coupling varies from point to point. All steps count in T, S and m. The step number never repeats, so no random number is used twice.

## 5. Files of the scripts in plans/

- `manifest.json`, one per folder of plans: n, beta, method, and for each path its number j, N, C, Q, the couplings (`k0`, `dk` and the parameters `t` of the points: K = k0 + t·dk), the geometry (`meta`), the number of local links and the SHA-256 of the plan.
- `run.json`, one per run: the SHA-256 of `manifest.json`, `phase` (pilot, main or check), `batch`, and for each path the settings R, T, S, m, k (overrelaxation), `local` (local steps), the seed, the number of link updates and, in the main phase, the SHA-256 of the offsets. In the main phase also `targets` (requested standard errors of α and φ) and the SHA-256 of the report of the pilot.
- `run.sh`: the commands of the engine.
- `*.b`: the offsets of one path, for `--pont`.
- Report of `analyse.py` (JSON). `paths`: for each path the logarithm of the ratio of the two end points (`value`, `se`), the same for each step (`edge_values`), the overlaps, the comparisons between cold and hot starts and between the two halves, and an independent estimate from the mean plaquettes (`integral`; its integration error is not controlled). `sectors`: the lists `names`, `values`, `se`, `jacobian`, `cov`, with the names F, D6, D8, alpha, phi, `short_h` and `cube_h` for w_h/W on the two boxes, and the `checks`. `tests`: α and φ, with `half_bias`, the interval ± 3 standard errors, and `side`. `alarms`: list of the alarms. `ok`: no alarm.
- `allocation.json`, from `budget.py`: the numbers of chains R, the number of updates, the standard errors expected.

`D6` and `D8` are W/Z₀ on the short box and on the cube, also when n is not 4. `F` is log( Z₀(short)⁴ / Z₀(cube)³ ), and α = F + 4 log D6 − 3 log D8.
