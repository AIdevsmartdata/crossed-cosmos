# Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions

- Version 1.3, 28 December 2026, 19 pages
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730698](https://doi.org/10.5281/zenodo.25730698) (previous version: [10.5281/zenodo.25717434](https://doi.org/10.5281/zenodo.25717434))
- Licence: CC BY 4.0 for the text and the data, Apache-2.0 for the programs

Changes in version 1.3. The abstract now states two conditions that it had left out: the squares have even side, and the transfer operators come with two commuting involutions for the twists. Section 5 says more precisely what would give a gap uniform in the lattice spacing, namely such bounds at one size n(β) ≤ Cβ for every large β. The theorems and proofs are unchanged.

Changes in version 1.2. Section 9 expands the comparison of the three-dimensional criteria and cites Canli on four-dimensional transport. The theorems, proofs, numerical data and programs are unchanged.

Changes in version 1.1. Section 5 adds a certified example for the two-element group and reports path diagnostics for all nine Monte Carlo runs. Sections 1, 4 and 6 clarify the entropy, the numerical bounds and the factor for order three. Section 8 illustrates the effect of subdivision. Section 9 expands the discussion of earlier work. The theorem statements and the measurement data are unchanged.

## What the text says, and does not say
- Two inequalities between partition functions on periodic boxes of one size, with Z₂ twists, imply a gap of the transfer operator on all large squares of even side, uniformly in the square. The hypotheses are symmetry in the axes and positivity of the transfer operator. SU(2) lattice gauge theory in three dimensions with the Wilson action is an example, and the theorem extends to SU(N).
- **The two inequalities are measured for SU(2), not proved, at any coupling.** So the text does not prove a gap for SU(2) gauge theory. Nothing is proved about the limit of zero lattice spacing.
- Tests of the same kind have been given by several authors since October 2026 and are cited. No claim of priority is made.

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found, written and checked by large language models of two companies. **No mathematician has reviewed the text** and it is not peer reviewed. Corrections are welcome.

## Contents
- `one-box-spectral-gap.pdf`: the text
- `latex-source/`: its LaTeX source
- `programs/`: the Monte Carlo program kvu3d with its plans and tests, and the checks of the constants
- `lean/`: Lean 4 proof of Theorem 1, of its application to SU(2) and of the statements on infinite volume, Apache-2.0, Zenodo [10.5281/zenodo.25701243](https://doi.org/10.5281/zenodo.25701243)
- the data of the measurements (886 MB) are in the [Zenodo record](https://doi.org/10.5281/zenodo.25730698) only
- `SHA256SUMS`: `sha256sum -c SHA256SUMS`
