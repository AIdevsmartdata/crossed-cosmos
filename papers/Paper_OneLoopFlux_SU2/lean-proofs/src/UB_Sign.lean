import UB_Comparison

/-!
The scalar sign argument. SideData lists the analytic inputs for ONE
segment only. In particular it contains no comparison between two sides.
-/

noncomputable section

open scoped Interval

namespace OneLoop

theorem delta_nonneg (n : ℕ) {t : ℝ} (ht : 0 ≤ t) : 0 ≤ delta n t :=
  trace_nn (show Entries (UD (n - 1) t) from heat_nn (step_D_nn _) ht)

theorem delta_positive (n : ℕ) (hn : 2 ≤ n) {t : ℝ} (ht : 0 ≤ t) : 0 < delta n t := by
  let i : Fin (n - 1) := ⟨0, by omega⟩
  have hp := heat_diag_pos (step_D_nn (n - 1)) ht i
  exact hp.trans_le (Finset.single_le_sum (f := fun j => UD (n - 1) t j j)
    (fun j _ => heat_nn (step_D_nn _) ht j j) (Finset.mem_univ i))

theorem nu_positive (n : ℕ) {t : ℝ} (ht : 0 ≤ t) : 0 < nu n t := by
  let i : Fin (n - 1 + 1) := 0
  have hp := heat_diag_pos (step_N_nn (n - 1)) ht i
  exact hp.trans_le (Finset.single_le_sum (f := fun j => UN (n - 1) t j j)
    (fun j _ => heat_nn (step_N_nn _) ht j j) (Finset.mem_univ i))

theorem qT_positive (a b : ℕ) (hab : 1 < a * b) {t : ℝ} (ht : 0 ≤ t) :
    0 < qT a b t := by
  have ha := nu_positive a ht
  have hb := nu_positive b ht
  have h : 2 ≤ a ∨ 2 ≤ b := by
    by_contra! h
    have := Nat.mul_le_mul (show a ≤ 1 by omega) (show b ≤ 1 by omega)
    omega
  rcases h with h | h
  · exact add_pos_of_nonneg_of_pos (mul_nonneg ha.le (delta_nonneg b ht))
      (mul_pos (delta_positive a h ht) hb)
  · exact add_pos_of_pos_of_nonneg (mul_pos ha (delta_positive b h ht))
      (mul_nonneg (delta_nonneg a ht) hb.le)

theorem qS_nonneg (a b : ℕ) {t : ℝ} (ht : 0 ≤ t) : 0 ≤ qS a b t := by
  refine intervalIntegral.integral_nonneg ht (fun u hu => ?_)
  exact mul_nonneg (g_nn a hu.1 (sub_nonneg.mpr hu.2)) (g_nn b (sub_nonneg.mpr hu.2) hu.1)

theorem qS_sym (a b : ℕ) (t : ℝ) : qS a b t = qS b a t := by
  let F := fun u => g a u (t - u) * g b (t - u) u
  have he : (∫ u in (0 : ℝ)..t, F (t - u)) = qS a b t := by
    rw [intervalIntegral.integral_comp_sub_left F t, sub_self, sub_zero] <;> rfl
  rw [← he]
  simp only [qS, F, sub_sub_cancel, mul_comm]

theorem mD_nonneg (n : ℕ) {t u : ℝ} (hu : u ∈ Set.Icc 0 t) : 0 ≤ mD n t u := by
  unfold mD displacement
  refine Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_
  exact mul_nonneg (mul_nonneg (sq_nonneg _) (heat_nn (step_D_nn _) hu.1 i j))
    (heat_nn (step_D_nn _) (sub_nonneg.mpr hu.2) j i)

theorem transverse_nonneg (a b : ℕ) (ha : 1 ≤ a) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ transverse a b t := by
  refine intervalIntegral.integral_nonneg ht (fun u hu => ?_)
  exact mul_nonneg (c_nn a ha hu.1 (sub_nonneg.mpr hu.2)) (mD_nonneg b hu)

/-- Analytic inputs used at fixed proper time. All apply also to n=1,
where the site space is empty. The continuity assumptions concern
functions of a single real variable on the whole real line. -/
structure SideData (n : ℕ) (t : ℝ) : Prop where
  ode : KernelODE (n - 1)
  loss_nn : 0 ≤ loss n t
  continuous_g : Continuous (gLine n t)
  continuous_D : Continuous (cD n t)
  continuous_N : Continuous (cN n t)
  continuous_m : Continuous (mN n t)
  mass : (∫ u in (0 : ℝ)..t, cD n t u) = k n t
  motion_D : Motion (mD n t) (cD n t) t
  motion_N : Motion (mN n t) (cN n t) t

theorem SideData.oneB {n : ℕ} {t : ℝ} (h : SideData n t) (ht : 0 ≤ t) : OneB n t :=
  one_b n h.ode ht h.loss_nn

theorem SideData.two_bound {n : ℕ} {t : ℝ} (h : SideData n t) (hn : 1 ≤ n) (ht : 0 ≤ t) :
    Two n t := by
  cases n with
  | zero => omega
  | succ m =>
    exact two m ht h.ode h.continuous_D h.continuous_N h.continuous_g
      h.motion_D h.motion_N (h.oneB ht) h.mass

theorem spin_lower {a b : ℕ} {t : ℝ} (ht : 0 ≤ t) (ha : SideData a t) (hb : SideData b t) :
    2 * k a t * G b t ≤ qS a b t := by
  let W := fun x => gLine b t (t - x)
  have hc : Continuous W := hb.continuous_g.comp (continuous_const.sub continuous_id)
  have hs : (∫ x in (0 : ℝ)..t, W x) = G b t := by
    unfold W
    rw [intervalIntegral.integral_comp_sub_left (gLine b t) t, sub_self, sub_zero] <;> rfl
  have hprod : Continuous (fun u => gLine a t u * W u) := ha.continuous_g.mul hc
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
    ((hc.intervalIntegrable 0 t).const_mul (2 * k a t))
    (hprod.intervalIntegrable 0 t) (fun u hu =>
      mul_le_mul_of_nonneg_right ((ha.oneB ht).2.2.1.trans ((ha.oneB ht).2.2.2 u hu))
        (show 0 ≤ W u by
          simp only [W, gLine, sub_sub_cancel]
          exact g_nn _ (sub_nonneg.mpr hu.2) hu.1))
  rw [intervalIntegral.integral_const_mul, hs] at hi
  simpa only [W, gLine, sub_sub_cancel, qS] using hi

private theorem orbit_cont {a b : ℕ} {t : ℝ} (da : SideData a t) (db : SideData b t) :
    Continuous (fun u => cD a t u * mN b t u) := da.continuous_D.mul db.continuous_m

theorem orbital_upper {a b : ℕ} {t : ℝ} (ht : 0 ≤ t) (ha : 1 ≤ a) (hb : 1 ≤ b)
    (da : SideData a t) (db : SideData b t) :
    (∫ u in (0 : ℝ)..t, cD a t u * mN b t u) ≤ qS a b t / 4 := by
  have hm := db.two_bound hb ht
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
    ((orbit_cont da db).intervalIntegrable 0 t)
    ((da.continuous_D.intervalIntegrable 0 t).mul_const (G b t / 2))
    (fun u hu => mul_le_mul_of_nonneg_left ((hm.2.1 u hu).trans hm.2.2)
      (show 0 ≤ cD a t u from c_nn a ha hu.1 (sub_nonneg.mpr hu.2)))
  rw [intervalIntegral.integral_mul_const, da.mass] at hi
  linarith [spin_lower ht da db]

theorem sign_at {dim a b : ℕ} {t : ℝ} (hd : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b)
    (hab : 1 < a * b) (ht : 0 ≤ t) (da : SideData a t) (db : SideData b t) :
    0 < qT a b t + qN a b t + qS a b t / 2 ∧
    qT a b t + qN a b t + qS a b t / 2 ≤ Q dim a b t := by
  have hN : 0 ≤ qN a b t :=
    div_nonneg (add_nonneg (mul_nonneg (nu_positive a ht).le db.loss_nn)
      (mul_nonneg da.loss_nn (nu_positive b ht).le)) (by norm_num)
  constructor
  · linarith [qT_positive a b hab ht, qS_nonneg a b ht]
  · have h₁ := orbital_upper ht ha hb da db
    have h₂ := orbital_upper ht hb ha db da
    rw [qS_sym b a t] at h₂
    have h₃ := mul_nonneg (show 0 ≤ 4 - (dim : ℝ) from sub_nonneg.mpr (by exact_mod_cast hd))
      (transverse_nonneg a b ha ht)
    unfold Q orbital
    rw [intervalIntegral.integral_add
      ((orbit_cont da db).intervalIntegrable _ _)
      ((orbit_cont db da).intervalIntegrable _ _)]
    linarith

theorem sign_of_side_data (h : ∀ n : ℕ, 1 ≤ n → ∀ t : ℝ, 0 < t → SideData n t) :
    QPositive := by
  intro dim a b _ hd ha hb hab t ht
  exact sign_at hd ha hb hab ht.le (h a ha t ht) (h b hb t ht)

theorem doubling_of_superadditive (h : QSuperadditive) {dim a b : ℕ}
    (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    2 * Q dim a b t < Q dim a (2 * b) t := by
  rw [two_mul, two_mul]
  exact h dim a b b h₂ h₄ ha hb hb t ht

#print axioms qT_positive
#print axioms sign_of_side_data

end OneLoop
