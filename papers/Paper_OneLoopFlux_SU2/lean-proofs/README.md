# Spin against orbit at every proper time and every box size: Lean 4 sources

Companion of "Asymptotic freedom of a flux response in lattice gauge theory: one loop in every box", version 1.1, DOI 10.5281/zenodo.25865306. Kévin Rémondière, 2027. Apache-2.0, see LICENSE.

Lean 4.32.0, Mathlib at the revision in `lakefile.toml`, 16 modules, no `sorry`, no added axiom, no `native_decide`. The theorems depend on `propext`, `Classical.choice` and `Quot.sound` only.

## Main theorem

`OneLoop.positive_integrand : OneLoop.QPositive` ([UB_FirstSign](src/UB_FirstSign.lean); the statement is in [UB_Statements](src/UB_Statements.lean)). For all natural numbers 2 ≤ d ≤ 4, a, b ≥ 1 with ab > 1 and every real t > 0,

0 < q_T + q_N + q_S/2 ≤ Q_{a,b}(t).

`Q dim a b t` is the integrand of Theorem 1 of the article: the spin term q_S, the two cosine terms q_T and q_N, minus the two orbital terms, plus (4 − d) times the transverse term. This is the comparison of Section 4 of the article, at each fixed proper time and for every size of the rectangle.

## What the definitions are

The segment of n links has n − 1 interior sites. `D`, `N`, `P`, `J` are the matrices of Section 1 of the article, built from the incidence matrices `L` and `R`. `heat H t` is the power series of exp(−tH), written entry by entry as exp(−3t) Σ tᵏ(3 − H)ᵏ/k!. `kernelODE` proves that it solves the heat equation with the identity as initial value; its identification with Mathlib's `NormedSpace.exp` is not formalized. `delta`, `nu`, `k`, `g`, `cD`, `cN`, `mD`, `mN` are the traces and mean square displacements of the article with the physical length n as argument.

## Other statements

* `heat_identities`: for n ≥ 2, parts (b), (c), (d) of Lemma 6 and Lemma 7 (`OneB`, `OneC`, `OneD`, `Two`), and δ' = −loss ≤ 0, ν = 1 + δ for n ≥ 1.
* `one_a`, `two_J`: the matrix identities of Lemma 6 (a) and of the proof of Lemma 7.
* `current`, `mono`: Lemmas 8 and 9. `cut_b`: part (b) of Lemma 10, c_{b₁} + c_{b₂} ≤ c_{b₁+b₂}.

## What is not formalized

The reduction of the Wilson integral to determinants, the integration over the proper time, the expansion in 1/β, Theorems 2 to 5 and the theorem on general gauge groups. `QSuperadditive` in UB_Statements is the statement of Theorem 2 at fixed proper time; it is a definition and not proved here.

## Checks

`lake exe cache get`, then `lake build`. The records are in `records/`: the axioms printed by the build, the replay of every module by `leanchecker`, and the run of the independent checker `nanoda` on an export of the main statements ("Checked 44501 declarations with no errors"). Mathlib itself was taken from its precompiled cache; `nanoda` rechecked every declaration of it that the statements use.

The Lean code was written by large language models. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. No mathematician has reviewed it.
