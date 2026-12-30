/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Final

/-! Picking an order before reconstruction. A diagonal cofinal in both
indices would not suffice. The order of the two frequent quantifiers matters. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {C : Family G} {S : Table C.book}

def CofinalBox (C : Family G) (b : ℕ) :=
  ∃ᶠ p in atTop, ∃ᶠ j in atTop, Box C b j p

theorem choose_periods {b : ℕ} (h : CofinalBox C b) :
    ∃ o : Extraction.Order, PublicBox C o b := by
  obtain ⟨p,hp,H⟩ := extraction_of_frequently_atTop h
  exact ⟨⟨.full,⟨p,hp⟩⟩, Eventually.of_forall H⟩

/-- The extra assertion may record any further properties delivered by
the chosen extraction. No change of the theory or its observables. -/
theorem exists_gap_of_cofinal
    (makes : C.Makes)
    (extra : ∀ (o g : Extraction.Order) (S : Table C.book), Final C (o.refine g) S → Prop)
    (construction : ∀ o : Extraction.Order, ∃ (g : Extraction.Order) (S : Table C.book)
      (F : Final C (o.refine g) S),
      (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F)
    {b : ℕ} (hb : 0 < b) (test : CofinalBox C b) :
    ∃ (o g : Extraction.Order) (S : Table C.book) (F : Final C (o.refine g) S),
      (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F ∧
      (∀ x : F.action.operators.H, F.action.momentum.region zero x =
        inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
      F.action.momentum.region (band (mass b)) = 0 := by
  obtain ⟨o,ho⟩ := choose_periods test
  obtain ⟨g,S,F,H,P⟩ := construction o
  exact ⟨o,g,S,F,H,P,spectrum_of_one_box F makes H hb ho⟩

theorem diagonal_fails :
    (∀ n : ℕ, ∃ j p : ℕ, n ≤ j ∧ n ≤ p ∧ j = p) ∧
    ¬ (∃ᶠ p : ℕ in atTop, ∃ᶠ j : ℕ in atTop, j = p) := by
  refine ⟨fun n => ⟨n,n,le_rfl,le_rfl,rfl⟩,fun h => ?_⟩
  obtain ⟨p,hp⟩ := h.exists
  obtain ⟨j,hj,hjp⟩ := (hp.and_eventually (eventually_gt_atTop p)).exists
  exact hjp.ne' hj

#print axioms choose_periods
#print axioms exists_gap_of_cofinal
#print axioms diagonal_fails
end YM.OSGap
