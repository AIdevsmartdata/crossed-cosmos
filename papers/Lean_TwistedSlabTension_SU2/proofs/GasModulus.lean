import YM.Vac.Caps
import YM.RG.ActivityBounds

/-! The per-site budget for forced activities bounds the gas on every field,
including fields with flags. The cost in the exponent is extensive. -/

set_option autoImplicit false
noncomputable section

namespace YM.RG

open Lattice Wilson
open scoped BigOperators

variable {G : Gauge} {n : Side} {p : BudgetPoint} {δ w : ℝ}

/-- Dropping admissibility after taking absolute values allows all subsets
of the labels in each finite partial sum. -/
theorem Activities.gas_abs_le {a : Activities G n} (h : a.Valid p δ w)
    (U : Config G n) :
    |a.gas p U| ≤ Real.exp (Fintype.card (Site n) * w) := by
  classical
  obtain ⟨b, hb, hsite⟩ := h.boundK
  have hn (i : ℕ) : 0 ≤ b i := (hb i).1
  have hne (i : ℕ) : (a.forced i).support.Nonempty :=
    (a.forced i).inventory_ne.mono (a.forced i).inventory_sup
  have hs : Summable b := Activities.summable_charge hne hn hsite
  have htotal := sumRoot hne hn hsite
  have hterm (t : Finset ℕ) : ‖a.gasOccurrence p t U‖ ≤ ∏ i ∈ t, b i := by
    unfold Activities.gasOccurrence
    split
    · rw [norm_prod]
      exact Finset.prod_le_prod (fun _ _ => norm_nonneg _) (fun i _ => (hb i).2 U)
    · rw [norm_zero]
      exact Finset.prod_nonneg fun i _ => hn i
  have hg := (Activities.gasSeries h).absolute U
  rw [← Real.norm_eq_abs]
  refine (norm_tsum_le_tsum_norm hg).trans (hg.tsum_le_of_sum_le fun s => ?_)
  calc
    _ ≤ ∑ t ∈ s, ∏ i ∈ t, b i := Finset.sum_le_sum fun t _ => hterm t
    _ ≤ ∑ t ∈ (s.biUnion id).powerset, ∏ i ∈ t, b i :=
      Finset.sum_le_sum_of_subset_of_nonneg
        (fun t ht => Finset.mem_powerset.mpr (Finset.subset_biUnion_of_mem id ht))
        (fun _ _ _ => Finset.prod_nonneg fun i _ => hn i)
    _ = ∏ i ∈ s.biUnion id, (1 + b i) := (Finset.prod_one_add _).symm
    _ ≤ ∏ i ∈ s.biUnion id, Real.exp (b i) :=
      Finset.prod_le_prod (fun i _ => add_nonneg zero_le_one (hn i))
        (fun i _ => (add_comm 1 (b i)).le.trans (Real.add_one_le_exp (b i)))
    _ = Real.exp (∑ i ∈ s.biUnion id, b i) := (Real.exp_sum ..).symm
    _ ≤ _ := Real.exp_monotone ((hs.sum_le_tsum _ (fun i _ => hn i)).trans htotal)

end YM.RG
