/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.

This file copies the conclusion for a fixed order in B2Temoin and appends
a bounded energy interval with nonzero projection on the same realization.
The construction clauses are adapted from OpenAI-YM-20261028, revision
3456e5e75cf8d4cd558955a5c7638fba2d68f464, Construction.lean.
-/
import B2Periodes
import B2Vivante
import B2BandeFinie

set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 4096
noncomputable section
namespace YM.Nonperturbative.Headline
open Spec OPE.Orbits
open scoped InnerProductSpace
universe u v

/-- All the same witnesses, with both a lower exclusion and a finite
positive-energy interval whose projection is nonzero. -/
def WithFiniteGap {G : Gauge} (hG : G.Simple) {γ : ℝ} (hγ : 0 < γ)
    (p : Extraction.Order) (b : ℕ+) : Prop :=
  let C := (Independent.fundedRun hG hγ).family
  C.path.levels.clock.kernel.penalty = γ ∧ C.Makes ∧
    YangMills.WilsonRegularity (YangMills.wilsonFamily (g := publicGauge G) C) ∧
    ∃ (q : Extraction.Order) (S : Table C.book)
      (F : Final C (p.refine q) S) (L : EveryPhase.Almanac F)
      (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)
      (M : Contacts.Devices F.sector.derivatives) (X : Climb.Scaling S),
      (YangMills.hierarchy (g := publicGauge G) F Q).Properties (p.refine q).per ∧
      (YangMills.hierarchy (g := publicGauge G) F Q).Contacts ∧
      (Extraction.Order.mk Extraction.Sequence.full (p.refine q).per).Ordered C S ∧
      FullVolume.PositionsUV C Extraction.Sequence.full ∧
      Spec.Calibrated C ∧ Independent.Core.{u,v} hG F L Q ∧ Reconstruction F L ∧
      (∀ i, (YangMills.view (L.actors i)).Axioms) ∧
      SeparatedOPE F Q ∧ NestedOPE F Q ∧
      TraceExclusions.{u,v} F ∧ M.basis = Q.port ∧ Contacts.Solstice.MultipleLight F M ∧
      Nonempty (Contacts.Transport.SystemBasis M) ∧ Nonempty (Contacts.Solstice.Thresholds M) ∧
      Pert.FirstExtension F X ∧ Pert.Position.FourMeters F X ∧
      (∀ x : F.action.operators.H, F.action.momentum.region OSGap.zero x =
        inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
      F.action.momentum.region (OSGap.band (OSGap.mass b.val)) = 0 ∧
      ∃ n : ℕ, OSGap.mass b.val ≤ (n : ℝ) ∧
        F.action.momentum.region (OSGap.slab (OSGap.mass b.val) n) ≠ 0

theorem finite_of_box_gap {G : Gauge} {hG : G.Simple} {γ : ℝ} {hγ : 0 < γ}
    {o : Extraction.Order} {b : ℕ+} (h : WithBoxGap.{u,v} hG hγ o b) :
    WithFiniteGap.{u,v} hG hγ o b := by
  obtain ⟨penalty, makes, regular, q, S, F, L, Q, M, X, props, contacts,
    ordered, uv, cal, core, recn, axioms, ope, nested, trace, same, multi,
    basis, thresholds, first, four, hz, hb⟩ := h
  exact ⟨penalty, makes, regular, q, S, F, L, Q, M, X, props, contacts,
    ordered, uv, cal, core, recn, axioms, ope, nested, trace, same, multi,
    basis, thresholds, first, four, hz, hb,
    OSGap.finite_upper_band F hz hb (live_vacuum trace)⟩

end YM.Nonperturbative.Headline
namespace YM.Nonperturbative
universe u v

theorem funded_box_finite {G : Gauge} (hG : G.Simple) {γ : ℝ} (hγ : 0 < γ)
    (o : Extraction.Order) (b : ℕ+)
    (ht : OSGap.PublicBox (Independent.fundedRun hG hγ).family o b.val) :
    Headline.WithFiniteGap.{u,v} hG hγ o b :=
  Headline.finite_of_box_gap (funded_box.{u,v} hG hγ o b ht)

/-- Two nested cofinalities on the single funded family suffice.
The partition inequality itself is an open hypothesis. -/
theorem funded_box_finite_cofinal {G : Gauge} (hG : G.Simple) {γ : ℝ} (hγ : 0 < γ)
    (b : ℕ+) (ht : OSGap.PeriodTests (Independent.fundedRun hG hγ).family b.val) :
    ∃ o : Extraction.Order, Headline.WithFiniteGap.{u,v} hG hγ o b := by
  obtain ⟨o,h⟩ := funded_box_cofinal.{u,v} hG hγ b ht
  exact ⟨o, Headline.finite_of_box_gap h⟩

theorem su2_box_finite (b : ℕ+)
    (ht : OSGap.PeriodTests (Independent.fundedRun Examples.SU2.simple
      (show (0:ℝ) < 1 from zero_lt_one)).family b.val) :
    ∃ o : Extraction.Order, Headline.WithFiniteGap.{0,0} Examples.SU2.simple
      (show (0:ℝ) < 1 from zero_lt_one) o b :=
  funded_box_finite_cofinal.{0,0} (γ := 1) Examples.SU2.simple zero_lt_one b ht

#print axioms YM.Nonperturbative.funded_box_finite
#print axioms YM.Nonperturbative.funded_box_finite_cofinal
#print axioms YM.Nonperturbative.su2_box_finite
end YM.Nonperturbative
