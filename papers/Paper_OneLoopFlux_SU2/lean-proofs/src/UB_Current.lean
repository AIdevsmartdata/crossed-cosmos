import UB_Reflection

/-!
A finite proof of Lemma current. If U and V commute with D, cyclicity
turns the commutator [X,D] in the first J into [J,D] in the second.
Only the two endpoint columns survive.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

def X (m : ℕ) : Sq m := Matrix.diagonal (fun i : Fin m => (i.val : ℝ) + 1)

theorem XD (m : ℕ) : X m * D m - D m * X m = J m := by
  ext i j
  rw [X, Matrix.sub_apply, Matrix.diagonal_mul, Matrix.mul_diagonal]
  simp only [D_shift, Matrix.sub_apply, Matrix.add_apply, Matrix.one_apply,
    A, J, S, Matrix.transpose_apply, Fin.ext_iff]
  have h₁ : i.val + 1 = j.val → (i.val : ℝ) + 1 = j.val := fun h => by exact_mod_cast h
  have h₂ : j.val + 1 = i.val → (j.val : ℝ) + 1 = i.val := fun h => by exact_mod_cast h
  have h₃ : i.val = j.val → (i.val : ℝ) = j.val := fun h => by exact_mod_cast h
  split_ifs <;> first | omega | (specialize h₁ (by assumption); linarith) |
    (specialize h₂ (by assumption); linarith) | (specialize h₃ (by assumption); linarith) | ring

theorem JD (m : ℕ) :
    J m * D m - D m * J m = (2 : ℝ) • ((S m)ᵀ * S m - S m * (S m)ᵀ) := by
  simp only [D_shift, A, J, two_smul, Matrix.mul_sub, Matrix.sub_mul, Matrix.add_mul,
    Matrix.mul_add, Matrix.one_mul, Matrix.mul_one]
  abel

theorem corr_comm {m : ℕ} (U V : Sq m) (hu : U * D m = D m * U)
    (hv : V * D m = D m * V) :
    corr U V = Matrix.trace (X m * U * (J m * D m - D m * J m) * V) := by
  have hj : (J m)ᵀ = D m * X m - X m * D m := by rw [J_skew, ← XD, neg_sub]
  rw [corr, hj, Matrix.sub_mul, Matrix.sub_mul, Matrix.sub_mul, Matrix.trace_sub,
    Matrix.mul_sub, Matrix.sub_mul, Matrix.trace_sub]
  congr 1
  · rw [Matrix.mul_assoc (D m), Matrix.mul_assoc (D m), Matrix.mul_assoc (D m),
      Matrix.trace_mul_comm (D m)]
    simp only [Matrix.mul_assoc, hv]
  · simp only [Matrix.mul_assoc]
    rw [← Matrix.mul_assoc (D m) U, ← hu, Matrix.mul_assoc]

def endTrace {m : ℕ} (U V : Sq m) (j : Fin m) : ℝ :=
  ∑ i, ((i.val : ℝ) + 1) * U i j * V j i

theorem corr_ends {m : ℕ} (U V : Sq (m + 1))
    (hu : U * D (m + 1) = D (m + 1) * U) (hv : V * D (m + 1) = D (m + 1) * V) :
    corr U V = 2 * (endTrace U V (Fin.last m) - endTrace U V 0) := by
  have hb : (S (m + 1))ᵀ * S (m + 1) - S (m + 1) * (S (m + 1))ᵀ =
      Matrix.diagonal (fun j => (if j = Fin.last m then (1 : ℝ) else 0) -
        (if j = 0 then (1 : ℝ) else 0)) := by
    rw [StS, SSt]
    ext i j
    simp only [Matrix.sub_apply, Matrix.diagonal_apply, Fin.ext_iff, Fin.val_last, Fin.val_zero]
    split_ifs <;> first | omega | norm_num
  rw [corr_comm U V hu hv, JD, hb, Matrix.mul_smul, Matrix.smul_mul, Matrix.trace_smul,
    smul_eq_mul, endTrace, endTrace, ← Finset.sum_sub_distrib]
  congr 1
  simp only [Matrix.trace, Matrix.diag_apply]
  apply Finset.sum_congr rfl
  intro i _
  rw [Matrix.mul_apply]
  simp only [X, Matrix.mul_diagonal, Matrix.diagonal_mul, mul_sub, sub_mul, mul_ite, ite_mul,
    mul_one, mul_zero, zero_mul, Finset.sum_sub_distrib]
  simp

/-- The factor 2x-n comes from subtracting the reflected endpoint. -/
theorem current (n : ℕ) (hn : 1 ≤ n) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    Current n u v := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
  rw [add_comm 1 m]
  cases m with
  | zero =>
    simp [Current, c, corr, Matrix.trace]
  | succ m =>
    change corr (UD (m + 1) u) (UD (m + 1) v) =
      2 * ∑ i : Fin (m + 1), (2 * ((i.val : ℝ) + 1) - ↑(m + 1 + 1 : ℕ)) *
        f (m + 1 + 1) u (i.val + 1) * f (m + 1 + 1) v (i.val + 1)
    rw [corr_ends _ _ (UD_comm _ hu) (UD_comm _ hv), endTrace, endTrace]
    rw [← Equiv.sum_comp (flip (m + 1)) (fun i : Fin (m + 1) =>
      ((i.val : ℝ) + 1) * UD (m + 1) u i 0 * UD (m + 1) v 0 i)]
    rw [← Finset.sum_sub_distrib]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    have hf (w : ℝ) : f (m + 1 + 1) w (i.val + 1) = UD (m + 1) w i (Fin.last m) := by
      exact entry_at (UD (m + 1) w) i (Fin.last m)
    have hflip (w : ℝ) : UD (m + 1) w (flip (m + 1) i) 0 =
        UD (m + 1) w i (Fin.last m) := by
      have h0 : flip (m + 1) (Fin.last m) = 0 := by
        apply Fin.ext
        simp [flip_val]
      simpa only [h0] using UD_flip w i (Fin.last m)
    have hx : ((flip (m + 1) i).val : ℝ) + ((i.val : ℝ) + 1) = ↑(m + 1 : ℕ) := by
      exact_mod_cast (show (flip (m + 1) i).val + (i.val + 1) = m + 1 by rw [flip_val]; omega)
    rw [hf u, hf v, UD_sym _ v (Fin.last m) i, UD_sym _ v 0 (flip (m + 1) i),
      hflip u, hflip v, show ((flip (m + 1) i).val : ℝ) =
        ↑(m + 1 : ℕ) - ((i.val : ℝ) + 1) by linarith]
    push_cast
    ring

theorem f_nn (n x : ℕ) {u : ℝ} (hu : 0 ≤ u) : 0 ≤ f n u x := by
  unfold f entry
  split
  · exact heat_nn (step_D_nn _) hu _ _
  · exact le_rfl

#print axioms current

end OneLoop
