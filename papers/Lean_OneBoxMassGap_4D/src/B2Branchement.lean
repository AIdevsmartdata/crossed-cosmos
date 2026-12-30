/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.

The thirteen Wightman clauses and their proof below are adapted from
OpenAI-YM-20261028, revision 3456e5e75cf8d4cd558955a5c7638fba2d68f464,
YM/Nonperturbative/HeadlineSpec.lean and YM/Nonperturbative/Headlines.lean.
Keep the upstream notices.
-/
import B2Choix

/-! Conditional bridge, using only the lower part of the engine.
The full continuum theorem and the one-box bound are NOT proved here.
The predicate extra can retain all remaining conclusions, with their own
auxiliaries, for this same family C, order o.refine g, table S and final F. -/
set_option autoImplicit false
noncomputable section
namespace YM.OSGap.Bridge
open Function Set Filter Metric MeasureTheory Spec Boundary Mink Extraction
open scoped Topology BigOperators InnerProductSpace

variable {G : Gauge} {C : Family G} {S : Table C.book}

/-- Selected-phase conditions with the precise field, momentum and translation
operators that occur in the spectral conclusion. -/
structure WightmanClauses (A : Wightman S) (W : Surface S) : Prop where
  norm : ‖A.operators.vacuum‖ = 1
  dense : Dense (A.operators.domain : Set A.operators.H)
  cyclic : A.operators.domain = Submodule.span ℂ (Set.range A.operators.vector)
  tempered (x : S.Union) (v : A.operators.domain) :
    Continuous (fun f => (A.operators.field x f v).val)
  adjoints (x : S.Union) (f : Test4) (v w : A.operators.domain) :
    inner ℂ (A.operators.field x f v).val w.val =
      inner ℂ v.val (A.operators.field (A.J x) (Probe.bar f) w).val
  moments (b : Sentence S) : inner ℂ A.operators.vacuum (A.operators.vector b) = W.expect b
  positive : W.wordsPositive A.J
  localFields (x y : S.Union) (f g : Test4) (spacelike : Fields.causal f g)
      (v : A.operators.domain) :
    A.operators.field x f (A.operators.field y g v) = A.operators.field y g (A.operators.field x f v)
  symmetries : Symmetries A.spin A.action
  strong (v : A.operators.H) : Continuous (fun g => A.action.V g v)
  spectral : A.action.orbit.Spectrum A.momentum
  forward : A.momentum.region Mink.coneᶜ = 0
  unique (v : A.operators.H) : (∀ x, A.action.orbit.translation x v = v) →
    ∃ z : ℂ, z • A.operators.vacuum = v


theorem chosen_clauses {p : Extraction.Order} (F : Final C p S) :
    WightmanClauses F.action F.A.world := by
  let H := F.realization.qt
  exact ⟨H.total.norm, H.total.everywhere, H.total.cyclic, H.total.temperate, H.adj, H.meets,
    F.action.operators.sees F.A.world H.meets F.action.J H.adj, H.localPairs,
    H.covariance, F.action.action.strong, H.spectral, H.forward, H.unique⟩

/-- Characterise the weakest period hypothesis for the choice of a
subsequence carrying PublicBox. -/
theorem cofinal_iff {b : ℕ} :
    CofinalBox C b ↔ ∃ o : Extraction.Order, PublicBox C o b := by
  refine ⟨choose_periods, ?_⟩
  rintro ⟨o,h⟩
  by_contra hn
  have he : ∀ᶠ p in atTop, ¬ (∃ᶠ j in atTop, Box C b j p) :=
    not_frequently.mp hn
  obtain ⟨i,hi,hi'⟩ := (h.and (o.per.cofinal.eventually he)).exists
  exact hi' hi

/-- This is the projection of continuum_with_position_tests at C onto
the fields relevant to the gap, retaining all other clauses under extra.
C is fixed before requesting the period order. -/
def Construction (C : Family G) (γ : ℝ)
    (extra : ∀ (o g : Extraction.Order) (S : Table C.book), Final C (o.refine g) S → Prop) : Prop :=
  C.path.levels.clock.kernel.penalty = γ ∧
  ∀ o : Extraction.Order, ∃ (g : Extraction.Order) (S : Table C.book)
    (F : Final C (o.refine g) S),
    (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F

/-- No separate Makes or calibration input is needed. The two contours,
all fields of the chosen theory and the mass bound refer to one final F. -/
theorem from_construction {γ : ℝ}
    {extra : ∀ (o g : Extraction.Order) (S : Table C.book), Final C (o.refine g) S → Prop}
    (construction : Construction C γ extra) {b : ℕ+} (test : CofinalBox C b.val) :
    C.path.levels.clock.kernel.penalty = γ ∧ C.Makes ∧ Calibrated C ∧
      ∃ (o g : Extraction.Order) (S : Table C.book) (F : Final C (o.refine g) S),
        PublicBox C o b.val ∧
        (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F ∧
        F.B.From S ∧ F.A.From (F.α.ensemble F.α.atPoint) ∧
        WightmanClauses F.action F.A.world ∧
        (∀ x : F.action.operators.H, F.action.momentum.region zero x =
          inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
        F.action.momentum.region (band (mass b.val)) = 0 := by
  obtain ⟨o,ho⟩ := choose_periods test
  obtain ⟨g,S,F,H,P⟩ := construction.2 o
  exact ⟨construction.1,F.room.cutoff,F.calibration,o,g,S,F,ho,H,P,
    F.realization.allWorld,F.realization.chosen,chosen_clauses F,
    spectrum_of_one_box F F.room.cutoff H b.property ho⟩

#print axioms chosen_clauses
#print axioms cofinal_iff
#print axioms from_construction
end YM.OSGap.Bridge

