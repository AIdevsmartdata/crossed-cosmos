/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Local
import B2Matrice

/-! Local criterion for positive matrices. The penalty W uses no division
by an eigenvalue. Its normalization is the full thermal partition function.
The same lag D is used at every physical time. -/
noncomputable section
namespace YM.B2Local
open B2Matrix Matrix
open scoped Matrix BigOperators
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {r : ι → ℝ} {M w a : ℕ}
    {T X : Matrix ι ι ℂ} {q : ℝ}

def weight (r : ι → ℝ) (X : Matrix ι ι ℂ) (M w : ℕ) (p : ι×ι) :=
  r p.1 ^ (M-2*w) * ‖X p.2 p.1‖^2 / Z (D r) M

def ratio (r : ι → ℝ) (a : ℕ) (p : ι×ι) := (r p.2 / r p.1)^a

def toll (r : ι → ℝ) (X : Matrix ι ι ℂ) (M w a : ℕ) (q : ℝ) :=
  ∑ p : ι×ι, r p.1 ^ (M-2*w-a) * ‖X p.2 p.1‖^2 *
    max (r p.2 ^ a - q * r p.1 ^ a) 0 / Z (D r) M

def W (hT : T.IsHermitian) (X : Matrix ι ι ℂ) (M w a : ℕ) (q : ℝ) : ℝ :=
  toll hT.eigenvalues ((rot hT.eigenvectorUnitary).symm X) M w a q

lemma split_pow {s : ℕ} (u v : ℝ) (h : 2*w+s < M) :
    u^(M-2*w) * (v/u)^s = u^(M-2*w-s) * v^s := by
  by_cases hu : u = 0
  · rw [hu,zero_pow (show M-2*w ≠ 0 by omega),
      zero_pow (show M-2*w-s ≠ 0 by omega), zero_mul, zero_mul]
  rw [div_pow, ← mul_div_assoc, div_eq_iff (pow_ne_zero _ hu)]
  conv_lhs => rw [show M-2*w = M-2*w-s+s by omega, pow_add]
  ring

lemma corr_eq (r : ι → ℝ) (X : Matrix ι ι ℂ) (t : ℕ)
    (h : 2*w+t*a < M) :
    corr (weight r X M w) (ratio r a) t = C (D r) X M w (t*a) := by
  rw [C_eq, corr, Fintype.sum_prod_type, Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro i _
  rw [B2Matrix.col, Finset.mul_sum, Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro j _
  simp only [weight,ratio, ← pow_mul, Nat.mul_comm a t]
  have hw := split_pow (r i) (r j) h
  linear_combination (‖X j i‖^2 / Z (D r) M) * hw


lemma leak_eq (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ)
    (h : 2*w+a < M) :
    leak (weight r X M w) (ratio r a) q = toll r X M w a q := by
  apply Finset.sum_congr rfl
  rintro ⟨i,j⟩ _
  simp only [weight,ratio]
  have hm : r i ^ (M-2*w) * max ((r j / r i)^a - q) 0 =
      r i ^ (M-2*w-a) * max (r j^a - q * r i^a) 0 := by
    rw [mul_max_of_nonneg _ _ (pow_nonneg (hr i) _),
      mul_max_of_nonneg _ _ (pow_nonneg (hr i) _), mul_zero, mul_zero,
      mul_sub, split_pow _ _ h, mul_sub]
    congr 2
    conv_lhs => rw [show M-2*w = M-2*w-a+a by omega, pow_add]
    ring
  linear_combination (‖X j i‖^2 / Z (D r) M) * hm

lemma diagonal_data (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ)
    (hz : 0 < Z (D r) M) (w a : ℕ) :
    (∀ i, 0 ≤ weight r X M w i) ∧ (∀ i, 0 ≤ ratio r a i) := by
  constructor
  · intro p
    exact div_nonneg (mul_nonneg (pow_nonneg (hr _) _) (sq_nonneg _)) hz.le
  · intro p
    exact pow_nonneg (div_nonneg (hr _) (hr _)) _


theorem matrix_bounds (hT : T.IsHermitian) (hr : ∀ i, 0 ≤ hT.eigenvalues i)
    (hz : 0 < Z T M) (X : Matrix ι ι ℂ) (hq : 0 ≤ q) (n : ℕ)
    (hl : 2*w+(2*n+1)*a < M) :
    0 ≤ W hT X M w a q ∧
    0 ≤ C T X M w ((2*n+1)*a) ∧
    C T X M w ((n+1)*a) ≤ q^(n+1) * C T X M w 0 +
      ((n:ℝ)+1) * Real.sqrt (W hT X M w a q * C T X M w ((2*n+1)*a)) ∧
    ((n:ℝ)+1) * q^n * W hT X M w a q ≤ C T X M w ((n+1)*a) := by
  let U := hT.eigenvectorUnitary
  let A := D hT.eigenvalues
  let X₀ := (rot U).symm X
  have he : T = rot U A := hT.spectral_theorem
  have hx : X = rot U X₀ := ((rot U).apply_symm_apply X).symm
  have ha : Z T M = Z A M := (congrArg (Z · M) he).trans (rot_Z U A M)
  have hc (t : ℕ) (h : 2*w+t*a < M) :
      corr (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) t =
       C T X M w (t*a) := by
    refine (corr_eq _ _ t h).trans ?_
    conv_rhs => rw [he,hx,rot_C]
  have h1 : 2*w+(n+1)*a < M := lt_of_le_of_lt
    (Nat.add_le_add_left (Nat.mul_le_mul_right a (show n+1 ≤ 2*n+1 by omega)) _) hl
  have h2 : a ≤ (n+1)*a := by rw [Nat.add_mul, Nat.one_mul]; omega
  have hz0 := hc 0 (by rw [Nat.zero_mul]; omega)
  rw [Nat.zero_mul] at hz0
  have hh : leak (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) q =
      W hT X M w a q := leak_eq hr X₀ (by omega)
  rw [ha] at hz
  obtain ⟨hμ,hr'⟩ := diagonal_data hr X₀ hz w a
  rw [← hh,← hc (n+1) h1,← hc (2*n+1) hl, ← hz0]
  exact ⟨leak_nonneg hμ, corr_nonneg hμ hr' _, leak_bound hμ hr' hq n,
    leak_reverse hμ hr' hq n⟩

#print axioms matrix_bounds
end YM.B2Local
