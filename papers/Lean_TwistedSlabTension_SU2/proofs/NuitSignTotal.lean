import NuitLargeTotal
import NuitSignDTheory
import NuitSignBMarkov

/-! No spectral hypothesis is needed beyond the Wilson setup instantiated here.
The two short directions retain the prescribed magnetic flux. -/
namespace TwistedSlab

theorem twisted_slab_signal : SlabSignal :=
  signal_of_thin twisted_slab_thin_doublet

#print axioms twisted_slab_tension
#print axioms twisted_slab_spectrum
#print axioms twisted_slab_with_loops
#print axioms twisted_slab_thin_doublet
#print axioms twisted_slab_signal
#print axioms Tension.Telegraph.Markov.moment
#print axioms Tension.Telegraph.Markov.semigroup

end TwistedSlab
