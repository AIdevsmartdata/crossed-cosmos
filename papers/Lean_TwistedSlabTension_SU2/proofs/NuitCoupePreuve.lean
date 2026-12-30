import NuitCoupeBout
import NuitCoupeEchelles
import NuitGazPhysique
import NuitDisqueTemoin

/-!
The actual Wilson sectors enter through the physical history and the final
gluing. The geometry is supplied by a smooth competitor, its mesh estimates
and the sign-compatible exterior extension.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Disk Disk.Quat.Frame
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

theorem twisted_slab_tension : SlabTension := by
  refine slab_of_two physicalExtension ?_
  intro f hf
  have h : AtScale f := by
    intro a K η δ _ hs n m hn hr hw
    exact candidate hf hs n m hn hr hw
  exact h.candidates hf

#print axioms twisted_slab_tension
end TwistedSlab
