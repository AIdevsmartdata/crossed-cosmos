import UB_LossCut

/-!
The scalar estimate used at (dq), in a form without division.
For n at least three, every interior site has an interior neighbour.
Consequently A² ≥ I entry by entry. This yields a comparison with an
explicit function of exp(-2t) for all these lengths at once.
-/
noncomputable section
open scoped Matrix

namespace OneLoop
namespace Ratio

private theorem two_step (m : ℕ) (hm : 2 ≤ m) : Entries (A m * A m - 1) := by
  have ha : Entries (A m) := by
    intro i j
    simp only [A, Matrix.add_apply, S, Matrix.transpose_apply]
    split_ifs <;> norm_num
  intro i j
  rw [Matrix.sub_apply, sub_nonneg, Matrix.one_apply]
  by_cases he : i = j
  · subst j
    rw [if_pos rfl, Matrix.mul_apply]
    have hn : ∃ r : Fin m, i.val + 1 = r.val ∨ r.val + 1 = i.val := by
      by_cases hi : i.val = 0
      · exact ⟨⟨1, by omega⟩, Or.inl (by simp [hi])⟩
      · exact ⟨⟨i.val - 1, by omega⟩, Or.inr (by dsimp; omega)⟩
    obtain ⟨r, hr⟩ := hn
    refine le_trans ?_ (Finset.single_le_sum (f := fun x => A m i x * A m x i)
      (fun x _ => mul_nonneg (ha i x) (ha x i)) (Finset.mem_univ r))
    simp only [A, Matrix.add_apply, S, Matrix.transpose_apply]
    split_ifs <;> first | omega | norm_num
  · rw [if_neg he]
    exact entries_mul ha ha i j

def second (n : ℕ) (t : ℝ) :=
  Matrix.trace (A (n-1) * A (n-1) * UD (n-1) t)

theorem second_ge (n : ℕ) (hn : 3 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    delta n t ≤ second n t := by
  have hu : Entries (UD (n-1) t) := heat_nn (step_D_nn _) ht
  have h := trace_nn (entries_mul (two_step (n-1) (by omega)) hu)
  rw [Matrix.sub_mul, Matrix.one_mul, Matrix.trace_sub, sub_nonneg] at h
  exact h

theorem k_deriv (n : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (k n) (second n t - 2 * k n t) t := by
  let m := n-1
  have hd := ((MatDeriv.const (A m) t).mul ((kernelODE m t ht).1)).tr
  have he : Matrix.trace (0 * UD m t + A m * -(D m * UD m t)) =
      second n t - 2 * k n t := by
    simp only [zero_mul, zero_add, Matrix.mul_neg, D_shift, Matrix.sub_mul,
      Matrix.add_mul, Matrix.one_mul, Matrix.mul_sub, Matrix.mul_add,
      Matrix.trace_neg, Matrix.trace_sub, Matrix.trace_add, Matrix.mul_assoc,
      second, k, m]
    ring
  rw [he] at hd
  exact hd

private def y (t : ℝ) := Real.exp (-2*t)
private def s (t : ℝ) := 2/3 * (1 - y t)^2
private def slope (t : ℝ) := 8/3 * (1 - y t) * y t
private def p (t : ℝ) := 8/3*t + 2/3*y t - 1/6*(y t)^2

private theorem y_deriv (t : ℝ) : HasDerivAt y (y t * -2) t := by
  simpa only [y, mul_one] using! (((hasDerivAt_id' t).const_mul (-2 : ℝ)).exp)

private theorem s_deriv (t : ℝ) : HasDerivAt s (slope t) t := by
  have hd := (((y_deriv t).const_sub 1).pow 2).const_mul (2/3 : ℝ)
  convert hd using 1 <;> first | rfl | (unfold slope; ring)

private theorem p_deriv (t : ℝ) : HasDerivAt p (2 + s t) t := by
  have hd := (((hasDerivAt_id' t).const_mul (8/3 : ℝ)).add
    ((y_deriv t).const_mul (2/3 : ℝ))).sub (((y_deriv t).pow 2).const_mul (1/6 : ℝ))
  convert hd using 1 <;> first | rfl | (unfold s; ring)

private theorem y_le {t : ℝ} (ht : 0 ≤ t) : y t ≤ 1 :=
  Real.exp_le_one_iff.mpr (by linarith)

private theorem slope_le {t : ℝ} (ht : 0 ≤ t) : slope t + s t ^ 2 ≤ 1 := by
  have h0 : 0 ≤ 1 - y t := sub_nonneg.mpr (y_le ht)
  have h1 : 1 - y t ≤ 1 := sub_le_self _ (Real.exp_pos _).le
  have h2 : (1-y t)^2 ≤ 1 := by nlinarith
  have h4 : (1-y t)^4 ≤ (1-y t)^2 := by nlinarith [sq_nonneg (1-y t)]
  unfold slope s
  nlinarith only [h4, sq_nonneg ((1-y t)-3/5)]

private def gap (n : ℕ) (t : ℝ) := k n t - s t * delta n t
private def gapSlope (n : ℕ) (t : ℝ) :=
  (second n t - 2 * k n t) - (slope t * delta n t + s t * (-loss n t))

private theorem gap_deriv (n : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (gap n) (gapSlope n t) t :=
  (k_deriv n ht).sub ((s_deriv t).mul (delta_deriv n (kernelODE _) ht))

theorem comparison (n : ℕ) (hn : 3 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    2/3 * (1 - Real.exp (-2*t))^2 * delta n t ≤ k n t := by
  have hd (x : ℝ) (hx : 0 ≤ x) :
      HasDerivAt (fun z => Real.exp (p z) * gap n z)
        ((Real.exp (p x) * (2+s x)) * gap n x + Real.exp (p x) * gapSlope n x) x :=
    (p_deriv x).exp.mul (gap_deriv n hx)
  have hm : MonotoneOn (fun z => Real.exp (p z) * gap n z) (Set.Ici 0) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg
      (f' := fun x => (Real.exp (p x) * (2+s x)) * gap n x + Real.exp (p x) * gapSlope n x)
      (convex_Ici 0) (fun x hx => (hd x hx).continuousAt.continuousWithinAt)
      (fun x hx => (hd x (interior_subset hx)).hasDerivWithinAt) ?_
    intro x hx
    have h0 : 0 ≤ x := interior_subset hx
    rw [mul_assoc, ← mul_add]
    refine mul_nonneg (Real.exp_pos _).le ?_
    have he : (2+s x) * gap n x + gapSlope n x =
        second n x - (slope x + s x ^ 2) * delta n x := by
      rw [gap, gapSlope, k_eq]
      ring
    rw [he]
    have hδ := mul_le_mul_of_nonneg_right (slope_le h0) (delta_nonneg n h0)
    linarith [second_ge n hn h0]
  have hi := hm Set.left_mem_Ici ht ht
  have hz : gap n 0 = 0 := by simp [gap, LossCut.k_zero, s, y]
  simp only [hz, mul_zero] at hi
  exact sub_nonneg.mp (nonneg_of_mul_nonneg_right hi (Real.exp_pos _))

end Ratio

theorem dq_ratio (n : ℕ) (hn : 3 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    loss n t * (1 - Real.exp (-2*t)) ≤ 4/3 * delta n t := by
  let z := 1 - Real.exp (-2*t)
  have h0 : 0 ≤ z := sub_nonneg.mpr (Ratio.y_le ht)
  have hq : (2 - 2/3 * z^2) * z ≤ 4/3 := by
    nlinarith only [mul_nonneg (sq_nonneg (1-z))
      (show 0 ≤ 2+z by linarith)]
  have he : loss n t ≤ (2 - 2/3 * z^2) * delta n t := by
    have hc : 2/3 * z^2 * delta n t ≤ k n t := Ratio.comparison n hn ht
    linarith only [hc, k_eq n t]
  change loss n t * z ≤ _
  linarith only [mul_le_mul_of_nonneg_right he h0,
    mul_le_mul_of_nonneg_right hq (delta_nonneg n ht)]

#print axioms dq_ratio
end OneLoop
