import NuitCoupeEntiere
import NuitCoupeSpectre
import NuitGazDecalage

/-!
Selected Wilson refinements with both projected tails, the full gap and
two bounds on the spectral tension. All ranks use the unshifted indexing.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem twisted_slab_spectrum : SlabSpectrum :=
  spectrum_of_inputs disk_wilson allGlued81 centers_wilson

#print axioms twisted_slab_spectrum
#print axioms calibrated_slab_tension
#print axioms twisted_slab_tension
#print axioms YM.Copies.C5.boxZ_last
end TwistedSlab
