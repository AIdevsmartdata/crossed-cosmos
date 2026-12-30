import ZF3_Final

/-! Module H, generic facts: mean, oscillation and contraction near the constant `1`. -/

open Real MeasureTheory

namespace YM.MK

lemma cont_sph {f : Q → ℝ} (hf : Continuous f) : Continuous (fun V : G => f V) :=
  hf.comp continuous_subtype_val

lemma int_sph {f : Q → ℝ} (hf : Continuous f) : Integrable (fun V : G => f V) haarG :=
  integrable_of_cont haarG (cont_sph hf)

/-- Invariance: `∫ h (V* U) dV = ∫ h`. -/
lemma integral_star_mul (h : Q → ℝ) {U : Q} (hU : ‖U‖ = 1) :
    ∫ V : G, h (star (V : Q) * U) ∂haarG = ∫ V : G, h V ∂haarG := by
  let W : G := ⟨U, by simpa using hU⟩
  have e : ∀ V : G, h (star (V : Q) * U) = h ((V⁻¹ * W : G) : Q) := by
    intro V
    show _ = h (((V⁻¹ : G) : Q) * U)
    rw [f3_inv_coe]
  simp_rw [e]
  rw [integral_inv_eq_self (fun V : G => h ((V * W : G) : Q)) haarG]
  exact integral_mul_right_eq_self (fun V : G => h V) W

lemma cont_conv_integrand {f g : Q → ℝ} (hf : Continuous f) (hg : Continuous g) (U : Q) :
    Continuous (fun V : G => f (V : Q) * g (star (V : Q) * U)) :=
  (cont_sph hf).mul (hg.comp (continuous_subtype_val.star.mul continuous_const))

/-- The mean of a convolution is the product of the means. -/
lemma integral_bconv {f g : Q → ℝ} (hf : Continuous f) (hg : Continuous g) :
    ∫ U : G, bconv haarG f g U ∂haarG
      = (∫ V : G, f V ∂haarG) * ∫ V : G, g V ∂haarG := by
  have c : Continuous (Function.uncurry
      (fun U V : G => f (V : Q) * g (star (V : Q) * (U : Q)))) :=
    (hf.comp (continuous_subtype_val.comp continuous_snd)).mul
      (hg.comp (((continuous_subtype_val.comp continuous_snd).star).mul
        (continuous_subtype_val.comp continuous_fst)))
  unfold bconv
  rw [integral_integral_swap (integrable_of_cont (haarG.prod haarG) c),
    ← integral_mul_const]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  show ∫ U : G, f (V : Q) * g (star (V : Q) * (U : Q)) ∂haarG = f (V : Q) * ∫ W : G, g W ∂haarG
  rw [integral_const_mul]
  congr 1
  have e : ∀ U : G, g (star (V : Q) * (U : Q)) = g ((V⁻¹ * U : G) : Q) := by
    intro U
    show _ = g (((V⁻¹ : G) : Q) * U)
    rw [f3_inv_coe]
  simp_rw [e]
  exact integral_mul_left_eq_self (fun U : G => g U) V⁻¹

/-- `(1+h₁) * (1+h₂) = 1 + h₁ * h₂` when both have mean zero. -/
lemma bconv_one_add {f g h1 h2 : Q → ℝ} {a b : ℝ} (c1 : Continuous h1) (c2 : Continuous h2)
    (z1 : ∫ V : G, h1 V ∂haarG = 0) (z2 : ∫ V : G, h2 V ∂haarG = 0)
    (e1 : ∀ q : Q, ‖q‖ = 1 → f q = a * (1 + h1 q))
    (e2 : ∀ q : Q, ‖q‖ = 1 → g q = b * (1 + h2 q))
    {U : Q} (hU : ‖U‖ = 1) :
    bconv haarG f g U = a * b * (1 + bconv haarG h1 h2 U) := by
  have i1 : Integrable (fun V : G => h1 V) haarG := int_sph c1
  have i2 : Integrable (fun V : G => h2 (star (V : Q) * U)) haarG :=
    integrable_of_cont haarG (c2.comp (continuous_subtype_val.star.mul continuous_const))
  have i3 : Integrable (fun V : G => h1 (V : Q) * h2 (star (V : Q) * U)) haarG :=
    integrable_of_cont haarG (cont_conv_integrand c1 c2 U)
  have i4 : Integrable (fun V : G => 1 + h1 V) haarG := (integrable_const _).add i1
  have i5 : Integrable (fun V : G => 1 + h1 V + h2 (star (V : Q) * U)) haarG := i4.add i2
  have e : ∀ V : G, f (V : Q) * g (star (V : Q) * U)
      = a * b * (1 + h1 V + h2 (star (V : Q) * U) + h1 (V : Q) * h2 (star (V : Q) * U)) := by
    intro V
    rw [e1 _ (norm_coe V), e2 _ (by rw [norm_mul, norm_star, norm_coe, hU, one_mul])]
    ring
  unfold bconv
  rw [integral_congr_ae (Filter.Eventually.of_forall e), integral_const_mul,
    integral_add i5 i3, integral_add i4 i2, integral_add (integrable_const _) i1,
    integral_star_mul h2 hU, z1, z2]
  simp

lemma abs_bconv_le {f g : Q → ℝ} {M N : ℝ} (hM : 0 ≤ M)
    (bf : ∀ q : Q, ‖q‖ = 1 → |f q| ≤ M) (bg : ∀ q : Q, ‖q‖ = 1 → |g q| ≤ N)
    {U : Q} (hU : ‖U‖ = 1) : |bconv haarG f g U| ≤ M * N := by
  have h := norm_integral_le_of_norm_le_const (μ := haarG)
    (f := fun V : G => f (V : Q) * g (star (V : Q) * U)) (C := M * N)
    (Filter.Eventually.of_forall fun V => by
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (bf _ (norm_coe V))
        (bg _ (by rw [norm_mul, norm_star, norm_coe, hU, one_mul])) (abs_nonneg _) hM)
  simpa [bconv, Real.norm_eq_abs] using h

lemma mean_pow_pos {f : Q → ℝ} (hf : Adm f) : 0 < ∫ V : G, f (V : Q) ^ 4 ∂haarG := by
  have ag := adm_pow hf
  have c : Continuous (fun V : G => f (V : Q) ^ 4) := cont_sph ag.smooth.continuous
  refine (integral_pos_iff_support_of_nonneg (fun V => (ag.pos _ (norm_coe V)).le)
    (integrable_of_cont haarG c)).2 ?_
  have : Function.support (fun V : G => f (V : Q) ^ 4) = Set.univ :=
    Set.eq_univ_of_forall fun V => (ag.pos _ (norm_coe V)).ne'
  rw [this, measure_univ]
  exact one_pos

/-- The normalized step has mean one. -/
lemma integral_T {f : Q → ℝ} (hf : Adm f) : ∫ U : G, T haarG f U ∂haarG = 1 := by
  have ag := adm_pow hf
  have ak : Adm (bconv haarG (fun q => f q ^ 4) (fun q => f q ^ 4)) := conv2_adm haarG ag
  have cg := ag.smooth.continuous
  have ck := ak.smooth.continuous
  unfold T
  rw [integral_div, integral_bconv ck ck, integral_bconv cg cg]
  have := (mean_pow_pos hf).ne'
  field_simp

/-- Near the constant `1` the step is a fourth-order contraction. -/
theorem contract {f : Q → ℝ} (hf : Adm f) {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1 / 100)
    (hb : ∀ q : Q, ‖q‖ = 1 → |f q - 1| ≤ ε) {U : Q} (hU : ‖U‖ = 1) :
    |T haarG f U - 1| ≤ (10 * ε) ^ 4 := by
  have ag := adm_pow hf
  have cg := ag.smooth.continuous
  set Z := ∫ V : G, f (V : Q) ^ 4 ∂haarG with hZ
  have hZ0 : 0 < Z := mean_pow_pos hf
  have lo : ∀ q : Q, ‖q‖ = 1 → (1 - ε) ^ 4 ≤ f q ^ 4 := fun q hq =>
    pow_le_pow_left₀ (by linarith) (by linarith [(abs_le.1 (hb q hq)).1]) 4
  have hi : ∀ q : Q, ‖q‖ = 1 → f q ^ 4 ≤ (1 + ε) ^ 4 := fun q hq =>
    pow_le_pow_left₀ (hf.pos q hq).le (by linarith [(abs_le.1 (hb q hq)).2]) 4
  have Zlo : (1 - ε) ^ 4 ≤ Z := by
    have := integral_mono (μ := haarG) (integrable_const ((1 - ε) ^ 4)) (int_sph cg)
      (fun V => lo _ (norm_coe V))
    simpa using this
  have Zhi : Z ≤ (1 + ε) ^ 4 := by
    have := integral_mono (μ := haarG) (int_sph cg) (integrable_const ((1 + ε) ^ 4))
      (fun V => hi _ (norm_coe V))
    simpa using this
  have key1 : (1 + ε) ^ 4 ≤ (1 + 10 * ε) * (1 - ε) ^ 4 := by
    have h2 : ε ^ 2 ≤ ε / 100 := by nlinarith
    have h3 : ε ^ 3 ≤ ε / 10000 := by nlinarith
    have h4 : ε ^ 4 ≤ ε / 1000000 := by nlinarith
    have h5 : ε ^ 5 ≤ ε / 100000000 := by nlinarith [pow_nonneg h0 3]
    nlinarith [pow_nonneg h0 2, pow_nonneg h0 3, pow_nonneg h0 4, pow_nonneg h0 5]
  have key2 : (1 - 10 * ε) * (1 + ε) ^ 4 ≤ (1 - ε) ^ 4 := by
    have h2 : ε ^ 2 ≤ ε / 100 := by nlinarith
    have h3 : ε ^ 3 ≤ ε / 10000 := by nlinarith
    nlinarith [pow_nonneg h0 2, pow_nonneg h0 3, pow_nonneg h0 4, pow_nonneg h0 5]
  set h : Q → ℝ := fun q => f q ^ 4 / Z - 1 with hh
  have ch : Continuous h := (cg.div_const Z).sub continuous_const
  have bh : ∀ q : Q, ‖q‖ = 1 → |h q| ≤ 10 * ε := by
    intro q hq
    have u : f q ^ 4 / Z ≤ 1 + 10 * ε := by
      rw [div_le_iff₀ hZ0]
      exact (hi q hq).trans (key1.trans (mul_le_mul_of_nonneg_left Zlo (by linarith)))
    have l : 1 - 10 * ε ≤ f q ^ 4 / Z := by
      rw [le_div_iff₀ hZ0]
      exact (mul_le_mul_of_nonneg_left Zhi (by linarith)).trans (key2.trans (lo q hq))
    rw [abs_le]
    show -(10 * ε) ≤ f q ^ 4 / Z - 1 ∧ f q ^ 4 / Z - 1 ≤ 10 * ε
    constructor <;> linarith
  have zh : ∫ V : G, h V ∂haarG = 0 := by
    show ∫ V : G, (f (V : Q) ^ 4 / Z - 1) ∂haarG = 0
    have i : Integrable (fun V : G => f (V : Q) ^ 4 / Z) haarG := (int_sph cg).div_const Z
    rw [integral_sub i (integrable_const _), integral_div, ← hZ, div_self hZ0.ne']
    simp
  set u := bconv haarG h h with hu
  have cu : Continuous u := by
    have e : u = fun W : Q => ∫ V : G, h (V : Q) * h (star (V : Q) * W) ∂haarG := rfl
    rw [e]
    have c : Continuous (Function.uncurry
        (fun (W : Q) (V : G) => h (V : Q) * h (star (V : Q) * W))) :=
      (ch.comp (continuous_subtype_val.comp continuous_snd)).mul
        (ch.comp (((continuous_subtype_val.comp continuous_snd).star).mul continuous_fst))
    simpa only [Measure.restrict_univ] using
      (continuous_parametric_integral_of_continuous (μ := haarG)
        (f := fun (W : Q) (V : G) => h (V : Q) * h (star (V : Q) * W)) c isCompact_univ)
  have zu : ∫ V : G, u V ∂haarG = 0 := by
    rw [hu, integral_bconv ch ch, zh, mul_zero]
  have bu : ∀ q : Q, ‖q‖ = 1 → |u q| ≤ 10 * ε * (10 * ε) := fun q hq =>
    abs_bconv_le (by linarith) bh bh hq
  have ek : ∀ q : Q, ‖q‖ = 1 → bconv haarG (fun q => f q ^ 4) (fun q => f q ^ 4) q
      = Z * Z * (1 + u q) := by
    intro q hq
    have e : ∀ p : Q, ‖p‖ = 1 → f p ^ 4 = Z * (1 + h p) := by
      intro p _
      show f p ^ 4 = Z * (1 + (f p ^ 4 / Z - 1))
      field_simp
      ring
    exact bconv_one_add ch ch zh zh e e hq
  have ekk := bconv_one_add cu cu zu zu ek ek hU
  have eT : T haarG f U = 1 + bconv haarG u u U := by
    unfold T
    rw [ekk, ← hZ]
    have := hZ0.ne'
    field_simp
  rw [eT, add_sub_cancel_left]
  refine (abs_bconv_le (by positivity) bu bu hU).trans (le_of_eq ?_)
  ring

/-- Small stiffness and mean one imply closeness to `1`. -/
theorem near_one {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ0 : 0 ≤ J) (hJ1 : J ≤ 1 / 2000)
    (hJ : Stiff f J) (hm : ∫ V : G, f V ∂haarG = 1) {U : Q} (hU : ‖U‖ = 1) :
    |f U - 1| ≤ 1 / 100 := by
  have hmono := monotone_aux hf hJ
  have bd : ∀ r ∈ Set.Icc 0 π, ‖deriv (qpot f) r‖ ≤ J * π := by
    intro r hr
    have a := hmono hr.1
    have b := hmono hr.2
    simp [deriv_qpot_zero hf] at a
    simp only [deriv_qpot_pi hf, sub_zero] at b
    have m1 := mul_le_mul_of_nonneg_left hr.2 hJ0
    have m2 := mul_nonneg hJ0 hr.1
    rw [Real.norm_eq_abs, abs_le]
    constructor <;> linarith
  have osc : ∀ V W : Q, ‖V‖ = 1 → ‖W‖ = 1 → f V ≤ Real.exp (1 / 200) * f W := by
    intro V W hV hW
    have mem : ∀ a : ℝ, Real.arccos a ∈ Set.Icc 0 π := fun a =>
      ⟨Real.arccos_nonneg a, Real.arccos_le_pi a⟩
    have h := (convex_Icc (0 : ℝ) π).norm_image_sub_le_of_norm_deriv_le
      (fun r _ => differentiable_qpot hf r) bd (mem V.re) (mem W.re)
    have d : ‖Real.arccos W.re - Real.arccos V.re‖ ≤ π := by
      rw [Real.norm_eq_abs, abs_le]
      have a := mem V.re
      have b := mem W.re
      constructor <;> linarith [a.1, a.2, b.1, b.2]
    have hp : J * π * π ≤ 1 / 200 := by
      have h10 : π * π ≤ 10 := by nlinarith [Real.pi_lt_d2, Real.pi_pos]
      have := mul_le_mul hJ1 h10 (mul_nonneg Real.pi_nonneg Real.pi_nonneg) (by norm_num)
      calc J * π * π = J * (π * π) := by ring
        _ ≤ 1 / 2000 * 10 := this
        _ = 1 / 200 := by norm_num
    have h2 : qpot f (Real.arccos W.re) - qpot f (Real.arccos V.re) ≤ 1 / 200 :=
      (Real.le_norm_self _).trans (h.trans ((mul_le_mul_of_nonneg_left d
        (mul_nonneg hJ0 Real.pi_nonneg)).trans hp))
    have l : Real.log (f V) ≤ 1 / 200 + Real.log (f W) := by
      rw [log_eq_qpot hf hV, log_eq_qpot hf hW]; linarith
    have := Real.exp_le_exp.2 l
    rwa [Real.exp_add, Real.exp_log (hf.pos V hV), Real.exp_log (hf.pos W hW)] at this
  have c := int_sph hf.smooth.continuous
  have up : f U ≤ Real.exp (1 / 200) := by
    have := integral_mono (μ := haarG) (integrable_const (f U)) (c.const_mul (Real.exp (1 / 200)))
      (fun V => osc U V hU (norm_coe V))
    rw [integral_const_mul, hm] at this
    simpa using this
  have dn : 1 ≤ Real.exp (1 / 200) * f U := by
    have := integral_mono (μ := haarG) c (integrable_const (Real.exp (1 / 200) * f U))
      (fun V => osc V U (norm_coe V) hU)
    rw [hm] at this
    simpa using this
  have he : Real.exp (1 / 200) ≤ 1 + 1 / 100 := by
    have := Real.abs_exp_sub_one_le (x := 1 / 200) (by rw [abs_of_nonneg] <;> norm_num)
    rw [abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 200)] at this
    linarith [(abs_le.1 this).2]
  have fp := hf.pos U hU
  have m := mul_le_mul_of_nonneg_right he fp.le
  rw [abs_le]
  constructor <;> linarith

#print axioms contract
#print axioms near_one

end YM.MK
