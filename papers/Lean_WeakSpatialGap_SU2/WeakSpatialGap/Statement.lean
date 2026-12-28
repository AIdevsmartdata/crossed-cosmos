/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# A gap that does not depend on the volume: SU(2) lattice gauge theory in three dimensions, the
# statements alone

This file holds definitions only. It proves nothing. It depends on Mathlib only, so that a reader
can judge the statements without the proofs.

Read this before the statements.
* The coupling `β` of the plaquettes that contain the time direction is arbitrary. The coupling `b` of
  the plaquettes inside a time slice is SMALL: `|b| ≤ b₀(β)`. So the theory is strongly anisotropic.
  For `b = β` the statements only cover a small `β`, where such results are classical.
* The lattice spacing is fixed. There is no continuum limit. **This is not the Clay problem.**
* The slice is a periodic rectangle `L₁ × L₂` of any size; `b₀` and the gap `m` are chosen before
  `L₁` and `L₂`.
-/

open MeasureTheory

noncomputable section

namespace UniformGapTorus

/-! ## SU(2) -/

/-- SU(2): complex 2 × 2 matrices, unitary, of determinant one. -/
abbrev SU2 := Matrix.specialUnitaryGroup (Fin 2) ℂ

instance : MeasurableSpace SU2 := borel SU2
instance : BorelSpace SU2 := ⟨rfl⟩
instance : ContinuousInv SU2 :=
  ⟨Continuous.subtype_mk (continuous_star.comp continuous_subtype_val) _⟩
instance : IsTopologicalGroup SU2 := {}
instance : CompactSpace SU2 := by
  have hK : IsCompact (Set.univ.pi fun _ : Fin 2 =>
      Set.univ.pi fun _ : Fin 2 => Metric.closedBall (0 : ℂ) 1) :=
    isCompact_univ_pi fun _ => isCompact_univ_pi fun _ => isCompact_closedBall 0 1
  have hc : IsClosed {A : Matrix (Fin 2) (Fin 2) ℂ | star A * A = 1 ∧ A * star A = 1 ∧ A.det = 1} :=
    (isClosed_eq (continuous_star.mul continuous_id) continuous_const).inter
      ((isClosed_eq (continuous_id.mul continuous_star) continuous_const).inter
        (isClosed_eq (Continuous.matrix_det continuous_id) continuous_const))
  have hs : ((SU2 : Set (Matrix (Fin 2) (Fin 2) ℂ))) =
      {A | star A * A = 1 ∧ A * star A = 1 ∧ A.det = 1} := by
    ext A
    simp only [SetLike.mem_coe, Matrix.mem_specialUnitaryGroup_iff, Set.mem_ofPred_eq]
    exact ⟨fun h => ⟨(Unitary.mem_iff.1 h.1).1, (Unitary.mem_iff.1 h.1).2, h.2⟩,
      fun h => ⟨Unitary.mem_iff.2 ⟨h.1, h.2.1⟩, h.2.2⟩⟩
  refine isCompact_iff_compactSpace.1 (hK.of_isClosed_subset (hs ▸ hc) ?_)
  intro A hA i _ j _
  simpa using entry_norm_bound_of_unitary (Matrix.mem_specialUnitaryGroup_iff.1 hA).1 i j

/-- The Haar measure of SU(2), of total mass 1. -/
def haar : Measure SU2 := Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts SU2)

/-- Half the trace (a real number for a matrix of SU(2)). -/
def halfTrace (g : SU2) : ℝ := (Matrix.trace (g : Matrix (Fin 2) (Fin 2) ℂ)).re / 2

/-! ## The slice: a periodic rectangle -/

/-- The point after `x` on a cycle of `n` points. -/
def next {n : ℕ} (x : Fin n) : Fin n :=
  ⟨(x.val + 1) % n, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le x.val) x.isLt)⟩

/-- The sites of the periodic rectangle `L₁ × L₂`. -/
abbrev Site (L₁ L₂ : ℕ) := Fin L₁ × Fin L₂

/-- A link is given by its origin and its axis (0 or 1). -/
abbrev Link (L₁ L₂ : ℕ) := Site L₁ L₂ × Fin 2

/-- The fields: one matrix of SU(2) on each link. -/
abbrev Field (L₁ L₂ : ℕ) := Link L₁ L₂ → SU2

/-- One step along the axis `i`. -/
def shift {L₁ L₂ : ℕ} (v : Site L₁ L₂) (i : Fin 2) : Site L₁ L₂ :=
  if i = 0 then (next v.1, v.2) else (v.1, next v.2)

/-- The product around the plaquette with origin `v`:
`U(v,0) U(v+0̂,1) U(v+1̂,0)⁻¹ U(v,1)⁻¹`. -/
def plaquette {L₁ L₂ : ℕ} (U : Field L₁ L₂) (v : Site L₁ L₂) : SU2 :=
  U (v, 0) * U (shift v 0, 1) * (U (shift v 1, 0))⁻¹ * (U (v, 1))⁻¹

/-- The sum of the half traces of the plaquettes of the slice. -/
def spatialSum {L₁ L₂ : ℕ} (U : Field L₁ L₂) : ℝ := ∑ v, halfTrace (plaquette U v)

/-- The product of the Haar measures on the links of the slice. -/
def fieldMeasure (L₁ L₂ : ℕ) : Measure (Field L₁ L₂) := Measure.pi fun _ => haar

/-! ## The two transfer kernels -/

/-- The transfer kernel in temporal gauge (the links in the time direction are set to 1):
half of the spatial energy of each slice, and one plaquette `U_e U'_e⁻¹` above each link. -/
def temporalKernel (β b : ℝ) (L₁ L₂ : ℕ) (U U' : Field L₁ L₂) : ℝ :=
  Real.exp (b / 2 * spatialSum U) * Real.exp (β * ∑ e, halfTrace (U e * (U' e)⁻¹)) *
    Real.exp (b / 2 * spatialSum U')

/-- The transfer kernel of the lattice: the links in the time direction are integrated. The matrix
`h v` is the link from the site `v` of the slice `U` to the same site of the slice `U'`. -/
def wilsonKernel (β b : ℝ) (L₁ L₂ : ℕ) (U U' : Field L₁ L₂) : ℝ :=
  Real.exp (b / 2 * spatialSum U) *
    (∫ h : Site L₁ L₂ → SU2,
      Real.exp (β * ∑ e, halfTrace (U e * h (shift e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹))
      ∂(Measure.pi fun _ => haar)) *
    Real.exp (b / 2 * spatialSum U')

/-- **Gap `m`** of the operator `(T f)(U) = ∫ T(U,U') f(U') dU'` on the real `L²` of the slice: there
is a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `lam > 0`, and
`‖T f‖ ≤ lam e^{-m} ‖f‖` for every `f` in `L²` orthogonal to `ψ`. So `ψ` is unique up to a factor and
every other eigenvalue is at most `lam e^{-m}` in absolute value. -/
def Gap {L₁ L₂ : ℕ} (T : Field L₁ L₂ → Field L₁ L₂ → ℝ) (m : ℝ) : Prop :=
  ∃ (ψ : Field L₁ L₂ → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧
    (∀ U, ∫ U', T U U' * ψ U' ∂fieldMeasure L₁ L₂ = lam * ψ U) ∧
    ∀ f : Field L₁ L₂ → ℝ, MemLp f 2 (fieldMeasure L₁ L₂) →
      ∫ U, f U * ψ U ∂fieldMeasure L₁ L₂ = 0 →
        ∫ U, (∫ U', T U U' * f U' ∂fieldMeasure L₁ L₂) ^ 2 ∂fieldMeasure L₁ L₂ ≤
          (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂fieldMeasure L₁ L₂

/-! ## The statements -/

/-- **Statement 1 (temporal gauge).** For every temporal coupling `β ≥ 0` there are `b₀ > 0` and
`m > 0` such that, for every spatial coupling `|b| ≤ b₀` and every torus `L₁ × L₂`, the transfer
operator has the gap `m`. -/
def UniformGap : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∃ b₀ > 0, ∃ m > 0, ∀ b : ℝ, |b| ≤ b₀ → ∀ L₁ L₂ : ℕ, 1 ≤ L₁ → 1 ≤ L₂ →
    Gap (temporalKernel β b L₁ L₂) m

/-- **Statement 2 (the transfer operator of the lattice).** The same with the links in the time
direction integrated. -/
def UniformGapWilson : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∃ b₀ > 0, ∃ m > 0, ∀ b : ℝ, |b| ≤ b₀ → ∀ L₁ L₂ : ℕ, 1 ≤ L₁ → 1 ≤ L₂ →
    Gap (wilsonKernel β b L₁ L₂) m

/-- **Statement 3 (explicit constants).** Both kernels, with
`b₀ = e^{-2β} / (720 (β + 4))` and `m = log 2 · e^{-2β} / (2 (β + 4))`. -/
def ExplicitGap : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ b : ℝ, |b| ≤ Real.exp (-(2 * β)) / (720 * (β + 4)) →
    ∀ L₁ L₂ : ℕ, 1 ≤ L₁ → 1 ≤ L₂ →
      Gap (temporalKernel β b L₁ L₂) (Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4))) ∧
      Gap (wilsonKernel β b L₁ L₂) (Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4)))

end UniformGapTorus
