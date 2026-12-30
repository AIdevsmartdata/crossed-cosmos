import NuitDisqueQuaternion
import NuitDisqueRotation

/-!
Imaginary quaternion representation of the twisted axis and its body
velocity. Angle t counts turns, so the velocity in radians is the
imaginary quaternion of angular q, with a factor 2π removed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
open Disk.Axis Real
set_option maxHeartbeats 650000

def imag (u : V) : ℍ[ℝ] := ⟨0,u 0,u 1,u 2⟩
def pose (t : ℝ) (u : V) : ℍ[ℝ] :=
  ⟨cs t,sn t * u 0,sn t * u 1,sn t * u 2⟩
def velocity (t : ℝ) (u : V) : ℍ[ℝ] :=
  ⟨-π*sn t,(π*cs t)*u 0,(π*cs t)*u 1,(π*cs t)*u 2⟩

lemma imag_sq (u : V) : ‖imag u‖^2 = Axis.sq u := by
  rw [norm_decomp]
  simp [imag,Axis.sq,dot]
  ring

lemma pose_norm (t : ℝ) (u : V) (hu : Axis.sq u = 1) : ‖pose t u‖ = 1 := by
  apply (sq_eq_sq₀ (norm_nonneg _) zero_le_one).mp
  rw [norm_decomp]
  simp only [pose]
  unfold Axis.sq dot at hu
  linear_combination sn t ^ 2 * hu + trig t

lemma comm (u v : V) : imag u * imag v - imag v * imag u = imag (bracket u v) := by
  ext <;> simp [imag,bracket,cross] <;> ring

lemma body (t : ℝ) (u v : V) (hv : dot v u = 0) :
    star (pose t u) * (sn t • imag v) = imag (spin t u v) := by
  unfold dot at hv
  ext <;> simp [pose,imag,spin,cross]
  · right
    linear_combination sn t * hv
  all_goals ring

lemma turn (t : ℝ) (u : V) (hu : Axis.sq u = 1) :
    star (pose t u) * velocity t u = (2*π) • imag (angular u) := by
  unfold Axis.sq dot at hu
  ext <;> simp [pose,velocity,imag,angular]
  · linear_combination (π*cs t*sn t) * hu
  · linear_combination (π * u 0) * (trig t)
  · linear_combination (π * u 1) * (trig t)
  · linear_combination (π * u 2) * (trig t)

#print axioms body
#print axioms turn
end Disk.Quat
