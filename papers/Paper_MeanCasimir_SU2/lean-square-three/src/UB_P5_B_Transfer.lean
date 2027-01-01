import Mathlib

/-!
Scalar consequences of the transfer estimate. The first step eliminates
the two second moments and optimizes the resulting quadratic in m.
The second compares this bound with the threshold for arbitrary periods.
-/

namespace P5

private theorem optimize_moment (b m w : ℝ) (hb : 0 < b)
    (hw : 3*m^2 ≤ (19/8)*b*w) :
    3*m/4 - (b+6)*w/4 ≤ 57*b/(128*(b+6)) := by
  apply (le_div_iff₀ (by positivity : (0 : ℝ) < 128*(b+6))).mpr
  refine le_of_mul_le_mul_left ?_ hb
  have hm := mul_le_mul_of_nonneg_left hw (sq_nonneg (b+6))
  linarith only [hm, sq_nonneg (16*(b+6)*m - 19*b)]

theorem transfer (b t m v w c r : ℝ) (hb : 0 < b) (hr : r ≤ 1)
    (hy : 0 ≤ 3*m - b*w) (hc : c ≤ 1-(v+w)/2)
    (ht : t ≤ 3*c + r/4*(3*m - b*w)) (hv : t^2 ≤ b^2*v)
    (hw : 3*m^2 ≤ (19/8)*b*w) :
    t + 3*t^2/(2*b^2) ≤ 3 + 57*b/(128*(b+6)) := by
  have hr' := mul_le_mul_of_nonneg_right hr hy
  have hv' : 3*t^2/(2*b^2) ≤ 3*v/2 := by
    rw [div_le_iff₀ (by positivity : 0 < 2*b^2)]
    linarith only [hv]
  linarith only [ht, hc, hr', hv', optimize_moment b m w hb hw]

private theorem transfer_cubic (b : ℝ) (hb : 0 < b) :
    0 < 6000*b^3 - 199320*b^2 + 3560031*b + 121244544 := by
  linarith only [hb, mul_nonneg hb.le (sq_nonneg (100*b - 1661))]

private theorem threshold_gap (b : ℝ) (hb : 0 < b) :
    3 + 57*b/(128*(b+6)) <
      (69/20)*b/(b+83/100) + 3*((69/20)*b/(b+83/100))^2/(2*b^2) := by
  let g := (69/20)*b/(b+83/100)
  have he :
      1280000*(b+83/100)^2*(b+6) *
        (g + 3*g^2/(2*b^2) - (3 + 57*b/(128*(b+6)))) =
      6000*b^3 - 199320*b^2 + 3560031*b + 121244544 := by
    unfold g
    field_simp
    ring
  have hp := transfer_cubic b hb
  rw [← he] at hp
  exact sub_pos.mp (pos_of_mul_pos_right hp (by positivity))

theorem transfer_lt (b t : ℝ) (hb : 0 < b)
    (ht : t + 3*t^2/(2*b^2) ≤ 3 + 57*b/(128*(b+6))) :
    t < (69/20)*b/(b+83/100) := by
  by_contra! h
  have hs : ((69/20)*b/(b+83/100))^2 ≤ t^2 := by
    rw [sq, sq]
    exact mul_self_le_mul_self (by positivity) h
  have hd := div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left hs (by norm_num : (0 : ℝ) ≤ 3))
    (by positivity : 0 ≤ 2*b^2)
  exact (not_lt_of_ge ((add_le_add h hd).trans ht)) (threshold_gap b hb)

#print axioms transfer
#print axioms transfer_lt
end P5
