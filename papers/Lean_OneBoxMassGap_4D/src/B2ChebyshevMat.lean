/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Chebyshev
import B2LocalMat

/-! A directly evaluated filter. No spectral decomposition, inverse
matrix or division by an eigenvalue occurs in packet or the bound.
The proof uses the spectral decomposition of the positive matrix. -/
noncomputable section
namespace YM.B2Local.Cheb
open B2Matrix Matrix
open scoped Matrix BigOperators
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {r : ι → ℝ} {M w a n : ℕ}
    {T X : Matrix ι ι ℂ} {q : ℝ}

def advance (T X : Matrix ι ι ℂ) (a : ℕ) (q : ℝ) :=
  ((2 / q : ℝ) : ℂ) • (T^a * X) - X * T^a

def packet (T X : Matrix ι ι ℂ) (a : ℕ) (q : ℝ) : ℕ → Matrix ι ι ℂ
  | 0 => X
  | 1 => advance T X a q
  | k+2 => (2 : ℂ) • advance T (packet T X a q (k+1)) a q -
      packet T X a q k * T^a * T^a

lemma packet_step (T X : Matrix ι ι ℂ) (a : ℕ) (q : ℝ) (k : ℕ) :
    packet T X a q (k+2) =
      (2 : ℂ) • advance T (packet T X a q (k+1)) a q -
      packet T X a q k * T^a * T^a := by rw [packet]

lemma packet_rot (U : unitary (Matrix ι ι ℂ)) (T X : Matrix ι ι ℂ) (a : ℕ)
    (q : ℝ) (n : ℕ) :
    packet (rot U T) (rot U X) a q n = rot U (packet T X a q n) := by
  induction n using Nat.twoStepInduction with
  | zero => simp [packet]
  | one => simp [packet, advance, map_smul]
  | more n h h' =>
    rw [packet_step,packet_step,h,h']
    simp only [advance,map_smul,map_sub,map_mul,map_pow]

lemma advance_apply (r : ι → ℝ) (X : Matrix ι ι ℂ) (a : ℕ)
    (q : ℝ) (j i : ι) :
    advance (D r) X a q j i = ((2/q * r j ^ a - r i ^ a : ℝ) : ℂ) * X j i := by
  simp only [advance,Matrix.sub_apply,Matrix.smul_apply,smul_eq_mul,Dpow,
    Matrix.diagonal_mul, Matrix.mul_diagonal]
  push_cast
  ring

lemma packet_apply (r : ι → ℝ) (X : Matrix ι ι ℂ) (a : ℕ)
    (q : ℝ) (n : ℕ) (j i : ι) (hi : r i ≠ 0) :
    packet (D r) X a q n j i =
      (((r i ^ a)^n * wave (2*(r j / r i)^a/q-1) n : ℝ) : ℂ) * X j i := by
  let z := 2*(r j / r i)^a/q-1
  have he : 2/q * r j ^ a - r i ^ a = z * r i ^ a := by
    unfold z
    rw [div_pow]
    field_simp
  induction n using Nat.twoStepInduction with
  | zero => simp [packet,wave]
  | one =>
    rw [packet,advance_apply,he,wave]
    unfold z
    ring_nf
  | more k h h' =>
    rw [packet_step,Matrix.sub_apply,Matrix.smul_apply,smul_eq_mul,advance_apply,he,
      h',Dpow,Matrix.mul_diagonal,Matrix.mul_diagonal,h,wave_rec]
    unfold z
    push_cast
    ring

theorem cost_diag (r : ι → ℝ) (X : Matrix ι ι ℂ)
    (h : 2*(w+n*a) < M) :
    cost (weight r X M w) (ratio r a) q n =
      C (D r) (packet (D r) X a q n) M (w+n*a) 0 := by
  rw [cost,C_eq,Fintype.sum_prod_type,Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro i _
  rw [B2Matrix.col,Finset.mul_sum,Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro j _
  simp only [weight,ratio,pow_zero,one_mul,Nat.sub_zero]
  by_cases hi : r i = 0
  · rw [hi, zero_pow (show M-2*w ≠ 0 by omega),
        zero_pow (show M-2*(w+n*a) ≠ 0 by omega)]
    simp
  rw [packet_apply r X a q n j i hi,norm_mul,Complex.norm_real,Real.norm_eq_abs,
    mul_pow,sq_abs,mul_pow,← pow_mul,← pow_mul]
  have he : M-2*w = M-2*(w+n*a) + a*n*2 := by
    rw [Nat.mul_comm a n]; omega
  rw [he,pow_add]
  ring

/-- Bound on the same one-step toll W as in B2LocalMat.
The right-hand side is a single zero-lag trace of the extended insertion. -/
theorem matrix_bound (hT : T.IsHermitian) (hr : ∀ i, 0 ≤ hT.eigenvalues i)
    (hz : 0 < Z T M) (X : Matrix ι ι ℂ) (hq : 0 < q)
    (ha : 2*w+a < M) (h : 2*(w+n*a) < M) :
    8*(n:ℝ)^2 * W hT X M w a q ≤ q * C T (packet T X a q n) M (w+n*a) 0 := by
  let U := hT.eigenvectorUnitary
  let A := D hT.eigenvalues
  let X₀ := (rot U).symm X
  have he : T = rot U A := hT.spectral_theorem
  have hx : X = rot U X₀ := ((rot U).apply_symm_apply X).symm
  have hZ : Z T M = Z A M := (congrArg (Z · M) he).trans (rot_Z U A M)
  rw [hZ] at hz
  have hμ := (diagonal_data hr X₀ hz w a).1
  have hh : leak (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) q =
      W hT X M w a q := leak_eq hr X₀ ha
  have hc : cost (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) q n =
      C T (packet T X a q n) M (w+n*a) 0 := by
    refine (cost_diag _ _ h).trans ?_
    conv_rhs => rw [he,hx,packet_rot,rot_C]
  rw [← hh, ← hc]
  exact bound hμ hq n

#print axioms matrix_bound
end YM.B2Local.Cheb
