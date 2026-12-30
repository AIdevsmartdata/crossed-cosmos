# Verification record

## Official Lean kernel

The build used the unmodified public source at commit `3456e5e75cf8d4cd558955a5c7638fba2d68f464`. We verified the prebuilt upstream archive and its two parts against the supplied SHA-256 list and checked the targets with Lake. We did not rebuild the upstream library from scratch. See [the build log](journal.txt) and the [revision list](versions.txt).

All 66 local source files in [the replay order](../recus/replay.modules) were checked with Lean 4.32.0. The archive retains two types of records.

- [Compilation and replay in a clean temporary directory](compiler66.log). The driver used two worker threads. This run checked 80 entries in the build subset, excluding documentation, licensing and the later receipts. The manifest in the distribution covers the complete package. The 66 source hashes are unchanged.
- [Lean kernel replay](../recus/replay.log) over 19 upstream imports. The log accounts for 1,512 collected entries. Two are identical copies of equation theorems. Three generated unsafe recursion helpers were excluded and are named in the log. This replay uses the same kernel as compilation. The object hashes identify the reference run and may change with the build environment.

The [combined declarations](../recus/B2Conclusion.log) report only `propext`, `Classical.choice` and `Quot.sound`. These are assumptions of the proof assistant. They do not discharge the physical hypothesis on the partition functions.

## Independent checker

The three runs below used lean4export and Nanoda. The counts overlap. They must not be added.

| Local module | Checked declarations | Nanoda statements |
|---|---:|---|
| B2Final | 75,989 | [spectrum_of_one_box and wilson_bricks](un/enonces_nanoda.txt) |
| B2Branchement | 76,004 | [Bridge.from_construction](pont/enonces_nanoda.txt) |
| B2BandeFinie | 48,324 | [finite_upper_band](fini/enonces_nanoda.txt) |

The bridge theorem assumes a construction with the displayed clauses. The band lemma assumes a nonzero vector orthogonal to the vacuum and the two projection statements. These three graphs do not cover the combined specialization to the public construction or the derivation of the vector from the centered trace. Those steps are included in the Lean check and in the lean4lean run below. A Nanoda run on the complete graph of the specialization was stopped for lack of memory and gave no verdict.

Each directory contains the statement queries, the Lean and Nanoda outputs, the export digest and the Nanoda configuration. The large export files are omitted. Machine-specific paths in the configurations and logs are replaced by relative paths. For a fresh export, build the local modules in the listed order and make the compiled files available to Lean. Set the current directory to the directory of the corresponding record. With the recorded tools on PATH and the same LEAN_PATH, the commands for the first row are

    leanchecker B2Final
    lean4export B2Final -- $(cat ../builtins.txt) YM.OSGap.spectrum_of_one_box YM.OSGap.wilson_bricks > un.ndjson
    nanoda_bin config.json

For the second and third rows use the module in the table and the target names in the local `Enonce.lean`. Write the export to the file specified by the local configuration. Save fresh output separately before comparing results. The named checks were run against the original build using the same source hashes as the second compilation in a temporary directory.

## lean4lean

[The record](lean4lean.txt) lists one run per local module with lean4lean at revision 779c51f, built with Lean 4.32.0. All 66 modules were accepted. The compiled upstream imports are taken as given, as in the official replay. lean4lean does not restrict axioms. The axiom reports come from Lean. The command for one module, with the same LEAN_PATH and the Lean 4.32.0 toolchain on PATH, is

    lean4lean B2Conclusion

A stored proof of 1 = 1 under the statement 1 = 2 was rejected.

## Negative controls for Nanoda

Two negative controls checked whether Nanoda rejected an unapproved axiom and a mismatched equality proof. The first export was [rejected for the axiom](negative/axiom.log). The second [failed the type equality test](negative/equality.log). The negative controls are separate from the proof graph. No result from another checker is inferred from these tests.
