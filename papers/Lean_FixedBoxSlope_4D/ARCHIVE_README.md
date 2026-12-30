# A slope criterion at fixed box size for a spectral gap on four-dimensional SU(2) Wilson lattices

[Paper and measurements](https://doi.org/10.5281/zenodo.25796478) · [Lean sources](https://doi.org/10.5281/zenodo.25796476)

Lean 4 sources, version 1.0.0. Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Apache-2.0.

## Scope of the proof

The slope bound in the intermediate regime remains open. This package checks an implication at fixed lattice spacing. It does not derive the input estimates and does not establish a continuum mass gap.

Open [the three final statements](src/DescenteFinale.lean), then the [transfer operator and gap definitions](src/StatementGrand.lean) and [the independently checked signatures](records/nanoda_enonces.txt). All the names below except Descent.Entry are in the OneSmallBox namespace.

* G_plaquettes computes the exact derivative of G with respect to the bare coupling. For a positive multiple n of four, the side is N = 2n. Write Z_s and Z_l for Wilson partition functions of durations 3N/4 and N on the same periodic section N³. Then G = 4 log Z_s − 3 log Z_l. Its derivative is 18 N⁴ times the difference of the mean plaquette half-traces, short minus long. There is no physical hypothesis on the derivative identity.
* R C is [Descent.Entry](src/LogBeta.lean) for G. For every lower bound on n and every lower bound on the coupling there must be a **single pair** meeting both bounds with G at most C. The companion paper discusses a way to supply this input. The code here takes it as a hypothesis.
* [Signal](src/Moyenne.lean) requires one positive lower bound on the weighted derivative for all sufficiently large admissible n and all couplings at least β₀ where log(1.01402) ≤ G ≤ C. The weight is β or 1. Pointwise positivity alone is insufficient.
* gap_of_signal assumes C ≥ log(1.01402), R C and Signal with weight β. At every fixed positive β ≥ β₀, for any lower bound on n, it gives an admissible n with Z_s⁴ ≤ 1.01402 Z_l³ and a transfer gap at least 1/(5n) on all even spatial sections with each side at least 2n. gap_of_uniform_signal uses weight 1 and drops the separate positivity assumption on β.
* [TheoremeA](src/TheoremeA.lean) and [Descente](src/Descente.lean) treat a continuous strictly positive function on the closed interval. [BoiteLarge](src/BoiteLarge.lean) applies the enlarged one-box threshold. The conclusion does not assert uniqueness of all infinite-volume limits, an area law, or a gap uniform as β tends to infinity.

## Checks and reproduction

Python 3.10 or later is sufficient to check files without Lean. Run from the extracted archive.

    python3 -I check.py --check

This compares all 23 modules with the source digests in [the reference compilation](records/compilation.log) and checks the module order and manifest. It does not recompile any proofs.

To rebuild, use a checkout of [Mathlib](https://github.com/leanprover-community/mathlib4/tree/81a5d257c8e410db227a6665ed08f64fea08e997) at revision 81a5d257c8e410db227a6665ed08f64fea08e997, with its dependencies and the Mathlib root module built. This is the pin in the reference toolchain environment. Set DESCENT to the absolute path of this extracted directory. From the Mathlib checkout run

    lake env python3 -I "$DESCENT/check.py" --replay

The driver resolves the Lake search paths before compiling in a temporary directory, using Lean 4.32.0 and two worker threads. A high file descriptor limit may be needed. No continuum construction is imported by the 23 modules. [The official replay](records/replay.txt) used the Lean kernel again, with Mathlib prebuilt. The log accounts for 2,855 entries including one identical copy of an equation theorem and lists four generated unsafe recursion helpers excluded by the replay. The original compilation contains linter warnings. The three final declarations report only propext, Classical.choice and Quot.sound.

For the additional independent kernel check, put lean4export and nanoda_bin on PATH or set EXPORT_LEAN and NANODA_BIN to their absolute paths. The corresponding build environment recorded lean4export 4e7915201d3f9f04470d9eae002fa695f7cdc589 and Nanoda 7aa17cf6d5aca6a298db935f5a317076db2d1e25. Run

    lake env python3 -I "$DESCENT/check.py" --nanoda

This includes compilation and official replay. The [reference Nanoda run](records/nanoda.txt) checked 47,001 declarations in the exported dependency graph for six targets, with the three permitted axioms. The export is regenerated locally. Its [reference digest](records/export.sha256) identifies the original byte stream. It may depend on the build environment. The portable driver reproduces the commands of the recorded run and was prepared afterwards. The original logs refer to the source files, not to an execution of this repackaged driver.

## Credits and review

See [NOTICE](NOTICE), the accompanying notices and [LICENSE](LICENSE). Related work is discussed in the companion paper. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
