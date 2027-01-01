import UB_Segment

/-!
Heat kernels via exp(-3t) exp(t(3I-H)). The scalar exponential series
makes entrywise comparison possible even on segments of different sizes.
No choice of norm on a matrix algebra is needed.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

def coeff (t : ℝ) (k : ℕ) : ℝ := Real.exp (-3 * t) * (t ^ k / (k.factorial : ℝ))
def step {m : ℕ} (H : Sq m) : Sq m := 1 + 1 + 1 - H
def heat {m : ℕ} (H : Sq m) (t : ℝ) : Sq m :=
  fun i j => ∑' k : ℕ, coeff t k * (step H ^ k) i j

def UD (m : ℕ) := heat (D m)
def UN (m : ℕ) := heat (N m)
def NonnegEntries {m : ℕ} (T : Sq m) : Prop := ∀ i j, 0 ≤ T i j

theorem step_D (m : ℕ) : step (D m) = 1 + A m := by
  rw [step, D_shift]
  abel

theorem step_N (m : ℕ) : step (N m) = 1 + B m + A (m + 1) := by
  rw [step, N_shift]
  abel

theorem step_D_nn (m : ℕ) : NonnegEntries (step (D m)) := by
  intro i j
  simp only [step_D, Matrix.add_apply, Matrix.one_apply, A, Matrix.transpose_apply, S]
  split_ifs <;> norm_num

theorem step_N_nn (m : ℕ) : NonnegEntries (step (N m)) := by
  intro i j
  have hb := B_nonneg m i j
  simp only [step_N, Matrix.add_apply, Matrix.one_apply, A, Matrix.transpose_apply, S]
  split_ifs <;> linarith

theorem coeff_nn {t : ℝ} (ht : 0 ≤ t) (k : ℕ) : 0 ≤ coeff t k := by
  unfold coeff
  positivity

theorem pow_nn {m : ℕ} {T : Sq m} (h : NonnegEntries T) (k : ℕ) :
    NonnegEntries (T ^ k) := by
  induction k with
  | zero =>
    intro i j
    rw [pow_zero, Matrix.one_apply]
    split <;> norm_num
  | succ k ih =>
    intro i j
    rw [pow_succ', Matrix.mul_apply]
    exact Finset.sum_nonneg fun l _ => mul_nonneg (h i l) (ih l j)

theorem heat_nn {m : ℕ} {H : Sq m} {t : ℝ} (h : NonnegEntries (step H))
    (ht : 0 ≤ t) : NonnegEntries (heat H t) := by
  intro i j
  exact tsum_nonneg (fun k => mul_nonneg (coeff_nn ht k) (pow_nn h k i j))

private theorem power_bound {m : ℕ} {T : Sq m} (h : NonnegEntries T)
    (k : ℕ) (i j : Fin m) : (T ^ k) i j ≤ (∑ x, ∑ y, T x y) ^ k := by
  induction k generalizing i j with
  | zero => simp only [pow_zero, Matrix.one_apply]; split <;> norm_num
  | succ k ih =>
    rw [pow_succ', Matrix.mul_apply, pow_succ']
    calc
      _ ≤ ∑ l, T i l * (∑ x, ∑ y, T x y) ^ k :=
        Finset.sum_le_sum fun l _ => mul_le_mul_of_nonneg_left (ih l j) (h i l)
      _ ≤ _ := by
        rw [← Finset.sum_mul]
        have hr : ∀ x : Fin m, 0 ≤ ∑ y, T x y := fun x => Finset.sum_nonneg (fun y _ => h x y)
        exact mul_le_mul_of_nonneg_right
          (Finset.single_le_sum (fun x _ => hr x) (Finset.mem_univ i))
          (pow_nonneg (Finset.sum_nonneg (fun x _ => hr x)) _)

/-- Convergence at every nonnegative time, including the empty matrix. -/
theorem heat_series {m : ℕ} {H : Sq m} {t : ℝ} (h : NonnegEntries (step H))
    (ht : 0 ≤ t) (i j : Fin m) :
    HasSum (fun k : ℕ => coeff t k * (step H ^ k) i j) (heat H t i j) := by
  let C := ∑ x, ∑ y, step H x y
  have he : HasSum (fun k : ℕ => (t * C)^k / (k.factorial : ℝ)) (Real.exp (t * C)) := by
    rw [Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp _
  apply Summable.hasSum
  refine Summable.of_nonneg_of_le (fun k => mul_nonneg (coeff_nn ht k) (pow_nn h k i j))
    ?_ (he.summable.mul_left (Real.exp (-3 * t)))
  intro k
  calc
    _ ≤ coeff t k * C ^ k := mul_le_mul_of_nonneg_left (power_bound h k i j) (coeff_nn ht k)
    _ = _ := by rw [coeff, mul_pow]; ring

theorem heat_diag_pos {m : ℕ} {H : Sq m} {t : ℝ} (h : NonnegEntries (step H))
    (ht : 0 ≤ t) (i : Fin m) : 0 < heat H t i i := by
  have hs := heat_series h ht i i
  rw [← hs.tsum_eq]
  have h0 := hs.summable.le_tsum (0 : ℕ)
    (fun k _ => mul_nonneg (coeff_nn ht k) (pow_nn h k i i))
  refine lt_of_lt_of_le ?_ h0
  simp [coeff, Real.exp_pos]

theorem heat_zero {m : ℕ} (H : Sq m) : heat H 0 = 1 := by
  ext i j
  unfold heat
  rw [tsum_eq_single 0]
  · simp [coeff]
  · intro k hk
    simp [coeff, zero_pow hk]

/-- Intertwining for rectangular matrices, also used with X = H. -/
theorem heat_intertwine {m n : ℕ} {H : Sq m} {K : Sq n}
    (hH : NonnegEntries (step H)) (hK : NonnegEntries (step K))
    (X : Matrix (Fin m) (Fin n) ℝ) (hX : H * X = X * K)
    {t : ℝ} (ht : 0 ≤ t) : heat H t * X = X * heat K t := by
  have hstep : step H * X = X * step K := by
    simp only [step, Matrix.sub_mul, Matrix.mul_sub, Matrix.add_mul, Matrix.mul_add,
      Matrix.one_mul, Matrix.mul_one, hX]
  have hp (k : ℕ) : step H ^ k * X = X * step K ^ k := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [pow_succ', pow_succ', Matrix.mul_assoc, ih, ← Matrix.mul_assoc, hstep, Matrix.mul_assoc]
  ext i j
  have hs : HasSum (fun k : ℕ => ∑ l, (coeff t k * (step H ^ k) i l) * X l j)
      ((heat H t * X) i j) := by
    rw [Matrix.mul_apply]
    exact hasSum_sum fun l _ => (heat_series hH ht i l).mul_right _
  have hs' : HasSum (fun k : ℕ => ∑ l, X i l * (coeff t k * (step K ^ k) l j))
      ((X * heat K t) i j) := by
    rw [Matrix.mul_apply]
    exact hasSum_sum fun l _ => (heat_series hK ht l j).mul_left _
  refine hs.unique ?_
  convert hs' using 1
  funext k
  have e := congrArg (fun M => M i j) (hp k)
  simp only [Matrix.mul_apply] at e
  simpa only [Finset.mul_sum, mul_assoc, mul_left_comm, mul_comm] using
    congrArg (fun z => coeff t k * z) e

theorem UD_comm (m : ℕ) {t : ℝ} (ht : 0 ≤ t) : UD m t * D m = D m * UD m t :=
  heat_intertwine (step_D_nn m) (step_D_nn m) (D m) rfl ht

theorem UN_d (m : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    UN m t * d m = d m * UD m t :=
  heat_intertwine (step_N_nn m) (step_D_nn m) (d m) (N_d m) ht

theorem UD_sym (m : ℕ) (t : ℝ) (i j : Fin m) : UD m t i j = UD m t j i := by
  have hs : (step (D m))ᵀ = step (D m) := by
    simp only [step_D, A, Matrix.transpose_add, Matrix.transpose_one, Matrix.transpose_transpose]
    rw [add_comm ((S m)ᵀ)]
  have hp (k : ℕ) : (step (D m) ^ k)ᵀ = step (D m) ^ k := by
    rw [Matrix.transpose_pow, hs]
  apply tsum_congr
  intro k
  rw [show (step (D m) ^ k) i j = (step (D m) ^ k) j i from
    congrArg (fun M => M j i) (hp k)]

#print axioms heat_series
#print axioms UN_d

end OneLoop
