import NuitCoupeExtension
import NuitCoupeResolution
import NuitDisquePatch
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Disk.Cut Disk.Mode Disk.Quat.Frame
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {K η u Λ B q r : ℝ} {T : Stage} {Q : Rep G81 n} {m : ℕ}

theorem price_from_control (ext : PhysicalExtension) {f : ℝ → ℝ} {P : Disk.Quat.Frame.Field n}
    (disc : Discretization f P m K (η/32)) (hf : Collar.SmoothDisk f)
    (hu : 0 ≤ u) (hK : 1 ≤ K) (hη : 0 < η)
    (hr : Resolution n.val u K (bigK K) η m)
    (hq : Q.path.Bounds Q.clip T.width T.paths Λ)
    (hrow : Fintype.card PlaqAxes * (T.paths * η)^2 ≤ (0.00001:ℝ))
    (hk : bigK K ≤ Real.exp (T.width*m)*η)
    (hs : ∀ (mask : Finset (Site n)) (X : Config G81 n) (s : Signed),
      uniformFaces mask X s (bigK K / (n.val:ℝ)^2) →
      chordCost mask X s ≤ Mode.norm (observed mask X s) + 0.02)
    (hsep : K / (n.val:ℝ)^2 + 8*r ≤ Q.p.threshold) :
    Approximation Q m u r := by
  refine ⟨f,hf,?_⟩
  intro y hy
  obtain ⟨v,hv⟩ := ext hr.range hu hr.core hK disc.matches_ray disc.small hy
  have hp := hv.control disc hr.quad hr.small hK hη hr.step
  refine ⟨v,fun p h => (add_le_add_left (hv.tested_bound p h) _).trans hsep,?_⟩
  exact hp.close (zero_le_one.trans (hK.trans (le_max_left ..))) hr.room hq hη hrow hk (hs _ _)

#print axioms price_from_control
end Disk.Engine.Patch81
