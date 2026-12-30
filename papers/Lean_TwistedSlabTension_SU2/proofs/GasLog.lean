import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

set_option autoImplicit false
namespace Tension

/-- Scalar iteration in §4. The mass `total i` includes the good mass `g i`.
The errors indexed by `i` are those of the step from `i + 1` to `i`. -/
theorem gasLog (h : ℕ) (g total a eps eta : ℕ → ℝ)
    (hg : ∀ i ≤ h, 0 < g i)
    (hgt : ∀ i ≤ h, g i ≤ total i)
    (he : ∀ i < h, 0 ≤ eps i)
    (he' : ∀ i < h, eps i ≤ 1 / 2)
    (ha : ∀ i < h, 0 ≤ a (i + 1))
    (htotal : ∀ i < h, (1 - eps i) * total (i + 1) ≤ total i)
    (hgood : ∀ i < h, g i ≤ Real.exp (eta i) * (g (i + 1) + eps i * a (i + 1))) :
    0 ≤ Real.log (total h / g h) ∧
    Real.log (total h / g h) ≤ Real.log (total 0 / g 0) +
      ∑ i ∈ Finset.range h, (eta i + 2 * eps i + eps i * a (i + 1) / g (i + 1)) := by
  constructor
  · apply Real.log_nonneg
    exact (le_div_iff₀ (hg h le_rfl)).mpr (by simpa using hgt h le_rfl)
  rw [add_comm, ← sub_le_iff_le_add,
    ← Finset.sum_range_sub (fun i => Real.log (total i / g i)) h]
  refine Finset.sum_le_sum fun i hi => ?_
  have ih := Finset.mem_range.mp hi
  have gi := hg i ih.le
  have gj := hg (i + 1) ih
  have ti := gi.trans_le (hgt i ih.le)
  have tj := gj.trans_le (hgt (i + 1) ih)
  have e := he i ih
  have half := he' i ih
  have d : 0 < 1 - eps i := by linarith only [half]
  have b := add_pos_of_pos_of_nonneg gj (mul_nonneg e (ha i ih))
  -- The loss of total mass costs at most twice the error.
  have loss : -Real.log (1 - eps i) ≤ 2 * eps i := by
    have hlog := Real.log_le_sub_one_of_pos (inv_pos.mpr d)
    rw [Real.log_inv] at hlog
    have bound : 1 / (1 - eps i) ≤ 1 + 2 * eps i := by
      apply (div_le_iff₀ d).mpr
      nlinarith only [mul_nonneg e (sub_nonneg.mpr half)]
    rw [one_div] at bound
    linarith only [hlog, bound]
  have mass := Real.log_le_log (mul_pos d tj) (htotal i ih)
  rw [Real.log_mul d.ne' tj.ne'] at mass
  have good := Real.log_le_log gi (hgood i ih)
  rw [Real.log_mul (Real.exp_pos _).ne' b.ne', Real.log_exp] at good
  -- Only the additive inflow is divided by the good mass.
  have inflow := Real.log_le_sub_one_of_pos (div_pos b gj)
  rw [Real.log_div b.ne' gj.ne', add_div, div_self gj.ne'] at inflow
  rw [Real.log_div tj.ne' gj.ne', Real.log_div ti.ne' gi.ne']
  linarith only [loss, mass, good, inflow]

#print axioms gasLog

end Tension
