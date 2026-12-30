import NuitLargeANorm

/-! The sign detector loses at most twice the dimensionless splitting.
This is uniform in the spacing of the lattice. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
set_option maxHeartbeats 600000
variable {N M : ℕ}

lemma separation_price (hn : 1 ≤ N) :
    1 ≤ 2 * (N:ℝ) * (1 - Real.exp (-(1.51/(N:ℝ)))) := by
  have hn' : 1 ≤ (N:ℝ) := by exact_mod_cast hn
  have hp : 0 < (N:ℝ) := by linarith
  let z := Real.exp (-(1.51/(N:ℝ)))
  have hz : 0 ≤ z := (Real.exp_pos _).le
  have h : (1.51 + (N:ℝ)) * z ≤ N := by
    have hh := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (1.51/(N:ℝ))) hp.le
    rw [mul_add,mul_div_cancel₀ _ hp.ne',mul_one] at hh
    unfold z
    rw [Real.exp_neg,← div_eq_mul_inv,div_le_iff₀ (Real.exp_pos _)]
    exact hh
  change 1 ≤ 2 * (N:ℝ) * (1 - z)
  have he : 0 ≤ N * (1 - z : ℝ) := by linarith
  have he' : 0 ≤ 1 - z := nonneg_of_mul_nonneg_right he hp
  nlinarith only [h, mul_nonneg (sub_nonneg.mpr hn') he', he]

theorem sign_price {S : Sectors} (hm : 1 ≤ M) (hn : 1 ≤ N) {a z : ℝ}
    (ha : |a| ≤ z)
    (ht : S.odd.top M ≤ S.even.top M *
      (a^2 + Real.exp (-(1.51/(N:ℝ))) * (1 - a^2))) :
    1 - 2 * (N:ℝ) * S.gap M ≤ z^2 := by
  have hp := S.even.top_pos M hm
  have hq := S.odd.top_pos M hm
  have hx : 1 - S.gap M ≤ S.odd.top M / S.even.top M := by
    have h := Real.add_one_le_exp (Real.log (S.odd.top M) - Real.log (S.even.top M))
    rw [Real.exp_sub,Real.exp_log hq, Real.exp_log hp] at h
    unfold Sectors.gap
    linarith only [h]
  have hy := hx.trans ((div_le_iff₀ hp).mpr (by rw [mul_comm]; exact ht))
  have hr := Real.exp_le_one_iff.mpr (neg_nonpos.mpr (show 0 ≤ 1.51/(N:ℝ) by positivity))
  have hu : (1 - z^2) * (1 - Real.exp (-(1.51/(N:ℝ)))) ≤ S.gap M := by
    have hw := pow_le_pow_left₀ (abs_nonneg _) ha 2
    rw [sq_abs] at hw
    linarith only [hy,mul_nonneg (sub_nonneg.mpr hw) (sub_nonneg.mpr hr)]
  have he : 0 ≤ S.gap M := sub_nonneg.mpr (Real.log_le_log hq (Tension.After.odd_le_top S hm))
  by_cases hz : 1 ≤ z^2
  · exact (sub_le_self _ (by positivity)).trans hz
  have h1 := mul_le_mul_of_nonneg_left (separation_price hn) (sub_nonneg.mpr (le_of_not_ge hz))
  have h2 := mul_le_mul_of_nonneg_left hu (show 0 ≤ 2*(N:ℝ) by positivity)
  linarith only [h1,h2]

#print axioms sign_price
end Tension.Detect
