/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Temoin
import B2Choix
import B2BoxExact

/-! Explicit statement of the corollary. Keep the two cofinalities nested.
This file has no role in the proof of funded_box or su2_box. -/
noncomputable section
namespace YM.OSGap
open Filter
set_option autoImplicit false

/-- The order-independent premise in the exact Wilson variables. -/
def PeriodTests {G : Gauge} (C : Family G) (b : ℕ) : Prop :=
  ∀ P : ℕ, ∃ p ≥ P, ∀ J : ℕ, ∃ j ≥ J,
    ∃ r : ℕ, 0 < r ∧ 4 ∣ r ∧ r ≤ 2*b*(C.S.denominator j).val ∧
      WilsonAll.partition G (C.beta j p) ![3*r/2,2*r,2*r,2*r] ^ 4 ≤
        1.01402 * WilsonAll.partition G (C.beta j p) ![2*r,2*r,2*r,2*r] ^ 3

theorem period_tests_iff {G : Gauge} (C : Family G) (b : ℕ) :
    PeriodTests C b ↔ CofinalBox C b := by
  simp only [PeriodTests, CofinalBox, frequently_atTop, WilsonAll.box_iff_partitions]

end YM.OSGap

namespace YM.Nonperturbative
universe u v
set_option autoImplicit false

/-- Only one extraction is claimed. In particular no preassigned order
needs to meet a prescribed sparse sequence of successful periods. -/
theorem funded_box_cofinal {G : Gauge} (hG : G.Simple) {γ : ℝ} (hγ : 0 < γ)
    (b : ℕ+) (ht : OSGap.PeriodTests (Independent.fundedRun hG hγ).family b.val) :
    ∃ o : Extraction.Order, Headline.WithBoxGap.{u,v} hG hγ o b := by
  obtain ⟨o, ho⟩ := OSGap.choose_periods ((OSGap.period_tests_iff _ _).mp ht)
  exact ⟨o, funded_box.{u,v} hG hγ o b ho⟩

#print axioms YM.OSGap.period_tests_iff
#print axioms YM.Nonperturbative.funded_box_cofinal
end YM.Nonperturbative
