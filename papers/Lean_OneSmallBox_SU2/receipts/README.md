# Receipts: three checkers on the package `grand`

Run of 28 December 2026 on a Linux machine, from a new folder holding the sources only. Lean 4.34.0 (commit `293d5d0c`), Mathlib `5ed2965256430c3649e86755f9576b54eca72435`
(already compiled, linked into the folder, no local change). Everything ran on 10 cores (nanoda: 4 threads). The exact files checked are listed with their hashes in `sources.sha256` (111 `.lean` files).
A later change to any of them is not covered.

## Commands

From the package folder, on the machine, after copying the sources to a new folder:

```
bash receipts/verify_kernels.sh            # all steps: build axiomes l4l nanoda temoins
bash receipts/verify_kernels.sh axiomes                                 # one step again
```

The script holds the full command of each step. In short: `lake build`; `lake env lean <file>` for the `#print axioms` files; `lean4lean --verbose <top module name>`;
`lean4export <root module> -- <built-in names> <theorems>` then `nanoda_bin <config>.json` with the permitted axioms `propext`, `Classical.choice`, `Quot.sound` and `unpermitted_axiom_hard_error`.
Tools: lean4lean `d51e8ad`, lean4export `076e8e5`, nanoda `7aa17cf` (0.4.33).

All steps come from one full run.

## Results

| Step | Result | File |
|---|---|---|
| `lake build`, from scratch | code 0, 9056 jobs, 701 s; 0 `sorry` warning; 1340 other warnings (style: unused tactics, deprecated names, unused variables) | `build.txt`, `build.log` |
| `#print axioms` | 100 lines, all `[propext, Classical.choice, Quot.sound]`; 96 different theorems | `axioms.txt`, `axioms_summary.txt` |
| lean4lean | 111 source modules out of 111 replayed, every call code 0, 12249 declarations, about 9 min | `lean4lean.txt` |
| nanoda | four exports, no error (table below), about 3 min with the exports | `nanoda.txt`, `statements_*.txt` |
| false witnesses | all refused | `witnesses.txt` |

The sources contain no `sorry`, `admit`, `native_decide`, `axiom`, `unsafe`, `implemented_by` or `skipKernelTC` as a word. The only hits of the search are 135 lines `set_option maxHeartbeats`
(a time limit for the elaborator, not an assumption): `forbidden_words.txt`.

96 theorems: 63 in dimension 4, 17 in dimension 3, 9 two-phase, 7 screening. `axioms_summary.txt` counts 95 different names, because `CheckStatement.kernelReadsLattice` names one theorem in dimension 3 and another in the two-phase part.

### nanoda

The three former check files share names, so no single Lean environment holds all parts: one export per part. Each export holds the listed theorems and everything they depend on, Mathlib included.

| Export | Theorems | Export lines | Bytes | Declarations checked | Exit code |
|---|---|---|---|---|---|
| Dim4 | 63 | 7 927 278 | 423 445 144 | 55 116 | 0 |
| Dim3 | 17 | 7 467 941 | 400 714 151 | 51 883 | 0 |
| TwoPhase | 9 | 5 993 364 | 322 974 065 | 48 337 | 0 |
| Screening | 7 | 7 684 817 | 411 919 608 | 54 918 | 0 |

The four counts overlap (Mathlib declarations appear in several), so they must not be added. `statements_*.txt` are the theorem statements as printed by nanoda from the export.

### False witnesses (each must be refused)

| Witness | lean4lean | nanoda |
|---|---|---|
| 1. `1 = 2` proved by `sorry` | not run | code 1, unpermitted axiom `sorryAx` |
| 2. `0 = 1` with the proof of `0 = 0`, added without the kernel | code 1, type mismatch | code 101, `assertion failed: self.def_eq(u, v)` |
| 3. "test (R) fails at β = 0" with the proof that it holds, added without the kernel | code 1, type mismatch | code 101, same assertion |
| 4. the real dimension 4 export with one number changed: the proof of `OneSmallBox.memoryTest` replaced by another proof term | not run | code 101, same assertion |

nanoda refuses by stopping on an assertion (code 101); it gives no readable message. lean4lean prints `PANIC ... invalid environment extension` lines while it formats its own error message on witnesses 2 and 3; the refusal itself
(`declaration type mismatch`, code 1) follows them.

## What this does not say

* Three checkers agree that the proofs prove the statements as written in Lean. They say nothing about whether those statements say what one wants: that needs a human reading.
* The tests on a box are hypotheses. No box is shown to pass them at weak coupling. No continuum limit; this is not the Clay problem.
* lean4lean checked the 111 modules of the package against the imported Mathlib, not Mathlib itself. nanoda checked Mathlib only as far as the 96 theorems depend on it, and not the package declarations outside that dependency.
* The exports (about 1.6 GB) stay on the rented machine; their sha256 values are in `nanoda.txt`.
* `CheckFinal.lean` (this folder) is a check file, not part of the package: it gathers the dimension 4 theorems in one environment and adds no proof.
