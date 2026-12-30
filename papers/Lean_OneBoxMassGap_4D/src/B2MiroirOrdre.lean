/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Miroir
import B2Produit

set_option autoImplicit false
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Extraction
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {L : Register G}

lemma pushTime_support (Q : ProbeT L) (t : ℕ) {y : Points Q.n}
    (hy : y ∈ tsupport (pushTime Q t).f) : y + -offset4 Q.n t ∈ tsupport Q.f := by
  let k := offset4 Q.n t
  have hc : Continuous (fun z : Points Q.n => z + -k) :=
    continuous_id.add continuous_const
  exact tsupport_comp_subset_preimage Q.f hc hy

lemma pushTime_low (Q : ProbeT L) (t : ℕ) :
    ∀ x ∈ tsupport (pushTime Q t).f, ∀ i, (t:ℝ) < x i timeAxis := by
  intro x hx i
  have hp := Q.past _ (pushTime_support Q t hx) i
  change 0 < x i timeAxis + -((t:ℝ) • basis timeAxis) timeAxis at hp
  simp at hp
  linarith

lemma fits_pushTime (Q : ProbeT L) (d : ℕ) (h : fits Q d) (t : ℕ) :
    fits (pushTime Q t) (d+t) := by
  intro x hx i
  have hp := h _ (pushTime_support Q t hx) i
  change x i timeAxis + -((t:ℝ) • basis timeAxis) timeAxis < (d:ℝ) at hp
  simp at hp
  push_cast
  linarith

lemma before_pushTime (P Q : ProbeT L) (d : ℕ) (h : fits P d) (t : ℕ) :
    Before P (pushTime Q (d+t)) := by
  intro x hx y hy i j
  have hh := h _ hx i
  have hp := pushTime_low Q (d+t) y hy j
  have ht : 0 ≤ (t:ℝ) := by positivity
  push_cast at hp
  linarith

lemma mirrorQ_before (Q : ProbeT L) (d : ℕ) (h : fits Q d) (t : ℕ) :
    Before (mirrorQ Q d h) (pushTime Q (d+t)) :=
  before_pushTime _ Q d (mirrorQ_fits Q d h) t

#print axioms YM.OSGap.mirrorQ_before
end YM.OSGap
