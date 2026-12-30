import NuitSignDPath

/-! Normalization of the finite path weights obtained from the two
complementary measurement operators. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Markov
open scoped InnerProductSpace
set_option maxHeartbeats 550000

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {P U : E →L[ℝ] E} {ψ φ : E} {d η : ℝ}

omit [InnerProductSpace ℝ E] in
lemma sum_vec_paths {n : ℕ} (f : Path (n+1) → E) :
    ∑ p, f p = ∑ x : Bool, ∑ q : Path n, f (push x q) := by
  rw [← Equiv.sum_comp (splitPath n),Fintype.sum_prod_type]
  rfl

lemma sum_pick (U : E →L[ℝ] E) (v : E) : ∑ x, pick U x v = v := by
  rw [Fintype.sum_bool]
  simp only [pick,val,Bool.false_eq_true,if_false,if_true]
  module

lemma vacuum_power (s : System P U ψ φ d η) (n : ℕ) : (P ^ n) ψ = ψ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ']
    change P ((P^n) ψ) = ψ
    rw [ih,s.top]

lemma path_vec_sum (s : System P U ψ φ d η) (ts : List ℝ) :
    ∑ p, pathVec P U ψ d ts p = ψ := by
  induction ts with
  | nil => simp [pathVec]
  | cons t ts ih =>
    refine (sum_vec_paths (n := ts.length) (pathVec P U ψ d (t::ts))).trans ?_
    rw [Finset.sum_comm]
    simp only [pathVec,push_zero,tail_push,← map_sum,sum_pick,ih,vacuum_power s]

theorem path_norm (s : System P U ψ φ d η) (ts : List ℝ) :
    ∑ p, pathWeight P U ψ d ts p = 1 := by
  unfold pathWeight
  rw [← inner_sum,path_vec_sum s,real_inner_self_eq_norm_sq,s.vacuum,one_pow]

#print axioms path_norm
end Tension.Telegraph
