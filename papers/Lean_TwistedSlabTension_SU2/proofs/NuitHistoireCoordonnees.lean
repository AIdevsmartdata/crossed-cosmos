import NuitHistoireAssemblage
import NuitHistoirePassage
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 250000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark} {u t : ℝ} {hut : u ≤ t}

theorem coordinates (A : Action n) (hn : 12000 < n.val) (hc : Central)
    (u t : ℝ) (hut : u ≤ t) (a : Bool) (r : Remainder n E) (v : Cores n E) (i : ↥E) :
    (A.D u t hut).localValue a (coord n i (assembled hn a r v)) =
    (A.D u t hut).value a ((A.D u t hut).collar a (collar0 hn r i)) (v i) := by
  obtain ⟨g,hg⟩ := assembled_eq A hn u t hut a r v i
  exact ((same_coord A (lower hn) hc u t hut hg).read a).symm

#print axioms coordinates
end Disk.Engine.Patch81
