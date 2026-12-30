import NuitFinale
import NuitGazCopiesLois
import NuitBandeEntiere

/-! The Wilson gluing and spectral realization are unconditional.
The remaining input is the physical disk construction. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem allGlued81 : Tension.Strip.AllGlued 81 :=
  Tension.Strip.allGlued_of_laws Tension.Strip.Path.laws

theorem slab_of_disk (disk : DiskInput) : SlabTension :=
  slab_of_geometry disk allGlued81

#print axioms allGlued81
#print axioms slab_of_disk
end TwistedSlab
