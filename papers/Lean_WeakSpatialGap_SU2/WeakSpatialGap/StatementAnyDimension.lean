/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import WeakSpatialGap.Statement

/-!
# The same statement in every dimension: the statement alone

The slice is a periodic box with `n` axes, so space-time has `n + 1` dimensions: `n = 2` is the case of
`WeakSpatialGap/Statement.lean`, `n = 3` is four space-time dimensions. Only definitions; SU(2), `haar`,
`halfTrace` and `next` come from `WeakSpatialGap/Statement.lean`. The remarks there hold here too: the coupling `b`
inside the slices is small, the lattice spacing is fixed, this is not the Clay problem.
-/

open MeasureTheory

noncomputable section
namespace UniformGapDim

open UniformGapTorus (SU2 haar halfTrace next)

/-- The sites of the periodic box with sides `L 0, …, L (n-1)`. -/
abbrev Site {n : ℕ} (L : Fin n → ℕ) := ∀ i, Fin (L i)

/-- A link is given by its origin and its axis. -/
abbrev Link {n : ℕ} (L : Fin n → ℕ) := Site L × Fin n

/-- The coordinate planes `i < j`. -/
abbrev Plane (n : ℕ) := {p : Fin n × Fin n // p.1 < p.2}

/-- The fields: one matrix of SU(2) on each link. -/
abbrev Field {n : ℕ} (L : Fin n → ℕ) := Link L → SU2

/-- One step along the axis `i`. -/
def shift {n : ℕ} {L : Fin n → ℕ} (v : Site L) (i : Fin n) : Site L :=
  Function.update v i (next (v i))

/-- The product around the plaquette `(v, i < j)`: `U(v,i) U(v+i,j) U(v+j,i)⁻¹ U(v,j)⁻¹`. -/
def plaquette {n : ℕ} {L : Fin n → ℕ} (U : Field L) (p : Site L × Plane n) : SU2 :=
  U (p.1, p.2.val.1) * U (shift p.1 p.2.val.1, p.2.val.2) *
    (U (shift p.1 p.2.val.2, p.2.val.1))⁻¹ * (U (p.1, p.2.val.2))⁻¹

/-- The sum of the half traces of the plaquettes of the slice. -/
def spatialSum {n : ℕ} {L : Fin n → ℕ} (U : Field L) : ℝ := ∑ p, halfTrace (plaquette U p)

/-- The product of the Haar measures on the links of the slice. -/
def fieldMeasure {n : ℕ} (L : Fin n → ℕ) : Measure (Field L) := Measure.pi fun _ => haar

/-- The transfer kernel in temporal gauge. -/
def temporalKernel {n : ℕ} (β b : ℝ) (L : Fin n → ℕ) (U U' : Field L) : ℝ :=
  Real.exp (b / 2 * spatialSum U) * Real.exp (β * ∑ e, halfTrace (U e * (U' e)⁻¹)) *
    Real.exp (b / 2 * spatialSum U')

/-- The transfer kernel of the lattice: the links `h v` in the time direction are integrated. -/
def wilsonKernel {n : ℕ} (β b : ℝ) (L : Fin n → ℕ) (U U' : Field L) : ℝ :=
  Real.exp (b / 2 * spatialSum U) *
    (∫ h : Site L → SU2,
      Real.exp (β * ∑ e, halfTrace (U e * h (shift e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹))
      ∂(Measure.pi fun _ => haar)) *
    Real.exp (b / 2 * spatialSum U')

/-- **Gap `m`**: a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `lam > 0`, and
`‖T f‖ ≤ lam e^{-m} ‖f‖` for every `f` in `L²` orthogonal to `ψ`. -/
def Gap {n : ℕ} {L : Fin n → ℕ} (T : Field L → Field L → ℝ) (m : ℝ) : Prop :=
  ∃ (ψ : Field L → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧
    (∀ U, ∫ U', T U U' * ψ U' ∂fieldMeasure L = lam * ψ U) ∧
    ∀ f : Field L → ℝ, MemLp f 2 (fieldMeasure L) → ∫ U, f U * ψ U ∂fieldMeasure L = 0 →
      ∫ U, (∫ U', T U U' * f U' ∂fieldMeasure L) ^ 2 ∂fieldMeasure L ≤
        (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂fieldMeasure L

/-- **Statement in `n + 1` space-time dimensions, explicit constants, both kernels**:
`b₀ = e^{-2β} / (120 (2n+1) (2β+2n+7))` and `m = log 2 · e^{-2β} / (2β+2n+7)`, for every periodic
box. -/
def ExplicitGapDim : Prop :=
  ∀ (n : ℕ) (β : ℝ), 0 ≤ β →
    ∀ b : ℝ, |b| ≤ Real.exp (-(2 * β)) / (120 * (2 * n + 1) * (2 * β + 2 * n + 7)) →
      ∀ L : Fin n → ℕ, (∀ i, 1 ≤ L i) →
        Gap (temporalKernel β b L) (Real.log 2 * Real.exp (-(2 * β)) / (2 * β + 2 * n + 7)) ∧
        Gap (wilsonKernel β b L) (Real.log 2 * Real.exp (-(2 * β)) / (2 * β + 2 * n + 7))

end UniformGapDim
