import Mathlib

/-! The doubly exponential smallness beats the loss `(1/3)^J` with `J ≤ k/100 + 3`. -/
namespace YM.Zeros
open Filter Topology
set_option autoImplicit false

lemma exponent_eventually (K : ℕ) :
    ∀ᶠ k : ℕ in atTop, ∀ J : ℕ, 100 * J ≤ k + 201 →
      ((2 * k : ℕ) : ℝ) ≤ ((2 ^ (k - K) : ℕ) : ℝ) * (1 / 3 : ℝ) ^ J := by
  have hq : Tendsto (fun n : ℕ => (n : ℝ) ^ 100 * (3 / 2 ^ 100 : ℝ) ^ n) atTop (𝓝 0) :=
    tendsto_pow_const_mul_const_pow_of_abs_lt_one 100 (by rw [abs_of_nonneg] <;> norm_num)
  have h1 := hq.const_mul ((2 : ℝ) ^ 100 * 3 ^ 201 * 2 ^ (100 * K))
  rw [mul_zero] at h1
  filter_upwards [h1.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1)),
    eventually_ge_atTop K] with k hk hkK J hJ
  obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le hkK
  have e : K + j - K = j := by omega
  rw [e, div_pow (1 : ℝ) 3, one_pow, mul_one_div, le_div_iff₀ (by positivity)]
  push_cast at hk ⊢
  refine (pow_le_pow_iff_left₀ (by positivity) (by positivity) (by norm_num : (100 : ℕ) ≠ 0)).mp ?_
  have h3 : ((3 : ℝ) ^ J) ^ 100 ≤ 3 ^ (K + j + 201) := by
    rw [← pow_mul]
    exact pow_le_pow_right₀ (by norm_num) (by omega)
  have hsplit : ((2 : ℝ) ^ 100) ^ (K + j) = 2 ^ (100 * K) * (2 ^ j) ^ 100 := by
    rw [← pow_mul, ← pow_mul, ← pow_add]
    congr 1
    ring
  rw [div_pow (3 : ℝ), hsplit] at hk
  set X : ℝ := (K : ℝ) + (j : ℝ) with hX
  have hX0 : 0 ≤ X := by positivity
  have hP : (0 : ℝ) < 2 ^ (100 * K) := by positivity
  have hQ : (0 : ℝ) < (2 ^ j) ^ 100 := by positivity
  have hmain : (2 : ℝ) ^ 100 * 3 ^ 201 * X ^ 100 * 3 ^ (K + j) ≤ (2 ^ j) ^ 100 := by
    have e2 : (2 : ℝ) ^ 100 * 3 ^ 201 * 2 ^ (100 * K) *
        (X ^ 100 * (3 ^ (K + j) / (2 ^ (100 * K) * (2 ^ j) ^ 100))) =
        ((2 : ℝ) ^ 100 * 3 ^ 201 * X ^ 100 * 3 ^ (K + j)) / (2 ^ j) ^ 100 := by
      field_simp
    rw [e2, div_lt_one hQ] at hk
    exact hk.le
  rw [pow_add (3 : ℝ) (K + j) 201] at h3
  have hT : (0 : ℝ) ≤ 3 ^ 201 := by positivity
  have h2T : (0 : ℝ) ≤ 2 ^ 100 := by positivity
  rw [mul_pow, mul_pow]
  generalize (3 : ℝ) ^ 201 = T at h3 hmain hT
  generalize (2 : ℝ) ^ 100 = A at hmain h2T ⊢
  generalize ((3 : ℝ) ^ J) ^ 100 = W at h3 ⊢
  have hAX : 0 ≤ A * X ^ 100 := mul_nonneg h2T (pow_nonneg hX0 _)
  refine le_trans (mul_le_mul_of_nonneg_left h3 hAX) (le_trans (le_of_eq ?_) hmain)
  ring

lemma croissance {C : ℝ} (hC : 0 ≤ C) (K : ℕ) :
    ∀ᶠ k : ℕ in atTop, ∀ J : ℕ, 100 * J ≤ k + 201 →
      C * 16 ^ k * ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ ((1 / 3 : ℝ) ^ J) < 1 / 1000000 := by
  have h1 := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 4 / 25)
    (by norm_num : (4 / 25 : ℝ) < 1)).const_mul C
  rw [mul_zero] at h1
  filter_upwards [h1.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1 / 1000000)),
    exponent_eventually K] with k hk he J hJ
  have hle : ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ ((1 / 3 : ℝ) ^ J) ≤ (1 / 100 : ℝ) ^ k := by
    have e1 : ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ ((1 / 3 : ℝ) ^ J) =
        (1 / 10 : ℝ) ^ (((2 ^ (k - K) : ℕ) : ℝ) * (1 / 3 : ℝ) ^ J) := by
      rw [Real.rpow_mul (by norm_num), Real.rpow_natCast]
    have e2 : (1 / 100 : ℝ) ^ k = (1 / 10 : ℝ) ^ (((2 * k : ℕ)) : ℝ) := by
      rw [Real.rpow_natCast, pow_mul]
      norm_num
    rw [e1, e2]
    exact Real.rpow_le_rpow_of_exponent_ge (by norm_num) (by norm_num) (he J hJ)
  calc C * 16 ^ k * ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ ((1 / 3 : ℝ) ^ J)
      ≤ C * 16 ^ k * (1 / 100 : ℝ) ^ k := mul_le_mul_of_nonneg_left hle (by positivity)
    _ = C * (4 / 25 : ℝ) ^ k := by
        rw [mul_assoc, ← mul_pow]
        norm_num
    _ < 1 / 1000000 := hk

end YM.Zeros
