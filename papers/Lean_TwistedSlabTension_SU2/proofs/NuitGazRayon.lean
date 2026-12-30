import NuitGazScalaire

/-! Scale separation for the observation radius. The eighth root of
the scheduled logarithmic factor is evaluated at the bar x itself.
The square of the radius in units of x is therefore P(x)^(1/4). -/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open Filter YM YM.RG YM.Vac.Numbers YM.PhysicalNext.Repeat.ClearanceR

def testRadius (x : ℝ) : ℝ := Real.exp ((Real.log (Real.log x))^2 / 8) / Real.sqrt x

lemma testRadius_pos {x : ℝ} (hx : 0 < x) : 0 < testRadius x :=
  div_pos (Real.exp_pos _) (Real.sqrt_pos.mpr hx)

namespace Scales

def W (x : ℝ) : ℝ := Real.exp ((Real.log (Real.log x))^2 / 4)

lemma W_one (x : ℝ) : 1 ≤ W x := Real.one_le_exp (by positivity)
lemma W_pos (x : ℝ) : 0 < W x := Real.exp_pos _
lemma W_four (x : ℝ) : W x ^ 4 = P x := by
  unfold W P
  rw [← Real.exp_nat_mul]
  congr 1
  norm_num
  ring

lemma radius_sq {x : ℝ} (hx : 0 < x) : (testRadius x)^2 = W x / x := by
  unfold testRadius W
  rw [div_pow, Real.sq_sqrt hx.le, ← Real.exp_nat_mul]
  congr 2
  norm_num
  ring

lemma polyW (C : ℝ) (k : ℕ) :
    ∀ᶠ x : ℝ in atTop, C * (Real.log x)^k ≤ W x := by
  filter_upwards [NuitGaz.polyLog (C^4) (k*4)] with x he
  apply le_of_pow_le_pow_left₀ (by decide : (4:ℕ) ≠ 0) (W_pos x).le
  rw [mul_pow,← pow_mul,W_four]
  exact he

lemma tiny (C ε : ℝ) (he : 0 < ε) :
    ∀ᶠ x : ℝ in atTop, ∀ n : ℝ, n^4 ≤ C*x/P x → n^2*testRadius x ≤ ε := by
  filter_upwards [polyW (C/ε^2) 0,eventually_gt_atTop (0:ℝ)] with x hw hx
  intro n hn
  rw [pow_zero,mul_one] at hw
  have hw' : C ≤ ε^2 * W x ^ 3 := by
    rw [mul_comm]
    exact (div_le_iff₀ (by positivity : 0 < ε^2)).mp (hw.trans
      (by simpa using pow_le_pow_right₀ (W_one x) (show 1 ≤ 3 by decide)))
  have hp := W_pos x
  apply le_of_pow_le_pow_left₀ (by decide : (2:ℕ) ≠ 0) he.le
  rw [mul_pow, ← pow_mul, radius_sq hx]
  calc
    _ ≤ (C*x/P x) * (W x/x) := mul_le_mul_of_nonneg_right hn (by positivity)
    _ = C / W x ^ 3 := by rw [← W_four]; field_simp
    _ ≤ ε^2 := (div_le_iff₀ (by positivity)).mpr hw'

lemma under_threshold {x t d : ℝ} (hx : 0 < x) (hl : 1 ≤ Real.log x)
    (ht : x ≤ t) (ht' : t ≤ d*x) (hd : d ≤ W x) :
    testRadius x ≤ (Real.sqrt t)⁻¹ * P t := by
  have hpos := hx.trans_le ht
  have hp : W x ≤ P t := by
    have hlog := Real.log_le_log (zero_lt_one.trans_le hl) (Real.log_le_log hx ht)
    apply Real.exp_monotone
    refine le_trans ?_ (pow_le_pow_left₀ (Real.log_nonneg hl) hlog 2)
    exact div_le_self (sq_nonneg _) (by norm_num)
  have hW := W_pos x
  have hp' : 0 < P t := hW.trans_le hp
  apply le_of_pow_le_pow_left₀ (by decide : (2:ℕ) ≠ 0) (by positivity)
  rw [radius_sq hx,mul_pow,inv_pow,Real.sq_sqrt hpos.le,inv_mul_eq_div]
  apply (div_le_div_iff₀ hx hpos).mpr
  calc
    _ ≤ W x * (W x * x) :=
      mul_le_mul_of_nonneg_left (ht'.trans (mul_le_mul_of_nonneg_right hd hx.le)) hW.le
    _ = (W x)^2*x := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hW.le hp 2) hx.le

lemma room (C c L : ℝ) (k : ℕ) (hc : 0 < c) :
    ∀ᶠ x : ℝ in atTop, ∀ b : ℝ, 0 ≤ b → b ≤ C * (Real.log x)^k →
      b^4 * (Real.log x)^2 + L^4*(Real.log x)^2 + 2*Real.log x ≤ c*W x := by
  filter_upwards [polyW ((C^4+L^4+2)/c) (k*4+2),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))] with x hw hl
  intro b hb hb'
  have he : Real.log x ≤ (Real.log x)^(k*4+2) := by
    simpa using pow_le_pow_right₀ hl (show 1 ≤ k*4+2 by omega)
  calc
    _ ≤ (C * (Real.log x)^k)^4 * (Real.log x)^2 +
        L^4*(Real.log x)^(k*4+2) + 2 * (Real.log x)^(k*4+2) :=
      add_le_add (add_le_add (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hb hb' 4) (sq_nonneg _))
        (mul_le_mul_of_nonneg_left (pow_le_pow_right₀ hl (by omega)) (by positivity)))
        (mul_le_mul_of_nonneg_left he (by norm_num))
    _ = c * (((C^4+L^4+2)/c) * (Real.log x)^(k*4+2)) := by
      rw [pow_add,pow_mul]
      field_simp

    _ ≤ _ := mul_le_mul_of_nonneg_left hw hc.le

lemma settle {V x q F p R T B c A : ℝ}
    (hx : 0 < x) (hq : 0 < q) (hV : V ≤ F*x) (hF : 4*F/q ≤ x)
    (hR : Real.exp (-R) ≤ 2*p) (room : R + T + 2*Real.log x ≤ c*W x)
    (hb : B ≤ T) (ha : c*W x ≤ A) : V * Real.exp (B-A) ≤ p * (q/2) := by
  have he : B-A ≤ -R-2*Real.log x := by linarith only [room,hb,ha]
  have hv : V ≤ (q/4)*x^2 := by
    linarith only [hV, mul_le_mul_of_nonneg_right ((div_le_iff₀ hq).mp hF) hx.le]
  calc
    _ ≤ (q/4)*x^2 * Real.exp (-R-2*Real.log x) :=
      mul_le_mul hv (Real.exp_monotone he) (Real.exp_pos _).le (by positivity)
    _ = (q/4) * Real.exp (-R) := by
      rw [Real.exp_sub, show (2:ℝ) * Real.log x = ((2:ℕ):ℝ) * Real.log x by norm_num,
        Real.exp_nat_mul,Real.exp_log hx]
      field_simp
    _ ≤ _ := by linarith only [mul_le_mul_of_nonneg_left hR hq.le]

end Scales
end Disk.Engine
