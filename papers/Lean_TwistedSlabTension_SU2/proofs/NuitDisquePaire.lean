import NuitDisquePaireDoublement

/-!
For either parity, a single cubic quotient estimate implies a uniform
relative eigenvalue bound and exponential decay of the entire trace
after removal of one leading eigenvalue.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector

variable (S : Sector) {N : ℕ}

lemma pair_at (hN : 1 ≤ N)
    (seed : S.Y (9*N) (3*N)^3 ≤ 1.00828 * S.Y (9*N) (9*N)) (M : ℕ) (hM : 9*N ≤ M) :
    ∃ n : ℕ, 1 ≤ n ∧ 3*n ≤ M ∧
      S.r M n ≤ (1/2:ℝ)*Real.exp (-(1.51 / (N:ℝ)) * (n:ℝ)) := by
  by_cases h : M ≤ 12*N
  · refine ⟨3*N, by omega, by omega, ?_⟩
    have hn : (N:ℝ) ≠ 0 := by positivity
    have he : -(1.51 / (N:ℝ)) * ((3*N:ℕ):ℝ) = -4.53 := by
      push_cast
      field_simp
      ring
    rw [he]
    exact (S.pair_start hN seed hM h).trans exp_start
  · obtain ⟨j,hL,hU⟩ := rung_cover hN (show 12*N ≤ M by omega)
    have hn : 1 ≤ rung N j := by have := rung_pos hN j; omega
    refine ⟨rung N j, hn, hL, ?_⟩
    have hz := S.r_nonneg (show 1 ≤ 3*rung N j by omega) hn
    obtain ⟨hx,he⟩ := S.pair_rung hN seed j
    exact (S.pair_inc hn hL hU hx).trans (by linarith only [hz,he])

theorem pair (hN : 1 ≤ N)
    (seed : S.Y (9*N) (3*N)^3 ≤ 1.00828 * S.Y (9*N) (9*N)) (M : ℕ) (hM : 9*N ≤ M) :
    (∀ i, S.rel M i ≤ Real.exp (-(1.51 / (N:ℝ)))) ∧
      ∀ t : ℕ, M ≤ 3*t → S.r M t ≤ (1/2:ℝ)*Real.exp (-(1.51 / (N:ℝ)) * (t:ℝ)) := by
  obtain ⟨n,hn,hL,hx⟩ := S.pair_at hN seed M hM
  have hm : 1 ≤ M := by omega
  have hr : ∀ i, S.rel M i ≤ Real.exp (-(1.51 / (N:ℝ))) := by
    intro i
    apply le_of_pow_le_pow_left₀ (show n ≠ 0 by omega) (Real.exp_pos _).le
    rw [← Real.exp_nat_mul,mul_comm (n:ℝ)]
    exact (S.one_le hm hn i).trans (hx.trans (mul_le_of_le_one_left
      (Real.exp_pos _).le (by norm_num)))
  refine ⟨hr, ?_⟩
  intro t ht
  have hnt : n ≤ t := by omega
  have hs := S.pair_shift hn hm
    (fun i => pow_le_pow_left₀ (S.bounded M i hm).1 (hr i) (t-n))
  rw [Nat.add_sub_of_le hnt] at hs
  refine (hs.trans (mul_le_mul_of_nonneg_right hx (by positivity))).trans_eq ?_
  rw [← Real.exp_nat_mul,mul_assoc,← Real.exp_add,Nat.cast_sub hnt]
  congr 2
  ring

#print axioms pair
end Tension.Sector
