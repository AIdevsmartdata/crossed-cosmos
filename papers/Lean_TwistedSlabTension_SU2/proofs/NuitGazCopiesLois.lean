import NuitBandeAssemblage
import NuitGazCopiesRaccord

/-! All Wilson cuts from the path integration laws. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory

theorem allGlued_of_laws
    (laws : ∀ {X U : Type} [MeasurableSpace X] [MeasurableSpace U]
      (μ : Measure X) (ν : Measure U) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν],
      Path.Laws μ ν) : AllGlued 81 :=
  allGlued_of_sewing (Path.sewing_of laws)

#print axioms allGlued_of_laws
end Tension.Strip
