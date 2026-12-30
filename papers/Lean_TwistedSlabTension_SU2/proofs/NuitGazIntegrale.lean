import NuitGazSignes
import NuitGazCoefficients
import NuitDisqueColonne

/-! A true Wilson integral for every assignment of the signs.
The coupling enters at exactly one normalized trace per plaquette. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
open scoped BigOperators
set_option maxHeartbeats 960000

variable {N M t : ℕ}

lemma coefficient_column [∀ i, NeZero (sides N M t i)]
    (q : Field (sides N M t) 1) (p : Point (sides N M t)) :
    |Central.c q p| ≤ (N:ℝ)^2 := by
  rw [← countColumn p, Central.c]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun x _ => ?_)
  split
  · exact Central.cost_bounded _
  · rw [abs_zero]

theorem signed_integral {β : ℝ} [NeZero t] [NeZero M]
    (_hb : 0 < β) (hn : 1 ≤ N) (hm : 1 ≤ M) (ht : 1 ≤ t) :
    SignedIntegral β N M t := by
  let L := sides N M t
  haveI : ∀ i, NeZero (L i) := sides_pos hn hm ht
  refine ⟨Field L 1, inferInstance, du L 1, Central.w β, Central.c, Central.w_nonneg β,
    coefficient_column, ?_⟩
  intro s
  rw [boxZ,dif_pos ⟨hn,hm,ht⟩]
  exact Central.signed_shift (L := L) β s

#print axioms signed_integral
end Disk.Wilson
