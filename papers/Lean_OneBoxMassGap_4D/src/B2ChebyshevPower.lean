/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2ChebyshevMat

/-! A powered moment at time 4 n² controls the cost of the packet of width n.
This estimate is for the converse implication only. -/
noncomputable section
namespace YM.B2Local.Cheb
open B2Matrix Matrix
open scoped Matrix BigOperators
set_option autoImplicit false
set_option maxHeartbeats 1300000

lemma wave_pos {z : ℝ} (hz : 1 ≤ z) (n : ℕ) : 0 < wave z n := by
  linarith only [(outside hz n).1, mul_nonneg (sq_nonneg (n:ℝ)) (sub_nonneg.mpr hz)]

lemma wave_ratio {z : ℝ} (hz : 1 ≤ z) (n : ℕ) :
    wave z (n+1) ≤ z^(2*n+1) * wave z n := by
  have hp : 0 < z := by linarith
  induction n with
  | zero => simp [wave]
  | succ k ih =>
    rw [wave_rec]
    apply (mul_le_mul_iff_right₀ (pow_pos hp (2*k+1))).mp
    have hh := mul_nonneg (sq_nonneg (z^(2*k+1)*z - 1)) (wave_pos hz (k+1)).le
    rw [show 2*(k+1)+1 = 2*k+1+2 by omega, pow_add z (2*k+1) 2]
    linarith only [ih,hh]

lemma wave_power {z : ℝ} (hz : 1 ≤ z) (n : ℕ) :
    wave z n ≤ z^(n^2) := by
  induction n with
  | zero => simp [wave]
  | succ k ih =>
    refine (wave_ratio hz k).trans ?_
    rw [show (k+1)^2 = (2*k+1) + k^2 by ring,pow_add z (2*k+1) (k^2)]
    exact mul_le_mul_of_nonneg_left ih (pow_nonneg (zero_le_one.trans hz) _)

lemma power_scalar {x q : ℝ} (hx : 0 ≤ x) (hq : 0 < q) (n : ℕ) :
    wave (2*x/q-1) n ^ 2 ≤ 1 + x^(4*n^2)/q^(4*n^2) := by
  rw [← div_pow]
  rcases le_total x q with h|h
  · have h₀ : -1 ≤ 2*x/q - 1 := by
      have := div_nonneg (show 0 ≤ 2*x by linarith) hq.le
      linarith
    have h₁ : 2*x/q - 1 ≤ 1 := by
      rw [sub_le_iff_le_add,div_le_iff₀ hq]
      linarith
    have hz : (2*x/q-1)^2 ≤ 1 := by
      linarith only [mul_nonneg (sub_nonneg.mpr h₁) (sub_nonneg.mpr h₀)]
    exact (inside hz n).trans (le_add_of_nonneg_right (pow_nonneg (div_nonneg hx hq.le) _))
  have hz : 1 ≤ 2*x/q-1 := by
    rw [le_sub_iff_add_le,le_div_iff₀ hq]; linarith
  have ht : 2*x/q-1 ≤ (x/q)^2 := by
    rw [mul_div_assoc]
    linarith only [sq_nonneg (x/q-1)]
  have he := (wave_power hz n).trans
    (pow_le_pow_left₀ (zero_le_one.trans hz) ht (n^2))
  refine le_trans (pow_le_pow_left₀ (wave_pos hz n).le he 2) ?_
  rw [← pow_mul (x/q) 2 (n^2),← pow_mul,show 2*n^2*2 = 4*n^2 by ring]
  exact le_add_of_nonneg_left zero_le_one

variable {ι : Type*} [Fintype ι] {q : ℝ}

theorem power_bound {μ x : ι → ℝ} (hμ : ∀ i, 0 ≤ μ i)
    (hx : ∀ i, 0 ≤ x i) (hq : 0 < q) (n : ℕ) :
    cost μ x q n ≤ corr μ x 0 + corr μ x (4*n^2) / q^(4*n^2) := by
  rw [cost,corr,corr,Finset.sum_div,← Finset.sum_add_distrib]
  refine Finset.sum_le_sum ?_
  intro i _
  rw [pow_zero,mul_one,mul_div_assoc (μ i) (x i ^ (4*n^2))]
  have he := mul_le_mul_of_nonneg_left (power_scalar (hx i) hq n) (hμ i)
  simpa only [mul_add,mul_one] using he

variable [DecidableEq ι] {M w a n : ℕ} {T : Matrix ι ι ℂ}

theorem span_of_power (hn : 0 < n) (h : 2*w+4*n^2*a < M) :
    2*(w+n*a) < M := by
  have ha := Nat.mul_le_mul_right a (show 2*n ≤ 4*n^2 by nlinarith)
  rw [Nat.mul_assoc] at ha
  omega

theorem packet_reverse (hT : T.IsHermitian) (hr : ∀ i, 0 ≤ hT.eigenvalues i)
    (hz : 0 < Z T M) (X : Matrix ι ι ℂ) (hq : 0 < q)
    (hn : 0 < n) (h : 2*w+4*n^2*a < M) :
    C T (packet T X a q n) M (w+n*a) 0 ≤
      C T X M w 0 + C T X M w (4*n^2*a) / q^(4*n^2) := by
  let U := hT.eigenvectorUnitary
  let A := D hT.eigenvalues
  let X₀ := (rot U).symm X
  have he : T = rot U A := hT.spectral_theorem
  have hx : X = rot U X₀ := ((rot U).apply_symm_apply X).symm
  have hZ : Z T M = Z A M := (congrArg (Z · M) he).trans (rot_Z U A M)
  rw [hZ] at hz
  obtain ⟨hμ,hr'⟩ := diagonal_data hr X₀ hz w a
  have hc : cost (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) q n =
      C T (packet T X a q n) M (w+n*a) 0 := by
    refine (cost_diag _ _ (span_of_power hn h)).trans ?_
    conv_rhs => rw [he,hx,packet_rot,rot_C]
  have hc' (t : ℕ) (ht : 2*w+t*a < M) :
      corr (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) t =
       C T X M w (t*a) := by
    refine (corr_eq _ _ t ht).trans ?_
    conv_rhs => rw [he,hx,rot_C]
  have h₀ := hc' 0 (by rw [Nat.zero_mul]; omega)
  rw [Nat.zero_mul] at h₀
  rw [← hc, ← h₀, ← hc' (4*n^2) h]
  exact power_bound hμ hr' hq n

#print axioms wave_power
#print axioms packet_reverse
end YM.B2Local.Cheb
