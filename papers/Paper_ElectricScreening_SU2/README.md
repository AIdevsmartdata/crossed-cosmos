# Electric screening in the SU(2) Wilson model with one periodic time step

- Version 1.0, 27 December 2026, 12 pages
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25694870](https://doi.org/10.5281/zenodo.25694870)
- Licence: CC BY 4.0

## What the text says, and does not say
- SU(2) Wilson lattice gauge theory on a spatial lattice of dimension d ≥ 2 with **one** periodic time step: correlations of observables odd under Euclidean time reflection decay exponentially, for every β ≥ 1 and in every periodic limit, with rate at least c_d/β and c_d explicit.
- For d = 2, two ordered states are constructed at large β.
- **The even sector (for example the trace of the temporal link) is not covered.** The constant is extremely small. No complete mass gap, no longer time period, no continuum limit.

The statements and proofs were written and checked by large language models, under the direction of the author. **No mathematician has reviewed the text** and it is not peer reviewed. Corrections are welcome.

## Contents
- `electric-screening-one-time-step.pdf`: the text
- `latex-source/`: its LaTeX source
- `programs/`: numerical checks, with reference outputs
- `lean/`: Lean 4 proof of Proposition 2.1 and of the last assertion of Theorem 1.1 (finite volume), Apache-2.0, Zenodo [10.5281/zenodo.25699501](https://doi.org/10.5281/zenodo.25699501)
- `SHA256SUMS`: `sha256sum -c SHA256SUMS`
