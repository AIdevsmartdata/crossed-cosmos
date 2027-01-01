import Mathlib

/-! Scalar bounds for the corner, side and central plaquette deficits. -/
namespace P5

/-- The quadratic estimate on a plaquette mean gives a rational lower bound
on its deficit. No sign hypothesis on the mean is needed. -/
theorem deficit (b A m : ℝ) (hb : 0 < b) (hA : 0 < A)
    (hm : 3*m^2 ≤ b*A*(1-m^2)) : 6/(4*A*b+9) ≤ 1-m := by
  rw [div_le_iff₀ (by positivity)]
  by_contra! h
  have hp : 0 < m*(4*A*b+9)-(4*A*b+3) := by linarith only [h]
  have hq : 0 < m*(4*A*b+9)+(4*A*b+3) := by
    linarith only [hp, show 0 < 4*A*b+3 by positivity]
  have hs := mul_pos (show 0 < 3+b*A by positivity) (mul_pos hp hq)
  have he := mul_le_mul_of_nonneg_right hm (sq_nonneg (4*A*b+9))
  -- The difference of the expanded bounds is the constant 27.
  ring_nf at hs he
  linarith only [hs, he]

/-- A common lower bound for the weighted sum of the three deficits. -/
theorem deficits (b mc ms m0 : ℝ) (hb : 0 < b)
    (hc : 3*mc^2 ≤ b*(35/11)*(1-mc^2))
    (hs : 3*ms^2 ≤ b*(199/79)*(1-ms^2))
    (h0 : 3*m0^2 ≤ b*(9/4)*(1-m0^2)) :
    (34507/10000)*b/(b+83/100) ≤ 3*b*((1-mc)+(1-ms)+(1-m0)/8) := by
  have dc := deficit b (35/11) mc hb (by norm_num) hc
  have ds := deficit b (199/79) ms hb (by norm_num) hs
  have d0 := deficit b (9/4) m0 hb (by norm_num) h0
  calc
    _ ≤ 3*b*(6/(4*(35/11)*b+9) + 6/(4*(199/79)*b+9) +
        (6/(4*(9/4)*b+9))/8) := by
      field_simp
      ring_nf
      linarith only [hb, pow_pos hb 2, pow_pos hb 3, pow_pos hb 4]
    _ ≤ _ := by
      exact mul_le_mul_of_nonneg_left
        (add_le_add (add_le_add dc ds) (div_le_div_of_nonneg_right d0 (by norm_num)))
        (by positivity)

#print axioms deficit
#print axioms deficits
end P5
