# Entropy contraction of the Gibbs sampler from a logarithmic Sobolev inequality

Version 1.0 (27 December 2026). Author: Kévin Rémondière (ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)). 11 pages.
Archived on Zenodo: [doi:10.5281/zenodo.25683381](https://doi.org/10.5281/zenodo.25683381). Licence: CC BY 4.0.

## What the note says, and does not say
- A logarithmic Sobolev inequality with constant ρ, and a lower bound −κ on the interaction between different coordinates, imply the approximate tensorisation of the entropy with constant 1 + κ/ρ.
  The random scan Gibbs sampler then contracts the relative entropy by the factor 1 − ρ/(N(ρ+κ)). Log-concavity is not assumed. Overlapping blocks and hit-and-run are treated.
- For lattice gauge theory in dimensions three and four at large β, the logarithmic Sobolev inequality itself is not known to hold uniformly in the volume.
- We did not find the main statements in the sources consulted; this does not establish priority.
- The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Written and checked by language models. **No human referee has read it.**

## Contents
- `entropy-contraction-gibbs-sampler.pdf` ; `latex-source/` (main file `main.tex`, `latexmk -pdf main.tex`).
- `test_gaussian.py` : test of the inequalities (3) and (5) on random Gaussian measures, with a negative control (needs numpy, scipy).
- `SHA256SUMS` : `sha256sum -c SHA256SUMS`.
