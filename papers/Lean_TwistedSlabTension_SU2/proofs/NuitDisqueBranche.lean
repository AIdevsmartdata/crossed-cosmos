import NuitDisqueCycles

/-!
Comparison between the principal branch and the chart on the
complement of the positive real ray.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Axis Real
set_option maxHeartbeats 650000

def antipode : U := ⟨-1,unit_mem (by simp)⟩

lemma antipode_sq : antipode * antipode = 1 := by
  apply Subtype.ext
  change (-1:Q)*(-1:Q) = 1
  simp

lemma antipode_inv : antipode⁻¹ = antipode :=
  inv_eq_of_mul_eq_one_right antipode_sq

lemma antipode_comm (u : U) : antipode * u = u * antipode := by
  apply Subtype.ext
  change (-1:Q)*(u:Q) = (u:Q)*(-1)
  simp

lemma rotor_plus (t x y : ℝ) : rotor (t+1) x y = antipode * rotor t x y := by
  apply Subtype.ext
  change pose (t+1) (q x y) = (-1:Q) * pose t (q x y)
  rw [neg_mul,one_mul]
  ext <;> simp [pose,sn,cs,mul_add,cos_add_pi,sin_add_pi]

def sign (b : Bool) (z : ℂ) : U :=
  if b = true ∧ z.im < 0 then antipode else 1

lemma sign_comm (b : Bool) (z : ℂ) (u : U) : sign b z * u = u * sign b z := by
  unfold sign
  split
  · exact antipode_comm u
  · simp

lemma rotor_angle (b : Bool) {z : ℂ} (hz : z.im ≠ 0) (x y : ℝ) :
    rotor (angle b z) x y = sign b z * rotor (angle false z) x y := by
  cases b
  · simp [sign]
  rcases lt_or_gt_of_ne hz with h|h
  · have he : angle true z = angle false z + 1 := by
      simp only [angle,side,if_true,Bool.false_eq_true,if_false,add_zero,
        Complex.arg_neg_eq_arg_add_pi_iff.mpr (Or.inl h)]
      have hp := Real.pi_pos
      field_simp
      ring
    simp [he,rotor_plus,sign,h]
  · have he : angle true z = angle false z := by
      simp [angle,side,Complex.arg_neg_eq_arg_sub_pi_iff.mpr (Or.inl h)]
    simp [he,sign,not_lt.mpr h.le]

def jump (z w : ℂ) : U :=
  if z.re < 0 ∧ z.im < 0 ∧ 0 < w.im then antipode else 1

lemma jump_sign (b : Bool) {z w : ℂ} (hz : z.im ≠ 0) (hw : w.im ≠ 0)
    (hu : z.im ≤ w.im)
    (hv : z.im < 0 → 0 < w.im → (z.re < 0 ↔ b = true)) :
    (sign b z)⁻¹ * sign b w = jump z w := by
  rcases lt_or_gt_of_ne hz with h|h
  · rcases lt_or_gt_of_ne hw with g|g
    · cases b <;> simp [sign,jump,h,g,not_lt.mpr g.le]
    · simp [sign,jump,h,g,not_lt.mpr g.le,hv h g]
      split <;> simp [antipode_inv]
  · simp [sign,jump,not_lt.mpr h.le,not_lt.mpr (h.le.trans hu)]

#print axioms jump_sign
end Disk.Quat
