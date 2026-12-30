import YM.Copies.L7.Interfaces

/-! Exact cancellation of the extensive factors and explicit slack for Arrival 4.59.
This file contains no hypotheses on the existence of the lattice estimates. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7

theorem volume_triple (b m : ℕ) : vol .long b m = 3 * vol .short b m := by
  simp [vol, side, Fin.prod_univ_four]
  <;> ring

theorem logGaussian_triple (Q : Symbol) (b m : ℕ) (β : ℝ) :
    3 * logGaussian Q .short b m β - logGaussian Q .long b m β = y Q b m := by
  unfold logGaussian y triple
  rw [volume_triple]
  push_cast
  ring

theorem principal_triple (Q : Symbol) (b m : ℕ) (β : ℝ) :
    principal Q .short b m β ^ 3 =
      4 * Real.exp (y Q b m) * principal Q .long b m β := by
  rw [← logGaussian_triple Q b m β]
  unfold principal
  rw [mul_pow, ← Real.exp_nat_mul, Real.exp_sub]
  push_cast
  field_simp
  <;> ring

theorem principal_pos (Q : Symbol) (T : Box) (b m : ℕ) (β : ℝ) :
    0 < principal Q T b m β := mul_pos (by norm_num) (Real.exp_pos _)

theorem principal_bound {Q : Symbol} {b m : ℕ} (β : ℝ)
    (hy : y Q b m ≤ 1/9) :
    principal Q .short b m β ^ 3 ≤ (9/2:ℝ) * principal Q .long b m β := by
  rw [principal_triple]
  refine mul_le_mul_of_nonneg_right ?_ (principal_pos ..).le
  have he := Real.add_one_le_exp (-(y Q b m))
  rw [Real.exp_neg] at he
  have hi : (8/9:ℝ) ≤ (Real.exp (y Q b m))⁻¹ := by linarith
  have ht := (le_inv_mul_iff₀ (Real.exp_pos (y Q b m))).mp
    (show (8/9:ℝ) ≤ (Real.exp (y Q b m))⁻¹ * 1 by simpa)
  linarith

/-- Scalar inequalities after extracting the common positive normalization. -/
theorem final_slack {x l s d f v t a b c e : ℝ}
    (hf : 0 ≤ f) (hv : 0 ≤ v) (hl : 0 ≤ l)
    (ht : t ≤ 2*v) (h1 : (1-1/1000:ℝ)*(f*v*((1-1/1000)*l)) ≤ a)
    (h2 : b ≤ (1+1/1000:ℝ)*(f*v*((1+1/1000)^3*s)) + v*e)
    (h3 : c ≤ (1+1/1000:ℝ)*(f*v*d) + v*e)
    (hs : s ≤ 9/2*l) (hd : d ≤ (1/10^16:ℝ)*l)
    (he : e ≤ (1/10^16:ℝ)*(f*l))
    (hx : 4 * Real.exp (-x/4) ≤ f*l) :
    Real.exp (-x/4)*t ≤ a ∧ b ≤ 4.59*a ∧ c ≤ (1/10^15:ℝ)*a := by
  have hp := mul_nonneg (mul_nonneg hf hv) hl
  have hvs := mul_le_mul_of_nonneg_left hs (mul_nonneg hf hv)
  have hvd := mul_le_mul_of_nonneg_left hd (mul_nonneg hf hv)
  have hve := mul_le_mul_of_nonneg_left he hv
  have hvx := mul_le_mul_of_nonneg_left hx hv
  have hvt := mul_le_mul_of_nonneg_left ht (Real.exp_pos (-x/4)).le
  refine ⟨?_,?_,?_⟩
  · linarith only [h1,hp,hvx,hvt]
  · linarith only [h1,h2,hvs,hve,hp]
  · linarith only [h1,h3,hvd,hve,hp]

#print axioms principal_triple
#print axioms principal_bound
#print axioms final_slack
end YM.Copies.L7
