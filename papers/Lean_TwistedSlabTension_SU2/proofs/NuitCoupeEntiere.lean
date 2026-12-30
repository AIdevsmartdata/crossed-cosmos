import NuitCoupeHistoire
import NuitCoupeCentre
import NuitCoupePreuve

/-!
Physical Wilson slab, on every rank of the unshifted sequence. The
eventual bounds use the disk. The first ranks use the sum over centers.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Disk Disk.Quat.Frame
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192

theorem disk_wilson : DiskInput := by
  obtain ⟨f,hf⟩ := Disk.Axis.competitor
  have hs : Collar.SmoothDisk f := hf
  have h : AtScale f := by
    intro a K η δ _ hp n m hn hr hw
    exact candidate hs hp n m hn hr hw
  exact disk_of_profile physicalExtension hs ((h.candidates hs).ready hs)

theorem calibrated_slab_tension : SlabProfile :=
  profile_of_inputs disk_wilson allGlued81 centers_wilson

theorem twisted_slab_all_ranks : SlabTension :=
  profile_implies_slab calibrated_slab_tension

#print axioms disk_wilson
#print axioms calibrated_slab_tension
#print axioms twisted_slab_all_ranks
end TwistedSlab
