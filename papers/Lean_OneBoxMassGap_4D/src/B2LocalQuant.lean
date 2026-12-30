/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Local

/-! Quantitative estimates for hidden or almost degenerate transitions.
The band is measured with the squared matrix elements of the local probe. -/
noncomputable section
namespace YM.B2Local
open scoped BigOperators
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {ι : Type*} [Fintype ι] {μ x : ι → ℝ} {q u : ℝ}

theorem leak_of_band (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q)
    (hu : 0 < u) (k : ℕ) :
    leak μ x q ≤ (u-q) * band μ x q u + corr μ x (k+1)/u^k := by
  simp only [leak, band, corr, Finset.mul_sum, Finset.sum_div, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum ?_
  intro i _
  have h0 := hμ i
  have h1 := hx i
  have hv : 0 ≤ μ i * x i ^ (k+1) / u ^ k := by positivity
  split_ifs with h
  · rw [mul_comm (u-q),max_eq_left (sub_nonneg.mpr h.1)]
    exact le_add_of_le_of_nonneg
      (mul_le_mul_of_nonneg_left (sub_le_sub h.2 (le_refl q)) h0) hv
  · rw [mul_zero,zero_add]
    rcases lt_or_ge (x i) q with e|e
    · rwa [max_eq_right (sub_nonpos.mpr e.le),mul_zero]
    · have hu' := lt_of_not_ge (fun y => h ⟨e,y⟩)
      refine le_trans (mul_le_mul_of_nonneg_left
        (max_le (sub_le_self (x i) hq) h1) h0) ?_
      rw [le_div_iff₀ (by positivity : 0 < u^k), pow_succ', ← mul_assoc]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hu.le hu'.le _) (by positivity)

theorem band_of_leak {q' : ℝ} (hμ : ∀ i, 0 ≤ μ i) (hqq : q < q') :
    band μ x q' u ≤ leak μ x q / (q'-q) := by
  rw [le_div_iff₀ (sub_pos.mpr hqq),band, Finset.sum_mul]
  refine Finset.sum_le_sum ?_
  intro i _
  split_ifs with h
  · exact mul_le_mul_of_nonneg_left
      ((sub_le_sub h.1 (le_refl q)).trans (le_max_left _ _)) (hμ i)
  · rw [zero_mul]
    exact mul_nonneg (hμ i) (le_max_right _ _)

/-- Zero local penalty ignores energy differences with zero transition
matrix element. An unrestricted trace-ratio test need not share this. -/
theorem leak_zero_iff (hμ : ∀ i, 0 ≤ μ i) :
    leak μ x q = 0 ↔ ∀ i, 0 < μ i → x i ≤ q := by
  constructor
  · intro h i hi
    have hu := Finset.single_le_sum (f:=fun i => μ i * max (x i - q) 0)
      (fun j _ => mul_nonneg (hμ j) (le_max_right _ _)) (Finset.mem_univ i)
    unfold leak at h
    rw [h] at hu
    have he := (mul_le_mul_iff_right₀ hi).mp
      (show μ i * max (x i - q) 0 ≤ μ i * 0 by simpa using hu)
    exact sub_nonpos.mp ((le_max_left _ _).trans he)
  · intro h
    apply Finset.sum_eq_zero
    intro i _
    rcases (hμ i).eq_or_lt with he|hp
    · rw [← he,zero_mul]
    · rw [max_eq_right (sub_nonpos.mpr (h i hp)),mul_zero]

theorem leak_of_power (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 < q)
    (n : ℕ) {b : ℝ} (h : corr μ x (n+1) ≤ q^(n+1)*b) :
    leak μ x q ≤ q*b/((n:ℝ)+1) := by
  rw [le_div_iff₀ (by positivity)]
  apply (mul_le_mul_iff_right₀ (pow_pos hq n)).mp
  have hh := (leak_reverse hμ hx hq.le n).trans h
  rw [pow_succ] at hh
  linarith only [hh]

theorem leak_of_rare (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i)
    (hq : 0 ≤ q) (hu : 0 < u) (k : ℕ) {d b : ℝ}
    (hδ : band μ x q u ≤ d) (hb : corr μ x (k+1) ≤ b) (huq : q ≤ u) :
    leak μ x q ≤ (u-q)*d + b/u^k :=
  (leak_of_band hμ hx hq hu k).trans (add_le_add
    (mul_le_mul_of_nonneg_left hδ (sub_nonneg.mpr huq))
    (div_le_div_of_nonneg_right hb (pow_nonneg hu.le k)))

#print axioms leak_of_rare
#print axioms band_of_leak
#print axioms leak_of_power
#print axioms leak_zero_iff
end YM.B2Local

