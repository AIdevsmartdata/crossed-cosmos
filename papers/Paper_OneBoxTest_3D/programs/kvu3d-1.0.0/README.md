# kvu3d 1.0.0

Monte Carlo program for SU(2) lattice gauge theory on an arbitrary graph of plaquettes, with the plans and the analysis of the measurements reported in the article *Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions*.

Author: Kévin Rémondière (ORCID 0009-0008-2443-7166).
Copyright 2026 Kévin Rémondière. Licence: Apache License 2.0 for the code ([LICENSE](LICENSE)), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) for the documentation and the data.

The comments and the documents of this package are in English. The messages of the programs, the names in the source of the engine and the keys of its output files are in French, because the archived files were written that way. The section [French words](#french-words) explains them.

## What is measured, and why

Take a periodic box with sides L₀, L₁, L₂. For κ in {0,1}³ let Z_κ be the partition function of SU(2) gauge theory with the Wilson action at the coupling β, with a twist in the plane orthogonal to the axis i whenever κ_i = 1. Put

    w_h = (1/8) Σ_κ (−1)^(h·κ) Z_κ ,      W = w_000 .

Let n be even. The article compares the *short box* 3n/2 × 2n × 2n with the *cube* 2n × 2n × 2n. The program measures

    α = 4 log W(3n/2, 2n, 2n) − 3 log W(2n, 2n, 2n) ,
    φ = w_010 / W   on the box 3n/2 × 2n × 2n .

Theorem 1 of the article, applied to the Wilson action, says: if W(3n/2,2n,2n)⁴ ≤ 1.026 W(2n,2n,2n)³ and w_010 ≤ W/10 for one even n, then the transfer operator has a gap log(λ₀/λ₁) ≥ 1/(12n) on every square section with even side M ≥ 8n. It is enough that α ≤ 0.0258 and φ ≤ 0.1. The other sufficient pairs are (0.024, 0.105), (0.023, 0.107) and (log 1.02, 0.115). Theorem 7 of the article, whose numerical part is computer-assisted, admits larger pairs: (0.040, 0.080), (0.036, 0.100), (0.034, 0.110), (0.031, 0.120), (0.0297, 0.125), (0.028, 0.130) and (0.026, 0.135).

**A measurement proves neither inequality.** It gives an estimate with a statistical error, and shows at which couplings a proof could be tried.

## Model and conventions

- Weight exp( β Σ_p ε(p) ½ tr U_p ), up to a constant. ε(p) = −1 on the plaquettes of the twist and 1 elsewhere. For κ_i = 1 the plaquettes of the twist are the L_i plaquettes orthogonal to the axis i whose first corner has the coordinate 0 along both axes of the plaquette (a *stack*). The constant cancels in α and φ.
- The first side is the time. Sizes are given as s = 2n√σ, where σ is the string tension in lattice units. [SCALE.md](SCALE.md) explains how β was computed from s.
- The logarithms of the ratios of partition functions come from eleven *paths*. On a path the coupling of some plaquettes changes in small steps from one value to another; the values of the path are called *points*.

| Path | Box | What changes |
|---|---|---|
| s0 to s3 | short | twist 000→010, 010→011, 100→110, 110→111 |
| s4 to s6 | short | twist 000→100, 010→110, 011→111 |
| c0 to c2 | cube | twist 000→100, 100→110, 110→111 |
| F | three cubes → four short boxes | at six places in time the connections of the cubes are replaced by those of the short boxes |

For a twist, the coupling of a stack of plaquettes goes from β to −β. By symmetry the seven paths on the short box give all its Z_κ, and two closed loops remain as a test.

- One link in each plaquette of variable coupling is integrated out exactly. Two integrated links are never in the same plaquette.
- For neighbouring points q and q+1 let Δ be the difference of the logarithms of the weights, and g(x) = 1/(1 + e^(−x)). For every number b

      log(Z_(q+1)/Z_q) = b + log⟨g(Δ − b)⟩_q − log⟨g(b − Δ)⟩_(q+1) .

  This identity of Bennett is exact, so the distance of the points causes no systematic error.
- One step is one sweep of heat bath and one sweep of overrelaxation. On F there are eight additional steps on the links of the connections after each full step.
- A *pilot run* fixes the numbers b and the numbers of chains. One *main run* with other random numbers gives the result. The archived runs use 1024 steps before the measurements (4096 for n = 6 and n = 8) and 16384 steps with measurements. Half of the chains start cold (all links 1), half start hot (random links).
- On F the additional steps are counted in these numbers. For n = 4 only 114 of the 1024 steps and 1821 of the 16384 steps are full steps, for n = 6 only 456 of 4096 and 1820 of 16384. The others change only the links of the connections.

File formats and formulas: [FORMAT.md](FORMAT.md). Scripts and folders of plans: [plans/README.md](plans/README.md).

## Content

| | |
|---|---|
| `src/kvu3d.cpp`, `src/kvu3d.cu` | the engine, one source for processor and card |
| `src/original/kvu3d.cpp` | the same source with its original French comments |
| `plans/` | scripts which write the plans, prepare the runs and analyse them; the plans used |
| `outils/` | `lire.py` reads the output files in Python; `plans_tests.py` writes small test plans |
| `tests/` | checks; their archived reports are in `tests/archive/` and `tests/card/` |
| `tests/ym04_moteur.h` | a second engine, written separately in C before kvu3d, used by the check T4. Copied from another folder of the project, with translated comments. |
| `tests/replay.py` | written for this package: repeats chains of an archived run on a processor |

Beside this folder belong `data/`, the data of the measurements, and `checks/`, a numerical check of the constants in the proofs of Theorems 1 and 5 of the article. `checks/` does not use kvu3d.

**Identity of the code.** The archived runs used the source with French comments. Its SHA-256 is `c46ed986349272c5bd9979c410a66df6cb34f0cac7e9f75fd880f7105968e20f`, and this number stands in the archived test reports. So the untouched file is included as `src/original/kvu3d.cpp`. `src/kvu3d.cpp` differs from it only in the comments. You can check this:

    g++ -w -fpreprocessed -dD -E -P src/kvu3d.cpp | cmp - <(g++ -w -fpreprocessed -dD -E -P src/original/kvu3d.cpp)

This command removes the comments of both files and compares what is left (in bash; no output means equal). The Python scripts were treated in the same way: they have the same syntax tree as the originals, apart from docstrings. The only other changes are in the Makefile: the folder of `ym04_moteur.h` and the default Python.

## Building

Without a graphics card you need g++ (C++17, OpenMP) and make:

    make cpu            # bin/kvu3d_cpu_f32 and bin/kvu3d_cpu_f64

With an NVIDIA card you also need nvcc:

    make cuda           # bin/kvu3d_cuda_f32 and bin/kvu3d_cuda_f64, for the card present
    make cuda ARCH=sm_89     # for example for an RTX 4090

F32 and F64 are the precision of the links. Sums are always in F64. The measurements use F32. The scripts need Python 3.10 or later with NumPy, the tests also need mpmath. Tested with Python 3.14, NumPy 2.5 and mpmath 1.3. Compile again on each machine: the Makefile uses `-march=native`.

## One measurement, from the plans to the numbers

This example takes n = 2, that is the boxes 3×4×4 and 4×4×4, at β = 3. It is far too small to be useful, but it goes through all steps. It needs 5.4·10⁹ link updates: eight minutes on the one processor core where it was tested. More cores help: change `OMP_NUM_THREADS`. The options of the scripts are explained in [plans/README.md](plans/README.md#options).

<!-- example -->
```sh
make cpu
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1

# 1. The plans of the eleven paths
python3 plans/plan.py work/plans --n 2 --beta 3.0 --temporal

# 2. Pilot run: prepare the commands, run them, analyse
python3 plans/commands.py work/plans work/pilot --exe bin/kvu3d_cpu_f32 --steps 256 --locals3 0 0 8 --batch 1
sh work/pilot/run.sh
python3 plans/analyse.py work/plans work/pilot > work/pilot.json

# 3. Numbers of chains for the standard errors wanted for alpha and phi
python3 plans/budget.py --pilot work/pilot.json --alpha 0.08 --phi 0.004 > work/allocation.json

# 4. Main run: offsets fixed by the pilot, other random numbers. --cap: largest number of link updates allowed
python3 plans/commands.py work/plans work/main --exe bin/kvu3d_cpu_f32 --phase main --batch 1 \
    --pilot work/pilot.json --allocation work/allocation.json --cap 1e11
sh work/main/run.sh
python3 plans/analyse.py work/plans work/main > work/main.json

# 5. The numbers
python3 -c "
import json
r = json.load(open('work/main.json'))
print('alarms', r['alarms'])
for name in ('alpha', 'phi'):
    print(name, '= %.5f +- %.5f' % (r['tests'][name]['value'], r['tests'][name]['se']))"
```

We got

    alarms []
    alpha = -0.01775 +- 0.06755
    phi = 0.03546 +- 0.00342

The archived measurements were made in the same way, with

- the plans of the point in place of `work/plans`, for example `plans/n4b606_temporel`;
- `--exe bin/kvu3d_cuda_f32 --steps 16384 --locals3 0 0 8 --batch 1` for the pilot;
- `--exe bin/kvu3d_cuda_f32 --phase main` for the main run, without `--batch`, and the targets for α and φ which are recorded in its `run.json`.

With these options `commands.py` gives back the archived `run.json` of the pilots at β = 6.06, 6.33, 6.64, 7.38 and 8.33 byte for byte, and also `run.json` and the offsets of the main run at β = 6.06. For n = 6 and n = 8 the number of steps before the measurements, 4096, is not an option of `commands.py`; [plans/README.md](plans/README.md#rules-of-the-archived-runs) shows how to set it.

The pilot at β = 6.06 has 3.7·10¹¹ link updates. It took 48 seconds on an RTX 4090, that is 7.7·10⁹ link updates per second. The main run, with 6.3·10¹³ link updates, reached 1.3·10¹⁰. The number `maj_liens_par_s` in the header of an output is higher, 0.9 to 1.1·10¹⁰ in this pilot, because it counts only the time of the steps, without the preparation, the checks and the writing of the files.

`outils/lire.py` prints one output file, or gives its content as NumPy arrays:

    python3 outils/lire.py work/main/s0.out

**Alarms.** `analyse.py` ends with code 2 if there is an alarm. The names are

- `<path>:recouvrement` (overlap): the distributions of two neighbouring points overlap too little (below 0.1 on a scale from 0 to 1/2);
- `<path>:cold_hot`, `<path>:early_late`: cold and hot starts, or the two halves of the measurements, differ by more than 4 standard errors;
- `<path>:raw_minus_cond`: the raw and the integrated sums, which have the same expectation, differ by more than 4 standard errors;
- `cycle_1`, `cycle_2`: a closed loop on the short box does not give zero within 4 standard errors;
- `eq6_…` to `eq9`: an inequality (6)–(9) of the article, which must hold, is violated by more than 4 standard errors;
- `alpha:precision`, `phi:precision`: the standard error is larger than the target of the main run;
- `alpha:half_bias`, `phi:half_bias`: the mean of the results from the cold and from the hot half of the chains differs from the result of all chains by more than 10⁻⁴;
- `alpha:table`, `phi:table`: at n = 4 and β = 6.06, the result differs by more than 3 combined standard errors from earlier unpublished values, 0.0144(14) and 0.0781(3).

The alarms `alpha:…` and `phi:…` are tested only for main runs.

The field `side` of the report compares α ± 3 standard errors with log 1.02 = 0.0198, the constant of an earlier version of the theorem, and φ with 0.1. For the present Theorem 1 compare α with 0.0258, for Theorem 7 use the pairs given at the beginning.

## Recomputing α and φ from the archived data

The commands of this section need the data of the measurements. They belong beside this package, in a folder `data/` with its own README. For each main run you need `run.json`, the eleven files `*.b`, `*.out`, `*.out.repl.f64` and `*.out.pont.f64`, the folder of plans of this point, and Python 3.10 or later with NumPy:

    python3 plans/analyse.py plans/n4b606_temporel ../data/b606/main > again.json

α and φ are in the field `tests`. With the same version of NumPy on the same machine the output is the same byte for byte; this was tested with the example above. With another version of NumPy or on another processor the last digits differ. For the main run at β = 6.06 we found differences below 10⁻¹⁴ in α and φ, and below 10⁻¹¹ in every other number of the report.

A pilot run cannot be recomputed in this way. Its estimate uses the files `*.out.voisins.f32` with all measurements (1.1 gigabytes at β = 6.06), which were not kept. What can be recomputed from the files kept is listed in the README of the data. The main result does not depend on this: it uses only the numbers b and the numbers of chains from the pilot.

## Checks

    make test                                              # T0 to T12 on the processor, three to five minutes on one core
    make test-cuda                                         # the same on the card, compared with the processor
    python3 tests/lancer.py T13                            # on request, six minutes on one core
    python3 -m unittest discover -s plans -p 'test_*.py'   # 40 tests of the plans and of the analysis, without the engine
    python3 tests/mutants.py > mutants.txt                 # deliberate errors, a quarter of an hour

| | Check | Compared with |
|---|---|---|
| T0 | invalid inputs, functions, kernels | mpmath; definitions recomputed with 2 × 2 matrices |
| T1 | single plaquette, couplings from −25 to 40: mean, standard error, whole distribution | exact |
| T2 | tori of dimension 2, untwisted, twisted and in between | exact, sum over characters |
| T3 | zero couplings | exact |
| T4 | tori 4×4×4 and 6×8×8 in dimension 3 | the separate engine `ym04_moteur.h` |
| T5 | plaquettes of a homogeneous torus; stack of the twist moved or deformed | exact symmetries |
| T6 | F32 against F64 | same random numbers |
| T7 | threads, batches, packets, simulated card, and with `--carte` the real card | same bytes |
| T8 | path F at both ends | separate boxes |
| T9 | `--voisins` | exact ratios of partition functions |
| T10 | `--pont`, with right and with wrong offsets | exact ratios of partition functions |
| T11 | `--locaux` | exact in dimension 2; k = 0 and `ym04_moteur.h` in dimension 3 |
| T12 | pilot, allocation, main run, analysis | the scripts of `plans/`, unchanged |
| T13 | φ at n = 4, β = 6.06, from the plans s0 to s6 | an earlier value, 0.0781(3) |

A deviation is refused beyond 4.5 standard errors. The *simulated card* runs the code path of the card on the processor, with the threads in a shuffled order and the memory of the card closed to the host.

With ten times more replicas, `python3 tests/lancer.py --facteur 10`, the check T1 reports one failure in F64: `estimateur intégré exact, sans dispersion : écart maximal 1.2e-13`. This is not an error of the engine. The limit in this check, 5·10⁻¹⁴, was fixed for the usual number of replicas, and the rounding of the plain sum over the replicas grows with their number.

Archived results:

- `tests/archive/lancer.sortie.txt`: this package on a processor, 84 checks, all passed. `make test` writes its own report, `tests/lancer.sortie.txt`. Compare the two with `diff`: we expect differences only in the date, the durations and perhaps some deviations of the size of the rounding. The original folder has one more check in T12, which needs a script outside kvu3d.
- `tests/card/`: the original source on an NVIDIA RTX 4090 (CUDA 12.4), 85 checks T0 to T13, all passed. T7 found the same bytes on the card and on the processor. This run used an earlier version of `tests/lancer.py`, with other settings in T4 and one check less in T5.
- `tests/archive/mutants.sortie.txt`: the original source. Fifteen deliberate errors were put into the engine, one at a time. Each was noticed by at least one check. Error 4, which only one check notices, was repeated with this package, with the same outcome.

What these checks do not show:

- The exact answers are for single plaquettes and for tori of dimension 2. In dimension 3 the comparisons are statistical. T4 would notice an error of about 3·10⁻⁴ in the mean plaquette, not a smaller one.
- They do not show that the chains of a real measurement are long enough. If there were a very slow mode that both cold and hot starts miss, neither the checks nor the standard errors would show it.
- Both engines and all checks were written by language models. An error in the understanding of the definitions which is common to all of them would remain. The formulas in FORMAT.md are there to be compared with the article.

## Reproducibility

At equal precision the same plan, the same options and the same seed give the same output bytes, for any number of threads, any division into batches, and on processor and card. This was checked in F32, the precision of the measurements (T7 and `tests/replay.py`). The archived checks compare no bytes in F64, neither between card and processor nor between numbers of threads or batches. Only the header of the text file differs (command, machine, duration, speed, batches, packets, `ecart_norme_max`), and the reports of `analyse.py`, which copy this header. The kernels use only operations whose rounding is fixed by the standard IEEE 754. This requires the compiler options of the Makefile: no contraction of a·b + c and no fast-math.

`tests/replay.py` uses this. It repeats the first chains of an archived run on a processor and compares all bits of their means. It also needs the folder `data/`:

    python3 tests/replay.py plans/n4b606_temporel ../data/b606/pilot s0

Two chains of s0 and of F at β = 6.06, in the pilot and in the main run, and two chains of one path of each other pilot at n = 4, were repeated in this way on a processor, with the translated source. All bits agreed with the files written by the card.

The plans are part of the input. `plan.py` gives back the plans of this package byte for byte with Python 3.14 and NumPy 2.5. Another version of NumPy may change a last digit of a coupling. Then use the plans of the package. Their SHA-256 are in `manifest.json` and in the header of each output.

## Limits

- The errors are statistical. They are computed from the means of independent chains, so they contain the autocorrelation, but only if the steps before the measurements are enough to forget the start. For n = 4 these are 1024 full steps on the paths s and c, but on F only 114 full steps and 910 additional ones (for n = 6: 4096 full steps, on F 456 and 3640). The comparisons of cold with hot starts and of the two halves test this at the precision of the data. They do not prove it.
- The logarithm of a mean has a bias of order 1/R, where R is the number of chains. The field `half_bias` estimates it by comparing half of the chains with all chains.
- F32 arithmetic changes the result. In T6 the mean plaquette changed by less than 10⁻⁷ over a few steps with the same random numbers. The effect on α was not measured separately.
- Most points have n = 4, that is one lattice spacing for each size. φ was also measured with n = 6 and n = 8 at the size 2.0 (paths s0 to s6 only), and both numbers with n = 6 at the size 2.6. This is a comparison at smaller spacings. Nothing is said about the limit of zero spacing.
- The sizes s use the string tension of the literature. The error of this conversion is discussed in SCALE.md and is not contained in the errors of α and φ.
- The program was run on x86-64 processors under Linux with g++ and on an NVIDIA RTX 4090. Nothing else was tried.

## French words

**Header of the text output**

| Key | Meaning |
|---|---|
| `version`, `arguments` | version of the program, command line |
| `sha256_plan`, `sha256_pont` | SHA-256 of the plan and of the file of offsets |
| `graine` | seed |
| `precision` | precision of the links, F32 or F64 |
| `machine` | processor or card (`Go` = gigabytes, `fil(s)` = threads) |
| `duree_s` | duration in seconds |
| `maj_liens_par_s`, `maj_liens` | link updates per second, number of link updates |
| `Q`, `R`, `M`, `C` | points, chains (replicas) per point, measurements per chain, classes |
| `nliens`, `nplaq`, `plaquettes_par_classe` | links, plaquettes, plaquettes per class |
| `locaux`, `liens_locaux` | local steps after each full step, number of local links |
| `pas_complets`, `pas_locaux` | numbers of full steps and of local steps |
| `couleurs`, `points_par_lot`, `copies_par_paquet` | colours, points per batch, copies per packet |
| `ecart_norme_max` | largest deviation of the squared norm of a link from 1, found at the checks during the run. The moments of these checks depend on the batches and on the machine |

**Body of the text output**: `couplages` couplings, `brut` raw, `integre` integrated, `err_` standard error, `moitie0_`, `moitie1_` first and second half, `froid_` cold, `chaud_` hot.

**Messages**

| French | English |
|---|---|
| `utiliser un dossier neuf` | use a new folder (`plan.py`, `demi.py`) |
| `sortie non vide, utiliser un nouveau dossier` | the output folder is not empty, use a new one (`commands.py`) |
| `production : fournir pilote, allocation et plafond en mises à jour` | a main run needs `--pilot`, `--allocation` and `--cap` |
| `le principal doit reprendre les paramètres du pilote` | a main run takes over the steps of its pilot: leave out `--steps` and `--locals3` |
| `plafond dépassé, besoin de … mises à jour` | more link updates needed than `--cap` allows |
| `pilote incomplet ou alarmes, diagnostic requis` | the pilot is incomplete or has alarms (`budget.py`) |
| `mises à jour prévues, aucune lancée` | link updates planned, none started |
| `octets de sorties binaires prévus` | bytes of binary output planned |
| `mémoire : … par copie, … par point ; libre …` | memory per copy, per point; free |
| `lots : 1 de 13 point(s), … Mo demandés` | batches: 1 of 13 points, … megabytes requested |
| `point 0/49, pas 259/1280, 20.2 %, … reste 91 s` | point, step, percentage done, time left |
| `terminé : … mises à jour de liens en … s ; écart de norme …` | finished: … link updates in … s; deviation of the squared norm |
| `kvu3d : erreur : …` | error |
| `lien corrompu … aucun résultat écrit` | corrupted link, no result written |
| `existe déjà : l'effacer ou choisir un autre nom` | exists already: delete it or choose another name |
| `texte recalculé depuis les moyennes par réplique : écart relatif …` | text recomputed from the means per chain: relative difference |
| `Alarmes` | alarms |
| `ok`, `ECHEC`, `NON FAIT` | passed, failed, not done |
| `bin/temoin_ym04 absent : il faut verifications/ym04_moteur.h` | the program for T4 was not built; the file meant is `tests/ym04_moteur.h` |
| `84 contrôles : 84 réussis, 0 échoués, 0 non faits` | 84 checks: 84 passed, 0 failed, 0 not done |
| `écart maximal … erreurs-types` | largest deviation … standard errors |
| `mêmes octets`, `carte simulée`, `témoin` | same bytes, simulated card, the engine `ym04_moteur.h` ("witness") |
| `RIEN VU` | not noticed (mutants.py) |

The tests also mention `YM04` and `YM18`, internal labels of the project, `SPEC.md` (here FORMAT.md), `LISEZMOI.md` (here README.md), "le texte 1bis" (the article) and "Codex" (see below).

**Names in the source**: `lien` link, `touche` touched link (integrated exactly), `copie` copy (one chain at one point), `replique` replica, `lot` batch, `paquet` packet, `pas` step, `bain` heat bath, `surrelaxation` overrelaxation, `agrafe` staple, `champ` field, `bras` arm of a link in a plaquette, `rang` rank, `tranche` slice, `voisins` neighbours, `pont` bridge (Bennett's method), `decalage` offset, `cumul` accumulator, `cote` side, `moitie`, `demi` half, `racine` square root, `tirage` draw, `essai` trial, `depart` start, `marche` walk, `noyau` kernel, `lancer` launch, `echec` failure, `carte` card, `sortie` output, `raccord` gluing of boxes, `pile` stack of plaquettes.

## How this was made

The code, the tests and the documentation were written and checked by large language models of two companies, under the direction of the author: the engine, its tests and this package by Claude (Anthropic); the scripts in `plans/` and `ym04_moteur.h` by Codex (OpenAI). No human referee has reviewed them. Corrections are welcome.

## References

- C. H. Bennett, *Efficient estimation of free energy differences from Monte Carlo data*, J. Comput. Phys. 22 (1976) 245.
- A. D. Kennedy and B. J. Pendleton, *Improved heatbath method for Monte Carlo calculations in lattice gauge theories*, Phys. Lett. B 156 (1985) 393.
- J. K. Salmon, M. A. Moraes, R. O. Dror and D. E. Shaw, *Parallel random numbers: as easy as 1, 2, 3*, SC '11 (2011).
- A. Athenodorou and M. Teper, *SU(N) gauge theories in 2+1 dimensions: glueball spectra and k-string tensions*, JHEP 02 (2017) 015.
