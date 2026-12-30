import NuitDisqueAngle
import NuitDisqueCoordonnees

/-!
The quaternion map on each angular chart and its short derivatives.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Real Axis
open scoped Topology
set_option maxHeartbeats 650000

def imaginary : V →L[ℝ] Q :=
  (show V →ₗ[ℝ] Q from {
    toFun := imag
    map_add' := by intro x y; ext <;> simp [imag]
    map_smul' := by intro c x; ext <;> simp [imag]
  }).toContinuousLinearMap

lemma pose_sum (t : ℝ) (u : V) :
    pose t u = cs t • (1:Q) + sn t • imaginary u := by
  change _ = _ + sn t • imag u
  rw [show (1:Q) = ⟨1,0,0,0⟩ from rfl]
  ext <;> simp [pose,imag]

lemma pose_deriv (u : V) (t : ℝ) :
    HasDerivAt (fun s => pose s u) (velocity t u) t := by
  simp_rw [pose_sum]
  convert! ((cs_deriv t).smul_const (1:Q)).add ((sn_deriv t).smul_const (imaginary u)) using 1
  change _ = _ + _ • imag u
  rw [show (1:Q) = ⟨1,0,0,0⟩ from rfl]
  ext <;> simp [velocity,imag]

lemma pose_deriv_short (t : ℝ) {a : ℝ → V} {u : V} {x : ℝ}
    (h : HasDerivAt a u x) :
    HasDerivAt (fun s => pose t (a s)) (sn t • imag u) x := by
  simp_rw [pose_sum]
  exact ((imaginary.hasFDerivAt.comp_hasDerivAt x h).const_smul (sn t)).const_add (cs t • (1:Q))

lemma q_smooth : ContDiff ℝ 1 (Function.uncurry q) := by
  refine contDiff_pi.mpr fun i => ?_
  have hd : ContDiff ℝ 1 (fun p : ℝ × ℝ => den p.1 p.2) := by
    unfold den c cs
    fun_prop
  have hr : ContDiff ℝ 1 (fun p : ℝ × ℝ => raw p.1 p.2 i) := by
    fin_cases i <;> simp [raw,sn,cs] <;> fun_prop
  exact hr.div (hd.sqrt (fun _ => (den_pos _ _).ne'))
    (fun _ => (Real.sqrt_pos.mpr (den_pos _ _)).ne')

def frame (b : Bool) (x : Space) := pose (angle b x.2) (q x.1.1 x.1.2)

lemma frame_norm (b : Bool) (x : Space) : ‖frame b x‖ = 1 :=
  pose_norm _ _ (q_sq _ _)

lemma frame_smooth (b : Bool) {x : Space} (hz : side b x.2 ∈ Complex.slitPlane) :
    ContDiffAt ℝ 1 (frame b) x := by
  have ha := (angle_smooth b hz).comp x contDiffAt_snd
  have hc : ContDiffAt ℝ 1 (fun p : Space => cs (angle b p.2)) x := by
    unfold cs
    exact (contDiffAt_const.mul ha).cos
  have hs : ContDiffAt ℝ 1 (fun p : Space => sn (angle b p.2)) x := by
    unfold sn
    exact (contDiffAt_const.mul ha).sin
  have hq : ContDiffAt ℝ 1 (fun p : Space => imaginary (q p.1.1 p.1.2)) x :=
    (imaginary.contDiff.comp (q_smooth.comp contDiff_fst)).contDiffAt
  unfold frame
  simp_rw [pose_sum]
  exact (hc.smul contDiffAt_const).add (hs.smul hq)

#print axioms frame_smooth
end Disk.Quat
