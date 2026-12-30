import Contrats
import Sectors

/-!
Two initial remainders from one comparison between squares.
The logarithmic losses on the path (1,1), (3,1), (3,3), (9,3), (9,9)
are nonnegative. Their weighted sum telescopes. Only the two endpoints
are needed from the comparison with the effective density.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open YM.Copies

private theorem triple_log (A : Tension.Sector) {M N : ℕ} (hm : 1 ≤ M) (hn : 1 ≤ N) :
    0 ≤ 3 * Real.log (A.Y M N) - Real.log (A.Y M (3*N)) ∧
    2 * Real.log (1 + A.r M N) ≤ 3 * Real.log (A.Y M N) - Real.log (A.Y M (3*N)) := by
  have hn' : 1 ≤ 3*N := by omega
  have h := A.anti hm hn (show N ≤ 3*N by omega)
  have hp : 1 ≤ 1 + A.r M N := le_add_of_nonneg_right (A.r_nonneg hm hn)
  have hp' : 1 ≤ 1 + A.r M (3*N) := le_add_of_nonneg_right (A.r_nonneg hm hn')
  have hp0 := zero_lt_one.trans_le hp
  have hp0' := zero_lt_one.trans_le hp'
  have hl := Real.log_le_log hp0' (add_le_add (le_refl 1) h)
  rw [A.form M N hm hn, A.form M (3*N) hm hn',
    Real.log_mul (pow_pos (A.top_pos M hm) _).ne' hp0.ne',
    Real.log_mul (pow_pos (A.top_pos M hm) _).ne' hp0'.ne',
    Real.log_pow, Real.log_pow, Nat.cast_mul, Nat.cast_ofNat]
  constructor <;> linarith only [hl, Real.log_nonneg hp]

private theorem residual_log (A : Tension.Sector) {N : ℕ} (hn : 1 ≤ N) {d : ℝ}
    (h : 81 * Real.log (A.Y N N) ≤ d + Real.log (A.Y (9*N) (9*N))) :
    A.r N N ≤ Real.exp d ∧ A.r (3*N) N ≤ Real.exp d := by
  have h3 : 1 ≤ 3*N := by omega
  have h9 : 1 ≤ 9*N := by omega
  have u := triple_log A hn hn
  have v := triple_log A h3 hn
  have w := (triple_log A h3 h3).1
  have z := (triple_log A h9 h3).1
  rw [A.sym N (3*N) hn h3] at u
  rw [show 3*(3*N) = 9*N by omega, A.sym (3*N) (9*N) h3 h9] at w
  rw [show 3*(3*N) = 9*N by omega] at z
  have aux (M : ℕ) (hm : 1 ≤ M) (hi : Real.log (1 + A.r M N) ≤ d) :
      A.r M N ≤ Real.exp d := by
    have hh := (Real.log_le_iff_le_exp (show 0 < 1 + A.r M N from
      add_pos_of_pos_of_nonneg zero_lt_one (A.r_nonneg hm hn))).mp hi
    linarith
  exact ⟨aux N hn (by linarith only [u.1,u.2,v.1,w,z,h]),
    aux (3*N) h3 (by linarith only [u.1,v.1,v.2,w,z,h])⟩

theorem seed_of_square {S : Tension.Sectors} {N : ℕ} {β K : ℝ}
    (hN : 1 ≤ N) (traces : WilsonTraces N β S) (hK : 0 < K)
    (square : boxZ β N false N N ^ 81 ≤ K * boxZ β N false (9*N) (9*N))
    (cube : Yf β N (3*N) (9*N) ^ 3 ≤ (23/20:ℝ) * Yf β N (9*N) (9*N)) :
    Seed S N (Real.exp (Real.log (K*2))) := by
  have h3 : 1 ≤ 3*N := by omega
  have h9 : 1 ≤ 9*N := by omega
  rw [(traces N N hN hN).1,(traces _ _ h9 h9).1] at square
  have bound : S.even.Y N N ^ 81 ≤ (K * 2) * S.even.Y (9*N) (9*N) := by
    refine le_trans (pow_le_pow_left₀ (S.even.Y_pos hN hN).le
      (le_add_of_nonneg_right (S.odd.Y_pos hN hN).le) 81) (square.trans ?_)
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left (by linarith only [S.lt _ _ h9 h9]) hK.le
  have hb := Real.log_le_log (pow_pos (S.even.Y_pos hN hN) _) bound
  rw [Real.log_pow, Real.log_mul (by positivity) (S.even.Y_pos h9 h9).ne'] at hb
  norm_num only [Nat.cast_ofNat] at hb
  obtain ⟨u,v⟩ := residual_log S.even hN hb
  exact ⟨u,v,by rw [traces.even_eq h3 h9,traces.even_eq h9 h9]; exact cube⟩

#print axioms seed_of_square
end TwistedSlab
