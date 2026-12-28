# What a proof of the mass gap of SU(2) lattice gauge theory in three dimensions has to use: adding, removing and modulating plaquettes

- Version 1.2, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730623](https://doi.org/10.5281/zenodo.25730623) (previous version: [10.5281/zenodo.25716663](https://doi.org/10.5281/zenodo.25716663))
- Licence: CC BY 4.0

Changes in version 1.2. The abstract is more precise: the layer of Section 7 stays ordered at arbitrarily large distances, and the last remark on scope concerns the Wilson weight. The theorems and proofs are unchanged.

Changes in version 1.1. The section on prior work now credits A. Canli for related obstructions in four dimensions and cites the first-order transition for nonlinear plaquette actions proved by A. C. D. van Enter and S. B. Shlosman. The theorems, proofs, numerical data and programs are unchanged.

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

## Result

The article proves no mass gap. It studies four kinds of argument for a gap of the order 1/β of SU(2) lattice gauge theory in dimension three. The examples test the uniformity of specific estimates under changes of couplings, added variables and prescribed boundary conditions.

- **Adding cells** (Section 4). Gauge theory with any closed subgroup of SU(2) that contains −1, for example U(1), is a limit of SU(2) theories in which further SU(2) variables are coupled by cells with positive couplings. Closed inequalities for fixed continuous gauge-invariant observables which hold uniformly under these additions pass to U(1). For U(1) with the Villain weight and β ≥ 10 a finite-volume test for a gap fails on all boxes up to the size e^(β/3).
- **Removing plaquettes** (Section 5). There is a set of plaquettes of Z³ on which the SU(2) theory at the coupling B has a correlation length of at least exp((2π/√15 − o(1)) √(B log B)). For U(1) on the same set it is at most √(B² + 1/4).
- **Modulating the couplings** (Section 6). SU(2) theories on Z³ with non-negative periodic couplings, all symmetries of a cubic lattice and reflection positivity have the Z₂ gauge theory as a limit, at every coupling including the critical one. Taking the approximation on each fixed free box rules out a common rate of exponential decay across boxes and couplings for local neutral functions, even when the coarse plaquette traces have a common positive lower bound on their variances along the approximation.
- **One layer at a time** (Section 7). There are pairs of parallel planes whose plaquettes cost only O(β⁻²) and between which the layer of links stays ordered at arbitrarily large distances.

Section 8 says which strategies are excluded and which are not.

## What is not proved

No gap, and no statement about the theory with the Wilson weight and one coupling on all plaquettes of Z³. The results exclude certain uniform estimates and the proofs that rest on them. They do not show that the gap is small. The variables added in Section 4 are not links of Z³. The failure of the test for U(1) is proved for the Villain weight, not for the Wilson weight. Section 5 contains no upper bound for the correlation length. Section 7 gives no estimate of the probability of such planes. We do not claim priority for any statement.

## Files

- `what-a-proof-of-the-gap-has-to-use.pdf` is the article.
- `what-a-proof-of-the-gap-has-to-use.tex` is the master file. It reads the files `01_introduction.tex` to `11_references.tex`.
- `what-a-proof-of-the-gap-has-to-use-single-file.tex` is the same text in a single file.
- `programs/` contains the programs and their outputs. `programs/README.md` says which statement each program checks.

On Zenodo the LaTeX files are in `latex-source.zip` and the programs in `programs.zip`. Either version compiles with pdfLaTeX in three passes.

    pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode what-a-proof-of-the-gap-has-to-use.tex

The proofs do not depend on the programs, except for a few values of elementary functions in the proof of Proposition 4.5, which can also be checked by hand.
