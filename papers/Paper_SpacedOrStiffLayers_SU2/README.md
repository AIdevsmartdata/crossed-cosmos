# Three-dimensional SU(2) lattice gauge theory with widely spaced or stiff spatial layers

- Version 1.0, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25724260](https://doi.org/10.5281/zenodo.25724260)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

In three-dimensional Wilson SU(2) lattice gauge theory every temporal plaquette has coupling β, and a spatial layer of coupling κ occurs every K steps. The paper studies the full physical transfer from one layer to the next, including neutral states.

On periodic squares, K ≥ 128β with β ≥ 1 gives a gap of at least 1/(8β) per fine step, uniformly in κ (Theorem 1). On thin periodic tori with κ of the order of the area, a charged sector closes the full gap, even when both sides diverge (Theorem 2).

For K = 1 and fixed β > 0, assume Theorem 3.1 of the unrefereed OpenAI preprint on the two-dimensional O(4) model. Then the ratio of the second to the first eigenvalue tends to zero as κ → ∞, uniformly on tori with short side at least C log(2 + κ) and on all rectangles with free spatial boundaries (Theorem 3). The constants are not explicit.

In the regime of Theorem 3 the layers decouple. The isotropic theory at weak coupling, where both couplings are equal and large, stays open. There is no continuum limit, no four-dimensional result and no solution of the Yang–Mills mass gap problem.

## Earlier work

Several ingredients appeared independently in December 2026. The mixed-boundary trace test is due to D. Titov, with refinements by H. Sun and X. Huang. L. Geiger and D. Titov found closing charged gaps on thin tori in other regimes. A. Ursachi treats four-dimensional anisotropic models with a stiff coupling and the same O(4) input. Theorem 1 adapts a method of H. Shen. The directional trace argument goes back to the OpenAI text on the Haldane chain, E. W. Sussman and L. Alpöge, and T. Grover, and the relation to lower-dimensional spin systems to B. Durhuus and J. Fröhlich (1980).

Sections 1, 3 and 7 say what is adapted and what is added. Some works were read only as abstracts, and the references say so. We make no claim of priority.

## Files and checks

- `su2-three-dimensions-spaced-or-stiff-layers.pdf`: the article.
- `latex-source.zip`: `latex-source/floors.tex` with its input files. Run pdfLaTeX three times on the main file.
- A separate model run refereed the full text and found no error in the proofs. It compared the exterior law on the torus with an exact enumeration for the quaternion group of order eight. After that report the proof of Theorem 1 was rewritten as nine lemmas and read again by other runs. The proofs are analytic and there is no formal verification.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
