import NuitGazSpin
import NuitDisqueStabilite
import NuitCoupeRayon

/-!
Interface of the polar filling on the torus. The sign field accounts
for the short-coordinate transition functions at the double seam.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000

variable {n : Side}

def circuit (L : Field n) (x : Site n) (i j : Fin 4) :=
  pair L x i j * (pair L x j i)⁻¹

structure SmoothPatch (P : Field n) (b : Site n) (m : ℕ) (K η : ℝ) where
  H : Site n → U
  L : Field n
  z : Fin 4 → Fin 4 → ℍ[ℝ]
  split : ∀ x ∈ Disk.Cut.box b (m+4), ∀ i,
    P (x,i) = (H x)⁻¹ * L (x,i) * spin b (x,i) * H (x+step i)
  link : ∀ x ∈ Disk.Cut.box b (m+4), ∀ i, ‖(L (x,i) : ℍ[ℝ]) - 1‖ ≤ K/n.val
  bound : ∀ i j, i < j → ‖z i j‖ ≤ K/(n.val:ℝ)^2
  small : ∀ x ∈ Disk.Cut.box b (m+4), ∀ i j, i < j →
    ‖(circuit L x i j : ℍ[ℝ]) - 1‖ ≤ K/(n.val:ℝ)^2
  uniform : ∀ x ∈ Disk.Cut.box b (m+4), ∀ i j, i < j →
    ‖(circuit L x i j : ℍ[ℝ]).im - z i j‖ ≤ η/(n.val:ℝ)^2

structure Discretization (f : ℝ → ℝ) (P : Field n) (m : ℕ) (K η : ℝ) : Prop where
  matches_ray : Matches P
  small : Small P (K/(n.val:ℝ)^2)
  cost : (∑ p ∈ tested n, defect P p.1 p.2.val.1 p.2.val.2 ^ 2) ≤
    2 * Disk.Axis.polarEnergy f + 0.01
  smooth : ∀ x ∈ centers n, Nonempty (SmoothPatch P x m K η)

def Ready (f : ℝ → ℝ) :=
  ∃ K : ℝ, 1 ≤ K ∧ ∀ η : ℝ, 0 < η →
    ∃ (ρ : ℝ) (N : ℕ), 0 < ρ ∧ ∀ (n : Side) (m : ℕ),
      N ≤ n.val → 4 ∣ n.val → (m:ℝ) ≤ ρ*n.val →
      ∃ P : Field n, Discretization f P m K η

#print axioms Ready
end Disk.Quat.Frame
