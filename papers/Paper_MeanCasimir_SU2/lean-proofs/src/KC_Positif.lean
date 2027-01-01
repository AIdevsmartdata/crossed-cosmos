import KC_Cylindre
import KC_Doux

/-! # Positivity of the partition function in the flux angle, by reflection and Fourier series

Abstract part: a `2π`-periodic `C²` function of the form `f(θ - θ') = ∫ w R(θ) R(θ') dν`, `w ≥ 0`,
has nonnegative Fourier coefficients, and one second derivative controls every angle. -/

open MeasureTheory Filter Topology Set Real
open scoped Real

namespace YM.Positif

section Abstract
variable {V : Type*} [TopologicalSpace V] [CompactSpace V] [MeasurableSpace V]
  [OpensMeasurableSpace V] (ν : Measure V) [IsFiniteMeasure ν]

/-- Cosine coefficient `(1/2π) ∫₀^{2π} f(θ) cos(mθ) dθ`. -/
noncomputable def bm (f : ℝ → ℝ) (m : ℤ) : ℝ := (1 / (2 * π)) * ∫ t in (0:ℝ)..(2 * π), f t * cos (m * t)

lemma int_prod {g : ℝ → V → ℝ} (hg : Continuous (Function.uncurry g)) :
    Integrable (Function.uncurry g) ((volume.restrict (Ioc 0 (2 * π))).prod ν) := by
  obtain ⟨C, hC⟩ := ((isCompact_Icc (a := (0:ℝ)) (b := 2 * π)).prod
    (isCompact_univ (X := V))).exists_bound_of_continuousOn hg.continuousOn
  refine Integrable.of_bound hg.aestronglyMeasurable C ?_
  rw [Measure.restrict_prod_eq_prod_univ]
  filter_upwards [ae_restrict_mem (measurableSet_Ioc.prod MeasurableSet.univ)] with x hx
  exact hC x ⟨Ioc_subset_Icc_self hx.1, mem_univ _⟩

lemma swap {g : ℝ → V → ℝ} (hg : Continuous (Function.uncurry g)) :
    ∫ t in (0:ℝ)..(2 * π), ∫ v, g t v ∂ν = ∫ v, (∫ t in (0:ℝ)..(2 * π), g t v) ∂ν := by
  have h0 : (0:ℝ) ≤ 2 * π := by positivity
  simp only [intervalIntegral.integral_of_le h0]
  exact integral_integral_swap (int_prod ν hg)

variable {f : ℝ → ℝ} {w : V → ℝ} {R : ℝ → V → ℝ}

/-- Nonnegativity of the Fourier coefficients. -/
lemma bm_nonneg (cf : Continuous f) (per : Function.Periodic f (2 * π)) (cw : Continuous w)
    (cR : Continuous (Function.uncurry R)) (w0 : ∀ v, 0 ≤ w v)
    (rep : ∀ θ θ', f (θ - θ') = ∫ v, w v * (R θ v * R θ' v) ∂ν) (m : ℤ) : 0 ≤ bm f m := by
  have pi0 : (0:ℝ) < 2 * π := by positivity
  set g := fun t => f t * cos (m * t) with hg
  have pg : Function.Periodic g (2 * π) := by
    intro t
    simp only [hg]
    rw [per t, show (m:ℝ) * (t + 2 * π) = m * t + m * (2 * π) by ring, cos_add_int_mul_two_pi]
  have inner : ∀ θ : ℝ, ∫ θ' in (0:ℝ)..(2 * π), g (θ - θ') = ∫ t in (0:ℝ)..(2 * π), g t := by
    intro θ
    rw [intervalIntegral.integral_comp_sub_left g θ, sub_zero]
    have h := pg.intervalIntegral_add_eq (θ - 2 * π) 0
    rwa [sub_add_cancel, zero_add] at h
  have total : ∫ θ in (0:ℝ)..(2 * π), ∫ θ' in (0:ℝ)..(2 * π), g (θ - θ')
      = 2 * π * ∫ t in (0:ℝ)..(2 * π), g t := by
    simp only [inner, intervalIntegral.integral_const, sub_zero, smul_eq_mul]
  set C := fun v => ∫ t in (0:ℝ)..(2 * π), R t v * cos (m * t) with hC
  set S := fun v => ∫ t in (0:ℝ)..(2 * π), R t v * sin (m * t) with hS
  have cRv : ∀ v, Continuous (fun t => R t v) := fun v =>
    cR.comp (continuous_id.prodMk continuous_const)
  have ct : Continuous (fun t : ℝ => cos (m * t)) := continuous_cos.comp (continuous_const.mul continuous_id)
  have st : Continuous (fun t : ℝ => sin (m * t)) := continuous_sin.comp (continuous_const.mul continuous_id)
  have cC : Continuous C :=
    intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
      (f := fun v t => R t v * cos (m * t))
      ((cR.comp (continuous_snd.prodMk continuous_fst)).mul (ct.comp continuous_snd)) 0 (2 * π)
  have cS : Continuous S :=
    intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
      (f := fun v t => R t v * sin (m * t))
      ((cR.comp (continuous_snd.prodMk continuous_fst)).mul (st.comp continuous_snd)) 0 (2 * π)
  have step1 : ∀ θ, ∫ θ' in (0:ℝ)..(2 * π), g (θ - θ')
      = ∫ v, w v * (R θ v * cos (m * θ) * C v + R θ v * sin (m * θ) * S v) ∂ν := by
    intro θ
    have e : ∀ θ', g (θ - θ') = ∫ v, w v * (R θ v * R θ' v)
        * (cos (m * θ) * cos (m * θ') + sin (m * θ) * sin (m * θ')) ∂ν := by
      intro θ'
      simp only [hg]
      rw [rep, mul_sub, cos_sub, ← integral_mul_const]
    simp only [e]
    rw [swap ν (g := fun θ' v => w v * (R θ v * R θ' v)
        * (cos (m * θ) * cos (m * θ') + sin (m * θ) * sin (m * θ')))]
    swap
    · exact ((cw.comp continuous_snd).mul
        ((cR.comp (continuous_const.prodMk continuous_snd)).mul cR)).mul
        ((continuous_const.mul (ct.comp continuous_fst)).add
          (continuous_const.mul (st.comp continuous_fst)))
    refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
    have i1 : IntervalIntegrable (fun t => R t v * cos (m * t)) volume 0 (2 * π) :=
      ((cRv v).mul ct).intervalIntegrable _ _
    have i2 : IntervalIntegrable (fun t => R t v * sin (m * t)) volume 0 (2 * π) :=
      ((cRv v).mul st).intervalIntegrable _ _
    have e2 : ∀ θ', w v * (R θ v * R θ' v)
        * (cos (m * θ) * cos (m * θ') + sin (m * θ) * sin (m * θ'))
        = (w v * (R θ v * cos (m * θ))) * (R θ' v * cos (m * θ'))
          + (w v * (R θ v * sin (m * θ))) * (R θ' v * sin (m * θ')) := by intro θ'; ring
    simp only [e2]
    rw [intervalIntegral.integral_add (i1.const_mul _) (i2.const_mul _),
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    simp only [hC, hS]; ring
  have sq : ∫ θ in (0:ℝ)..(2 * π), ∫ θ' in (0:ℝ)..(2 * π), g (θ - θ')
      = ∫ v, w v * (C v ^ 2 + S v ^ 2) ∂ν := by
    simp only [step1]
    rw [swap ν (g := fun θ v => w v * (R θ v * cos (m * θ) * C v + R θ v * sin (m * θ) * S v))]
    swap
    · exact (cw.comp continuous_snd).mul (((cR.mul (ct.comp continuous_fst)).mul
        (cC.comp continuous_snd)).add ((cR.mul (st.comp continuous_fst)).mul
        (cS.comp continuous_snd)))
    refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
    have i1 : IntervalIntegrable (fun t => R t v * cos (m * t)) volume 0 (2 * π) :=
      ((cRv v).mul ct).intervalIntegrable _ _
    have i2 : IntervalIntegrable (fun t => R t v * sin (m * t)) volume 0 (2 * π) :=
      ((cRv v).mul st).intervalIntegrable _ _
    show ∫ t in (0:ℝ)..(2 * π), w v * (R t v * cos (m * t) * C v + R t v * sin (m * t) * S v)
      = w v * (C v ^ 2 + S v ^ 2)
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_add (i1.mul_const _)
      (i2.mul_const _), intervalIntegral.integral_mul_const, intervalIntegral.integral_mul_const]
    simp only [hC, hS]; ring
  have pos : 0 ≤ 2 * π * ∫ t in (0:ℝ)..(2 * π), g t := by
    rw [← total, sq]
    exact integral_nonneg fun v => mul_nonneg (w0 v) (add_nonneg (sq_nonneg _) (sq_nonneg _))
  have : 0 ≤ ∫ t in (0:ℝ)..(2 * π), g t := nonneg_of_mul_nonneg_right pos pi0
  unfold bm
  exact mul_nonneg (by positivity) this

end Abstract

section Fourier
variable {f f1 f2 : ℝ → ℝ} (d1 : ∀ x, HasDerivAt f (f1 x) x) (d2 : ∀ x, HasDerivAt f1 (f2 x) x)
  (c2 : Continuous f2) (per : Function.Periodic f (2 * π)) (ev : ∀ x, f (-x) = f x)

include d1 per in
lemma per1 : Function.Periodic f1 (2 * π) := by
  intro x
  have h := (d1 (x + 2 * π)).comp_add_const x (2 * π)
  rw [show (fun y => f (y + 2 * π)) = f from funext per] at h
  exact h.unique (d1 x)

include d1 d2 c2 per in
/-- `|b_m| ≤ sup |f''| / m²`. -/
lemma summable_bm : Summable (bm f) := by
  have pi0 : (0:ℝ) < 2 * π := by positivity
  have cf : Continuous f := continuous_iff_continuousAt.2 fun x => (d1 x).continuousAt
  have cf1 : Continuous f1 := continuous_iff_continuousAt.2 fun x => (d2 x).continuousAt
  obtain ⟨C, hC⟩ := (isCompact_Icc (a := (0:ℝ)) (b := 2 * π)).exists_bound_of_continuousOn
    c2.continuousOn
  have key : ∀ m : ℤ, m ≠ 0 → |bm f m| ≤ C * (1 / (m:ℝ) ^ 2) := by
    intro m hm
    have m0 : (m:ℝ) ≠ 0 := Int.cast_ne_zero.2 hm
    have s2 : sin (m * (2 * π)) = 0 := by
      have := sin_int_mul_two_pi_sub 0 m
      simpa using this
    have c1' : cos (m * (2 * π)) = 1 := cos_int_mul_two_pi m
    have dS : ∀ x : ℝ, HasDerivAt (fun t => sin (m * t) / m) (cos (m * x)) x := by
      intro x
      have h := (((hasDerivAt_id x).const_mul (m:ℝ)).sin).div_const (m:ℝ)
      refine h.congr_deriv ?_
      simp only [id_eq, mul_one]; field_simp
    have dC : ∀ x : ℝ, HasDerivAt (fun t => -cos (m * t) / m) (sin (m * x)) x := by
      intro x
      have h := (((hasDerivAt_id x).const_mul (m:ℝ)).cos).neg.div_const (m:ℝ)
      refine h.congr_deriv ?_
      simp only [id_eq, mul_one]; field_simp
    have cc : Continuous (fun t : ℝ => cos (m * t)) :=
      continuous_cos.comp (continuous_const.mul continuous_id)
    have ss : Continuous (fun t : ℝ => sin (m * t)) :=
      continuous_sin.comp (continuous_const.mul continuous_id)
    have p1 : ∫ t in (0:ℝ)..(2 * π), f t * cos (m * t)
        = -(1 / m) * ∫ t in (0:ℝ)..(2 * π), f1 t * sin (m * t) := by
      rw [intervalIntegral.integral_mul_deriv_eq_deriv_mul (u := f) (u' := f1)
        (v := fun t => sin (m * t) / m) (fun x _ => d1 x) (fun x _ => dS x)
        (cf1.intervalIntegrable _ _) (cc.intervalIntegrable _ _)]
      simp only [s2, mul_zero, sin_zero, zero_div, sub_zero, zero_sub]
      rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_neg]
      exact intervalIntegral.integral_congr fun t _ => by ring
    have p2 : ∫ t in (0:ℝ)..(2 * π), f1 t * sin (m * t)
        = (1 / m) * ∫ t in (0:ℝ)..(2 * π), f2 t * cos (m * t) := by
      rw [intervalIntegral.integral_mul_deriv_eq_deriv_mul (u := f1) (u' := f2)
        (v := fun t => -cos (m * t) / m) (fun x _ => d2 x) (fun x _ => dC x)
        (c2.intervalIntegrable _ _) (ss.intervalIntegrable _ _)]
      have e : f1 (2 * π) = f1 0 := by
        have := per1 d1 per 0; rwa [zero_add] at this
      simp only [c1', e, mul_zero, cos_zero, sub_self, zero_sub]
      rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_neg]
      exact intervalIntegral.integral_congr fun t _ => by ring
    have bnd : |∫ t in (0:ℝ)..(2 * π), f2 t * cos (m * t)| ≤ C * (2 * π) := by
      have h := intervalIntegral.norm_integral_le_of_norm_le_const (a := (0:ℝ)) (b := 2 * π)
        (C := C) (f := fun t => f2 t * cos (m * t)) (fun t ht => by
          rw [uIoc_of_le pi0.le] at ht
          rw [norm_mul]
          have a := hC t (Ioc_subset_Icc_self ht)
          have b : ‖cos (m * t)‖ ≤ 1 := abs_cos_le_one _
          have := mul_le_mul a b (norm_nonneg _) ((norm_nonneg _).trans a)
          rwa [mul_one] at this)
      rwa [sub_zero, abs_of_pos pi0, Real.norm_eq_abs] at h
    unfold bm
    rw [p1, p2]
    have e : (1 / (2 * π)) * (-(1 / (m:ℝ)) * ((1 / (m:ℝ))
          * ∫ t in (0:ℝ)..(2 * π), f2 t * cos (m * t)))
        = -((1 / (2 * π)) * (1 / (m:ℝ) ^ 2) * ∫ t in (0:ℝ)..(2 * π), f2 t * cos (m * t)) := by
      ring
    have p : (0:ℝ) ≤ (1 / (2 * π)) * (1 / (m:ℝ) ^ 2) := by positivity
    rw [e, abs_neg, abs_mul, abs_of_nonneg p]
    refine (mul_le_mul_of_nonneg_left bnd p).trans_eq ?_
    field_simp
  refine Summable.of_norm_bounded_eventually
    (g := fun m : ℤ => C * (1 / (m:ℝ) ^ 2))
    ((Real.summable_one_div_int_pow.2 one_lt_two).mul_left C) ?_
  have : ∀ᶠ m : ℤ in cofinite, m ≠ 0 := (Set.finite_singleton (0:ℤ)).eventually_cofinite_notMem.mono
    fun m h => by simpa using h
  filter_upwards [this] with m hm
  rw [Real.norm_eq_abs]; exact key m hm

include d1 d2 c2 per ev in
/-- The cosine series of `f` converges to `f` everywhere. -/
lemma hasSum_cos (θ : ℝ) : HasSum (fun m : ℤ => bm f m * cos (m * θ)) (f θ) := by
  have pi0 : (0:ℝ) < 2 * π := by positivity
  haveI : Fact (0 < 2 * π) := ⟨pi0⟩
  have cf : Continuous f := continuous_iff_continuousAt.2 fun x => (d1 x).continuousAt
  have perC : Function.Periodic (fun x => (f x : ℂ)) (2 * π) := fun x => by
    show ((f (x + 2 * π) : ℝ) : ℂ) = (f x : ℂ)
    rw [per x]
  set F : C(AddCircle (2 * π), ℂ) := ⟨perC.lift, by
    exact continuous_coinduced_dom.2 (Complex.continuous_ofReal.comp cf)⟩ with hF
  have Fc : ∀ x : ℝ, F (x : AddCircle (2 * π)) = (f x : ℂ) := fun x => rfl
  have four : ∀ (n : ℤ) (x : ℝ), fourier n (x : AddCircle (2 * π))
      = Complex.exp ((n * x : ℝ) * Complex.I) := by
    intro n x
    rw [fourier_coe_apply]
    congr 1
    have : ((2 * π : ℝ) : ℂ) ≠ 0 := by exact_mod_cast pi0.ne'
    push_cast at this ⊢
    field_simp
  have coef : ∀ n : ℤ, fourierCoeff F n = (bm f n : ℂ) := by
    intro n
    rw [fourierCoeff_eq_intervalIntegral F n 0, zero_add]
    have e : ∀ x : ℝ, fourier (-n) (x : AddCircle (2 * π)) • F (x : AddCircle (2 * π))
        = ((f x * cos (n * x) : ℝ) : ℂ) - ((f x * sin (n * x) : ℝ) : ℂ) * Complex.I := by
      intro x
      rw [four, Fc, smul_eq_mul, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
      push_cast
      rw [neg_mul, Complex.cos_neg, Complex.sin_neg]
      ring
    simp only [e]
    have i1 : IntervalIntegrable (fun x => ((f x * cos (n * x) : ℝ) : ℂ)) volume 0 (2 * π) :=
      (Complex.continuous_ofReal.comp (cf.mul (continuous_cos.comp
        (continuous_const.mul continuous_id)))).intervalIntegrable _ _
    have i2 : IntervalIntegrable (fun x => ((f x * sin (n * x) : ℝ) : ℂ) * Complex.I) volume 0
        (2 * π) := ((Complex.continuous_ofReal.comp (cf.mul (continuous_sin.comp
        (continuous_const.mul continuous_id)))).mul continuous_const).intervalIntegrable _ _
    have odd : ∫ x in (0:ℝ)..(2 * π), f x * sin (n * x) = 0 := by
      set g := fun x => f x * sin (n * x) with hg
      have pg : Function.Periodic g (2 * π) := by
        intro x
        simp only [hg]
        rw [per x, show (n:ℝ) * (x + 2 * π) = n * x + n * (2 * π) by ring, sin_add_int_mul_two_pi]
      have h := pg.intervalIntegral_add_eq 0 (-π)
      rw [zero_add, show -π + 2 * π = π by ring] at h
      have o : ∫ x in (-π)..π, g x = -∫ x in (-π)..π, g x := by
        conv_lhs => rw [← neg_neg π]
        rw [← intervalIntegral.integral_comp_neg, neg_neg, ← intervalIntegral.integral_neg]
        exact intervalIntegral.integral_congr fun x _ => by
          simp only [hg, ev, mul_neg, sin_neg]
      rw [h]; linarith
    rw [intervalIntegral.integral_sub i1 i2, intervalIntegral.integral_mul_const,
      intervalIntegral.integral_ofReal, intervalIntegral.integral_ofReal, odd]
    simp only [Complex.ofReal_zero, zero_mul, sub_zero, bm, Complex.real_smul]
    push_cast
    ring
  have sm : Summable (fourierCoeff F) := by
    rw [show fourierCoeff F = fun n => (bm f n : ℂ) from funext coef]
    exact Complex.summable_ofReal.2 (summable_bm d1 d2 c2 per)
  have h := has_pointwise_sum_fourier_series_of_summable sm (θ : AddCircle (2 * π))
  rw [Fc] at h
  have h' := Complex.reCLM.hasSum h
  simp only [Complex.reCLM_apply, Complex.ofReal_re] at h'
  refine h'.congr_fun fun n => ?_
  rw [coef, four, smul_eq_mul, Complex.re_ofReal_mul, Complex.exp_ofReal_mul_I_re]

include d1 d2 c2 per ev in
/-- **One second derivative controls every angle**, for nonnegative Fourier coefficients. -/
theorem control_of_nonneg (pos : ∀ m, 0 ≤ bm f m) :
    Summable (fun m : ℤ => (m:ℝ) ^ 2 * bm f m) ∧ ∑' m : ℤ, (m:ℝ) ^ 2 * bm f m ≤ -f2 0 ∧
    0 ≤ -f2 0 ∧ ∀ θ, f θ ≤ f 0 ∧ f 0 - f θ ≤ 2 * (-f2 0) ∧ f 0 - (-f2 0) * θ ^ 2 / 2 ≤ f θ := by
  have diffsum : ∀ t, HasSum (fun m : ℤ => bm f m * (1 - cos (m * t))) (f 0 - f t) := by
    intro t
    have h := (hasSum_cos d1 d2 c2 per ev 0).sub (hasSum_cos d1 d2 c2 per ev t)
    refine h.congr_fun fun m => ?_
    rw [mul_zero, cos_zero]; ring
  have nn : ∀ t (m : ℤ), 0 ≤ bm f m * (1 - cos (m * t)) := fun t m =>
    mul_nonneg (pos m) (sub_nonneg.2 (cos_le_one _))
  -- second order expansion of an even function at `0`
  have lim : ∀ g : ℝ → ℝ, (∀ x, g (-x) = g x) → Differentiable ℝ g →
      DifferentiableAt ℝ (deriv g) 0 →
      Tendsto (fun t => (g t - g 0) / t ^ 2) (𝓝[≠] 0) (𝓝 (deriv (deriv g) 0 / 2)) := by
    intro g e d dd
    have h := (YM.Doux.taylor_even e (Filter.Eventually.of_forall d) dd).tendsto_div_nhds_zero
    have h' := (h.mono_left (nhdsWithin_le_nhds (a := (0:ℝ)) (s := {0}ᶜ))).add_const
      (deriv (deriv g) 0 / 2)
    rw [zero_add] at h'
    refine h'.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with t (ht : t ≠ 0)
    field_simp
    ring
  have df : deriv f = f1 := funext fun x => (d1 x).deriv
  have limf : Tendsto (fun t => (f 0 - f t) / t ^ 2) (𝓝[≠] 0) (𝓝 (-f2 0 / 2)) := by
    have h := lim f ev (fun x => (d1 x).differentiableAt) (by rw [df]; exact (d2 0).differentiableAt)
    rw [df, (d2 0).deriv] at h
    rw [neg_div]
    exact h.neg.congr fun t => by ring
  have limc : ∀ m : ℤ, Tendsto (fun t => (1 - cos (m * t)) / t ^ 2) (𝓝[≠] 0)
      (𝓝 ((m:ℝ) ^ 2 / 2)) := by
    intro m
    have dg : ∀ x : ℝ, HasDerivAt (fun t => cos (m * t)) (-(sin (m * x) * m)) x := by
      intro x
      have h := ((hasDerivAt_id x).const_mul (m:ℝ)).cos
      refine h.congr_deriv ?_
      simp
    have e : deriv (fun t : ℝ => cos (m * t)) = fun x => -(sin (m * x) * m) :=
      funext fun x => (dg x).deriv
    have dg2 : HasDerivAt (fun x : ℝ => -(sin (m * x) * m)) (-((m:ℝ) ^ 2)) 0 := by
      have h := ((((hasDerivAt_id (0:ℝ)).const_mul (m:ℝ)).sin).mul_const (m:ℝ)).neg
      refine h.congr_deriv ?_
      simp [sq]
    have h := lim (fun t => cos (m * t)) (fun x => by rw [mul_neg, cos_neg])
      (fun x => (dg x).differentiableAt) (by rw [e]; exact dg2.differentiableAt)
    rw [e, dg2.deriv] at h
    rw [show (m:ℝ) ^ 2 / 2 = -(-((m:ℝ) ^ 2) / 2) by ring]
    refine h.neg.congr fun t => ?_
    rw [mul_zero, cos_zero]; ring
  have finite : ∀ s : Finset ℤ, ∑ m ∈ s, (m:ℝ) ^ 2 * bm f m ≤ -f2 0 := by
    intro s
    have hl : Tendsto (fun t => ∑ m ∈ s, bm f m * ((1 - cos (m * t)) / t ^ 2)) (𝓝[≠] 0)
        (𝓝 (∑ m ∈ s, bm f m * ((m:ℝ) ^ 2 / 2))) :=
      tendsto_finsetSum _ fun m _ => (limc m).const_mul _
    have le := le_of_tendsto_of_tendsto hl limf (Filter.Eventually.of_forall fun t => by
      have h := sum_le_hasSum s (fun m _ => nn t m) (diffsum t)
      have := div_le_div_of_nonneg_right h (sq_nonneg t)
      refine le_trans (le_of_eq ?_) this
      rw [Finset.sum_div]
      exact Finset.sum_congr rfl fun m _ => by ring)
    have e : ∑ m ∈ s, bm f m * ((m:ℝ) ^ 2 / 2) = (∑ m ∈ s, (m:ℝ) ^ 2 * bm f m) / 2 := by
      rw [Finset.sum_div]
      exact Finset.sum_congr rfl fun m _ => by ring
    rw [e] at le
    linarith
  have m0 : ∀ m : ℤ, 0 ≤ (m:ℝ) ^ 2 * bm f m := fun m => mul_nonneg (sq_nonneg _) (pos m)
  have sm : Summable (fun m : ℤ => (m:ℝ) ^ 2 * bm f m) := summable_of_sum_le m0 finite
  have tle : ∑' m : ℤ, (m:ℝ) ^ 2 * bm f m ≤ -f2 0 := sm.tsum_le_of_sum_le finite
  have K0 : 0 ≤ -f2 0 := le_trans (tsum_nonneg m0) tle
  refine ⟨sm, tle, K0, fun θ => ?_⟩
  have h1 : 0 ≤ f 0 - f θ := (diffsum θ).nonneg (nn θ)
  have h2 : f 0 - f θ ≤ 2 * ∑' m : ℤ, (m:ℝ) ^ 2 * bm f m := by
    refine hasSum_le (fun m => ?_) (diffsum θ) (sm.hasSum.mul_left 2)
    by_cases hm : m = 0
    · subst hm; simp
    have m1 : (1:ℝ) ≤ (m:ℝ) ^ 2 := by
      have : (0:ℤ) < m ^ 2 := by positivity
      exact_mod_cast this
    have c : 1 - cos (m * θ) ≤ 2 := by linarith [neg_one_le_cos (m * θ)]
    have a := mul_le_mul_of_nonneg_left c (pos m)
    have b := le_mul_of_one_le_left (pos m) m1
    linarith
  have h3 : f 0 - f θ ≤ θ ^ 2 / 2 * ∑' m : ℤ, (m:ℝ) ^ 2 * bm f m := by
    refine hasSum_le (fun m => ?_) (diffsum θ) (sm.hasSum.mul_left _)
    have c : 1 - cos (m * θ) ≤ (m * θ) ^ 2 / 2 := by
      linarith [one_sub_sq_div_two_le_cos (x := m * θ)]
    refine (mul_le_mul_of_nonneg_left c (pos m)).trans_eq ?_
    ring
  refine ⟨by linarith, by linarith, ?_⟩
  have := mul_le_mul_of_nonneg_left tle (by positivity : (0:ℝ) ≤ θ ^ 2 / 2)
  linarith

end Fourier

/-- **Abstract theorem.** A `2π`-periodic `C²` function of positive type on the circle, given in
the reflected form `f(θ - θ') = ∫ w R(θ) R(θ') dν` with `w ≥ 0`. -/
theorem positive_type_control {V : Type*} [TopologicalSpace V] [CompactSpace V]
    [MeasurableSpace V] [OpensMeasurableSpace V] (ν : Measure V) [IsFiniteMeasure ν]
    {f f1 f2 : ℝ → ℝ} {w : V → ℝ} {R : ℝ → V → ℝ}
    (d1 : ∀ x, HasDerivAt f (f1 x) x) (d2 : ∀ x, HasDerivAt f1 (f2 x) x) (c2 : Continuous f2)
    (per : Function.Periodic f (2 * π)) (cw : Continuous w)
    (cR : Continuous (Function.uncurry R)) (w0 : ∀ v, 0 ≤ w v)
    (rep : ∀ θ θ', f (θ - θ') = ∫ v, w v * (R θ v * R θ' v) ∂ν) :
    (∀ m, 0 ≤ bm f m) ∧ (∀ θ, HasSum (fun m : ℤ => bm f m * cos (m * θ)) (f θ)) ∧
    0 ≤ -f2 0 ∧
    ∀ θ, f θ ≤ f 0 ∧ f 0 - f θ ≤ 2 * (-f2 0) ∧ f 0 - (-f2 0) * θ ^ 2 / 2 ≤ f θ := by
  have cf : Continuous f := continuous_iff_continuousAt.2 fun x => (d1 x).continuousAt
  have pos := bm_nonneg ν cf per cw cR w0 rep
  have ev : ∀ x, f (-x) = f x := by
    intro x
    have a := rep 0 x
    have b := rep x 0
    rw [zero_sub] at a
    rw [sub_zero] at b
    rw [a, b]
    exact integral_congr_ae (Filter.Eventually.of_forall fun v => by simp only []; ring)
  have h := control_of_nonneg d1 d2 c2 per ev pos
  exact ⟨pos, hasSum_cos d1 d2 c2 per ev, h.2.2.1, h.2.2.2⟩

#print axioms positive_type_control

end YM.Positif

/-! ## The lattice cylinder of the article -/

namespace YM.Ring

open YM.MK YM.Positif Finset

lemma star_rot {X : Q} (hX : UnitIm X) (t : ℝ) : star (rot X t) = rot X (-t) := by
  apply QuaternionAlgebra.ext <;> simp [rot, hX.re]

/-- Reflection of a loop reverses the sign of its flux. -/
lemma re_star_rot {X : Q} (hX : UnitIm X) (W : Q) (u : ℝ) :
    (star W * rot X (-u)).re = (W * rot X u).re := by
  rw [← star_rot hX, ← star_mul, Quaternion.re_star, re_mul_comm]

lemma sum_zmod_range (n : ℕ) [NeZero n] (g : ZMod n → ℝ) :
    ∑ c, g c = ∑ k ∈ range n, g (k : ZMod n) := by
  refine Finset.sum_nbij' (fun c => c.val) (fun k => (k : ZMod n)) (fun c _ => ?_)
    (fun _ _ => mem_univ _) (fun c _ => ?_) (fun k hk => ?_) (fun c _ => ?_)
  · exact mem_range.2 (ZMod.val_lt c)
  · exact ZMod.natCast_zmod_val c
  · exact ZMod.val_natCast_of_lt (mem_range.1 hk)
  · rw [ZMod.natCast_zmod_val]

/-- The `2b` indices split into `b` pairs of mirror loops. -/
lemma sum_mirror (b : ℕ) [NeZero b] (g : ZMod (2 * b) → ℝ) :
    ∑ c, g c = ∑ k ∈ range b,
      (g (k : ZMod (2 * b)) + g (((2 * b - 1 - k : ℕ)) : ZMod (2 * b))) := by
  have key : ∀ h : ℕ → ℝ, ∑ k ∈ range (2 * b), h k
      = ∑ k ∈ range b, (h k + h (2 * b - 1 - k)) := by
    intro h
    rw [sum_add_distrib, two_mul, sum_range_add]
    congr 1
    rw [← sum_range_reflect (fun k => h (b + k))]
    refine sum_congr rfl fun k hk => ?_
    have := mem_range.1 hk
    congr 1
    omega
  rw [sum_zmod_range]
  exact key (fun k => g (k : ZMod (2 * b)))

section Refl
variable (b ℓ₂ ℓ₃ : ℕ) [NeZero b] [NeZero ℓ₂] [NeZero ℓ₃]

/-- Rays of one half: `c = 1, …, b-1`. -/
abbrev Half := Fin (b - 1) × Tor ℓ₂ ℓ₃
/-- The two fixed rays `c = 0` and `c = b`. -/
abbrev Fx := Fin 2 × Tor ℓ₂ ℓ₃ → G
abbrev Idx := (Fin 2 × Tor ℓ₂ ℓ₃) ⊕ (Half b ℓ₂ ℓ₃ ⊕ Half b ℓ₂ ℓ₃)

/-- The ray of an index: fixed, right half, left half (the mirror image). -/
def toRay : Idx b ℓ₂ ℓ₃ → Ray b ℓ₂ ℓ₃
  | .inl (i, s) => (((if i = 0 then 0 else b : ℕ) : ZMod (2 * b)), s)
  | .inr (.inl (j, s)) => (((j.val + 1 : ℕ) : ZMod (2 * b)), s)
  | .inr (.inr (j, s)) => (((2 * b - j.val - 1 : ℕ) : ZMod (2 * b)), s)

lemma toRay_bij (hb : 2 ≤ b) : Function.Bijective (toRay b ℓ₂ ℓ₃) := by
  have v : ∀ n : ℕ, n < 2 * b → ((n : ZMod (2 * b))).val = n :=
    fun n hn => ZMod.val_natCast_of_lt hn
  have key : ∀ (n n' : ℕ), n < 2 * b → n' < 2 * b → ((n : ZMod (2 * b))) = n' → n = n' := by
    intro n n' hn hn' h
    have := congrArg ZMod.val h
    rwa [v n hn, v n' hn'] at this
  rw [Fintype.bijective_iff_injective_and_card]
  constructor
  · rintro (⟨i, s⟩ | ⟨j, s⟩ | ⟨j, s⟩) (⟨i', s'⟩ | ⟨j', s'⟩ | ⟨j', s'⟩) h <;>
      simp only [toRay, Prod.mk.injEq] at h <;> obtain ⟨h1, h2⟩ := h
    all_goals subst h2
    · have h3 := key _ _ (by split_ifs <;> omega) (by split_ifs <;> omega) h1
      have : i = i' := by
        have a : i = 0 ∨ i = 1 := by omega
        have c : i' = 0 ∨ i' = 1 := by omega
        rcases a with rfl | rfl <;> rcases c with rfl | rfl <;> simp at h3 ⊢ <;> omega
      rw [this]
    · have := j'.isLt
      have h3 := key _ _ (by split_ifs <;> omega) (by omega) h1
      split_ifs at h3 <;> omega
    · have := j'.isLt
      have h3 := key _ _ (by split_ifs <;> omega) (by omega) h1
      split_ifs at h3 <;> omega
    · have := j.isLt
      have h3 := key _ _ (by omega) (by split_ifs <;> omega) h1
      split_ifs at h3 <;> omega
    · have := j.isLt
      have := j'.isLt
      have h3 := key _ _ (by omega) (by omega) h1
      have : j = j' := Fin.ext (by omega)
      rw [this]
    · have := j.isLt
      have := j'.isLt
      have h3 := key _ _ (by omega) (by omega) h1
      omega
    · have := j.isLt
      have h3 := key _ _ (by omega) (by split_ifs <;> omega) h1
      split_ifs at h3 <;> omega
    · have := j.isLt
      have := j'.isLt
      have h3 := key _ _ (by omega) (by omega) h1
      omega
    · have := j.isLt
      have := j'.isLt
      have h3 := key _ _ (by omega) (by omega) h1
      have : j = j' := Fin.ext (by omega)
      rw [this]
  · simp only [Fintype.card_sum, Fintype.card_prod, Fintype.card_fin, ZMod.card]
    obtain ⟨k, hk⟩ : ∃ k, b = k + 2 := ⟨b - 2, by omega⟩
    subst hk
    rw [show k + 2 - 1 = k + 1 by omega]
    ring

noncomputable def eR (hb : 2 ≤ b) : Idx b ℓ₂ ℓ₃ ≃ Ray b ℓ₂ ℓ₃ :=
  Equiv.ofBijective _ (toRay_bij b ℓ₂ ℓ₃ hb)

/-- All rays from the fixed ones, the right half and the left half. -/
noncomputable def glue (hb : 2 ≤ b) (F : Fx ℓ₂ ℓ₃) (A B : Half b ℓ₂ ℓ₃ → G) :
    Ray b ℓ₂ ℓ₃ → G :=
  fun x => Sum.elim F (Sum.elim A B) ((eR b ℓ₂ ℓ₃ hb).symm x)

lemma glue_toRay (hb : 2 ≤ b) (F : Fx ℓ₂ ℓ₃) (A B : Half b ℓ₂ ℓ₃ → G) (i : Idx b ℓ₂ ℓ₃) :
    glue b ℓ₂ ℓ₃ hb F A B (toRay b ℓ₂ ℓ₃ i) = Sum.elim F (Sum.elim A B) i := by
  have : (eR b ℓ₂ ℓ₃ hb).symm (toRay b ℓ₂ ℓ₃ i) = i := (eR b ℓ₂ ℓ₃ hb).symm_apply_apply i
  unfold glue; rw [this]

lemma cont_glue (hb : 2 ≤ b) {α : Type*} [TopologicalSpace α] {F : α → Fx ℓ₂ ℓ₃}
    {A B : α → Half b ℓ₂ ℓ₃ → G} (cF : Continuous F) (cA : Continuous A) (cB : Continuous B) :
    Continuous (fun a => glue b ℓ₂ ℓ₃ hb (F a) (A a) (B a)) := by
  refine continuous_pi fun x => ?_
  unfold glue
  rcases (eR b ℓ₂ ℓ₃ hb).symm x with i | j | j
  · exact (continuous_apply i).comp cF
  · exact (continuous_apply j).comp cA
  · exact (continuous_apply j).comp cB

/-- Fubini for the decomposition of the rays. -/
lemma integral_glue (hb : 2 ≤ b) {g : (Ray b ℓ₂ ℓ₃ → G) → ℝ} (cg : Continuous g) :
    ∫ q, g q ∂μI (Ray b ℓ₂ ℓ₃)
      = ∫ F, ∫ A, ∫ B, g (glue b ℓ₂ ℓ₃ hb F A B) ∂μI (Half b ℓ₂ ℓ₃) ∂μI (Half b ℓ₂ ℓ₃)
          ∂μI (Fin 2 × Tor ℓ₂ ℓ₃) := by
  have m1 := measurePreserving_piCongrLeft (fun _ : Ray b ℓ₂ ℓ₃ => haarG) (eR b ℓ₂ ℓ₃ hb)
  have m2 := measurePreserving_sumPiEquivProdPi_symm (fun _ : Idx b ℓ₂ ℓ₃ => haarG)
  have m3 := measurePreserving_sumPiEquivProdPi_symm
    (fun _ : Half b ℓ₂ ℓ₃ ⊕ Half b ℓ₂ ℓ₃ => haarG)
  have m := (m1.comp m2).comp ((MeasurePreserving.id (μI (Fin 2 × Tor ℓ₂ ℓ₃))).prod m3)
  set Φ := ((MeasurableEquiv.prodCongr (MeasurableEquiv.refl (Fx ℓ₂ ℓ₃))
      (MeasurableEquiv.sumPiEquivProdPi
        (fun _ : Half b ℓ₂ ℓ₃ ⊕ Half b ℓ₂ ℓ₃ => G)).symm).trans
    ((MeasurableEquiv.sumPiEquivProdPi (fun _ : Idx b ℓ₂ ℓ₃ => G)).symm.trans
      (MeasurableEquiv.piCongrLeft (fun _ => G) (eR b ℓ₂ ℓ₃ hb)))) with hΦ
  have mΦ : MeasurePreserving Φ
      ((μI (Fin 2 × Tor ℓ₂ ℓ₃)).prod ((μI (Half b ℓ₂ ℓ₃)).prod (μI (Half b ℓ₂ ℓ₃))))
      (μI (Ray b ℓ₂ ℓ₃)) := m
  have eΦ : ∀ z, Φ z = glue b ℓ₂ ℓ₃ hb z.1 z.2.1 z.2.2 := by
    intro z
    funext x
    obtain ⟨i, rfl⟩ := (eR b ℓ₂ ℓ₃ hb).surjective x
    have h2 : glue b ℓ₂ ℓ₃ hb z.1 z.2.1 z.2.2 ((eR b ℓ₂ ℓ₃ hb) i)
        = Sum.elim z.1 (Sum.elim z.2.1 z.2.2) i := glue_toRay b ℓ₂ ℓ₃ hb _ _ _ i
    rw [h2]
    show (MeasurableEquiv.piCongrLeft (fun _ => G) (eR b ℓ₂ ℓ₃ hb))
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : Idx b ℓ₂ ℓ₃ => G)).symm
        (z.1, (MeasurableEquiv.sumPiEquivProdPi
          (fun _ : Half b ℓ₂ ℓ₃ ⊕ Half b ℓ₂ ℓ₃ => G)).symm z.2)) ((eR b ℓ₂ ℓ₃ hb) i) = _
    rw [MeasurableEquiv.piCongrLeft_apply_apply]
    rcases i with i | j | j <;> rfl
  have c : Continuous (fun z : Fx ℓ₂ ℓ₃ × ((Half b ℓ₂ ℓ₃ → G) × (Half b ℓ₂ ℓ₃ → G)) =>
      g (glue b ℓ₂ ℓ₃ hb z.1 z.2.1 z.2.2)) :=
    cg.comp (cont_glue b ℓ₂ ℓ₃ hb continuous_fst (continuous_fst.comp continuous_snd)
      (continuous_snd.comp continuous_snd))
  rw [← mΦ.integral_comp' g]
  simp only [eΦ]
  rw [integral_prod _ (integrable_of_cont _ c)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun F => ?_)
  have c' : Continuous (fun z : (Half b ℓ₂ ℓ₃ → G) × (Half b ℓ₂ ℓ₃ → G) =>
      g (glue b ℓ₂ ℓ₃ hb F z.1 z.2)) :=
    cg.comp (cont_glue b ℓ₂ ℓ₃ hb continuous_const continuous_fst continuous_snd)
  exact integral_prod _ (integrable_of_cont _ c')

/-! ### The ray of index `k` in each half -/

/-- Ray of index `k ∈ {0, …, b}` of a half. -/
noncomputable def Qr (F : Fx ℓ₂ ℓ₃) (A : Half b ℓ₂ ℓ₃ → G) (k : ℕ) (s : Tor ℓ₂ ℓ₃) : G :=
  if k = 0 then F (0, s) else if k = b then F (1, s)
  else if h : k - 1 < b - 1 then A (⟨k - 1, h⟩, s) else 1

lemma glue_right (hb : 2 ≤ b) (F : Fx ℓ₂ ℓ₃) (A B : Half b ℓ₂ ℓ₃ → G) {k : ℕ} (hk : k ≤ b)
    (s : Tor ℓ₂ ℓ₃) :
    glue b ℓ₂ ℓ₃ hb F A B ((k : ZMod (2 * b)), s) = Qr b ℓ₂ ℓ₃ F A k s := by
  unfold Qr
  split_ifs with h0 h1 h2
  · subst h0
    have : (((0 : ℕ) : ZMod (2 * b)), s) = toRay b ℓ₂ ℓ₃ (.inl (0, s)) := by simp [toRay]
    rw [this, glue_toRay]; rfl
  · subst h1
    have : ((k : ZMod (2 * k)), s) = toRay k ℓ₂ ℓ₃ (.inl (1, s)) := by simp [toRay]
    rw [this, glue_toRay]; rfl
  · have : ((k : ZMod (2 * b)), s) = toRay b ℓ₂ ℓ₃ (.inr (.inl (⟨k - 1, h2⟩, s))) := by
      simp only [toRay]
      rw [show k - 1 + 1 = k by omega]
    rw [this, glue_toRay]; rfl
  · exfalso; omega

lemma glue_left (hb : 2 ≤ b) (F : Fx ℓ₂ ℓ₃) (A B : Half b ℓ₂ ℓ₃ → G) {k : ℕ} (hk : k ≤ b)
    (s : Tor ℓ₂ ℓ₃) :
    glue b ℓ₂ ℓ₃ hb F A B (((2 * b - k : ℕ) : ZMod (2 * b)), s) = Qr b ℓ₂ ℓ₃ F B k s := by
  by_cases h0 : k = 0
  · have : ((2 * b - k : ℕ) : ZMod (2 * b)) = ((0 : ℕ) : ZMod (2 * b)) := by
      rw [h0, Nat.sub_zero, ZMod.natCast_self, Nat.cast_zero]
    rw [this, glue_right b ℓ₂ ℓ₃ hb F A B (Nat.zero_le _), h0]
    simp [Qr]
  by_cases h1 : k = b
  · have : 2 * b - k = b := by omega
    rw [this, glue_right b ℓ₂ ℓ₃ hb F A B le_rfl, h1]
    simp [Qr, NeZero.ne b]
  have h2 : k - 1 < b - 1 := by omega
  have : (((2 * b - k : ℕ) : ZMod (2 * b)), s)
      = toRay b ℓ₂ ℓ₃ (.inr (.inr (⟨k - 1, h2⟩, s))) := by
    simp only [toRay]
    rw [show 2 * b - (k - 1) - 1 = 2 * b - k by omega]
  rw [this, glue_toRay]
  unfold Qr
  rw [if_neg h0, if_neg h1, dif_pos h2]
  rfl

lemma pathLink_mirror (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) {k : ℕ} (hk : k < b) (s : Tor ℓ₂ ℓ₃) :
    pathLink b ℓ₂ ℓ₃ ω (2 * b - 1 - k) s = star (pathLink b ℓ₂ ℓ₃ ω k s) := by
  unfold pathLink
  by_cases h : 1 ≤ k ∧ k ≤ b - 2
  · rw [dif_neg (by omega), dif_pos (show b + 1 ≤ 2 * b - 1 - k ∧ 2 * b - 1 - k ≤ 2 * b - 2
      by omega), dif_pos h]
    have e : 2 * b - (2 * b - 1 - k) - 2 = k - 1 := by omega
    simp only [e]
  · rw [dif_neg (by omega), dif_neg (by omega), dif_neg h, dif_neg (by omega), star_one]

/-- The action of the plaquettes of one half, with flux `θ` on the loop `0`. -/
noncomputable def Ract (X : Q) (ω : Inner b ℓ₂ ℓ₃) (F : Fx ℓ₂ ℓ₃) (A : Half b ℓ₂ ℓ₃ → G)
    (θ : ℝ) : ℝ :=
  (∑ k ∈ range b, ∑ s : Tor ℓ₂ ℓ₃,
    (star (Qr b ℓ₂ ℓ₃ F A k s : Q) * pathLink b ℓ₂ ℓ₃ ω k s
      * (Qr b ℓ₂ ℓ₃ F A (k + 1) s : Q) * rot X (if k = 0 then θ else 0)).re)
  + ∑ x : Half b ℓ₂ ℓ₃, ∑ μ : Fin 2,
    (star (A x : Q) * (ω.2 (x.1, x.2, μ) : Q) * (A (x.1, x.2 + stp ℓ₂ ℓ₃ μ) : Q)).re

/-- The transverse plaquettes of the two fixed rays. -/
noncomputable def Fact (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) (F : Fx ℓ₂ ℓ₃) : ℝ :=
  ∑ i : Fin 2 × Tor ℓ₂ ℓ₃, ∑ μ : Fin 2,
    (star (F i : Q) * (ω.2 (⟨if i.1 = 0 then 0 else b - 2, by split_ifs <;> omega⟩, i.2, μ) : Q)
      * (F (i.1, i.2 + stp ℓ₂ ℓ₃ μ) : Q)).re

/-- The action with flux `a c` on the loop `c`. -/
noncomputable def Sa (hb : 2 ≤ b) (X : Q) (ω : Inner b ℓ₂ ℓ₃) (a : ZMod (2 * b) → ℝ)
    (q : Ray b ℓ₂ ℓ₃ → G) : ℝ :=
  (∑ c, ∑ s : Tor ℓ₂ ℓ₃,
    (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (.inl (c, s)) q * rot X (a c)).re)
  + ∑ x : Ray b ℓ₂ ℓ₃, ∑ μ : Fin 2,
    (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (.inr (x, μ)) q).re

/-- The flux on the loop `0` and on its mirror image. -/
noncomputable def a2 (θ θ' : ℝ) (c : ZMod (2 * b)) : ℝ :=
  (if c.val = 0 then θ else 0) + (if c.val = 2 * b - 1 then -θ' else 0)

/-- **Reflection**: the action splits into two identical halves. -/
lemma Sa_glue (hb : 2 ≤ b) {X : Q} (hX : UnitIm X) (ω : Inner b ℓ₂ ℓ₃) (θ θ' : ℝ)
    (F : Fx ℓ₂ ℓ₃) (A B : Half b ℓ₂ ℓ₃ → G) :
    Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') (glue b ℓ₂ ℓ₃ hb F A B)
      = Ract b ℓ₂ ℓ₃ X ω F A θ + Ract b ℓ₂ ℓ₃ X ω F B θ' + Fact b ℓ₂ ℓ₃ hb ω F := by
  have loops : (∑ c, ∑ s : Tor ℓ₂ ℓ₃,
      (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (.inl (c, s))
        (glue b ℓ₂ ℓ₃ hb F A B) * rot X (a2 b θ θ' c)).re)
      = (∑ k ∈ range b, ∑ s : Tor ℓ₂ ℓ₃,
          (star (Qr b ℓ₂ ℓ₃ F A k s : Q) * pathLink b ℓ₂ ℓ₃ ω k s
            * (Qr b ℓ₂ ℓ₃ F A (k + 1) s : Q) * rot X (if k = 0 then θ else 0)).re)
        + ∑ k ∈ range b, ∑ s : Tor ℓ₂ ℓ₃,
          (star (Qr b ℓ₂ ℓ₃ F B k s : Q) * pathLink b ℓ₂ ℓ₃ ω k s
            * (Qr b ℓ₂ ℓ₃ F B (k + 1) s : Q) * rot X (if k = 0 then θ' else 0)).re := by
    rw [sum_mirror, sum_add_distrib]
    congr 1
    · refine sum_congr rfl fun k hk => sum_congr rfl fun s _ => ?_
      have k1 := mem_range.1 hk
      have v : ((k : ZMod (2 * b))).val = k := ZMod.val_natCast_of_lt (by omega)
      have ea : a2 b θ θ' (k : ZMod (2 * b)) = if k = 0 then θ else 0 := by
        unfold a2
        rw [v, if_neg (show k ≠ 2 * b - 1 by omega), add_zero]
      have t : ((k : ZMod (2 * b)) + 1) = ((k + 1 : ℕ) : ZMod (2 * b)) := by push_cast; ring
      unfold V
      simp only [srcC, tgtC, mC]
      rw [ea, v, t, glue_right b ℓ₂ ℓ₃ hb F A B (by omega : k ≤ b),
        glue_right b ℓ₂ ℓ₃ hb F A B (by omega : k + 1 ≤ b)]
    · refine sum_congr rfl fun k hk => sum_congr rfl fun s _ => ?_
      have k1 := mem_range.1 hk
      have v : (((2 * b - 1 - k : ℕ)) : ZMod (2 * b)).val = 2 * b - 1 - k :=
        ZMod.val_natCast_of_lt (by omega)
      have ea : a2 b θ θ' ((2 * b - 1 - k : ℕ) : ZMod (2 * b))
          = -(if k = 0 then θ' else 0) := by
        unfold a2
        rw [v, if_neg (show 2 * b - 1 - k ≠ 0 by omega), zero_add]
        by_cases h : k = 0
        · rw [if_pos h, if_pos (show 2 * b - 1 - k = 2 * b - 1 by omega)]
        · rw [if_neg h, if_neg (show 2 * b - 1 - k ≠ 2 * b - 1 by omega), neg_zero]
      have t : (((2 * b - 1 - k : ℕ) : ZMod (2 * b)) + 1) = ((2 * b - k : ℕ) : ZMod (2 * b)) := by
        rw [show 2 * b - k = (2 * b - 1 - k) + 1 by omega]; push_cast; ring
      have t' : ((2 * b - 1 - k : ℕ) : ZMod (2 * b)) = ((2 * b - (k + 1) : ℕ) : ZMod (2 * b)) := by
        rw [show 2 * b - (k + 1) = 2 * b - 1 - k by omega]
      unfold V
      simp only [srcC, tgtC, mC]
      rw [ea, v, t]
      conv_lhs => rw [show glue b ℓ₂ ℓ₃ hb F A B (((2 * b - 1 - k : ℕ) : ZMod (2 * b)), s)
        = Qr b ℓ₂ ℓ₃ F B (k + 1) s by
          rw [t']; exact glue_left b ℓ₂ ℓ₃ hb F A B (by omega : k + 1 ≤ b) s]
      rw [glue_left b ℓ₂ ℓ₃ hb F A B (by omega : k ≤ b), pathLink_mirror b ℓ₂ ℓ₃ hb ω k1,
        ← re_star_rot hX (star (Qr b ℓ₂ ℓ₃ F B k s : Q) * pathLink b ℓ₂ ℓ₃ ω k s
          * (Qr b ℓ₂ ℓ₃ F B (k + 1) s : Q))]
      simp only [star_mul, star_star, mul_assoc]
  have trans : (∑ x : Ray b ℓ₂ ℓ₃, ∑ μ : Fin 2,
      (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (.inr (x, μ))
        (glue b ℓ₂ ℓ₃ hb F A B)).re)
      = Fact b ℓ₂ ℓ₃ hb ω F
        + ((∑ x : Half b ℓ₂ ℓ₃, ∑ μ : Fin 2,
            (star (A x : Q) * (ω.2 (x.1, x.2, μ) : Q) * (A (x.1, x.2 + stp ℓ₂ ℓ₃ μ) : Q)).re)
          + ∑ x : Half b ℓ₂ ℓ₃, ∑ μ : Fin 2,
            (star (B x : Q) * (ω.2 (x.1, x.2, μ) : Q) * (B (x.1, x.2 + stp ℓ₂ ℓ₃ μ) : Q)).re) := by
    rw [← Equiv.sum_comp (eR b ℓ₂ ℓ₃ hb), Fintype.sum_sum_type, Fintype.sum_sum_type]
    have val : ∀ (n : ℕ), n < 2 * b → ((n : ZMod (2 * b))).val = n :=
      fun n hn => ZMod.val_natCast_of_lt hn
    congr 1
    · unfold Fact
      refine sum_congr rfl fun i _ => sum_congr rfl fun μ _ => ?_
      obtain ⟨i, s⟩ := i
      have e : (eR b ℓ₂ ℓ₃ hb) (.inl (i, s)) = toRay b ℓ₂ ℓ₃ (.inl (i, s)) := rfl
      have e' : ((toRay b ℓ₂ ℓ₃ (.inl (i, s))).1, (toRay b ℓ₂ ℓ₃ (.inl (i, s))).2 + stp ℓ₂ ℓ₃ μ)
          = toRay b ℓ₂ ℓ₃ (.inl (i, s + stp ℓ₂ ℓ₃ μ)) := rfl
      unfold V
      simp only [srcC, tgtC, mC, e]
      rw [show glue b ℓ₂ ℓ₃ hb F A B (toRay b ℓ₂ ℓ₃ (.inl (i, s))) = F (i, s) from
          glue_toRay b ℓ₂ ℓ₃ hb F A B _]
      simp only [toRay]
      rw [show glue b ℓ₂ ℓ₃ hb F A B
            ((((if i = 0 then 0 else b : ℕ)) : ZMod (2 * b)), s + stp ℓ₂ ℓ₃ μ)
          = F (i, s + stp ℓ₂ ℓ₃ μ) from
          glue_toRay b ℓ₂ ℓ₃ hb F A B (.inl (i, s + stp ℓ₂ ℓ₃ μ))]
      have h : height b (((if i = 0 then 0 else b : ℕ) : ZMod (2 * b))).val - 1
          = if i = 0 then 0 else b - 2 := by
        rw [val _ (by split_ifs <;> omega)]
        unfold height
        by_cases h : i = 0
        · simp [h]
        · rw [if_neg h, if_neg (NeZero.ne b), if_neg (show ¬b ≤ b - 1 by omega), if_pos rfl,
            if_neg h]
          omega
      simp only [h]
    · congr 1
      · refine sum_congr rfl fun x _ => sum_congr rfl fun μ _ => ?_
        obtain ⟨j, s⟩ := x
        have j1 := j.isLt
        have e : (eR b ℓ₂ ℓ₃ hb) (.inr (.inl (j, s)))
            = (((j.val + 1 : ℕ) : ZMod (2 * b)), s) := rfl
        unfold V
        simp only [srcC, tgtC, mC, e]
        rw [show glue b ℓ₂ ℓ₃ hb F A B (((j.val + 1 : ℕ) : ZMod (2 * b)), s) = A (j, s) from
            glue_toRay b ℓ₂ ℓ₃ hb F A B (.inr (.inl (j, s))),
          show glue b ℓ₂ ℓ₃ hb F A B (((j.val + 1 : ℕ) : ZMod (2 * b)), s + stp ℓ₂ ℓ₃ μ)
              = A (j, s + stp ℓ₂ ℓ₃ μ) from
            glue_toRay b ℓ₂ ℓ₃ hb F A B (.inr (.inl (j, s + stp ℓ₂ ℓ₃ μ)))]
        have h : height b (((j.val + 1 : ℕ) : ZMod (2 * b))).val - 1 = j.val := by
          rw [val _ (by omega)]
          unfold height
          rw [if_neg (by omega), if_pos (show j.val + 1 ≤ b - 1 by omega)]
          omega
        simp only [h, Fin.eta]
      · refine sum_congr rfl fun x _ => sum_congr rfl fun μ _ => ?_
        obtain ⟨j, s⟩ := x
        have j1 := j.isLt
        have e : (eR b ℓ₂ ℓ₃ hb) (.inr (.inr (j, s)))
            = (((2 * b - j.val - 1 : ℕ) : ZMod (2 * b)), s) := rfl
        unfold V
        simp only [srcC, tgtC, mC, e]
        rw [show glue b ℓ₂ ℓ₃ hb F A B (((2 * b - j.val - 1 : ℕ) : ZMod (2 * b)), s)
              = B (j, s) from glue_toRay b ℓ₂ ℓ₃ hb F A B (.inr (.inr (j, s))),
          show glue b ℓ₂ ℓ₃ hb F A B
                (((2 * b - j.val - 1 : ℕ) : ZMod (2 * b)), s + stp ℓ₂ ℓ₃ μ)
              = B (j, s + stp ℓ₂ ℓ₃ μ) from
            glue_toRay b ℓ₂ ℓ₃ hb F A B (.inr (.inr (j, s + stp ℓ₂ ℓ₃ μ)))]
        have h : height b (((2 * b - j.val - 1 : ℕ) : ZMod (2 * b))).val - 1 = j.val := by
          rw [val _ (by omega)]
          unfold height
          rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
          omega
        simp only [h, Fin.eta]
  unfold Sa Ract
  rw [loops, trans]
  ring

/-! ### The gauge move: only the total flux matters -/

lemma integral_gauge (g : (Ray b ℓ₂ ℓ₃ → G) → ℝ) (h : Ray b ℓ₂ ℓ₃ → G) :
    ∫ q, g (fun x => q x * h x) ∂μI (Ray b ℓ₂ ℓ₃) = ∫ q, g q ∂μI (Ray b ℓ₂ ℓ₃) := by
  set e := MeasurableEquiv.piCongrRight (fun x => MeasurableEquiv.mulRight (h x))
  have mp : MeasurePreserving e (μI (Ray b ℓ₂ ℓ₃)) (μI (Ray b ℓ₂ ℓ₃)) :=
    measurePreserving_pi _ _ (fun x => measurePreserving_mul_right haarG (h x))
  exact mp.integral_comp' g

/-- The uniform flux `Θ/(2b)` can be moved onto the loop `0` and its mirror image. -/
lemma integral_move (hb : 2 ≤ b) {X : Q} (hX : UnitIm X) (ω : Inner b ℓ₂ ℓ₃) (β θ θ' : ℝ) :
    ∫ q, Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (fun _ => (θ - θ') / (2 * b)) q) ∂μI (Ray b ℓ₂ ℓ₃)
      = ∫ q, Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') q) ∂μI (Ray b ℓ₂ ℓ₃) := by
  have b0 : (b : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (NeZero.ne b)
  set u := (θ - θ') / (2 * b) with hu
  set t : ZMod (2 * b) → ℝ := fun c => (if c.val = 0 then 0 else θ) - c.val * u with ht
  have step : ∀ c : ZMod (2 * b), t (c + 1) + u - t c = a2 b θ θ' c := by
    intro c
    have lt := ZMod.val_lt c
    have v1 : (c + 1).val = (c.val + 1) % (2 * b) := by
      rw [← ZMod.val_natCast]; push_cast; rw [ZMod.natCast_zmod_val]
    have total : (2 * (b : ℝ)) * u = θ - θ' := by rw [hu]; field_simp
    unfold a2
    simp only [ht, v1]
    by_cases h : c.val = 2 * b - 1
    · have m : (c.val + 1) % (2 * b) = 0 := by
        rw [h, show 2 * b - 1 + 1 = 2 * b by omega, Nat.mod_self]
      have n0 : c.val ≠ 0 := by omega
      have cv : (c.val : ℝ) = 2 * b - 1 := by
        rw [h, Nat.cast_sub (by omega)]; push_cast; ring
      rw [m, if_pos rfl, if_neg n0, if_neg n0, if_pos h, cv, Nat.cast_zero]
      linear_combination total
    · have m : (c.val + 1) % (2 * b) = c.val + 1 := Nat.mod_eq_of_lt (by omega)
      rw [m, if_neg (Nat.succ_ne_zero _), if_neg h, Nat.cast_succ]
      by_cases h0 : c.val = 0
      · rw [if_pos h0, if_pos h0, h0]; simp
      · rw [if_neg h0, if_neg h0]; ring
  set g : Ray b ℓ₂ ℓ₃ → G := fun x => grot X hX (t x.1) with hg
  rw [← integral_gauge b ℓ₂ ℓ₃
    (fun q => Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (fun _ => u) q)) g]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
  have co : ∀ x : Ray b ℓ₂ ℓ₃, ((q x * g x : G) : Q) = (q x : Q) * rot X (t x.1) := fun _ => rfl
  have S : Sa b ℓ₂ ℓ₃ hb X ω (fun _ => u) (fun x => q x * g x)
      = Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') q := by
    unfold Sa V
    simp only [srcC, tgtC, co, star_mul, star_rot hX]
    congr 1
    · refine sum_congr rfl fun c _ => sum_congr rfl fun s _ => ?_
      set m := mC b ℓ₂ ℓ₃ hb ω (.inl (c, s))
      set p := star (q (c, s) : Q)
      set r := (q (c + 1, s) : Q)
      have e : rot X (-t c) * p * m * (r * rot X (t (c + 1))) * rot X u
          = rot X (-t c) * (p * m * r * rot X (t (c + 1) + u)) := by
        rw [← rot_add hX (t (c + 1)) u]; simp only [mul_assoc]
      rw [e, re_mul_comm, mul_assoc, rot_add hX]
      congr 3
      rw [← step c]; ring
    · refine sum_congr rfl fun x _ => sum_congr rfl fun μ _ => ?_
      set m := mC b ℓ₂ ℓ₃ hb ω (.inr (x, μ))
      set p := star (q x : Q)
      set r := (q (x.1, x.2 + stp ℓ₂ ℓ₃ μ) : Q)
      have e : rot X (-t x.1) * p * m * (r * rot X (t x.1))
          = rot X (-t x.1) * (p * m * r * rot X (t x.1)) := by simp only [mul_assoc]
      rw [e, re_mul_comm, mul_assoc, rot_add hX, add_neg_cancel, rot_zero, mul_one]
  show Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (fun _ => u) (fun x => q x * g x))
    = Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') q)
  rw [S]

/-! ### The reflected form of the partition function -/

lemma Zcyl_eq (hb : 2 ≤ b) (β : ℝ) (X : Q) (Θ : ℝ) :
    Zcyl b ℓ₂ ℓ₃ hb β X Θ = ∫ ω, Real.exp (β * innerAction b ℓ₂ ℓ₃ ω)
      * (∫ q, Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (fun _ => Θ / (2 * b)) q) ∂μI (Ray b ℓ₂ ℓ₃))
        ∂nuC b ℓ₂ ℓ₃ := by
  unfold Zcyl Zmix Zr
  refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
  show _ * _ = _ * _
  congr 1
  refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
  show Real.exp _ = Real.exp _
  congr 2
  rw [Fintype.sum_sum_type]
  unfold Sa
  congr 1
  · rw [Fintype.sum_prod_type]
    refine sum_congr rfl fun c _ => sum_congr rfl fun s _ => ?_
    simp only [phiC, one_div_mul_eq_div]
  · rw [Fintype.sum_prod_type]
    refine sum_congr rfl fun x _ => sum_congr rfl fun μ _ => ?_
    simp only [phiC, zero_mul, rot_zero, mul_one]

lemma cont_Qr {α : Type*} [TopologicalSpace α] {F : α → Fx ℓ₂ ℓ₃} {A : α → Half b ℓ₂ ℓ₃ → G}
    (cF : Continuous F) (cA : Continuous A) (k : ℕ) (s : Tor ℓ₂ ℓ₃) :
    Continuous (fun a => (Qr b ℓ₂ ℓ₃ (F a) (A a) k s : Q)) := by
  refine continuous_subtype_val.comp ?_
  unfold Qr
  split_ifs
  · exact (continuous_apply _).comp cF
  · exact (continuous_apply _).comp cF
  · exact (continuous_apply _).comp cA
  · exact continuous_const

lemma cont_pathLink (c : ℕ) (s : Tor ℓ₂ ℓ₃) :
    Continuous (fun ω => pathLink b ℓ₂ ℓ₃ ω c s) := by
  unfold pathLink
  split_ifs
  · exact continuous_subtype_val.comp ((continuous_apply _).comp continuous_fst)
  · exact (continuous_subtype_val.comp ((continuous_apply _).comp continuous_fst)).star
  · exact continuous_const

lemma cont_Ract {X : Q} {α : Type*} [TopologicalSpace α] {ω : α → Inner b ℓ₂ ℓ₃}
    {F : α → Fx ℓ₂ ℓ₃} {A : α → Half b ℓ₂ ℓ₃ → G} {θ : α → ℝ} (cω : Continuous ω)
    (cF : Continuous F) (cA : Continuous A) (cθ : Continuous θ) :
    Continuous (fun a => Ract b ℓ₂ ℓ₃ X (ω a) (F a) (A a) (θ a)) := by
  have ca : ∀ x, Continuous (fun a => (A a x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp cA)
  have cw : ∀ x, Continuous (fun a => ((ω a).2 x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp (continuous_snd.comp cω))
  have cr : ∀ k : ℕ, Continuous (fun a => rot X (if k = 0 then θ a else 0)) := by
    intro k
    refine (contDiff_rot X (n := 0)).continuous.comp ?_
    split_ifs
    exacts [cθ, continuous_const]
  unfold Ract
  refine Continuous.add ?_ ?_
  · refine continuous_finset_sum _ fun k _ => continuous_finset_sum _ fun s _ => cont_re.comp ?_
    exact (((cont_Qr b ℓ₂ ℓ₃ cF cA k s).star.mul ((cont_pathLink b ℓ₂ ℓ₃ k s).comp cω)).mul
      (cont_Qr b ℓ₂ ℓ₃ cF cA (k + 1) s)).mul (cr k)
  · refine continuous_finset_sum _ fun x _ => continuous_finset_sum _ fun μ _ => cont_re.comp ?_
    exact ((ca _).star.mul (cw _)).mul (ca _)

lemma cont_Fact (hb : 2 ≤ b) {α : Type*} [TopologicalSpace α] {ω : α → Inner b ℓ₂ ℓ₃}
    {F : α → Fx ℓ₂ ℓ₃} (cω : Continuous ω) (cF : Continuous F) :
    Continuous (fun a => Fact b ℓ₂ ℓ₃ hb (ω a) (F a)) := by
  have cf : ∀ x, Continuous (fun a => (F a x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp cF)
  have cw : ∀ x, Continuous (fun a => ((ω a).2 x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp (continuous_snd.comp cω))
  unfold Fact
  refine continuous_finset_sum _ fun i _ => continuous_finset_sum _ fun μ _ => cont_re.comp ?_
  exact ((cf _).star.mul (cw _)).mul (cf _)

/-- The conditioning variables: inner links and the two fixed rays. -/
abbrev Cond := Inner b ℓ₂ ℓ₃ × Fx ℓ₂ ℓ₃

noncomputable def nuV : Measure (Cond b ℓ₂ ℓ₃) := (nuC b ℓ₂ ℓ₃).prod (μI (Fin 2 × Tor ℓ₂ ℓ₃))

noncomputable def wV (hb : 2 ≤ b) (β : ℝ) (v : Cond b ℓ₂ ℓ₃) : ℝ :=
  Real.exp (β * innerAction b ℓ₂ ℓ₃ v.1) * Real.exp (β * Fact b ℓ₂ ℓ₃ hb v.1 v.2)

/-- The integral over one half. -/
noncomputable def Rhalf (β : ℝ) (X : Q) (θ : ℝ) (v : Cond b ℓ₂ ℓ₃) : ℝ :=
  ∫ A, Real.exp (β * Ract b ℓ₂ ℓ₃ X v.1 v.2 A θ) ∂μI (Half b ℓ₂ ℓ₃)

lemma cont_Rhalf (β : ℝ) (X : Q) : Continuous (Function.uncurry (Rhalf b ℓ₂ ℓ₃ β X)) := by
  have c0 : Continuous (fun p : (ℝ × Cond b ℓ₂ ℓ₃) × (Half b ℓ₂ ℓ₃ → G) =>
      Ract b ℓ₂ ℓ₃ X p.1.2.1 p.1.2.2 p.2 p.1.1) :=
    cont_Ract b ℓ₂ ℓ₃ (X := X)
      (ω := fun p : (ℝ × Cond b ℓ₂ ℓ₃) × (Half b ℓ₂ ℓ₃ → G) => p.1.2.1)
      (F := fun p => p.1.2.2) (A := fun p => p.2) (θ := fun p => p.1.1)
      (continuous_fst.comp (continuous_snd.comp continuous_fst))
      (continuous_snd.comp (continuous_snd.comp continuous_fst)) continuous_snd
      (continuous_fst.comp continuous_fst)
  have c : Continuous (Function.uncurry fun (x : ℝ × Cond b ℓ₂ ℓ₃) (A : Half b ℓ₂ ℓ₃ → G) =>
      Real.exp (β * Ract b ℓ₂ ℓ₃ X x.2.1 x.2.2 A x.1)) :=
    (continuous_const.mul c0).rexp
  have h := continuous_parametric_integral_of_continuous (μ := μI (Half b ℓ₂ ℓ₃)) c
    isCompact_univ
  simp only [Measure.restrict_univ] at h
  exact h

/-- **Reflection positivity**: `Z(θ - θ') = ∫ w R(θ) R(θ')`. -/
lemma Zcyl_reflected (hb : 2 ≤ b) (β : ℝ) {X : Q} (hX : UnitIm X) (θ θ' : ℝ) :
    Zcyl b ℓ₂ ℓ₃ hb β X (θ - θ') = ∫ v, wV b ℓ₂ ℓ₃ hb β v
      * (Rhalf b ℓ₂ ℓ₃ β X θ v * Rhalf b ℓ₂ ℓ₃ β X θ' v) ∂nuV b ℓ₂ ℓ₃ := by
  have cR : ∀ θ : ℝ, Continuous (Rhalf b ℓ₂ ℓ₃ β X θ) := fun θ =>
    Continuous.uncurry_left (f := Rhalf b ℓ₂ ℓ₃ β X) θ (cont_Rhalf b ℓ₂ ℓ₃ β X)
  have cw : Continuous (wV b ℓ₂ ℓ₃ hb β) :=
    (continuous_const.mul ((cont_innerAction b ℓ₂ ℓ₃).comp continuous_fst)).rexp.mul
      (continuous_const.mul (cont_Fact b ℓ₂ ℓ₃ hb continuous_fst continuous_snd)).rexp
  have ci : Continuous (fun v => wV b ℓ₂ ℓ₃ hb β v
      * (Rhalf b ℓ₂ ℓ₃ β X θ v * Rhalf b ℓ₂ ℓ₃ β X θ' v)) := cw.mul ((cR θ).mul (cR θ'))
  unfold nuV
  rw [integral_prod _ (integrable_of_cont _ ci), Zcyl_eq]
  refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
  show Real.exp (β * innerAction b ℓ₂ ℓ₃ ω) * _ = _
  rw [integral_move b ℓ₂ ℓ₃ hb hX]
  have cS : Continuous (fun q : Ray b ℓ₂ ℓ₃ → G =>
      Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') q)) := by
    refine (continuous_const.mul (Continuous.add ?_ ?_)).rexp
    · exact continuous_finset_sum _ fun c _ => continuous_finset_sum _ fun s _ =>
        cont_re.comp ((cont_V _ _ _ _).mul continuous_const)
    · exact continuous_finset_sum _ fun x _ => continuous_finset_sum _ fun μ _ =>
        cont_re.comp (cont_V _ _ _ _)
  rw [integral_glue b ℓ₂ ℓ₃ hb cS, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun F => ?_)
  have e : ∀ A B : Half b ℓ₂ ℓ₃ → G,
      Real.exp (β * Sa b ℓ₂ ℓ₃ hb X ω (a2 b θ θ') (glue b ℓ₂ ℓ₃ hb F A B))
        = Real.exp (β * Fact b ℓ₂ ℓ₃ hb ω F)
          * (Real.exp (β * Ract b ℓ₂ ℓ₃ X ω F A θ)
            * Real.exp (β * Ract b ℓ₂ ℓ₃ X ω F B θ')) := by
    intro A B
    rw [Sa_glue b ℓ₂ ℓ₃ hb hX, ← Real.exp_add, ← Real.exp_add]
    congr 1; ring
  simp only [e, integral_const_mul, integral_mul_const, wV, Rhalf]
  ring

/-! ### Conclusion -/

lemma Zcyl_C2 (hb : 2 ≤ b) (β : ℝ) {X : Q} (hX : UnitIm X) :
    ∃ f1 f2 : ℝ → ℝ, (∀ t, HasDerivAt (Zcyl b ℓ₂ ℓ₃ hb β X) (f1 t) t) ∧
      (∀ t, HasDerivAt f1 (f2 t) t) ∧ Continuous f2 := by
  set φ := phiC b ℓ₂ ℓ₃
  let α := Inner b ℓ₂ ℓ₃ × (Ray b ℓ₂ ℓ₃ → G)
  set μ : Measure α := (nuC b ℓ₂ ℓ₃).prod (μI (Ray b ℓ₂ ℓ₃)) with hμ
  let W := fun (t : ℝ) (e : Plaq b ℓ₂ ℓ₃) (p : α) =>
    V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb p.1) e p.2 * rot X (φ e * t)
  let S0 := fun (t : ℝ) (p : α) => β * innerAction b ℓ₂ ℓ₃ p.1 + β * ∑ e, (W t e p).re
  let S1 := fun (t : ℝ) (p : α) => β * ∑ e, φ e * (W t e p * X).re
  let S2 := fun (t : ℝ) (p : α) => β * ∑ e, φ e * (φ e * (W t e p * X * X).re)
  have cV : ∀ e, Continuous (fun p : α =>
      V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb p.1) e p.2) := by
    intro e
    have c : ∀ x, Continuous (fun p : α => (p.2 x : Q)) :=
      fun x => continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd)
    exact ((c _).star.mul ((cont_mC b ℓ₂ ℓ₃ hb e).comp continuous_fst)).mul (c _)
  have cW : ∀ e, Continuous (fun x : ℝ × α => W x.1 e x.2) := fun e =>
    ((cV e).comp continuous_snd).mul
      ((contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have c0 : Continuous (Function.uncurry S0) :=
    (continuous_const.mul ((cont_innerAction b ℓ₂ ℓ₃).comp
      (continuous_fst.comp continuous_snd))).add
      (continuous_const.mul (continuous_finset_sum _ fun e _ => cont_re.comp (cW e)))
  have c1 : Continuous (Function.uncurry S1) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ =>
      continuous_const.mul (cont_re.comp ((cW e).mul continuous_const)))
  have c2 : Continuous (Function.uncurry S2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => continuous_const.mul
      (continuous_const.mul (cont_re.comp (((cW e).mul continuous_const).mul continuous_const))))
  have dr : ∀ (e : Plaq b ℓ₂ ℓ₃) t, HasDerivAt (fun s => rot X (φ e * s))
      (rot X (φ e * t) * X * (φ e : Q)) t := by
    intro e t
    have hc : HasDerivAt (fun s : ℝ => φ e * s) (φ e) t := by
      simpa using (hasDerivAt_id t).const_mul (φ e)
    have h := (hasDerivAt_rot hX (φ e * t)).scomp t hc
    refine h.congr_deriv ?_
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  have re_coe : ∀ (a : Q) (c : ℝ), (a * (c : Q)).re = c * a.re := by
    intro a c
    rw [← Quaternion.coe_commutes, Quaternion.coe_mul_eq_smul]
    simp
  have d0 : ∀ t p, HasDerivAt (fun s => S0 s p) (S1 t p) t := by
    intro t p
    refine ((HasDerivAt.fun_sum fun e _ => ?_).const_mul β).const_add _
    have h := hasDerivAt_re ((dr e t).const_mul
      (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb p.1) e p.2))
    refine h.congr_deriv ?_
    rw [← re_coe]
    simp only [W, mul_assoc]
  have d1 : ∀ t p, HasDerivAt (fun s => S1 s p) (S2 t p) t := by
    intro t p
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re (((dr e t).const_mul
      (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb p.1) e p.2)).mul_const X)
    refine (h.const_mul (φ e)).congr_deriv ?_
    congr 1
    rw [← re_coe]
    congr 1
    simp only [W, mul_assoc, Quaternion.coe_commutes (φ e) X]
  have cF : Continuous (Function.uncurry fun t p => Real.exp (S0 t p)) := c0.rexp
  have cF1 : Continuous (Function.uncurry fun t p => Real.exp (S0 t p) * S1 t p) := c0.rexp.mul c1
  have cF2 : Continuous (Function.uncurry fun t p =>
      Real.exp (S0 t p) * S1 t p * S1 t p + Real.exp (S0 t p) * S2 t p) :=
    ((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2)
  have D0 := hasDerivAt_integral_compact μ cF cF1 (fun t p => (d0 t p).exp)
  have D1 := hasDerivAt_integral_compact μ cF1 cF2 (fun t p => (d0 t p).exp.mul (d1 t p))
  have eZ : Zcyl b ℓ₂ ℓ₃ hb β X = fun t => ∫ p, Real.exp (S0 t p) ∂μ := by
    funext t
    have i : Integrable (fun p => Real.exp (S0 t p)) μ :=
      integrable_of_cont μ ((c0.comp (Continuous.prodMk_right t)).rexp)
    rw [hμ, integral_prod _ (hμ ▸ i)]
    unfold Zcyl Zmix Zr
    refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    show _ * _ = _
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only [S0, W, φ, Real.exp_add]
  have c3 := continuous_parametric_integral_of_continuous (μ := μ) cF2 isCompact_univ
  simp only [Measure.restrict_univ] at c3
  refine ⟨fun t => ∫ p, Real.exp (S0 t p) * S1 t p ∂μ,
    fun t => ∫ p, (Real.exp (S0 t p) * S1 t p * S1 t p + Real.exp (S0 t p) * S2 t p) ∂μ,
    fun t => ?_, D1, c3⟩
  rw [eZ]; exact D0 t

/-- **Theorem 1 of the article for `a = 2`.** The cosine coefficients of `Z` are nonnegative, the
series converges to `Z`, and the one number `K` controls every angle, `Θ = π` included. -/
theorem cylinder_positive (hb : 2 ≤ b) {β : ℝ} (hβ : 0 ≤ β) {X : Q} (hX : UnitIm X) :
    (∀ m : ℤ, 0 ≤ bm (Zcyl b ℓ₂ ℓ₃ hb β X) m) ∧
    (∀ Θ, HasSum (fun m : ℤ => bm (Zcyl b ℓ₂ ℓ₃ hb β X) m * Real.cos (m * Θ))
      (Zcyl b ℓ₂ ℓ₃ hb β X Θ)) ∧
    0 ≤ Kcyl b ℓ₂ ℓ₃ hb β X ∧
    ∀ Θ, Zcyl b ℓ₂ ℓ₃ hb β X Θ ≤ Zcyl b ℓ₂ ℓ₃ hb β X 0 ∧
      Zcyl b ℓ₂ ℓ₃ hb β X 0 - Zcyl b ℓ₂ ℓ₃ hb β X Θ
        ≤ 2 * Kcyl b ℓ₂ ℓ₃ hb β X * Zcyl b ℓ₂ ℓ₃ hb β X 0 ∧
      (1 - Kcyl b ℓ₂ ℓ₃ hb β X * Θ ^ 2 / 2) * Zcyl b ℓ₂ ℓ₃ hb β X 0
        ≤ Zcyl b ℓ₂ ℓ₃ hb β X Θ := by
  obtain ⟨f1, f2, d1, d2, c2⟩ := Zcyl_C2 b ℓ₂ ℓ₃ hb β hX
  have Zpos := (Zcyl_regular b ℓ₂ ℓ₃ hb hβ hX).1
  set f := Zcyl b ℓ₂ ℓ₃ hb β X with hf
  have rep : ∀ θ θ', f (θ - θ') = ∫ v, wV b ℓ₂ ℓ₃ hb β v
      * (Rhalf b ℓ₂ ℓ₃ β X θ v * Rhalf b ℓ₂ ℓ₃ β X θ' v) ∂nuV b ℓ₂ ℓ₃ :=
    Zcyl_reflected b ℓ₂ ℓ₃ hb β hX
  have rper : ∀ θ v, Rhalf b ℓ₂ ℓ₃ β X (θ + 2 * Real.pi) v = Rhalf b ℓ₂ ℓ₃ β X θ v := by
    intro θ v
    have r : ∀ k : ℕ, rot X (if k = 0 then θ + 2 * Real.pi else 0)
        = rot X (if k = 0 then θ else 0) := by
      intro k
      split_ifs
      · simp [rot, Real.cos_add_two_pi, Real.sin_add_two_pi]
      · rfl
    unfold Rhalf Ract
    simp only [r]
  have per : Function.Periodic f (2 * Real.pi) := by
    intro θ
    have a := rep (θ + 2 * Real.pi) 0
    have c := rep θ 0
    rw [sub_zero] at a c
    rw [a, c]
    simp only [rper]
  have ev : ∀ x, f (-x) = f x := by
    intro x
    have a := rep 0 x
    have c := rep x 0
    rw [zero_sub] at a
    rw [sub_zero] at c
    rw [a, c]
    exact integral_congr_ae (Filter.Eventually.of_forall fun v => by simp only []; ring)
  have cw : Continuous (wV b ℓ₂ ℓ₃ hb β) :=
    (continuous_const.mul ((cont_innerAction b ℓ₂ ℓ₃).comp continuous_fst)).rexp.mul
      (continuous_const.mul (cont_Fact b ℓ₂ ℓ₃ hb continuous_fst continuous_snd)).rexp
  haveI : IsFiniteMeasure (nuV b ℓ₂ ℓ₃) := by unfold nuV; infer_instance
  have A := positive_type_control (nuV b ℓ₂ ℓ₃) d1 d2 c2 per cw (cont_Rhalf b ℓ₂ ℓ₃ β X)
    (fun v => mul_nonneg (Real.exp_pos _).le (Real.exp_pos _).le) rep
  obtain ⟨pos, series, k0, ctl⟩ := A
  -- `K = -Z''(0) / Z(0)`
  have f10 : f1 0 = 0 := by
    have h := deriv_comp_neg f (0 : ℝ)
    rw [show (fun x => f (-x)) = f from funext ev, neg_zero, (d1 0).deriv] at h
    linarith
  have Z0 : 0 < f 0 := Zpos 0
  have dlog : deriv (fun t => Real.log (f t)) = fun t => f1 t / f t :=
    funext fun t => ((d1 t).log (Zpos t).ne').deriv
  have K : Kcyl b ℓ₂ ℓ₃ hb β X * f 0 = -f2 0 := by
    unfold Kcyl
    rw [← hf, dlog, ((d2 0).fun_div (d1 0) Z0.ne').deriv, f10]
    have := Z0.ne'
    field_simp
    ring
  have K0 : 0 ≤ Kcyl b ℓ₂ ℓ₃ hb β X :=
    nonneg_of_mul_nonneg_left (K ▸ k0) Z0
  refine ⟨pos, series, K0, fun Θ => ?_⟩
  obtain ⟨h1, h2, h3⟩ := ctl Θ
  rw [← K] at h2 h3
  refine ⟨h1, by linarith, ?_⟩
  have e : (1 - Kcyl b ℓ₂ ℓ₃ hb β X * Θ ^ 2 / 2) * f 0
      = f 0 - Kcyl b ℓ₂ ℓ₃ hb β X * f 0 * Θ ^ 2 / 2 := by ring
  rw [e]; exact h3

end Refl

#print axioms Zcyl_reflected
#print axioms cylinder_positive

end YM.Ring
