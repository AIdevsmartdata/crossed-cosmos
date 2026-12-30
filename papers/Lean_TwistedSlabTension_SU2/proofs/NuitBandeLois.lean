import NuitBandeCible
import NuitBandeDecoupe
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

open ChaineHaar

def Good (F : Read X U n) : Prop :=
  Measurable (Function.uncurry F) ∧ ∃ c : ℝ, ∀ x u, |F x u| ≤ c

structure Laws (μ : Measure X) (ν : Measure U) : Prop where
  bounded : ∀ {n : ℕ} (F : Read X U (n+1)), Good F → Noyau.Borne (ker μ ν n F)
  base : ∀ (a : X → U → X → ℝ) (x y : X),
    ker μ ν 0 (wt a) x y = ∫ u, a x u y ∂ν
  compose : ∀ {n m : ℕ} (F : Read X U (n+1)) (G : Read X U (m+1)),
    Good F → Good G → ∀ x y, ker μ ν (n+1+m) (cat (r := n+1) (s := m+1) F G) x y =
      ∫ t, ker μ ν n F x t * ker μ ν m G t y ∂μ
  cycle : ∀ {n m : ℕ} (F : Read X U (n+1)) (G : Read X U (m+1)),
    Good F → Good G →
      (∫ z, close (cat (r := n+1) (s := m+1) F G) z ∂law (μ.prod ν) (n+1+(m+1))) =
      ∫ x, ∫ y, ker μ ν n F x y * ker μ ν m G y x ∂μ ∂μ
end Tension.Strip.Path
