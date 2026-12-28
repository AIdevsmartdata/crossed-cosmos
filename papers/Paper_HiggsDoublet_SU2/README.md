# Mass gap for the SU(2) lattice gauge theory with a frozen doublet Higgs field at coupling K ≥ C(β ln β)^{1/2}

Version 1.1 (28 December 2026). Author: Kévin Rémondière (ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)). 13 pages.
Archived on Zenodo: [doi:10.5281/zenodo.25703114](https://doi.org/10.5281/zenodo.25703114). Licence: CC BY 4.0.

Changes in version 1.1. Remark 10.3 is corrected and now uses the residual gauge transformations at the sites. The program check_constants.py uses the rounded constants printed in the text. The companion preprint with K ≥ C log β (doi:10.5281/zenodo.25688860) is cited. The theorems, the proofs and the numbers of the statements are unchanged. Version 1.0 is at [10.5281/zenodo.25683275](https://doi.org/10.5281/zenodo.25683275).

## What the note says, and does not say
- SU(2) lattice gauge theory, Wilson action, dimension d ≥ 2, coupled to a Higgs doublet of fixed length with coupling K. For all β > 0 and all K ≥ C₀[(1+β) ln(2+β)]^{1/2} the transfer
  operator has a gap on every periodic cubic section whose side is a large enough power of two, uniformly in the section; the states of the cubic tori of side 2^k converge and correlations decay.
- In dimension three C₀ = 500 000 is sufficient. The number is not optimised.
- **Not claimed**: nothing about the theory without Higgs field (K = 0), about fixed K as β → ∞, or about a continuum limit. This is not the Yang–Mills mass gap problem. No priority is claimed.
- The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The proof was written and checked by language models of two companies. **No human expert has reviewed it.** Nothing is verified in Lean.

## Contents
- `mass-gap-su2-doublet-higgs.pdf`, `.tex` : the note (`latexmk -pdf`).
- `check_constants.py` : interval arithmetic check of the numbers of Section 9 (`python check_constants.py`, needs mpmath; 73 checks).
- `SHA256SUMS` : `sha256sum -c SHA256SUMS`.
