# From a certified gap in three dimensions to a gap in four dimensions with one weakly coupled axis

- Version 1.1, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730483](https://doi.org/10.5281/zenodo.25730483) (previous version: [10.5281/zenodo.25721494](https://doi.org/10.5281/zenodo.25721494))
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.1. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Changes in version 1.1

The abstract and Theorem 1 now say that the proof also uses a criterion of A. Francescato that has not been peer reviewed. The credit to D. Bhattacharjee et al. is more precise. The theorems and proofs are unchanged.

## Results and scope

In periodic four-dimensional SU(2) Wilson lattice gauge theory, plaquettes through one axis have coupling t and the others have coupling b. For 0 ≤ b ≤ 2.75 and 0 ≤ t ≤ 1/1500 the full transfer gap is at least 1/1120 in lattice units, in all four directions, on every section with even sides at least 448 (Theorem 1). Two further rows allow t ≤ 1/940 up to b = 2.75 and t ≤ 1/820 up to b = 2.60.

The theorem depends on the computational assumptions of a three-dimensional certificate (Zenodo 25717783) and on a criterion of A. Francescato that has not been peer reviewed. The input is a bound on the three-dimensional excited trace at one size. Any gauge-invariant SU(2) layer weight, symmetric in the three axes and with positive transfer operators, that passes the trace test strictly at one size opens an interval of t (Proposition 1).

The fourth axis is nearly decoupled. The result does not extend the known isotropic range, gives no continuum limit and does not solve the Yang–Mills mass gap problem.

## Earlier work

On free boxes, H. Shen and A. R. Cohen treat arbitrary couplings in disjoint coordinate pairs when the other couplings are small. Here three orientations form a three-dimensional layer. The passage from a directional trace bound to rectangular sections in three dimensions is due to E. W. Sussman and L. Alpöge, in the quantitative form of A. Francescato. A. Canli reports an isotropic four-dimensional interval through 0.91. Section 1 gives further comparisons and says which works were read only as abstracts.

## Files and checks

- `gap-su2-four-dimensions-one-weak-axis.pdf`: the article.
- `source-and-checks.zip`: `latex-source/axis.tex` with its input files, and the folder `checks/`. Run pdfLaTeX three times on the main file.
- `checks/check_constants.mjs` (JavaScript with BigInt, no dependencies) and `checks/check_constants.py` (Python standard library) are two separately written programs for the same exact comparisons. Run `python3 -I check_constants.py`, or the first one in a recent JavaScript engine, for example `node check_constants.mjs`, and compare with the recorded output. The recorded JavaScript output comes from the V8 engine without the Node command line. They take the bounds of the three-dimensional certificate as inputs and check neither the proofs nor that certificate.
- A separate model run redid the proof by hand, enumerated the edge sets with up to eight edges and found no counterexample in small exact cases. Its minor corrections are included.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
