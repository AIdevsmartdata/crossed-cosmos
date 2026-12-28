/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Rates

/-!
# The hypotheses of the abstract criteria can be satisfied together

A model with two levels: at the width `b` the numbers are `1` and `e^{-b}`, so `P(a,b) = 1 + e^{-ab}`. The section with a twist has weight 0, and the odd states have the same numbers as the even ones (two
exactly degenerate phases). All the hypotheses of `Sectors.gap_two` and `Sectors.two_phases` hold, and the second number is not 0. This does not say that the hypothesis holds on the lattice at a given
coupling: see `FalseAtZero` in `Statement.lean`.
-/

open Real

noncomputable section

namespace TwoPhase

/-- `1 + e^{-ab}` for the ordinary section, 0 for the section with a twist. -/
def model (x : Bool) (a b : ℕ) : ℝ := if x then 0 else 1 + exp (-(a * b))

theorem model_family (b : ℕ) : Family 1 (fun a => model false a b) (fun j : Bool => if j then 1 else exp (-b)) where
  nonneg j := by cases j <;> simp [(exp_pos _).le]
  summable := (hasSum_fintype _).summable
  sum {k} _ := by
    rw [tsum_fintype, Fintype.sum_bool]
    simp only [model, Bool.false_eq_true, ite_true, ite_false, one_pow, ← exp_nat_mul, mul_neg]

theorem model_sectors : Sectors 1 model where
  pos := le_rfl
  symm _ _ := by simp [model, mul_comm]
  family x b _ := by
    cases x
    · exact ⟨Bool, _, model_family b⟩
    · refine ⟨Bool, fun _ => 0, ⟨fun _ => le_rfl, (hasSum_fintype _).summable, fun {k} hk => ?_⟩⟩
      simp [model, zero_pow (by omega : k ≠ 0)]
  dom _ _ := by
    simp only [model, ite_true, Bool.false_eq_true, ite_false]
    positivity

theorem model_odd : OddStates 1 model (model false) where
  le _ _ := le_rfl
  near _ _ := by simp [model]

theorem exp_small {a b : ℕ} (h : 8 ≤ a * b) : exp (-((a : ℝ) * b)) ≤ 1 / 9 := by
  have h' : (8 : ℝ) ≤ (a : ℝ) * b := by exact_mod_cast h
  have h1 := add_one_le_exp ((a : ℝ) * b)
  rw [exp_neg, inv_eq_one_div]
  exact one_div_le_one_div_of_le (by norm_num) (by linarith)

/-- The test of the first criterion, at `m = 4`: `P(4,8)² ≤ (5/4) P(8,8)`. -/
theorem model_test_two : (model false 4 (2 * 4) + model true 4 (2 * 4)) ^ 2 ≤ (1 + 1 / 4) * (model false (2 * 4) (2 * 4) + model true (2 * 4) (2 * 4)) := by
  have e : ∀ a b, model false a b + model true a b = 1 + exp (-((a : ℝ) * b)) := fun a b => by simp [model]
  rw [e, e]
  calc (1 + exp (-(((4 : ℕ) : ℝ) * ((2 * 4 : ℕ) : ℝ)))) ^ 2 ≤ (1 + 1 / 9) ^ 2 := pow_le_pow_left₀ (by positivity) (add_le_add_right (exp_small (by norm_num)) 1) 2
    _ ≤ (1 + 1 / 4) * 1 := by norm_num
    _ ≤ _ := mul_le_mul_of_nonneg_left (le_add_of_nonneg_right (exp_pos _).le) (by norm_num)

/-- The test of the second criterion, at `m = 4`: `P(12,16)⁴ ≤ 1.094 P(16,16)³`. -/
theorem model_test_four : (model false (3 * 4) (4 * 4) + model true (3 * 4) (4 * 4)) ^ 4 ≤ 1.094 * (model false (4 * 4) (4 * 4) + model true (4 * 4) (4 * 4)) ^ 3 := by
  have e : ∀ a b, model false a b + model true a b = 1 + exp (-((a : ℝ) * b)) := fun a b => by simp [model]
  have h : exp (-(((3 * 4 : ℕ) : ℝ) * ((4 * 4 : ℕ) : ℝ))) ≤ 1 / 100 := by
    have h1 := add_one_le_exp (((3 * 4 : ℕ) : ℝ) * ((4 * 4 : ℕ) : ℝ))
    rw [exp_neg, inv_eq_one_div]
    refine one_div_le_one_div_of_le (by norm_num) (le_trans ?_ h1)
    norm_num
  rw [e, e]
  calc (1 + exp (-(((3 * 4 : ℕ) : ℝ) * ((4 * 4 : ℕ) : ℝ)))) ^ 4 ≤ (1 + 1 / 100) ^ 4 := pow_le_pow_left₀ (by positivity) (add_le_add_right h 1) 4
    _ ≤ 1.094 * 1 := by norm_num
    _ ≤ _ := mul_le_mul_of_nonneg_left (one_le_pow₀ (le_add_of_nonneg_right (exp_pos _).le)) (by norm_num)

end TwoPhase
