import NuitDisqueBornes

/-!
For a short step crossing the horizontal axis, the sign of the ray
agrees with the choice of chart. Near zero the cutoff vanishes.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
set_option maxHeartbeats 650000

variable {f : ℝ → ℝ} {a K η δ : ℝ} {x y w : Space}

lemma near_re (h : dist y x < δ) : |y.2.re - x.2.re| < δ := by
  have he : ‖y.2 - x.2‖ < δ := by
    rw [Prod.dist_eq] at h
    simpa [dist_eq_norm] using (max_lt_iff.mp h).2
  exact (Complex.abs_re_le_norm (y.2-x.2)).trans_lt he

lemma near_im (h : dist y x < δ) : |y.2.im - x.2.im| < δ := by
  have he : ‖y.2 - x.2‖ < δ := by
    rw [Prod.dist_eq] at h
    simpa [dist_eq_norm] using (max_lt_iff.mp h).2
  exact (Complex.abs_im_le_norm (y.2-x.2)).trans_lt he

lemma Scale.inner (h : Scale f a K η δ) (hx : x ∈ region a none)
    (hy : dist y x < δ) : f ‖y.2‖ = 0 := by
  have he : ‖y.2 - x.2‖ < δ := by
    rw [Prod.dist_eq] at hy
    simpa [dist_eq_norm] using (max_lt_iff.mp hy).2
  have h₀ : ‖x.2‖ ≤ a := hx.2
  apply h.plateau.zero
  linarith only [norm_sub_norm_le y.2 x.2,h₀,he,h.width,h.positive]

lemma Scale.branch (h : Scale f a K η δ) {b : Bool} (hx : x ∈ region a (some b))
    (hy : dist y x < δ) (hw : dist w x < δ)
    (h₁ : y.2.im < 0) (h₂ : 0 < w.2.im) : y.2.re < 0 ↔ b = true := by
  have hu : -δ < x.2.im ∧ x.2.im < δ := by
    have hi := abs_lt.mp (near_im hy)
    have hj := abs_lt.mp (near_im hw)
    constructor <;> linarith
  have hr := abs_lt.mp (near_re hy)
  have he : a ≤ ‖x.2‖ := by cases b <;> exact hx.2.1
  have hv : δ < |x.2.re| := by
    by_contra! h'
    have hsq : x.2.re^2 + x.2.im^2 = ‖x.2‖^2 := by
      rw [← Complex.normSq_eq_norm_sq]; simp [Complex.normSq_apply,pow_two]
    have hl := (sq_le_sq.mpr (h'.trans (le_abs_self δ)))
    have hh := (sq_le_sq.mpr ((abs_lt.mpr hu).le.trans (le_abs_self δ)))
    have hc : (8*δ)^2 ≤ ‖x.2‖^2 :=
      (sq_le_sq₀ (by have := h.positive; positivity) (norm_nonneg _)).mpr (h.width.trans he)
    nlinarith only [hsq,hl,hh,hc,h.positive]
  cases b
  · have hs : 0 ≤ x.2.re := hx.2.2
    rw [abs_of_nonneg hs] at hv
    simp
    linarith
  · have hs : x.2.re ≤ 0 := hx.2.2
    rw [abs_of_nonpos hs] at hv
    simp
    linarith

#print axioms Scale.branch
end Disk.Quat
