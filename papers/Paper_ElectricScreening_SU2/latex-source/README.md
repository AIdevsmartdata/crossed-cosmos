# Electric screening in the SU(2) Wilson model with one periodic time step

Version 1.1, 28 December 2026. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of models from the same two companies. No mathematician has reviewed the text and it is not peer reviewed.

Changes in version 1.1. A paragraph describes the Lean 4 verification of Theorem 1.1 and Proposition 2.1 (doi:10.5281/zenodo.25702142). References on order at high temperature are added, and the companion articles on several time steps are cited. The theorems, the proofs and the numbers of the statements are unchanged.

[Lean 4, version 1.1.0](https://doi.org/10.5281/zenodo.25702142) checks all of Theorem 1.1 and Proposition 2.1, including the infinite-volume assertion of the theorem.

At fixed lattice spacing, for spatial dimension d ≥ 2 and β ≥ 1, the result gives an exponential bound along a spatial lattice axis for periodic limits. At least one observable must be odd under Euclidean time reflection. The trace of the temporal link is even.

The rate lower bound is c_d/β. It is qualitative, with c₂ ≈ 8.28 × 10⁻²⁵ and c₃ ≈ 7.39 × 10⁻²⁶. In the spatial plane, at sufficiently large β, the text also constructs two ordered Gibbs states satisfying the same bound. The threshold for this additional result is implicit and can be extremely large.

The last section gives two identities for two time steps and a negative closed diagram for three or more steps. No screening estimate at longer time periods or complete mass gap is claimed.

## Building the paper

Run the following command from the directory that contains the source.

    latexmk -pdf -interaction=nonstopmode -halt-on-error texte_5_ecrantage.tex

## Algebra checks

The distribution includes check_screening.py and the reference output check_screening.out. Run with Python and NumPy.

    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 -I -B check_screening.py

The checks cover the three detours, examples of the path partition, numerical values of the screening constants and Gaussian determinants in small boxes at several periods. The vertex labelled u in the text corresponds to d in the original word strings. Only the one-step determinant enters the ordered-state argument. Floating-point residuals may differ slightly across systems. The checks do not prove the uniform estimates.
