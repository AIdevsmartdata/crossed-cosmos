import WeakSpatialGap.TorusGaps

/-!
# Gap, file 8: the gaps, given the exchange inequality
-/

open MeasureTheory WeakSpatial

universe u

namespace UniformGapTorus

theorem explicitGap_of_exchangeIneq (h : ExchangeIneq) : ExplicitGap :=
  explicitGap_of_exchange (torusExchange_of_exchangeIneq h)

theorem uniformGap_of_exchangeIneq (h : ExchangeIneq) : UniformGap ∧ UniformGapWilson :=
  ⟨uniformGap_of_explicit (explicitGap_of_exchangeIneq h),
    uniformGapWilson_of_explicit (explicitGap_of_exchangeIneq h)⟩

end UniformGapTorus

#print axioms WeakSpatial.hasGap_of_crossRatio
#print axioms UniformGapTorus.explicitGap_of_exchangeIneq
#print axioms UniformGapTorus.uniformGap_of_exchangeIneq
