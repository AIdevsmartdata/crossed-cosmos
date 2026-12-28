# Switching on the spatial plaquettes: a uniform electric starting point and one conditional inequality for the gap of SU(2) lattice gauge theory in three dimensions

- Version 1.0, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25721459](https://doi.org/10.5281/zenodo.25721459)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

In three and four lattice dimensions the temporal Wilson coupling β stays fixed and the spatial coupling sβ grows from zero to β. For β ≥ 1 and 0 ≤ sβ² ≤ 2^(−105) the physical transfer gap is at least (log 2)/(2⌈100β⌉), uniformly on periodic sections of side 2n with n divisible by four (Theorem 1).

The paper also follows the time at which a test comparing two transfer traces passes. The derivative of its logarithm with respect to log s is a convex average over all excited levels (Proposition 1). In three dimensions any uniform finite upper bound f on this derivative would give an isotropic gap of order at least β^(−1−2f)/(1 + log β) on all sufficiently large even rectangles (Corollary 1).

This bound is a conjecture for the three-dimensional SU(2) Wilson model. It fails for the three-dimensional Villain U(1) model and for a nonlinear plaquette weight, and we do not expect it in four dimensions (Remark 1, Theorem 3). There is no new unconditional gap at isotropic coupling, no continuum construction and no solution of the Yang–Mills mass gap problem.

## Earlier work

A. Canli’s research notes already contain differential control of gaps and of a trace test, a levelwise criterion and the obstruction by a first-order transition, which goes back to A. C. D. van Enter and S. B. Shlosman. Section 1 and Section 5 say what is theirs. The periodic test belongs to a family of criteria of E. W. Sussman and L. Alpöge, A. Francescato and others.

In continuous time, uniform gaps at small magnetic coupling were known on much larger ranges (D. A. Yarotsky, C. Borgs, R. Cooperman and A. E. Petrunina, B. W. Daugherty, G. Ward and S. Ryan, A. R. Cohen). Section 3 compares them with Theorem 1. Some of these works were read only in part or cited through others, and the references say so.

## Files and checks

- `switching-on-spatial-plaquettes-su2.pdf`: the article.
- `source-and-checks.zip`: `latex-source/electric.tex` with its input files, and the folder `checks/`. Run pdfLaTeX three times on the main file.
- `checks/check_constants.py` checks the rational comparisons of Sections 3 to 5 with exact arithmetic. Run `python3 -I check_constants.py`. It needs only the Python standard library and does not check the proofs.
- A separate model run refereed the full text and found no error in the proofs. Its remarks on credits and scope are included. The changed passages were read again.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
