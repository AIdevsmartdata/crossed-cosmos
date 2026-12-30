import ZF_Calculus

/-! Module F4: assembly of the loss of stiffness. The facts on binary convolution (F3) are
taken here as the fields of `ConvFacts`. -/

open Real MeasureTheory

namespace YM.MK

noncomputable def bconv (μ : Measure G) (f g : Q → ℝ) (U : Q) : ℝ :=
  ∫ V : G, f (V : Q) * g (star (V : Q) * U) ∂μ

noncomputable def bweight (μ : Measure G) (f : Q → ℝ) (U V : Q) : ℝ :=
  f V * f (star V * U) / bconv μ f f U

/-- The statements on the self-convolution used by the assembly. -/
structure ConvFacts (μ : Measure G) : Prop where
  adm : ∀ f, Adm f → Adm (bconv μ f f)
  wstiff : ∀ f, Adm f → ∀ K, 0 ≤ K → Stiff f K → ∀ U : Q, ‖U‖ = 1 → Stiff (bweight μ f U) (2 * K)
  wdata : ∀ f, Adm f → ∀ U : Q, ‖U‖ = 1 → ContDiff ℝ 2 (bweight μ f U) ∧
    (∀ V : Q, ‖V‖ = 1 → 0 < bweight μ f U V) ∧ (∫ V : G, bweight μ f U V ∂μ) = 1
  half : ∀ f, Adm f → ∀ K, 0 ≤ K → Stiff f K → Stiff (bconv μ f f) (K / 2)
  hsle : ∀ f, Adm f → ∀ U X : Q, ‖U‖ = 1 → UnitIm X →
    Hs (bconv μ f f) U X ≤ (∫ V : G, Hs f V X * bweight μ f U V ∂μ) / 2

/-- The Migdal–Kadanoff step `T f = (f⁴ / ∫ f⁴)^{*4}`. -/
noncomputable def T (μ : Measure G) (f : Q → ℝ) (U : Q) : ℝ :=
  bconv μ (bconv μ (fun q => f q ^ 4) (fun q => f q ^ 4))
    (bconv μ (fun q => f q ^ 4) (fun q => f q ^ 4)) U / (∫ V : G, f (V : Q) ^ 4 ∂μ) ^ 4

lemma adm_pow {f : Q → ℝ} (hf : Adm f) : Adm (fun q => f q ^ 4) :=
  ⟨hf.smooth.pow 4, fun q hq => pow_pos (hf.pos q hq) 4,
    fun p q hp hq h => by show f p ^ 4 = f q ^ 4; rw [hf.central p q hp hq h]⟩

lemma Hs_pow (f : Q → ℝ) (V X : Q) : Hs (fun q => f q ^ 4) V X = 4 * Hs f V X := by
  have e : (fun t => Real.log (f (V * rot X t) ^ 4))
      = fun t => 4 * Real.log (f (V * rot X t)) := by
    funext t; rw [Real.log_pow]; norm_num
  unfold Hs
  rw [e, deriv_const_mul_field', deriv_const_mul_field]
  ring

lemma Hs_div {f : Q → ℝ} {c : ℝ} (hc : c ≠ 0) (hpos : ∀ q : Q, ‖q‖ = 1 → 0 < f q)
    (hf : ContDiff ℝ 2 f) {V X : Q} (hV : ‖V‖ = 1) (hX : UnitIm X) :
    Hs (fun q => f q / c) V X = Hs f V X := by
  have e : (fun t => Real.log (f (V * rot X t) / c))
      = fun t => Real.log (f (V * rot X t)) - Real.log c := by
    funext t
    exact Real.log_div (hpos _ (by rw [norm_mul, hV, norm_rot hX, one_mul])).ne' hc
  unfold Hs
  rw [e]
  have : deriv (fun t => Real.log (f (V * rot X t)) - Real.log c)
      = deriv (fun t => Real.log (f (V * rot X t))) := by
    funext t; rw [deriv_sub_const]
  rw [this]

lemma continuous_Hs {f : Q → ℝ} (hf : Adm f) {X : Q} (hX : UnitIm X) :
    Continuous (fun V : G => Hs f V X) := by
  have cv : Continuous (fun V : G => (V : Q)) := continuous_subtype_val
  have e : (fun V : G => Hs f V X) = fun V : G =>
      (Dv X f V) ^ 2 / (f V) ^ 2 - Dv X (Dv X f) V / f V :=
    funext fun V => Hs_formula hf.smooth hf.pos (norm_coe V) hX
  have h1 : ContDiff ℝ 1 (Dv X f) :=
    contDiff_Dv X (m := 1) (by simpa [one_add_one_eq_two] using hf.smooth)
  have c1 : Continuous (fun V : G => Dv X f V) := h1.continuous.comp cv
  have c2 : Continuous (fun V : G => Dv X (Dv X f) V) :=
    (contDiff_Dv X (m := 0) (by simpa using h1)).continuous.comp cv
  have cf : Continuous (fun V : G => f V) := hf.smooth.continuous.comp cv
  have h0 : ∀ V : G, f V ≠ 0 := fun V => (hf.pos _ (norm_coe V)).ne'
  rw [e]
  exact ((c1.pow 2).div (cf.pow 2) fun V => pow_ne_zero 2 (h0 V)).sub (c2.div cf h0)

section
variable (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsMulRightInvariant]

/-- Average of an upper bound against a probability density. -/
lemma avg_le {w h b : G → ℝ} (cw : Continuous w) (ch : Continuous h) (cb : Continuous b)
    (w0 : ∀ V, 0 ≤ w V) (le : ∀ V, h V ≤ b V) :
    ∫ V, h V * w V ∂μ ≤ ∫ V, b V * w V ∂μ :=
  integral_mono (integrable_of_cont μ (ch.mul cw)) (integrable_of_cont μ (cb.mul cw))
    (fun V => mul_le_mul_of_nonneg_right (le V) (w0 V))

/-- **F4.** One Migdal–Kadanoff step loses stiffness. The transverse deficit is used on the
second convolution, on the self-convolution `k` of `f⁴`. -/
theorem stiff_step (C : ConvFacts μ) {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ0 : 0 ≤ J)
    (hJ : Stiff f J) : Stiff (T μ f) (J - J / (12 + 6 * J)) := by
  intro U X hU hX
  set g : Q → ℝ := fun q => f q ^ 4 with hg
  have ag : Adm g := adm_pow hf
  set k := bconv μ g g with hk
  have ak : Adm k := C.adm g ag
  have sg : Stiff g (4 * J) := by
    intro V Y hV hY
    rw [hg, Hs_pow]
    linarith [hJ V Y hV hY]
  have sk : Stiff k (2 * J) := by
    have := C.half g ag (4 * J) (by linarith) sg
    rwa [show 4 * J / 2 = 2 * J by ring] at this
  set s := (1 - Real.sqrt (2 * (3 * J / 4) / (3 + 2 * (3 * J / 4)))) / 2 with hs
  have cv : Continuous (fun V : G => (V : Q)) := continuous_subtype_val
  have second : Hs (bconv μ k k) U X ≤ J - J / 3 * s := by
    obtain ⟨wc, wp, wm⟩ := C.wdata k ak U hU
    set w := bweight μ k U with hw
    have cw : Continuous (fun V : G => w V) := wc.continuous.comp cv
    have cF : Continuous (fun V : G => Ft X V) := (contDiff_Ft X (n := 0)).continuous.comp cv
    have ws : Stiff w (16 * (3 * J / 4) / 3) := by
      have := C.wstiff k ak (2 * J) (by linarith) sk U hU
      rwa [show 16 * (3 * J / 4) / 3 = 2 * (2 * J) by ring]
    have low : s ≤ ∫ V : G, Ft X V * w V ∂μ :=
      F_lower μ wc wp wm (J := 3 * J / 4) (by linarith) ws hX
    have h1 := C.hsle k ak U X hU hX
    have h2 : ∫ V : G, Hs k V X * w V ∂μ
        ≤ ∫ V : G, (2 * J - 2 * J / 3 * Ft X V) * w V ∂μ := by
      refine avg_le μ (h := fun V : G => Hs k V X) (b := fun V : G => 2 * J - 2 * J / 3 * Ft X V)
        cw (continuous_Hs ak hX) (continuous_const.sub (continuous_const.mul cF))
        (fun V => (wp _ (norm_coe V)).le) (fun V => ?_)
      exact Hs_le_sub ak sk (by linarith) (norm_coe V) hX
    have h3 : ∫ V : G, (2 * J - 2 * J / 3 * Ft X V) * w V ∂μ
        = 2 * J - 2 * J / 3 * ∫ V : G, Ft X V * w V ∂μ := by
      have e : ∀ V : G, (2 * J - 2 * J / 3 * Ft X V) * w V
          = 2 * J * w V - 2 * J / 3 * (Ft X V * w V) := by intro V; ring
      have i1 : Integrable (fun V : G => 2 * J * w V) μ :=
        (integrable_of_cont μ cw).const_mul _
      have i2 : Integrable (fun V : G => 2 * J / 3 * (Ft X V * w V)) μ :=
        (integrable_of_cont μ (f := fun V : G => Ft X V * w V) (cF.mul cw)).const_mul _
      rw [integral_congr_ae (Filter.Eventually.of_forall e), integral_sub i1 i2,
        integral_const_mul, integral_const_mul, wm, mul_one]
    have h4 := mul_le_mul_of_nonneg_left low (show 0 ≤ 2 * J / 3 by linarith)
    linarith
  -- normalization
  have ak2 : Adm (bconv μ k k) := C.adm k ak
  have hm : 0 < ∫ V : G, f (V : Q) ^ 4 ∂μ := by
    have c : Continuous (fun V : G => f (V : Q) ^ 4) := ag.smooth.continuous.comp cv
    refine (integral_pos_iff_support_of_nonneg (fun V => (ag.pos _ (norm_coe V)).le)
      (integrable_of_cont μ c)).2 ?_
    have : Function.support (fun V : G => f (V : Q) ^ 4) = Set.univ :=
      Set.eq_univ_of_forall fun V => (ag.pos _ (norm_coe V)).ne'
    rw [this, measure_univ]
    exact one_pos
  have eT : Hs (T μ f) U X = Hs (bconv μ k k) U X :=
    Hs_div (pow_ne_zero 4 hm.ne') ak2.pos ak2.smooth hU hX
  have hgain := gain (J := 3 * J / 4) (s := s) (by linarith) le_rfl
  have e1 : J - J / 3 * s = 4 / 3 * (3 * J / 4 - 3 * J / 4 / 3 * s) := by ring
  have e2 : J - J / (12 + 6 * J)
      = 4 / 3 * (3 * J / 4 - 3 * J / 4 / (12 + 8 * (3 * J / 4))) := by
    have : 12 + 8 * (3 * J / 4) = 12 + 6 * J := by ring
    rw [this]; ring
  rw [eT]
  linarith

/-- The class is preserved, so the step can be iterated. -/
theorem adm_step (C : ConvFacts μ) {f : Q → ℝ} (hf : Adm f) : Adm (T μ f) := by
  have ag := adm_pow hf
  have ak := C.adm _ (C.adm _ ag)
  have cv : Continuous (fun V : G => (V : Q)) := continuous_subtype_val
  have hm : 0 < ∫ V : G, f (V : Q) ^ 4 ∂μ := by
    have c : Continuous (fun V : G => f (V : Q) ^ 4) := ag.smooth.continuous.comp cv
    refine (integral_pos_iff_support_of_nonneg (fun V => (ag.pos _ (norm_coe V)).le)
      (integrable_of_cont μ c)).2 ?_
    have : Function.support (fun V : G => f (V : Q) ^ 4) = Set.univ :=
      Set.eq_univ_of_forall fun V => (ag.pos _ (norm_coe V)).ne'
    rw [this, measure_univ]
    exact one_pos
  exact ⟨ak.smooth.div_const _, fun q hq => div_pos (ak.pos q hq) (pow_pos hm 4),
    fun p q hp hq h => by unfold T; rw [ak.central p q hp hq h]⟩

end

#print axioms stiff_step
#print axioms adm_step

end YM.MK
