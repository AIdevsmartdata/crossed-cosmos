import NuitDisqueQuaternion

/-!
Comparison of the two transports of a square. Flatness of the
background cancels all first-order terms before normalization. The
identity uses only first-order difference quotients of the frame and
of the radial profile, and is exact at finite mesh.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
set_option maxHeartbeats 850000

abbrev Q := ℍ[ℝ]

def edge (f d : ℝ) (a : Q) : Q := 1 + (f*d) • a

def square (f u v d : ℝ) (a b c e : Q) : Q :=
  edge f d a * edge (f+d*u) d b - edge f d c * edge (f+d*v) d e

def curvature (f u v d : ℝ) (a b c e : Q) : Q :=
  u • b - v • e + (f*(f+d*u-1)) • (a*b) - (f*(f+d*v-1)) • (c*e)

lemma cancellation (f u v d : ℝ) (a b c e : Q)
    (flat : edge 1 d a * edge 1 d b = edge 1 d c * edge 1 d e) :
    square f u v d a b c e = d^2 • curvature f u v d a b c e := by
  have he : f • (edge 1 d a * edge 1 d b - edge 1 d c * edge 1 d e) = 0 := by
    rw [flat,sub_self,smul_zero]
  rw [← add_zero (d^2 • _), ← he]
  unfold square curvature edge
  simp only [mul_add,add_mul,mul_one,one_mul,smul_mul_assoc,mul_smul_comm]
  module

def path (f u d : ℝ) (a b : Q) := edge f d a * edge (f+d*u) d b

lemma face_bound (f u v d : ℝ) (a b c e : Q)
    (flat : edge 1 d a * edge 1 d b = edge 1 d c * edge 1 d e)
    {r : ℝ} (hr : 0 ≤ r) (ha : r ≤ ‖path f u d a b‖) (hc : r ≤ ‖path f v d c e‖) :
    r * ‖(unit (path f u d a b) : Q) - (unit (path f v d c e) : Q)‖ ≤
      d^2 * ‖curvature f u v d a b c e‖ := by
  apply (unit_lipschitz hr ha hc).trans_eq
  change ‖square f u v d a b c e‖ = _
  rw [cancellation f u v d a b c e flat,norm_smul,Real.norm_of_nonneg (sq_nonneg d)]

lemma limit_curvature (f u v : ℝ) (a b : Q) :
    curvature f u v 0 a b b a = u • b - v • a + (f^2-f) • (a*b-b*a) := by
  unfold curvature
  module

#print axioms face_bound
end Disk.Quat
