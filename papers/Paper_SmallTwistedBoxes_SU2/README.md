# Small twisted boxes in SU(2) lattice gauge theory: long slabs in four dimensions and squares of fixed physical size in three

- Version 1.0, 2026-12-29
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25747985](https://doi.org/10.5281/zenodo.25747985)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

29 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

We consider SU(2) lattice gauge theory with the Wilson action when two directions are short and carry one unit of 't Hooft flux. In four dimensions, with N × N sites in the short plane, the gap of the states without electric flux along the third side is at least 1 − ε times its free value for all β ≥ C(ε)N⁴, uniformly in the length M ≥ 2m(ε)N of this side. This part is self-contained. Its main step is a version on the lattice, with absolute constants, of the theorem of K. Uhlenbeck on gauges for fields of small action. In three dimensions, on an n × n square, the low spectrum tends to that of the free field with twisted momenta whenever n/β → 0, and for each fixed physical size n/β the gap times n stays away from zero when the lattice spacing tends to zero. Both three-dimensional statements are conditional on estimates of two earlier papers of the author that no mathematician has reviewed.

All these bounds come from the flux in a finite plane. This is not the mass gap in infinite volume, it is not the Clay problem, and nothing is said when the short plane becomes large. The four-dimensional regime is nearly free, and the constant C(ε) is enormous. At fixed physical size in four dimensions there is no proof. An appendix states a property of one renormalization step that would give such a bound.

## Earlier work

At a fixed number of sites the four-dimensional gap is due to T. Misumi (arXiv:2612.00849), with an independent proof in the public repository truth-mines. The theorem on fields of small action follows K. Uhlenbeck (1982). B. Yates and A. L. Ciampolillo have related results on the lattice. In three dimensions A. L. Ciampolillo has the free limit without conditions, in a smaller range. What is added is the dependence on N, the constant, the theorem on fields of small action in four dimensions and, in three dimensions, the gap at every fixed physical size. We make no claim of priority. Section 13 of the article gives the details.

## Files and checks

- `small-twisted-boxes-su2-lattice-gauge-theory.pdf`: the article (22 pages).
- `source-and-checks.zip`: `latex-source/` (run pdfLaTeX three times on `small_boxes.tex`) and the folder `checks/`, with 13 Python programs, their recorded outputs and a table of what each one checks. They need numpy, one also needs scipy, and each runs in about ten seconds or less. They work in floating point on small boxes. They are checks, not proofs.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
