/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Public
import B2Montage
import B2MiroirOrdre

/-! Conditional theorem. PublicBox is OPEN in the scaling regime.
Makes, Ordered and Final refer to the same Wilson family and table. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {C : Family G} {S : Table C.book}

theorem wilson_bricks (h : C.Makes) (f : Extraction.Order) : BrickControl C f := by
  apply brick_control C f h
  intro Q d fit
  exact ⟨mirrorQ Q d fit, mirrorQ_before Q d fit, stem_mirror C h f Q d fit⟩

/-- Positive vacuum gap from one-box witnesses for a single physical size b.
The mesh indices of these witnesses may depend on the requested periods.
The ordered extraction uses all mesh indices for each retained period. -/
theorem spectrum_of_one_box {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes)
    (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b) (hs : PublicBox C o b) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band (mass b)) = 0 :=
  spectrum_of_public_bricks F makes H hb hs (wilson_bricks makes _)

#print axioms wilson_bricks
#print axioms spectrum_of_one_box
end YM.OSGap
