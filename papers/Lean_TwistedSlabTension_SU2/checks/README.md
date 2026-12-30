# What the verification records establish

The records below describe checks completed on 30 December 2026, before this source distribution was assembled. [BUILD.md](../BUILD.md) describes how to run new checks. We compared the 644 original proof sources with the relevant build records. All 85 sources common to both runs have the same digest. The kernel replay program is unchanged.

For this English edition we changed 259 comments in 49 proof modules. We compared the text outside those comments before packaging. The [comment table](comment-edits.json) records the historical and distributed SHA-256 digests of each affected source file and the two digests of each edited comment. Line numbers refer to the original files. The historical build manifests retain their original source hashes. A source comparison cannot replace a Lean replay of this edition.

## Lean kernel

| Run | Slab | Observation dates and total variation |
|---|---:|---:|
| Original run identifier | `062447-8b3c` | `070041-aa32` |
| Build record | [slab/build.json](slab/build.json) | [variation/build.json](variation/build.json) |
| Full local replay log | [slab/replay.txt](slab/replay.txt) | [variation/replay.txt](variation/replay.txt) |
| Successful individual `leanchecker` invocations | [35](slab/leanchecker.txt) | [8](variation/leanchecker.txt) |
| Proof modules compiled from source | 637 | 92 |
| Direct external imports | 38 | 20 |
| Declaration table entries | 11,707 | 1,882 |
| Identical repeated theorem entries | 107 | 9 |
| Unsafe or partial entries excluded by kernel replay | 16 | 10 |
| Entries left for kernel replay | 11,584 | 1,863 |
| Distinct additional proofs included in that count | 2 | 2 |
| Elapsed time, seconds | 1,912.79 | 936.86 |
| Concurrent two-thread workers | 4 | 1 |

The historical runs rebuilt each local graph over an existing set of compiled engine and library imports. These timings exclude preparation of that environment. The two replay methods use the **same official Lean kernel**. The grouped replay imports the external dependencies as its base. It checks new declarations against that base. It does not recursively recheck the precompiled engine. The public source subset for rebuilding the engine is catalogued in [engine.json](engine.json).

[Replay.lean](../tools/Replay.lean) rejects new local axioms and explicit uses of `sorryAx`. When several branches generate the same theorem name, the script requires identical names, types, universe parameters and declaration groups. An identical proof is counted once. A distinct non-self-referential proof of the same type is passed separately to the kernel under a fresh name. The two additional proofs in each run are for `Tension.Telegraph.pathVec.eq_def`. The replay logs identify all entries skipped by the kernel as unsafe or partial.

The reports for [NuitSignTotal](slab/NuitSignTotal.txt), [NuitSignADatesPas](variation/NuitSignADatesPas.txt), [NuitSignADates](variation/NuitSignADates.txt) and [NuitSignATV](variation/NuitSignATV.txt) give the axiom lists of the named declarations. Each uses only `propext`, `Classical.choice` and `Quot.sound`.

The two JSON records are extracts. They include the Lean version, source hashes, dependency lists, object hashes, return codes, timing and log hashes. The field `original_manifest_sha256` identifies the original build manifest. It is not the digest of the public extract. The individual checker summaries reproduce the successful module lines. The recorded individual log digests refer to the full historical logs. Machine-specific paths, compiled objects and general-purpose build logs are omitted.

## Independent check of three statements

The historical Nanoda [result](nanoda/result.txt) reports **126,097 declarations checked without errors**. Its [printed statements and axioms](nanoda/statements.txt) identify these three theorems.

- `TwistedSlab.twisted_slab_spectrum`
- `TwistedSlab.twisted_slab_with_loops`
- `TwistedSlab.twisted_slab_thin_doublet`

The [configuration](nanoda/config.json) uses relative file paths here. It allows only the three axioms above and treats all other axioms as hard errors. The [tool versions](nanoda/tools.txt) are the two recorded revision lines. The historical log gives an export of 1,768,869,933 bytes, 122 seconds for export and 59 seconds for checking. This report does not cover the sign observable or the total variation extension. The lean4lean checker was not run.

**Provenance limit.** The operator attributed the input objects to the slab run `062447-8b3c`. The original tool-version note also carries the different identifier `062807-9ee4`, associated with a separate cached compilation attempt. The original declaration export and its digest are unavailable here. The report therefore cannot establish a byte-for-byte link between that export and a rebuild from this distribution. Run the independent check again and keep the new export digest and build record together.

The historical checks concern formal statements. The interpretation of the definitions, including the twists, the choice of refinements and the order of limits, needs separate mathematical scrutiny.
