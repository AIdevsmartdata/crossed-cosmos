import YM.Copies.L7.Vitesse

/-! No interchange of a regulator limit and an infinite multimode series.
All sums are finite. The threshold does not depend on a background. -/
noncomputable section
namespace YM.Copies.L7
open Finset Filter _root_.L7

variable {b : ℕ}

def lowW (p : Waves b) : ℝ := (1/3000:ℝ)^(rad p) * (1/2:ℝ)^(sz p)
def dampW (p : Waves b) : ℝ := Real.exp (-massW p.1 p.2)

lemma damping_grid : ∃ c : ℝ, 0 < c ∧ ∀ (b : ℕ), 0 < b → ∀ p : Waves b,
    dampW p ≤ lowW p + Real.exp (-(c*b)) := by
  obtain ⟨δ,hδ,hlow⟩ := low_slope
  refine ⟨3*δ,by positivity,?_⟩
  intro b hb p
  by_cases h : speedW (transverse p.1 p.2) ≤ δ
  · have hl := hlow b p hb h
    have hrad : ((rad p - 1:ℕ):ℝ) + 1 = (rad p:ℝ) := by exact_mod_cast Nat.sub_add_cancel (radius_limits p).1
    have hr := shell_radius (sx p:ℝ) (sy p:ℝ) (sz p) (R:=rad p-1) (by
      rw [hrad]
      exact rad_square p)
    rw [hrad] at hr
    refine le_add_of_le_of_nonneg ?_ (Real.exp_pos _).le
    calc
      _ ≤ Real.exp (-(36 * 3 / 13)) ^ rad p * Real.exp (-(10 * 3 / 39)) ^ sz p := by
        unfold dampW
        rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, Real.exp_le_exp]
        linarith only [hl,hr]
      _ ≤ lowW p := mul_le_mul (pow_le_pow_left₀ (Real.exp_pos _).le decayLow36 _)
        (pow_le_pow_left₀ (Real.exp_pos _).le decayLow10 _) (by positivity) (by positivity)
  · refine le_add_of_nonneg_of_le (by unfold lowW; positivity) ?_
    unfold dampW massW
    push_cast
    rw [Real.exp_le_exp]
    linarith only [mul_le_mul_of_nonneg_left (le_of_not_ge h) (by positivity : 0 ≤ (b:ℝ))]

lemma upper_wave {r z x : ℝ} (hx : 0 < x) (hb : x ≤ 1/100) (h : x ≤ r + z) (hz : 0 ≤ z) :
    6*x/(1-x) ≤ 61/10*r+7*z := by
  have hh : 6*x/(1-x) ≤ 61/10*x := by
    apply (div_le_iff₀ (by linarith : 0 < 1-x)).mpr
    nlinarith
  linarith

lemma lowW_cap (p : Waves b) : lowW p ≤ 1/3000 := by
  have he := pow_le_pow_of_le_one (by norm_num : (0:ℝ) ≤ 1/3000) (by norm_num) (radius_limits p).1
  unfold lowW
  rw [pow_one] at he
  exact (mul_le_of_le_one_right (by positivity) (pow_le_one₀ (by norm_num) (by norm_num))).trans he

theorem wilson_eventually : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ 0.108 := by
  obtain ⟨c,hc,h⟩ := damping_grid
  filter_upwards [expo_volume hc, eventually_ge_atTop (1:ℕ)] with b he hb
  have hb' : (1:ℝ) ≤ b := by exact_mod_cast hb
  have hb0 : 0 < b := hb
  have hh : Real.exp (-(c*b)) < 1 / 1000 := by
    have hu := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by norm_num) hb' 3)
      (Real.exp_pos (-(c*b))).le
    linarith
  have hp (p : Waves b) : 6*dampW p/(1-dampW p) ≤ 61/10 * lowW p+7 * Real.exp (-(c*b)) :=
    upper_wave (Real.exp_pos _) (by linarith [h b hb0 p, lowW_cap p])
      (h b hb0 p) (Real.exp_pos _).le
  have hcard : Fintype.card (Waves b) = 27*b^3 := by
    simp [Waves,TransverseMode,Colour,Fintype.card_prod]
    <;> ring
  calc
    _ ≤ ∑ p : Waves b, 6*dampW p/(1-dampW p) := by
      rw [Fintype.sum_prod_type]
      exact wilson_upper hb0 (by decide)
    _ ≤ ∑ p : Waves b, (61/10 * lowW p+7 * Real.exp (-(c*b))) :=
      sum_le_sum (fun p _ => hp p)
    _ ≤ _ := by
      rw [sum_add_distrib, ← mul_sum, sum_const, card_univ, hcard, nsmul_eq_mul]
      push_cast
      have ht : (∑ p : Waves b, lowW p) ≤ 48 * (3000 / 2999^2:ℝ) := tariff_bound b
      linarith only [ht, he]

#print axioms wilson_eventually
end YM.Copies.L7
