import UB_Statements

noncomputable section

open scoped Matrix

namespace OneLoop

def flip (m : ℕ) : Equiv.Perm (Fin m) where
  toFun i := ⟨m - (i.val + 1), by omega⟩
  invFun i := ⟨m - (i.val + 1), by omega⟩
  left_inv i := by apply Fin.ext; dsimp; omega
  right_inv i := by apply Fin.ext; dsimp; omega

theorem flip_val {m : ℕ} (i : Fin m) : (flip m i).val = m - (i.val + 1) := rfl
theorem flip_twice {m : ℕ} (i : Fin m) : flip m (flip m i) = i := (flip m).left_inv i

theorem S_flip {m : ℕ} (i j : Fin m) : S m (flip m i) (flip m j) = S m j i := by
  simp only [S, flip_val]
  split_ifs <;> first | rfl | omega

theorem step_flip {m : ℕ} (i j : Fin m) :
    step (D m) (flip m i) (flip m j) = step (D m) i j := by
  simp only [step_D, Matrix.add_apply, Matrix.one_apply, Equiv.apply_eq_iff_eq,
    A, Matrix.transpose_apply, S_flip]
  ring

theorem power_flip {m : ℕ} (k : ℕ) (i j : Fin m) :
    (step (D m) ^ k) (flip m i) (flip m j) = (step (D m) ^ k) i j := by
  induction k generalizing i j with
  | zero => simp [Matrix.one_apply]
  | succ k ih =>
    rw [pow_succ', Matrix.mul_apply, Matrix.mul_apply]
    rw [← Equiv.sum_comp (flip m) (fun l =>
      step (D m) (flip m i) l * (step (D m) ^ k) l (flip m j))]
    exact Finset.sum_congr rfl fun l _ => by rw [step_flip, ih]

theorem UD_flip {m : ℕ} (t : ℝ) (i j : Fin m) :
    UD m t (flip m i) (flip m j) = UD m t i j := by
  unfold UD heat
  apply tsum_congr
  intro k
  rw [power_flip]

theorem entry_at {m : ℕ} (U : Sq m) (i j : Fin m) :
    entry U (i.val + 1) (j.val + 1) = U i j := by
  unfold entry
  rw [dif_pos (by omega)] <;> rfl

theorem entry_flip {m : ℕ} (t : ℝ) (x y : ℕ)
    (hx : 0 < x) (hxm : x ≤ m) (hy : 0 < y) (hym : y ≤ m) :
    entry (UD m t) (m + 1 - x) (m + 1 - y) = entry (UD m t) x y := by
  unfold entry
  rw [dif_pos (by omega), dif_pos (by omega)]
  let i : Fin m := ⟨x - 1, by omega⟩
  let j : Fin m := ⟨y - 1, by omega⟩
  convert UD_flip t i j using 1
  congr 1 <;> apply Fin.ext <;> simp only [flip_val, i, j] <;> omega

theorem S_mul {m : ℕ} (U : Sq m) (i j : Fin m) :
    (S m * U) i j = entry U (i.val + 2) (j.val + 1) := by
  rw [Matrix.mul_apply]
  by_cases hi : i.val + 1 < m
  · let l : Fin m := ⟨i.val + 1, hi⟩
    rw [Finset.sum_eq_single l]
    · have h1 : i.val + 1 = l.val := rfl
      rw [show S m i l = 1 from if_pos h1, one_mul]
      exact (entry_at U l j).symm
    · intro k _ h
      have hk : i.val + 1 ≠ k.val := fun e => h (Fin.ext e.symm)
      simp [S, hk]
    · simp
  · unfold entry
    rw [dif_neg (by omega)]
    apply Finset.sum_eq_zero
    intro l _
    have hl : i.val + 1 ≠ l.val := by omega
    simp [S, hl]

theorem St_mul {m : ℕ} (U : Sq m) (i j : Fin m) :
    ((S m)ᵀ * U) i j = entry U i.val (j.val + 1) := by
  rw [Matrix.mul_apply]
  by_cases hi : 0 < i.val
  · let l : Fin m := ⟨i.val - 1, by omega⟩
    have h1 : l.val + 1 = i.val := by dsimp [l]; omega
    rw [Finset.sum_eq_single l]
    · rw [Matrix.transpose_apply, show S m l i = 1 from if_pos h1, one_mul]
      simpa only [h1] using (entry_at U l j).symm
    · intro k _ h
      have hk : k.val + 1 ≠ i.val := fun e => h (Fin.ext (by omega))
      simp [S, hk]
    · simp
  · unfold entry
    rw [dif_neg (by omega)]
    apply Finset.sum_eq_zero
    intro l _
    have hl : l.val + 1 ≠ i.val := by omega
    simp [S, hl]

theorem SSt (m : ℕ) : S m * (S m)ᵀ =
    Matrix.diagonal (fun i : Fin m => if i.val + 1 = m then (0 : ℝ) else 1) := by
  ext i j
  rw [S_mul, Matrix.diagonal_apply]
  unfold entry
  split
  next h =>
    simp only [Matrix.transpose_apply, S, Fin.ext_iff]
    split_ifs <;> first | rfl | omega
  next h =>
    simp only [Fin.ext_iff]
    split_ifs <;> first | rfl | omega

theorem StS (m : ℕ) : (S m)ᵀ * S m =
    Matrix.diagonal (fun i : Fin m => if i.val = 0 then (0 : ℝ) else 1) := by
  ext i j
  rw [St_mul, Matrix.diagonal_apply]
  unfold entry
  split
  next h =>
    simp only [S, Fin.ext_iff]
    split_ifs <;> first | rfl | omega
  next h =>
    simp only [Fin.ext_iff]
    split_ifs <;> first | rfl | omega

end OneLoop
