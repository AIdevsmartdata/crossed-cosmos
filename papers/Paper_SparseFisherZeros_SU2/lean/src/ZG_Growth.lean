import Mathlib

/-! Real analysis for the few-zeros theorem: doubly exponential smallness, raised to a
power of order `2^(-(1-η)k/2)`, still beats the loss `2^(20 k m)` with `m ≤ 2^(η k)`. -/
namespace YM.Zeros
open Filter Topology
set_option autoImplicit false

lemma growth_few {η C : ℝ} (hη0 : 0 ≤ η) (hη : η < 1) (hC : 0 ≤ C) (K d : ℕ) :
    ∀ᶠ k : ℕ in atTop, ∀ J m : ℕ, (3 : ℝ) ^ J ≤ 9 * (2 : ℝ) ^ ((1 - η) / 2 * k) →
      (m : ℝ) ≤ (2 : ℝ) ^ (η * k) →
      C * 2 ^ (16 * k) * (2 ^ d * 2 ^ (20 * k)) ^ m *
        ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ ((1 / 3 : ℝ) ^ J / 2) < 1 / 10 ^ 7 := by
  set r : ℝ := (2 : ℝ) ^ (-((1 - η) / 2)) with hr
  have hr0 : 0 < r := by positivity
  have hr1 : r < 1 := Real.rpow_lt_one_of_one_lt_of_neg (by norm_num) (by linarith)
  have hrk : ∀ k : ℕ, r ^ k * (2 : ℝ) ^ ((1 - η) / 2 * k) = 1 := by
    intro k
    rw [hr, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num), ← Real.rpow_add (by norm_num),
      show -((1 - η) / 2) * (k : ℝ) + (1 - η) / 2 * k = 0 by ring, Real.rpow_zero]
  set W : ℝ := ((d : ℝ) + 38) * 6 * 2 ^ K with hW
  have h1 : Tendsto (fun k : ℕ => W * ((k : ℝ) * r ^ k + r ^ k)) atTop (𝓝 0) := by
    have a := tendsto_self_mul_const_pow_of_abs_lt_one (r := r) (by rwa [abs_of_pos hr0])
    have b := tendsto_pow_atTop_nhds_zero_of_lt_one hr0.le hr1
    simpa using (a.add b).const_mul W
  have h2 : Tendsto (fun k : ℕ => (1 / 2 : ℝ) ^ k) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have h3 : ∀ᶠ k : ℕ in atTop, C ≤ (2 : ℝ) ^ k :=
    (tendsto_pow_atTop_atTop_of_one_lt (by norm_num : (1 : ℝ) < 2)).eventually_ge_atTop C
  filter_upwards [h1.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1)),
    h2.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1 / 10 ^ 7)), h3,
    eventually_ge_atTop K] with k hk hsm hCk hkK J m hJ hm
  set p : ℝ := (2 : ℝ) ^ (η * k) with hp
  set q : ℝ := (2 : ℝ) ^ ((1 - η) / 2 * k) with hq
  have hp1 : 1 ≤ p := Real.one_le_rpow (by norm_num) (by positivity)
  have hq0 : 0 < q := by positivity
  have hWq : W * ((k : ℝ) + 1) ≤ q := by
    have e := hrk k
    rw [← hq] at e
    have h4 := mul_le_mul_of_nonneg_right hk.le hq0.le
    have h5 : W * ((k : ℝ) * r ^ k + r ^ k) * q = W * ((k : ℝ) + 1) * (r ^ k * q) := by ring
    rw [h5, e, mul_one, one_mul] at h4
    exact h4
  have hpq : p * q * q = (2 : ℝ) ^ k := by
    rw [hp, hq, ← Real.rpow_add (by norm_num), ← Real.rpow_add (by norm_num),
      ← Real.rpow_natCast 2 k]
    congr 1
    ring
  -- the exponent of the small factor
  set N : ℝ := ((2 ^ (k - K) : ℕ) : ℝ) with hN
  have hNK : N * 2 ^ K = p * q * q := by
    rw [hpq, hN]
    push_cast
    rw [← pow_add, Nat.sub_add_cancel hkK]
  set t : ℝ := (1 / 3 : ℝ) ^ J / 2 with ht
  have ht0 : 0 < t := by positivity
  set e : ℝ := 3 * (N * t) with he
  have hsmall : ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ t ≤ (2 : ℝ) ^ (-e) := by
    have e1 : ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ t = (1 / 10 : ℝ) ^ (N * t) := by
      rw [hN, Real.rpow_mul (by norm_num), Real.rpow_natCast]
    have e2 : (2 : ℝ) ^ (-e) = (1 / 8 : ℝ) ^ (N * t) := by
      rw [show (1 / 8 : ℝ) = (2 : ℝ) ^ (-3 : ℝ) by
        rw [Real.rpow_neg (by norm_num)]; norm_num, ← Real.rpow_mul (by norm_num), he]
      congr 1
      ring
    rw [e1, e2]
    exact Real.rpow_le_rpow (by norm_num) (by norm_num) (by positivity)
  have he_low : ((d : ℝ) + 38) * ((k : ℝ) + 1) * p ≤ e := by
    have h6 : (1 : ℝ) ≤ 9 * q * (1 / 3 : ℝ) ^ J := by
      have := mul_le_mul_of_nonneg_right hJ (by positivity : (0 : ℝ) ≤ (1 / 3 : ℝ) ^ J)
      rwa [← mul_pow, show (3 : ℝ) * (1 / 3) = 1 by norm_num, one_pow] at this
    have h7 : p * q ≤ 9 * (N * 2 ^ K * (1 / 3 : ℝ) ^ J) := by
      rw [hNK]
      have := mul_le_mul_of_nonneg_left h6 (by positivity : (0 : ℝ) ≤ p * q)
      nlinarith
    have h8 : p * (W * ((k : ℝ) + 1)) ≤ p * q :=
      mul_le_mul_of_nonneg_left hWq (by positivity)
    have h9 : (((d : ℝ) + 38) * ((k : ℝ) + 1) * p) * (6 * 2 ^ K) ≤ e * (6 * 2 ^ K) := by
      have e3 : (((d : ℝ) + 38) * ((k : ℝ) + 1) * p) * (6 * 2 ^ K) = p * (W * ((k : ℝ) + 1)) := by
        rw [hW]; ring
      have e4 : e * (6 * 2 ^ K) = 9 * (N * 2 ^ K * (1 / 3 : ℝ) ^ J) := by
        rw [he, ht]; ring
      rw [e3, e4]
      exact h8.trans h7
    exact le_of_mul_le_mul_right h9 (by positivity)
  have hfac : (2 ^ d * 2 ^ (20 * k) : ℝ) ^ m ≤ (2 : ℝ) ^ (((d : ℝ) + 20 * k) * p) := by
    have e5 : (2 ^ d * 2 ^ (20 * k) : ℝ) ^ m = (2 : ℝ) ^ (((d : ℝ) + 20 * k) * m) := by
      rw [← pow_add, ← pow_mul, ← Real.rpow_natCast]
      push_cast
      ring_nf
    rw [e5]
    exact Real.rpow_le_rpow_of_exponent_le (by norm_num)
      (mul_le_mul_of_nonneg_left hm (by positivity))
  have h16 : (2 : ℝ) ^ (16 * k) = (2 : ℝ) ^ (16 * (k : ℝ)) := by
    rw [← Real.rpow_natCast]; push_cast; rfl
  have hCk' : C ≤ (2 : ℝ) ^ (k : ℝ) := by rwa [Real.rpow_natCast]
  calc C * 2 ^ (16 * k) * (2 ^ d * 2 ^ (20 * k)) ^ m * ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ t
      ≤ (2 : ℝ) ^ (k : ℝ) * (2 : ℝ) ^ (16 * (k : ℝ)) * (2 : ℝ) ^ (((d : ℝ) + 20 * k) * p) *
          (2 : ℝ) ^ (-e) := by
        rw [h16]
        gcongr
    _ = (2 : ℝ) ^ ((k : ℝ) + 16 * k + ((d : ℝ) + 20 * k) * p + -e) := by
        rw [Real.rpow_add (by norm_num), Real.rpow_add (by norm_num),
          Real.rpow_add (by norm_num)]
    _ ≤ (2 : ℝ) ^ (-(k : ℝ)) := by
        refine Real.rpow_le_rpow_of_exponent_le (by norm_num) ?_
        have hk0 : (0 : ℝ) ≤ k := Nat.cast_nonneg k
        have hd0 : (0 : ℝ) ≤ d := Nat.cast_nonneg d
        have h10 : (k : ℝ) ≤ k * p := le_mul_of_one_le_right hk0 hp1
        have h11 : (0 : ℝ) ≤ (d : ℝ) * k * p := by positivity
        nlinarith
    _ = (1 / 2 : ℝ) ^ k := by
        rw [Real.rpow_neg (by norm_num), Real.rpow_natCast, one_div, inv_pow]
    _ < 1 / 10 ^ 7 := hsm

end YM.Zeros
