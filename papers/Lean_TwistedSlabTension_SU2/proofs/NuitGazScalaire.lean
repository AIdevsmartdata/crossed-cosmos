import YM.Vac.Treasury

/-!
Scalar estimates for the flagged mass.  All thresholds in x are independent
of both the cutoff and the choice of a representative.  We use log² x as a
common per-site budget and reserve x/4 for the entire accumulated bill.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
open Filter RG Vac Vac.Numbers
open scoped Topology

lemma polyLog (C : ℝ) (k : ℕ) : ∀ᶠ x : ℝ in atTop, C * (Real.log x)^k ≤ P x := by
  have ht : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  filter_upwards [ht.eventually (eventually_ge_atTop ((k:ℝ)+1)),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop C),
    eventually_gt_atTop (1:ℝ)] with x hy hc hx
  have hl := Real.log_pos hx
  have hy0 : 0 ≤ Real.log (Real.log x) := by linarith [Nat.cast_nonneg (α:=ℝ) k]
  calc
    _ ≤ Real.log x * (Real.log x)^k := mul_le_mul_of_nonneg_right hc (by positivity)
    _ = Real.exp (Real.log (Real.log x) + (k:ℝ)*Real.log (Real.log x)) := by
      rw [Real.exp_add, Real.exp_nat_mul, Real.exp_log hl]
    _ ≤ P x := Real.exp_monotone (by
      linarith only [mul_le_mul_of_nonneg_right hy hy0])

lemma forcedSmall (C c : ℝ) (k : ℕ) (hc : 0 < c) :
    ∀ᶠ x : ℝ in atTop, ∀ b : ℝ, 0 ≤ b → b ≤ C * (Real.log x)^k →
      b^4 * (Real.log x)^2 + Real.log x ≤ c * (P x)^2 := by
  filter_upwards [polyLog ((C^4+1)/c) (k*4+2),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ))] with x hp hl
  intro b hb hb'
  have one : 1 ≤ P x := Real.one_le_exp (sq_nonneg _)
  have he : Real.log x ≤ (Real.log x)^(k*4+2) := by
    simpa using pow_le_pow_right₀ hl (show 1 ≤ k*4+2 by omega)
  calc
    _ ≤ (C * (Real.log x)^k)^4 * (Real.log x)^2 + (Real.log x)^(k*4+2) :=
      add_le_add (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hb hb' 4) (sq_nonneg _)) he
    _ = c * (((C^4+1)/c) * (Real.log x)^(k*4+2)) := by
      rw [pow_add, pow_mul]; field_simp
    _ ≤ c * P x := mul_le_mul_of_nonneg_left hp hc.le
    _ ≤ _ := mul_le_mul_of_nonneg_left (by nlinarith only [one]) hc.le

lemma capVolume (C : ℝ) :
    ∀ᶠ x : ℝ in atTop, ∀ V : ℝ, 0 ≤ V → V ≤ C*x/P x →
      V ≤ x ∧ V * (Real.log x)^2 ≤ x/4 := by
  filter_upwards [polyLog (4*C) 2,
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ)),
    eventually_ge_atTop (0:ℝ)] with x hp hl hx
  intro V hv hv'
  have ht : 0 < P x := Real.exp_pos _
  have hb : V * (Real.log x)^2 ≤ x/4 := by
    apply le_of_mul_le_mul_right _ ht
    calc
      _ = V * P x * (Real.log x)^2 := by ring
      _ ≤ C*x * (Real.log x)^2 :=
        mul_le_mul_of_nonneg_right ((le_div_iff₀ ht).mp hv') (sq_nonneg _)
      _ = x/4 * (4*C*(Real.log x)^2) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left hp (by positivity)
  have hh := mul_le_mul_of_nonneg_left (show 1 ≤ (Real.log x)^2 from one_le_pow₀ hl) hv
  exact ⟨by linarith only [hh,hb,hx], hb⟩

lemma expLeak (M : ℝ) :
    ∀ᶠ x : ℝ in atTop, 14*M*x * Real.exp (-x/2) ≤ Real.exp (-x/4)/2 := by
  have ht : Tendsto (fun x : ℝ => x/4) atTop atTop := by
    apply tendsto_atTop.2
    intro b
    filter_upwards [eventually_ge_atTop (4*b)] with x hx
    linarith
  have h := ((Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp ht).const_mul (56*M)
  rw [mul_zero] at h
  filter_upwards [h.eventually (ge_mem_nhds (show (0:ℝ) < 1/2 by norm_num))] with x hb
  change 56*M*((x/4)^1 * Real.exp (-(x/4))) ≤ 1/2 at hb
  have hr := mul_le_mul_of_nonneg_right hb (Real.exp_pos (-x/4)).le
  rw [mul_assoc (56*M), mul_assoc ((x/4)^1), ← Real.exp_add,
    show -(x/4)+ -x/4 = -x/2 by ring] at hr
  linarith only [hr]

lemma sumNoise (M δ : ℝ) (hM : 0 ≤ M) (hd : 0 < δ) :
    ∀ᶠ x : ℝ in atTop, ∀ V W : ℝ, 0 ≤ V → V ≤ x → W ≤ x * Real.exp (x/4) →
      (2+W) * (4*V*M*Real.exp (-100*x)) ≤ δ := by
  have h := (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 2).const_mul (12*M)
  rw [mul_zero] at h
  filter_upwards [h.eventually (ge_mem_nhds hd), eventually_ge_atTop (1:ℝ)] with x hs hx
  intro V W hv hv' hw
  have hx0 : 0 ≤ x := zero_le_one.trans hx
  have hm : 1 ≤ x * Real.exp (x/4) := one_le_mul_of_one_le_of_one_le hx
    (Real.one_le_exp (by positivity))
  calc
    _ ≤ 3*(x*Real.exp (x/4)) * (4*x*M*Real.exp (-100*x)) := by
      apply mul_le_mul (by linarith only [hm,hw]) _ (by positivity) (by positivity)
      gcongr
    _ = 12*M * (x^2 * Real.exp (x/4 + -100*x)) := by rw [Real.exp_add]; ring
    _ ≤ 12*M * (x^2 * Real.exp (-x)) := by
      gcongr
      linarith
    _ ≤ δ := hs

lemma credit (δ : ℝ) (hd : 0 < δ) :
    ∀ᶠ x : ℝ in atTop, ∀ V : ℝ, V * (Real.log x)^2 ≤ x/4 →
      V / (32*x^((11:ℝ)/10)) ≤ δ := by
  filter_upwards [eventually_ge_atTop (1:ℝ),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ)),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1/δ))] with x hx hl hd'
  intro V hv
  have hx0 := zero_lt_one.trans_le hx
  have hy : x ≤ x^((11:ℝ)/10) := by
    simpa only [Real.rpow_one] using Real.rpow_le_rpow_of_exponent_le hx
      (show (1:ℝ) ≤ 11/10 by norm_num)
  have hh : 1 ≤ δ * (Real.log x)^2 := by
    rw [mul_comm]
    exact (div_le_iff₀ hd).mp (hd'.trans (by nlinarith only [hl]))
  apply (div_le_iff₀ (by positivity : 0 < 32*x^((11:ℝ)/10))).mpr
  calc
    _ ≤ V * (1:ℝ) := by rw [mul_one]
    _ ≤ δ * (32*x^((11:ℝ)/10)) := by
      by_cases hV : 0 ≤ V
      · have hb := mul_le_mul_of_nonneg_left hh hV
        linarith only [hb, mul_le_mul_of_nonneg_left hv hd.le,
          mul_le_mul_of_nonneg_left hy hd.le, mul_pos hd hx0]
      · exact le_trans (by simpa using (not_le.mp hV).le : V * 1 ≤ 0) (by positivity)

/-- Use the Wilson lower bound before making a relative statement. -/
lemma normalize {ε F p e₀ e m B : ℝ} (he : 0 < ε)
    (floor : 0 < F) (low : F ≤ p + e₀) (h0 : e₀ ≤ F/2) (h : e ≤ F/2)
    (pos : 0 ≤ e) (upper : m ≤ (Real.exp B - 1) * (p + e))
    (small : B ≤ Real.log (1 + ε/2)) :
    0 < p ∧ m ≤ ε * p := by
  have hp : F/2 ≤ p := by linarith only [low,h0]
  have hpos : 0 < p := by linarith only [floor,hp]
  refine ⟨hpos, upper.trans ?_⟩
  have hb := Real.exp_le_exp.mpr small
  rw [Real.exp_log (by positivity)] at hb
  calc
    _ ≤ ε/2 * (2*p) := mul_le_mul (by linarith only [hb]) (by linarith only [hp,h])
      (by positivity) (by positivity)
    _ = _ := by ring

end YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
