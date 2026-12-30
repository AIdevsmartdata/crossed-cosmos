import NuitGazSpin
import NuitHistoireSection
import NuitCoupeDiagonale

/-!
Interface to the unrotated bound: every tested face has the
required margin. On a centre box the physical filling is either
very small or locally diagonal in the signed polar field.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM.Wilson YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

def enlarged (n : Side) : Finset (Site n) :=
  Finset.univ.filter fun y => ∃ x ∈ centers n, separation x y ≤ 2

structure Physical (W : Config G81 n) (P : Field n) (m : ℕ) (u K : ℝ) : Prop where
  enlarge : ∀ x ∈ centers n, ∀ y, separation x y ≤ 2 → y ∈ enlarged n
  tested_bound : ∀ p ∈ tested n, G81.chord (faceValue W p) ≤ K/(n.val:ℝ)^2
  scale : ∀ y ∈ enlarged n, ∀ i : PlaqAxes, G81.chord (faceValue W (y,i)) ≤ K/(n.val:ℝ)^2
  cost : (∑ y ∈ enlarged n, ∑ i : PlaqAxes, G81.chord (faceValue W (y,i))^2) ≤
    (∑ p ∈ tested n, defect P p.1 p.2.val.1 p.2.val.2 ^ 2) + 0.01
  regions : ∀ b ∈ centers n,
    (∀ y ∈ Cut.box b (m+2), ∀ i : PlaqAxes, G81.chord (faceValue W (y,i)) ≤ 126000009*u) ∨
    (∃ g : Site n → G81.El, ∀ y ∈ Cut.box b (m+4), ∀ i,
      Lattice.gauge g W (y,i) = diagonal Om (signed b P (y,i)))

def PhysicalExtension : Prop :=
  ∀ {n : Side} {m : ℕ} {u K : ℝ} {P : Field n} {y : Carre.Fine n},
    100000*(m+6) < n.val → 0 ≤ u → 10^12*(n.val:ℝ)^2*u ≤ 1 → 1 ≤ K →
    Matches P → Small P (K/(n.val:ℝ)^2) →
    (∃ v, pass u (Disk.Engine.Patch81.fill y v)) →
    ∃ v, Physical (Disk.Engine.Patch81.fill (flip y) v) P m u K

end Disk.Quat.Frame
