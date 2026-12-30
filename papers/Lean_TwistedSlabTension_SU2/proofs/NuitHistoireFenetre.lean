/- Adapted from YM.Copies.L7.Fenetre for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampSain
import YM.Copies.L7.Restes

/-!
Laplace window at both widths. Set z = exp((log log x)^2/10) and s = √x. Every fixed power of the logarithm, including the volume bound, eventually lies below z. Take P = z, R = z^14/s and H = z^16/s.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open Filter

namespace Window
variable {z s : ℝ}

private theorem dominate (hz : 10^9 ≤ z) {a : ℝ} (ha : a ≤ 10^9)
    (i j : ℕ) (h : i < j) : a * z ^ i ≤ z ^ j := by
  have hp : 1 ≤ z := by linarith
  calc
    _ ≤ z * z ^ i := mul_le_mul_of_nonneg_right (ha.trans hz)
      (pow_nonneg (by linarith) _)
    _ = z ^ (i+1) := by rw [pow_succ, mul_comm]
    _ ≤ _ := pow_le_pow_right₀ hp h

private theorem decays (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) (i : ℕ) (hi : i < 100) :
    z ^ i / s ≤ 1 / 10^9 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  rw [div_le_div_iff₀ hs0 (by norm_num), one_mul, mul_comm]
  exact (dominate hz (by norm_num) i 100 hi).trans hs

private theorem tiny (hz : 10^9 ≤ z) : Real.exp (-(z^2)) ≤ 1 / 10^7 := by
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) (by nlinarith [Real.add_one_le_exp (z^2)])

private theorem exp_bound (hz : 10^9 ≤ z) {t : ℝ} {n : ℕ} (ht : 0 < t)
    (hl : Real.log t ≤ z) (hn : (n : ℝ) ≤ 12*z) {u : ℝ} (hu : u ≤ -(24*z^2)) :
    t ^ n * Real.exp u ≤ 1 / 10^7 := by
  have hp : 0 ≤ z := by linarith
  rw [← Real.exp_log ht, ← Real.exp_nat_mul, ← Real.exp_add]
  refine le_trans (Real.exp_le_exp.mpr ?_) (tiny hz)
  have he := mul_le_mul hl hn (Nat.cast_nonneg _) hp
  linarith [sq_nonneg z]

private theorem sqrt_bound (hz : 10^9 ≤ z) : Real.log (Real.sqrt 2) ≤ z := by
  rw [Real.log_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  linarith [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]

private theorem gauge_exp (a δ e : ℝ) (ha : a ≤ 1 / 10^7)
    (hd : δ ≤ 1 / 10^7) (he : e ≤ 1 / 10^7) :
    1 / 2 ≤ Real.exp (-(1/10^5 : ℝ)) ∧
    Real.exp (-(1/10^5 : ℝ)) ≤ (1-δ)*Real.exp (-a) ∧
    Real.exp a + e ≤ Real.exp (1/10^5) := by
  have h : Real.exp a ≤ 1 + 2 / 10^7 := by
    rw [← neg_neg a, Real.exp_neg, ← one_div, div_le_iff₀ (Real.exp_pos _)]
    linarith [Real.add_one_le_exp (-a)]
  refine ⟨by linarith [Real.add_one_le_exp (-(1/10^5 : ℝ))], ?_,
    by linarith [Real.add_one_le_exp (1/10^5)]⟩
  rw [Real.exp_neg, inv_le_iff_one_le_mul₀ (Real.exp_pos _), mul_assoc, ← Real.exp_add, add_comm (-a)]
  have h₁ : 1 - 1 / 10^7 ≤ 1 - δ := by linarith
  have h₂ : 1 + 1 / 10^5 - 1 / 10^7 ≤ Real.exp (1 / 10^5 + -a) := by
    linarith [Real.add_one_le_exp (1 / 10^5 + -a)]
  exact le_trans (by norm_num : (1:ℝ) ≤ (1 - 1 / 10^7) * (1 + 1 / 10^5 - 1 / 10^7))
    (mul_le_mul h₁ h₂ (by norm_num) (by linarith))

private theorem remainder_bound (hz : 10^9 ≤ z) {β C : ℝ} (hβ : 0 < β) (hC : 0 < C)
    (hl : Real.log β ≤ z) (hCz : C ≤ z) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {u : ℝ} (hu : u ≤ -(24*z^2)) :
    2 * Real.exp u ≤ (1/10000 : ℝ) * (((2 * Real.pi ^ 2)⁻¹) ^ (4 * V) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * V)) := by
  have hp : 0 ≤ z := by linarith
  have hA : Real.exp (-z) ≤ (2 * Real.pi ^ 2)⁻¹ := by
    rw [Real.exp_neg, ← one_div, ← one_div]
    apply one_div_le_one_div_of_le (by positivity : 0 < 2 * Real.pi ^ 2)
    nlinarith [Real.add_one_le_exp z, Real.pi_lt_four, Real.pi_pos]
  have hB : Real.exp (-z) ≤ Real.sqrt (Real.pi / (β*C)) := by
    rw [← Real.log_le_log_iff (Real.exp_pos _) (by positivity), Real.log_exp,
      Real.log_sqrt (by positivity), Real.log_div Real.pi_pos.ne' (by positivity),
      Real.log_mul hβ.ne' hC.ne']
    linarith [Real.log_le_sub_one_of_pos hC, Real.log_nonneg (by linarith [Real.pi_gt_three] : 1 ≤ Real.pi)]
  have he : Real.exp (-(16*z^2)) ≤ ((2 * Real.pi ^ 2)⁻¹) ^ (4 * V) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * V) := by
    refine le_trans ?_ (mul_le_mul (pow_le_pow_left₀ (Real.exp_pos _).le hA (4*V))
      (pow_le_pow_left₀ (Real.exp_pos _).le hB (12*V)) (by positivity) (by positivity))
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, Real.exp_le_exp]
    push_cast
    nlinarith
  refine le_trans ?_ (mul_le_mul_of_nonneg_left he (by norm_num))
  have hg : Real.exp u ≤ Real.exp (-(z^2)) * Real.exp (-(16*z^2)) := by
    rw [← Real.exp_add, Real.exp_le_exp]
    nlinarith [sq_nonneg z]
  refine le_trans (mul_le_mul_of_nonneg_left hg (by norm_num)) ?_
  rw [← mul_assoc]
  exact mul_le_mul_of_nonneg_right (by linarith [tiny hz]) (Real.exp_pos _).le


private theorem gauge_losses (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    (hl : Real.log (s^2/81) ≤ z) :
    let β := s^2/81
    let R := z^14/s
    let H := z^16/s
    1 / 2 ≤ Real.exp (-(1/10^5 : ℝ)) ∧
    Real.exp (-(1/10^5 : ℝ)) ≤
      (1-gaugeDelta (3 * V) β H z)*Real.exp (-(gaugeEta β H)) ∧
    Real.exp (gaugeEta β H) + gaugeEpsilon V β H z R ≤ Real.exp (1/10^5) := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  dsimp only
  apply gauge_exp
  · have he : gaugeEta (s ^ 2 / 81) (z ^ 16 / s) =
        (500/81) * (z^48/s) + (z^16/s)^2 := by
      unfold gaugeEta
      field_simp
    rw [he]
    nlinarith [decays hz hs 48 (by decide), decays hz hs 16 (by decide),
      (by positivity : 0 ≤ z^16/s)]
  · unfold gaugeDelta
    apply exp_bound hz (by positivity) (sqrt_bound hz) (by push_cast; linarith)
    rw [show -(s^2/81 * (z^16/s)^2 / (16*z^2)) = -(z^30/1296) by field_simp; ring]
    linarith only [dominate hz (show (31104:ℝ) ≤ 10^9 by norm_num) 2 30 (by decide)]
  · unfold gaugeEpsilon
    apply exp_bound hz (by positivity) hl (by push_cast; linarith)
    rw [show s^2/81 * (z^14/s)^2 / 2 - s^2/81 * (z^16/s)^2 / (8*z^2) =
      z^28/162 - z^30/648 by field_simp; ring]
    linarith only [dominate hz (show (31104:ℝ) ≤ 10^9 by norm_num) 2 30 (by decide),
      dominate hz (show (8:ℝ) ≤ 10^9 by norm_num) 28 30 (by decide)]

private theorem cubic_loss (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {d : ℝ} (hd : d ≤ z) :
    lossT (s^2/81) (z^14/s) (1/10^5) ((V:ℝ) * d * (2*(z^14/s))^3) ≤ 1 / 5000 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have h : (V:ℝ)*d ≤ z*z := mul_le_mul_of_nonneg_left hd (Nat.cast_nonneg V) |>.trans (mul_le_mul_of_nonneg_right hv hz0.le)
  have hR := decays hz hs 14 (by decide)
  have h₁ : s^2/81 * (z*z*(2*(z^14/s))^3) = 8/81 * (z^44/s) := by
    field_simp
    ring
  have h₂ : s^2/81 * ((z^14/s)^4/2) = 1/162 * (z^28/s)^2 := by
    field_simp
    ring
  unfold lossT
  rw [mul_add]
  have h₀ := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right h
    (by positivity : 0 ≤ (2*(z^14/s))^3)) (by positivity : 0 ≤ s^2/81)
  rw [h₁] at h₀
  rw [h₂]
  nlinarith [decays hz hs 44 (by decide), decays hz hs 28 (by decide),
    (by positivity : 0 ≤ z^28/s), (by positivity : 0 ≤ z^14/s)]


private theorem tail_bound (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {ρ κ : ℝ} (hρ : z^10/s ≤ ρ) (hκ : 1/z^3 ≤ κ) :
    tailT (12*V) (s^2/81) κ (ρ/8) ≤ 1 / 10000 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have h : 0 < κ := lt_of_lt_of_le (by positivity) hκ
  unfold tailT
  refine le_trans (exp_bound hz (by positivity) (sqrt_bound hz) (by push_cast; linarith) ?_)
    (by norm_num)
  rw [neg_le_neg_iff]
  calc
    _ ≤ z^17/10368 := by
      linarith only [dominate hz (show (248832:ℝ) ≤ 10^9 by norm_num) 2 17 (by decide)]
    _ = s^2/81 * (1/z^3 * (z^10/s/8)^2)/2 := by field_simp; ring
    _ ≤ _ := by gcongr

private theorem domain (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {ρ b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ z) (hρ : 0 ≤ ρ) (hr : ρ ≤ 9*(z^10/s)) :
    ρ/8 ≤ z^14/s/4 ∧ 3*(V:ℝ)*ρ^2 ≤ 1/10^5 ∧
    b^2 * (3*(V:ℝ)*ρ^2) ≤ (z^14/s/4)^2 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have hR := decays hz hs 14 (by decide)
  have he : 3*(V:ℝ)*ρ^2 ≤ 3*z*(9*(z^10/s))^2 := by gcongr
  refine ⟨?_, ?_, ?_⟩
  · have hh := div_le_div_of_nonneg_right
      (dominate hz (show (9:ℝ) ≤ 10^9 by norm_num) 10 14 (by decide)) hs0.le
    rw [mul_div_assoc] at hh
    linarith only [hr, hh, hρ]
  · have hhh : 3*z*(9*(z^10/s))^2 ≤ (z^14/s)^2 := by
      field_simp
      first | exact dominate hz (by norm_num) _ _ (by decide)
            | nlinarith [dominate hz (show (243:ℝ) ≤ 10^9 by norm_num) 0 7 (by decide)]
    exact he.trans (hhh.trans (by nlinarith [(by positivity : 0 ≤ z^14/s)]))
  · calc
      _ ≤ z^2 * (3*z*(9*(z^10/s))^2) := by gcongr
      _ ≤ _ := by
        field_simp
        first | exact dominate hz (by norm_num) _ _ (by decide)
              | nlinarith [dominate hz (show (3888:ℝ) ≤ 10^9 by norm_num) 0 5 (by decide)]


set_option maxHeartbeats 650000 in
private theorem choose (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s)
    (hβ : 2 ≤ s^2/81) (hl : Real.log (s^2/81) ≤ z)
    {T : Box} {b : ℕ} (hb : (b:ℝ) ≤ z) (hv : (vol T b 1 : ℝ) ≤ z)
    (hi : ∀ i, (side T b 1 i : ℝ) ≤ z)
    {ρ κ C d : ℝ} (hρ : z^10/s ≤ ρ) (hr : ρ ≤ 9*(z^10/s))
    (hκ : 1/z^3 ≤ κ) (hC : 0 < C) (hCz : C ≤ z) (hd : d ≤ z) :
    LaplaceWindowT T b 1 (s^2/81) ρ z (z^14/s) (z^16/s) (1/10^5)
      ((vol T b 1 : ℝ) * d * (2*(z^14/s))^3) κ C := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have hρ0 := le_trans (by positivity : 0 ≤ z^10/s) hρ
  obtain ⟨hlow, hleft, hright⟩ := gauge_losses hz hs hv hl
  obtain ⟨hinc, hw, hla⟩ := domain hz hs hv (Nat.cast_nonneg b) hb hρ0 hr
  refine ⟨hβ, hz0, hi, ?_, by positivity, ?_, ?_, ?_, hρ0, hinc, hw, hla, hlow,
    hleft, hright, lt_of_lt_of_le (by positivity) hκ, hC, tail_bound hz hs hv hρ hκ,
    cubic_loss hz hs hv hd, remainder_bound hz (by positivity) hC hl hCz hv ?_⟩
  · nlinarith [decays hz hs 16 (by decide), (by positivity : 0 ≤ z^16/s)]
  · exact div_le_div_of_nonneg_right (pow_le_pow_right₀ (by linarith : 1 ≤ z)
      (by decide : 14 ≤ 16)) hs0.le
  · field_simp
    nlinarith
  · rw [← mul_div_assoc, ← pow_succ']
    linarith [decays hz hs 15 (by decide)]
  · rw [show -(15*(s^2/81)*(z^14/s)^2/32) = -(15*z^28/2592) by field_simp; ring]
    linarith only [dominate hz (show (5000:ℝ) ≤ 10^9 by norm_num) 2 28 (by decide),
      sq_nonneg z]


private def scale (x : ℝ) : ℝ := Real.exp ((Real.log (Real.log x))^2/10)

private theorem scale_mon (x : ℝ) : scale x ^ 10 = mon x := by
  rw [scale, ← Real.exp_nat_mul, mon]
  congr 1
  push_cast
  ring

private theorem scale_const (c : ℝ) : ∀ᶠ x in atTop, c ≤ scale x := by
  filter_upwards [mon_log 0 (10*c)] with x hx
  rw [scale]
  linarith [Real.add_one_le_exp ((Real.log (Real.log x))^2/10)]

private theorem scale_power {C : ℝ} (hc : 0 < C) (A : ℕ) :
    ∀ᶠ x in atTop, C * (Real.log x)^A ≤ scale x := by
  filter_upwards [mon_log (10*A) (10 * Real.log C), eventually_gt_atTop (1:ℝ)] with x hx h1
  have he : C * Real.log x ^ A =
      Real.exp ((A : ℝ) * Real.log (Real.log x) + Real.log C) := by
    rw [Real.exp_add, Real.exp_nat_mul, Real.exp_log (Real.log_pos h1), Real.exp_log hc, mul_comm]
  rw [he, scale, Real.exp_le_exp]
  linarith

private theorem scale_sqrt : ∀ᶠ x in atTop, scale x ^ 100 ≤ Real.sqrt x := by
  have ht : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  have hf : ∀ᶠ t : ℝ in atTop, t ^ 2 * Real.exp (-t) < (1/20:ℝ) :=
    (tendsto_order.1 (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 2)).2 _ (by norm_num)
  filter_upwards [ht.eventually hf, eventually_gt_atTop (1:ℝ)] with x hw hx
  have hh := mul_le_mul_of_nonneg_right hw.le
    (Real.exp_pos (Real.log (Real.log x))).le
  rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one,
    Real.exp_log (Real.log_pos hx)] at hh
  have hx0 : 0 < x := by linarith
  rw [scale, ← Real.exp_nat_mul, ← Real.log_le_log_iff (Real.exp_pos _) (by positivity),
    Real.log_exp, Real.log_sqrt hx0.le]
  push_cast
  linarith


private theorem scale_boxes (B : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : ℕ, 0 < b → (b:ℝ) ≤ B*(Real.log x)^A →
      (b:ℝ) ≤ scale x ∧ ∀ T, (vol T b 1 : ℝ) ≤ scale x ∧
        ∀ i, (side T b 1 i : ℝ) ≤ scale x := by
  filter_upwards [scale_power (by positivity : 0 < 81 * (|B|+1)^4) (A*4),
    eventually_gt_atTop (1:ℝ)] with x hw hx
  intro b hb h
  have ht : (b:ℝ) ≤ (|B|+1) * (Real.log x)^A :=
    h.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self B])
      (pow_nonneg (Real.log_pos hx).le _))
  have h4 : 81*(b:ℝ)^4 ≤ scale x := by
    refine le_trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (Nat.cast_nonneg _) ht 4)
      (by norm_num)) ?_
    rwa [mul_pow, ← pow_mul, ← mul_assoc]
  have h1 : (1:ℝ) ≤ b := by exact_mod_cast hb
  have h9 : 9*(b:ℝ) ≤ scale x := by
    have hh := pow_le_pow_right₀ h1 (by decide : 1 ≤ 4)
    rw [pow_one] at hh
    linarith
  refine ⟨by linarith, fun T => ⟨?_, ?_⟩⟩
  · cases T <;> simp [vol, side, Fin.prod_univ_four] <;>
      linarith [show (0:ℝ) ≤ (b:ℝ)^4 by positivity]
  · intro i
    cases T <;> fin_cases i <;> norm_num [side] <;> first | linarith | split <;> linarith

/-- For any coercivity constant c > 0 and spectral upper bound C, the numerical conditions hold in both boxes at once. -/
theorem eventually_window {c C : ℝ} (hc : 0 < c) (hC : 0 < C) (d B : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : ℕ, 0 < b → (b:ℝ) ≤ B*(Real.log x)^A → ∀ T : Box,
      ∀ ρ : ℝ, seuil x ≤ ρ → ρ ≤ 9 * seuil x → ∃ D R H,
        LaplaceWindowT T b 1 (x/81) ρ D R H (1/10^5)
          ((vol T b 1 : ℝ) * d * (2*R)^3) (c/(b:ℝ)^2) C := by
  filter_upwards [scale_boxes B A, scale_const (10^9), scale_const c⁻¹, scale_const C,
    scale_const d, scale_power (by norm_num : (0:ℝ)<1) 1, scale_sqrt,
    eventually_ge_atTop (162:ℝ)] with x hbox hz hcz hCz hd hl hs hx
  intro b hb h T ρ hlo hhi
  have hx0 : 0 < x := by linarith
  have hz0 : 0 < scale x := by linarith
  have hβ : 2 ≤ (Real.sqrt x)^2/81 := by rw [Real.sq_sqrt hx0.le]; linarith
  have hlog : Real.log ((Real.sqrt x)^2/81) ≤ scale x := by
    rw [Real.sq_sqrt hx0.le]
    simp only [one_mul, pow_one] at hl
    exact (Real.log_le_log (by positivity) (show x / 81 ≤ x by linarith)).trans hl
  obtain ⟨hbz, hv⟩ := hbox b hb h
  have hκ : 1/(scale x)^3 ≤ c/(b:ℝ)^2 := by
    have hu : 1 ≤ c * scale x := (inv_le_iff_one_le_mul₀ hc).mp hcz |>.trans_eq (mul_comm _ _)
    rw [div_le_div_iff₀ (by positivity) (by positivity), one_mul]
    calc
      _ ≤ scale x ^ 2 := pow_le_pow_left₀ (by positivity) hbz 2
      _ ≤ c * scale x ^ 3 := by
        linarith only [mul_le_mul_of_nonneg_right hu (sq_nonneg (scale x))]
  have he : scale x ^ 10 / Real.sqrt x = seuil x := by
    rw [scale_mon, div_eq_mul_inv, mul_comm, seuil]
  rw [← he] at hlo hhi
  have hw := choose hz hs hβ hlog hbz (hv T).1 (hv T).2 hlo hhi hκ hC hCz hd
  rw [Real.sq_sqrt hx0.le] at hw
  exact ⟨_, _, _, hw⟩

#print axioms eventually_window

end Window
end YM.Copies.L7.Carre
