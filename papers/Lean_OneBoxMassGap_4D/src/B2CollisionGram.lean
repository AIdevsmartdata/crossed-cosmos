/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Collision

/-! Conditional finite spectral calculation. Assumptions of Gram origin
are named below. This file does not establish a bound on a Wilson torus. -/
noncomputable section
namespace YM.Collision
open scoped BigOperators
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {ι : Type*}

theorem gram_cut (s : Finset ι) (d a : ι → ℝ) (r w δ D : ℝ)
    (tail : w^2 ≤ D) (hw : ∑ i ∈ s, d i^2 = w)
    (hr : r^2 = 1-w) (hrow : ∑ i ∈ s, d i * a i = r*w*(1-δ))
    (hgram : δ^2 + 4*(∑ i ∈ s, a i^2) ≤ D) (hD : D ≤ 0.0869) :
    40*w < r^2 := by
  have hn : 0 ≤ w := hw ▸ Finset.sum_nonneg fun i _ => sq_nonneg (d i)
  have he : w ≤ 1 := by linarith [sq_nonneg r]
  rw [hr]
  rcases hn.eq_or_lt with h|h
  · rw [← h]; norm_num
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq s d a
  rw [hw,hrow] at hcs
  have hq : w*(1-w)*(1-δ)^2 ≤ ∑ i ∈ s, a i^2 := by
    apply le_of_mul_le_mul_left _ h
    calc
      _ = (r*w*(1-δ))^2 := by rw [←hr]; ring
      _ ≤ _ := hcs
  exact cutoff (δ:=δ) hn he tail (by linarith only [hq,hgram]) hD

theorem finite_test (s : Finset ι) (d a : ι → ℝ) (r w δ D : ℝ)
    (hd : ∀ i ∈ s, 0 ≤ d i) (hp : 0 < r)
    (tail : w^2 ≤ D) (hw : ∑ i ∈ s, d i^2 = w)
    (hr : r^2 = 1-w) (hrow : ∑ i ∈ s, d i * a i = r*w*(1-δ))
    (hgram : δ^2 + 4*(∑ i ∈ s, a i^2) ≤ D) (hD : D ≤ 0.0869) :
    (1+∑ i ∈ s, (d i/r)^3)^4 ≤ (1.01402:ℝ)*(1+∑ i ∈ s, (d i/r)^4)^3 := by
  have H := gram_cut s d a r w δ D tail hw hr hrow hgram hD
  apply concentration s (fun i => d i/r) (fun i hi => div_nonneg (hd i hi) hp.le)
  simp_rw [div_pow]
  rw [← Finset.sum_div,hw,div_le_div_iff₀ (pow_pos hp 2) (by norm_num : (0:ℝ) < 40)]
  linarith only [H]

#print axioms gram_cut
#print axioms finite_test
end YM.Collision
