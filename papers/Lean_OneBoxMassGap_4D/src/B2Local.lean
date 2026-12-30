/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import Mathlib

/-! Local transitions at a single physical step. Zero-weight transitions
are unconstrained, even at coincident energies. No estimate on the total
number of slow levels and no fourth moment are needed. -/
noncomputable section
namespace YM.B2Local
open scoped BigOperators
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {ι : Type*} [Fintype ι] {μ x : ι → ℝ} {q u : ℝ}

def corr (μ x : ι → ℝ) (t : ℕ) : ℝ := ∑ i, μ i * x i ^ t

def leak (μ x : ι → ℝ) (q : ℝ) : ℝ := ∑ i, μ i * max (x i - q) 0

def band (μ x : ι → ℝ) (q u : ℝ) : ℝ := ∑ i,
  if q ≤ x i ∧ x i ≤ u then μ i else 0

lemma leak_nonneg (hμ : ∀ i, 0 ≤ μ i) : 0 ≤ leak μ x q :=
  Finset.sum_nonneg fun i _ => mul_nonneg (hμ i) (le_max_right _ _)

lemma corr_nonneg (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (t : ℕ) :
    0 ≤ corr μ x t :=
  Finset.sum_nonneg fun i _ => mul_nonneg (hμ i) (pow_nonneg (hx i) _)

lemma pow_sandwich {r : ℝ} (hq : 0 ≤ q) (hr : q ≤ r) (n : ℕ) :
    ((n:ℝ)+1) * (r-q) * q^n ≤ r^(n+1)-q^(n+1) ∧
    r^(n+1)-q^(n+1) ≤ ((n:ℝ)+1) * (r-q) * r^n := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hu := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hq hr (n+1))
      (sub_nonneg.mpr hr)
    have hv := mul_le_mul_of_nonneg_left ih.1 hq
    have hw := mul_le_mul_of_nonneg_left ih.2 (hq.trans hr)
    push_cast
    simp only [pow_succ] at hu hv hw ⊢
    constructor <;> nlinarith only [hu,hv,hw]

lemma pow_leak {r : ℝ} (hq : 0 ≤ q) (hr : 0 ≤ r) (n : ℕ) :
    r^(n+1) ≤ q^(n+1)+((n:ℝ)+1)*max (r-q) 0*r^n ∧
    ((n:ℝ)+1)*q^n*max (r-q) 0 ≤ r^(n+1) := by
  rcases le_total q r with h|h
  · rw [max_eq_left (sub_nonneg.mpr h)]
    have hh := pow_sandwich hq h n
    constructor <;> nlinarith only [hh.1,hh.2,pow_nonneg hq (n+1)]
  · rw [max_eq_right (sub_nonpos.mpr h)]
    simpa using And.intro (pow_le_pow_left₀ hr h (n+1)) (pow_nonneg hr (n+1))

lemma leak_reverse (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q) (n : ℕ) :
    ((n:ℝ)+1)*q^n*leak μ x q ≤ corr μ x (n+1) := by
  rw [leak, Finset.mul_sum]
  refine Finset.sum_le_sum ?_
  intro i _
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left (pow_leak hq (hx i) n).2 (hμ i)

lemma cs (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q) (n : ℕ) :
    (∑ i, μ i * max (x i-q) 0 * x i ^ n) ≤
      Real.sqrt (leak μ x q * corr μ x (2*n+1)) := by
  let a (i : ι) := μ i * max (x i-q) 0
  let b (i : ι) := μ i * x i ^ (2*n+1)
  have ha (i : ι) : 0 ≤ a i := mul_nonneg (hμ i) (le_max_right _ _)
  have hb (i : ι) : 0 ≤ b i := mul_nonneg (hμ i) (pow_nonneg (hx i) _)
  have hu (i : ι) : a i * x i ^ n ≤ Real.sqrt (a i)*Real.sqrt (b i) := by
    rw [← Real.sqrt_mul (ha i), ← Real.sqrt_sq (mul_nonneg (ha i) (pow_nonneg (hx i) n))]
    apply Real.sqrt_le_sqrt
    rw [mul_pow, sq (a i), mul_assoc (a i) (a i)]
    apply mul_le_mul_of_nonneg_left _ (ha i)
    unfold a b
    rw [mul_assoc, ← pow_mul, Nat.mul_comm n 2, pow_succ, mul_comm (x i ^ (2*n))]
    exact mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right (max_le (by linarith) (hx i)) (pow_nonneg (hx i) _)) (hμ i)
  refine (Finset.sum_le_sum (s:=Finset.univ) (fun i _ => hu i)).trans ?_
  have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun i => Real.sqrt (a i)) (fun i => Real.sqrt (b i))
  simp only [Real.sq_sqrt (ha _), Real.sq_sqrt (hb _)] at h
  exact Real.le_sqrt_of_sq_le h

/-- Single-step excess controls all later moments. The last moment is a
two-point function of the same word, at separation 2 t - 1. -/
theorem leak_bound (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q) (n : ℕ) :
    corr μ x (n+1) ≤ q^(n+1)*corr μ x 0 +
      ((n:ℝ)+1) * Real.sqrt (leak μ x q * corr μ x (2*n+1)) := by
  refine le_trans ?_ (add_le_add_right
    (mul_le_mul_of_nonneg_left (cs hμ hx hq n) (by positivity)) _)
  simp only [corr, Finset.mul_sum, ← Finset.sum_add_distrib, pow_zero, mul_one]
  refine Finset.sum_le_sum ?_
  intro i _
  have hh := mul_le_mul_of_nonneg_left (pow_leak hq (hx i) n).1 (hμ i)
  linarith only [hh]

theorem band_reverse (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q) (n : ℕ) :
    q^n * band μ x q u ≤ corr μ x n := by
  rw [band, Finset.mul_sum]
  refine Finset.sum_le_sum ?_
  intro i _
  split_ifs with h
  · rw [mul_comm]
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hq h.1 n) (hμ i)
  · rw [mul_zero]
    exact mul_nonneg (hμ i) (pow_nonneg (hx i) _)

theorem band_bound (hμ : ∀ i, 0 ≤ μ i) (hx : ∀ i, 0 ≤ x i) (hq : 0 ≤ q)
    (hu : 0 < u) (n k : ℕ) :
    corr μ x n ≤ q^n*corr μ x 0 + u^n*band μ x q u + corr μ x (n+k) / u^k := by
  simp only [corr,band, Finset.mul_sum, Finset.sum_div, ← Finset.sum_add_distrib,
    pow_zero, mul_one]
  refine Finset.sum_le_sum ?_
  intro i _
  have h0 := hμ i
  have h1 := hx i
  have hv : 0 ≤ μ i * x i ^ (n + k) / u ^ k := by positivity
  split_ifs with h
  · have hh := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ h1 h.2 n) h0
    linarith only [hh,hv,mul_nonneg (pow_nonneg hq n) h0]
  · rw [mul_zero,add_zero]
    rcases lt_or_ge (x i) q with hq'|hq'
    · have hh := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ h1 hq'.le n) h0
      linarith only [hh,hv]
    · have hu' := lt_of_not_ge (fun e => h ⟨hq',e⟩)
      refine le_trans ?_ (le_add_of_nonneg_left (mul_nonneg (pow_nonneg hq _) h0))
      rw [le_div_iff₀ (by positivity : 0 < u^k), pow_add, ← mul_assoc]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hu.le hu'.le _) (by positivity)

#print axioms leak_bound
#print axioms leak_reverse
#print axioms band_bound
#print axioms band_reverse
end YM.B2Local
