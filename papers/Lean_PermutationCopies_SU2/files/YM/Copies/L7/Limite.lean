import Mathlib

/-! Numerical bounds for the universal Wilson contribution at m = 3.
All bounds below use real numbers and exact rational inequalities. -/
noncomputable section
namespace L7

open Finset

lemma decay36 : Real.exp (-(36 * Real.pi / 13)) ≤ (1 : ℝ) / 3000 := by
  have hp : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have h1 : (2.7 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
  have h8 : (2.7 : ℝ) ^ 8 ≤ Real.exp 8 := by
    calc
      _ ≤ Real.exp 1 ^ 8 := pow_le_pow_left₀ (by norm_num) h1 8
      _ = Real.exp 8 := by rw [← Real.exp_nat_mul]; norm_num
  have he : (3000 : ℝ) ≤ Real.exp (36 * Real.pi / 13) := by
    calc
      (3000 : ℝ) ≤ 2.7 ^ 8 * (4 / 13 + 1) := by norm_num
      _ ≤ Real.exp 8 * Real.exp (4/13) :=
        mul_le_mul h8 (Real.add_one_le_exp _) (by norm_num) (Real.exp_pos _).le
      _ ≤ _ := by rw [← Real.exp_add, Real.exp_le_exp]; linarith
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) he

lemma decay10 : Real.exp (-(10 * Real.pi / 39)) ≤ (1 : ℝ) / 2 := by
  have hp : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have he : (2 : ℝ) ≤ Real.exp (10 * Real.pi / 39) := by
    calc
      _ ≤ Real.exp (10/13) := by
        refine le_trans ?_ (Real.quadratic_le_exp_of_nonneg (x := (10/13 : ℝ)) (by norm_num))
        norm_num
      _ ≤ _ := by rw [Real.exp_le_exp]; linarith
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) he

def radialTail (j : ℕ) : ℝ :=
  (3000 + 2999 * (j : ℝ)) / 2999^2 * (1/3000 : ℝ)^j

lemma shell_sum (N : ℕ) :
    (∑ j ∈ range N, ((j : ℝ) + 1) * (1/3000 : ℝ)^(j+1)) ≤ 3000 / 2999^2 := by
  have h : (∑ j ∈ range N, ((j : ℝ) + 1) * (1/3000 : ℝ)^(j+1)) =
      radialTail 0 - radialTail N := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [sum_range_succ, ih]
      unfold radialTail
      push_cast
      rw [pow_succ]
      ring
  rw [h]
  have hN : 0 ≤ radialTail N := by unfold radialTail; positivity
  have h0 : radialTail 0 = 3000 / 2999^2 := by norm_num [radialTail]
  linarith

lemma vertical_sum (N : ℕ) :
    1 + 2 * (∑ j ∈ range N, (1/2 : ℝ)^(j+1)) ≤ 3 := by
  have h : (∑ j ∈ range N, (1/2 : ℝ)^(j+1)) = 1 - (1/2 : ℝ)^N := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [sum_range_succ, ih, pow_succ]
      ring
  rw [h]
  linarith [show 0 ≤ (1/2 : ℝ)^N by positivity]

def shellMajorant (N M : ℕ) : ℝ :=
  56 * (∑ j ∈ range N, ((j : ℝ) + 1) * (1/3000 : ℝ)^(j+1)) *
    (1 + 2 * (∑ j ∈ range M, (1/2 : ℝ)^(j+1)))

theorem shell_bound (N M : ℕ) : shellMajorant N M < 0.057 := by
  unfold shellMajorant
  have h := mul_le_mul (mul_le_mul_of_nonneg_left (shell_sum N)
    (show (0 : ℝ) ≤ 56 by norm_num)) (vertical_sum M) (by positivity) (by positivity)
  exact lt_of_le_of_lt h (by norm_num)

lemma shell_radius (p q : ℝ) (j : ℕ) {R : ℕ}
    (hR : ((R : ℝ) + 1)^2 ≤ p^2 + q^2) :
    36 / 13 * ((R : ℝ) + 1) + 10 / 39 * (j : ℝ) ≤
      Real.sqrt (9 * (p^2 + q^2) + 4 * (j : ℝ)^2 / 9) := by
  apply Real.le_sqrt_of_sq_le
  nlinarith [sq_nonneg (45 * ((R : ℝ)+1) - 24 * (j : ℝ))]

theorem shell_mode (p q : ℝ) (j R : ℕ)
    (hR : ((R : ℝ) + 1)^2 ≤ p^2 + q^2) :
    Real.exp (-Real.pi * Real.sqrt (9 * (p^2 + q^2) + 4 * (j : ℝ)^2 / 9)) ≤
      (1/3000 : ℝ)^(R+1) * (1/2 : ℝ)^j := by
  calc
    _ ≤ Real.exp (-(36 * Real.pi / 13))^(R+1) *
        Real.exp (-(10 * Real.pi / 39))^j := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, Real.exp_le_exp]
      push_cast
      linarith [mul_le_mul_of_nonneg_left (shell_radius p q j hR) Real.pi_pos.le]
    _ ≤ _ := mul_le_mul (pow_le_pow_left₀ (Real.exp_pos _).le decay36 _)
        (pow_le_pow_left₀ (Real.exp_pos _).le decay10 _) (by positivity) (by positivity)

#print axioms L7.shell_bound
#print axioms L7.shell_mode
end L7
