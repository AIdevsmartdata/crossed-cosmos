import NuitCoupeFinale
import NuitCoupeCandidat

/-!
The choice of the smooth competitor is made before taking B large.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Disk Disk.Engine Disk.Quat.Frame
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

theorem slab_of_two (ext : PhysicalExtension)
    (cand : ∀ f : ℝ → ℝ, Collar.SmoothDisk f → Candidates f) : SlabTension := by
  obtain ⟨f, hf⟩ := Disk.Axis.competitor
  have hs : Collar.SmoothDisk f := hf
  exact slab_of_profile ext hs ((cand f hs).ready hs)

#print axioms slab_of_two
end TwistedSlab
