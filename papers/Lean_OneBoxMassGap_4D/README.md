# From a Wilson box to spectral projections in four dimensions — Lean 4 sources

Kévin Rémondière · 30 December 2026 · Version 1.0.0 · Apache License 2.0

Zenodo: [10.5281/zenodo.25790853](https://doi.org/10.5281/zenodo.25790853)

This folder is the content of the deposited archive. Its own notice is ARCHIVE_README.md and its checksums are in ARCHIVE_SHA256SUMS.

**Conditional result.** The required inequality is open even for SU(2). This work does not establish a Yang–Mills mass gap unconditionally or solve the Millennium Prize Problem.

## What must be proved

Fix the gauge data of the October construction, with nonabelian simple real Lie algebra, and a positive kernel penalty. Use the family supplied by Independent.fundedRun, chosen before any extraction. The reciprocal mesh is D_j. The coupling β(j,p) is that of this family at mesh index j and period index p.

Choose a common positive integer b. At arbitrarily large physical periods, find arbitrarily fine successful meshes at **each** such period. Success means that some positive multiple r of four satisfies

    r ≤ 2 b D_j
    Z(3r/2, 2r, 2r, 2r)^4 ≤ 1.01402 Z(2r, 2r, 2r, 2r)^3.

The two partition functions use ordinary periodic Wilson boxes at the same coupling, time first. The spatial side in physical units is bounded by 4b. The integer r can vary. Success at a single cutoff or along a single diagonal of increasing periods and finer meshes is insufficient.

The conclusion holds on one extraction, retaining the construction clauses on its own relativistic theory. The zero-energy projection has rank one. The energy projection on (0, 1/(10b)) vanishes. For some finite integer n the energy projection on [1/(10b), n] is nonzero. We obtain no value of the lowest positive energy, no particle pole and no uniqueness across extractions.

## Statement guide

The declarations in the first three rows are in B2Conclusion.lean, in the YM.Nonperturbative namespace.

| Paper | Lean declaration | Scope |
|---|---|---|
| Prescribed order | funded_box_finite | Requires arbitrarily fine successful meshes at every sufficiently late period in that order. |
| Choice of order | funded_box_finite_cofinal | Requires the two nested subsequences above. Gives one extraction. |
| SU(2) example | su2_box_finite | Uses the specified matrix group and penalty one, with the same open box hypothesis. |
| Exact lattice interpretation | box_iff_partitions and period_tests_iff | Rewrites the test without changing the coupling family. |
| Spectral implication | spectrum_of_one_box and Bridge.from_construction | The abstract statements take reconstruction data as inputs. Specialization to the public witnesses is a separate step. |
| Finite upper edge | live_vacuum and finite_upper_band | The first supplies a nonzero vector orthogonal to the vacuum. The second needs such a vector and the projection statements. |
| Comparison of criteria | Paper only | The examples concern abstract spectra. They imply no ordering of Wilson tests at different sizes. |

## Checks

Lean 4.32.0 compiled and replayed all 66 local modules using the unmodified [October construction](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464) at revision 3456e5e75cf8d4cd558955a5c7638fba2d68f464. OpenAI supplies the Wilson family and its reconstruction. We used the [prebuilt upstream release](https://github.com/scottnarmstrong/yang-mills-informalization/releases/tag/lean-build-3456e5e) after checking its archive hashes. We did not recompile the upstream library from scratch. Compilation and replay use the same kernel. The three combined conclusions report only propext, Classical.choice and Quot.sound.

Nanoda accepted the following overlapping graphs. The counts must not be added.

| Statements | Declarations |
|---|---:|
| spectrum_of_one_box and wilson_bricks | 75,989 |
| Bridge.from_construction | 76,004 |
| finite_upper_band | 48,324 |

Two intentionally invalid controls were rejected. lean4lean (revision 779c51f, built with Lean 4.32.0) accepted the declarations of all 66 local modules, including the specialization to the public witnesses, the derivation of the vector from the centered trace and the combined statement. Like the official replay, this run takes the compiled upstream imports as given. A Nanoda run on the complete graph of the specialization was stopped for lack of memory and gave no verdict, so no independent checker has covered the upstream construction together with our part. The Lean distribution contains the source digests, replay details, notices and verification records.

## Earlier reductions

For the purity tests below P(r) denotes twice the log partition function at time r minus the log partition function at time 2r, with common spatial side 2r. The present test uses time ratio 3/4. The thresholds are not directly comparable.

| Source | Input in the comparison | Scope |
|---|---|---|
| [I. Fedotkin](https://doi.org/10.5281/zenodo.25166286) | P(r) ≤ 1/220 on two nested subsequences | Selected SU(2) phase under the paper's reconstruction hypotheses. |
| [A. Ursachi](https://doi.org/10.5281/zenodo.25410008) | Fitted sides, time fraction tending to 1/10 and a partition ratio with upper limit at most 3/2 | All phases under the word, support and thermal hypotheses. |
| [J. C. da Silva Junior](https://doi.org/10.5281/zenodo.25508176) | P(r) ≤ 0.058 for r ≥ 256 in a bounded physical box | Selected phase. Comparison based on the release description of the relaxed version. |
| [A. Canli](https://github.com/arhancanli/yang-mills-mass-gap/blob/f81981ce12f300b2d2bbd07cade68eb933ec13e2/step-b/release/ContinuumGap/Frequent.lean) | P(r) ≤ 0.058 on two nested subsequences with fixed r/D_j | Reconstructed space with the convergence and covariance data in the sources. |
| [A. L. Ciampolillo](https://doi.org/10.5281/zenodo.25632167) | P(r) ≤ 1/4097 at all sufficiently fine cutoffs of all late volumes with 3 ≤ r ≤ t₀ D_j | All phases under the assumptions described in the release notice. |

We compare statements and have not replayed those authors' proofs. See also [Bhattacharjee et al.](https://github.com/anaxia-research/4Y-M/blob/17104763c6b200a154ea27f18fec4f5540ef1782/mdpi-preprints/OneCubePaper.pdf), [SYLforge](https://github.com/SYLforge/yang-mills-spectral-tests/blob/e58b838e257a447a712aac474d1b63fb23e01940/papers/one-box.tex), [Ohta on finite mass](https://arxiv.org/abs/2612.40437) and the [earlier periodic box test](https://doi.org/10.5281/zenodo.25730235). Section 2 of the paper gives the comparison and discusses the Physics Commons questions. We make no priority claim.

## Files and reproduction

Extract one-box-4d-lean-1.0.0.zip. Follow README.md in the extracted directory. The command python3 -I rejouer.py --check checks the manifest, source hashes and import list without downloading anything. The full compilation requires the pinned upstream imports. See checks/README.md for the checkers and their coverage. The archive includes the Apache licenses and notices. The companion paper is *A one-box inequality implies a mass gap in the four-dimensional Yang–Mills theories constructed from Wilson lattices*, [doi:10.5281/zenodo.25790855](https://doi.org/10.5281/zenodo.25790855).

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
