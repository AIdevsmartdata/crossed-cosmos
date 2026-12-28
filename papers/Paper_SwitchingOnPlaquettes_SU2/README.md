# Switching on the spatial plaquettes: a uniform electric starting point and one conditional inequality for the gap of SU(2) lattice gauge theory in three dimensions

- Version 1.2, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25728166](https://doi.org/10.5281/zenodo.25728166) (previous version: [10.5281/zenodo.25724222](https://doi.org/10.5281/zenodo.25724222))
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.2. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

In three and four lattice dimensions the temporal Wilson coupling β stays fixed and the spatial coupling b = sβ grows from zero. With D = ⌈4 max(1, β)⌉, if D|b| is at most 1/64 in three dimensions or 1/175 in four, the physical transfer gap is at least log(5/4)/D on every periodic section with sides at least two (Theorem 1).

The paper also follows the time at which a test comparing two transfer traces passes. The derivative of its logarithm with respect to log s is a convex average over all excited levels (Proposition 1). In three dimensions any uniform finite upper bound f on this derivative, on sections of side at least 8 max(1, β), would give for β ≥ 1 an isotropic gap of order at least β^(−1−2f)/(1 + log β) on all sufficiently large even rectangles (Corollary 1).

This bound is a conjecture for the three-dimensional SU(2) Wilson model. It fails for the three-dimensional Villain U(1) model and for a nonlinear plaquette weight, and we do not expect it in four dimensions. There is no new unconditional gap at isotropic coupling, no continuum construction and no solution of the Yang–Mills mass gap problem.

## Changes in version 1.2

Version 1.1 conjectured the speed condition (R′) for every multiple n of four. This is false. The new Section 7 proves that on a fixed section three electric flux levels are exponentially small in √β, so that no finite bound can hold there for all large β. The condition is now imposed only for n ≥ 4 max(1, β), which is all the proof of Corollary 1 uses. The theorems and the conclusion of Corollary 1 are unchanged. Version 1.2 also credits D. Bhattacharjee et al., who state a gap on a larger region in four dimensions for β ≤ 1.99 (repository 4Y-M, 25 December 2026). Corollary 2 is now stated for all large n, which its proof already gave.

## Changes in version 1.1

Version 1.0 omitted H. T. Rajabu (Zenodo 24833770, 4 December 2026). In four dimensions, for β ≥ 3/2, Theorem 3.1 there already implies Theorem 1 of version 1.0, with much better constants. Version 1.1 credits that work, adds references to D. Bhattacharjee et al. and H. Huang, and replaces the first theorem by a stronger one with a shorter proof, which compares two closures of a pair of replicas. Compared with Rajabu’s theorem it adds dimension three, sections with sides from two, rectangular sections and β < 3/2, and improves the gap constant from log(8/7) to log(5/4) at the same four-dimensional cutoff. The constants in Corollary 1, the Villain comparison and the nonlinear example are updated. The other theorems are unchanged.

## Earlier work

A. Canli’s research notes already contain differential control of gaps and of a trace test, a levelwise criterion and the obstruction by a first-order transition, which goes back to A. C. D. van Enter and S. B. Shlosman. The periodic test belongs to a family of criteria of E. W. Sussman and L. Alpöge, A. Francescato and others.

In continuous time, uniform gaps at small magnetic coupling were known on larger ranges (D. A. Yarotsky, C. Borgs, R. Cooperman and A. E. Petrunina, B. W. Daugherty, G. Ward and S. Ryan, A. R. Cohen). Some of these works were read only in part or cited through others, and the references say so.

## Files and checks

- `switching-on-spatial-plaquettes-su2.pdf`: the article.
- `source-and-checks.zip`: `latex-source/electric.tex` with its input files, and the folder `checks/`. Run pdfLaTeX three times on the main file.
- `checks/check_constants.py` checks the rational comparisons of Sections 3 to 5 with exact arithmetic. Run `python3 -I check_constants.py`. It needs only the Python standard library and does not check the proofs.
- A fresh model run checked the proof of Proposition 3 line by line, and its remarks are included.
- A separate model run refereed the proof of Theorem 1. It checked the exchange of the two closures exactly on small cases with the groups Z2 and Z3, enumerated the marked paths on small tori, and found no error.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
