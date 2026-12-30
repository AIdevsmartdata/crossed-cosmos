/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import Mathlib
/-! Scalar part only: the Hilbert-Schmidt lower bounds must be supplied.
The finite sum indexes the states other than a chosen largest eigenvalue. -/
noncomputable section
namespace YM.Collision
open scoped BigOperators
set_option autoImplicit false
set_option maxHeartbeats 600000

lemma price (w δ : ℝ) :
    4*w*(1-w) ≤ (1+4*w*(1-w))*(δ^2+4*w*(1-w)*(1-δ)^2) := by
  nlinarith only [sq_nonneg ((1+4*w*(1-w))*δ-4*w*(1-w))]

theorem cutoff {w D δ : ℝ} (hw : 0 ≤ w) (hw' : w ≤ 1)
    (tail : w^2 ≤ D) (gram : δ^2+4*w*(1-w)*(1-δ)^2 ≤ D)
    (hD : D ≤ 0.0869) : 40*w < 1-w := by
  have he := (price w δ).trans
    (mul_le_mul_of_nonneg_left (gram.trans hD)
      (by have := sub_nonneg.mpr hw'; positivity))
  have hl : w < 0.3 := by nlinarith
  by_contra! h
  have h₁ : 0 ≤ (41*w-1)*(40-41*w) :=
    mul_nonneg (by linarith) (by linarith)
  nlinarith only [he,h₁]

theorem concentration {ι : Type*} (s : Finset ι) (x : ι → ℝ)
    (hx : ∀ i ∈ s, 0 ≤ x i) (hs : ∑ i ∈ s, x i ^ 2 ≤ 1/40) :
    (1+∑ i ∈ s, x i ^ 3)^4 ≤ (1.01402:ℝ)*(1+∑ i ∈ s, x i ^ 4)^3 := by
  let v : ℝ := 0.15812
  let A : ℝ := 1+∑ i ∈ s, x i ^ 3
  let B : ℝ := 1+∑ i ∈ s, x i ^ 4
  let a := 1+v^3
  let b := 1+v^4
  have hv : 0 ≤ v := by norm_num [v]
  have hc : 0 ≤ v-2*v^2 := by norm_num [v]
  have h₂ : (∑ i ∈ s, x i ^ 2) ≤ v^2 := hs.trans (by norm_num [v])
  have hi (i : ι) (h : i ∈ s) : x i ≤ v := by
    have := (Finset.single_le_sum (f:=fun i => x i ^ 2)
      (fun j _ => sq_nonneg _) h).trans h₂
    nlinarith only [this,hv]
  have h₄ : B ≤ b := by
    apply add_le_add_right
    calc
      _ ≤ ∑ i ∈ s, v^2*x i^2 := Finset.sum_le_sum fun i h => by
        rw [show x i^4=x i^2*x i^2 by ring]
        exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (hx i h) (hi i h) 2) (sq_nonneg _)
      _ ≤ _ := by
        rw [← Finset.mul_sum, show v^4=v^2*v^2 by ring]
        exact mul_le_mul_of_nonneg_left h₂ (sq_nonneg _)
  have he : A-2*B ≤ a-2*b := by
    have hs' : ∑ i ∈ s, (x i^3-2*x i^4) ≤ (v-2*v^2)*v^2 := by
      calc
        _ ≤ ∑ i ∈ s, (v-2*v^2)*x i^2 := Finset.sum_le_sum fun i h => by
          have H := mul_nonneg (mul_nonneg (sub_nonneg.mpr (hi i h))
            (show 0 ≤ 1-2*v-2*x i from sub_nonneg.mpr ((mul_le_mul_of_nonneg_left (hi i h) (by norm_num : (0:ℝ) ≤ 2)).trans (by norm_num [v])))) (sq_nonneg (x i))
          nlinarith only [H]
        _ ≤ _ := by
          rw [← Finset.mul_sum]
          exact mul_le_mul_of_nonneg_left h₂ hc
    rw [Finset.sum_sub_distrib,← Finset.mul_sum] at hs'
    dsimp [A,B,a,b]
    linarith
  have hA : 0 ≤ A := add_nonneg zero_le_one
    (Finset.sum_nonneg fun i h => pow_nonneg (hx i h) _)
  have hB : 0 ≤ B := by unfold B; positivity
  have hba : a ≤ 2*b := by norm_num [a,b,v]
  have hb : 0 < b := by norm_num [b,v]
  have hz : A*b ≤ a*B := by
    nlinarith only [mul_le_mul_of_nonneg_right he hb.le,
      mul_nonneg (sub_nonneg.mpr hba) (sub_nonneg.mpr h₄)]
  have heq : a^4 ≤ (1.01402:ℝ)*b^3 := by norm_num [a,b,v]
  change A^4 ≤ 1.01402*B^3
  apply le_of_mul_le_mul_right _ (pow_pos hb 4)
  calc
    _ = (A*b)^4 := (mul_pow ..).symm
    _ ≤ (a*B)^4 := pow_le_pow_left₀ (mul_nonneg hA hb.le) hz 4
    _ ≤ 1.01402*b^3*B^4 := by
      rw [mul_pow]; exact mul_le_mul_of_nonneg_right heq (by positivity)
    _ ≤ 1.01402*B^3*b^4 := by
      calc
        _ = (1.01402*(B^3*b^3))*B := by ring
        _ ≤ (1.01402*(B^3*b^3))*b := mul_le_mul_of_nonneg_left h₄ (by positivity)
        _ = _ := by ring
#print axioms cutoff
#print axioms concentration
end YM.Collision
