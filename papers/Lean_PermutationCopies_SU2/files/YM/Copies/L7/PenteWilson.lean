import Mathlib
noncomputable section
namespace YM.Copies.L7


open Filter
open scoped Topology

-- Use Real.hasDerivAt_sin 0, hasDerivAt_iff_tendsto_slope_zero or hasDerivAt_iff_tendsto_slope, and Metric.eventually_nhds_iff.
theorem sin_near : ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, 0 ≤ t → t ≤ δ → (99/100:ℝ)*t ≤ Real.sin t := by
  have hderiv : HasDerivAt Real.sin 1 0 := by
    simpa using Real.hasDerivAt_sin (0 : ℝ)
  have htend := hasDerivAt_iff_tendsto_slope_zero.mp hderiv
  have hev := htend.eventually
    (Ioi_mem_nhds (show (99 / 100 : ℝ) < 1 by norm_num))
  rw [eventually_nhdsWithin_iff] at hev
  rw [Metric.eventually_nhds_iff] at hev
  obtain ⟨ε, hε, hbound⟩ := hev
  refine ⟨ε / 2, by linarith, ?_⟩
  intro t ht_nonneg ht_le
  rcases ht_nonneg.eq_or_lt with rfl | ht_pos
  · norm_num
  · have ht_ne : t ≠ 0 := ne_of_gt ht_pos
    have hdist : dist t 0 < ε := by
      rw [Real.dist_eq, sub_zero, abs_of_pos ht_pos]
      linarith
    have hlt := hbound hdist (by simpa using ht_ne)
    simp only [zero_add, Real.sin_zero, sub_zero] at hlt
    have hlt' : (99 / 100 : ℝ) < Real.sin t / t := by
      simpa [smul_eq_mul, div_eq_mul_inv, mul_comm] using hlt
    exact ((lt_div_iff₀ ht_pos).mp hlt').le


-- Use Real.hasDerivAt_sinh 0 and the slope limit or a direct bound via the exponential.
theorem sinh_near : ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, 0 ≤ t → t ≤ δ → Real.sinh t ≤ (101/100:ℝ)*t := by
  refine ⟨1 / 100, by norm_num, ?_⟩
  intro t ht htδ
  have ht1 : t < 1 := by linarith
  have hpos : 0 < 1 - t := by linarith
  have hexp_neg : 1 - t ≤ Real.exp (-t) := by
    have h := Real.add_one_le_exp (-t)
    linarith
  have hexp_mul : Real.exp t * Real.exp (-t) = 1 := by
    rw [← Real.exp_add]
    simp
  have hexp_upper : Real.exp t ≤ (1 - t)⁻¹ := by
    rw [inv_eq_one_div, le_div_iff₀ hpos]
    calc
      Real.exp t * (1 - t) ≤ Real.exp t * Real.exp (-t) :=
        mul_le_mul_of_nonneg_left hexp_neg (Real.exp_pos t).le
      _ = 1 := hexp_mul
  have hsinh : Real.sinh t ≤ ((1 - t)⁻¹ - (1 - t)) / 2 := by
    rw [Real.sinh_eq]
    linarith
  have hden : 0 < 2 * (1 - t) := by positivity
  have hcoef : (2 - t) / (2 * (1 - t)) ≤ (101 / 100 : ℝ) := by
    rw [div_le_div_iff₀ hden (by norm_num : (0 : ℝ) < 100)]
    nlinarith
  calc
    Real.sinh t ≤ ((1 - t)⁻¹ - (1 - t)) / 2 := hsinh
    _ = t * ((2 - t) / (2 * (1 - t))) := by
      field_simp [hpos.ne'] <;> ring
    _ ≤ t * (101 / 100 : ℝ) := mul_le_mul_of_nonneg_left hcoef ht
    _ = (101 / 100 : ℝ) * t := by ring


-- The double-angle formula cos_two_mul' or cos_two_mul and sin_sq_add_cos_sq.
theorem angle_small {t : ℝ} (ht : 0 ≤ t) (h : 99/100*(t/2) ≤ Real.sin (t/2)) :
    (99/100*t)^2 ≤ 2-2*Real.cos t := by
  have ha : 0 ≤ (99/100 : ℝ) * (t / 2) := by positivity
  have hs : 0 ≤ Real.sin (t / 2) := ha.trans h
  have hsq : ((99/100 : ℝ) * (t / 2)) ^ 2 ≤ (Real.sin (t / 2)) ^ 2 := by
    have hprod : 0 ≤ (Real.sin (t / 2) - (99/100 : ℝ) * (t / 2)) *
        (Real.sin (t / 2) + (99/100 : ℝ) * (t / 2)) :=
      mul_nonneg (sub_nonneg.mpr h) (add_nonneg hs ha)
    nlinarith
  have hcos := Real.cos_two_mul (t / 2)
  have htrig := Real.sin_sq_add_cos_sq (t / 2)
  have harg : 2 * (t / 2) = t := by ring
  rw [harg] at hcos
  nlinarith


-- Use sin(t/2) ≥ sin(δ/2) via Real.sin_le_sin_of_le_of_le_pi_div_two and the half-angle identity.
theorem angle_lower {δ t : ℝ} (hd : 0 < δ) (ht : δ ≤ t) (hp : t ≤ Real.pi) :
    2 - 2*Real.cos δ ≤ 2 - 2*Real.cos t := by
  have hcos : Real.cos t ≤ Real.cos δ :=
    Real.cos_le_cos_of_nonneg_of_le_pi hd.le hp ht
  linarith


-- Set t=c*b. Use Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero at t and multiply by a constant.
open Filter
theorem expo_volume {c : ℝ} (hc : 0 < c) : ∀ᶠ b : ℕ in atTop,
    189 * (b:ℝ)^3 * Real.exp (-(c*b)) < 1 / 100 := by
  have hcb : Tendsto (fun b : ℕ => c * (b : ℝ)) atTop atTop := by
    simpa [mul_comm] using
      (tendsto_natCast_atTop_atTop :
        Tendsto (fun b : ℕ => (b : ℝ)) atTop atTop).atTop_mul_const hc
  have ht : Tendsto
      (fun b : ℕ => (c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ))))
      atTop (nhds 0) :=
    (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 3).comp hcb
  have hlim : Tendsto
      (fun b : ℕ => (189 / c ^ 3) *
        ((c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ)))))
      atTop (nhds 0) := by
    simpa using ht.const_mul (189 / c ^ 3)
  filter_upwards [hlim.eventually
    (Iio_mem_nhds (show (0 : ℝ) < 1 / 100 by norm_num))] with b hb
  have heq : (189 / c ^ 3) *
      ((c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ)))) =
      189 * (b : ℝ) ^ 3 * Real.exp (-(c * (b : ℝ))) := by
    field_simp [hc.ne'] <;> ring
  rwa [heq] at hb
lemma decayLow36 : Real.exp (-(36 * 3 / 13)) ≤ (1 : ℝ) / 3000 := by
  have hp : (3:ℝ) ≤ 3 := le_rfl
  have h1 : (2.7 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
  have h8 : (2.7 : ℝ) ^ 8 ≤ Real.exp 8 := by
    calc
      _ ≤ Real.exp 1 ^ 8 := pow_le_pow_left₀ (by norm_num) h1 8
      _ = Real.exp 8 := by rw [← Real.exp_nat_mul]; norm_num
  have he : (3000 : ℝ) ≤ Real.exp (36 * 3 / 13) := by
    calc
      (3000 : ℝ) ≤ 2.7 ^ 8 * (4 / 13 + 1) := by norm_num
      _ ≤ Real.exp 8 * Real.exp (4/13) :=
        mul_le_mul h8 (Real.add_one_le_exp _) (by norm_num) (Real.exp_pos _).le
      _ ≤ _ := by rw [← Real.exp_add, Real.exp_le_exp]; linarith
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) he

lemma decayLow10 : Real.exp (-(10 * 3 / 39)) ≤ (1 : ℝ) / 2 := by
  have hp : (3:ℝ) ≤ 3 := le_rfl
  have he : (2 : ℝ) ≤ Real.exp (10 * 3 / 39) := by
    calc
      _ ≤ Real.exp (10/13) := by
        refine le_trans ?_ (Real.quadratic_le_exp_of_nonneg (x := (10/13 : ℝ)) (by norm_num))
        norm_num
      _ ≤ _ := by rw [Real.exp_le_exp]; linarith
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) he

end YM.Copies.L7
