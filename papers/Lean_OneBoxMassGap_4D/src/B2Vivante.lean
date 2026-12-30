/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import YM.Nonperturbative.HeadlineSpec

/-! The centered trace creates a nonzero state in the selected theory.
This uses only the public trace clauses, independently of any box estimate. -/
set_option autoImplicit false
noncomputable section
namespace YM.Nonperturbative
open Boundary TraceExtension Filter MeasureTheory
open scoped Topology InnerProductSpace
universe u v
variable {G : Gauge} {C : Family G} {p : Extraction.Order} {S : Table C.book}
  {F : Spec.Final C p S}

/-- Some smearing of the selected centered trace excites the vacuum.
If all such vectors vanished, every probe-weighted spectral measure would
vanish, contradicting the strictly positive short-distance coefficient. -/
theorem live_trace (h : Headline.TraceExclusions.{u,v} F) :
    ∃ φ : Probe E4, excitation F.action.operators (pinned F) φ ≠ 0 ∧
      inner ℂ F.action.operators.vacuum (excitation F.action.operators (pinned F) φ) = 0 := by
  by_contra hnone
  have vanish (φ : Probe E4) : excitation F.action.operators (pinned F) φ = 0 := by
    by_contra hn
    exact hnone ⟨φ, hn, h.centered φ⟩
  obtain ⟨μ, hμ, _⟩ := traceSpectrum_exists F
  have hz : μ = 0 := by
    apply weights_injective
    intro φ
    rw [← hμ.core φ, vanish φ]
    ext A hA
    rw [withDensity_apply _ hA]
    simp only [Measure.restrict_zero, lintegral_zero_measure]
    exact (F.action.momentum.null_pair hA _).mpr (map_zero _)
  subst μ
  have he : (Trace.Verse.award G : ℂ) = 0 := by
    refine tendsto_nhds_unique h.shortDistance (tendsto_const_nhds.congr' ?_)
    filter_upwards [self_mem_nhdsWithin] with s hs
    rw [hμ.laplace s hs, OS.Semigroup.transform, measureReal_def,
      withDensity_apply _ MeasurableSet.univ]
    simp
  exact h.positive.ne' (Complex.ofReal_eq_zero.mp he)

/-- The selected Hilbert space contains a nonzero vector orthogonal to its vacuum. -/
theorem live_vacuum (h : Headline.TraceExclusions.{u,v} F) :
    ∃ y : F.action.operators.H, y ≠ 0 ∧ inner ℂ F.action.operators.vacuum y = 0 := by
  obtain ⟨φ, hn, ho⟩ := live_trace h
  exact ⟨excitation F.action.operators (pinned F) φ, hn, ho⟩

#print axioms YM.Nonperturbative.live_trace
#print axioms YM.Nonperturbative.live_vacuum
end YM.Nonperturbative
