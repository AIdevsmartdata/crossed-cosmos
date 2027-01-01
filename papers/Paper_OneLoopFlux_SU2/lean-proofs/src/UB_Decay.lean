import UB_LossCut

/-!
Heat-kernel bounds for the proper-time integrals. The positive
Dirichlet test column is (i+1)(m-i), with D times this column equal
to the constant 2. On links the Neumann operator kills constants.
-/
noncomputable section
open scoped Matrix

namespace OneLoop

def rate (m : ℕ) : ℝ := 2 / ((m : ℝ)+1)^2

theorem rate_pos (m : ℕ) : 0 < rate m := by unfold rate; positivity

namespace Decay

abbrev Col (m : ℕ) := Matrix (Fin m) (Fin 1) ℝ

private def profile (m : ℕ) : Col m :=
  fun i _ => ((i.val : ℝ) + 1) * ((m : ℝ) - i.val)

private theorem test_left (m : ℕ) (i : Fin (m+1)) :
    (L m * profile m) i 0 = ((i.val : ℝ)+1) * ((m : ℝ) - i.val) := by
  rw [Matrix.mul_apply]
  by_cases hi : i.val < m
  · let j : Fin m := ⟨i.val, hi⟩
    have hij : i = j.castSucc := Fin.ext rfl
    rw [Finset.sum_eq_single j]
    · rw [L, if_pos hij, one_mul]
      rfl
    · intro k _ h
      have hk : i ≠ k.castSucc :=
        fun e => h (Fin.castSucc_injective m (e.symm.trans hij))
      simp [L, hk]
    · simp
  · have hm : i.val = m := by omega
    rw [hm, sub_self, mul_zero]
    apply Finset.sum_eq_zero
    intro k _
    have hk : i ≠ k.castSucc := by
      intro e
      have h : i.val = k.val := congrArg Fin.val e
      omega
    simp [L, hk]

private theorem test_right (m : ℕ) (i : Fin (m+1)) :
    (R m * profile m) i 0 = (i.val : ℝ) * ((m : ℝ) - i.val + 1) := by
  rw [Matrix.mul_apply]
  by_cases hi : 0 < i.val
  · let j : Fin m := ⟨i.val-1, by omega⟩
    have hij : i = j.succ := by apply Fin.ext; simp [j]; omega
    rw [Finset.sum_eq_single j]
    · rw [R, if_pos hij, one_mul, hij]
      simp only [profile, Fin.val_succ, Nat.cast_add, Nat.cast_one]
      ring
    · intro k _ h
      have hk : i ≠ k.succ := fun e => h (Fin.succ_injective m (e.symm.trans hij))
      simp [R, hk]
    · simp
  · have hm : i.val = 0 := by omega
    rw [hm, Nat.cast_zero, zero_mul]
    apply Finset.sum_eq_zero
    intro k _
    have hk : i ≠ k.succ := by
      intro e
      have h : i.val = k.val + 1 := congrArg Fin.val e
      omega
    simp [R, hk]

private theorem test_grad (m : ℕ) (i : Fin (m+1)) :
    (d m * profile m) i 0 = (m : ℝ) - 2 * i.val := by
  rw [d, Matrix.sub_mul, Matrix.sub_apply, test_left, test_right]
  ring

private theorem divergence {m : ℕ} (X : Col (m+1)) (i : Fin m) :
    ((d m)ᵀ * X) i 0 = X i.castSucc 0 - X i.succ 0 := by
  rw [d, Matrix.transpose_sub, Matrix.sub_mul, Matrix.sub_apply]
  simp [Matrix.mul_apply, L, R]

private theorem test_laplace (m : ℕ) (i : Fin m) : (D m * profile m) i 0 = 2 := by
  rw [D, Matrix.mul_assoc, divergence, test_grad, test_grad]
  simp only [Fin.val_castSucc, Fin.val_succ, Nat.cast_add, Nat.cast_one]
  ring

private theorem profile_range (m : ℕ) (i : Fin m) :
    (m : ℝ) ≤ profile m i 0 ∧ profile m i 0 ≤ (m : ℝ)^2 := by
  have hi : (i.val : ℝ)+1 ≤ m := by exact_mod_cast i.isLt
  have hz : (0 : ℝ) ≤ i.val := Nat.cast_nonneg _
  unfold profile
  constructor
  · nlinarith
  · nlinarith

private theorem weighted {m : ℕ} {H : Sq m} (h : NonnegEntries (step H))
    (X : Col m) (r : ℝ) (hr : ∀ i, r * X i 0 ≤ (H * X) i 0)
    {t : ℝ} (ht : 0 ≤ t) (i : Fin m) :
    (heat H t * X) i 0 ≤ X i 0 * Real.exp (-r*t) := by
  let F := fun x => -((heat H x * X) i 0)
  let G := fun x => (heat H x * (H * X)) i 0
  have hd (x : ℝ) (hx : 0 ≤ x) : HasDerivAt F (G x) x := by
    have d := (((HeatODE.right h hx).right X) i 0).neg
    simpa only [F, G, Matrix.neg_mul, Matrix.neg_apply, neg_neg, Matrix.mul_assoc] using! d
  have hp (x : ℝ) (hx : 0 ≤ x) : 0 ≤ r * F x + G x := by
    unfold F G
    rw [mul_neg, add_comm, ← sub_eq_add_neg, sub_nonneg, Matrix.mul_apply,
      Matrix.mul_apply, Finset.mul_sum]
    refine Finset.sum_le_sum (fun j _ => ?_)
    rw [mul_left_comm]
    exact mul_le_mul_of_nonneg_left (hr j) (heat_nn h hx i j)
  have he := LossCut.integrating_factor r hd hp ht
  simp only [F, heat_zero, Matrix.one_mul, neg_mul, neg_le_neg_iff] at he
  simpa only [neg_mul] using he

private theorem single_entry {m : ℕ} {H : Sq m} (h : NonnegEntries (step H))
    (X : Col m) (hx : ∀ i, 0 ≤ X i 0) {t : ℝ} (ht : 0 ≤ t) (i j : Fin m) :
    heat H t i j * X j 0 ≤ (heat H t * X) i 0 := by
  rw [Matrix.mul_apply]
  exact Finset.single_le_sum (f := fun l => heat H t i l * X l 0)
    (fun l _ => mul_nonneg (heat_nn h ht i l) (hx l)) (Finset.mem_univ j)

end Decay

open Decay

theorem UD_decay (m : ℕ) {t : ℝ} (ht : 0 ≤ t) (i j : Fin m) :
    UD m t i j ≤ (m : ℝ) * Real.exp (-(rate m) * t) := by
  have hm : 0 < (m : ℝ) := by
    have hi := i.isLt
    exact_mod_cast (show 0 < m by omega)
  have hr (k : Fin m) : rate m * profile m k 0 ≤ (D m * profile m) k 0 := by
    rw [test_laplace, rate, div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    nlinarith [(profile_range m k).2]
  have hsingle := single_entry (step_D_nn m) (profile m)
    (fun k => hm.le.trans (profile_range m k).1) ht i j
  have hweight := weighted (step_D_nn m) (profile m) (rate m) hr ht i
  have hlo := mul_le_mul_of_nonneg_left (profile_range m j).1 (heat_nn (step_D_nn m) ht i j)
  have hup := mul_le_mul_of_nonneg_right (profile_range m i).2
    (Real.exp_pos (-(rate m) * t)).le
  apply le_of_mul_le_mul_right _ hm
  unfold UD
  linarith only [hsingle, hweight, hlo, hup]

theorem UN_bound (m : ℕ) {t : ℝ} (ht : 0 ≤ t) (i j : Fin (m+1)) :
    UN m t i j ≤ 1 := by
  let X : Col (m+1) := fun _ _ => 1
  have hx : (d m)ᵀ * X = 0 := by
    ext k l
    have h : l = 0 := Subsingleton.elim _ _
    rw [h, divergence]
    simp [X]
  have hr (k : Fin (m+1)) : 0 * X k 0 ≤ (N m * X) k 0 := by
    rw [N, Matrix.mul_assoc, hx, Matrix.mul_zero, Matrix.zero_apply, zero_mul]
  have h := (single_entry (step_N_nn m) X (fun _ => le_of_lt zero_lt_one) ht i j).trans
    (weighted (step_N_nn m) X 0 hr ht i)
  simpa only [X, neg_zero, zero_mul, Real.exp_zero, mul_one] using! h

theorem delta_decay (n : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    delta n t ≤ ((n-1 : ℕ) : ℝ)^2 * Real.exp (-(rate (n-1)) * t) := by
  let m := n-1
  change (∑ i : Fin m, UD m t i i) ≤ (m : ℝ)^2 * Real.exp (-(rate m) * t)
  calc
    _ ≤ ∑ _ : Fin m, (m : ℝ) * Real.exp (-(rate m) * t) :=
      Finset.sum_le_sum (fun i _ => UD_decay m ht i i)
    _ = _ := by simp [pow_two, mul_assoc]

#print axioms delta_decay
#print axioms UD_decay
#print axioms UN_bound

end OneLoop
