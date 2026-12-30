import NuitSignBMarkovMasque

/-! Exact moments of the stationary telegraph law for arbitrary selections
of observation times. Nonnegative waits ensure nonnegative probabilities. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.Markov
set_option maxHeartbeats 550000

lemma conditional_moment (ts : List ℝ) (x : Bool) (a : Path ts.length) :
    ∑ p, given ts x p * code a p = conditional (masked ts a) x := by
  induction ts generalizing x with
  | nil => simp [given,code,conditional,masked,waits,phase]
  | cons t ts ih =>
    refine (sum_paths (n := ts.length) (fun p => given (t::ts) x p * code a p)).trans ?_
    rw [masked,← update]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [← ih,Finset.mul_sum]
    refine Finset.sum_congr rfl fun p _ => ?_
    rw [given,code_cons,push_zero,tail_push]
    ring

theorem selected (ts : List ℝ) (a : Path ts.length) :
    ∑ p, law ts p * code a p = telegraph (masked ts a) := by
  unfold law
  simp only [Finset.sum_mul,mul_assoc]
  rw [Finset.sum_comm]
  simp only [← Finset.mul_sum,conditional_moment]
  rw [Finset.mul_sum, average]

theorem moment (ts : List ℝ) :
    ∑ p, law ts p * ∏ i, val (p i) = telegraph ts := by
  simpa only [code,if_true,masked_all] using selected ts (fun _ => true)

lemma empty : ∑ p, law [] p * ∏ i, val (p i) = 1 := by
  rw [moment]
  simp [telegraph,phase,waits]

#print axioms moment
#print axioms selected
#print axioms empty
end Tension.Telegraph.Markov
