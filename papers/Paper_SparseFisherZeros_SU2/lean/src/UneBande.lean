import Assemblage

/-! Stretch at time 2n, before cubing. This variant replaces the second
slope by a much lower threshold on the first one. -/
noncomputable section
namespace YM.TroisCylindres
open Filter OneBox4
set_option autoImplicit false
set_option maxHeartbeats 650000

theorem log_115 : (0.1372 : ℝ) ≤ Real.log 1.15 := by
  have he := Real.log_le_log (by norm_num : (0:ℝ) < 1.0235^6)
    (by norm_num : (1.0235:ℝ)^6 ≤ 1.15)
  have hl := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < (1.0235:ℝ)⁻¹)
  rw [Real.log_inv] at hl
  have hn : (1.0235:ℝ)⁻¹ - 1 < -(0.1372 / 6) := by norm_num
  rw [Real.log_pow] at he
  push_cast at he
  linarith only [he,hl,hn]

theorem short_stretch {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) :
    logZNorm P (8*n) (2*n) ≤ 2744 * twoU P n := by
  have he := etirement h hn (hp _ _ _ _ hn hn hn hn)
    (by omega : n ≤ 8*n) (by omega : n ≤ 2*n)
  push_cast at he
  have hh := mul_le_mul_of_nonneg_left (corde_8 h hp hn)
    (by positivity : 0 ≤ (2:ℝ) * n * (8 * (n:ℝ))^3)
  have hx : logZNorm P (8*n) (2*n) - logZNorm P n (2*n) ≤ 5488 * delta P n := by
    refine he.trans (hh.trans_eq ?_)
    unfold delta
    ring
  have hz := (normBounds h hp hn (by omega : 2 ≤ 2*n) (le_refl (2*n))).1
  have hb := (normBounds h hp (by omega : 2 ≤ 2*n) (by omega : 2 ≤ 2*n)
    (by omega : 2*n ≤ 4*n)).2
  linarith only [hx,hz,hb,splitU P hn]

theorem one_band_test {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) (hu : twoU P n ≤ 0.00005) :
    P (6*n) (8*n) (8*n) (8*n) ^ 4 ≤ 1.01402 * P (8*n) (8*n) (8*n) (8*n) ^ 3 := by
  obtain ⟨J,w,hw,h₂,h₆⟩ := tailMass h hp (by omega : 2 ≤ 8*n) hn
  have h₂' : Real.exp (logZNorm P (8*n) (2*n)) ≤ 1.15 := by
    rw [← Real.le_log_iff_exp_le (by norm_num : (0:ℝ) < 1.15)]
    linarith only [short_stretch h hp hn, hu,log_115]
  have hw0 : 0 ≤ Real.exp (logZNorm P (8*n) (2*n)) - 1 := by
    rw [← h₂.tsum_eq]
    exact tsum_nonneg hw
  have hw3 := pow_le_pow_left₀ hw0 (by linarith only [h₂'] :
      Real.exp (logZNorm P (8*n) (2*n)) - 1 ≤ 0.15) 3
  have hl := Real.log_le_sub_one_of_pos (Real.exp_pos (logZNorm P (8*n) (6*n)))
  rw [Real.log_exp] at hl
  have h6 : logZNorm P (8*n) (6*n) ≤ 0.003375 := by
    linarith only [hl, hw3, cube_mass hw h₂ h₆]
  have h8 := (normBounds h hp (by omega : 2 ≤ 8*n) (by omega : 2 ≤ 8*n)
    (le_refl (8*n))).1
  have hA := hp (6*n) (8*n) (8*n) (8*n) (by omega) (by omega) (by omega) (by omega)
  have hB := hp (8*n) (8*n) (8*n) (8*n) (by omega) (by omega) (by omega) (by omega)
  apply (Real.log_le_log_iff (pow_pos hA 4) (mul_pos (by norm_num : (0:ℝ)<1.01402)
    (pow_pos hB 3))).mp
  have hsmall := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < (1.01402:ℝ)⁻¹)
  rw [Real.log_inv] at hsmall
  have hrat : (1.01402:ℝ)⁻¹ - 1 < -0.0135 := by norm_num
  rw [Real.log_mul (by norm_num) (pow_pos hB 3).ne', Real.log_pow, Real.log_pow]
  unfold logZNorm at h6 h8
  push_cast at h6 h8 ⊢
  linarith only [h6,h8,hsmall,hrat]

theorem one_band_rectangles {P : ℝ → Partition} (h : ∀ t, Boxes (P t))
    (hp : ∀ t, BoxPositive (P t)) (hc : continuousBoxes P)
    {n : ℕ → ℕ} {B : ℕ → ℝ} {β₀ β H : ℝ}
    (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hH : 0.00005 ≤ H) (hB : Tendsto B atTop atTop)
    (hn : ∀ᶠ j in atTop, 2 ≤ n j)
    (he : ∀ᶠ j in atTop, twoU (P (B j)) (n j) ≤ H)
    (hs : BandSlope (fun j b => twoU (P b) (n j)) B β₀ 0.00005 H) :
    ∀ᶠ j in atTop, P β (6*n j) (8*n j) (8*n j) (8*n j) ^ 4 ≤
      1.01402 * P β (8*n j) (8*n j) (8*n j) (8*n j) ^ 3 := by
  have hh : ∀ᶠ j in atTop, Continuous (fun t => twoU (P t) (n j)) := by
    filter_upwards [hn] with j hj
    have hu := (twoU_continuous hc hj).mul_const 2
    simpa only [div_mul_cancel₀ _ (by norm_num : (2:ℝ) ≠ 0)] using hu
  have hd := eventual_band (F:=fun j b => twoU (P b) (n j)) (hβ₀.trans_le hβ) hβ hH hB hh he hs
  filter_upwards [hn,hd] with j hj hj'
  exact one_band_test (h β) (hp β) hj hj'

#print axioms one_band_test
#print axioms one_band_rectangles
end YM.TroisCylindres

