import UB_Ratio

/-!
Scalar end of the proper-time argument. The only remaining assumptions
compare the spin, orbital and transverse integrals. The cases a = 1, 2
retain the extra exp(-2t) from the heat-trace difference.
-/

noncomputable section
open scoped Matrix

namespace OneLoop

def CutLowerBounds : Prop :=
  ∀ a b₁ b₂ : ℕ, 1 ≤ a → 1 ≤ b₁ → 1 ≤ b₂ → ∀ t : ℝ, 0 < t →
    0 ≤ cutDiff b₁ b₂ (fun n => transverse a n) t ∧
    gLine a t 0 * ((1 - Real.exp (-2*t))/2) ≤
      cutDiff b₁ b₂ (fun n => qS a n) t - cutDiff b₁ b₂ (fun n => orbital a n) t

namespace Conclusion

theorem k_short (a : ℕ) (ha : a ≤ 2) (t : ℝ) : k a t = 0 := by
  have he : A (a-1) = 0 := by
    ext i j
    simp only [A, Matrix.add_apply, S, Matrix.transpose_apply, Matrix.zero_apply]
    split_ifs <;> first | omega | ring
  rw [k, he, zero_mul, Matrix.trace_zero]

theorem delta_short (a : ℕ) (ha : a ≤ 2) {t : ℝ} (ht : 0 ≤ t) :
    delta a t ≤ Real.exp (-2*t) := by
  have hd (x : ℝ) (hx : 0 ≤ x) : HasDerivAt (fun z => -delta a z) (loss a x) x := by
    simpa only [neg_neg] using! (delta_deriv a (kernelODE _) hx).neg
  have hp (x : ℝ) (_ : 0 ≤ x) : 0 ≤ 2 * (-delta a x) + loss a x := by
    linarith only [k_eq a x, k_short a ha x]
  have hi := LossCut.integrating_factor 2 hd hp ht
  have h0 : delta a 0 ≤ 1 := by
    rw [LossCut.delta_at_zero]
    exact_mod_cast (show a-1 ≤ 1 by omega)
  linarith only [hi, mul_le_mul_of_nonneg_right h0 (Real.exp_pos (-2*t)).le]

theorem dq_slack (a : ℕ) (ha₀ : 1 ≤ a) {t : ℝ} (ht : 0 ≤ t) :
    0 < delta a t + Real.exp (-2*t) - 3/4 * loss a t * (1-Real.exp (-2*t)) := by
  rcases le_or_gt 3 a with ha | ha
  · linarith only [dq_ratio a ha ht, Real.exp_pos (-2*t)]
  · have hs : a ≤ 2 := by omega
    linarith only [k_eq a t, k_short a hs t, delta_short a hs ht, Real.exp_pos (-2*t),
      mul_nonneg (loss_nonneg a ha₀ ht) (Real.exp_pos (-2*t)).le]

theorem cosine_identity (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 ≤ t) :
    cutDiff b c (fun n => qT a n) t + cutDiff b c (fun n => qN a n) t =
      cutDiff b c delta t * (1 + 2 * delta a t + loss a t / 4) +
      (1 + delta a t) * cutDiff b c loss t / 4 - delta a t - loss a t / 4 := by
  simp only [cutDiff, qT, qN, nu_eq_one_add_delta a ha ht, nu_eq_one_add_delta b hb ht,
    nu_eq_one_add_delta c hc ht, nu_eq_one_add_delta (b+c) (by omega) ht]
  ring

theorem scalar_end (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 ≤ t) :
    0 < gLine a t 0 * ((1 - Real.exp (-2*t))/2) +
      (cutDiff b c (fun n => qT a n) t + cutDiff b c (fun n => qN a n) t) := by
  rw [cosine_identity a b c ha hb hc ht, gLine, sub_zero, g_zero]
  have hd := delta_nonneg a ht
  have hl := loss_nonneg a ha ht
  have h₁ := mul_le_mul_of_nonneg_right (LossCut.delta_lower b c hb hc ht)
    (show 0 ≤ 1 + 2 * delta a t + loss a t / 4 by positivity)
  have h₂ := mul_nonneg (show 0 ≤ 1 + delta a t by positivity)
    (le_trans (show 0 ≤ 2 * Real.exp (-4*t) by positivity)
      (LossCut.loss_lower b c hb hc ht))
  linarith only [dq_slack a ha ht, h₁, h₂]

end Conclusion

theorem superadditive_of_bounds (h : CutLowerBounds) : QSuperadditive := by
  intro dim a b c _ h₄ ha hb hc t ht
  obtain ⟨htr, hso⟩ := h a b c ha hb hc t ht
  have hp := mul_nonneg
    (show 0 ≤ 4 - (dim : ℝ) from sub_nonneg.mpr (by exact_mod_cast h₄)) htr
  have hs := Conclusion.scalar_end a b c ha hb hc ht.le
  simp only [Q, cutDiff] at hs hso hp ⊢
  linarith only [hs, hso, hp]

#print axioms superadditive_of_bounds

/-- Keeping the constant term in the trace difference gives a lower
bound depending only on time. No short-length exception is needed. -/
theorem cut_margin (h : CutLowerBounds) (dim a b c : ℕ) (h₄ : dim ≤ 4)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) {t : ℝ} (ht : 0 < t) :
    Real.exp (-2*t) / 2 ≤ cutDiff b c (fun n => Q dim a n) t := by
  have hd := delta_nonneg a ht.le
  have hl := loss_nonneg a ha ht.le
  have hw : Real.exp (-2*t)/2 ≤
      delta a t + Real.exp (-2*t) - 3/4 * loss a t * (1-Real.exp (-2*t)) := by
    rcases le_or_gt 3 a with hn | hn
    · linarith only [dq_ratio a hn ht.le, Real.exp_pos (-2*t)]
    · have hs : a ≤ 2 := by omega
      linarith only [k_eq a t, Conclusion.k_short a hs t,
        Conclusion.delta_short a hs ht.le, mul_nonneg hl (Real.exp_pos (-2*t)).le]
  have he : Real.exp (-2*t)/2 ≤ gLine a t 0 * ((1 - Real.exp (-2*t))/2) +
      (cutDiff b c (fun n => qT a n) t + cutDiff b c (fun n => qN a n) t) := by
    rw [Conclusion.cosine_identity a b c ha hb hc ht.le, gLine, sub_zero, g_zero]
    have h₁ := mul_le_mul_of_nonneg_right (LossCut.delta_lower b c hb hc ht.le)
      (show 0 ≤ 1 + 2 * delta a t + loss a t / 4 by positivity)
    have h₂ := mul_nonneg (show 0 ≤ 1 + delta a t by positivity)
      (le_trans (show 0 ≤ 2 * Real.exp (-4*t) by positivity)
        (LossCut.loss_lower b c hb hc ht.le))
    linarith only [hw, h₁, h₂]
  obtain ⟨htr, hso⟩ := h a b c ha hb hc t ht
  have hp := mul_nonneg
    (show 0 ≤ 4 - (dim : ℝ) from sub_nonneg.mpr (by exact_mod_cast h₄)) htr
  simp only [Q, cutDiff] at he hso hp ⊢
  linarith only [he, hso, hp]

#print axioms cut_margin

end OneLoop
