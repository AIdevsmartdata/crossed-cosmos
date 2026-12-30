import ZD_SansPincement

/-! Real-variable estimates: the partition function has no zero near the real axis at
distance `1/(48 V)`, which bounds the two first derivatives of the defect; Landau
inequality; integration around exceptional points. -/
noncomputable section
namespace YM.Zeros
open Filter Set Metric OneSmallBox OneBox4 YM.TroisCylindres Topology MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1000000

local instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _
local instance : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

lemma Zc_near (s : ℕ) (x : ℝ) (ζ : ℂ) (hζ : ‖ζ‖ * (48 * (s : ℝ) ^ 4) ≤ 1) :
    ‖Zc s s s s ((x : ℂ) + ζ) - Zc s s s s (x : ℂ)‖ ≤ Z x s s s s / 2 := by
  let μ : Measure (Link s s s s → SU2) := Measure.pi fun _ => haar
  have hc : ∀ z : ℂ, Continuous fun u : Link s s s s → SU2 =>
      Complex.exp (-z * (action s s s s u : ℂ)) := fun z =>
    Complex.continuous_exp.comp
      (continuous_const.mul (Complex.continuous_ofReal.comp (continuous_action s s s s)))
  have hi : ∀ z : ℂ, Integrable (fun u : Link s s s s → SU2 =>
      Complex.exp (-z * (action s s s s u : ℂ))) μ := fun z =>
    (hc z).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hg : Integrable (fun u => Real.exp (-x * action s s s s u) / 2) μ :=
    (((continuous_const.mul (continuous_action s s s s)).rexp).div_const
      2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have e : Zc s s s s ((x : ℂ) + ζ) - Zc s s s s (x : ℂ) =
      ∫ u, (Complex.exp (-((x : ℂ) + ζ) * (action s s s s u : ℂ)) -
        Complex.exp (-(x : ℂ) * (action s s s s u : ℂ))) ∂μ :=
    (integral_sub (hi _) (hi _)).symm
  have eZ : Z x s s s s / 2 = ∫ u, Real.exp (-x * action s s s s u) / 2 ∂μ := by
    rw [integral_div]
    rfl
  rw [e, eZ]
  refine norm_integral_le_of_norm_le hg (Filter.Eventually.of_forall fun u => ?_)
  have h0 := action_nonneg s s s s u
  have h1 := action_le s s s s u
  have hw : ‖-ζ * (action s s s s u : ℂ)‖ ≤ 1 / 4 := by
    rw [norm_mul, norm_neg, Complex.norm_real, Real.norm_of_nonneg h0]
    have h2 : action s s s s u ≤ 12 * (s : ℝ) ^ 4 := by
      refine h1.trans (le_of_eq ?_)
      push_cast
      ring
    have := mul_le_mul_of_nonneg_left h2 (norm_nonneg ζ)
    nlinarith
  have hsplit : Complex.exp (-((x : ℂ) + ζ) * (action s s s s u : ℂ)) -
      Complex.exp (-(x : ℂ) * (action s s s s u : ℂ)) =
      Complex.exp (-(x : ℂ) * (action s s s s u : ℂ)) *
        (Complex.exp (-ζ * (action s s s s u : ℂ)) - 1) := by
    rw [mul_sub, mul_one, ← Complex.exp_add]
    ring_nf
  have hre : ‖Complex.exp (-(x : ℂ) * (action s s s s u : ℂ))‖ =
      Real.exp (-x * action s s s s u) := by
    rw [Complex.norm_exp]
    simp
  rw [hsplit, norm_mul, hre, div_eq_mul_one_div]
  apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
  have := Complex.norm_exp_sub_one_le (x := -ζ * (action s s s s u : ℂ)) (by linarith)
  linarith

/-- Cauchy estimates for the logarithmic derivative near a real point. -/
lemma cauchy_logDeriv {F : ℂ → ℂ} (hd : Differentiable ℂ F) {x : ℂ} {r N : ℝ} (hr : 0 < r)
    (hN : 0 < N) (hx : ‖F x‖ = N) (hn : ∀ z ∈ closedBall x r, ‖F z - F x‖ ≤ N / 2) :
    (∀ z ∈ closedBall x r, F z ≠ 0) ∧ ‖deriv F x / F x‖ ≤ 2 / r ∧
      ‖deriv (fun z => deriv F z / F z) x‖ ≤ 8 / r ^ 2 := by
  have hlow : ∀ z ∈ closedBall x r, N / 2 ≤ ‖F z‖ := by
    intro z hz
    have h1 := hn z hz
    have h2 := norm_le_norm_sub_add (F x) (F z)
    rw [norm_sub_rev] at h2
    linarith
  have hne : ∀ z ∈ closedBall x r, F z ≠ 0 := by
    intro z hz h
    have := hlow z hz
    rw [h, norm_zero] at this
    linarith
  have hr2 : 0 < r / 2 := by positivity
  have hw : ∀ z ∈ closedBall x (r / 2), ‖deriv F z / F z‖ ≤ 2 / r := by
    intro z hz
    have hzr : z ∈ closedBall x r := closedBall_subset_closedBall (by linarith) hz
    have hsub : ∀ w ∈ sphere z (r / 2), ‖F w - F x‖ ≤ N / 2 := by
      intro w hw
      refine hn w ?_
      rw [mem_closedBall]
      have h1 := dist_triangle w z x
      rw [mem_sphere] at hw
      rw [mem_closedBall] at hz
      linarith
    have key := Complex.norm_deriv_le_of_forall_mem_sphere_norm_le hr2
      ((hd.sub_const (F x)).diffContOnCl) hsub
    rw [deriv_sub_const] at key
    rw [norm_div, div_le_iff₀ (norm_pos_iff.mpr (hne z hzr))]
    refine key.trans ?_
    have h1 := mul_le_mul_of_nonneg_left (hlow z hzr) (by positivity : (0 : ℝ) ≤ 2 / r)
    refine le_trans (le_of_eq ?_) h1
    field_simp
  refine ⟨hne, hw x (mem_closedBall_self hr2.le), ?_⟩
  have hr4 : 0 < r / 4 := by positivity
  have hdd : Differentiable ℂ (deriv F) := by
    rw [← differentiableOn_univ]
    exact hd.differentiableOn.deriv isOpen_univ
  have hcl : DiffContOnCl ℂ (fun z => deriv F z / F z) (ball x (r / 4)) := by
    refine DifferentiableOn.diffContOnCl ?_
    rw [closure_ball x hr4.ne']
    exact hdd.differentiableOn.div hd.differentiableOn
      fun z hz => hne z (closedBall_subset_closedBall (by linarith) hz)
  have key := Complex.norm_deriv_le_of_forall_mem_sphere_norm_le hr4 hcl
    (C := 2 / r) (fun z hz => hw z (by
      rw [mem_sphere] at hz
      rw [mem_closedBall]
      linarith))
  refine key.trans (le_of_eq ?_)
  field_simp
  ring

/-- Logarithmic derivative of the partition function of the cube of side `s`. -/
def wz (s : ℕ) (z : ℂ) : ℂ := deriv (Zcube s) z / Zcube s z

lemma real_data {s : ℕ} (hs : 0 < s) (x : ℝ) :
    (wz s x).im = 0 ∧ ‖wz s x‖ ≤ 96 * (s : ℝ) ^ 4 ∧
      HasDerivAt (fun t : ℝ => Real.log (Z t s s s s)) (wz s x).re x ∧
      HasDerivAt (fun t : ℝ => (wz s t).re) (deriv (wz s) x).re x ∧
      ‖deriv (wz s) x‖ ≤ 18432 * ((s : ℝ) ^ 4) ^ 2 := by
  have hpos : ∀ t : ℝ, 0 < Z t s s s s := fun t => (Real.exp_pos _).trans_le (Z_lower s s s s t)
  have hreal : ∀ t : ℝ, Zcube s (t : ℂ) = ((Z t s s s s : ℝ) : ℂ) := fun t => Zc_ofReal s s s s t
  have hd : Differentiable ℂ (Zcube s) := differentiable_Zc s s s s
  have hV : (0 : ℝ) < (s : ℝ) ^ 4 := by
    have : (0 : ℝ) < s := by exact_mod_cast hs
    positivity
  set r : ℝ := 1 / (48 * (s : ℝ) ^ 4) with hr
  have hr0 : 0 < r := by positivity
  have hnorm : ‖Zcube s (x : ℂ)‖ = Z x s s s s := by
    rw [hreal, Complex.norm_real, Real.norm_of_nonneg (hpos x).le]
  have hnear : ∀ z ∈ closedBall (x : ℂ) r, ‖Zcube s z - Zcube s x‖ ≤ Z x s s s s / 2 := by
    intro z hz
    rw [mem_closedBall, dist_eq_norm] at hz
    have h1 : ‖z - (x : ℂ)‖ * (48 * (s : ℝ) ^ 4) ≤ 1 := by
      have := mul_le_mul_of_nonneg_right hz (by positivity : (0 : ℝ) ≤ 48 * (s : ℝ) ^ 4)
      refine this.trans (le_of_eq ?_)
      rw [hr]
      field_simp
    have h2 := Zc_near s x (z - x) h1
    rwa [add_sub_cancel] at h2
  obtain ⟨hne, hw, hw'⟩ := cauchy_logDeriv hd hr0 (hpos x) hnorm hnear
  have hfd := (hd (x : ℂ)).hasDerivAt
  have him : (deriv (Zcube s) (x : ℂ)).im = 0 := by
    have h1 := Complex.imCLM.hasFDerivAt.comp_hasDerivAt x hfd.comp_ofReal
    have e : (Complex.imCLM ∘ fun t : ℝ => Zcube s (t : ℂ)) = fun _ => (0 : ℝ) := by
      funext t
      simp [hreal t]
    rw [e] at h1
    exact h1.unique (hasDerivAt_const x (0 : ℝ))
  have hwim : (wz s x).im = 0 := by
    unfold wz
    rw [hreal x, Complex.div_ofReal_im, him, zero_div]
  refine ⟨hwim, ?_, ?_, ?_, ?_⟩
  · refine hw.trans (le_of_eq ?_)
    rw [hr]
    field_simp
    ring
  · have h1 := hfd.real_of_complex
    have e : (fun t : ℝ => (Zcube s (t : ℂ)).re) = fun t => Z t s s s s := by
      funext t
      rw [hreal t, Complex.ofReal_re]
    rw [e] at h1
    have h2 := h1.log (hpos x).ne'
    have e2 : (wz s x).re = (deriv (Zcube s) (x : ℂ)).re / Z x s s s s := by
      unfold wz
      rw [hreal x, Complex.div_ofReal_re]
    rw [e2]
    exact h2
  · have hdd : Differentiable ℂ (deriv (Zcube s)) := by
      rw [← differentiableOn_univ]
      exact hd.differentiableOn.deriv isOpen_univ
    have h1 : DifferentiableAt ℂ (wz s) (x : ℂ) :=
      (hdd x).div (hd x) (hne _ (mem_closedBall_self hr0.le))
    exact h1.hasDerivAt.real_of_complex
  · refine hw'.trans (le_of_eq ?_)
    rw [hr]
    field_simp
    ring

lemma landau {D D1 D2 : ℝ → ℝ} {M ε x : ℝ} (h1 : ∀ t, HasDerivAt D (D1 t) t)
    (h2 : ∀ t, HasDerivAt D1 (D2 t) t) (hM : ∀ t, |D2 t| ≤ M) (h0 : ∀ t, 0 ≤ D t)
    (hε : 0 < ε) (hx : D x ≤ ε) : |D1 x| ≤ Real.sqrt ε * (1 + M) := by
  set t : ℝ := Real.sqrt ε with ht
  have ht0 : 0 < t := Real.sqrt_pos.mpr hε
  have htt : t * t = ε := Real.mul_self_sqrt hε.le
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM x)
  have key : ∀ u : ℝ, |u| = t → 0 ≤ ε + D1 x * u + M * ε := by
    intro u hu
    have hIcc : ∀ y ∈ Icc (x - t) (x + t), ‖D1 y - D1 x‖ ≤ M * t := by
      intro y hy
      have h3 := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le (s := univ) (f := D1)
        (f' := D2) (C := M) (fun z _ => (h2 z).hasDerivWithinAt)
        (fun z _ => by rw [Real.norm_eq_abs]; exact hM z) convex_univ (mem_univ x) (mem_univ y)
      refine h3.trans (mul_le_mul_of_nonneg_left ?_ hM0)
      rw [Real.norm_eq_abs, abs_le]
      constructor <;> linarith [hy.1, hy.2]
    have hmem : x + u ∈ Icc (x - t) (x + t) := by
      have := abs_le.mp hu.le
      constructor <;> linarith [this.1, this.2]
    have hmemx : x ∈ Icc (x - t) (x + t) := by constructor <;> linarith
    have hder : ∀ y ∈ Icc (x - t) (x + t),
        HasDerivWithinAt (fun z => D z - D1 x * z) (D1 y - D1 x) (Icc (x - t) (x + t)) y := by
      intro y _
      have := (h1 y).sub ((hasDerivAt_id y).const_mul (D1 x))
      rw [mul_one] at this
      exact this.hasDerivWithinAt
    have h4 := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le hder hIcc (convex_Icc _ _)
      hmemx hmem
    have e : x + u - x = u := by ring
    rw [e, Real.norm_eq_abs, Real.norm_eq_abs, hu] at h4
    have h5 := (le_abs_self _).trans h4
    have h6 := h0 (x + u)
    nlinarith
  have k1 := key t (abs_of_pos ht0)
  have k2 := key (-t) (by rw [abs_neg, abs_of_pos ht0])
  have e : ε + M * ε = t * (t * (1 + M)) := by rw [← htt]; ring
  rw [abs_le]
  constructor
  · have : t * (-(D1 x)) ≤ t * (t * (1 + M)) := by nlinarith
    have := le_of_mul_le_mul_left this ht0
    linarith
  · have : t * D1 x ≤ t * (t * (1 + M)) := by nlinarith
    exact le_of_mul_le_mul_left this ht0

/-- Integration of a derivative which is small away from finitely many short intervals. -/
lemma integrate_around {D D1 : ℝ → ℝ} {a b G Dm τ : ℝ} {S : Finset ℂ} (hab : a ≤ b)
    (hτ : 0 ≤ τ) (hG : 0 ≤ G) (hDm : 0 ≤ Dm) (h1 : ∀ t, HasDerivAt D (D1 t) t)
    (hc : Continuous D1) (hbound : ∀ t, |D1 t| ≤ Dm)
    (hgood : ∀ t ∈ Icc a b, (∀ z ∈ S, τ ≤ |t - z.re|) → |D1 t| ≤ G) :
    D b ≤ D a + (b - a) * G + S.card * (Dm * (2 * τ)) := by
  set ind : ℂ → ℝ → ℝ := fun z => (Icc (z.re - τ) (z.re + τ)).indicator 1 with hind
  have hii : ∀ z : ℂ, Integrable (ind z) := fun z => by
    rw [hind]
    exact (integrable_indicator_iff measurableSet_Icc).mpr
      (integrableOn_const (by simp [Real.volume_Icc]))
  have hnn : ∀ z t, 0 ≤ ind z t := fun z t => indicator_nonneg (fun _ _ => zero_le_one) t
  have hpt : ∀ t ∈ Icc a b, D1 t ≤ G + Dm * ∑ z ∈ S, ind z t := by
    intro t ht
    have hs : 0 ≤ ∑ z ∈ S, ind z t := Finset.sum_nonneg fun z _ => hnn z t
    by_cases h : ∀ z ∈ S, τ ≤ |t - z.re|
    · have h2 := (le_abs_self _).trans (hgood t ht h)
      have := mul_nonneg hDm hs
      linarith
    · push Not at h
      obtain ⟨z, hz, hlt⟩ := h
      have hmem : t ∈ Icc (z.re - τ) (z.re + τ) := by
        rw [abs_lt] at hlt
        constructor <;> linarith [hlt.1, hlt.2]
      have h2 : 1 ≤ ∑ z ∈ S, ind z t := by
        refine le_trans (le_of_eq ?_) (Finset.single_le_sum (fun w _ => hnn w t) hz)
        simp [hind, indicator_of_mem hmem]
      have h3 := mul_le_mul_of_nonneg_left h2 hDm
      have h4 := (le_abs_self _).trans (hbound t)
      linarith
  have hsum : Integrable fun t => ∑ z ∈ S, ind z t := integrable_finsetSum S fun z _ => hii z
  have hftc : ∫ t in a..b, D1 t = D b - D a :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => h1 t) (hc.intervalIntegrable _ _)
  have hi2 : IntervalIntegrable (fun t => G + Dm * ∑ z ∈ S, ind z t) volume a b :=
    intervalIntegrable_const.add (hsum.intervalIntegrable.const_mul Dm)
  have hmono := intervalIntegral.integral_mono_on hab (hc.intervalIntegrable a b) hi2 hpt
  rw [hftc, intervalIntegral.integral_add intervalIntegrable_const
    (hsum.intervalIntegrable.const_mul Dm), intervalIntegral.integral_const,
    intervalIntegral.integral_const_mul, smul_eq_mul] at hmono
  have hle : ∫ t in a..b, (∑ z ∈ S, ind z t) ≤ S.card * (2 * τ) := by
    rw [intervalIntegral.integral_finsetSum (fun z _ => (hii z).intervalIntegrable)]
    have : ∀ z ∈ S, ∫ t in a..b, ind z t ≤ 2 * τ := by
      intro z _
      rw [intervalIntegral.integral_of_le hab]
      refine (setIntegral_le_integral (hii z) (Filter.Eventually.of_forall (hnn z))).trans ?_
      rw [hind]
      simp only
      rw [integral_indicator_one measurableSet_Icc, Real.volume_real_Icc_of_le (by linarith)]
      linarith
    refine (Finset.sum_le_sum this).trans (le_of_eq ?_)
    rw [Finset.sum_const, nsmul_eq_mul]
  have h5 := mul_le_mul_of_nonneg_left hle hDm
  have e : Dm * (S.card * (2 * τ)) = S.card * (Dm * (2 * τ)) := by ring
  rw [e] at h5
  linarith

end YM.Zeros
