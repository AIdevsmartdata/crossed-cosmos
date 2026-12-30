import NuitBande

/-! Reversing the path exchanges its two endpoints. Interior sections
are read in reverse order and the temporal links are inverted. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
variable {X U : Type} {n l : ℕ}

lemma ends_back (x y : X) (z : Fin n → X) :
    (fun i => ends x y z i.rev) = ends y x (fun i => z i.rev) := by
  funext i
  refine Fin.cases ?_ (fun j => ?_) i
  · simp [ends,Fin.rev_zero,← Fin.succ_last]
  · refine Fin.lastCases ?_ (fun k => ?_) j
    · simp [ends,Fin.rev_last]
    · simp only [ends,Fin.rev_succ,Fin.rev_castSucc,Fin.castSucc_succ,
        Fin.cons_succ,Fin.snoc_castSucc]

lemma wt_back [Inv U] {a : X → U → X → ℝ} (ha : ∀ x u y, a x u y = a y u⁻¹ x) :
    back (wt a : Read X U l) = wt a := by
  funext x u
  unfold back wt
  refine Fintype.prod_equiv Fin.revPerm _ _ fun i => ?_
  dsimp only
  rw [Fin.rev_castSucc,Fin.rev_succ]
  exact (ha _ _ _).symm

variable [MeasurableSpace X] [MeasurableSpace U]

lemma ker_back [InvolutiveInv U] (μ : Measure X) (ν : Measure U)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (hi : MeasurePreserving (fun u : U => u⁻¹) ν ν)
    (n : ℕ) (F : Read X U (n+1)) (x y : X) :
    ker μ ν n (back F) x y = ker μ ν n F y x := by
  let e := MeasurableEquiv.ofInvolutive _ (show Function.Involutive
    (fun u : U => u⁻¹) from inv_inv) hi.measurable
  let r := MeasurableEquiv.arrowCongr' (Fin.revPerm (n := n)) (MeasurableEquiv.refl X)
  let s := MeasurableEquiv.arrowCongr' (Fin.revPerm (n := n+1)) e
  have hr : MeasurePreserving r (law μ n) (law μ n) :=
    measurePreserving_arrowCongr' _ _ _ _ (fun _ => MeasurePreserving.id _)
  have hs : MeasurePreserving s (law ν (n+1)) (law ν (n+1)) :=
    measurePreserving_arrowCongr' _ _ _ _ (fun _ => hi)
  unfold ker
  conv_rhs => rw [← hr.integral_comp']
  refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
  dsimp only [back]
  rw [ends_back]
  exact hs.integral_comp' (g := F (ends y x (r z)))

#print axioms wt_back
#print axioms ker_back
end Tension.Strip.Path
