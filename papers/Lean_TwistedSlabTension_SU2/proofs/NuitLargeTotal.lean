import NuitAireTotal
import NuitLargeDFamily

/-!
Large B, all ranks. This is a qualitative upper bound on the same
Wilson trajectories that have the positive disk lower bound.
No asymptotic rate on the upper side is claimed.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem twisted_slab_thin_doublet : ThinDoublet :=
  thin_of_inputs disk_wilson allGlued81 centers_wilson

#print axioms twisted_slab_tension
#print axioms twisted_slab_spectrum
#print axioms twisted_slab_with_loops
#print axioms twisted_slab_thin_doublet

end TwistedSlab
