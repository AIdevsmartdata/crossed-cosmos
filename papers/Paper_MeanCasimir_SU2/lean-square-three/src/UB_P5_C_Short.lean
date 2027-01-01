import Mathlib

/-!
Scalar comparison for a transverse torus with a period of length one.
The three bounds on the averaged mixed contact are used at small,
intermediate and large coupling, respectively.
-/

noncomputable section
namespace P5

private theorem short_contact (b t : ℝ) (hb : 0 < b)
    (h1 : t ≤ b) (h2 : t ≤ (b+3/2)/2) (h3 : t ≤ 21/8) :
    t + min b 1 / 34 ≤ (7/2)*b/(b+9/10) := by
  have hp : 0 < b + 9/10 := by positivity
  rcases le_total b (5/2) with h | h
  · have hl : t + min b 1 / 34 ≤ b + b/34 := by
      linarith only [h1, min_le_left b (1:ℝ)]
    apply hl.trans
    rw [le_div_iff₀ hp]
    linarith only [mul_le_mul_of_nonneg_left h hb.le]
  rcases le_total b 3 with h' | h'
  · have hl : t + min b 1 / 34 ≤ 9/4 + 1/34 := by
      linarith only [h2, h', min_le_right b (1:ℝ)]
    apply hl.trans
    rw [le_div_iff₀ hp]
    linarith only [h]
  · have hl : t + min b 1 / 34 ≤ 21/8 + 1/34 := by
      linarith only [h3, min_le_right b (1:ℝ)]
    apply hl.trans
    rw [le_div_iff₀ hp]
    linarith only [h']

private theorem short_reserve (b : ℝ) (hb : 0 < b) :
    (7/2)*b/(b+9/10) ≤
      3*b*(6/(4*(17/6)*b+9) + 6/(4*(47/20)*b+9)) := by
  have hc : 0 < 4*((17:ℝ)/6)*b+9 := by positivity
  have hs : 0 < 4*((47:ℝ)/20)*b+9 := by positivity
  have hp : 0 < b+9/10 := by positivity
  field_simp
  linarith only [hb, sq_nonneg b, pow_pos hb 3]

theorem short (b mc ms t : ℝ) (hb : 0 < b)
    (hc : 3*mc^2 ≤ b*(17/6)*(1-mc^2)) (hs : 3*ms^2 ≤ b*(47/20)*(1-ms^2))
    (h1 : t ≤ b) (h2 : t ≤ (b+3/2)/2) (h3 : t ≤ 21/8)
    (deficit : ∀ (b A m : ℝ), 0 < b → 0 < A → 3*m^2 ≤ b*A*(1-m^2) →
      6/(4*A*b+9) ≤ 1-m) :
    t + (27/4)*(min b 1 / 20000) ≤ 3*b*((1-mc)+(1-ms)) := by
  calc
    _ ≤ t + min b 1 / 34 := by
      linarith only [le_min hb.le (zero_le_one : (0:ℝ) ≤ 1)]
    _ ≤ (7/2)*b/(b+9/10) := short_contact b t hb h1 h2 h3
    _ ≤ _ := (short_reserve b hb).trans (mul_le_mul_of_nonneg_left
      (add_le_add (deficit b (17/6) mc hb (by norm_num) hc)
                  (deficit b (47/20) ms hb (by norm_num) hs)) (by positivity))

#print axioms short
end P5
