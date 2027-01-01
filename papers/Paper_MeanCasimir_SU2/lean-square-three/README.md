# The square of side three: Lean 4 sources

Companion of "The mean Casimir of the flux between flat walls in four-dimensional SU(2) lattice gauge theory", version 1.2, DOI 10.5281/zenodo.25866534. Kévin Rémondière, 2027. Apache-2.0, see LICENSE.

Lean 4.32.0, Mathlib at the revision in `lakefile.toml`, 5 modules, no `sorry`, no added axiom, no `native_decide`. The theorems depend on `propext`, `Classical.choice` and `Quot.sound` only.

These files check the numerical steps in the proof of the bound K ≤ β − min(β,1)/20000 for the square of side three (Section 5 of the article). They are implications between real numbers. The hypotheses are the inequalities that the article proves on paper for the Wilson integral.

* `P5.long_margin` ([UB_P5_E_Margin](src/UB_P5_E_Margin.lean)): both transverse periods at least two. From the contact inequality (3), the moment inequality (4) for the corner, side and central plaquettes with the constants 35/11, 199/79 and 9/4, and the six relations of each mixed face collected in the structure `Face` (among them inequality (6) and the constant 19/8), it deduces the bound with its margin.
* `P5.short_margin` (same file): at least one period equal to one.
* `P5.deficits` ([UB_P5_A_Deficits](src/UB_P5_A_Deficits.lean)), `P5.transfer` and `P5.transfer_lt` ([UB_P5_B_Transfer](src/UB_P5_B_Transfer.lean)), `P5.short` ([UB_P5_C_Short](src/UB_P5_C_Short.lean)): the three scalar steps used above.
* `P5.casimir_bound` ([UB_P5_D_Casimir](src/UB_P5_D_Casimir.lean)): the bound of one term of the mixture behind (6), for every nonnegative, decreasing and convex sequence r, and the Casimir numbers n(n+2).

Not formalized: the Wilson integral, the changes of variables, the positive type of the remaining density (5), the expansion in representations, and the monotonicity and convexity of the ratios of Bessel functions.

## Checks

`lake exe cache get`, then `lake build`. The records are in `records/`: the axioms printed by the build, the replay of every module by `leanchecker`, and the run of the independent checker `nanoda` on an export of the main statements ("Checked 11846 declarations with no errors"). Mathlib itself was taken from its precompiled cache; `nanoda` rechecked every declaration of it that the statements use.

The Lean code was written by large language models. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. No mathematician has reviewed it.
