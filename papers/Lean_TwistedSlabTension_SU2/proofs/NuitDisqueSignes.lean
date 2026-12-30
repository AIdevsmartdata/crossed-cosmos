import Mathlib

/-!
Product law for the auxiliary centre signs. The conditional mean of
their ordered product is bounded in absolute value by the product of
the individual bounds. This estimate does not depend on the mesh being
in the asymptotic range.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab.Signs
open Real MeasureTheory
set_option maxHeartbeats 650000

lemma tanh_pos {x : ℝ} (hx : 0 < x) : 0 < Real.tanh x := by
  rw [Real.tanh_eq_sinh_div_cosh]
  apply div_pos _ (Real.cosh_pos _)
  rw [Real.sinh_eq]
  exact div_pos (sub_pos.mpr (Real.exp_lt_exp.mpr (by linarith))) (by norm_num)

lemma tanh_bound {x a : ℝ} (h : x ≤ a) :
    Real.exp x - Real.exp (-x) ≤ Real.tanh a * (Real.exp x + Real.exp (-x)) := by
  have he : Real.exp x * Real.exp (-a) ≤ Real.exp a * Real.exp (-x) := by
    rw [← Real.exp_add,← Real.exp_add]
    exact Real.exp_le_exp.mpr (by linarith)
  rw [Real.tanh_eq_sinh_div_cosh,div_mul_eq_mul_div,le_div_iff₀ (Real.cosh_pos _),
    Real.sinh_eq,Real.cosh_eq]
  nlinarith only [he]

lemma tanh_abs {x a : ℝ} (h : |x| ≤ a) :
    |Real.exp x - Real.exp (-x)| ≤ Real.tanh a * (Real.exp x + Real.exp (-x)) := by
  obtain ⟨hl,hu⟩ := abs_le.mp h
  have he := tanh_bound (x := -x) (a := a) (by linarith)
  rw [neg_neg,add_comm] at he
  exact abs_le.mpr ⟨by linarith only [he],tanh_bound hu⟩

def sign (s : Bool) : ℝ := if s then -1 else 1
def term (β c : ℝ) (s : Bool) := Real.exp (β * sign s * c)

lemma single {β c C : ℝ} (hb : 0 < β) (hc : |c| ≤ C) :
    |∑ s, sign s * term β c s| ≤ Real.tanh (β*C) * ∑ s, term β c s := by
  have he : |β*c| ≤ β*C := by
    rw [abs_mul,abs_of_pos hb]
    exact mul_le_mul_of_nonneg_left hc hb.le
  rw [Fintype.sum_bool,Fintype.sum_bool]
  simp only [sign,term,if_true,Bool.false_eq_true,if_false,mul_neg_one,mul_one,
    neg_mul,one_mul]
  rw [add_comm (-Real.exp _),← sub_eq_add_neg,add_comm (Real.exp (-_))]
  exact tanh_abs he

variable {I : Type*} [Fintype I] [DecidableEq I]

def parity (s : I → Bool) := ∏ i, sign (s i)
def weight (β : ℝ) (c : I → ℝ) (s : I → Bool) := ∏ i, term β (c i) (s i)

omit [DecidableEq I] in
lemma parity_sq (s : I → Bool) : parity s ^ 2 = 1 := by
  rw [parity,← Finset.prod_pow]
  exact Finset.prod_eq_one fun i _ => by cases h : s i <;> norm_num [sign]

lemma parity_sum (I : Type*) [Fintype I] [DecidableEq I] [Nonempty I] :
    ∑ s : I → Bool, parity s = 0 := by
  unfold parity
  rw [← Fintype.prod_sum (κ := fun _ => Bool) (fun _ : I => sign)]
  exact Finset.prod_eq_zero (Finset.mem_univ (Classical.arbitrary I))
    (by norm_num [Fintype.sum_bool,sign])

lemma conditional {β C : ℝ} (hb : 0 < β) (c : I → ℝ) (hc : ∀ i, |c i| ≤ C) :
    (∑ s, parity s * weight β c s) ≤ Real.tanh (β*C)^Fintype.card I * ∑ s, weight β c s := by
  unfold parity weight
  simp_rw [← Finset.prod_mul_distrib]
  rw [← Fintype.prod_sum (κ := fun _ => Bool) (fun i s => sign s * term β (c i) s),
    ← Fintype.prod_sum (κ := fun _ => Bool) (fun i => term β (c i))]
  apply (le_abs_self _).trans
  rw [Finset.abs_prod]
  apply (Finset.prod_le_prod (fun _ _ => abs_nonneg _) (fun i _ => single hb (hc i))).trans_eq
  rw [Finset.prod_mul_distrib,Finset.prod_const,Finset.card_univ]

#print axioms conditional
end TwistedSlab.Signs
