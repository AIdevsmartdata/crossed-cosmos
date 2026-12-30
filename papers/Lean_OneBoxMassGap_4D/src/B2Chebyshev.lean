/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Local

/-! Quadratic gain for the positive part of one-step transitions.
The scalar wave is the Chebyshev polynomial of the first kind.
No restriction x ≤ 1 is imposed on the atoms of the measure.
This does not bound the cost in Wilson theory. -/
noncomputable section
namespace YM.B2Local.Cheb
set_option autoImplicit false
set_option maxHeartbeats 600000
open scoped BigOperators

def wave (z : ℝ) : ℕ → ℝ
  | 0 => 1
  | 1 => z
  | n + 2 => 2 * z * wave z (n+1) - wave z n

theorem wave_rec (z : ℝ) (n : ℕ) :
    wave z (n+2) = 2*z*wave z (n+1)-wave z n := by rw [wave]

theorem energy (z : ℝ) (n : ℕ) :
    wave z n ^ 2 + wave z (n+1) ^ 2 - 2*z*wave z n*wave z (n+1) = 1-z^2 := by
  induction n with
  | zero => simp [wave]; ring
  | succ n ih =>
    rw [wave_rec z n]
    linarith only [ih]

theorem inside {z : ℝ} (hz : z^2 ≤ 1) (n : ℕ) : wave z n ^ 2 ≤ 1 := by
  have he (k : ℕ) :
      (1-z^2)*(1-wave z k ^ 2) = (wave z (k+1)-z*wave z k)^2 := by
    linarith only [energy z k]
  rcases hz.eq_or_lt with hz|hz
  · induction n with
    | zero => simp [wave]
    | succ k ih =>
      have hh := he k
      rw [hz,sub_self,zero_mul] at hh
      have hh' : wave z (k+1) = z * wave z k :=
        sub_eq_zero.mp (sq_eq_zero_iff.mp hh.symm)
      rw [hh',mul_pow,hz,one_mul]
      exact ih
  · have hh := (he n).symm ▸ (sq_nonneg (wave z (n+1)-z*wave z n))
    exact sub_nonneg.mp (nonneg_of_mul_nonneg_right hh (sub_pos.mpr hz))

theorem outside {z : ℝ} (hz : 1 ≤ z) (n : ℕ) :
    1 + (n:ℝ)^2*(z-1) ≤ wave z n ∧
    (2*(n:ℝ)+1)*(z-1) ≤ wave z (n+1) - wave z n := by
  induction n with
  | zero => simp [wave]
  | succ k ih =>
    have h₁ : 1 + ((k:ℝ)+1)^2*(z-1) ≤ wave z (k+1) := by
      linarith only [ih.1,ih.2]
    have h₂ : 1 ≤ wave z (k+1) := by
      linarith only [h₁, mul_nonneg (sq_nonneg ((k:ℝ)+1)) (sub_nonneg.mpr hz)]
    push_cast
    refine ⟨h₁,?_⟩
    rw [wave_rec z k]
    linarith only [ih.2, mul_nonneg (sub_nonneg.mpr hz) (sub_nonneg.mpr h₂)]

theorem majorant {q : ℝ} (hq : 0 < q) (x : ℝ) (n : ℕ) :
    8*(n:ℝ)^2 * max (x-q) 0 ≤ q * wave (2*x/q-1) n ^ 2 := by
  rcases le_total x q with h|h
  · rw [max_eq_right (sub_nonpos.mpr h), mul_zero]
    exact mul_nonneg hq.le (sq_nonneg _)
  rw [max_eq_left (sub_nonneg.mpr h)]
  let z := 2*x/q-1
  have hz : 1 ≤ z := by
    unfold z
    rw [le_sub_iff_add_le,le_div_iff₀ hq]
    linarith
  have he : q*(z-1) = 2*(x-q) := by unfold z; field_simp; ring
  have hw : 4*(n:ℝ)^2*(z-1) ≤ wave z n ^ 2 := by
    linarith only [(outside hz n).1, sq_nonneg (wave z n - 2)]
  change _ ≤ q * wave z n ^ 2
  linarith only [mul_le_mul_of_nonneg_left hw hq.le, congrArg (fun y => (n:ℝ)^2*y) he]

variable {ι : Type*} [Fintype ι] {μ x : ι → ℝ} {q : ℝ}

def cost (μ x : ι → ℝ) (q : ℝ) (n : ℕ) : ℝ :=
  ∑ i, μ i * wave (2*x i/q-1) n ^ 2

theorem bound (hμ : ∀ i, 0 ≤ μ i) (hq : 0 < q) (n : ℕ) :
    8*(n:ℝ)^2 * leak μ x q ≤ q * cost μ x q n := by
  rw [leak, cost, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_le_sum ?_
  intro i _
  linarith only [mul_le_mul_of_nonneg_left (majorant hq (x i) n) (hμ i)]

theorem on_support (hμ : ∀ i, 0 ≤ μ i) (hq : 0 < q)
    (hx : ∀ i, 0 < μ i → 0 ≤ x i ∧ x i ≤ q) (n : ℕ) :
    cost μ x q n ≤ corr μ x 0 := by
  refine Finset.sum_le_sum ?_
  intro i _
  rw [pow_zero]
  rcases (hμ i).eq_or_lt with h|h
  · rw [← h,zero_mul,zero_mul]
  obtain ⟨hx₀,hx₁⟩ := hx i h
  have h₀ : -1 ≤ 2*x i/q - 1 := by
    have := div_nonneg (show 0 ≤ 2*x i by linarith) hq.le
    linarith
  have h₁ : 2*x i/q - 1 ≤ 1 := by
    rw [sub_le_iff_le_add,div_le_iff₀ hq]
    linarith
  have hz : (2*x i/q-1)^2 ≤ 1 := by
    linarith only [mul_nonneg (sub_nonneg.mpr h₁) (sub_nonneg.mpr h₀)]
  exact mul_le_mul_of_nonneg_left (inside hz n) h.le

#print axioms majorant
#print axioms bound
#print axioms on_support
end YM.B2Local.Cheb
