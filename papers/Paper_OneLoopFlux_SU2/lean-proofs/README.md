# The one-loop flux coefficient: sign, cut and doubling for every box size. Lean 4 sources

Companion of "Asymptotic freedom of a flux response in lattice gauge theory: one loop in every box", version 1.2, DOI 10.5281/zenodo.25865694. Kévin Rémondière, 2027. Apache-2.0, see LICENSE.

Lean 4.32.0, Mathlib at the revision in `lakefile.toml`, 32 modules, no `sorry`, no added axiom, no `native_decide`. The theorems depend on `propext`, `Classical.choice` and `Quot.sound` only.

## Theorems

All names are in the namespace `OneLoop`. The dimension is d = 2, 3 or 4, and a, b, b₁, b₂ are arbitrary positive integers.

| Lean | statement |
|---|---|
| `positive_integrand` ([UB_FirstSign](src/UB_FirstSign.lean)) | 0 < q_T + q_N + q_S/2 ≤ Q_{a,b}(t) for ab > 1 and t > 0 |
| `strict_cut` ([UB_StrictCut](src/UB_StrictCut.lean)) | Q_{a,b₁}(t) + Q_{a,b₂}(t) < Q_{a,b₁+b₂}(t) for t > 0 |
| `strict_doubling` | 2 Q_{a,b}(t) < Q_{a,2b}(t) for t > 0 |
| `Integrated.torus_finite` ([UB_Finite](src/UB_Finite.lean)) | the integral over (0,∞) that defines C_{a,b}(T) converges |
| `Integrated.torus_sign` | C_{a,b}(T) > 0 for ab > 1 |
| `Integrated.torus_cut` | b₁² C_{a,b₁}(T) + b₂² C_{a,b₂}(T) < (b₁+b₂)² C_{a,b₁+b₂}(T) |
| `Integrated.torus_doubling_margin` ([UB_Margin](src/UB_Margin.lean)) | C̃_{a,2b}(T) − C̃_{a,b}(T) ≥ 1/(20ab), C̃ = (ab/\|T\|) C |
| `Integrated.torus_series` | **if** K has the expansion β\|T\|/(ab) − C + O(1/β) for the three boxes, then 1/K_{a,b₁} + 1/K_{a,b₂} < 1/K_{a,b₁+b₂} for large β |
| `Integrated.C_sym` ([UB_Symmetric](src/UB_Symmetric.lean)) | C_{a,b} = C_{b,a} |

T is given by its list of periods (none, one or two positive integers), and its heat trace by the explicit sum over the frequencies.

## What the definitions are

The statements are in [UB_Statements](src/UB_Statements.lean) and [UB_Integral](src/UB_Integral.lean). The segment of n links has n − 1 interior sites. `D`, `N`, `P`, `J` are the matrices of Section 1 of the article, built from the incidence matrices `L` and `R`. `heat H t` is the power series of exp(−tH), written entry by entry as exp(−3t) Σ tᵏ(3 − H)ᵏ/k!. `kernelODE` proves that it solves the heat equation with the identity as initial value; its identification with Mathlib's `NormedSpace.exp` is not formalized. `Q dim a b t` is the integrand of Theorem 1 of the article and `C` is 2/(ab)² times its integral against the heat trace of the torus.

## Lemmas

`one_a`, `two_J`: matrix identities of Lemmas 6 (a) and 7. `heat_identities`: parts (b), (c), (d) of Lemma 6 and Lemma 7. `current`, `mono`: Lemmas 8 and 9. `cut_b`: part (b) of Lemma 10. Parts (a), (c), (d) of Lemma 10 are in `UB_LossCut`, `UB_GammaCut` and `UB_MotionCut`. Two proofs are simpler than in the article: part (a) uses the identity Tr(D(4−D)M) = 2n M(n−1,n−1) for matrices M commuting with D in place of a Laplace transform (`UB_LossCut`), and the last estimate of the proof of Theorem 2 follows from a differential inequality in place of trigonometric sums (`UB_Ratio`).

## What is not formalized

The reduction of the Wilson integral to determinants, that is, the expansion of K and the formula for its coefficient; the logarithm; the doubling of the whole box; the statements at finite β; the other gauge groups. Nothing here concerns an area law or a mass gap.

## Checks

`lake exe cache get`, then `lake build`. The records are in `records/`: the axioms printed by the build, the replay of every module by `leanchecker`, and the run of the independent checker `nanoda` on an export of the main statements ("Checked 46889 declarations with no errors"). Mathlib itself was taken from its precompiled cache; `nanoda` rechecked every declaration of it that the statements use.

The Lean code was written by large language models. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. No mathematician has reviewed it.
