/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import WeakSpatialGap.Statement
import WeakSpatialGap.StatementAnyDimension

/-!
# Constants of order 1/β: the statements alone

Same kernels and same definition of `Gap` as in `WeakSpatialGap/Statement.lean` (three space-time dimensions) and
`WeakSpatialGap/StatementAnyDimension.lean` (`n + 1` dimensions). Only the constants change: there `b₀` and `m` are of
order `e^{-2β}`, here they are of order `1/β` when `β` is large. This file proves nothing.

Read this before the statements.
* The coupling `β` of the plaquettes that contain the time direction is arbitrary. The coupling `b` of
  the plaquettes inside a time slice is SMALL: `|b| ≤ c / max(1, β)`. So the theory is strongly
  anisotropic. For `b = β` the statements only cover a small `β` (`β ≤ 1/21600` in dimension three),
  where such results are classical.
* The lattice spacing is fixed. There is no continuum limit. **This is not the Clay problem.**
* The slice is a periodic box of any size; the constants do not depend on its sides.
* The constants are explicit but far from the best ones.
-/

noncomputable section

namespace UniformGapTorus

/-- **Three space-time dimensions.** For every `β ≥ 0`, every `|b| ≤ 1 / (21600 · max(1, β))` and
every periodic rectangle `L₁ × L₂`, the transfer operator in temporal gauge and the transfer operator
of the lattice (links in the time direction integrated) both have the gap `log 2 / (60 · max(1, β))`. -/
def LinearGap : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ b : ℝ, |b| ≤ 1 / (21600 * max 1 β) →
    ∀ L₁ L₂ : ℕ, 1 ≤ L₁ → 1 ≤ L₂ →
      Gap (temporalKernel β b L₁ L₂) (Real.log 2 / (60 * max 1 β)) ∧
      Gap (wilsonKernel β b L₁ L₂) (Real.log 2 / (60 * max 1 β))

end UniformGapTorus

namespace UniformGapDim

/-- **`n + 1` space-time dimensions, `n ≥ 1`.** For every `β ≥ 0`, every
`|b| ≤ 1 / (1440 (2n - 1) (n + 3) · max(1, β))` and every periodic box with `n` axes, both transfer
operators have the gap `log 2 / (12 (n + 3) · max(1, β))`. The case `n = 2` has the constants of
`UniformGapTorus.LinearGap`. In four space-time dimensions (`n = 3`) the constants are `43200` and
`72`. For `n = 1` there is no plaquette inside a slice, and `b` plays no role. -/
def LinearGapDim : Prop :=
  ∀ n : ℕ, 1 ≤ n → ∀ β : ℝ, 0 ≤ β →
    ∀ b : ℝ, |b| ≤ 1 / (1440 * (2 * (n : ℝ) - 1) * ((n : ℝ) + 3) * max 1 β) →
      ∀ L : Fin n → ℕ, (∀ i, 1 ≤ L i) →
        Gap (temporalKernel β b L) (Real.log 2 / (12 * ((n : ℝ) + 3) * max 1 β)) ∧
        Gap (wilsonKernel β b L) (Real.log 2 / (12 * ((n : ℝ) + 3) * max 1 β))

end UniformGapDim
