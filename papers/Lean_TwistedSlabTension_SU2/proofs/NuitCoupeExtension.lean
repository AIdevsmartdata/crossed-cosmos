import NuitCoupeInterne
import NuitGazResultat
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM.Wilson YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 620000
set_option maxRecDepth 8192
variable {n : Side} {P : Field n} {b : Site n} {m : ℕ} {K η : ℝ} {W : Config G81 n}

open Disk.Mode
variable {u : ℝ} {f : ℝ → ℝ}

lemma Physical.unrotated (p : Physical W P m u K)
    (a : Discretization f P m K (η/32))
    (hr : 16*K^2 ≤ η*(n.val:ℝ)^2) (hu : 126000009*u ≤ η/(8*(n.val:ℝ)^2)) :
    Unrotated m (centers n) (enlarged n) W f K η := by
  refine ⟨p.enlarge,p.cost.trans ?_,p.scale,?_⟩
  · have hh := a.cost
    linarith only [hh]
  · intro x hx
    rcases p.regions x hx with h|h
    · exact Or.inl (fun y hy i => (h y hy i).trans hu)
    obtain ⟨q⟩ := a.smooth x hx
    exact q.chart h hr

def bigK (K : ℝ) := max K (2*G81.colorScale*K^2)

lemma Physical.control (p : Physical W P m u K)
    (a : Discretization f P m K (η/32))
    (hr : 16*K^2 ≤ η*(n.val:ℝ)^2) (hu : 126000009*u ≤ η/(8*(n.val:ℝ)^2))
    (hK : 1 ≤ K) (hη : 0 < η) (hs : 16*bigK K ≤ n.val*η) :
    LocalControl m (centers n) W f (bigK K) η :=
  (p.unrotated a hr hu).shift ((zero_le_one.trans hK).trans (le_max_left _ _))
    (le_max_left _ _) hη.le (le_max_right _ _) hs

#print axioms Physical.control
end Disk.Quat.Frame
