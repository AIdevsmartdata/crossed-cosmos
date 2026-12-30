import NuitDisqueJet

/-!
The four ordered unit links give a face based at the common origin.
Its distance to the identity and its leading imaginary part can both
be computed before normalizing the two transports.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
set_option maxHeartbeats 650000

def loop (p q : Q) : U := unit p * (unit q)⁻¹

lemma loop_formula {p q : Q} (hp : p ≠ 0) (hq : q ≠ 0) :
    (loop p q : Q) = (‖p‖ * ‖q‖)⁻¹ • (p * star q) := by
  change (unit p : Q) * star (unit q : Q) = _
  have hs : star (‖q‖⁻¹ • q) = ‖q‖⁻¹ • star q := by ext <;> simp
  rw [unit_formula hp,unit_formula hq,hs,
    smul_mul_assoc,mul_smul_comm,smul_smul,mul_inv]

lemma loop_dist (p q : Q) : ‖(loop p q : Q) - 1‖ = ‖(unit p : Q) - (unit q : Q)‖ := by
  have he : (loop p q : Q) - 1 =
      ((unit p : Q) - (unit q : Q)) * star (unit q : Q) := by
    rw [sub_mul, (Unitary.mem_iff.mp (unit q).property).2]
    rfl
  rw [he,norm_mul,Quaternion.norm_star,unit_norm,mul_one]

lemma loop_im {p q : Q} (hp : p ≠ 0) (hq : q ≠ 0) :
    (loop p q : Q).im = (‖p‖ * ‖q‖)⁻¹ • ((p-q) * star q).im := by
  rw [loop_formula hp hq,sub_mul,Quaternion.self_mul_star]
  ext <;> simp

lemma loop_scaled (f u v d : ℝ) (a b c e : Q)
    (flat : edge 1 d a * edge 1 d b = edge 1 d c * edge 1 d e)
    (ha : path f u d a b ≠ 0) (hc : path f v d c e ≠ 0) :
    (loop (path f u d a b) (path f v d c e) : Q).im =
      (d^2 / (‖path f u d a b‖ * ‖path f v d c e‖)) •
        (curvature f u v d a b c e * star (path f v d c e)).im := by
  have he : path f u d a b - path f v d c e = d^2 • curvature f u v d a b c e :=
    cancellation f u v d a b c e flat
  rw [loop_im ha hc,he,smul_mul_assoc]
  ext <;> simp <;> ring

lemma loop_bound (f u v d : ℝ) (a b c e : Q)
    (flat : edge 1 d a * edge 1 d b = edge 1 d c * edge 1 d e)
    {r : ℝ} (hr : 0 ≤ r) (ha : r ≤ ‖path f u d a b‖) (hc : r ≤ ‖path f v d c e‖) :
    r * ‖(loop (path f u d a b) (path f v d c e) : Q) - 1‖ ≤
      d^2 * ‖curvature f u v d a b c e‖ := by
  rw [loop_dist]
  exact face_bound f u v d a b c e flat hr ha hc

#print axioms loop_scaled
#print axioms loop_bound
end Disk.Quat
