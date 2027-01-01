import UB_FirstSign

/-!
Lemma cut (a). The trace of D(4-D)U reduces to a single diagonal
entry at the endpoint. Its monotonicity follows from walk inclusion.
This avoids any inversion of a Laplace transform.
-/
noncomputable section
open scoped Matrix Interval

namespace OneLoop

def cutDiff (a b : ℕ) (F : ℕ → ℝ → ℝ) (t : ℝ) : ℝ :=
  F (a+b) t - F a t - F b t

namespace LossCut

private def proj {m : ℕ} (i : Fin m) : Sq m :=
  Matrix.diagonal (fun j => if j = i then (1 : ℝ) else 0)

private theorem proj_trace {m : ℕ} (i : Fin m) (M : Sq m) :
    Matrix.trace (proj i * M) = M i i := by
  simp [proj, Matrix.trace, Matrix.diagonal_mul, ite_mul]

private theorem boundary (m : ℕ) :
    1 + 1 - S (m+1) * (S (m+1))ᵀ - (S (m+1))ᵀ * S (m+1) =
      proj (Fin.last m) + proj 0 := by
  rw [SSt, StS]
  ext i j
  simp only [proj, Matrix.sub_apply, Matrix.add_apply, Matrix.one_apply,
    Matrix.diagonal_apply, Fin.ext_iff, Fin.val_last, Fin.val_zero]
  split_ifs <;> first | omega | ring

private theorem algebra (m : ℕ) :
    (2 : ℝ) • D m + (2 : ℝ) • D m - D m * D m =
      (J m)ᵀ * J m + (2 : ℝ) • (1 + 1 - S m * (S m)ᵀ - (S m)ᵀ * S m) := by
  rw [J_skew]
  simp only [D_shift, A, J, two_smul, Matrix.mul_sub, Matrix.sub_mul,
    Matrix.add_mul, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, Matrix.neg_mul]
  abel

theorem trace_loss (m : ℕ) (M : Sq (m+1)) (h : M * D (m+1) = D (m+1) * M) :
    4 * Matrix.trace (D (m+1) * M) - Matrix.trace (D (m+1) * D (m+1) * M) =
      2 * (↑m + 2 : ℝ) * M (Fin.last m) (Fin.last m) := by
  have hc := corr_ends (1 : Sq (m+1)) M (by simp) h
  simp [corr, endTrace, Matrix.one_apply] at hc
  have he := congrArg (fun Q => Matrix.trace (Q * M)) (algebra (m+1))
  rw [boundary] at he
  simp only [Matrix.add_mul, Matrix.sub_mul, Matrix.smul_mul, Matrix.trace_sub,
    Matrix.trace_add, Matrix.trace_smul, smul_eq_mul, proj_trace] at he
  linarith

theorem loss_deriv (n : ℕ) (hn : 1 ≤ n) {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (loss n) (2 * (n : ℝ) * leftHeat n 1 t - 4 * loss n t) t := by
  have hd := ((MatDeriv.const (D (n-1)) t).mul ((kernelODE _ t ht).1)).tr
  have h : HasDerivAt (loss n) (-Matrix.trace (D (n-1) * D (n-1) * UD (n-1) t)) t := by
    change HasDerivAt (fun x => Matrix.trace (D (n-1) * UD (n-1) x)) _ t
    simpa only [zero_mul, zero_add, Matrix.mul_neg, Matrix.trace_neg,
      Matrix.mul_assoc] using! hd
  suffices he : 2 * (n : ℝ) * leftHeat n 1 t - 4 * loss n t =
      -Matrix.trace (D (n-1) * D (n-1) * UD (n-1) t) by rw [he]; exact h
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
  rw [add_comm 1 m]
  cases m with
  | zero => simp [leftHeat, entry, loss, Matrix.trace]
  | succ m =>
    have hp : leftHeat (m+1+1) 1 t = UD (m+1) t (Fin.last m) (Fin.last m) := by
      rw [leftHeat_eq_f (by omega) (by omega)]
      exact entry_at (UD (m+1) t) (Fin.last m) (Fin.last m)
    rw [hp]
    change 2 * (↑(m+1+1 : ℕ) : ℝ) * UD (m+1) t (Fin.last m) (Fin.last m) -
      4 * Matrix.trace (D (m+1) * UD (m+1) t) =
      -Matrix.trace (D (m+1) * D (m+1) * UD (m+1) t)
    push_cast
    linarith [trace_loss m _ (UD_comm (m+1) ht)]

theorem left_mono {a b : ℕ} (h : a ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    leftHeat a 1 t ≤ leftHeat b 1 t := by
  induction b, h using Nat.le_induction with
  | base => exact le_rfl
  | succ b _ ih =>
    refine ih.trans ?_
    have hb := leftHeat_series b 1 ht
    have hc := leftHeat_series (b+1) 1 ht
    rw [← hb.tsum_eq, ← hc.tsum_eq]
    exact hb.summable.tsum_le_tsum (fun k =>
      mul_le_mul_of_nonneg_left (walk_mono b k 1) (coeff_nn ht k)) hc.summable

theorem delta_at_zero (n : ℕ) : delta n 0 = ↑(n-1 : ℕ) := by
  simp [delta, UD, heat_zero, Matrix.trace]

theorem k_zero (n : ℕ) : k n 0 = 0 := by
  simp [k, UD, heat_zero, Matrix.trace, A, S]

theorem loss_at_zero (n : ℕ) : loss n 0 = 2 * ↑(n-1 : ℕ) := by
  linarith [k_eq n 0, k_zero n, delta_at_zero n]

theorem k_mass (n : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    (∫ x in (0:ℝ)..t, cD n t x) = k n t :=
  FluxPath.total (FluxPath.flow_D (n-1) (kernelODE _)) ht (pos_D _)
    ((show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).corr_path t)

theorem k_cut (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ cutDiff a b k t := by
  have hc (n : ℕ) : Continuous (cD n t) :=
    (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).corr_path t
  have h := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
    (((hc a).add (hc b)).intervalIntegrable 0 t) ((hc (a+b)).intervalIntegrable 0 t)
    (fun s hs => cut_b a b ha hb hs.1 (sub_nonneg.mpr hs.2))
  simp only [Pi.add_apply] at h
  rw [intervalIntegral.integral_add ((hc a).intervalIntegrable _ _)
      ((hc b).intervalIntegrable _ _), k_mass a ht, k_mass b ht, k_mass (a+b) ht] at h
  unfold cutDiff
  linarith

theorem integrating_factor {F F' : ℝ → ℝ} (q : ℝ)
    (h : ∀ s : ℝ, 0 ≤ s → HasDerivAt F (F' s) s)
    (hp : ∀ s : ℝ, 0 ≤ s → 0 ≤ q * F s + F' s) {t : ℝ} (ht : 0 ≤ t) :
    F 0 * Real.exp (-q * t) ≤ F t := by
  have hd (s : ℝ) (hs : 0 ≤ s) :
      HasDerivAt (fun x => Real.exp (q*x) * F x)
        ((Real.exp (q*s) * (q*1)) * F s + Real.exp (q*s) * F' s) s :=
    (((hasDerivAt_id' s).const_mul q).exp).mul (h s hs)
  have hm : MonotoneOn (fun x => Real.exp (q*x) * F x) (Set.Ici 0) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg
      (f' := fun s => (Real.exp (q*s) * (q*1)) * F s + Real.exp (q*s) * F' s)
      (convex_Ici 0) (fun s hs => (hd s hs).continuousAt.continuousWithinAt)
      (fun s hs => (hd s (interior_subset hs)).hasDerivWithinAt) ?_
    intro s hs
    rw [mul_one, mul_assoc, ← mul_add]
    exact mul_nonneg (Real.exp_pos _).le (hp s (interior_subset hs))
  have hz := hm (Set.left_mem_Ici) ht ht
  simp only [mul_zero, Real.exp_zero, one_mul] at hz
  rw [neg_mul, Real.exp_neg, ← div_eq_mul_inv, div_le_iff₀ (Real.exp_pos _), mul_comm (F t)]
  exact hz

theorem delta_diff_deriv (a b : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (cutDiff a b delta) (-cutDiff a b loss t) t := by
  have h (n : ℕ) := delta_deriv n (kernelODE _) ht
  have hd := ((h (a+b)).sub (h a)).sub (h b)
  convert hd using 1 <;> first | rfl | (unfold cutDiff; ring)

theorem delta_lower (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    Real.exp (-2*t) ≤ cutDiff a b delta t := by
  have hp (s : ℝ) (hs : 0 ≤ s) : 0 ≤ 2 * cutDiff a b delta s + -cutDiff a b loss s := by
    have h := k_cut a b ha hb hs
    simp only [cutDiff, k_eq] at h ⊢
    linarith
  have hz : cutDiff a b delta 0 = 1 := by
    simp only [cutDiff, delta_at_zero, Nat.cast_sub ha, Nat.cast_sub hb,
      Nat.cast_sub (show 1 ≤ a+b by omega), Nat.cast_add, Nat.cast_one]
    ring
  have he := integrating_factor (F := cutDiff a b delta) (F' := fun s => -cutDiff a b loss s)
    2 (fun _ hs => delta_diff_deriv a b hs) hp ht
  rwa [hz, one_mul] at he

theorem loss_lower (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    2 * Real.exp (-4*t) ≤ cutDiff a b loss t := by
  let F' := fun (n : ℕ) (s : ℝ) => 2 * (n : ℝ) * leftHeat n 1 s - 4 * loss n s
  have hd (s : ℝ) (hs : 0 ≤ s) : HasDerivAt (cutDiff a b loss) (cutDiff a b F' s) s :=
    ((loss_deriv (a+b) (by omega) hs).sub (loss_deriv a ha hs)).sub (loss_deriv b hb hs)
  have hp (s : ℝ) (hs : 0 ≤ s) : 0 ≤ 4 * cutDiff a b loss s + cutDiff a b F' s := by
    have h₁ := mul_le_mul_of_nonneg_left (left_mono (show a ≤ a+b by omega) hs)
      (Nat.cast_nonneg a : (0:ℝ) ≤ a)
    have h₂ := mul_le_mul_of_nonneg_left (left_mono (show b ≤ a+b by omega) hs)
      (Nat.cast_nonneg b : (0:ℝ) ≤ b)
    simp only [cutDiff, F', Nat.cast_add]
    linarith
  have hz : cutDiff a b loss 0 = 2 := by
    simp only [cutDiff, loss_at_zero, Nat.cast_sub ha, Nat.cast_sub hb,
      Nat.cast_sub (show 1 ≤ a+b by omega), Nat.cast_add, Nat.cast_one]
    ring
  have he := integrating_factor 4 hd hp ht
  rwa [hz] at he

theorem strict_drop (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    StrictAntiOn (cutDiff a b delta) (Set.Ici 0) := by
  apply strictAntiOn_of_deriv_neg (convex_Ici 0)
    (fun s hs => (delta_diff_deriv a b hs).continuousAt.continuousWithinAt)
  intro s hs
  have hh : 0 ≤ s := interior_subset hs
  rw [(delta_diff_deriv a b hh).deriv]
  exact neg_neg_of_pos ((mul_pos (by norm_num) (Real.exp_pos _)).trans_le
    (loss_lower a b ha hb hh))

end LossCut

theorem cut_a (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    StrictAntiOn (cutDiff a b delta) (Set.Ici 0) ∧
    ∀ t : ℝ, 0 ≤ t →
      HasDerivAt (cutDiff a b delta) (-cutDiff a b loss t) t ∧
      2 * Real.exp (-4*t) ≤ cutDiff a b loss t ∧
      Real.exp (-2*t) ≤ cutDiff a b delta t ∧
      0 ≤ cutDiff a b k t ∧ cutDiff a b k t ≤ 2 * cutDiff a b delta t := by
  refine ⟨LossCut.strict_drop a b ha hb, fun t ht =>
    ⟨LossCut.delta_diff_deriv a b ht, LossCut.loss_lower a b ha hb ht,
    LossCut.delta_lower a b ha hb ht, LossCut.k_cut a b ha hb ht, ?_⟩⟩
  have h := LossCut.loss_lower a b ha hb ht
  simp only [cutDiff, k_eq] at h ⊢
  linarith [Real.exp_pos (-4*t)]

#print axioms cut_a

end OneLoop
