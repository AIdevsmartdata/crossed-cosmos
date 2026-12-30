import ZF3_Base

open MeasureTheory
namespace YM.MK

variable (μ : Measure G) [IsProbabilityMeasure μ]

/-- On a right orbit the two factors rotate in opposite directions, and their
logarithmic curvatures add. -/
theorem weight2_stiff {f : Q → ℝ} (hf : Adm f) {K : ℝ} (h : Stiff f K)
    {U : Q} (hU : ‖U‖ = 1) : Stiff (weight2 μ f U) (2 * K) := by
  intro V X hV hX
  let W := star V * U
  have hW : ‖W‖ = 1 := by simp only [W, norm_mul, norm_star, hV, hU, one_mul]
  have hY : UnitIm (-X) := ⟨by simp [hX.re], by simp [hX.norm]⟩
  have hn : ∀ {A Y : Q}, ‖A‖ = 1 → UnitIm Y → ∀ t, ‖A * rot Y t‖ = 1 := by
    intro A Y hA hY t
    rw [norm_mul, hA, norm_rot hY, one_mul]
  have cyc : ∀ t, f (star (V * rot X t) * U) = f (W * rot (-X) t) := by
    intro t
    have hr : star (rot X t) = rot (-X) t := by
      apply QuaternionAlgebra.ext <;> simp [rot, hX.re]
    rw [star_mul, mul_assoc, hr]
    exact f3_cyclic hf (norm_rot hY t) hW
  let L (A Y : Q) (t : ℝ) := Real.log (f (A * rot Y t))
  have hs : ∀ {A Y : Q}, ‖A‖ = 1 → UnitIm Y → ContDiff ℝ (1 + 1) (L A Y) := by
    intro A Y hA hY
    have hc : ContDiff ℝ 2 (fun t => A * rot Y t) := contDiff_const.mul (contDiff_rot Y)
    rw [one_add_one_eq_two]
    exact (hf.smooth.comp hc).log (fun t => (hf.pos _ (hn hA hY t)).ne')
  have e : (fun t => Real.log (weight2 μ f U (V * rot X t))) =
      fun t => L V X t + L W (-X) t - Real.log (conv2 μ f f U) := by
    funext t
    have p := (hf.pos _ (hn hV hX t)).ne'
    have q := (hf.pos _ (hn hW hY t)).ne'
    rw [weight2, cyc, Real.log_div (mul_ne_zero p q) (conv2_pos μ hf hf hU).ne',
      Real.log_mul p q]
  have d₁ := (hs hV hX).differentiable (by norm_num)
  have d₂ := (hs hW hY).differentiable (by norm_num)
  have dd₁ := (contDiff_succ_iff_deriv.1 (hs hV hX)).2.2.differentiable one_ne_zero
  have dd₂ := (contDiff_succ_iff_deriv.1 (hs hW hY)).2.2.differentiable one_ne_zero
  have d : deriv (fun t => L V X t + L W (-X) t - Real.log (conv2 μ f f U)) =
      deriv (L V X) + deriv (L W (-X)) := by
    funext t
    rw [deriv_sub_const]
    exact ((d₁ t).hasDerivAt.add (d₂ t).hasDerivAt).deriv
  unfold Hs
  rw [e, d, ((dd₁ 0).hasDerivAt.add (dd₂ 0).hasDerivAt).deriv, neg_add, two_mul]
  exact add_le_add (h V X hV hX) (h W (-X) hW hY)

#print axioms weight2_stiff
end YM.MK
