# Build and audit guide

Read [README.md](README.md) for the mathematical statements and [checks/README.md](checks/README.md) for the scope of the historical checks. This source distribution includes the local proofs, the required portion of the Wilson Yang–Mills engine and the locked Lake dependency list. It contains no compiled Lean objects. You will need the Lean distribution and the dependencies in the lockfile. A first build typically needs network access to retrieve those dependencies.

## Inventory

| Path | Purpose |
|---|---|
| [proofs/](proofs/) | 644 proof modules, including the 105 permutation-copy modules under `YM/Copies` |
| [engine/](engine/) | 4,688 Lean source files for the required portion of the engine |
| [checks/engine.json](checks/engine.json) | Per-module source hashes and upstream Git blob identifiers where applicable |
| [checks/engine.patch](checks/engine.patch) | Changes to ten upstream Lean files and to the Lake configuration |
| [checks/engine-targets.txt](checks/engine-targets.txt) | 38 direct external imports, including Mathlib |
| [checks/slab/](checks/slab/) | Build record and kernel checks for the 637 modules through `NuitSignTotal` |
| [checks/variation/](checks/variation/) | Separate 92-module check for total variation and observation dates, with 85 shared modules |
| [checks/nanoda/](checks/nanoda/) | Earlier independent checker report for three theorems |
| [tools/](tools/) | Source verification, build, replay and optional independent export |

The package includes the source of the additional engine module `Pane.PetitCote`. The two modified gauge modules and this extra module are counted in the engine, as in the original build graphs. See [NOTICE](NOTICE) for the precise change to the group hypothesis and the attribution of adapted sources. Keep the adjacent change notices, [engine/NOTICE](engine/NOTICE), [engine/THIRD_PARTY.md](engine/THIRD_PARTY.md), [the L7 notices](proofs/YM/Copies/L7/NOTICE_L7.md) and the license files with the sources.

## Verify the files

Use a case-sensitive filesystem with symbolic links, GNU/Linux, Bash, Python 3.11 or newer, Git, and the Lean 4.32.0 toolchain including Lake and `leanchecker`. Start in the directory containing this guide. The following two checks use no Lean installation and do not write files.

```bash
set -euo pipefail
sha256sum --check --quiet SHA256SUMS
python3 -I -B tools/check.py --sources-only
```

The Python check reads the two graphs, follows their imports from their targets, compares the proof hashes and import lists, follows the engine imports, checks all bundled engine source hashes and checks the replay program against the historical records. It also recomputes the Git blob identifiers of the 4,677 unchanged engine files. For the 49 modules with changes to comments, the driver checks the two hashes in [the comment table](checks/comment-edits.json) against the historical manifest and the distributed files, respectively. All other proof sources must match the historical manifest directly. The SHA256SUMS manifest covers every distributed file except itself. For authenticity, obtain its digest separately from the distributor.

## Prepare the engine

Use the included [toolchain](engine/lean-toolchain), [Lake configuration](engine/lakefile.toml) and [lockfile](engine/lake-manifest.json). Mathlib is pinned at `81a5d257c8e410db227a6665ed08f64fea08e997`. The reduced Lake project has no default build target. The following command supplies the target list explicitly. The optional `lake exe cache get` step retrieves the Mathlib build cache. Omit it to build the libraries from source.

```bash
mapfile -t roots < checks/engine-targets.txt
(
  cd engine
  lake env lean --version
  lake exe cache get
  lake build "${roots[@]}"
)
```

The engine is the largest part of a first build. Keep its build tree in place throughout the checks. To control memory use you can set `LEAN_NUM_THREADS` in the subshell before invoking Lake.

## Build and replay the proof modules

Use new output directories on every run. Each worker runs Lean with two threads. Start with one worker on a memory-constrained host. The scripts use the Python standard library.

```bash
python3 -I -B tools/check.py --target slab --jobs 2 --output "$PWD/build-slab"
python3 -I -B tools/check.py --target variation --jobs 2 --output "$PWD/build-variation"
```

For each run, the driver copies the checked sources to a fresh `modules/` tree and links the compiled external dependencies there. It builds in dependency order, checks axiom reports, runs [Replay.lean](tools/Replay.lean) over the complete local graph, then runs `leanchecker` on the recorded selection. A failed stage stops the run. The `logs/` directory holds individual logs and `result.json` records completion, the Lean version and hashes of the objects. The output depends on links to the engine build and its packages. Keep them together.

Each successful `result.json` includes the SHA-256 digests of the original historical manifest, the distributed `build.json` extract, the build driver and the kernel replay program. It records `replay_passed`, the number of replayed modules and the digest of `logs/replay.txt`. Keep that log with the build record.

Compare the target statements and the definitions of their propositions with the Lean sources linked in the [README table](README.md#where-to-start). Compare the axiom lists with the target `.txt` files in the corresponding check directory. Those text files report axiom dependencies only.

Historical object hashes are useful for tracing a particular run. A different build environment can change the bytes of a compiled object. The historical records predate the portable Python drivers. The source-only check has been run on this distribution. Compilation with these new drivers and a fresh export remain to be tested.

## Optional independent check

Supply the two executables separately. The [tool revisions](checks/nanoda/tools.txt) and [configuration](checks/nanoda/config.json) record the historical settings. Use binaries compatible with this Lean version. Replace the illustrative binary paths below. Allow space for a large declaration export.

```bash
python3 -I -B tools/export.py \
  --slab "$PWD/build-slab" \
  --lean4export /path/to/lean4export \
  --nanoda /path/to/nanoda_bin \
  --threads 4 --output "$PWD/check-nanoda"
```

Before exporting, the driver checks the manifest and program digests, the successful replay status and log, and the list of individual checks. It requires the exact set of 637 slab modules and 38 external imports specified by [the slab record](checks/slab/build.json). It verifies each object against the fresh build record. It then exports the three requested spectral and loop theorems and their dependencies, and invokes Nanoda with an allowlist of three axioms.

Retain the generated export, `receipt.json`, `statements.txt`, `request.json` and logs. The receipt includes SHA-256 digests of the build record, export driver, both executables, exported declarations, printed statements, request and `nanoda.log`. Inspect the printed statements and verify their definitions against the sources. A fresh export digest is important for linking a future independent check to its input.

## Key to the source names

The Lean module and declaration names are preserved for comparison with the checked inputs. Some identifiers are French. This edition translates comments, removes drafting labels and clarifies two references. `Nuit` is a historical prefix. Letters A through D group work within a stage. The following terms help navigate the source tree.

| Name or stem | Meaning |
|---|---|
| `Contrats`, `Interface` | Statements, assumptions and common definitions |
| `YM.Copies`, `L7` | Permutation copies and quantitative estimates |
| `Gaz`, `Gas` | Gas expansion and finite-volume estimates |
| `Histoire` | Common refinement history and Laplace estimates |
| `Disque` | Disk estimate, gauge charts and gluing |
| `Bande` | Bands and marked strips |
| `Wilson`, `Mercer` | Wilson link integrals and spectral decomposition of integral kernels |
| `Coupe` | Localization of the action and assembly of the spectral result |
| `Raccord`, `Assembler` | Connecting intermediate results |
| `Aire` | Area upper bound for rectangular Wilson loops |
| `Large` | Uniform smallness of the leading doublet as the initial coupling grows |
| `Sign`, `Dates`, `TV` | Sign observable, observation dates and total variation |
| `Preuve`, `Finale`, `Total` | Proof or final theorem of a stage |
