import ZF_Calculus

/-! K1: second logarithmic derivative of `∫ g·exp(S τ)` on a compact probability space. -/

open MeasureTheory
namespace YM.MK

lemma integral_pos_cont {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω]
    [OpensMeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ] {f : Ω → ℝ}
    (hf : Continuous f) (hp : ∀ x, 0 < f x) : 0 < ∫ x, f x ∂μ := by
  apply (integral_pos_iff_support_of_nonneg (fun v => (hp v).le) (integrable_of_cont μ hf)).2
  rw [show Function.support f = Set.univ from
    Set.eq_univ_of_forall (fun v => (hp v).ne'), measure_univ]
  exact zero_lt_one

lemma neg_log_second {f g h : ℝ → ℝ}
    (d0 : ∀ t, HasDerivAt f (g t) t) (d1 : ∀ t, HasDerivAt g (h t) t)
    (hp : ∀ t, 0 < f t) :
    -deriv (deriv (fun t => Real.log (f t))) 0 * f 0 = (g 0)^2 / f 0 - h 0 := by
  have he : deriv (fun t => Real.log (f t)) = g / f := by
    funext t
    exact ((d0 t).log (hp t).ne').deriv
  rw [he, ((d1 0).div (d0 0) (hp 0).ne').deriv]
  have := (hp 0).ne'
  field_simp
  ring

/-- `-(log ∫ g e^{S τ})'' ≤ E[-S'']`: the variance is dropped. -/
theorem logExp_bound {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω]
    [OpensMeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {g : Ω → ℝ} {S S1 S2 : ℝ → Ω → ℝ} (hg : Continuous g) (hg0 : ∀ x, 0 < g x)
    (c0 : Continuous (Function.uncurry S)) (c1 : Continuous (Function.uncurry S1))
    (c2 : Continuous (Function.uncurry S2))
    (d0 : ∀ t x, HasDerivAt (fun s => S s x) (S1 t x) t)
    (d1 : ∀ t x, HasDerivAt (fun s => S1 s x) (S2 t x) t) :
    -deriv (deriv (fun t => Real.log (∫ x, g x * Real.exp (S t x) ∂μ))) 0 ≤
      (∫ x, (-S2 0 x) * (g x * Real.exp (S 0 x)) ∂μ) /
        (∫ x, g x * Real.exp (S 0 x) ∂μ) := by
  set F : ℝ → Ω → ℝ := fun t x => g x * Real.exp (S t x) with hF
  set F1 : ℝ → Ω → ℝ := fun t x => F t x * S1 t x with hF1
  set F2 : ℝ → Ω → ℝ := fun t x => F t x * (S1 t x ^ 2 + S2 t x) with hF2
  have C0 : Continuous (Function.uncurry F) := (hg.comp continuous_snd).mul (Real.continuous_exp.comp c0)
  have C1 : Continuous (Function.uncurry F1) := C0.mul c1
  have C2 : Continuous (Function.uncurry F2) := C0.mul ((c1.pow 2).add c2)
  have D0 : ∀ t x, HasDerivAt (fun s => F s x) (F1 t x) t := by
    intro t x
    refine (((d0 t x).exp).const_mul (g x)).congr_deriv ?_
    simp only [hF1, hF]; ring
  have D1 : ∀ t x, HasDerivAt (fun s => F1 s x) (F2 t x) t := by
    intro t x
    refine ((D0 t x).mul (d1 t x)).congr_deriv ?_
    simp only [hF2, hF1]; ring
  have hp : ∀ t x, 0 < F t x := fun t x => mul_pos (hg0 x) (Real.exp_pos _)
  have cf : ∀ t, Continuous (F t) := fun t => C0.comp (Continuous.prodMk_right t)
  have cg : Continuous (F1 0) := C1.comp (Continuous.prodMk_right 0)
  have ch : Continuous (F2 0) := C2.comp (Continuous.prodMk_right 0)
  have pos : ∀ t, 0 < ∫ x, F t x ∂μ := fun t => integral_pos_cont μ (cf t) (hp t)
  have hleft := neg_log_second
    (f := fun t => ∫ x, F t x ∂μ) (g := fun t => ∫ x, F1 t x ∂μ)
    (h := fun t => ∫ x, F2 t x ∂μ)
    (hasDerivAt_integral_compact μ C0 C1 D0) (hasDerivAt_integral_compact μ C1 C2 D1) pos
  have hright : ∀ x, (-S2 0 x) * F 0 x = (F1 0 x)^2 / F 0 x - F2 0 x := by
    intro x
    have := (hp 0 x).ne'
    simp only [hF1, hF2]
    field_simp
    ring
  show -deriv (deriv (fun t => Real.log (∫ x, F t x ∂μ))) 0 ≤
    (∫ x, (-S2 0 x) * F 0 x ∂μ) / (∫ x, F 0 x ∂μ)
  rw [le_div_iff₀ (pos 0), hleft, integral_congr_ae (Filter.Eventually.of_forall hright)]
  let a := (∫ x, F1 0 x ∂μ) / (∫ x, F 0 x ∂μ)
  have if1 := integrable_of_cont μ (cg.const_mul (2 * a))
  have if0 := integrable_of_cont μ ((cf 0).const_mul (a^2))
  have if10 : Integrable (fun x => 2 * a * F1 0 x - a^2 * F 0 x) μ := if1.sub if0
  have if2 := integrable_of_cont μ ch
  have ir : Integrable (fun x => (F1 0 x)^2 / F 0 x - F2 0 x) μ :=
    integrable_of_cont μ (((cg.pow 2).div (cf 0) (fun x => (hp 0 x).ne')).sub ch)
  have hpt : ∀ x, 2 * a * F1 0 x - a^2 * F 0 x - F2 0 x ≤
      (F1 0 x)^2 / F 0 x - F2 0 x := by
    intro x
    apply sub_le_sub_right
    rw [le_div_iff₀ (hp 0 x)]
    nlinarith [sq_nonneg (F1 0 x - a * F 0 x)]
  have he : (∫ x, 2 * a * F1 0 x - a^2 * F 0 x - F2 0 x ∂μ) =
      (∫ x, F1 0 x ∂μ)^2 / (∫ x, F 0 x ∂μ) - ∫ x, F2 0 x ∂μ := by
    rw [integral_sub if10 if2, integral_sub if1 if0,
      integral_const_mul, integral_const_mul]
    dsimp [a]
    have := (pos 0).ne'
    field_simp
    ring
  exact he.symm.trans_le (integral_mono (if10.sub if2) ir hpt)

#print axioms logExp_bound
end YM.MK
