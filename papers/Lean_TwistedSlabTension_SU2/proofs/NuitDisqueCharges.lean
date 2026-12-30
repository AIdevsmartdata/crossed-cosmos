import NuitDisquePatch
import NuitDisqueBilan

/-!
Stability of the physical core from a smooth extension.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut Patch81
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000

variable {n : Side} {u Z q B Λ : ℝ} {Q : Rep G81 n} {m : ℕ} {T : Stage}

def Charges.stable (h : Charges T Q B Z q m Λ) (hb : 1 ≤ 81*B)
    (A : Action n) (hut : u ≤ Q.p.threshold)
    (ha : ∀ U, A.L U = ∑ x ∈ centers n, Cut.loc Q m x U)
    (he : Approximation Q m u ((81*B)^3)⁻¹) :
    Collar.Stable (A.D u Q.p.threshold hut) B 1 ((81*B)^3)⁻¹ :=
  (h.cost hb).stable A hut ha he

#print axioms Charges.stable
end Disk.Engine
