import GasSector

/-!
# Summing the volume and link-noise terms in the gas comparison

A step indexed by i lands on the side at i, not i+1. The geometric
payment below is therefore in terms of the volume at h for every period n.
Only the noise term pays the bound on the ratio of good masses.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Lattice Wilson RG RG.Supply Org
open scoped BigOperators Classical

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D}

abbrev gasVolume (S : Schedule) (n i : ℕ) : ℝ :=
  (Fintype.card (Site (S.side i n)) : ℝ)

lemma gasVolume_step (S : Schedule) (n i : ℕ) :
    81 * gasVolume S n i ≤ gasVolume S n (i+1) := by
  have he : (S.side (i+1) n).val = (S.side i n).val * (S.block i).val := by
    simp only [Schedule.side, Schedule.denominator, PNat.mul_coe, Nat.mul_assoc]
  have hL : 81 ≤ (S.block i).val ^ 4 :=
    Nat.pow_le_pow_left (S.block_large i) 4
  have hc : 81 * Fintype.card (Site (S.side i n)) ≤
      Fintype.card (Site (S.side (i+1) n)) := by
    rw [site_card, site_card, he, mul_pow, Nat.mul_comm 81]
    exact Nat.mul_le_mul_left _ hL
  unfold gasVolume
  exact_mod_cast hc

/-- The factor 80 can be dropped when only a uniform payment is needed. -/
theorem gasVolume_telescope (S : Schedule) (n h : ℕ) :
    80 * (∑ i ∈ Finset.range h, gasVolume S n i) ≤
      gasVolume S n h - gasVolume S n 0 := by
  rw [Finset.mul_sum, ← Finset.sum_range_sub (gasVolume S n) h]
  refine Finset.sum_le_sum fun i _ => ?_
  linarith only [gasVolume_step S n i]

theorem gasVolume_sum (S : Schedule) (n h : ℕ) :
    (∑ i ∈ Finset.range h, gasVolume S n i) ≤ gasVolume S n h := by
  have hz : 0 ≤ gasVolume S n 0 := Nat.cast_nonneg _
  have hs : 0 ≤ ∑ i ∈ Finset.range h, gasVolume S n i :=
    Finset.sum_nonneg fun _ _ => Nat.cast_nonneg _
  linarith only [gasVolume_telescope S n h, hz, hs]

lemma gasAllowance_bar (a : Levels G) (slope : 0 ≤ G.slopeConstant) (i : ℕ) :
    a.clock.allowance i ≤ (Real.sqrt a.clock.bar)⁻¹ ^ ((11 : ℝ)/5) := by
  have hs (j : ℕ) : 0 ≤ a.S.scale j := by
    induction j with
    | zero => rw [Schedule.scale_zero]
    | succ j ih =>
      rw [Schedule.scale_succ]
      exact add_nonneg ih (Real.log_nonneg (by exact_mod_cast (a.S.block j).property))
  have hb : a.clock.bar ≤ a.clock.hatBeta i :=
    le_add_of_nonneg_right (mul_nonneg slope (hs i))
  unfold Calendar.allowance Calendar.hatCoupling
  exact Real.rpow_le_rpow (inv_nonneg.mpr (Real.sqrt_nonneg _))
    (inv_anti₀ (Real.sqrt_pos.mpr a.clock.bar_pos) (Real.sqrt_le_sqrt hb)) (by norm_num)

theorem gasCost_sum (A : Alloy X D) (n h : ℕ) (slope : 0 ≤ G.slopeConstant) :
    (∑ i ∈ Finset.range h, gasCost A n i) ≤
      gasVolume A.B.a.S n h * (Real.sqrt A.B.a.clock.bar)⁻¹ ^ ((11 : ℝ)/5) / 32 := by
  let c : ℝ := (Real.sqrt A.B.a.clock.bar)⁻¹ ^ ((11 : ℝ)/5)
  have hc : 0 ≤ c := Real.rpow_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)) _
  calc
    _ ≤ ∑ i ∈ Finset.range h, gasVolume A.B.a.S n i * c / 32 := by
      refine Finset.sum_le_sum fun i _ => ?_
      exact div_le_div_of_nonneg_right
        (mul_le_mul_of_nonneg_left (gasAllowance_bar A.B.a slope i) (Nat.cast_nonneg _))
        (by norm_num)
    _ = (∑ i ∈ Finset.range h, gasVolume A.B.a.S n i) * c / 32 := by
      rw [← Finset.sum_div, ← Finset.sum_mul]
    _ ≤ _ := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right (gasVolume_sum A.B.a.S n h) hc) (by norm_num)

lemma priceNoise_nonneg (A : Alloy X D) (n i : ℕ) {M : ℝ} (hM : 0 ≤ M) :
    0 ≤ priceNoise A n M i :=
  mul_nonneg (Nat.cast_nonneg _) (mul_nonneg hM (Real.exp_pos _).le)

theorem priceNoise_sum (A : Alloy X D) (n h : ℕ) {M : ℝ} (hM : 0 ≤ M) :
    (∑ i ∈ Finset.range h, priceNoise A n M i) ≤
      4 * gasVolume A.B.a.S n h * M * Real.exp (-100*A.B.a.clock.bar) := by
  let c := 4 * M * Real.exp (-100*A.B.a.clock.bar)
  have hc : 0 ≤ c := mul_nonneg (mul_nonneg (by norm_num) hM) (Real.exp_pos _).le
  calc
    _ = ∑ i ∈ Finset.range h, gasVolume A.B.a.S n i * c := by
      refine Finset.sum_congr rfl fun i _ => ?_
      unfold priceNoise gasVolume c
      rw [Fintype.card_prod, Fintype.card_fin]
      push_cast
      ring
    _ = (∑ i ∈ Finset.range h, gasVolume A.B.a.S n i) * c := (Finset.sum_mul ..).symm
    _ ≤ gasVolume A.B.a.S n h * c :=
      mul_le_mul_of_nonneg_right (gasVolume_sum A.B.a.S n h) hc
    _ = _ := by unfold c; ring

/-- A single bound gives all the smallness premises of postingGasSector. -/
theorem priceNoise_small (A : Alloy X D) (n h : ℕ) {M : ℝ} (hM : 0 ≤ M)
    (small : 4 * gasVolume A.B.a.S n h * M * Real.exp (-100*A.B.a.clock.bar) ≤ 1 / 2) :
    ∀ i < h, priceNoise A n M i ≤ 1 / 2 := by
  intro i hi
  have hl : priceNoise A n M i ≤ ∑ j ∈ Finset.range h, priceNoise A n M j :=
    Finset.single_le_sum (f := priceNoise A n M)
      (fun j _ => priceNoise_nonneg A n j hM) (Finset.mem_range.mpr hi)
  exact hl.trans ((priceNoise_sum A n h hM).trans small)

set_option maxHeartbeats 1200000 in
/-- Substitute a uniform good-mass ratio directly in the conclusion of the
sector iteration. There is no volume-dependent multiplier on gasCost. -/
theorem GasConclusion.fees {n h : ℕ} {T : gasSets A n}
    {Q : ∀ i, i ≤ h → PostRep A n i} {M W : ℝ}
    (result : GasConclusion T Q (priceNoise A n M))
    (slope : 0 ≤ G.slopeConstant) (hM : 0 ≤ M) (hW : 0 ≤ W)
    (ratio : ∀ i < h, openMass Q (i+1) / bucket (marked T) Q (i+1) ≤ W) :
    Real.log (bucket T Q h / bucket (marked T) Q h) ≤
      Real.log (bucket T Q 0 / bucket (marked T) Q 0) +
        (gasVolume A.B.a.S n h * (Real.sqrt A.B.a.clock.bar)⁻¹ ^ ((11 : ℝ)/5) / 32 +
          (2+W) * (4 * gasVolume A.B.a.S n h * M * Real.exp (-100*A.B.a.clock.bar))) := by
  refine result.2.trans (add_le_add le_rfl ?_)
  calc
    _ ≤ ∑ i ∈ Finset.range h, (gasCost A n i + (2+W) * priceNoise A n M i) := by
      refine Finset.sum_le_sum fun i hi => ?_
      have he := mul_le_mul_of_nonneg_left (ratio i (Finset.mem_range.mp hi))
        (priceNoise_nonneg A n i hM)
      rw [← mul_div_assoc] at he
      rw [add_mul, ← add_assoc, mul_comm W]
      exact add_le_add le_rfl he
    _ = (∑ i ∈ Finset.range h, gasCost A n i) +
        (2+W) * ∑ i ∈ Finset.range h, priceNoise A n M i := by
      rw [Finset.sum_add_distrib, Finset.mul_sum]
    _ ≤ _ := add_le_add (gasCost_sum A n h slope)
      (mul_le_mul_of_nonneg_left (priceNoise_sum A n h hM) (by positivity))

end YM.PhysicalNext.Repeat.ClearanceR
