import NuitDisqueReel
import NuitDisqueLimite
import NuitDisquePolaire

/-!
Comparison between the limiting Cartesian tensor and the polar
energy. The mixed squares in one short direction are combined before
using orthogonality of radial and angular unit vectors.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
open Disk.Axis Sample
set_option maxHeartbeats 850000

lemma short_sq (f : ℝ) (u v : V) :
    ‖tensor f 0 0 (imag u) (imag v)‖^2 = (f^2-f)^2 * Axis.sq (bracket u v) := by
  simp only [tensor,zero_smul,sub_zero,zero_add,comm,norm_smul,mul_pow,imag_sq,
    Real.norm_eq_abs,sq_abs]

lemma radial_sq (d f c s : ℝ) (h : c^2+s^2 = 1) (w : Q) :
    ‖tensor f (d*c) (d*s) ((-s) • w) (c • w)‖^2 = d^2 * ‖w‖^2 := by
  have he : tensor f (d*c) (d*s) ((-s) • w) (c • w) = (d*(c^2+s^2)) • w := by
    unfold tensor
    simp only [smul_mul_assoc,mul_smul_comm]
    module
  rw [he,h,mul_one,norm_smul,mul_pow,Real.norm_eq_abs,sq_abs]

lemma rotated_sq (c s : ℝ) (h : c^2+s^2 = 1) (u v : Q) :
    ‖c • u - s • v‖^2 + ‖s • u + c • v‖^2 = ‖u‖^2 + ‖v‖^2 := by
  simp only [norm_decomp]
  simp
  linear_combination (u.re^2+u.imI^2+u.imJ^2+u.imK^2+
    v.re^2+v.imI^2+v.imJ^2+v.imK^2)*h

lemma mixed_sq (d f c s r : ℝ) (h : c^2+s^2 = 1) (v w : V) :
    ‖tensor f 0 (d*c) (imag v) ((-s) • (r • imag w))‖^2 +
    ‖tensor f 0 (d*s) (imag v) (c • (r • imag w))‖^2 =
    d^2 * Axis.sq v + (f^2-f)^2 * r^2 * Axis.sq (bracket w v) := by
  let a := (-d) • imag v
  let b := ((f^2-f)*r) • (imag v * imag w - imag w * imag v)
  have he (z t : ℝ) : tensor f 0 (d*z) (imag v) (t • (r • imag w)) =
      z • a + t • b := by
    unfold a b tensor
    simp only [smul_mul_assoc,mul_smul_comm]
    module
  rw [he,he,neg_smul,← sub_eq_add_neg,rotated_sq c s h]
  have hb : imag v * imag w - imag w * imag v = -imag (bracket w v) := by
    rw [← comm,neg_sub]
  unfold a b
  rw [hb,norm_smul,norm_smul,norm_neg,Real.norm_eq_abs,Real.norm_eq_abs]
  simp only [mul_pow,sq_abs,norm_neg,imag_sq]

#print axioms mixed_sq
end Disk.Quat
