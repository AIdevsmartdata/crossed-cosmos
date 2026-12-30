/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this file.
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Data.Finset.Max

/-! A finite positive spectrum and a trace bound at times M and 2M.
The constants are independent of dimension. The trace hypothesis is an input. -/

noncomputable section
namespace YM.Thermal
variable {ι : Type*} [Fintype ι]

theorem rate_of_long_time {a m : ℝ} {D L t : ℕ} (hL : 0 < L)
    (ha : 0 ≤ a) (h : a ^ (D * L) ≤ Real.exp (-m * L)) :
    a ^ (D * t) ≤ Real.exp (-m * t) := by
  have cmp : (a ^ (D * t)) ^ L ≤ (Real.exp (-m * t)) ^ L := by
    calc
      _ = (a ^ (D * L)) ^ t := by rw [← pow_mul, ← pow_mul, Nat.mul_right_comm]
      _ ≤ (Real.exp (-m * L)) ^ t := pow_le_pow_left₀ (pow_nonneg ha _) h _
      _ = _ := by
        rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
        congr 1
        ring
  by_contra! hbad
  exact (not_lt_of_ge cmp) (pow_lt_pow_left₀ hbad (Real.exp_pos _).le hL.ne')

theorem trace_bound (r : ι → ℝ) (i0 : ι) {M : ℕ} {e : ℝ}
    (he : 0 ≤ e) (he' : e ≤ 1) (hr : ∀ i, 0 ≤ r i)
    (hmax : ∀ i, r i ≤ 1) (ht : r i0 = 1)
    (htr : (∑ i, (r i)^M)^2 ≤ (1+e/8)^2 * ∑ i, (r i)^(2*M)) :
    (∑ i, (r i)^M) ≤ 1 + 3*e/8 := by
  have h0 (i : ι) : 0 ≤ (r i)^M := pow_nonneg (hr i) _
  have one : 1 ≤ ∑ i, (r i)^M := by
    simpa [ht] using
      (Finset.single_le_sum (f := fun i => (r i)^M)
        (fun i (_ : i ∈ (Finset.univ : Finset ι)) => h0 i) (Finset.mem_univ i0))
  have small : (∑ i, (r i)^(2*M)) ≤ ∑ i, (r i)^M := by
    apply Finset.sum_le_sum
    intro i _
    have hi : (r i)^M ≤ 1 := pow_le_one₀ (hr i) (hmax i)
    rw [two_mul, pow_add]
    exact mul_le_of_le_one_right (h0 i) hi
  have hc := htr.trans (mul_le_mul_of_nonneg_left small (sq_nonneg _))
  have bound : (∑ i, (r i)^M) ≤ (1+e/8)^2 := by
    apply le_of_mul_le_mul_right _ (lt_of_lt_of_le zero_lt_one one)
    rwa [← sq]
  exact bound.trans (by nlinarith [mul_nonneg he (sub_nonneg.mpr he')])

theorem rates (r : ι → ℝ) (i0 : ι) {M D L t : ℕ} {m : ℝ}
    (hM : M = D*L) (hL : 0 < L) (hm : 0 ≤ m)
    (hr : ∀ i, 0 ≤ r i) (hmax : ∀ i, r i ≤ 1) (ht : r i0 = 1)
    (htr : (∑ i, (r i)^M)^2 ≤
      (1+Real.exp (-m*L)/8)^2 * ∑ i, (r i)^(2*M)) :
    (∀ i, i ≠ i0 → (r i)^(D*t) ≤ Real.exp (-m*t)) ∧
    1 - 1/(∑ i, (r i)^M) ≤ 3*Real.exp (-m*L)/8 := by
  classical
  have he := Real.exp_pos (-m*L)
  have he' : Real.exp (-m*L) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hm) (by positivity))
  have hb := trace_bound r i0 he.le he' hr hmax ht htr
  have h0 (i : ι) : 0 ≤ (r i)^M := pow_nonneg (hr i) _
  constructor
  · intro i hi
    apply rate_of_long_time hL (hr i)
    rw [← hM]
    have hrest := Finset.single_le_sum (f := fun j => (r j)^M)
      (fun j (_ : j ∈ (Finset.univ.erase i0)) => h0 j)
      (Finset.mem_erase.mpr ⟨hi, Finset.mem_univ i⟩)
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i0), ht, one_pow] at hb
    linarith
  · have one : 1 ≤ ∑ i, (r i)^M := by
      simpa [ht] using
        (Finset.single_le_sum (f := fun i => (r i)^M)
          (fun i (_ : i ∈ (Finset.univ : Finset ι)) => h0 i) (Finset.mem_univ i0))
    have hz : 0 < ∑ i, (r i)^M := lt_of_lt_of_le zero_lt_one one
    rw [sub_le_comm, le_div_iff₀ hz]
    nlinarith [mul_nonneg he.le (sub_nonneg.mpr one)]

#print axioms rates

theorem exists_max_of_pos (r : ι → ℝ) {M : ℕ} (hM : 0 < M)
    (hpos : 0 < ∑ i, (r i)^M) (hr : ∀ i, 0 ≤ r i) :
    ∃ i0, (∀ i, r i ≤ r i0) ∧ 0 < r i0 := by
  classical
  have he : ∃ i, 0 < r i := by
    by_contra! h
    apply (not_lt_of_ge _ hpos)
    refine Finset.sum_nonpos ?_
    intro i _
    rw [le_antisymm (h i) (hr i), zero_pow hM.ne']
  obtain ⟨i, hi⟩ := he
  obtain ⟨j, _, hj⟩ := Finset.exists_max_image (Finset.univ : Finset ι) r
    ⟨i, Finset.mem_univ _⟩
  exact ⟨j, fun k => hj k (Finset.mem_univ k), hi.trans_le (hj i (Finset.mem_univ i))⟩

theorem rates_of_max (r : ι → ℝ) (i0 : ι) {M D L t : ℕ} {m : ℝ}
    (hM : M = D*L) (hL : 0 < L) (hm : 0 ≤ m)
    (hr : ∀ i, 0 ≤ r i) (hmax : ∀ i, r i ≤ r i0) (ht : 0 < r i0)
    (htr : (∑ i, (r i)^M)^2 ≤
      (1+Real.exp (-m*L)/8)^2 * ∑ i, (r i)^(2*M)) :
    (∀ i, i ≠ i0 → (r i / r i0)^(D*t) ≤ Real.exp (-m*t)) ∧
    1 - (r i0)^M/(∑ i, (r i)^M) ≤ 3*Real.exp (-m*L)/8 := by
  have norm (a : ℕ) :
      (∑ i, (r i / r i0)^a) = (∑ i, (r i)^a) / (r i0)^a := by
    simp only [div_pow]
    simp only [div_eq_mul_inv, Finset.sum_mul]
  have hnorm : (∑ i, (r i / r i0)^M)^2 ≤
      (1+Real.exp (-m*L)/8)^2 * ∑ i, (r i / r i0)^(2*M) := by
    rw [norm M, norm (2*M), div_pow, ← pow_mul, Nat.mul_comm M 2, ← mul_div_assoc]
    exact div_le_div_of_nonneg_right htr (pow_nonneg ht.le _)
  have h := rates (t:=t) (fun i => r i / r i0) i0 hM hL hm
    (fun i => div_nonneg (hr i) ht.le) (fun i => (div_le_one ht).mpr (hmax i))
    (div_self ht.ne') hnorm
  refine ⟨h.1, ?_⟩
  have hb := h.2
  rw [norm M, one_div, inv_div] at hb
  exact hb

#print axioms rates_of_max
#print axioms exists_max_of_pos
end YM.Thermal
