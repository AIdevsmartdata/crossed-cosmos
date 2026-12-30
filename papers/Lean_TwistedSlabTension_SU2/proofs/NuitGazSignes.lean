import YM.Copies.Familles

/-! Conditional weights of one auxiliary sign on each long-plane plaquette. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory YM.Copies
open scoped BigOperators

def SignedIntegral (β : ℝ) (N M t : ℕ) [NeZero t] [NeZero M] : Prop :=
  let I := ZMod t × ZMod M
  ∃ (X : Type) (_ : MeasurableSpace X) (μ : Measure X) (w : X → ℝ) (c : X → I → ℝ),
    (∀ x, 0 ≤ w x) ∧ (∀ x i, |c x i| ≤ (N:ℝ)^2) ∧
    ∀ s : I → Bool,
      Integrable (fun x => w x * ∏ i, Real.exp (β * (if s i then -1 else 1) * c x i)) μ ∧
      (∫ x, w x * ∏ i, Real.exp (β * (if s i then -1 else 1) * c x i) ∂μ) =
        boxZ β N (decide ((∏ i, (if s i then -1 else 1 : ℝ)) = -1)) M t

end Disk.Wilson
