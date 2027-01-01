import UB_Current

/-!
The choice of origin cancels in position differences. We use zero-based
indices on both the interior sites and the links.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

def posMat (m : ℕ) : Sq m := Matrix.diagonal (fun i : Fin m => (i.val : ℝ))

theorem pos_D (m : ℕ) : posMat m * D m - D m * posMat m = J m := by
  rw [← XD m]
  ext i j
  simp only [posMat, X, Matrix.sub_apply, Matrix.diagonal_mul, Matrix.mul_diagonal]
  ring

theorem pos_N (m : ℕ) :
    posMat (m + 1) * N m - N m * posMat (m + 1) = J (m + 1) := by
  have hb : posMat (m + 1) * B m = B m * posMat (m + 1) := by
    ext i j
    rw [posMat, Matrix.diagonal_mul, Matrix.mul_diagonal]
    by_cases h : i = j
    · subst j
      exact mul_comm _ _
    · simp [B_apply, Matrix.one_apply, h]
  rw [← pos_D (m + 1), N_shift, D_shift]
  simp only [Matrix.mul_sub, Matrix.sub_mul, hb]
  abel

theorem J_pos (m : ℕ) : J m * posMat m - posMat m * J m = A m := by
  ext i j
  simp only [posMat, Matrix.sub_apply, Matrix.mul_diagonal, Matrix.diagonal_mul,
    J, A, Matrix.add_apply, S, Matrix.transpose_apply]
  by_cases h : i.val + 1 = j.val
  · have hn : j.val + 1 ≠ i.val := by omega
    have hc : (i.val : ℝ) + 1 = j.val := by exact_mod_cast h
    rw [if_pos h, if_neg hn, ← hc]
    ring
  · by_cases k : j.val + 1 = i.val
    · have kc : (j.val : ℝ) + 1 = i.val := by exact_mod_cast k
      rw [if_neg h, if_pos k, ← kc]
      ring
    · simp [h, k]

theorem displacement_trace {m : ℕ} (U V : Sq m) :
    displacement U V =
      Matrix.trace (posMat m ^ 2 * U * (1 : Sq m) * V) +
      Matrix.trace ((1 : Sq m) * U * posMat m ^ 2 * V) -
      2 * Matrix.trace (posMat m * U * posMat m * V) := by
  rw [Matrix.mul_one, Matrix.one_mul, pow_two (posMat m),
    Matrix.mul_assoc (posMat m) (posMat m) U,
    ← Matrix.mul_assoc U (posMat m) (posMat m)]
  simp only [displacement, Matrix.trace, Matrix.diag_apply, Finset.mul_sum,
    ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  have hmul (T : Sq m) : (T * V) i i = ∑ j, T i j * V j i := Matrix.mul_apply
  simp only [hmul, posMat, Matrix.mul_diagonal, Matrix.diagonal_mul, Finset.mul_sum,
    ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem displacement_comm {m : ℕ} (U V : Sq m) :
    displacement U V = displacement V U := by
  unfold displacement
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem displacement_one_left {m : ℕ} (V : Sq m) : displacement 1 V = 0 := by
  rw [displacement_trace]
  simp only [Matrix.one_mul, Matrix.mul_one, pow_two]
  ring

end OneLoop
