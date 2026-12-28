/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Haar3

/-!
# One-box criteria for SU(2) lattice gauge theory on `ℤ² × (ℤ/s)`: the statements, with the objects of `Haar3.lean`

`Z8 β x y z a b s` is the partition function of the periodic box `a × b × s`: Haar integral of `∏ exp (β Re U_p)` over unit quaternions, where the twist `x`, `y`, `z` changes the sign of `β` on one plaquette
for each point of the axis 0, 1, 2 (planes (1,2), (0,2), (0,1)). The short axis 2 has any length `s ≥ 1`; it enters neither the hypothesis nor the constants.
`noyau2 β s L` is the transfer kernel along the axis 0. It acts on functions of the links of the slice `s × L`; `mesTranche2 s L` is the product of the Haar measures.

Nothing is proved in this file. The proofs are in `TwoPhase/Proofs.lean`. The file `Statement.lean` says the same with Mathlib alone and with matrices of SU(2).
-/

open MeasureTheory Haar3 Haar3.Aire Haar3.Cube

noncomputable section

namespace TwoPhase

/-- The unit quaternions, i.e. SU(2). -/
abbrev HH1 := unitary (Quaternion ℝ)

/-- **Gap of a kernel.** The integral operator with the kernel `K` has a continuous, strictly positive eigenfunction with an eigenvalue `lam > 0`; on its orthogonal in `L²(μ)` the norm of the operator is at
most `q lam`. -/
def Trou {X : Type} [TopologicalSpace X] [MeasurableSpace X] (μ : Measure X) (K : X → X → ℝ) (q : ℝ) : Prop :=
  ∃ (ψ : X → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) ∧
    ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (lam * q) ^ 2 * ∫ x, f x ^ 2 ∂μ

/-- `W₂(a,b) = ½ ∑ Z` over the four twists of the planes which contain the short axis, on the box `a × b × s`. -/
def W₂ (β : ℝ) (s a b : ℕ) : ℝ := (∑ x : Bool, ∑ y : Bool, Z8 β x y false a b s) / 2

/-- `f` is even (`σ = 1`) or odd (`σ = -1`) under the centre: `flip s L` changes the sign of the links along the short axis in one layer. -/
def Parite (s L : ℕ) (σ : ℝ) (f : (Lien2 s L → HH1) → ℝ) : Prop := ∀ᵐ U ∂(mesTranche2 s L), f (Haar3.Aire.flip s L U) = σ * f U

/-- **Two vacua.** An even positive ground state `ψ` with the eigenvalue `lam`, an odd partner `φ` with an eigenvalue `mu`, `q lam < |mu| ≤ lam`, and the norm of the operator is at most `q lam` on the
orthogonal of `ψ` and `φ`. -/
def DeuxVides (β : ℝ) (s L : ℕ) (q : ℝ) : Prop :=
  ∃ (ψ φ : (Lien2 s L → HH1) → ℝ) (lam mu : ℝ), 0 < lam ∧ q * lam < |mu| ∧ |mu| ≤ lam ∧ Continuous ψ ∧ Continuous φ ∧ (∀ U, 0 < ψ U) ∧ Parite s L 1 ψ ∧ Parite s L (-1) φ ∧
    (∀ U, ∫ U', noyau2 β s L U U' * ψ U' ∂(mesTranche2 s L) = lam * ψ U) ∧ (∀ U, ∫ U', noyau2 β s L U U' * φ U' ∂(mesTranche2 s L) = mu * φ U) ∧ φ ≠ 0 ∧
    ∀ f : (Lien2 s L → HH1) → ℝ, MemLp f 2 (mesTranche2 s L) → ∫ U, f U * ψ U ∂(mesTranche2 s L) = 0 → ∫ U, f U * φ U ∂(mesTranche2 s L) = 0 →
      ∫ U, (∫ U', noyau2 β s L U U' * f U' ∂(mesTranche2 s L)) ^ 2 ∂(mesTranche2 s L) ≤ (q * lam) ^ 2 * ∫ U, f U ^ 2 ∂(mesTranche2 s L)

/-- **Criterion 1 (two phases).** One inequality between the numbers `W₂` of the boxes `6l × 8l` and `8l × 8l`, for one `l`, gives the two vacua at every even width `L ≥ 8l`; the rest is smaller by the factor
`e^{-3/(16 l)}` per lattice step. (`1.094 < e^{0.09}`; note C1, theorem 2, with `N = 8 l`.) -/
def CritereDeuxPhases : Prop :=
  ∀ (β : ℝ) (s l : ℕ), 0 < s → 0 < l → W₂ β s (6 * l) (8 * l) ^ 4 ≤ 1.094 * W₂ β s (8 * l) (8 * l) ^ 3 → ∀ L : ℕ, Even L → 8 * l ≤ L → DeuxVides β s L (Real.exp (-(3 / (16 * l))))

/-- **Criterion 2 (the form of the texts).** `P(l,2l)² ≤ (5/4) P(2l,2l)`, where `P` is a quarter of the sum over the eight twists, gives the gap `1/(6l)` in the neutral sector at every even width `L ≥ 2l`.
The kernel `noyauS8 β false false false s L` is `noyau2 β s L` followed by the projection on the functions which are even under both flips of the slice. -/
def CritereCinqQuarts : Prop :=
  ∀ (β : ℝ) (s l : ℕ), 0 < s → 0 < l → Even l → (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) ^ 2 ≤ 5 * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s →
    ∀ L : ℕ, Even L → 2 * l ≤ L → Trou (mesTranche2 s L) (noyauS8 β false false false s L) (Real.exp (-(1 / (6 * l))))

/-- **Criterion 2 with the rate of the texts.** The same with `P(l,2l)² ≤ (1+h) P(2l,2l)`, `0 < h ≤ 1/4`: the factor per lattice step is `(4 e^{-1/6} h)^{1/l}`, and `4 e^{-1/6} < 3.71`. For `h = 1/4` this is
criterion 2; the gap grows without bound, in units of `1/l`, when `h` tends to 0. -/
def CritereAvecTaux : Prop :=
  ∀ (β h : ℝ) (s l : ℕ), 0 < s → 0 < l → Even l → 0 < h → h ≤ 1 / 4 →
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) ^ 2 ≤ 4 * (1 + h) * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s →
      ∀ L : ℕ, Even L → 2 * l ≤ L → Trou (mesTranche2 s L) (noyauS8 β false false false s L) (Real.exp (-((1 / 6 + Real.log (1 / (4 * h))) / l)))

end TwoPhase
