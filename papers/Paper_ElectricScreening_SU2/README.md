# Electric screening in the SU(2) Wilson model with one periodic time step

- Version 1.1, 28 December 2026, 13 pages
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25703126](https://doi.org/10.5281/zenodo.25703126)
- Licence: CC BY 4.0

Changes in version 1.1. A paragraph describes the Lean 4 verification of Theorem 1.1 and Proposition 2.1 (doi:10.5281/zenodo.25702142). References on order at high temperature are added, and the companion articles on several time steps are cited. The theorems, the proofs and the numbers of the statements are unchanged. Version 1.0 is at [10.5281/zenodo.25694870](https://doi.org/10.5281/zenodo.25694870).

## What the text says, and does not say
- SU(2) Wilson lattice gauge theory on a spatial lattice of dimension d ≥ 2 with **one** periodic time step: correlations of observables odd under Euclidean time reflection decay exponentially, for every β ≥ 1 and in every periodic limit, with rate at least c_d/β and c_d explicit.
- For d = 2, two ordered states are constructed at large β.
- **The even sector (for example the trace of the temporal link) is not covered.** The constant is extremely small. No complete mass gap, no longer time period, no continuum limit.

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and proofs were written and checked by large language models. **No mathematician has reviewed the text** and it is not peer reviewed. Corrections are welcome.

## Contents
- `electric-screening-one-time-step.pdf`: the text
- `latex-source/`: its LaTeX source
- `programs/`: numerical checks, with reference outputs
- `lean/`: Lean 4 proof of Theorem 1.1, in full, and of Proposition 2.1 (version 1.1.0), Apache-2.0, Zenodo [10.5281/zenodo.25702142](https://doi.org/10.5281/zenodo.25702142)
- `SHA256SUMS`: `sha256sum -c SHA256SUMS`
