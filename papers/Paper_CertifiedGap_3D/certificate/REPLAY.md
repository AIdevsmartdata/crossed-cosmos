# Regenerating the three largest upper-bound batches

Use this replay on a second machine to recompute the expensive C1 and C2 data. Run the following command at the root of a fresh extraction of the **calculations** archive, next to `SHA256SUMS` and `reproduce.sh`.

```bash
bash replay_large.sh
```

The script uses the local machine. It makes no network requests and submits no jobs. It first verifies the packaged manifest, then prints the path of a new work directory. All generated files go there. Keep the directory for inspection, including after a failure. The archive itself can be read-only.

## Host and storage

Use the numerical assumptions in the paper and the dependencies in `README.md`. A comparable host is little-endian Linux x86-64 with Bash, GNU core utilities, `hostname`, `g++` with C++17 and OpenMP, and `python3` with NumPy, SciPy and mpmath available in isolated mode. The code checks for a long double with at least 64 significand bits and a maximum exponent of at least 16384. Keep assertions enabled, use binary64 BLAS and disable fast math and flush-to-zero.

Set `TMPDIR` before invoking the script if the default temporary filesystem is small, memory-backed or mounted with `noexec`. Choose an existing writable directory on a filesystem that permits executing locally compiled binaries. Budget 25 GB of free storage. The uncompressed columns of `large` alone take about 10.6 GB. The commands run sequentially, with four or five OpenMP threads and one BLAS thread. Allow several GB of RAM and enough time for three complete batches. The summary records the manifest digest, and `libraries.txt` contains the NumPy and SciPy build configurations.

## Inputs and outputs

Each archived directory `archives/NAME` is staged as `NAME/verifications/YM55/haut` in its own empty work tree. Its unmodified `commande.sh` selects the archived C++ source, copies it to the historical build name `porte1.cpp`, then calls the matching `lot.sh`. Keep the complete beta lists in the original order. The pruning decision can depend on the entire batch.

| Batch | Source | Output | Beta grid | OpenMP threads |
|---|---|---|---|---:|
| `large` | `porte3.cpp` | 8 C2 files, two lists of 341 bounds each | 2.45, 2.5, 2.55, 2.6, 2.65, 2.7, 2.8, 3.0 | 4 |
| `huge` | `porte4.cpp` | 7 C2 files, two lists of 1509 bounds each | 2.55, 2.6, 2.65, 2.7, 2.75, 2.8, 3.0 | 5 |
| `full` | `porte4.cpp` | 14 C1 files, two intervals per file | Same as `huge`, for both `c10` and `c11` | 4 |

The new data and original-format logs are in `NAME/sortie/`. The script stages only the regenerated numerical JSON files for those three batches under `run/resultats/`. The archived copies serve as comparison targets. The script reuses the supplied `ind26`, `ind30`, lower-bound tables and threshold witnesses, then invokes the following checks on the new upper data.

| Script | Interval | Upper batches |
|---|---|---|
| `check27.sh` | [2.6, 2.7] | `ind26`, `ind30`, `large`, `huge` |
| `check273.sh` | [2.7, 2.73] | `huge`, `full` |
| `check275.sh` | [2.73, 2.75] | `huge`, `full` |

Each check builds its own merged tables. The four input hashes for the first check and the seven for each later check are compared with the corresponding `resultats/certificat*.txt` logs. The same beta can deliberately have different merged data across these two groups. Each `check*.log` identifies its temporary directory. This replay covers 46 closed cells above 2.6. For the other 520 cells and the separate lower-bound regeneration, see `README.md`.

## Interpreting the result

Read `comparison.txt` for the file-level comparison and the final totals. The original `lot.sh` hashes the intermediate `B*.bin` arrays before removing them. The replay compares these recorded hashes against the archived logs, then independently hashes the 29 numerical JSON files against both the run logs and the packaged manifest. The source, state enumeration, orbit and permutation files must match where applicable. Host names, timestamps, elapsed times, generated directory names and the executable digest may change. The archived compiler command includes `-march=native`.

* **Exit 0, MATCH.** All requested numerical and structural hashes match, and all three interval checks pass. This does not independently validate the mathematical proof or the hardware.
* **Exit 3, REVIEW REQUIRED.** All three interval checks pass with the new files, but at least one column, numerical JSON or merged-table digest differs. The summary gives the old and new SHA-256 digests. For each changed raw JSON it also reports whether the decimal values changed, the number of changed entries and the largest absolute difference with its zero-based position. Different compiler targets, BLAS summation orders or trial directions from the eigensolver can affect numerical output. The script applies no tolerance and makes no automatic attribution to rounding. C1 intervals must overlap. C2 entries are lower bounds, so their differences require separate review. Preserve both sets of results.
* **Other nonzero exit.** The replay did not complete successfully. Check the first failing command or integrity check. Missing data, changed structural files, disjoint C1 intervals, failed assertions and failed interval tests are errors.

To recheck the new raw files later, run `sha256sum -c ../regenerated.sha256` from the retained work directory's `run/` subdirectory. This last command checks only the retained data against their new digests.

## Earlier single-coupling comparison

The original final script at beta = 2.4 read an absolute path, which allowed an unrelated input file into the first comparison. That result was discarded. Redirecting the data directory to just the five freshly generated files gave alpha <= 0.020632 and phi <= 0.021118. This check is outside the interval proof. The independent program used for the interval proof takes no numerical input from this earlier comparison.
