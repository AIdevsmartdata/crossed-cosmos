import Mathlib

/-!
Moments of the squared cosine over one short period. The recurrence
comes from integrating the derivative of sin(t) cos(t)^(2m+1).
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real
set_option maxHeartbeats 850000
set_option maxRecDepth 2200

def cs (x : ℝ) := cos (π*x)
def sn (x : ℝ) := sin (π*x)
def c (x : ℝ) := cs x ^ 2
lemma cs_deriv (x : ℝ) : HasDerivAt cs (-π*sn x) x := by
  convert! ((hasDerivAt_id' x).const_mul π).cos using 1
  unfold sn
  ring
lemma sn_deriv (x : ℝ) : HasDerivAt sn (π*cs x) x := by
  convert! ((hasDerivAt_id' x).const_mul π).sin using 1
  unfold cs
  ring

lemma trig (x : ℝ) : sn x ^ 2 + cs x ^ 2 = 1 := sin_sq_add_cos_sq _
lemma c_nonneg (x : ℝ) : 0 ≤ c x := sq_nonneg _
lemma c_le (x : ℝ) : c x ≤ 1 := by
  unfold c
  linarith only [trig x, sq_nonneg (sn x)]

@[fun_prop] lemma cs_cont : Continuous cs := by unfold cs; fun_prop
@[fun_prop] lemma sn_cont : Continuous sn := by unfold sn; fun_prop
@[fun_prop] lemma c_cont : Continuous c := by unfold c; fun_prop

def strip (m : ℕ) (x : ℝ) := sn x * cs x ^ (2*m+1)

lemma strip_deriv (m : ℕ) (x : ℝ) :
    HasDerivAt (strip m) (π*((2*m+2:ℝ)*c x^(m+1) - (2*m+1:ℝ)*c x^m)) x := by
  have he := (sn_deriv x).mul ((cs_deriv x).pow (2*m+1))
  convert! he using 1
  rw [Nat.add_sub_cancel, Pi.pow_apply, pow_succ (cs x), pow_mul]
  push_cast
  unfold c
  linear_combination ((2*(m:ℝ)+1) * π * (cs x ^ 2)^m) * (trig x)

def moment (m : ℕ) := ∫ x in (0:ℝ)..1, c x^m
lemma moment_succ (m : ℕ) :
    moment (m+1) = ((2*m+1:ℝ)/(2*m+2:ℝ)) * moment m := by
  let f (x : ℝ) := π*((2*m+2:ℝ)*c x^(m+1) - (2*m+1:ℝ)*c x^m)
  have hc : Continuous f := by unfold f; fun_prop
  have he : (∫ x in (0:ℝ)..1, f x) = 0 := by
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => strip_deriv m x)
      (hc.intervalIntegrable _ _)]
    simp [strip,sn]
  unfold f at he
  rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_sub,
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul] at he
  · have hh := (mul_eq_zero.mp he).resolve_left pi_ne_zero
    unfold moment
    field_simp
    linarith only [hh]
  all_goals exact Continuous.intervalIntegrable (by fun_prop) _ _

lemma moment_zero : moment 0 = 1 := by simp [moment]
def polynomial (a b d e f t : ℝ) := a + b*t + d*t^2 + e*t^3 + f*t^4

lemma quadrature (a b d e f : ℝ) :
    (∫ x in (0:ℝ)..1, polynomial a b d e f (c x)) =
      a + b/2 + d*3/8 + e*5/16 + f*35/128 := by
  unfold polynomial
  rw [intervalIntegral.integral_add, intervalIntegral.integral_add,
      intervalIntegral.integral_add, intervalIntegral.integral_add,
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_const]
  · have main : (∫ x in (0:ℝ)..1, c x) = moment 1 := by simp [moment]
    rw [main, ← moment, ← moment, ← moment]
    norm_num [show moment 4 = 35/128 by
        norm_num [moment_succ 3, moment_succ 2, moment_succ 1, moment_succ 0, moment_zero],
      moment_succ 2, moment_succ 1, moment_succ 0, moment_zero]
    ring
  all_goals exact Continuous.intervalIntegrable (by fun_prop) _ _

#print axioms quadrature
end Disk.Axis
