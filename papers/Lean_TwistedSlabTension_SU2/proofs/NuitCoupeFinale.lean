import NuitCoupeSommet
import NuitGazFinale

/-!
Physical reduction for the twisted slab. The two remaining geometric
inputs are the exterior extension and the discrete polar filling.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Disk Disk.Engine Disk.Quat.Frame
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

theorem disk_of_profile (ext : PhysicalExtension) {f : ℝ → ℝ}
    (hf : Disk.Collar.SmoothDisk f) (ready : Disk.Quat.Frame.Ready f) : DiskInput :=
  fun s D θ M C k _ hM hC _ => disk81 ext hf ready s D θ M C k hM hC

theorem slab_of_profile (ext : PhysicalExtension) {f : ℝ → ℝ}
    (hf : Disk.Collar.SmoothDisk f) (ready : Disk.Quat.Frame.Ready f) : SlabTension :=
  slab_of_disk (disk_of_profile ext hf ready)

#print axioms disk_of_profile
#print axioms slab_of_profile
end TwistedSlab
