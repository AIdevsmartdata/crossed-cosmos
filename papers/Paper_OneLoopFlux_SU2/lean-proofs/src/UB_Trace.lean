import UB_Statements

/-!
Trace identities from the shifted heat series. The trace gap comes from
the single extra link. For the loss, diagonalize the symmetric step and
sum each scalar series before using positivity.
-/

noncomputable section
open scoped Matrix

namespace OneLoop

private theorem scalar_step_sum (t x : ℝ) :
    HasSum (fun j : ℕ => coeff t j * x ^ j) (Real.exp ((x - 3) * t)) := by
  have he : HasSum (fun j : ℕ => (t * x) ^ j / (j.factorial : ℝ))
      (Real.exp (t * x)) := by
    rw [Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp _
  have hs := he.mul_left (Real.exp (-3 * t))
  rw [← Real.exp_add, show -3 * t + t * x = (x - 3) * t by ring] at hs
  apply hs.congr_fun
  intro j
  rw [coeff, mul_pow]
  ring

private theorem trace_heat_series {m : ℕ} {H : Sq m} {t : ℝ}
    (h : NonnegEntries (step H)) (ht : 0 ≤ t) :
    HasSum (fun j : ℕ => coeff t j * Matrix.trace (step H ^ j))
      (Matrix.trace (heat H t)) := by
  simp only [Matrix.trace, Matrix.diag_apply, Finset.mul_sum]
  exact hasSum_sum fun i _ => heat_series h ht i i

private theorem trace_step_rec {m : ℕ} (H : Sq m) (j : ℕ) :
    Matrix.trace (step H ^ (j + 1)) =
    3 * Matrix.trace (step H ^ j) - Matrix.trace (step H ^ j * H) := by
  rw [pow_succ]
  generalize step H ^ j = X
  simp only [step, Matrix.mul_sub, Matrix.mul_add, Matrix.mul_one,
    Matrix.trace_sub, Matrix.trace_add]
  ring

private theorem trace_step_gap (m j : ℕ) :
    Matrix.trace (step (N m) ^ j) =
    (3 : ℝ) ^ j + Matrix.trace (step (D m) ^ j) := by
  have hd : step (N m) * d m = d m * step (D m) := by
    simp only [step, Matrix.sub_mul, Matrix.mul_sub, Matrix.add_mul, Matrix.mul_add,
      Matrix.one_mul, Matrix.mul_one, N_d]
  have hp (k : ℕ) : step (N m) ^ k * d m = d m * step (D m) ^ k := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [pow_succ', pow_succ', Matrix.mul_assoc, ih, ← Matrix.mul_assoc, hd,
        Matrix.mul_assoc]
  induction j with
  | zero => simp [Matrix.trace, add_comm]
  | succ j ih =>
    have hc : Matrix.trace (step (N m) ^ j * N m) =
        Matrix.trace (step (D m) ^ j * D m) := by
      calc
        _ = Matrix.trace ((step (N m) ^ j * d m) * (d m)ᵀ) := by
          rw [Matrix.mul_assoc]
          rfl
        _ = Matrix.trace (D m * step (D m) ^ j) := by
          rw [hp, Matrix.trace_mul_comm, ← Matrix.mul_assoc]
          rfl
        _ = _ := Matrix.trace_mul_comm _ _
    rw [trace_step_rec, trace_step_rec, hc, ih, pow_succ]
    ring

/-- The extra constant Neumann mode contributes exactly one. -/
theorem nu_eq_one_add_delta (n : ℕ) (_hn : 1 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    nu n t = 1 + delta n t := by
  let m := n - 1
  have h₃ : HasSum (fun j : ℕ => coeff t j * (3 : ℝ) ^ j) 1 := by
    simpa using scalar_step_sum t 3
  have hs := h₃.add (trace_heat_series (step_D_nn m) ht)
  refine (trace_heat_series (step_N_nn m) ht).unique ?_
  apply hs.congr_fun
  intro j
  rw [trace_step_gap, mul_add]

private theorem trace_heat_mul_series {m : ℕ} {H : Sq m} {t : ℝ}
    (h : NonnegEntries (step H)) (ht : 0 ≤ t) (M : Sq m) :
    HasSum (fun j : ℕ => coeff t j * Matrix.trace (step H ^ j * M))
      (Matrix.trace (heat H t * M)) := by
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Finset.mul_sum,
    ← mul_assoc]
  exact hasSum_sum fun i _ => hasSum_sum fun l _ =>
    (heat_series h ht i l).mul_right (M l i)

private theorem trace_weighted_pow {m : ℕ} {T : Sq m} (hT : T.IsHermitian)
    (M : Sq m) (j : ℕ) :
    let U : Sq m := hT.eigenvectorUnitary
    Matrix.trace (T ^ j * M) =
      ∑ i, hT.eigenvalues i ^ j * (star U * (M * U)) i i := by
  let U : Sq m := hT.eigenvectorUnitary
  have he : T = Unitary.conjStarAlgAut ℝ _ hT.eigenvectorUnitary
      (Matrix.diagonal hT.eigenvalues) := by
    conv_lhs => rw [hT.spectral_theorem]
    rfl
  have hp : T ^ j = U * Matrix.diagonal (hT.eigenvalues ^ j) * star U := by
    conv_lhs => rw [he, ← map_pow, Matrix.diagonal_pow, Unitary.conjStarAlgAut_apply]
  change Matrix.trace (T ^ j * M) =
    ∑ i, hT.eigenvalues i ^ j * (star U * (M * U)) i i
  rw [hp]
  simp only [Matrix.mul_assoc]
  rw [Matrix.trace_mul_comm U]
  simp only [Matrix.mul_assoc, Matrix.trace, Matrix.diag_apply,
    Matrix.diagonal_mul, Pi.pow_apply]

private theorem loss_trace_nn (m : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ Matrix.trace (D m * UD m t) := by
  have hT : (step (D m)).IsHermitian := by
    change (step (D m))ᴴ = step (D m)
    rw [Matrix.conjTranspose_eq_transpose_of_trivial]
    simp only [step, D, Matrix.transpose_sub, Matrix.transpose_add,
      Matrix.transpose_one, Matrix.transpose_mul, Matrix.transpose_transpose]
  let U : Sq m := hT.eigenvectorUnitary
  let w : Fin m → ℝ := fun i => (star U * (D m * U)) i i
  have hw (i : Fin m) : 0 ≤ w i := by
    have hg : star U * (D m * U) = (d m * U)ᵀ * (d m * U) := by
      rw [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial,
        D, Matrix.transpose_mul]
      simp only [Matrix.mul_assoc]
    unfold w
    rw [hg, Matrix.mul_apply]
    exact Finset.sum_nonneg fun l _ => mul_self_nonneg ((d m * U) l i)
  have hs : HasSum (fun j : ℕ => ∑ i, (coeff t j * hT.eigenvalues i ^ j) * w i)
      (∑ i, Real.exp ((hT.eigenvalues i - 3) * t) * w i) :=
    hasSum_sum fun i _ => (scalar_step_sum t (hT.eigenvalues i)).mul_right (w i)
  have he : Matrix.trace (heat (D m) t * D m) =
      ∑ i, Real.exp ((hT.eigenvalues i - 3) * t) * w i := by
    refine (trace_heat_mul_series (step_D_nn m) ht (D m)).unique ?_
    convert hs using 1
    funext j
    rw [trace_weighted_pow hT]
    simp only [Finset.mul_sum, mul_assoc, w, U]
  rw [Matrix.trace_mul_comm, UD, he]
  exact Finset.sum_nonneg fun i _ => mul_nonneg (Real.exp_pos _).le (hw i)

/-- Each mode has weight equal to a squared column norm of d times U. -/
theorem loss_nonneg (n : ℕ) (_hn : 1 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ loss n t :=
  loss_trace_nn (n - 1) ht

#print axioms nu_eq_one_add_delta
#print axioms loss_nonneg

end OneLoop
