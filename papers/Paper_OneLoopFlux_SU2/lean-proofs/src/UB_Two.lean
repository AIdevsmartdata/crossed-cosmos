import UB_One

/-!
Comparison of the two current correlations. This part is independent
of the scalar heat equations. The last theorem uses an explicit Green
representation and the midpoint property of the Neumann displacement.
-/

noncomputable section

open scoped Matrix Interval

namespace OneLoop

def transfer (m : ℕ) := d m * (P m)ᵀ

theorem transfer_T (m : ℕ) : (transfer m)ᵀ = P m * (d m)ᵀ := by
  rw [transfer, Matrix.transpose_mul, Matrix.transpose_transpose]

theorem UN_transpose (m : ℕ) (u : ℝ) : (UN m u)ᵀ = UN m u := by
  have hs : (step (N m))ᵀ = step (N m) := by
    simp only [step, N, Matrix.transpose_add, Matrix.transpose_sub, Matrix.transpose_one,
      Matrix.transpose_mul, Matrix.transpose_transpose]
  ext i j
  rw [Matrix.transpose_apply]
  unfold UN heat
  apply tsum_congr
  intro k
  have hp : (step (N m) ^ k)ᵀ = step (N m) ^ k := by rw [Matrix.transpose_pow, hs]
  rw [show (step (N m) ^ k) j i = (step (N m) ^ k) i j from congrArg (fun M => M i j) hp]

theorem transfer_repeat (m : ℕ) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    Matrix.trace (transfer m * UN m u * transfer m * UN m v) = -c (m + 1) u v := by
  unfold transfer
  simp only [Matrix.mul_assoc]
  rw [Matrix.trace_mul_comm (d m)]
  simp only [Matrix.mul_assoc]
  rw [UN_d m hv, ← Matrix.mul_assoc (P m)ᵀ (d m), Pt_d]
  rw [← Matrix.mul_assoc (UN m u) (d m), UN_d m hu, Matrix.mul_assoc (d m),
      ← Matrix.mul_assoc (P m)ᵀ (d m), Pt_d]
  change _ = -corr (UD m u) (UD m v)
  simp only [corr, J_skew, Matrix.neg_mul,
    Matrix.trace_neg, neg_neg, Matrix.mul_assoc]

theorem transfer_repeat_T (m : ℕ) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    Matrix.trace ((transfer m)ᵀ * UN m u * (transfer m)ᵀ * UN m v) = -c (m + 1) u v := by
  rw [← Matrix.trace_transpose]
  simp only [Matrix.transpose_mul, Matrix.transpose_transpose, UN_transpose]
  rw [Matrix.trace_mul_comm (UN m v)]
  simpa only [Matrix.mul_assoc] using transfer_repeat m hu hv

theorem transfer_mixed (m : ℕ) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    Matrix.trace ((transfer m)ᵀ * UN m u * transfer m * UN m v) =
    boundaryTrace (m + 1) (u + v) v + c (m + 1) u v := by
  rw [Matrix.trace_mul_comm _ (UN m v), transfer_T, transfer]
  simp only [Matrix.mul_assoc]
  rw [← Matrix.mul_assoc (UN m u) (d m), UN_d m hu]
  change _ = Matrix.trace (UN m v * (P m * D m - N m * P m) * UD m (u + v - v) * (P m)ᵀ)
    + corr (UD m u) (UD m v)
  simp only [add_sub_cancel_right, Matrix.mul_sub, Matrix.sub_mul, Matrix.trace_sub]
  rw [← Matrix.mul_assoc (UN m v) (N m) (P m), partial_g m hv u]
  have hsym : corr (UD m v) (UD m u) = corr (UD m u) (UD m v) := c_sym (m + 1) v u
  rw [hsym, sub_add_cancel]
  simp only [D, Matrix.mul_assoc]

private theorem expand_corr {p : ℕ} (T U V : Sq p)
    (ht : (2 : ℝ) • J p = T - Tᵀ) :
    4 * corr U V =
      Matrix.trace (Tᵀ * U * T * V) - Matrix.trace (Tᵀ * U * Tᵀ * V) -
      (Matrix.trace (T * U * T * V) - Matrix.trace (T * U * Tᵀ * V)) := by
  have hl : 4 * corr U V =
      Matrix.trace (((2 : ℝ) • J p)ᵀ * U * ((2 : ℝ) • J p) * V) := by
    simp only [corr, Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, Matrix.trace_smul,
      smul_eq_mul]
    ring
  rw [hl, ht]
  simp only [Matrix.transpose_sub, Matrix.transpose_transpose, Matrix.sub_mul, Matrix.mul_sub,
    Matrix.trace_sub]
  ring

/-- The correlation formula of Lemma two, written before differentiating g. -/
theorem two_corr (m : ℕ) {t u : ℝ} (hu : u ∈ Set.Icc 0 t) :
    cN (m + 1) t u = cD (m + 1) t u +
      (boundaryTrace (m + 1) t u + boundaryTrace (m + 1) t (t - u)) / 4 := by
  have hv := sub_nonneg.mpr hu.2
  have hx : (2 : ℝ) • J (m + 1) = transfer m - (transfer m)ᵀ := by
    rw [transfer_T]
    exact two_J m
  have hs : Matrix.trace (transfer m * UN m u * (transfer m)ᵀ * UN m (t - u)) =
      Matrix.trace ((transfer m)ᵀ * UN m (t - u) * transfer m * UN m u) := by
    rw [Matrix.mul_assoc (transfer m * UN m u),
      Matrix.mul_assoc ((transfer m)ᵀ * UN m (t - u)), Matrix.trace_mul_comm]
  have he := expand_corr (transfer m) (UN m u) (UN m (t - u)) hx
  rw [hs, transfer_mixed m hu.1 hv, transfer_repeat_T m hu.1 hv, transfer_repeat m hu.1 hv,
    transfer_mixed m hv hu.1, c_sym (m + 1) (t - u) u,
    show t - u + u = t by ring, show u + (t - u) = t by ring] at he
  change corr (UN m u) (UN m (t - u)) = c (m + 1) u (t - u) +
    (boundaryTrace (m + 1) t u + boundaryTrace (m + 1) t (t - u)) / 4
  linarith only [he]

/-- The Green kernel of -d²/du² on [0,t] is at most t/4. -/
theorem green_le {t x y : ℝ} (ht : 0 < t) (hx : x ∈ Set.Icc 0 t) (hy : y ∈ Set.Icc 0 t) :
    0 ≤ min x y * (t - max x y) / t ∧ min x y * (t - max x y) / t ≤ t / 4 := by
  constructor
  · exact div_nonneg (mul_nonneg (le_min hx.1 hy.1)
      (sub_nonneg.mpr (max_le hx.2 hy.2))) ht.le
  · apply (div_le_iff₀ ht).mpr
    have h := mul_le_mul_of_nonneg_left
      (sub_le_sub_left (min_le_max : min x y ≤ max x y) t) (le_min hx.1 hy.1)
    nlinarith [sq_nonneg (2 * min x y - t)]

/-- A scalar Green formula on the first half, sufficient by symmetry.
It follows on paper from the Dirichlet boundary values and m''=-2c. -/
def HalfGreen (m c : ℝ → ℝ) (t : ℝ) : Prop :=
  (∀ u ∈ Set.Icc 0 t, m (t - u) = m u) ∧
  ∀ u ∈ Set.Icc 0 (t / 2),
    m u = 2 * (∫ v in (0 : ℝ)..u, v * c v) + 2 * u * (∫ v in u..t / 2, c v)

theorem green_mid {m c : ℝ → ℝ} {t : ℝ} (ht : 0 ≤ t) (hg : HalfGreen m c t) :
    m (t / 2) = 2 * (∫ v in (0 : ℝ)..t / 2, v * c v) := by
  rw [hg.2 _ ⟨by linarith, le_rfl⟩, intervalIntegral.integral_same, mul_zero, add_zero]

end OneLoop
