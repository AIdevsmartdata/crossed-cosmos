import NuitDisquePaireDemarrage

/-!
Dyadic continuation. Each interval starts at 3n for n = 4N·2^j.
We propagate both bounds simultaneously, without taking any logarithm
of a remainder that might vanish.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector

def rung (N : ℕ) : ℕ → ℕ
  | 0 => 4*N
  | j+1 => 2*rung N j

variable (S : Sector) {N M : ℕ}

lemma rung_pos (hN : 1 ≤ N) (j : ℕ) : j+1 ≤ rung N j := by
  induction j with
  | zero => rw [rung]; omega
  | succ j ih => rw [rung]; omega

lemma rung_cover (hN : 1 ≤ N) (hM : 12*N ≤ M) :
    ∃ j, 3*rung N j ≤ M ∧ M ≤ 6*rung N j := by
  have he : ∃ j, M ≤ 6*rung N j := ⟨M, by have := rung_pos hN M; omega⟩
  let j := Nat.find he
  refine ⟨j, ?_, Nat.find_spec he⟩
  by_cases h : j = 0
  · rw [h, rung]
    omega
  have hi : j - 1 < Nat.find he := by change j - 1 < j; omega
  have hs : ¬ M ≤ 6*rung N (j-1) := Nat.find_min he hi
  have hh : rung N j = 2*rung N (j-1) := by
    conv => lhs; arg 2; rw [← Nat.sub_add_cancel (by omega : 1 ≤ j)]
    rw [rung]
  omega

lemma pair_rung (hN : 1 ≤ N)
    (seed : S.Y (9*N) (3*N)^3 ≤ 1.00828 * S.Y (9*N) (9*N)) (j : ℕ) :
    S.r (3*rung N j) (rung N j) ≤ 0.00058 ∧
    2.02^2*S.r (3*rung N j) (rung N j) ≤
      Real.exp (-(1.51 / (N:ℝ)) * (rung N j:ℝ)) := by
  induction j with
  | zero =>
    rw [rung]
    have hn : (N:ℝ) ≠ 0 := by positivity
    have he : -(1.51 / (N:ℝ)) * ((4*N:ℕ):ℝ) = -6.04 := by
      push_cast
      field_simp
      ring
    rw [he]
    have hx := S.pair_four hN seed
    exact ⟨hx,(mul_le_mul_of_nonneg_left hx (sq_nonneg _)).trans exp_next⟩
  | succ j ih =>
    rw [rung]
    have hn : 1 ≤ rung N j := by have := rung_pos hN j; omega
    have hz := S.r_nonneg (show 1 ≤ 3*rung N j by omega) hn
    have hu := S.pair_double hn ih.1
    constructor
    · exact hu.trans ((pow_le_pow_left₀ (by positivity)
        (mul_le_mul_of_nonneg_left ih.1 (by norm_num : (0:ℝ) ≤ 2.02)) 2).trans (by norm_num))
    · calc
        _ ≤ 2.02^2 * (2.02*S.r (3*rung N j) (rung N j))^2 :=
          mul_le_mul_of_nonneg_left hu (sq_nonneg _)
        _ = (2.02^2*S.r (3*rung N j) (rung N j))^2 := by ring
        _ ≤ (Real.exp (-(1.51 / (N:ℝ)) * (rung N j:ℝ)))^2 :=
          pow_le_pow_left₀ (by positivity) ih.2 2
        _ = _ := by
          rw [sq,← Real.exp_add]
          congr 1
          push_cast
          ring

#print axioms pair_rung
end Tension.Sector
