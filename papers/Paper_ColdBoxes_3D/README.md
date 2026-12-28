# Eight twisted Wilson partition functions at fixed physical size in three dimensions

- Version 1.1, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730580](https://doi.org/10.5281/zenodo.25730580) (previous version: [10.5281/zenodo.25713843](https://doi.org/10.5281/zenodo.25713843))
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.1. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Changes in version 1.1

Section 1 now credits A. Francescato for earlier reductions of the gap problem to one physical box size under other hypotheses. The theorems and proofs are unchanged.

## Results and scope

In three-dimensional pure SU(2) Wilson theory, we use one periodic reference cube to subtract the same pressure term per lattice site for all eight centre twists. As the lattice spacing 1/β tends to zero, the eight normalised partition functions converge to strictly positive, real analytic functions of the three physical lengths. The convergence is uniform on compact subsets of the positive octant, with error at most C / β^η for η = 10⁻⁸. The proof gives no numerical value for C or for the onset of this bound.

The two limiting twist inequalities hold together at some physical size if and only if the periodic purity P(T) = F₀(2T, 2T, 2T) / F₀(T, 2T, 2T)² reaches at least 0.90 at some possibly different size T. Here F₀ is the limiting periodic partition function. Either condition implies a lower bound of order 1/β on the periodic lattice transfer gap, uniform over sufficiently large square sections of even side at all sufficiently large β.

Whether the Wilson theory reaches 0.90 at any physical size remains open. The gap conclusion is conditional. The paper gives no four-dimensional result, constructs no continuum gauge theory and does not solve the Yang–Mills mass gap problem.

Theorem 1.1 states the convergence result. Theorem 8.1 compares the tests, and Corollary 8.2 gives the conditional gap bound. The spectral application does not require the rate in Theorem 9.1.

## Earlier work

A. R. Cohen announced a periodic limit and, conditional on Theorem 2 of that work, positive limits for twist ratios. E. W. Sussman and L. Alpöge announced related ratio limits under their hypothesis (Hess). Their argument already uses two block sizes. A. Francescato has reductions of the gap problem to one physical box size under other hypotheses. The proof here uses local estimates from the author’s earlier high-temperature paper and is independent of those announcements.

Section 1 discusses earlier periodic criteria by Sussman and Alpöge, A. Francescato, D. Titov and H. Sun. We make no priority claim for the use of a single periodic number or for the threshold.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

## Files and compilation

`cold-boxes-su2-three-dimensions.pdf` is the article. Its main source, `cold-boxes-su2-three-dimensions.tex`, reads ten files from `01_intro.tex` through `10_references.tex`. Keep the eleven source files in one directory and run the following command three times there.

```sh
pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode cold-boxes-su2-three-dimensions.tex
```
