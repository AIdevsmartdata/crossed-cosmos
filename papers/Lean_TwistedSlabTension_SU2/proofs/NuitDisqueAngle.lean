import NuitDisqueRadial
import NuitDisquePente

/-!
Two smooth determinations of the half angle. The second takes values
between zero and one turn. On the lower half plane the transition
between the unit quaternions is the central element -1.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Real
open scoped Topology
set_option maxHeartbeats 650000

def side (b : Bool) (z : ℂ) := if b then -z else z
def angle (b : Bool) (z : ℂ) :=
  ((side b z).arg + if b then π else 0) / (2*π)

lemma angle_sin (b : Bool) {z : ℂ} (hz : z ≠ 0) : Disk.Axis.sn (angle b z)^2 = k z := by
  have hp := Real.pi_pos
  unfold Disk.Axis.sn k angle
  rw [Real.sin_sq_eq_half_sub,
    show 2 * (π * (((side b z).arg + if b then π else 0)/(2*π))) =
      (side b z).arg + if b then π else 0 by field_simp]
  cases b <;> simp [side,Real.cos_add_pi,Complex.cos_arg hz,Complex.cos_arg (neg_ne_zero.mpr hz)]
    <;> ring

lemma angle_smooth (b : Bool) {z : ℂ} (hz : side b z ∈ Complex.slitPlane) :
    ContDiffAt ℝ 1 (angle b) z := by
  have hs : ContDiffAt ℝ 1 (side b) z := by
    cases b
    · exact contDiffAt_id
    · exact contDiffAt_id.neg
  have hl := (Complex.contDiffAt_log (n := 1) hz).restrict_scalars ℝ
  have hi := Complex.imCLM.contDiff.contDiffAt.comp z (hl.comp z hs)
  simpa [angle,Function.comp_def,Complex.log_im] using!
    (hi.add (contDiffAt_const (c := if b then π else 0))).div_const (2*π)

lemma angle_deriv (b : Bool) {z : ℂ} (hz : side b z ∈ Complex.slitPlane) (w : ℂ) :
    HasDerivAt (fun d => angle b (slide z w d)) ((z⁻¹*w).im/(2*π)) 0 := by
  have hs : HasDerivAt (fun d => side b (slide z w d)) (side b w) 0 := by
    cases b
    · exact slide_deriv z w
    · exact (slide_deriv z w).neg
  have hl := (Complex.hasDerivAt_log hz).comp_of_eq 0 hs (by rw [slide_zero])
  have hi := Complex.imCLM.hasFDerivAt.comp_hasDerivAt 0 hl
  have he : (side b z)⁻¹ * side b w = z⁻¹*w := by cases b <;> simp [side]
  rw [he] at hi
  simpa [angle,Function.comp_def,Complex.log_im] using
    (hi.add_const (if b then π else 0)).div_const (2*π)

#print axioms angle_smooth
#print axioms angle_deriv
end Disk.Quat
