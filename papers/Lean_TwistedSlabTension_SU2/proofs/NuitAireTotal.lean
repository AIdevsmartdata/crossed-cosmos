import NuitAireDConclusion
import NuitCoupeTotal

namespace TwistedSlab

theorem twisted_slab_with_loops : SlabWithLoops :=
  spectral_to_loops twisted_slab_spectrum

#print axioms twisted_slab_with_loops
end TwistedSlab
