import Mathlib

/-! Propagation of smallness by steps of length `h` to the right. -/
namespace YM.Zeros
open Set
set_option autoImplicit false

lemma rpow_step {M t a : ℝ} (hM : 0 < M) (ht : 0 ≤ t) :
    (M * t ^ a) ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ) = M * t ^ (a * (1 / 3)) := by
  rw [Real.mul_rpow hM.le (Real.rpow_nonneg ht a), ← Real.rpow_mul ht]
  have e : M ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ) = M := by
    rw [← Real.rpow_add hM]
    norm_num
  calc M ^ (1 / 3 : ℝ) * t ^ (a * (1 / 3)) * M ^ (2 / 3 : ℝ)
      = (M ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ)) * t ^ (a * (1 / 3)) := by ring
    _ = M * t ^ (a * (1 / 3)) := by rw [e]

lemma propagation {D : ℝ → ℝ} {B b h δ ε M : ℝ} (hbB : b ≤ B) (hh : 0 < h) (hε : 0 < ε)
    (hM : 0 < M) (hεM : ε ≤ M) (hδ : 0 ≤ δ) (h3 : 3 * h ≤ b - δ)
    (hstep : ∀ y ∈ Icc 0 B, ∀ e : ℝ, 0 < e → (∀ x ∈ Icc (y - 3 * h) (y - h), D x ≤ e) →
      D y ≤ e ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ))
    (hbase : ∀ x ∈ Icc 0 (b - δ), D x ≤ ε) (j : ℕ) :
    ∀ x ∈ Icc 0 b, x ≤ b - δ + j * h → D x ≤ M * (ε / M) ^ ((1 / 3 : ℝ) ^ j) := by
  have ht : 0 < ε / M := div_pos hε hM
  have ht1 : ε / M ≤ 1 := (div_le_one hM).mpr hεM
  induction j with
  | zero =>
    intro x hx hxj
    simp only [Nat.cast_zero, zero_mul, add_zero] at hxj
    rw [pow_zero, Real.rpow_one, mul_div_cancel₀ _ hM.ne']
    exact hbase x ⟨hx.1, hxj⟩
  | succ j ih =>
    intro x hx hxj
    have mono : M * (ε / M) ^ ((1 / 3 : ℝ) ^ j) ≤ M * (ε / M) ^ ((1 / 3 : ℝ) ^ (j + 1)) := by
      apply mul_le_mul_of_nonneg_left _ hM.le
      exact Real.rpow_le_rpow_of_exponent_ge ht ht1
        (pow_le_pow_of_le_one (by norm_num) (by norm_num) (Nat.le_succ j))
    rcases le_or_gt x (b - δ + j * h) with hc | hc
    · exact (ih x hx hc).trans mono
    · have hjh : 0 ≤ (j : ℝ) * h := mul_nonneg (Nat.cast_nonneg j) hh.le
      push_cast at hxj
      have hs : ∀ y ∈ Icc (x - 3 * h) (x - h), D y ≤ M * (ε / M) ^ ((1 / 3 : ℝ) ^ j) := by
        intro y hy
        have hy1 := hy.1
        have hy2 := hy.2
        have hx2 := hx.2
        exact ih y ⟨by linarith, by linarith⟩ (by linarith)
      have key := hstep x ⟨hx.1, hx.2.trans hbB⟩ _
        (mul_pos hM (Real.rpow_pos_of_pos ht _)) hs
      rw [rpow_step hM ht.le, ← pow_succ] at key
      exact key

end YM.Zeros
