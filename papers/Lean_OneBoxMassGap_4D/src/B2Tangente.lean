/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import Mathlib
/-! Scalar estimates only, for the shifted supporting plane of the
Schatten 3/2 bound. A finite list of real numbers is enough for the final
sum. The spectral and Gram input is a separate mathematical obligation. -/
noncomputable section
namespace YM.Collision
set_option autoImplicit false
set_option maxHeartbeats 600000

lemma tangent {y t : ℝ} (hy : 0 ≤ y) (ht : 0 ≤ t) (ht' : t ≤ 1) :
    t^3 + (3/2)*(t-t^2/2)*(y^2-t^2) - (3/8)*t^5 + t^6/16 ≤ y^3 := by
  let v := t - t^2/2
  have hv : 0 ≤ v := by
    unfold v
    nlinarith only [ht,mul_nonneg ht (sub_nonneg.mpr ht')]
  apply sub_nonneg.mp
  rw [show y^3-(t^3 + (3/2)*(t-t^2/2)*(y^2-t^2) - (3/8)*t^5 + t^6/16) =
    (y-v)^2*(y+v/2) by unfold v; ring]
  positivity

lemma young_shift {c u : ℝ} (hl : 0 ≤ c) (hu : 0 ≤ u) :
    -(c^3) ≤ 2*u^3 - 3*c*u^2 := by
  nlinarith only [mul_nonneg (sq_nonneg (u-c)) (show 0 ≤ 2*u+c by positivity)]

lemma allowance {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) :
    (1-t^2)*((t-t^2/2)^3+(3/8)*t^2*Real.sqrt t) ≤ t^2*(1-t) := by
  have h : Real.sqrt t ≤ (1+t)/2 := by
    nlinarith only [Real.sq_sqrt ht,sq_nonneg (Real.sqrt t-1)]
  have he : 0 ≤ (1-t)*((1-t)*(13+4*t)+2*t^3*(4-t)) := by
    have := sub_nonneg.mpr ht'
    have h' : 0 ≤ 4-t := by linarith
    positivity
  have hb : (1+t)*(t*(1-t/2)^3 + (3/8)*Real.sqrt t) ≤ 1 := by
    calc
      _ ≤ (1+t)*(t*(1-t/2)^3 + (3/8)*((1+t)/2)) := by gcongr
      _ ≤ _ := by linarith only [he]
  have hw := mul_le_mul_of_nonneg_left hb
    (mul_nonneg (sq_nonneg t) (sub_nonneg.mpr ht'))
  linarith only [hw]

lemma allowance_gain {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) :
    (1-t^2)*((t-t^2/2)^3+(3/8)*t^2*Real.sqrt t) +
     (3/8)*t^2*(1-t)^2 ≤ t^2*(1-t) := by
  have h : Real.sqrt t ≤ (1+t)/2 := by
    nlinarith only [Real.sq_sqrt ht,sq_nonneg (Real.sqrt t-1)]
  have he : 0 ≤ (1-t)^2*(1+(1-t)*(6+4*t-2*t^2)) := by
    have := sub_nonneg.mpr ht'
    have h' : 0 ≤ 6+4*t-2*t^2 := by nlinarith [mul_nonneg ht this]
    positivity
  have hb : (1+t)*(t*(1-t/2)^3 + (3/8)*Real.sqrt t) + (3/8)*(1-t) ≤ 1 := by
    calc
      _ ≤ (1+t)*(t*(1-t/2)^3 + (3/8)*((1+t)/2)) + (3/8)*(1-t) := by gcongr
      _ ≤ _ := by linarith only [he]
  have hw := mul_le_mul_of_nonneg_left hb
    (mul_nonneg (sq_nonneg t) (sub_nonneg.mpr ht'))
  linarith only [hw]

theorem aggregate {ι : Type*} (s : Finset ι) (d : ι → ℝ) (A D : ℝ)
    (hd : ∀ i ∈ s, 0 ≤ d i) (hd' : ∀ i ∈ s, d i ≤ 1)
    (hn : ∑ i ∈ s, d i ^ 2 = 1)
    (gram : A^2 - (∑ i ∈ s, d i^3) -
      (∑ i ∈ s, (1-(d i)^2)*((d i-(d i)^2/2)^3+(3/8)*(d i)^2*Real.sqrt (d i)))
        ≤ D) : A^2-1 ≤ D := by
  have h : (∑ i ∈ s, (1-(d i)^2)*((d i-(d i)^2/2)^3+(3/8)*(d i)^2*Real.sqrt (d i)))
      ≤ ∑ i ∈ s, (d i^2-d i^3) :=
    Finset.sum_le_sum fun i hi => (allowance (hd i hi) (hd' i hi)).trans_eq (by ring)
  rw [Finset.sum_sub_distrib,hn] at h
  linarith only [h,gram]

#print axioms tangent
#print axioms young_shift
#print axioms allowance
#print axioms allowance_gain
#print axioms aggregate
end YM.Collision
