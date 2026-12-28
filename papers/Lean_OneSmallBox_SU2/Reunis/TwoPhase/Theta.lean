/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# The series `S(u) = ∑_{d ≥ 1} exp (-(d² - 1) u)`

The texts show that the ratio `Z_A² / Z_B` of two boxes tends to `2 S(ϑ²)² / S(2ϑ²)`. The criterion asks for a limit below `5/2`. This file proves `S(u)² / S(2u) < 5/4` for every `u ≥ 1`, with
the bound `1 + (9/4) e^{-3u}`. It uses Mathlib only.
-/

open Real

noncomputable section

namespace TwoPhase

/-- `S(u) = ∑_{d ≥ 1} exp (-(d² - 1) u)`; here `d = n + 1`. -/
def S (u : ℝ) : ℝ := ∑' n : ℕ, exp (-((((n : ℝ) + 1) ^ 2 - 1) * u))

/-- The terms are at most those of the geometric series with the ratio `e^{-3u}`. -/
theorem S_term_le {u : ℝ} (hu : 0 ≤ u) (n : ℕ) : exp (-((((n : ℝ) + 1) ^ 2 - 1) * u)) ≤ exp (-(3 * u)) ^ n := by
  rw [← exp_nat_mul]
  refine exp_le_exp.2 ?_
  have h : (n : ℝ) ≤ (n : ℝ) ^ 2 := by exact_mod_cast Nat.le_self_pow two_ne_zero n
  nlinarith [mul_nonneg (sub_nonneg.2 h) hu]

theorem S_summable {u : ℝ} (hu : 0 < u) : Summable fun n : ℕ => exp (-((((n : ℝ) + 1) ^ 2 - 1) * u)) :=
  Summable.of_nonneg_of_le (fun _ => (exp_pos _).le) (S_term_le hu.le) (summable_geometric_of_lt_one (exp_pos _).le (by rw [exp_lt_one_iff]; linarith))

/-- `S(u) ≤ 1 / (1 - e^{-3u})`. -/
theorem S_le {u : ℝ} (hu : 0 < u) : S u ≤ (1 - exp (-(3 * u)))⁻¹ := by
  have h1 : exp (-(3 * u)) < 1 := by rw [exp_lt_one_iff]; linarith
  rw [← tsum_geometric_of_lt_one (exp_pos _).le h1]
  exact (S_summable hu).tsum_le_tsum (S_term_le hu.le) (summable_geometric_of_lt_one (exp_pos _).le h1)

/-- `1 ≤ S(u)`: the first term. -/
theorem one_le_S {u : ℝ} (hu : 0 < u) : 1 ≤ S u := by
  have h : exp (-((((0 : ℕ) : ℝ) + 1) ^ 2 - 1) * u) ≤ S u := by
    have := (S_summable hu).le_tsum 0 fun n _ => (exp_pos _).le
    rwa [← neg_mul] at this
  have e : exp (-((((0 : ℕ) : ℝ) + 1) ^ 2 - 1) * u) = 1 := by norm_num
  rwa [e] at h

theorem exp_three : exp (-3) ≤ (1 / 19 : ℝ) := by
  have h1 : (2.7 : ℝ) ≤ exp 1 := by linarith [exp_one_gt_d9]
  have h2 : (19 : ℝ) ≤ exp 3 := by
    calc (19 : ℝ) ≤ 2.7 ^ 3 := by norm_num
      _ ≤ exp 1 ^ 3 := pow_le_pow_left₀ (by norm_num) h1 3
      _ = exp 3 := by rw [← exp_nat_mul]; norm_num
  rw [exp_neg, inv_eq_one_div]
  exact one_div_le_one_div_of_le (by norm_num) h2

/-- **The limit is below the threshold.** For `u ≥ 1`: `S(u)² / S(2u) ≤ 1 + (9/4) e^{-3u} < 5/4`. In the texts `u = ϑ²`, `ϑ ≥ 1`. -/
theorem theta_ratio {u : ℝ} (hu : 1 ≤ u) : S u ^ 2 / S (2 * u) ≤ 1 + 9 / 4 * exp (-(3 * u)) ∧ 1 + 9 / 4 * exp (-(3 * u)) < 5 / 4 := by
  obtain ⟨q, hq⟩ : ∃ q, q = exp (-(3 * u)) := ⟨_, rfl⟩
  have q0 : 0 < q := hq ▸ exp_pos _
  have q1 : q ≤ 1 / 19 := by
    rw [hq]
    exact (exp_le_exp.2 (by linarith)).trans exp_three
  have a := S_le (by linarith : 0 < u)
  have b := one_le_S (by linarith : 0 < 2 * u)
  have c := one_le_S (by linarith : 0 < u)
  rw [← hq] at a ⊢
  refine ⟨?_, by linarith⟩
  rw [div_le_iff₀ (by linarith)]
  have d : S u ^ 2 ≤ (1 - q)⁻¹ ^ 2 := pow_le_pow_left₀ (by linarith) a 2
  have e : (1 - q)⁻¹ ^ 2 ≤ 1 + 9 / 4 * q := by
    rw [inv_pow, inv_le_comm₀ (by nlinarith) (by linarith), inv_eq_one_div, div_le_iff₀ (by linarith)]
    nlinarith [mul_nonneg q0.le (sub_nonneg.2 q1), mul_nonneg (mul_nonneg q0.le q0.le) (sub_nonneg.2 q1)]
  nlinarith

end TwoPhase

#print axioms TwoPhase.theta_ratio
