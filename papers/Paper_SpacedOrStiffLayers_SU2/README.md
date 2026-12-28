# Three-dimensional SU(2) lattice gauge theory with widely spaced or stiff spatial layers

- Version 1.2, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25731301](https://doi.org/10.5281/zenodo.25731301) (previous version: [10.5281/zenodo.25729785](https://doi.org/10.5281/zenodo.25729785))
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.2. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Changes in version 1.2

Theorem 3 no longer has a hypothesis. Version 1.1 assumed exponential decay of the spin two-point function of the two-dimensional O(4) model on tori, which it proved for β ≤ 1.49. This decay is now checked in Lean for every β > 0 (Zenodo 25731245), by an extension of OpenAI's formal proof for free subgraphs. The rest of the proof is not formalized. The conclusions of Theorem 3 and the other theorems are unchanged.

## Changes in version 1.1

Theorem 3 needs a weaker hypothesis. Version 1.0 assumed Theorem 3.1 of an unrefereed OpenAI preprint on the two-dimensional O(4) model. Version 1.1 assumes only that the spin two-point function of that model decays exponentially on tori, uniformly over couplings in [0, β]. The paper proves this for β ≤ 1.49, where Theorem 3 now holds without hypothesis. For larger β two unrefereed OpenAI preprints announce it by two different methods, and for free subgraphs OpenAI also provides a Lean proof. A new appendix derives the decay of all local observables from this property. It rewrites an argument of the first preprint. The conclusions of Theorem 3 and the other theorems are unchanged.

## Results and scope

In three-dimensional Wilson SU(2) lattice gauge theory every temporal plaquette has coupling β, and a spatial layer of coupling κ occurs every K steps. The paper studies the full physical transfer from one layer to the next, including neutral states.

On periodic squares, K ≥ 128β with β ≥ 1 gives a gap of at least 1/(8β) per fine step, uniformly in κ (Theorem 1). On thin periodic tori with κ of the order of the area, a charged sector closes the full gap, even when both sides diverge (Theorem 2).

For K = 1 and every fixed β > 0, the ratio of the second to the first eigenvalue tends to zero as κ → ∞, uniformly on tori with short side at least C(β) log(2 + κ) and on all rectangles with free spatial boundaries (Theorem 3). The constants are not explicit. The proof uses exponential decay of the spin two-point function of the two-dimensional O(4) model on tori. OpenAI proved it on free subgraphs, with a Lean formalization, and a companion package extends the Lean proof to tori (Zenodo 25731245). For β ≤ 1.49 the paper also gives a short direct proof.

In the regime of Theorem 3 the layers decouple. The isotropic theory at weak coupling, where both couplings are equal and large, stays open. There is no continuum limit, no four-dimensional result and no solution of the Yang–Mills mass gap problem.

## Earlier work

Several ingredients appeared independently in December 2026. The mixed-boundary trace test is due to D. Titov, with refinements by H. Sun and X. Huang. L. Geiger and D. Titov found closing charged gaps on thin tori in other regimes. A. Ursachi treats four-dimensional anisotropic models with a stiff coupling and an O(4) input. K. R. Ito, T. Kugo and H. Tamura (1997) already had the threshold used for β ≤ 1.49, for equal couplings and free boundaries. Theorem 1 adapts a method of H. Shen. The directional trace argument goes back to the OpenAI text on the Haldane chain, E. W. Sussman and L. Alpöge, and T. Grover, and the relation to lower-dimensional spin systems to B. Durhuus and J. Fröhlich (1980).

Sections 1, 3 and 7 say what is adapted and what is added. Some works were read only as abstracts, and the references say so. We make no claim of priority.

## Files and checks

- `su2-three-dimensions-spaced-or-stiff-layers.pdf`: the article.
- `latex-source.zip`: `latex-source/floors.tex` with its input files. Run pdfLaTeX three times on the main file.
- A separate model run refereed the full text and found no error in the proofs. It compared the exterior law on the torus with an exact enumeration for the quaternion group of order eight. After that report the proof of Theorem 1 was rewritten as nine lemmas and read again by other runs. For version 1.1 two further runs checked the new section and the appendix line by line and compared all statements with version 1.0. Their remarks are included. The proofs are analytic. Only the decay of the O(4) model on tori is checked in Lean.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
