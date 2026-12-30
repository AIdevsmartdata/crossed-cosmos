/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2BoxGeneral
import YM.Slice.Calendar

/-! Identification in both directions. No assumption on the coupling or the
abstract schedule is needed in addition to the public types. -/
noncomputable section
namespace YM.OSGap.WilsonAll
set_option autoImplicit false
set_option maxHeartbeats 450000
set_option maxRecDepth 8192
variable (G : Gauge)

/-- For equal sides the Wilson rectangular partition is exactly the one of the
public lattice distribution, with no free normalization. -/
theorem cube_partition (β : ℝ) (n : Lattice.Side) :
    partition G β ![n.val,n.val,n.val,n.val] = YM.Wilson.partition G n β := by
  have e := closed_re G β n n.property
  rw [rectangle_eq G, Nat.sub_add_cancel n.property] at e
  have hp := Slice.Time.partition_seen (a:=timeAxis) (n:=n) (G:=G) β
  exact e.symm.trans ((congrArg Complex.re hp).trans (Complex.ofReal_re _))

variable (C : Family G) (b j p : ℕ)

/-- Formulation (B) with the time coordinate first. -/
theorem box_iff_partitions :
    Box C b j p ↔
      ∃ r : ℕ, 0 < r ∧ 4 ∣ r ∧ r ≤ 2*b*(C.S.denominator j).val ∧
        partition G (C.beta j p) ![3*r/2,2*r,2*r,2*r] ^ 4 ≤
          1.01402 * partition G (C.beta j p) ![2*r,2*r,2*r,2*r] ^ 3 := by
  constructor
  · intro h
    obtain ⟨r,hr,h4,hle,h₁⟩ := one_test G C h
    exact ⟨r,hr,h4,hle,h₁.2⟩
  · rintro ⟨r,hr,⟨k,rfl⟩,hle,h⟩
    obtain ⟨t,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show k ≠ 0 by omega)
    refine ⟨t,hle,?_⟩
    dsimp only
    rw [rectangle_eq G,rectangle_eq G,show 8*t+7+1 = 8*(t+1) by omega]
    rw [show 3*(4*t.succ)/2 = 6*t+5+1 by omega,show 2*(4*t.succ) = 8*(t+1) by omega] at h
    exact h


theorem box_iff_ratio :
    Box C b j p ↔
      ∃ r : ℕ, 0 < r ∧ 4 ∣ r ∧ r ≤ 2*b*(C.S.denominator j).val ∧
        partition G (C.beta j p) ![3*r/2,2*r,2*r,2*r] ^ 4 /
          partition G (C.beta j p) ![2*r,2*r,2*r,2*r] ^ 3 ≤ 1.01402 := by
  rw [box_iff_partitions]
  refine exists_congr fun r => and_congr_right fun hr =>
    and_congr_right fun _ => and_congr_right fun _ => ?_
  have h : 0 < partition G (C.beta j p) ![2*r,2*r,2*r,2*r] := by
    refine partition_positive G _ ?_
    intro i; fin_cases i <;> simp [hr]
  exact (div_le_iff₀ (pow_pos h 3)).symm

#print axioms cube_partition
#print axioms box_iff_partitions
#print axioms box_iff_ratio
end YM.OSGap.WilsonAll
