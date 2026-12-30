import NuitDisqueAxeCalcul

/-!
Similarity on the plane normal to the axis. The short and angular
components of the connection are written in imaginary quaternions.
The Lie bracket is twice the Euclidean vector product.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Real
set_option maxHeartbeats 1300000
set_option maxRecDepth 3400

def spin (t : ℝ) (u v : V) : V :=
  fun i => sn t * cs t * v i - sn t ^ 2 * cross u v i
def angular (u : V) : V := fun i => u i / 2
def bracket (v w : V) : V := fun i => 2 * cross v w i

lemma cross_dot (u v w : V) :
    dot (cross u v) (cross u w) = sq u * dot v w - dot v u * dot w u := by
  simp [dot,sq,cross]
  ring

lemma skew (u v w : V) : dot (cross u v) w = - dot v (cross u w) := by
  simp [dot,cross]
  ring

lemma ortho (u v : V) : dot (cross u v) u = 0 := by
  simp [dot,cross]
  ring

lemma spin_ortho (t : ℝ) (u v : V) (hv : dot v u = 0) : dot (spin t u v) u = 0 := by
  calc
    _ = sn t * cs t * dot v u - sn t ^ 2 * dot (cross u v) u := by
      unfold dot spin; ring
    _ = 0 := by rw [ortho,hv]; ring

lemma similarity (t : ℝ) (u v w : V) (hu : sq u = 1) (hv : dot v u = 0) :
    dot (spin t u v) (spin t u w) = sn t ^ 2 * dot v w := by
  calc
    _ = (sn t * cs t)^2 * dot v w + (sn t ^ 2)^2 * dot (cross u v) (cross u w) -
        (sn t * cs t) * sn t ^ 2 * (dot (cross u v) w + dot v (cross u w)) := by
      unfold dot spin; ring
    _ = _ := by
      rw [cross_dot,hu,hv,skew]
      linear_combination sn t ^ 2 * dot v w * (trig t)

lemma spin_sq (t : ℝ) (u v : V) (hu : sq u = 1) (hv : dot v u = 0) :
    sq (spin t u v) = sn t ^ 2 * sq v := similarity t u v v hu hv

lemma bracket_sq (v w : V) : sq (bracket v w) = 4 * sq (cross v w) := by
  unfold sq dot bracket; ring

lemma angular_sq (u : V) (hu : sq u = 1) : sq (angular u) = 1 / 4 := by
  unfold sq dot at hu
  unfold sq dot angular
  linarith only [hu]

lemma bracket_angular (t : ℝ) (u v : V) (hu : sq u = 1) (hv : dot v u = 0) :
    sq (bracket (angular u) (spin t u v)) = sn t ^ 2 * sq v := by
  have he (w : V) : dot (angular u) w = dot w u / 2 := by
    unfold dot angular; ring
  rw [bracket_sq,cross_sq,angular_sq u hu,he,spin_ortho t u v hv,spin_sq t u v hu hv]
  ring

lemma bracket_spin (t : ℝ) (u v w : V) (hu : sq u = 1) (hv : dot v u = 0)
    (hw : dot w u = 0) :
    sq (bracket (spin t u v) (spin t u w)) = 4 * sn t ^ 4 * sq (cross v w) := by
  rw [bracket_sq,cross_sq,cross_sq,spin_sq t u v hu hv,spin_sq t u w hu hw,
    similarity t u v w hu hv]
  ring

#print axioms bracket_angular
#print axioms bracket_spin
end Disk.Axis
