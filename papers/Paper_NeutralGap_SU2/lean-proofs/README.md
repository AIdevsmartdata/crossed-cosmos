# Two low states of the same charge, and the 27 combinations of twisted partition functions: Lean 4 sources

Companion of "A neutral transfer gap and a thermal trace bound for a continuum mass gap in SU(2) Yang–Mills theory", version 1.1, DOI 10.5281/zenodo.25865778. Kévin Rémondière, 2027. Apache-2.0, see LICENSE.

Lean 4.32.0, Mathlib at the revision in `lakefile.toml`, 15 modules, no `sorry`, no added axiom, no `native_decide`. The theorems depend on `propext`, `Classical.choice` and `Quot.sound` only.

## Lemma 2 of the article, on finite state spaces

`Chain X` ([UB_N_Base](src/UB_N_Base.lean)) is a reversible transition kernel on a finite set X with its stationary probability. The charge is described by a relation `r` on X: `Fixed r u` says that u is constant along r, and `SameSign r f g` says that f and g are multiplied by the same sign ±1 along r, as eigenvectors of the same real character are.

* `Neutral.same_bound` ([UB_N_Same](src/UB_N_Same.lean)): let the kernel contract the invariant functions of mean zero by a factor a < 1. If f, g are orthonormal eigenvectors with the same signs and eigenvalues λ, γ, and 0 < b ≤ γ, then for every n

  γ ≤ a + d² + 2b⁻²ⁿ(1 − λ + 2d) + 4(a/b)²ⁿ,  d² = 2(1 − λ)/(1 − a).

* `Neutral.same_character` ([UB_N_Final](src/UB_N_Final.lean)): for a sequence of such kernels on finite sets that may change with the index, with a common a < 1, if λ tends to 1 then for every b > a one has γ < b for all large indices.

The article states the lemma for a transition kernel on a general probability space and for complex characters. That version is not formalized.

## The classification of Section 6

Weights are functions of the six twist bits, grouped in three pairs of opposite planes. `sectors d` is the table of coefficients of the 64 sector traces in one cut, and `fourCuts d` says that in each of the four cuts these coefficients are nonnegative, with coefficient one for the ordinary neutral sector, and that in the first cut the nine coefficients with one nonzero coordinate are integers.

* `Neutral.Walsh.classify_weights`: `fourCuts d` holds exactly when d is a product of three of the letters P, B, D.
* `Neutral.Walsh.card_weights`: there are exactly 27 such weights.
* `Neutral.Walsh.eight_sectors`: for each of them every sector coefficient is 0 or 1, and their sum is 8.
* `Neutral.Walsh.weights_symmetric`: they are symmetric in the two bits of each pair.

That the sector traces of the Wilson theory transform in this way is proved in the article, not here.

## Checks

`lake exe cache get`, then `lake build`. The records are in `records/`: the axioms printed by the build, the replay of every module by `leanchecker`, and the run of the independent checker `nanoda` on an export of the main statements ("Checked 15054 declarations with no errors"). Mathlib itself was taken from its precompiled cache; `nanoda` rechecked every declaration of it that the statements use.

The Lean code was written by large language models. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. No mathematician has reviewed it.
