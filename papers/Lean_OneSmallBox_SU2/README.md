# One small box decides the rest: SU(2) lattice gauge theory in three and four dimensions, a Lean 4 package

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0. Zenodo: [10.5281/zenodo.25706991](https://doi.org/10.5281/zenodo.25706991).

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the files.

**In one paragraph.** Lean checks statements of this kind for SU(2) lattice gauge theory with the Wilson action, in dimension four, at a fixed lattice spacing: IF one finite periodic box passes one numerical test at a coupling β, THEN, at the same β, the transfer operator has a gap on every larger section, the mean values have one limit along periodic boxes, and Wilson loops obey an area law. Three tests are allowed. One of them asks how much two opposite sections of the box know about each other. The package also puts together the earlier packages of the author in dimensions three and four, in one build.

## Read this first

* **The tests are hypotheses.** Nothing here shows that a box passes a test at weak coupling. The three statements which would say so are written in `StatementGrand.lean` and are **open**. For the three new tests, the package proves the hypothesis only at β = 0.
* **The lattice spacing is fixed.** There is no continuum limit and no physical mass. **This is not a solution of the Clay problem.**
* **The idea is not new.** That one box can decide the rest was public before, on paper and in Lean. See "Related work".
* At strong coupling, statements of the same kind also hold for the abelian group U(1).

## The main statements (dimension four)

Let β ≥ 0 and let n be a positive multiple of 4. The weight of a field is exp(−β Σ_p (1 − ½ tr U_p)). Suppose that ONE box passes ONE of these tests.

| Test | Hypothesis | Lean |
|---|---|---|
| (R) two boxes | Z(3n/2, 2n, 2n, 2n)⁴ ≤ 1.014 · Z(2n, 2n, 2n, 2n)³ | `RatioTest`, proved by `OneSmallBox.ratioTest` |
| (M) memory | In the box (2n)³ × n, the mutual information of the two sections at the times 0 and n/2 (all spatial links) is at most 0.034 nat | `MemoryTest`, proved by `OneSmallBox.memoryTest` |
| (C) cuts | In the same box, Z(cut once)² ≥ (40/41) · Z(cut twice) · Z(closed). To cut means to give the coupling 0 to the temporal plaquettes between two neighbouring sections; the two cuts are n/2 apart | `SeamsTest`, proved by `OneSmallBox.seamsTest` |

Then, at the same β:

* **(a) Gap.** On every section with even sides at least 2n, the transfer operator has a gap of at least 1/(5n) per time step.
* **(b) One limit.** The mean value of every bounded measurable function of finitely many links has one limit when the four sides of the periodic box tend to infinity, in any way. For functions of the links of a cube [0,d]⁴ the error is explicit on boxes with all sides at least max(260 n, 2d + 1).
* **(c) Area law.** For R, T ≥ 1 the limit ν of the mean of the R × T Wilson loop (half the trace, corner at the origin, plane of the axes 0 and 1) satisfies 0 ≤ ν ≤ exp(−3 R T / (1400 n)²).

`StatementGrand.lean` contains these statements with every definition they need. It uses matrices and imports Mathlib only. **Start there.** `CheckGrand.lean` proves the statements, and proves what the open statements would give.

Test (R) is Theorem 2 of the article [10.5281/zenodo.25703388](https://doi.org/10.5281/zenodo.25703388). Test (M) is Theorem B of the article *How much does a gauge vacuum remember?* ([10.5281/zenodo.25704732](https://doi.org/10.5281/zenodo.25704732)), with the same number 0.034; `OneSmallBox.memoryTestRational` states it again with the fraction 34/1000. Test (C) is in both articles. The conclusions (b) and (c) are not in these articles.

## The parts

| Part | Statements | What it says | Hypotheses |
|---|---|---|---|
| Dimension 4, new | `StatementGrand.lean` | above | one test on one box |
| Dimension 4, earlier file | in `D4/` | The former file `SmallBoxSU2D4.lean` ([10.5281/zenodo.25628341](https://doi.org/10.5281/zenodo.25628341)): the same three conclusions from another test, with sections of sides ≥ 260 s | one test on one box; a form of this test, on the sections 6³ or 8³, is proved for 0 ≤ β ≤ 0.436 |
| Dimension 4, abstract | `Statement4D.lean` | A gap for abstract partition functions which are symmetric in the axes and are traces of powers of a positive operator ([10.5281/zenodo.25703390](https://doi.org/10.5281/zenodo.25703390)) | these two properties, and one or two inequalities |
| Dimension 3 | `Reunis/Statement3D.lean`, `Reunis/StatementLimit.lean` | For SU(2): a gap 1/(12n) on every slice M × M with M ≥ 8n, one limit along even tori, decay of correlations, an area law ([10.5281/zenodo.25701243](https://doi.org/10.5281/zenodo.25701243)) | two inequalities on boxes of one size, one of them with a centre twist |
| Dimension 3, two phases | `Reunis/StatementTwoPhase.lean` | A criterion for two vacua and a gap above them on a short periodic axis ([10.5281/zenodo.25703205](https://doi.org/10.5281/zenodo.25703205)) | inequalities on small boxes, proved at no coupling |
| Electric screening | `Reunis/StatementScreening.lean`, `Reunis/StatementStates.lean` | For ONE periodic time step, spatial dimension d ≥ 2 and β ≥ 1: exponential decay of the correlations of functions which are odd under the inversion of all time links ([10.5281/zenodo.25702142](https://doi.org/10.5281/zenodo.25702142)) | none. It says nothing about even functions, so it is not a mass gap |

The parts of the earlier packages are unchanged, except for `import` lines and for the changes listed in `NOTICE.D4`. If a statement here and its earlier deposit differ in wording, read the Lean text.

## Related work

We make no claim of priority. The package brings no new idea on how one box controls the others; it checks by machine, for SU(2) and in one place, that three tests on one box give the three conclusions.

* **The test on the memory** is close to a test which SYLforge published before us, on 12 December 2026 (repository yang-mills-spectral-tests, `papers/one-box.tex`, Theorem 1): the same two sections of the same box, the threshold 0.029 nat, one even side L ≥ 256, and a gap of at least 0.01/L on every section with sides at least 2L. The bounds between this information and the weight of the leading state are also in texts of N. Abdul-Hadi (repository yang-mills-existence-mass-gap, `paper/slice-revelation.tex`, Lemma 2.1, 15 December 2026) and A. Ursachi (doi:10.5281/zenodo.25677647, Section 641, 27 December 2026).
* **On paper**, one box gives a gap, one limit and an area law in texts of December 2026 by A. Ursachi (doi:10.5281/zenodo.25200391), by the GitHub user DrEli7 (yang-mills-lattice-notes, `notes/purity.tex`) and by SYLforge (yang-mills-spectral-tests, `papers/one-box.tex`), for more groups and often with better constants. In dimension three the closest text is that of E. W. Sussman and L. Alpöge.
* **In Lean**, one box gives a gap in files of I. J. Sessford (doi:10.5281/zenodo.24296197), T. Blackburn (latticedefect/ym_gap), A. Canli (arhancanli/yang-mills-mass-gap), A. Betka (adambetka2/solved-conjectures) and J. C. da Silva Junior (doi:10.5281/zenodo.25508176).
* The growth of the information on a fixed box at large β follows from work of D. Titov and H. Sun (contributions 6454 and 7281 to the OpenRSI Physics Commons).

The lists `Reunis/notices/D4/RELATED.md` and `Reunis/notices/dim3/RELATED.md` give many more works, with what each one states. They were made on 25 December 2026 by language models, which did not check the proofs of the works listed. Some files here contain modified passages of I. J. Sessford's *Entroptics Mass Gap* (Apache-2.0); see the notices.

## Files

| Files | Content |
|---|---|
| `StatementGrand.lean`, `CheckGrand.lean` | the new statements, and their proofs from the folder `Grand` |
| `Grand/` | `Trace` (traces of kernels), `Boites` (SU(2) boxes as traces), `Rapport` (test R and the junction with `D4`), `Memoire`, `Memoire034` and `MemoireMatrices` (test M), `Coutures` and `CouturesMatrices` (test C), `Matrices` (from quaternions to matrices) |
| `D4/`, `NOTICE.D4` | the earlier file in dimension four, in eight modules |
| `OneBox4/`, `Statement4D.lean` | the abstract test in dimension four |
| `Reunis/` | dimension three, two phases, electric screening; `AxiomesTous/` prints the axioms of all final theorems |
| `Reunis/notices/` | licences, notices and lists of related work of the earlier packages |
| `receipts/` | output of the checkers, and `receipts/verify_kernels.sh`, the script which runs them |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib at the revision `5ed2965256430c3649e86755f9576b54eca72435` |

Many names and comments inside the proofs are in French. The statement files are in English.

## Checks

`lake build` builds everything (about 12 minutes on ten cores, after Mathlib). There is no `sorry`, no `native_decide`, and no axiom beyond `propext`, `Classical.choice` and `Quot.sound`.

Three independent checkers accepted these files on 28 December 2026, from a new folder which held the sources only. The output is in `receipts/`.

| Checker | Result |
|---|---|
| Lean 4.34.0 | everything compiles; the 96 final theorems use only the three axioms |
| lean4lean | all 111 modules of the package, 12 249 declarations, no error (Mathlib itself was not replayed) |
| nanoda | the 96 final theorems and everything they depend on, Mathlib included, in four exports: 55 116, 51 883, 48 337 and 54 918 declarations, no error. The counts overlap |
| False theorems | four were slipped in, one of them a real export with one number changed; all were refused |

The checkers say that the proofs prove the statements. They do not say that the statements are the right ones. A language model which had written nothing read the statements against the articles and found no error in the definitions. A reader who finds one is welcome to report it.
