import Mathlib
open Complex Metric Set
namespace YM.Zeros

lemma norm_cosh_le_cosh_re (w : ℂ) : ‖Complex.cosh w‖ ≤ Real.cosh w.re := by
  rw [Complex.cosh, Real.cosh_eq]
  rw [norm_div]
  have h2 : ‖(2 : ℂ)‖ = 2 := by norm_num
  rw [h2]
  gcongr
  refine (norm_add_le _ _).trans ?_
  rw [Complex.norm_exp, Complex.norm_exp, Complex.neg_re]

lemma exists_kappa : ∃ κ : ℝ, 0 < κ ∧ Real.cosh κ < 4 ∧ Real.cosh (κ * (2/3)) = 2 := by
  set t : ℝ := Real.log (2 + Real.sqrt 3) with ht
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h30 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hx : (0:ℝ) < 2 + Real.sqrt 3 := by linarith
  have htpos : 0 < t := Real.log_pos (by linarith)
  have hinv : (2 + Real.sqrt 3)⁻¹ = 2 - Real.sqrt 3 := by
    apply inv_eq_of_mul_eq_one_right
    nlinarith
  have hcosh : Real.cosh t = 2 := by
    rw [ht, Real.cosh_log hx, hinv]; ring
  refine ⟨3 * (t/2), by linarith, ?_, ?_⟩
  · have h2 : Real.cosh (2 * (t/2)) = 2 := by
      rw [show 2 * (t/2) = t by ring]; exact hcosh
    rw [Real.cosh_two_mul, Real.sinh_sq] at h2
    have hc : 0 < Real.cosh (t/2) := Real.cosh_pos _
    have hc2 : Real.cosh (t/2) ^ 2 = 3/2 := by linarith
    have hlt : Real.cosh (t/2) < 4/3 := by nlinarith
    rw [Real.cosh_three_mul]
    have : 4 * Real.cosh (t / 2) ^ 3 = 6 * Real.cosh (t/2) := by
      rw [pow_succ, hc2]; ring
    rw [this]; linarith
  · rw [show 3 * (t/2) * (2/3) = t by ring]; exact hcosh

/-- Two constants from a real segment to a point on its right. -/
theorem segment_to_point {F : ℂ → ℂ} {b h ε M : ℝ} (hh : 0 < h) (hε : 0 < ε) (hM : 0 < M)
    (hd : DifferentiableOn ℂ F (ball (b : ℂ) (7 * h)))
    (hb : ∀ z ∈ ball (b : ℂ) (7 * h), ‖F z‖ ≤ M)
    (hs : ∀ x : ℝ, x ∈ Icc (b - 3 * h) (b - h) → ‖F (x : ℂ)‖ ≤ ε) :
    ‖F (b : ℂ)‖ ≤ ε ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ) := by
  obtain ⟨κ, hκ, hκ4, hκ2⟩ := exists_kappa
  set φ : ℂ → ℂ := fun w => ((b - 2 * h : ℝ) : ℂ) + (h : ℂ) * Complex.cosh ((κ : ℂ) * w) with hφ
  have hφd : Differentiable ℂ φ := by
    rw [hφ]; fun_prop
  have hmaps : ∀ w ∈ Complex.HadamardThreeLines.verticalClosedStrip 0 1,
      φ w ∈ ball (b : ℂ) (7 * h) := by
    intro w hw
    have hw' : w.re ∈ Icc (0:ℝ) 1 := hw
    rw [mem_ball, dist_eq_norm]
    have e : φ w - (b:ℂ) = (h:ℂ) * Complex.cosh ((κ : ℂ) * w) - ((2 * h : ℝ) : ℂ) := by
      simp only [hφ]; push_cast; ring
    rw [e]
    have hc : ‖Complex.cosh ((κ : ℂ) * w)‖ ≤ 4 := by
      refine (norm_cosh_le_cosh_re _).trans ?_
      refine le_trans ?_ hκ4.le
      rw [Real.cosh_le_cosh, Complex.re_ofReal_mul, abs_of_pos hκ,
        abs_of_nonneg (mul_nonneg hκ.le hw'.1)]
      nlinarith [hw'.2]
    refine lt_of_le_of_lt (norm_sub_le _ _) ?_
    rw [norm_mul, Complex.norm_of_nonneg hh.le, Complex.norm_of_nonneg (by linarith : (0:ℝ) ≤ 2 * h)]
    nlinarith
  have hcl : closure (Complex.HadamardThreeLines.verticalStrip 0 1)
      ⊆ Complex.HadamardThreeLines.verticalClosedStrip 0 1 := by
    apply closure_minimal
    · exact Set.preimage_mono Ioo_subset_Icc_self
    · exact isClosed_Icc.preimage Complex.continuous_re
  have hdc : DifferentiableOn ℂ (F ∘ φ) (Complex.HadamardThreeLines.verticalClosedStrip 0 1) :=
    hd.comp hφd.differentiableOn hmaps
  have hA : DiffContOnCl ℂ (F ∘ φ) (Complex.HadamardThreeLines.verticalStrip 0 1) :=
    (hdc.mono hcl).diffContOnCl
  have hB : BddAbove ((norm ∘ (F ∘ φ)) '' Complex.HadamardThreeLines.verticalClosedStrip 0 1) := by
    refine ⟨M, ?_⟩
    rintro _ ⟨w, hw, rfl⟩
    exact hb _ (hmaps w hw)
  have hz : ((2/3 : ℝ) : ℂ) ∈ Complex.HadamardThreeLines.verticalClosedStrip 0 1 := by
    show ((2/3 : ℝ) : ℂ).re ∈ Icc (0:ℝ) 1
    rw [Complex.ofReal_re]; constructor <;> norm_num
  have h0 : ∀ z ∈ re ⁻¹' {(0:ℝ)}, ‖(F ∘ φ) z‖ ≤ ε := by
    intro z hz
    have hz0 : z.re = 0 := hz
    have hzI : z = (z.im : ℂ) * I := by
      apply Complex.ext <;> simp [hz0]
    have e : φ z = ((b - 2 * h + h * Real.cos (κ * z.im) : ℝ) : ℂ) := by
      have : Complex.cosh ((κ : ℂ) * z) = ((Real.cos (κ * z.im) : ℝ) : ℂ) := by
        conv_lhs => rw [hzI]
        rw [← mul_assoc, Complex.cosh_mul_I, ← Complex.ofReal_mul, ← Complex.ofReal_cos]
      simp only [hφ, this]; push_cast; ring
    show ‖F (φ z)‖ ≤ ε
    rw [e]
    apply hs
    constructor
    · nlinarith [Real.neg_one_le_cos (κ * z.im)]
    · nlinarith [Real.cos_le_one (κ * z.im)]
  have h1 : ∀ z ∈ re ⁻¹' {(1:ℝ)}, ‖(F ∘ φ) z‖ ≤ M := by
    intro z hz
    have hz1 : z.re = 1 := hz
    apply hb
    apply hmaps
    show z.re ∈ Icc (0:ℝ) 1
    rw [hz1]; constructor <;> norm_num
  have key := Complex.HadamardThreeLines.norm_le_interp_of_mem_verticalClosedStrip₀₁'
    (F ∘ φ) hz hA hB h0 h1
  have e : φ ((2/3 : ℝ) : ℂ) = (b : ℂ) := by
    have : Complex.cosh ((κ : ℂ) * ((2/3 : ℝ) : ℂ)) = 2 := by
      rw [← Complex.ofReal_mul, ← Complex.ofReal_cosh, hκ2]; norm_num
    simp only [hφ, this]; push_cast; ring
  rw [Function.comp_apply, e, Complex.ofReal_re] at key
  rw [show (1:ℝ) - 2/3 = 1/3 by norm_num] at key
  exact key

end YM.Zeros
