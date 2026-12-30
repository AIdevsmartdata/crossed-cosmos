import NuitDisqueCandidat
import NuitHistoireCout
/-! The grid sum counts every tested face only once. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Filter YM YM.Lattice YM.Copies Disk.Engine.Patch81
open scoped Classical BigOperators
set_option maxHeartbeats 800000
set_option maxRecDepth 8192
variable {n : Side} {P : Field n} {m : ℕ} {K η : ℝ} {f : ℝ → ℝ}

lemma tested_inside (n : Side) :
    tested n ⊆ (Disk.Engine.Patch81.body n).toFinset ×ˢ (Finset.univ : Finset PlaqAxes) := by
  intro p hp
  exact Finset.mem_product.mpr ⟨Set.mem_toFinset.mpr (Finset.mem_filter.mp hp).2.1, Finset.mem_univ _⟩

lemma Candidate.integrated (h : Candidate f P m K η) :
    (∑ p ∈ tested n, defect P p.1 p.2.val.1 p.2.val.2 ^ 2) ≤
      ∑ x ∈ (Disk.Engine.Patch81.body n).toFinset, (n.val:ℝ)⁻¹ ^4 *
        (fieldCost f (long x 0,long x 1) (((x 0).val:ℝ)/n.val,((x 1).val:ℝ)/n.val) + 0.001) := by
  apply (Finset.sum_le_sum_of_subset_of_nonneg (tested_inside n)
    (fun p _ _ => sq_nonneg (defect P p.1 p.2.val.1 p.2.val.2))).trans
  rw [Finset.sum_product]
  exact Finset.sum_le_sum fun x hx => h.cost x (Set.mem_toFinset.mp hx)

theorem Candidates.ready (h : Candidates f) (hf : Disk.Collar.SmoothDisk f) : Ready f := by
  obtain ⟨K,hK,hs⟩ := h
  obtain ⟨N',hc⟩ := eventually_atTop.1 (cost_grid hf)
  refine ⟨K,hK, fun η hη => ?_⟩
  obtain ⟨ρ,N,hρ,hh⟩ := hs η hη
  refine ⟨ρ,max N N',hρ,fun n m hn h4 hm => ?_⟩
  obtain ⟨P,hP⟩ := hh n m ((le_max_left ..).trans hn) h4 hm
  exact ⟨P,hP.matches_ray,hP.small,hP.integrated.trans
    (hc _ ((le_max_right ..).trans hn) n rfl h4),hP.smooth⟩
#print axioms Candidates.ready
end Disk.Quat.Frame
