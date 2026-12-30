import NuitHistoireContrat
import NuitRaccord

/-!
The selected family supplies both the gas estimate and the three even
tests. The two remaining hypotheses concern the disk and the gluing
identities of marked Wilson boxes.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem slab_of_geometry (disk : DiskInput) (join : Tension.Strip.AllGlued 81) :
    SlabTension :=
  reduce_to_geometry gasFamilies81_AC disk join

#print axioms gasFamilies81_AC
#print axioms slab_of_geometry
end TwistedSlab
