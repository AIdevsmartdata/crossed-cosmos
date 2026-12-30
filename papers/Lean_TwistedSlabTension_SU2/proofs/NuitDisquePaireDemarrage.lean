import NuitDisquePaireCube
import NuitDisquePaireChiffres

/-!
The initial quotient 1.00828 is sufficient. Moving from 3N to 4N
before the first doubling saves the required numerical slack.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector

variable (S : Sector) {N M n : ℕ}

lemma pair_start (hN : 1 ≤ N)
    (seed : S.Y (9*N) (3*N)^3 ≤ 1.00828 * S.Y (9*N) (9*N))
    (hM : 9*N ≤ M) (hM' : M ≤ 12*N) :
    S.r M (3*N) ≤ 0.0037 := by
  have hn : 1 ≤ 3*N := by omega
  have hm : 1 ≤ M := by omega
  have hx : S.r (3*(3*N)) (3*N) ≤ 0.00276 := by
    refine S.pair_cube hn (by omega) (by norm_num) (by norm_num) ?_
    rw [show (1:ℝ)+3*0.00276=1.00828 by norm_num,show 3*(3*N)=9*N by omega]
    exact seed
  refine S.pair_cube hn hm (by norm_num) (by norm_num) ?_
  refine (S.pair_transport (d:=4) hn (by omega) (by omega)).trans ?_
  refine mul_le_mul_of_nonneg_right ?_ (S.Y_pos hm (by omega)).le
  have hp := S.r_nonneg (show 1 ≤ 3*(3*N) by omega) hn
  exact (pow_le_pow_left₀ (by positivity) (add_le_add (le_refl (1:ℝ)) hx) 4).trans
    (by norm_num)

lemma pair_four (hN : 1 ≤ N)
    (seed : S.Y (9*N) (3*N)^3 ≤ 1.00828 * S.Y (9*N) (9*N)) :
    S.r (3*(4*N)) (4*N) ≤ 0.00058 := by
  have hn : 1 ≤ 3*N := by omega
  have hm : 1 ≤ 12*N := by omega
  have h := S.pair_start hN seed (show 9*N ≤ 12*N by omega) le_rfl
  have hd : ∀ i, S.rel (12*N) i ^ N ≤ 0.156 := by
    intro i
    apply le_of_pow_le_pow_left₀ (by decide : (3:ℕ) ≠ 0) (by norm_num : (0:ℝ) ≤ 0.156)
    rw [← pow_mul,Nat.mul_comm N 3]
    exact (S.one_le hm hn i).trans (h.trans (by norm_num))
  rw [show 3*(4*N)=12*N by omega,show 4*N = 3*N+N by omega]
  exact (S.pair_shift hn hm hd).trans
    ((mul_le_mul_of_nonneg_right h (by norm_num : (0:ℝ) ≤ 0.156)).trans (by norm_num))

lemma pair_inc (hn : 1 ≤ n) (hM : 3*n ≤ M) (hM' : M ≤ 6*n)
    (hx : S.r (3*n) n ≤ 0.00058) : S.r M n ≤ 2.02*S.r (3*n) n := by
  have hm : 1 ≤ M := by omega
  have hp := S.r_nonneg (show 1 ≤ 3*n by omega) hn
  refine S.pair_cube hn hm (by linarith only [hx]) (by positivity) ?_
  exact (S.pair_transport hn hM hM').trans
    (mul_le_mul_of_nonneg_right (power_six hp hx) (S.Y_pos hm (by omega)).le)

lemma pair_double (hn : 1 ≤ n) (hx : S.r (3*n) n ≤ 0.00058) :
    S.r (3*(2*n)) (2*n) ≤ (2.02*S.r (3*n) n)^2 := by
  have hm : 1 ≤ 6*n := by omega
  have hi := S.pair_inc hn (show 3*n ≤ 6*n by omega) le_rfl hx
  rw [show 3*(2*n)=6*n by omega,two_mul]
  refine (S.pair_shift hn hm (S.one_le hm hn)).trans ?_
  rw [← sq]
  exact pow_le_pow_left₀ (S.r_nonneg hm hn) hi 2

#print axioms pair_four
#print axioms pair_double
end Tension.Sector
