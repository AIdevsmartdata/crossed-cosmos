# Reproducing the three-dimensional Wilson gap calculation

Run all commands from this directory. The numerical part requires Bash, GNU core utilities, Python 3, NumPy, SciPy, mpmath and a C++17 compiler with OpenMP. The recorded environment was Linux x86-64, GCC 15.2, Python 3.14.4, NumPy 2.5.5 and SciPy 1.18.1. Use the arithmetic assumptions of the paper. Keep assertions enabled. Use a standard binary64 BLAS and extended precision long double. Leave fast math and flush-to-zero disabled. The program and proof have not received human mathematical review.

## Reading the checks

The numerical manifest covers the programs, data and run logs. The outer archive digest also covers the documentation. The archived batch sources and numerical inputs are unchanged. The script `check26.sh` selects `--chords` by default. The first pair can be checked separately with `python3 -B -I seuil/larger_constants.py 0.040 0.080 4 --full`. The quick replay includes that check.

For a new computation of just the three large batches and a comparison with the archived numerical files, use `bash replay_large.sh` on a suitable second machine. See [REPLAY.md](REPLAY.md) for resources and the meaning of its exit statuses. This is separate from checking the saved tables.

## The interval through 2.75

- `bash reproduce.sh quick` checks the hashed numerical files and redoes all 566 closed-cell comparisons from the enclosed finite data. The first two totals are `TOTAL 0 2.6 0.03639113 0.03801653 PASS 1/24` and `TOTAL 2.6 2.7 0.04409657 0.04943017 PASS 1/24`. The next total is `TOTAL 2.7 2.73 0.04412435 0.04424714 PASS 1/24`. The separate appendix calculation finishes with `Closed interval [2.73,2.75] PASS 1/24`. This checks propagation, the combination of C1 and C2 lists for the extension, and the extra threshold pair, using stored enclosures for the expensive steps.
- `bash reproduce.sh sample` compiles the column program and regenerates the two positive nodes below 0.2 with odd twentieth numerator.
- `bash reproduce.sh upper` regenerates C1 and C2 and redoes the interval calculation. The archive directories contain the exact sources used for each batch, including the original command. The first two sets of cutoffs use the elementary tail bound except at 0.05 and 0.15. The last set and these two nodes use the conditional bound. Use the specified even profile cutoffs only.
- `bash reproduce.sh lower` regenerates the amplitudes for C3 and C4 from fixed dyadic trial polynomials, checks C3 with integer inequalities and compares the three new C4 files. It then redoes the final reduction.
- `bash reproduce.sh all` runs both regenerations and the interval check in a fresh directory. Set aside at least 25 GB of temporary storage and allow time for millions of spin networks. Output directories are kept for inspection. Different BLAS implementations may change the last digits of regenerated matrix bounds. A failed assertion or an incomplete grid cannot certify the interval.

The directory `resultats` contains the reference logs, raw C1 and C2 intervals and C2 Ritz data. For the first 520 cells the four batches ind0, ind01, ind2 and ind26 are combined exactly as in `check26.sh`. Surplus nodes from overlapping batches are omitted. Only the data explicitly named by the command enter the test. The case beta zero is exact. The first extension to 2.7 adds ind30, large and huge. It uses only four nodes from 2.55 to 2.70, with the smaller and larger trial sets combined by rank. The unchanged larger_constants.py is the Section 8 checker of the cited one-size criterion. It verifies the additional pair before use. The main propagation scripts are propagation.py and resserre.py, plus optimum.py and addpair.py for the extension. The ten-part preliminary extension log is marked reference. The first two parts of Appendix A use fourteen parts per flux. The working directories and the checksums of the actual finite tables are recorded in the logs. The French technical notes in `haut`, `bas` and `intervalle` include additional exploratory variants. The authoritative commands are those above. A study mentioned in a technical note need not be included in this minimal distribution.

## Appendix A.2 and A.3

- Run `bash check273.sh` for the six extra cells in Appendix A.2. The upper nodes here come only from full (C1) and huge (C2). The lower calculation uses C3 at 24 and C4b at 18. The latter uses the same fixed input polynomials as C4 at 18 and also includes the second uniform direction.
- Run `bash check275.sh` for the last twenty cells in Appendix A.3. This calculation is separate because the pair (0.046, 0.050) uses a modified argument. The script starts from the same raw data as the preceding check. The module `intervalle/supplement.py` calls `seuil/check_radii.py` on the decimal witnesses in `seuil/radii.txt` before using the pair. The check covers 116 rectangles and the 15 transitions between square sizes. It uses `seuil/independent_intervals.py` from the one-size test with the precision set to 96 bits. The included Apache 2.0 license applies to this reused code. The comparison for this pair uses no root finder. Arithmetic is outward, with exact comparisons. The step from 2.748 to 2.75 uses 52 parts in each flux variable.
- The outputs in `resultats/certificat273.txt` and `resultats/certificat275.txt` record the bounds. A path in an original log can differ from a temporary path in the reproduction script.

## Independent cross-checks

- `bash reproduce.sh cross` checks the two implementations' 60 pairs of intervals at six couplings, using only the supplied finite files. It also reproduces the enclosures compared to Monte Carlo in the paper.
- `bash reproduce.sh b7` builds the earlier implementation at 2.4 in a fresh directory. It changes the absolute input prefix in a temporary copy of c5.py before running the final reduction. The original source is unchanged here. Never use an existing directory of spectra. The historical log in `b7/rejeu_isole.txt` contains both the excluded output and the isolated rerun with the five matching files. The first C5 verdict from the absolute path is invalid for this check.
- At 2.0 the earlier computation stopped at a tail assertion in C3. Only C1 and C2 were retained for the cross-check. At 2.6 the earlier upper bound on alpha exceeded the threshold. Neither result is used as input to the new proof.

The hardware test recorded in `b7/sante.txt` checks consistency of vector arithmetic across the visible logical processors. It cannot establish the correctness of the hardware. This is a computer-assisted bound under stated assumptions for a bounded lattice coupling interval. It does not settle a continuum or four-dimensional mass gap.

## Rectangles and the second machine

Run 'python3 -I VERROU4_R16.py' here to reproduce the additional rational comparisons in Section 7. The two inputs are upper bounds from the table in that section. The expected output is VERROU4_R16.sortie.txt. This small separate check uses only the Python standard library.

The second_cpu directory contains archived log files and hashes from the AMD Ryzen 9 5900X replay of all eight upper-bound batches and all five lower-bound calculations. The installation path prefix and the host name have been replaced by placeholders in the copied logs. File digests and numerical values are unchanged. Only logs are supplied for this machine. Use 'bash reproduce.sh all' for a fresh numerical run. The two machines used the same software stack. Matching results are a hardware cross-check and leave the arithmetic assumptions of the paper in force.

Verify the 213 upper-bound JSON files against the second run by executing '(cd resultats && sha256sum -c ../second_cpu/empreintes_resultats.txt)'. The three C4 file digests occur in second_cpu/journaux/bas_c4*.txt. The two C3 logs there record independent integer comparisons for 2400 and 640 endpoints. The four logs beginning with controle_check contain the repeated interval checks.
