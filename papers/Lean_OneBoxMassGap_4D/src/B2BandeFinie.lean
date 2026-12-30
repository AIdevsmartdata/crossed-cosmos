/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import ProjectionOS

/-! An upper endpoint exists once the vacuum complement is nonzero.
No value of the endpoint, nor a discrete particle pole, is asserted. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Set Spec
open scoped InnerProductSpace
set_option autoImplicit false

def slab (m : ℝ) (n : ℕ) := {p : E4 | m ≤ p timeAxis ∧ p timeAxis ≤ (n : ℝ)}

theorem slab_measurable (m : ℝ) (n : ℕ) : MeasurableSet (slab m n) :=
  (isClosed_le continuous_const Mink.clock_cont).measurableSet.inter
    (isClosed_le Mink.clock_cont continuous_const).measurableSet

variable {G : Gauge} {C : Family G} {f : Extraction.Order} {Z : Table C.book}

theorem finite_upper_band (F : Final C f Z) {m : ℝ}
    (hz : ∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum)
    (hb : F.action.momentum.region (band m) = 0)
    (hl : ∃ y : F.action.operators.H, y ≠ 0 ∧ inner ℂ F.action.operators.vacuum y = 0) :
    ∃ n : ℕ, m ≤ (n : ℝ) ∧ F.action.momentum.region (slab m n) ≠ 0 := by
  obtain ⟨y, hy, hv⟩ := hl
  let Q := F.action.momentum
  let μ := Q.diagonal y
  have hout : μ Mink.coneᶜ = 0 := by
    apply (Q.null_pair Mink.closed_cone.measurableSet.compl y).mpr
    unfold Q
    rw [F.realization.qt.forward]
    rfl
  have hz' : μ zero = 0 := by
    apply (Q.null_pair zero_m y).mpr
    unfold Q
    rw [hz, hv, zero_smul]
  have hb' : μ (band m) = 0 := by
    apply (Q.null_pair (band_m m) y).mpr
    unfold Q
    rw [hb]
    rfl
  by_contra hn
  have hu : μ (⋃ n : ℕ, slab m n) = 0 := by
    apply measure_iUnion_null
    intro n
    by_cases h : m ≤ (n : ℝ)
    · have he : Q.region (slab m n) = 0 := by
        by_contra ne
        exact hn ⟨n,h,ne⟩
      apply (Q.null_pair (slab_measurable m n) y).mpr
      rw [he]
      rfl
    · have he : slab m n = ∅ := by
        apply Set.eq_empty_of_forall_notMem
        intro p hp
        exact h (hp.1.trans hp.2)
      rw [he,measure_empty]
  have cover : (univ : Set E4) ⊆ Mink.coneᶜ ∪ (zero ∪ (band m ∪ ⋃ n : ℕ, slab m n)) := by
    intro p _
    by_cases hp : p ∈ Mink.cone
    · right
      have hpos : 0 ≤ p timeAxis := le_trans (norm_nonneg (spatial p)) hp
      rcases hpos.eq_or_lt with he | he
      · exact Or.inl he.symm
      right
      rcases lt_or_ge (p timeAxis) m with hpm | hpm
      · exact Or.inl ⟨he,hpm⟩
      obtain ⟨n,hn'⟩ := exists_nat_ge (p timeAxis)
      exact Or.inr (mem_iUnion.mpr ⟨n,hpm,hn'⟩)
    · exact Or.inl hp
  have hm : μ univ = 0 :=
    measure_mono_null cover (measure_union_null hout
      (measure_union_null hz' (measure_union_null hb' hu)))
  have he := (Q.null_pair MeasurableSet.univ y).mp hm
  rw [Q.all] at he
  exact hy he

#print axioms finite_upper_band
end YM.OSGap
