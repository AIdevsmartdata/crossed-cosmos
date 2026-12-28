import WeakSpatialGap.Exchange
import WeakSpatialGap.Assembly
import WeakSpatialGap.AnyDimension

/-!
# The final theorems, without hypothesis

`crossRatio_of_small` (exchange) and `hasGap_of_crossRatio` (gap) together prove the three
statements of `WeakSpatialGap/Statement.lean`.
-/

open MeasureTheory WeakSpatial

namespace UniformGapTorus

theorem exchangeIneq : ExchangeIneq := fun _ _ _ _ _ _ _ μ _ _ _ _ _ _ _ M D hD r s hr hs δ hδ h1 h2 =>
  crossRatio_of_small μ M D hD r s hr hs δ hδ h1 h2

/-- Statement 3: explicit constants, both kernels. -/
theorem explicitGap : ExplicitGap := explicitGap_of_exchangeIneq exchangeIneq

/-- Statement 1: temporal gauge. -/
theorem uniformGap : UniformGap := uniformGap_of_explicit explicitGap

/-- Statement 2: the links in the time direction are integrated. -/
theorem uniformGapWilson : UniformGapWilson := uniformGapWilson_of_explicit explicitGap

/-- The same in every space-time dimension `n + 1`, with explicit constants
(statement in `WeakSpatialGap/StatementAnyDimension.lean`). -/
theorem _root_.UniformGapDim.explicitGapDim : UniformGapDim.ExplicitGapDim :=
  UniformGapDim.explicitGapDim_of_exchangeIneq exchangeIneq

end UniformGapTorus

#print axioms WeakSpatial.crossRatio_of_small
#print axioms UniformGapTorus.explicitGap
#print axioms UniformGapTorus.uniformGap
#print axioms UniformGapTorus.uniformGapWilson
#print axioms UniformGapDim.explicitGapDim
