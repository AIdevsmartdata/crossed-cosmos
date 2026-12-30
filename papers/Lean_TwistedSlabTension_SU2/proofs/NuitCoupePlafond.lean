import Scales

/-!
The fourth holonomy sector also bounds the splitting at width 9N.
Only the odd cubic seed is needed for this estimate.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
set_option maxHeartbeats 600000
variable {S : Sectors} {N : ℕ}

lemma small_square_tail (hn : 1 ≤ N)
    (hu : S.odd.Y (9*N) (3*N)^3 ≤ 1.00828 * S.odd.Y (9*N) (9*N)) :
    S.odd.r (9*N) (9*N) ≤ (0.00276:ℝ)^3 := by
  have h3 : 1 ≤ 3*N := by omega
  have h9 : 1 ≤ 9*N := by omega
  have h0 := S.odd.r_nonneg h9 h3
  have ha := S.odd.anti h9 h3 (show 3*N ≤ 9*N by omega)
  have hc := S.odd.cube h9 h3
  have hr := Triplement.ratio S.odd.trip (9*N) (3*N) h9 h3
  simp only [Sector.trip, show 3*(3*N) = 9*N by ring] at hr hc
  have hm : (1 + S.odd.r (9*N) (3*N))^3 ≤
      (1 + (0.00828 : ℝ)) * (1 + S.odd.r (9*N) (9*N)) := by
    apply le_of_mul_le_mul_right _ (S.odd.Y_pos h9 h9)
    rw [hr]
    have hh := S.odd.r_nonneg h9 h9
    linarith only [mul_le_mul_of_nonneg_left hu
      (show 0 ≤ 1 + S.odd.r (9*N) (9*N) by linarith)]
  have hs := (Triplement.small h0 (d := 0.00828) (by norm_num) (by norm_num) ha hc hm).2
  exact hc.trans (pow_le_pow_left₀ h0 (by linarith) 3)

theorem split_ceiling (hn : 1 ≤ N)
    (hu : S.odd.Y (9*N) (3*N)^3 ≤ 1.00828 * S.odd.Y (9*N) (9*N))
    (hv : S.even.Y (9*N) (9*N) ≤ (1 + 1/10^13 : ℝ) * S.odd.Y (9*N) (9*N)) :
    (N:ℝ) * S.gap (9*N) ≤ 24/10^10 := by
  have h9 : 1 ≤ 9*N := by omega
  have ho := S.odd.Y_pos h9 h9
  have he := S.even.Y_pos h9 h9
  have ht := small_square_tail hn hu
  have hi := S.odd.r_nonneg h9 h9
  have hl := Real.log_le_sub_one_of_pos (by positivity : 0 < 1 + S.odd.r (9*N) (9*N))
  have hg := Real.log_le_log (pow_pos (S.even.top_pos _ h9) _)
    ((S.even.Y_low h9 h9).trans hv)
  have hp := S.odd.top_pos _ h9
  rw [Real.log_pow, Real.log_mul (by positivity) ho.ne', S.odd.form _ _ h9 h9,
    Real.log_mul (by positivity) (by positivity), Real.log_pow] at hg
  have hh := Real.log_le_sub_one_of_pos (show (0:ℝ) < 1 + 1/10^13 by norm_num)
  push_cast at hg
  unfold gap
  linarith only [hg,hh,ht,hl]

lemma exp_nine : Real.exp (-13.59) ≤ (1257:ℝ)/10^9 := by
  have h1 : (2.71828 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
  have h2 : (1 + 0.59/64 : ℝ) ≤ Real.exp (0.59/64) := by
    rw [add_comm]
    exact Real.add_one_le_exp _
  have h := mul_le_mul (pow_le_pow_left₀ (by norm_num) h1 13)
    (pow_le_pow_left₀ (by norm_num) h2 64) (by positivity) (by positivity)
  rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add,
    show (↑(13:ℕ) : ℝ) * 1 + ↑(64:ℕ) * (0.59/64) = 13.59 by norm_num] at h
  rw [Real.exp_neg, ← one_div,div_le_iff₀ (Real.exp_pos _)]
  exact le_trans (by norm_num) (mul_le_mul_of_nonneg_left h (by norm_num : (0:ℝ) ≤ 1257 / 10^9))

#print axioms split_ceiling
#print axioms exp_nine
end Tension.Sectors
