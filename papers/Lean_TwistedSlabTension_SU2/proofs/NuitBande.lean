import Mathlib

/-! A strip of n + 1 edges with n interior layers. Both endpoints are retained. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

abbrev Read (X U : Type) (l : ℕ) := (Fin (l + 1) → X) → (Fin l → U) → ℝ

def ends (x y : X) (z : Fin n → X) : Fin (n+1+1) → X :=
  Fin.cons x (Fin.snoc z y)

def wt (a : X → U → X → ℝ) : Read X U l :=
  fun x u => ∏ i, a (x i.castSucc) (u i) (x i.succ)

def law (μ : Measure X) (l : ℕ) := Measure.pi fun _ : Fin l => μ

def ker (μ : Measure X) (ν : Measure U) (n : ℕ) (F : Read X U (n+1)) (x y : X) :=
  ∫ z, ∫ u, F (ends x y z) u ∂law ν (n+1) ∂law μ n

def back [Inv U] (F : Read X U l) : Read X U l :=
  fun x u => F (fun i => x i.rev) (fun i => (u i.rev)⁻¹)

end Tension.Strip.Path
