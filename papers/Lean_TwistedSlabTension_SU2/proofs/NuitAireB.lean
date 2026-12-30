import Mathlib

/-!
Scalar and finite-colour kernels for rectangular Wilson loops.
Only powers of strictly positive order are interpreted.
-/
set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory

variable {X : Type} [MeasurableSpace X] {d : ℕ}

def pow (μ : Measure X) (K : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => fun _ _ => 0
  | 1 => K
  | n+2 => fun x y => ∫ z, K x z * pow μ K (n+1) z y ∂μ

def Z (μ : Measure X) (K : X → X → ℝ) (M : ℕ) : ℝ :=
  ∫ x, pow μ K M x x ∂μ

def W (μ : Measure X) (K : X → X → ℝ)
    (L : X × Fin d → X × Fin d → ℝ) (B : X → Fin d → ℝ) (u M : ℕ) : ℝ :=
  ∫ x, ∫ y, (∑ i, ∑ j, B x i * pow (μ.prod Measure.count) L u (x,i) (y,j) * B y j) *
    pow μ K (M-u) y x ∂μ ∂μ

def Model (Y : ℕ → ℝ) (w : ℕ → ℕ → ℝ) (E : ℕ → ℝ) : Prop :=
  ∃ (X : Type) (_ : TopologicalSpace X) (_ : MeasurableSpace X)
    (_ : BorelSpace X) (_ : T2Space X) (_ : CompactSpace X) (_ : SecondCountableTopology X)
    (μ : Measure X) (_ : IsFiniteMeasure μ) (d : ℕ)
    (K : X → X → ℝ) (L : X × Fin d → X × Fin d → ℝ) (B : X → Fin d → ℝ),
    Continuous (Function.uncurry K) ∧ Continuous (Function.uncurry L) ∧ Continuous B ∧
    (∀ x y, K x y = K y x) ∧ (∀ x y, L x y = L y x) ∧
    (∀ x, ∑ i, (B x i)^2 ≤ 1) ∧
    (∀ M : ℕ, 0 < M → Y M = Z μ K M) ∧
    (∀ u M : ℕ, 0 < u → u < M → w u M = W μ K L B u M) ∧
    (∀ M : ℕ, 0 < M → E M = Z (μ.prod Measure.count) L M)

#print axioms Model
end Area
