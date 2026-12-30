import Scales
import Step

/-! A summable budget for the two expansions of a square. -/
set_option autoImplicit false
noncomputable section
namespace Tension
variable {S : Sectors} {N k : ℕ} {Lstar H ρ : ℝ} {D : Bands S N k Lstar}

theorem Test.initial (h : Test S N k Lstar H ρ D) :
    Budget S D N N (3*H+6) := by
  have hn := h.size
  have hz : S.Z N N ≤ 2*S.even.Y N N := by
    unfold Sectors.Z
    linarith [S.lt N N hn hn]
  have hz0 : 0 ≤ S.Z N N := by
    unfold Sectors.Z
    exact add_nonneg (S.even.Y_pos hn hn).le (S.odd.Y_pos hn hn).le
  have hh := h.square.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz0 hz k)
    (show (0:ℝ) ≤ 1/16 by norm_num))
  rw [mul_pow] at hh
  unfold Budget
  rw [Real.exp_neg, ← div_eq_inv_mul]
  apply (le_div_iff₀ (Real.exp_pos _)).mpr
  apply le_of_mul_le_mul_left _ (show (0 : ℝ) < 2 ^ k by positivity)
  linarith only [hh]

theorem Test.first_side (h : Test S N k Lstar H ρ D) :
    Budget S D (9*N) (9*N) 4 := by
  have h1 := h.initial.time h le_rfl le_rfl (show N ≤ 3*N by omega)
    (y := 2*H+6) (by linarith [h.first])
  have h2 := h1.space h le_rfl (by omega) (show N ≤ 3*N by omega)
    (y := H+6) (by linarith [h.second])
  have h3 := h2.time h (by omega) (by omega) (show 3*N ≤ 9*N by omega)
    (y := 6) (by linarith [(S.even.anti (by have := h.size; omega : 1 ≤ 3*N)
      h.size (show N ≤ 3*N by omega)).trans h.second])
  exact h3.space h (by omega) (by omega) (by omega) (by linarith [h.start])

theorem Test.paid (h : Test S N k Lstar H ρ D) (j : ℕ) :
    Budget S D (side N j) (side N j) (2+2*(1/2:ℝ)^j) := by
  induction j with
  | zero =>
    rw [side_zero]
    convert h.first_side using 1
    norm_num
  | succ j ih =>
    let L := side N j
    have hn : N ≤ L := by have := side_large N j; unfold L; omega
    have he : L ≤ 3*L := by omega
    have r1 := h.half j (show side N j ≤ L from le_rfl) he
    have r2 := h.half j (show side N j ≤ 3*L from he) (by exact le_rfl)
    rw [side_step]
    have hb := ih.time h hn hn he (y := 2+3*(1/2:ℝ)^(j+1))
      (by rw [pow_succ] at r1 ⊢; linarith)
    exact hb.space h hn (by omega) he (by linarith)

theorem Test.price_on_rectangle (h : Test S N k Lstar H ρ D) {j M t : ℕ}
    (hM : side N j ≤ M) (hi : M ≤ 3 * side N j) (ht : side N j ≤ t) :
    ρ ≤ S.R M t := by
  have hn : N ≤ side N j := by have := side_large N j; omega
  have he : side N j ≤ 3 * side N j := by omega
  have a := (h.paid j).space h hn hn hM (y := 1) (by
    have h1 := h.half j (le_refl (side N j)) he
    rw [pow_succ] at h1
    linarith [show (0:ℝ) ≤ (1/2:ℝ)^j by positivity])
  have b := a.time h (by omega) hn ht (y := 0)
    (by linarith [(h.half j hM hi).trans (pow_le_one₀ (by norm_num) (by norm_num))])
  exact b.price h (by omega) (by omega) (by norm_num)

theorem Test.stopping (h : Test S N k Lstar H ρ D) {d M : ℕ}
    (hs : Stop ρ d) (hM : 9*N ≤ M) (hL : M ≤ d*N) :
    ρ ≤ S.R M (d*N) ∧ S.even.r M (d*N) ≤ ρ/4 := by
  obtain ⟨j,rfl,hj⟩ := hs
  have he : 9 * 3^j * N = side N j := by unfold side; ring
  rw [he] at hL ⊢
  constructor
  · obtain ⟨i,hl,hr⟩ := side_cover h.size hM
    exact h.price_on_rectangle hl hr (hl.trans hL)
  · suffices ∀ i, M ≤ side N i → S.even.r M (side N i) ≤ (1/2:ℝ)^(3^(i+1)) by
      exact (this j hL).trans (by rw [pow_succ 3 j, Nat.mul_comm (3^j) 3]; exact hj)
    intro i
    induction i with
    | zero =>
      intro hi
      apply h.scale 0 _ _
      · simpa using hM
      · omega
    | succ i ih =>
      intro hi
      by_cases hp : M ≤ side N i
      · have hm : 1 ≤ M := by have := h.size; omega
        have hn : 1 ≤ side N i := by omega
        rw [side_step]
        refine (S.even.cube hm hn).trans ?_
        rw [pow_succ 3 (i+1), pow_mul]
        exact pow_le_pow_left₀ (S.even.r_nonneg hm hn) (ih hp) 3
      · have hm : 1 ≤ M := by have := h.size; omega
        have hn : 1 ≤ side N i := by have := h.size; have := side_large N i; omega
        rw [side_step] at hi ⊢
        have h0 := h.scale i (le_of_not_ge hp) hi
        refine (S.even.cube hm hn).trans ?_
        rw [pow_succ 3 (i+1), pow_mul]
        exact pow_le_pow_left₀ (S.even.r_nonneg hm hn) h0 3

end Tension
