import Mathlib
open Complex Metric Set
namespace YM.Zeros

/-- Logarithm of a zero-free function on a disc centred at a real point, real on the real axis. -/
theorem exists_log_ball {F : ℂ → ℂ} {b R A : ℝ} (hR : 0 < R) (hA : 0 < A)
    (hd : DifferentiableOn ℂ F (ball (b : ℂ) R)) (h0 : ∀ z ∈ ball (b : ℂ) R, F z ≠ 0)
    (hre : ∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) R → ∃ y : ℝ, 0 < y ∧ F (x : ℂ) = (y : ℂ))
    (hub : ∀ z ∈ ball (b : ℂ) R, ‖F z‖ ≤ Real.exp A) (hlb : Real.exp (-A) ≤ ‖F (b : ℂ)‖) :
    ∃ g : ℂ → ℂ, DifferentiableOn ℂ g (ball (b : ℂ) R) ∧
      (∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) R → g (x : ℂ) = ((Real.log ‖F (x : ℂ)‖ : ℝ) : ℂ)) ∧
      ∀ z ∈ ball (b : ℂ) (3 * R / 4), ‖g z‖ ≤ 20 * A := by
  have hbmem : (b : ℂ) ∈ ball (b : ℂ) R := mem_ball_self hR
  have hq : DifferentiableOn ℂ (fun z => deriv F z / F z) (ball (b : ℂ) R) :=
    (hd.deriv isOpen_ball).div hd h0
  obtain ⟨G, hG⟩ := hq.isExactOn_ball
  have hFd : ∀ z ∈ ball (b : ℂ) R, HasDerivAt F (deriv F z) z := fun z hz =>
    (hd.differentiableAt (isOpen_ball.mem_nhds hz)).hasDerivAt
  set k : ℂ → ℂ := fun z => F z * Complex.exp (-G z) with hk
  have hkd : ∀ z ∈ ball (b : ℂ) R, HasDerivAt k 0 z := by
    intro z hz
    have := (hFd z hz).mul (hG z hz).neg.cexp
    refine this.congr_deriv ?_
    have := h0 z hz
    simp only [Pi.neg_apply]
    field_simp
    ring
  have hkc : ∀ z ∈ ball (b : ℂ) R, k z = k (b : ℂ) := by
    intro z hz
    refine (convex_ball (b : ℂ) R).is_const_of_fderivWithin_eq_zero (𝕜 := ℂ)
      (fun w hw => (hkd w hw).differentiableAt.differentiableWithinAt) ?_ hz hbmem
    intro w hw
    rw [fderivWithin_of_isOpen isOpen_ball hw, (hkd w hw).hasFDerivAt.fderiv]
    ext; simp
  obtain ⟨y, hy, hFb⟩ := hre b hbmem
  set g : ℂ → ℂ := fun z => G z - G (b : ℂ) + (Real.log y : ℂ) with hg
  have hgd : DifferentiableOn ℂ g (ball (b : ℂ) R) := fun z hz =>
    (((hG z hz).differentiableAt.sub_const _).add_const _).differentiableWithinAt
  have hexp : ∀ z ∈ ball (b : ℂ) R, Complex.exp (g z) = F z := by
    intro z hz
    have h := hkc z hz
    simp only [hk] at h
    have hFz : F z = F (b : ℂ) * Complex.exp (-G (b : ℂ)) * Complex.exp (G z) := by
      rw [← h, mul_assoc, ← Complex.exp_add, neg_add_cancel, Complex.exp_zero, mul_one]
    rw [hFz, hFb]
    simp only [hg]
    rw [Complex.exp_add, sub_eq_add_neg, Complex.exp_add, ← Complex.ofReal_exp,
      Real.exp_log hy]
    ring
  have hre_g : ∀ z ∈ ball (b : ℂ) R, (g z).re = Real.log ‖F z‖ := by
    intro z hz
    rw [← hexp z hz, Complex.norm_exp, Real.log_exp]
  have hgb : g (b : ℂ) = (Real.log y : ℂ) := by
    simp [hg]
  have hreal : ∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) R → (g (x : ℂ)).im = 0 := by
    intro x hx
    set I0 : Set ℝ := (fun t : ℝ => (t : ℂ)) ⁻¹' ball (b : ℂ) R with hI0
    have hconn : IsPreconnected I0 := by
      have : I0 = ball b R := by
        ext t
        simp only [hI0, Set.mem_preimage, mem_ball]
        rw [Complex.isometry_ofReal.dist_eq]
      rw [this]
      exact (convex_ball b R).isPreconnected
    have hcont : ContinuousOn (fun t : ℝ => (g (t : ℂ)).im) I0 := by
      refine Complex.continuous_im.comp_continuousOn ?_
      exact hgd.continuousOn.comp Complex.continuous_ofReal.continuousOn (fun t ht => ht)
    have htrig : ∀ t ∈ I0, Real.sin (g (t : ℂ)).im = 0 ∧ 0 < Real.cos (g (t : ℂ)).im := by
      intro t ht
      obtain ⟨y', hy', hFt⟩ := hre t ht
      have h := hexp t ht
      rw [hFt] at h
      have hr := congrArg Complex.re h
      have hi := congrArg Complex.im h
      rw [Complex.exp_re, Complex.ofReal_re] at hr
      rw [Complex.exp_im, Complex.ofReal_im] at hi
      have he := Real.exp_pos (g (t : ℂ)).re
      constructor
      · exact (mul_eq_zero.mp hi).resolve_left he.ne'
      · rw [← hr] at hy'
        exact pos_of_mul_pos_right hy' he.le
    have hbI : b ∈ I0 := hbmem
    have hxI : x ∈ I0 := hx
    have h0b : (g (b : ℂ)).im = 0 := by rw [hgb, Complex.ofReal_im]
    by_contra hne
    have hbig : Real.pi ≤ |(g (x : ℂ)).im| := by
      by_contra hlt
      push Not at hlt
      rw [abs_lt] at hlt
      exact hne ((Real.sin_eq_zero_iff_of_lt_of_lt hlt.1 hlt.2).mp (htrig x hxI).1)
    have hπ := Real.pi_pos
    rcases le_abs.mp hbig with hp | hn
    · have : Real.pi ∈ Icc (g (b : ℂ)).im (g (x : ℂ)).im := ⟨by rw [h0b]; exact hπ.le, hp⟩
      obtain ⟨t, ht, htv⟩ := hconn.intermediate_value hbI hxI hcont this
      have := (htrig t ht).2
      simp only at htv
      rw [htv, Real.cos_pi] at this
      linarith
    · have : -Real.pi ∈ Icc (g (x : ℂ)).im (g (b : ℂ)).im :=
        ⟨by linarith, by rw [h0b]; linarith⟩
      obtain ⟨t, ht, htv⟩ := hconn.intermediate_value hxI hbI hcont this
      have := (htrig t ht).2
      simp only at htv
      rw [htv, Real.cos_neg, Real.cos_pi] at this
      linarith
  refine ⟨g, hgd, ?_, ?_⟩
  · intro x hx
    apply Complex.ext
    · rw [Complex.ofReal_re]; exact hre_g _ hx
    · rw [Complex.ofReal_im]; exact hreal x hx
  · intro z hz
    have hlog : ∀ w ∈ ball (b : ℂ) R, (g w).re ≤ A := by
      intro w hw
      rw [hre_g w hw]
      exact (Real.log_le_iff_le_exp (norm_pos_iff.mpr (h0 w hw))).mpr (hub w hw)
    have hgbn : ‖g (b : ℂ)‖ ≤ A := by
      rw [hgb, Complex.norm_real, Real.norm_eq_abs, abs_le]
      have hny : ‖F (b : ℂ)‖ = y := by rw [hFb, Complex.norm_of_nonneg hy.le]
      constructor
      · rw [hny] at hlb
        exact (Real.le_log_iff_exp_le hy).mpr hlb
      · have := hlog _ hbmem
        rwa [hgb, Complex.ofReal_re] at this
    set f : ℂ → ℂ := fun w => g ((b : ℂ) + w) with hf
    have hmap : ∀ w ∈ ball (0 : ℂ) R, (b : ℂ) + w ∈ ball (b : ℂ) R := by
      intro w hw
      rw [mem_ball, dist_eq_norm, add_sub_cancel_left]
      rwa [mem_ball_zero_iff] at hw
    have hfd : DifferentiableOn ℂ f (ball 0 R) :=
      hgd.comp (differentiableOn_id.const_add _) hmap
    have hzn : ‖z - (b : ℂ)‖ < 3 * R / 4 := by rwa [mem_ball, dist_eq_norm] at hz
    have hw : z - (b : ℂ) ∈ ball (0 : ℂ) R := by
      rw [mem_ball_zero_iff]; linarith
    have key := Complex.borelCaratheodory (f := f) hA hfd (fun w hw => hlog _ (hmap w hw)) hR hw
    have e1 : f (z - (b : ℂ)) = g z := by simp [hf]
    have e2 : f 0 = g (b : ℂ) := by simp [hf]
    rw [e1, e2] at key
    refine key.trans ?_
    set r := ‖z - (b : ℂ)‖ with hr
    have hr0 : 0 ≤ r := norm_nonneg _
    have hden : 0 < R - r := by linarith
    have h1 : 2 * A * r / (R - r) ≤ 6 * A := by
      rw [div_le_iff₀ hden]; nlinarith
    have h2 : ‖g (b : ℂ)‖ * (R + r) / (R - r) ≤ 7 * A := by
      rw [div_le_iff₀ hden]
      have : ‖g (b : ℂ)‖ * (R + r) ≤ A * (R + r) :=
        mul_le_mul_of_nonneg_right hgbn (by linarith)
      nlinarith
    linarith

end YM.Zeros
