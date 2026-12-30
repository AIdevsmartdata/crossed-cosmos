import Mathlib

/-!
Numerical slack for the first interval with ratio 4/3 and all
subsequent intervals with ratio 2.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector
set_option maxHeartbeats 450000

lemma exp_tail {a : ℝ} (ha : a < 1) (k : ℕ) :
    Real.exp ((k:ℝ)+a) ≤ (2.72:ℝ)^k / (1-a) := by
  have he : 1-a ≤ (Real.exp a)⁻¹ := by
    have := Real.add_one_le_exp (-a)
    rw [Real.exp_neg] at this
    linarith
  have hu : Real.exp a ≤ (1-a)⁻¹ := by
    have hp : 0 < 1-a := by linarith
    rw [← inv_inv (Real.exp a)]
    simpa only [one_div] using one_div_le_one_div_of_le hp he
  have hh : Real.exp k ≤ (2.72:ℝ)^k := by
    rw [← mul_one (k:ℝ),Real.exp_nat_mul]
    exact pow_le_pow_left₀ (Real.exp_pos 1).le
      (show Real.exp 1 ≤ 2.72 by linarith [Real.exp_one_lt_d9]) k
  rw [Real.exp_add,div_eq_mul_inv]
  exact mul_le_mul hh hu (Real.exp_pos _).le (by positivity)

lemma exp_start : (0.0037:ℝ) ≤ 1/2 * Real.exp (-4.53) := by
  rw [Real.exp_neg,← div_eq_mul_inv,le_div_iff₀ (Real.exp_pos _)]
  have he := exp_tail (show (0.53:ℝ) < 1 by norm_num) 4
  rw [show ((4:ℕ):ℝ)+0.53 = 4.53 by norm_num] at he
  linarith only [he]

lemma exp_next : (2.02:ℝ)^2*0.00058 ≤ Real.exp (-6.04) := by
  rw [Real.exp_neg,← one_div,le_div_iff₀ (Real.exp_pos _)]
  have he := exp_tail (show (0.04:ℝ) < 1 by norm_num) 6
  rw [show ((6:ℕ):ℝ)+0.04 = 6.04 by norm_num] at he
  linarith only [he]

lemma power_six {u : ℝ} (hu : 0 ≤ u) (hx : u ≤ 0.00058) :
    (1+u)^6 ≤ 1 + 3*(2.02*u) := by
  have h : 6 + 15*u + 20*u^2 + 15*u^3 + 6*u^4 + u^5 ≤ (6.06:ℝ) := by
    calc
      _ ≤ (6:ℝ) + 15*0.00058 + 20*0.00058^2 + 15*0.00058^3 + 6*0.00058^4 + 0.00058^5 := by
        gcongr
      _ ≤ _ := by norm_num
  linarith only [mul_le_mul_of_nonneg_right h hu]

#print axioms exp_next
end Tension.Sector
