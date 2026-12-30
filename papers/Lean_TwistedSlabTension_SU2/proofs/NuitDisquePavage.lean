import NuitGazSpinCadre
import NuitGazCoordonneesBorne
import NuitDisqueBranche
import NuitDisqueLiaison
import NuitDisqueCote

/-!
The actual polar field. It is defined on the entire torus. The
calculation on each patch uses the unwrapped short coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

def transversePoint (x : Site n) : ℂ := ⟨long x 0,long x 1⟩

lemma transverse_norm (x : Site n) : ‖transversePoint x‖ = rho x := by
  simp [transversePoint,Complex.norm_def,Complex.normSq_apply,rho,pow_two]

def initial (x : Site n) :=
  rotor (angle false (transversePoint x)) (((x 0).val:ℝ)/n.val) (((x 1).val:ℝ)/n.val)

def physical (f : ℝ → ℝ) : Field n := fun e =>
  bond (f (rho e.1)) (ray e) (initial e.1) (vac e) (initial (e.1+step e.2))

def gauge (b x : Site n) := H b x * (initial x)⁻¹

def smoothLink (f : ℝ → ℝ) (b : Site n) (j : Patch) : Field n := fun e =>
  (model f j).link (coords b e.1) (direction e.2) (n.val:ℝ)⁻¹

lemma physical_matches {f : ℝ → ℝ} (hf : Collar.SmoothDisk f) :
    Matches (physical f : Field n) := by
  intro e _ he
  have hh : Profile.radius ≤ rho e.1 := he
  rw [physical,(null_exterior hf hh).1]
  exact bond_one _ _ _ _ (center_comm _)

lemma initial_shift (b x : Site n) :
    rotor (angle false (transversePoint x)) (coords b x).1.1 (coords b x).1.2 =
      H b x * initial x * (H b x)⁻¹ := by
  rw [conjH]
  exact rotor_shift _ _ _ gi gj rfl rfl _ _

def turnAt (j : Bool) (x : Space) := rotor (angle j x.2) x.1.1 x.1.2

lemma turn_shift (j : Bool) (b x : Site n) (hz : (transversePoint x).im ≠ 0) :
    turnAt j (coords b x) = Quat.sign j (transversePoint x) *
      (H b x * initial x * (H b x)⁻¹) :=
  (rotor_angle j hz _ _).trans (congrArg (Quat.sign j (transversePoint x) * ·)
    (initial_shift b x))

lemma smooth_trivial (f : ℝ → ℝ) (b : Site n) (e : Bond n) :
    smoothLink f b none e = 1 := by
  unfold smoothLink Model.link Model.raw
  simp only [model,zero_smul,add_zero]
  exact unit_id 1

lemma smooth_actual (f : ℝ → ℝ) (j : Bool) (b x : Site n) (i : Fin 4)
    (he : coords b (x+step i) = slide (coords b x) (direction i) (n.val:ℝ)⁻¹) :
    smoothLink f b (some j) (x,i) =
      interpolate (f (rho x)) ((turnAt j (coords b x))⁻¹ * turnAt j (coords b (x+step i))) := by
  rw [← transverse_norm,he]
  rfl

#print axioms physical_matches
#print axioms smooth_actual
end Disk.Quat.Frame
