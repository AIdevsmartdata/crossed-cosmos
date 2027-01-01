import UB_Cut

/-!
The matrix part of Lemma one. KernelODE is the outstanding analytic
input for differentiating the shifted series. All uses are explicit.
-/

noncomputable section

open scoped Matrix Interval

namespace OneLoop

def Entries {m n : ℕ} (T : Matrix (Fin m) (Fin n) ℝ) : Prop := ∀ i j, 0 ≤ T i j

theorem entries_mul {m n p : ℕ} {U : Matrix (Fin m) (Fin n) ℝ}
    {V : Matrix (Fin n) (Fin p) ℝ} (hu : Entries U) (hv : Entries V) : Entries (U * V) := by
  intro i j
  rw [Matrix.mul_apply]
  exact Finset.sum_nonneg fun l _ => mul_nonneg (hu i l) (hv l j)

theorem trace_nn {m : ℕ} {T : Sq m} (h : Entries T) : 0 ≤ Matrix.trace T :=
  Finset.sum_nonneg fun i _ => h i i

theorem g_nn (n : ℕ) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) : 0 ≤ g n u v := by
  let m := n - 1
  have un : Entries (UN m u) := heat_nn (step_N_nn m) hu
  have ud : Entries (UD m v) := heat_nn (step_D_nn m) hv
  have hp : Entries (P m) := P_nonneg m
  have ht : Entries (P m)ᵀ := fun i j => hp j i
  exact trace_nn (entries_mul (entries_mul (entries_mul un hp) ud) ht)

theorem k_eq (n : ℕ) (t : ℝ) : k n t = 2 * delta n t - loss n t := by
  simp only [k, delta, loss, D_shift, Matrix.sub_mul, Matrix.add_mul, Matrix.one_mul,
    Matrix.trace_sub, Matrix.trace_add]
  ring

theorem g_zero (n : ℕ) (t : ℝ) : g n 0 t = 4 * delta n t - loss n t := by
  let m := n - 1
  change Matrix.trace (heat (N m) 0 * P m * UD m t * (P m)ᵀ) = _
  rw [heat_zero, Matrix.one_mul, Matrix.trace_mul_comm, ← Matrix.mul_assoc,
    Pt_P, Matrix.sub_mul, Matrix.smul_mul, Matrix.one_mul, Matrix.trace_sub,
    Matrix.trace_smul, smul_eq_mul] <;> rfl

theorem c_sym (n : ℕ) (u v : ℝ) : c n u v = c n v u := by
  let m := n - 1
  unfold c corr
  rw [J_skew, Matrix.neg_mul, Matrix.neg_mul, Matrix.neg_mul, Matrix.trace_neg,
    Matrix.neg_mul, Matrix.neg_mul, Matrix.neg_mul, Matrix.trace_neg]
  rw [Matrix.mul_assoc (J m * UD m u), Matrix.mul_assoc (J m * UD m v),
    Matrix.trace_mul_comm]

theorem cD_sym (n : ℕ) (t u : ℝ) : cD n t (t - u) = cD n t u := by
  rw [cD, sub_sub_cancel, c_sym, cD]

/-- Matrix coefficient of minus the first partial derivative of g. -/
theorem partial_g (m : ℕ) {u : ℝ} (hu : 0 ≤ u) (v : ℝ) :
    Matrix.trace (UN m u * N m * P m * UD m v * (P m)ᵀ) =
    corr (UD m u) (UD m v) := by
  rw [N, ← Matrix.mul_assoc (UN m u), UN_d m hu]
  simp only [Matrix.mul_assoc]
  rw [Matrix.trace_mul_comm (d m)]
  simp only [← Matrix.mul_assoc]
  -- Rotate once more to put Pᵀ d at the left of the trace.
  rw [Matrix.mul_assoc _ (P m)ᵀ (d m), Pt_d]
  rw [Matrix.trace_mul_comm _ (J m)]
  simp only [Matrix.mul_assoc]
  rw [← Matrix.mul_assoc (d m)ᵀ (P m), dt_P]
  unfold corr
  rw [J_skew]
  simp only [Matrix.mul_assoc, Matrix.mul_neg, Matrix.neg_mul]

def boundaryTrace (n : ℕ) (t u : ℝ) : ℝ :=
  let m := n - 1
  Matrix.trace (UN m u * (P m * D m - N m * P m) * UD m (t - u) * (P m)ᵀ)

theorem boundary_nn (n : ℕ) (t u : ℝ) (hu : u ∈ Set.Icc 0 t) :
    0 ≤ boundaryTrace n t u := by
  let m := n - 1
  have un : Entries (UN m u) := heat_nn (step_N_nn m) hu.1
  have ud : Entries (UD m (t - u)) := heat_nn (step_D_nn m) (sub_nonneg.mpr hu.2)
  have hp : Entries (P m) := P_nonneg m
  have ht : Entries (P m)ᵀ := fun i j => hp j i
  have hb : Entries (P m * D m - N m * P m) := by
    rw [P_D, add_sub_cancel_left, two_smul]
    have h := entries_mul (show Entries (B m) from B_nonneg m) hp
    intro i j
    rw [Matrix.add_apply]
    exact add_nonneg (h i j) (h i j)
  exact trace_nn (entries_mul (entries_mul (entries_mul un hb) ud) ht)

def MatDeriv {m n : ℕ} (F : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (F' : Matrix (Fin m) (Fin n) ℝ) (x : ℝ) : Prop :=
  ∀ i j, HasDerivAt (fun s => F s i j) (F' i j) x

theorem MatDeriv.mul {m n p : ℕ}
    {F : ℝ → Matrix (Fin m) (Fin n) ℝ} {F' : Matrix (Fin m) (Fin n) ℝ}
    {H : ℝ → Matrix (Fin n) (Fin p) ℝ} {H' : Matrix (Fin n) (Fin p) ℝ}
    {x : ℝ} (hF : MatDeriv F F' x) (hH : MatDeriv H H' x) :
    MatDeriv (fun s => F s * H s) (F' * H x + F x * H') x := by
  intro i j
  simp only [Matrix.add_apply, Matrix.mul_apply, ← Finset.sum_add_distrib]
  exact HasDerivAt.fun_sum fun l _ => (hF i l).mul (hH l j)

theorem MatDeriv.const {m n : ℕ} (A : Matrix (Fin m) (Fin n) ℝ) (x : ℝ) :
    MatDeriv (fun _ => A) 0 x := fun i j => hasDerivAt_const _ _

theorem MatDeriv.right {m n p : ℕ}
    {F : ℝ → Matrix (Fin m) (Fin n) ℝ} {F' : Matrix (Fin m) (Fin n) ℝ}
    {x : ℝ} (hF : MatDeriv F F' x) (A : Matrix (Fin n) (Fin p) ℝ) :
    MatDeriv (fun s => F s * A) (F' * A) x := by
  simpa only [Matrix.mul_zero, add_zero] using hF.mul (MatDeriv.const A x)

theorem MatDeriv.tr {m : ℕ} {F : ℝ → Sq m} {F' : Sq m} {x : ℝ}
    (hF : MatDeriv F F' x) :
    HasDerivAt (fun s => Matrix.trace (F s)) (Matrix.trace F') x :=
  HasDerivAt.fun_sum fun i _ => hF i i

/-- Sufficient local heat equations. The two orders in the products
are chosen to keep the later trace calculations short. -/
def KernelODE (m : ℕ) : Prop :=
  ∀ u : ℝ, 0 ≤ u →
    MatDeriv (UD m) (-(D m * UD m u)) u ∧
    MatDeriv (UN m) (-(UN m u * N m)) u

theorem delta_deriv (n : ℕ) (h : KernelODE (n - 1)) {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (delta n) (-loss n t) t := by
  unfold delta loss
  simpa only [Matrix.trace_neg] using (h t ht).1.tr

theorem g_deriv (n : ℕ) (h : KernelODE (n - 1)) {u : ℝ} (hu : 0 ≤ u) (v : ℝ) :
    HasDerivAt (fun s => g n s v) (-c n u v) u := by
  let m := n - 1
  have hd := ((((h u hu).2.right (P m)).right (UD m v)).right (P m)ᵀ).tr
  simpa only [Matrix.neg_mul, Matrix.trace_neg, partial_g m hu v, g, c, m] using hd

theorem gLine_deriv (n : ℕ) (h : KernelODE (n - 1)) {t u : ℝ} (hu : u ∈ Set.Icc 0 t) :
    HasDerivAt (gLine n t) (boundaryTrace n t u) u := by
  let m := n - 1
  have hD : MatDeriv (fun s => UD m (t - s)) (D m * UD m (t - u)) u := by
    intro i j
    have h' := (h (t - u) (sub_nonneg.mpr hu.2)).1 i j
    simpa only [Function.comp_def, Matrix.neg_apply, mul_neg, mul_one, neg_neg] using
      h'.comp u ((hasDerivAt_id' u).const_sub t)
  have hd := ((((h u hu.1).2.right (P m)).mul hD).right (P m)ᵀ).tr
  have he : (-(UN m u * N m) * P m * UD m (t - u) +
      (UN m u * P m) * (D m * UD m (t - u))) =
      UN m u * (P m * D m - N m * P m) * UD m (t - u) := by
    simp only [Matrix.neg_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]
    abel
  rw [he] at hd
  exact hd

theorem one_b (n : ℕ) (h : KernelODE (n - 1)) {t : ℝ} (ht : 0 ≤ t)
    (hl : 0 ≤ loss n t) : OneB n t := by
  have hm : MonotoneOn (gLine n t) (Set.Icc 0 t) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (f' := boundaryTrace n t)
      (convex_Icc 0 t) ?_ ?_ ?_
    · exact fun u hu => (gLine_deriv n h hu).continuousAt.continuousWithinAt
    · exact fun u hu => (gLine_deriv n h (interior_subset hu)).hasDerivWithinAt
    · exact fun u hu => boundary_nn n t u (interior_subset hu)
  have h0 : gLine n t 0 = 4 * delta n t - loss n t := by rw [gLine, sub_zero, g_zero]
  refine ⟨hm, ?_, ?_, fun u hu => hm ⟨le_rfl, ht⟩ hu hu.1⟩
  · rw [h0, (delta_deriv n h ht).deriv, sub_eq_add_neg]
  · rw [h0, k_eq]
    linarith

theorem one_c (n : ℕ) (h : KernelODE (n - 1)) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hi : IntervalIntegrable (fun s => c n s v) MeasureTheory.volume 0 u) : OneC n u v := by
  have he : (∫ s in (0 : ℝ)..u, -c n s v) = g n u v - g n 0 v := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun s => g n s v) (fun s hs => ?_) hi.neg
    rw [Set.uIcc_of_le hu] at hs
    exact g_deriv n h hs.1 v
  rw [intervalIntegral.integral_neg, g_zero] at he
  unfold OneC
  rw [(delta_deriv n h hv).deriv]
  linarith

#print axioms partial_g
#print axioms one_b
#print axioms one_c

end OneLoop
