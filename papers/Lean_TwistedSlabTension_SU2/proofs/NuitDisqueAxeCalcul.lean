import NuitDisqueAxe
import NuitDisqueQuadrature

/-!
Projected derivative of the unit axis. The square of the cross
product is estimated by the product of the two squared speeds.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real
set_option maxHeartbeats 1300000
set_option maxRecDepth 3400

lemma projected_norm (p u : V) (b d : ℝ) :
    sq (fun i => (p i - b * u i) * d) =
      (sq p - 2*b*dot p u + b^2 * sq u)*d^2 := by
  unfold sq dot
  ring

lemma projected_dot (p u : V) (b d : ℝ) :
    dot (fun i => (p i - b * u i) * d) u = (dot p u - b * sq u)*d := by
  unfold sq dot
  ring

lemma projected (x y : ℝ) : d₁ x y =
    (fun i => (dr x y i - (dot (dr x y) (raw x y)/den x y) * raw x y i) *
      (π/√(den x y))) := by
  ext i
  unfold d₁
  ring

lemma tangent₁ (x y : ℝ) : dot (d₁ x y) (q x y) = 0 := by
  rw [projected]
  have hp := den_pos x y
  have he (v : V) : dot v (q x y) = dot v (raw x y) / √(den x y) := by
    unfold q dot
    ring
  rw [he, projected_dot,raw_sq,div_mul_cancel₀ _ hp.ne',sub_self,zero_mul,zero_div]

lemma tangent₂ (x y : ℝ) : dot (d₂ x y) (q x y) = 0 := by
  rw [q_swap x y]
  have he (u v : V) : dot (swap u) (swap v) = dot u v := by
    simp [dot,swap]; ring
  exact (he _ _).trans (tangent₁ y x)

lemma speed₁ (x y : ℝ) : sq (d₁ x y) = π^2 * ratio (c x) (c y) := by
  have hp := den_pos x y
  have he : sq (dr x y) * den x y - dot (dr x y) (raw x y) ^ 2 =
      1 - c y ^ 2 * c x := by
    rw [dr_sq,dr_dot]
    unfold den c
    linear_combination -(cs x ^ 2 * cs y ^ 4) * (trig x)
  rw [projected, projected_norm, raw_sq,div_pow,div_pow,sq_sqrt hp.le]
  change _ = π^2 * ((1 - c y ^ 2 * c x) / den x y ^ 2)
  rw [← he]
  field_simp
  ring

lemma speed₂ (x y : ℝ) : sq (d₂ x y) = π^2 * ratio (c y) (c x) :=
  (swap_sq _).trans (speed₁ y x)

lemma speed_le (x y : ℝ) : sq (d₁ x y) ≤ π^2 := by
  rw [speed₁]
  apply mul_le_of_le_one_right (sq_nonneg _)
  have hp := den_pos x y
  have he : 1 ≤ den x y := le_add_of_nonneg_right (mul_nonneg (c_nonneg _) (c_nonneg _))
  apply (div_le_iff₀ (show 0 < den x y ^ 2 from by positivity)).mpr
  rw [one_mul]
  exact (sub_le_self _ (mul_nonneg (sq_nonneg _) (c_nonneg _))).trans (one_le_pow₀ he)

lemma area_le (x y : ℝ) : sq (cross (d₁ x y) (d₂ x y)) ≤ π^4 := by
  rw [cross_sq]
  apply (sub_le_self _ (sq_nonneg _)).trans
  have h₂ : sq (d₂ x y) ≤ π^2 := (swap_sq _).trans_le (speed_le y x)
  exact (mul_le_mul (speed_le x y) h₂ (sq_nonnegative _) (sq_nonneg _)).trans_eq (by ring)

#print axioms speed₁
#print axioms area_le
end Disk.Axis
