import NuitDisquePose
import NuitDisqueTangente

/-!
Derivatives along either of the transverse Cartesian axes.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Real Axis
open scoped Topology ContDiff
set_option maxHeartbeats 650000

def wave (f : ℝ → ℝ) (b : Bool) : Model Space where
  f x := f ‖x.2‖
  g := frame b
  norm := frame_norm b

def co (z : ℂ) := z.re/‖z‖
def si (z : ℂ) := z.im/‖z‖

lemma co_si {z : ℂ} (hz : z ≠ 0) : co z^2 + si z^2 = 1 := by
  have he : z.re^2 + z.im^2 = ‖z‖^2 := by
    rw [← Complex.normSq_eq_norm_sq]; simp [Complex.normSq_apply,pow_two]
  rw [co,si,div_pow,div_pow,← add_div,he,div_self (pow_ne_zero _ (norm_ne_zero_iff.mpr hz))]

lemma radius_deriv (z w : ℂ) (hz : z ≠ 0) :
    HasDerivAt (fun d => ‖slide z w d‖) (co z * w.re + si z * w.im) 0 := by
  have hr := Complex.reCLM.hasFDerivAt.comp_hasDerivAt 0 (slide_deriv z w)
  have hi := Complex.imCLM.hasFDerivAt.comp_hasDerivAt 0 (slide_deriv z w)
  have he := (hr.mul hr).add (hi.mul hi)
  have hu : HasDerivAt (fun d => Complex.normSq (slide z w d))
      (w.re*z.re + z.re*w.re + (w.im*z.im + z.im*w.im)) 0 := by
    simpa [Function.comp_def,slide_zero,Complex.normSq_apply] using! he
  simp_rw [Complex.norm_def]
  convert! hu.sqrt (by rw [slide_zero,Complex.normSq_eq_norm_sq]; positivity) using 1
  unfold co si
  rw [slide_zero,← Complex.norm_def]
  have hp := norm_pos_iff.mpr hz
  field_simp
  ring

lemma radius_smooth {z : ℂ} (hz : z ≠ 0) :
    ContDiffAt ℝ 1 (fun w : ℂ => ‖w‖) z := by
  have hr : ContDiffAt ℝ 1 (fun w : ℂ => w.re) z := Complex.reCLM.contDiff.contDiffAt
  have hi : ContDiffAt ℝ 1 (fun w : ℂ => w.im) z := Complex.imCLM.contDiff.contDiffAt
  have hp : Complex.normSq z ≠ 0 := by
    rw [Complex.normSq_eq_norm_sq]
    exact pow_ne_zero _ (norm_ne_zero_iff.mpr hz)
  simp_rw [Complex.norm_def,Complex.normSq_apply]
  exact ((hr.mul hr).add (hi.mul hi)).sqrt hp

lemma angle_rate (z w : ℂ) :
    (z⁻¹*w).im = (-si z * w.re + co z * w.im) * ‖z‖⁻¹ := by
  simp only [Complex.mul_im,Complex.inv_re,Complex.inv_im,co,si,Complex.normSq_eq_norm_sq]
  simp only [div_eq_mul_inv,mul_inv,pow_two]
  ring

lemma transverse_frame (b : Bool) {z : ℂ} (hz : side b z ∈ Complex.slitPlane)
    (w : ℂ) (u : V) (hu : Axis.sq u = 1) :
    ∃ a : Q, HasDerivAt (fun d => pose (angle b (slide z w d)) u) a 0 ∧
      star (pose (angle b z) u) * a =
        (-si z * w.re + co z * w.im) • (‖z‖⁻¹ • imag (angular u)) := by
  have h := (pose_deriv u (angle b z)).scomp_of_eq 0 (angle_deriv b hz w) (by rw [slide_zero])
  refine ⟨_,h,?_⟩
  rw [mul_smul_comm,turn _ _ hu,smul_smul,angle_rate,div_mul_cancel₀ _ (by positivity),
    smul_smul]

#print axioms transverse_frame
end Disk.Quat
