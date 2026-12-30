import NuitHistoireCadre
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 90000
set_option maxRecDepth 2500
variable {n : Side} {y z : Carre.Fine n} {u t : ℝ} {hut : u ≤ t}

variable {g : Site n → G81.El}

def replaceLink (g : Site n → G81.El) (y z : Carre.Fine n) (e : Slot n) :=
  Carre.linkChange (label y e) (label z e) (g e.val.1) (g (e.val.1 + step e.val.2))⁻¹

def replaceAll (g : Site n → G81.El) (y z : Carre.Fine n) (v : V n) : V n :=
  fun i => replaceLink g y z i.1 (fun a => v (i.1,a)) i.2

namespace FrameMatch
variable (h : FrameMatch g y z) (hn : 4000 < n.val)
include h hn

lemma on_slot (e : Slot n) :
    proj Om (g e.val.1) * cls Om (label y e) * proj Om ((g (e.val.1 + step e.val.2))⁻¹) =
      cls Om (label z e) := by
  rw [label,label,section_eq,section_eq]
  have he := h.fibre e (free_interior hn e.property)
  simpa only [Lattice.gauge,map_mul] using he

#print axioms on_slot
end FrameMatch
end Disk.Engine.Patch81
