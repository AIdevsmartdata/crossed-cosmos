/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import StatementGrand
import Grand.Rapport
import Grand.Matrices
import Grand.MemoireMatrices
import Grand.CouturesMatrices

/-!
# The statements of `StatementGrand.lean`, proved

SU(2) lattice gauge theory with the Wilson action in dimension four, at a fixed lattice spacing. Each statement is conditional: the test on one box is a hypothesis, proved here only at `β = 0`.
The last three theorems say what the OPEN statements would give. They do not prove them.
-/

namespace OneSmallBox

open Bridge

/-- **One box, two partition functions.** `Z(3n/2,2n,2n,2n)⁴ ≤ 1.014 Z(2n,2n,2n,2n)³` for one positive multiple `n` of 4 gives the gap, one limit and the area law, at the same `β ≥ 0`. -/
theorem ratioTest : RatioTest := by
  intro β hβ n hn h4 hR
  have h2 : 2 ∣ n := (by norm_num : (2 : ℕ) ∣ 4).trans h4
  have c := Grand.une_boite_rapport hβ hn h4 ((oneBoxRatio_iff β h2).1 hR)
  exact conclusions_of_quat hn c.gap c.limit c.area

/-- **One box, the memory between two opposite sections.** If their mutual information is at most `0.034` nat, the same three conclusions hold. -/
example : MemoryTest := memoryTest

/-- Check the threshold as a rational number, independent of the decimal notation. -/
theorem memoryTestRational : ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n →
    sectionsInformation β n ≤ ENNReal.ofReal (34 / 1000) → Conclusions β n := by
  intro β hb n hn h4 hi
  apply memoryTest β hb n hn h4
  unfold OneBoxMemory
  rw [show (0.034 : ℝ) = 34 / 1000 by norm_num]
  exact hi

/-- **One box, closed, cut once, cut twice.** If `Z(cut once)² ≥ (40/41) Z(cut twice) Z(closed)`, the same three conclusions hold. -/
example : SeamsTest := seamsTest

/-- The kernel of the statement is the transfer kernel of the lattice. -/
example : KernelReadsLattice := kernelReadsLattice

theorem seamsAtZero : SeamsAtZero := fun n => by
  unfold OneBoxSeams
  nlinarith [sq_nonneg (seamZ 0 n 0 0)]

/-- The three tests hold at `β = 0`, so the hypotheses are not empty. -/
example : RatioAtZero ∧ MemoryAtZero ∧ SeamsAtZero := ⟨ratioAtZero, memoryAtZero, seamsAtZero⟩

/-- What the first OPEN statement would give: the three conclusions at every large `β`, from a box of side at most `exp (C β)`. -/
theorem conclusions_of_someBoxPassesRatio (h : SomeBoxPassesRatio) :
    ∃ C β₀ : ℝ, ∀ β : ℝ, 0 ≤ β → β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ Conclusions β n := by
  obtain ⟨C, β₀, h⟩ := h
  refine ⟨C, β₀, fun β h0 hb => ?_⟩
  obtain ⟨n, hn, h4, hC, hR⟩ := h β hb
  exact ⟨n, hn, hC, ratioTest β h0 n hn h4 hR⟩

/-- What the second OPEN statement would give. -/
theorem conclusions_of_someBoxPassesMemory (h : SomeBoxPassesMemory) :
    ∃ C β₀ : ℝ, ∀ β : ℝ, 0 ≤ β → β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ Conclusions β n := by
  obtain ⟨C, β₀, h⟩ := h
  refine ⟨C, β₀, fun β h0 hb => ?_⟩
  obtain ⟨n, hn, h4, hC, hM⟩ := h β hb
  exact ⟨n, hn, hC, memoryTest β h0 n hn h4 hM⟩

/-- What the third OPEN statement would give. -/
theorem conclusions_of_someBoxPassesSeams (h : SomeBoxPassesSeams) :
    ∃ C β₀ : ℝ, ∀ β : ℝ, 0 ≤ β → β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ Conclusions β n := by
  obtain ⟨C, β₀, h⟩ := h
  refine ⟨C, β₀, fun β h0 hb => ?_⟩
  obtain ⟨n, hn, h4, hC, hS⟩ := h β hb
  exact ⟨n, hn, hC, seamsTest β h0 n hn h4 hS⟩

end OneSmallBox

#print axioms OneSmallBox.ratioTest
#print axioms OneSmallBox.memoryTest
#print axioms OneSmallBox.memoryTest034
#print axioms OneSmallBox.memoryTestRational
#print axioms OneSmallBox.Bridge.kernelReadsLattice
#print axioms OneSmallBox.Bridge.ratioAtZero
#print axioms OneSmallBox.Bridge.memoryAtZero
#print axioms OneSmallBox.conclusions_of_someBoxPassesRatio
#print axioms OneSmallBox.conclusions_of_someBoxPassesMemory
#print axioms OneSmallBox.seamsTest
#print axioms OneSmallBox.seamsAtZero
#print axioms OneSmallBox.conclusions_of_someBoxPassesSeams
