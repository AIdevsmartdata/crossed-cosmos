/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Family

/-!
# Three small families with (S) and (T)

`example4 k y κ L = k + 8 y ^ (L₀ L₁ L₂ L₃)` if the twist `κ` is trivial, and `k` otherwise. On each section there are `k` neutral states with the eigenvalue `1`, for every magnetic twist, and,
in the sector without magnetic twist only, eight states with the eigenvalue `y ^ (volume of the section)`, one for each electric flux. All three families below satisfy (S) and (T).

* `k = 1`, `y = 1/2` satisfies the hypotheses of the theorem; the flux `u₀₁` is positive and the gap is finite. So the theorem is not empty.
* `k = 2`, `y = 0` is Proposition 1 (i) of the text: no flux, the first inequality fails, and there is no gap.
* `k = 0`, `y = 1` is Proposition 1 (iv) of the text for the group `{1,-1}`: the first inequality holds, the second fails, and there is no gap.
So neither of the two inequalities can be dropped.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D

def example4 (k : ℕ) (y : ℝ) (κ : Twist) (L : Fin 4 → ℕ) : ℝ := k + if κ = (fun _ => false) then 8 * y ^ (∏ i, L i) else 0

/-- A permutation of the axes sends only the trivial twist to the trivial twist. -/
theorem permute_eq_zero {σ : Equiv.Perm (Fin 4)} {κ : Twist} : permute σ κ = (fun _ => false) ↔ κ = fun _ => false := by
  constructor
  · intro H
    funext p
    obtain ⟨⟨i, j⟩, hij⟩ := p
    have hne : σ.symm i ≠ σ.symm j := fun e => (ne_of_lt hij) (σ.symm.injective e)
    rcases lt_or_gt_of_ne hne with h | h
    · have e := congrFun H ⟨(σ.symm i, σ.symm j), h⟩
      unfold permute at e
      simp only [Equiv.apply_symm_apply] at e
      rwa [dite_eq_left hij] at e
    · have e := congrFun H ⟨(σ.symm j, σ.symm i), h⟩
      unfold permute at e
      simp only [Equiv.apply_symm_apply] at e
      rwa [dite_eq_right (not_lt.2 hij.le), dite_eq_left hij] at e
  · rintro rfl
    exact permute_zero σ

theorem example4_family (k : ℕ) {y : ℝ} (hy : 0 ≤ y) : TwistedFamily (example4 k y) where
  symmetry σ κ L _ := by
    unfold example4
    rw [show ∏ i, (L ∘ σ) i = ∏ i, L i from Equiv.prod_comp σ L]
    simp only [permute_eq_zero]
  transfer m M hM := by
    classical
    obtain ⟨T, hT⟩ : ∃ T : Prop, T = (m p12 = false ∧ m p13 = false ∧ m p23 = false) := ⟨_, rfl⟩
    refine ⟨Fin k ⊕ (Fin 3 → Bool), Sum.elim (fun _ => 1) (fun _ => if T then y ^ (∏ i, M i) else 0), Sum.elim (fun _ _ => false) id, ?_, Summable.of_finite, ?_⟩
    · rintro (j | j)
      · exact zero_le_one
      · simp only [Sum.elim_inr]
        split_ifs; exacts [pow_nonneg hy _, le_rfl]
    · intro a _ ha0 κ hκ
      have h12 : κ p12 = m p12 := hκ p12 (by decide)
      have h13 : κ p13 = m p13 := hκ p13 (by decide)
      have h23 : κ p23 = m p23 := hκ p23 (by decide)
      -- the sum over the eight characters is `8` for the trivial electric twist and `0` otherwise
      have char : ∑ e : Fin 3 → Bool, ∏ i : Fin 3, OneBoxTest4D.sign (e i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩) = if κ p01 = false ∧ κ p02 = false ∧ κ p03 = false then 8 else 0 := by
        rw [← Fintype.piFinset_univ, ← Finset.prod_univ_sum (fun _ : Fin 3 => (Finset.univ : Finset Bool)) fun i b => OneBoxTest4D.sign b (κ ⟨(0, i.succ), Fin.succ_pos i⟩), Fin.prod_univ_three]
        change (∑ b, sg b (κ p01)) * (∑ b, sg b (κ p02)) * (∑ b, sg b (κ p03)) = _
        simp only [Fintype.sum_bool]
        cases κ p01 <;> cases κ p02 <;> cases κ p03 <;> norm_num [sg]
      have triv : κ = (fun _ => false) ↔ (κ p01 = false ∧ κ p02 = false ∧ κ p03 = false) ∧ T := by
        rw [hT, ← h12, ← h13, ← h23]
        constructor
        · rintro rfl
          exact ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl⟩
        · rintro ⟨⟨a1, a2, a3⟩, a4, a5, a6⟩
          funext p
          rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption
      have neutral : ∏ i : Fin 3, OneBoxTest4D.sign false (κ ⟨(0, i.succ), Fin.succ_pos i⟩) = 1 := Finset.prod_eq_one fun i _ => sg_false_left _
      rw [tsum_fintype, Fintype.sum_sum_type]
      simp only [Sum.elim_inl, Sum.elim_inr, neutral, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one, id, ← Finset.sum_mul]
      rw [char]
      unfold example4
      rw [Fin.prod_cons]
      by_cases c1 : κ p01 = false ∧ κ p02 = false ∧ κ p03 = false <;> by_cases c2 : T
      · rw [ite_eq_left (triv.2 ⟨c1, c2⟩), ite_eq_left c1, ite_eq_left c2, ← pow_mul, mul_comm a]
      · rw [ite_eq_right (fun h => c2 (triv.1 h).2), ite_eq_left c1, ite_eq_right c2, zero_pow (by omega), mul_zero]
      · rw [ite_eq_right (fun h => c1 (triv.1 h).1), ite_eq_right c1, zero_mul]
      · rw [ite_eq_right (fun h => c1 (triv.1 h).1), ite_eq_right c1, zero_mul]

/-- The eigenvalues on the section `M × M × M` without twist: `k` times `1`, and eight times `y ^ (M³)`. -/
def levels (k : ℕ) (y : ℝ) (M : ℕ) : Fin k ⊕ (Fin 3 → Bool) → ℝ := Sum.elim (fun _ => 1) fun _ => y ^ (M * M * M)

theorem example4_traces (k : ℕ) {y : ℝ} (hy : 0 ≤ y) (M : ℕ) : Traces (levels k y M) fun a => example4 k y (fun _ => false) ![a, M, M, M] := by
  refine ⟨?_, Summable.of_finite, fun a _ _ => ?_⟩
  · rintro (j | j)
    · exact zero_le_one
    · exact pow_nonneg hy _
  · rw [tsum_fintype, Fintype.sum_sum_type]
    have c8 : (Finset.univ : Finset (Fin 3 → Bool)).card = 8 := by simp
    simp only [levels, Sum.elim_inl, Sum.elim_inr, one_pow, Finset.sum_const, c8, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one, ← pow_mul]
    unfold example4
    rw [ite_eq_left rfl]
    have : ∏ i : Fin 4, (![a, M, M, M] : Fin 4 → ℕ) i = M * M * M * a := by
      simp only [Fin.prod_univ_four, Matrix.cons_val]
      ring
    rw [this]
    norm_num

/-- `W` for these families. -/
theorem W_example4 (k : ℕ) (y : ℝ) (L : Fin 4 → ℕ) : OneBoxTest4D.W (example4 k y) L = k + y ^ (∏ i, L i) / 8 := by
  have c64 : (Finset.univ : Finset Twist).card = 64 := by rw [Finset.card_univ, ← Fintype.card_congr twistEquiv]; rfl
  unfold OneBoxTest4D.W example4
  rw [Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ (fun _ => false), Finset.sum_const, c64]
  simp only [Finset.mem_univ, ite_true, nsmul_eq_mul]
  push_cast
  ring

/-- `u₀₁` for these families. -/
theorem u_example4 (k : ℕ) (y : ℝ) (L : Fin 4 → ℕ) : u₀₁ (example4 k y) L = y ^ (∏ i, L i) / 8 := by
  have z : ∑ κ : Twist, OneBoxTest4D.sign true (κ ⟨(0, 1), by decide⟩) * (k : ℝ) = 0 := by
    rw [← Finset.sum_mul, sum_twist fun κ => OneBoxTest4D.sign true (κ ⟨(0, 1), by decide⟩)]
    have e : ∀ x₁ x₂ x₃ x₄ x₅ x₆ : Bool, OneBoxTest4D.sign true (twistOf x₁ x₂ x₃ x₄ x₅ x₆ ⟨(0, 1), by decide⟩) = sg true x₁ := fun _ _ _ _ _ _ => rfl
    simp only [e, Fintype.sum_bool, sg_true_false, sg_true_true]
    norm_num
  unfold u₀₁ example4
  simp only [mul_add, Finset.sum_add_distrib, z, mul_ite, mul_zero]
  rw [Finset.sum_ite_eq' Finset.univ (fun _ => false)]
  simp only [Finset.mem_univ, ite_true, sign_false]
  ring

/-- Two different states with the largest eigenvalue: no gap. -/
theorem no_gap {J : Type} {t : J → ℝ} {i j : J} (hij : i ≠ j) (hi : ∀ l, t l ≤ t i) (hj : t j = t i) {g : ℝ} (hg : 0 < g) : ¬ Gap t g := by
  rintro ⟨l, hl, a⟩
  have e : Real.exp (-g) < 1 := Real.exp_lt_one_iff.2 (by linarith)
  have hli : t l ≤ t i := hi l
  by_cases h : l = i
  · have := a j (fun h' => hij (h ▸ h'.symm))
    rw [hj, ← h] at this
    nlinarith
  · have := a i (Ne.symm h)
    nlinarith

end OneBox4
