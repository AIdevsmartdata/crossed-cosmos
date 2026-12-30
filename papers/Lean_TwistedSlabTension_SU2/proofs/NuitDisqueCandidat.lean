import NuitDisqueContinu
import NuitDisqueGrille

/-!
Per-site estimates before summation over the physical mask.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000

variable {n : Side}

structure Candidate (f : ℝ → ℝ) (P : Field n) (m : ℕ) (K η : ℝ) : Prop where
  matches_ray : Matches P
  small : Small P (K/(n.val:ℝ)^2)
  cost : ∀ x ∈ Disk.Engine.Patch81.body n,
    (∑ p : PlaqAxes, defect P x p.val.1 p.val.2 ^ 2) ≤
      ((n.val:ℝ)⁻¹)^4 * (fieldCost f (long x 0,long x 1)
        (((x 0).val:ℝ)/n.val,((x 1).val:ℝ)/n.val) + 0.001)
  smooth : ∀ x ∈ centers n, Nonempty (SmoothPatch P x m K η)

def Candidates (f : ℝ → ℝ) :=
  ∃ K : ℝ, 1 ≤ K ∧ ∀ η : ℝ, 0 < η →
    ∃ (ρ : ℝ) (N : ℕ), 0 < ρ ∧ ∀ (n : Side) (m : ℕ),
      N ≤ n.val → 4 ∣ n.val → (m:ℝ) ≤ ρ*n.val →
      ∃ P : Field n, Candidate f P m K η

#print axioms Candidates
end Disk.Quat.Frame
