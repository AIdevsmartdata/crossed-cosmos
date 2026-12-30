import ZF_Calculus

open MeasureTheory
namespace YM.MK

private lemma neg_log_second_mul {f g h : ℝ → ℝ}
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

theorem logInt_bound (μ : Measure G) [IsProbabilityMeasure μ]
    {F F1 F2 : ℝ → G → ℝ}
    (c0 : Continuous (Function.uncurry F)) (c1 : Continuous (Function.uncurry F1))
    (c2 : Continuous (Function.uncurry F2))
    (d0 : ∀ t v, HasDerivAt (fun s => F s v) (F1 t v) t)
    (d1 : ∀ t v, HasDerivAt (fun s => F1 s v) (F2 t v) t)
    (hp : ∀ t v, 0 < F t v) :
    -deriv (deriv (fun t => Real.log (∫ v, F t v ∂μ))) 0 ≤
      (∫ v, (-deriv (deriv (fun s => Real.log (F s v))) 0) * F 0 v ∂μ) /
        (∫ v, F 0 v ∂μ) := by
  have cf : ∀ t, Continuous (F t) := fun t => c0.comp (Continuous.prodMk_right t)
  have cg : Continuous (F1 0) := c1.comp (Continuous.prodMk_right 0)
  have ch : Continuous (F2 0) := c2.comp (Continuous.prodMk_right 0)
  have pos : ∀ t, 0 < ∫ v, F t v ∂μ := by
    intro t
    apply (integral_pos_iff_support_of_nonneg (fun v => (hp t v).le)
      (integrable_of_cont μ (cf t))).2
    rw [show Function.support (F t) = Set.univ from
      Set.eq_univ_of_forall (fun v => (hp t v).ne'), measure_univ]
    exact zero_lt_one
  have hleft := neg_log_second_mul
    (f := fun t => ∫ v, F t v ∂μ) (g := fun t => ∫ v, F1 t v ∂μ)
    (h := fun t => ∫ v, F2 t v ∂μ)
    (hasDerivAt_integral_compact μ c0 c1 d0) (hasDerivAt_integral_compact μ c1 c2 d1) pos
  have hright : ∀ v, -deriv (deriv (fun s => Real.log (F s v))) 0 * F 0 v =
      (F1 0 v)^2 / F 0 v - F2 0 v := by
    intro v
    exact neg_log_second_mul (f := fun t => F t v) (g := fun t => F1 t v)
      (h := fun t => F2 t v) (fun t => d0 t v) (fun t => d1 t v) (fun t => hp t v)
  rw [le_div_iff₀ (pos 0), hleft, integral_congr_ae (Filter.Eventually.of_forall hright)]
  let a := (∫ v, F1 0 v ∂μ) / (∫ v, F 0 v ∂μ)
  have if1 := integrable_of_cont μ (cg.const_mul (2 * a))
  have if0 := integrable_of_cont μ ((cf 0).const_mul (a^2))
  have if10 : Integrable (fun v => 2 * a * F1 0 v - a^2 * F 0 v) μ := if1.sub if0
  have if2 := integrable_of_cont μ ch
  have ir : Integrable (fun v => (F1 0 v)^2 / F 0 v - F2 0 v) μ :=
    integrable_of_cont μ (((cg.pow 2).div (cf 0) (fun v => (hp 0 v).ne')).sub ch)
  have hpt : ∀ v, 2 * a * F1 0 v - a^2 * F 0 v - F2 0 v ≤
      (F1 0 v)^2 / F 0 v - F2 0 v := by
    intro v
    apply sub_le_sub_right
    rw [le_div_iff₀ (hp 0 v)]
    nlinarith [sq_nonneg (F1 0 v - a * F 0 v)]
  have he : (∫ v, 2 * a * F1 0 v - a^2 * F 0 v - F2 0 v ∂μ) =
      (∫ v, F1 0 v ∂μ)^2 / (∫ v, F 0 v ∂μ) - ∫ v, F2 0 v ∂μ := by
    rw [integral_sub if10 if2, integral_sub if1 if0,
      integral_const_mul, integral_const_mul]
    dsimp [a]
    have := (pos 0).ne'
    field_simp
    ring
  exact he.symm.trans_le (integral_mono (if10.sub if2) ir hpt)

#print axioms logInt_bound
end YM.MK
