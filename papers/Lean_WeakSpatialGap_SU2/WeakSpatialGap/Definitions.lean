import Mathlib

/-!
# Weakly coupled spatial plaquettes: common definitions

Shared by the two parts of the proof: the exchange inequality, and the passage to the gap.
-/

open MeasureTheory
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u v w

/-- `iter ν T n` is the kernel of the power `n + 1` of the integral operator with kernel `T`. -/
def iter {Y : Type u} [MeasurableSpace Y] (ν : Measure Y) (T : Y → Y → ℝ) : ℕ → Y → Y → ℝ
  | 0 => T
  | n + 1 => fun U V => ∫ W, iter ν T n U W * T W V ∂ν

/-- Finitely many "links" `e : E`, each with a variable in `X`; finitely many "faces" `p : F`.
In one time step each link moves by the symmetric Markov kernel `q`, and each face `p` has a bounded
energy `x p` that reads only the links of `supp p`. The coupling of the faces is `b`. -/
structure Model (X : Type u) [TopologicalSpace X] [MeasurableSpace X] (μ : Measure X)
    (E : Type v) (F : Type w) where
  q : X → X → ℝ
  q_cont : Continuous (Function.uncurry q)
  q_pos : ∀ x y, 0 < q x y
  q_symm : ∀ x y, q x y = q y x
  q_mass : ∀ x, ∫ y, q x y ∂μ = 1
  supp : F → Finset E
  x : F → (E → X) → ℝ
  x_cont : ∀ p, Continuous (x p)
  x_local : ∀ p U V, (∀ e ∈ supp p, U e = V e) → x p U = x p V
  x_bound : ∀ p U, |x p U| ≤ 1
  b : ℝ

namespace Model
variable {X : Type u} [TopologicalSpace X] [MeasurableSpace X] {μ : Measure X}
  {E : Type v} {F : Type w} [Fintype E] [Fintype F]

def action (M : Model X μ E F) (U : E → X) : ℝ := ∑ p, M.x p U

/-- The transfer kernel: half of the face energies at each end, free motion of the links between. -/
def step (M : Model X μ E F) (U V : E → X) : ℝ :=
  Real.exp (M.b / 2 * M.action U) * (∏ e, M.q (U e) (V e)) * Real.exp (M.b / 2 * M.action V)

end Model

/-- Exchange inequality at the times `N * D`: the product of the kernels is almost unchanged when
the two final points are exchanged. -/
def CrossRatio {Y : Type u} [MeasurableSpace Y] (ν : Measure Y) (T : Y → Y → ℝ) (D : ℕ) (C : ℝ) :
    Prop :=
  ∀ N : ℕ, 1 ≤ N → ∀ U V U' V' : Y,
    (1 - C * (1 / 2) ^ N) * (iter ν T (N * D - 1) U U' * iter ν T (N * D - 1) V V') ≤
      iter ν T (N * D - 1) U V' * iter ν T (N * D - 1) V U'

/-- Gap `m`: a continuous, strictly positive eigenfunction `ψ` with eigenvalue `lam > 0`, and
`‖T f‖ ≤ lam * exp (-m) * ‖f‖` for every square integrable `f` orthogonal to `ψ`. -/
def HasGap {Y : Type u} [TopologicalSpace Y] [MeasurableSpace Y] (ν : Measure Y) (T : Y → Y → ℝ)
    (m : ℝ) : Prop :=
  ∃ (ψ : Y → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧
    (∀ U, ∫ U', T U U' * ψ U' ∂ν = lam * ψ U) ∧
    ∀ f : Y → ℝ, MemLp f 2 ν → ∫ U, f U * ψ U ∂ν = 0 →
      ∫ U, (∫ U', T U U' * f U' ∂ν) ^ 2 ∂ν ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂ν

end WeakSpatial
