import UB_FirstSign

/-!
Scalar bounds for absolute integrability. They include the empty
Dirichlet space (length one) and do not assume strict positivity.
-/

noncomputable section
open scoped Matrix Interval
open MeasureTheory

namespace OneLoop
namespace Upper

theorem g_le (n : ℕ) (hn : 1 ≤ n) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    g n u v ≤ 4 * delta n v := by
  have hc : CEntries (UD (n-1)) := heat_cont (step_D_nn (n-1))
  have h : Continuous (fun x => c n x v) :=
    ((((CEntries.const (J (n-1))ᵀ).mul hc).mul (CEntries.const (J (n-1)))).mul
      (CEntries.const (UD (n-1) v))).tr
  have he := one_c n (kernelODE _) hu hv (h.intervalIntegrable _ _)
  have hi : 0 ≤ ∫ s in (0:ℝ)..u, c n s v :=
    intervalIntegral.integral_nonneg hu (fun s hs => c_nn n hn hs.1 hv)
  unfold OneC at he
  rw [(delta_deriv n (kernelODE _) hv).deriv] at he
  linarith [loss_nonneg n hn hv]

theorem mD_le (n : ℕ) (hn : 1 ≤ n) {t : ℝ} (ht : 0 < t)
    {u : ℝ} (hu : u ∈ Set.Icc 0 t) : mD n t u ≤ G n t := by
  have d := segmentData n hn t ht
  have h := d.two_bound hn ht.le
  have hh : t/2 ∈ Set.Icc 0 t := ⟨by linarith, by linarith⟩
  have hm := motion_max ht.le d.motion_D
    (fun s hs => c_nn n hn hs.1 (sub_nonneg.mpr hs.2)) hu
  have he := h.1 _ hh
  rw [show t-t/2 = t/2 by ring] at he
  have hi : gamma n t (t/2) + (∫ x in t/2..t, gLine n t x) = G n t :=
    intervalIntegral.integral_add_adjacent_intervals (μ := volume)
      (d.continuous_g.intervalIntegrable _ _) (d.continuous_g.intervalIntegrable _ _)
  have hp : 0 ≤ ∫ x in t/2..t, gLine n t x :=
    intervalIntegral.integral_nonneg hh.2 (fun x hx =>
      g_nn n (hh.1.trans hx.1) (sub_nonneg.mpr hx.2))
  linarith [h.2.1 _ hh, h.2.2]

theorem transverse_le (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    transverse a b t ≤ qS a b t / 2 := by
  have da := segmentData a ha t ht
  have db := segmentData b hb t ht
  have hd : Continuous (mD b t) :=
    (show CEntries (UD (b-1)) from heat_cont (step_D_nn _)).motion_path t
  have h := intervalIntegral.integral_mono_on (μ := volume) ht.le
    ((da.continuous_D.mul hd).intervalIntegrable 0 t)
    ((da.continuous_D.intervalIntegrable _ _).mul_const (G b t))
    (fun u hu => mul_le_mul_of_nonneg_left (mD_le b hb ht hu)
      (show 0 ≤ cD a t u from c_nn a ha hu.1 (sub_nonneg.mpr hu.2)))
  rw [intervalIntegral.integral_mul_const, da.mass] at h
  simp only [Pi.mul_apply] at h
  unfold transverse
  linarith [spin_lower ht.le da db]

theorem orbital_range (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    0 ≤ orbital a b t ∧ orbital a b t ≤ qS a b t / 2 := by
  have da := segmentData a ha t ht
  have db := segmentData b hb t ht
  constructor
  · have hm (n : ℕ) {u : ℝ} (hu : u ∈ Set.Icc 0 t) : 0 ≤ mN n t u := by
      unfold mN displacement
      refine Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_
      exact mul_nonneg (mul_nonneg (sq_nonneg _) (heat_nn (step_N_nn _) hu.1 i j))
        (heat_nn (step_N_nn _) (sub_nonneg.mpr hu.2) j i)
    refine intervalIntegral.integral_nonneg ht.le (fun u hu => ?_)
    exact add_nonneg
      (mul_nonneg (c_nn a ha hu.1 (sub_nonneg.mpr hu.2)) (hm b hu))
      (mul_nonneg (c_nn b hb hu.1 (sub_nonneg.mpr hu.2)) (hm a hu))
  · have h₁ := orbital_upper ht.le ha hb da db
    have h₂ := orbital_upper ht.le hb ha db da
    rw [qS_sym b a t] at h₂
    have h₃ : Continuous (fun u => cD a t u * mN b t u) := da.continuous_D.mul db.continuous_m
    have h₄ : Continuous (fun u => cD b t u * mN a t u) := db.continuous_D.mul da.continuous_m
    unfold orbital
    rw [intervalIntegral.integral_add (h₃.intervalIntegrable _ _) (h₄.intervalIntegrable _ _)]
    linarith

theorem loss_le (n : ℕ) (hn : 1 ≤ n) {t : ℝ} (ht : 0 < t) :
    loss n t ≤ 2 * delta n t := by
  have d := segmentData n hn t ht
  have hk : 0 ≤ k n t := by
    rw [← d.mass]
    exact intervalIntegral.integral_nonneg ht.le (fun u hu =>
      c_nn n hn hu.1 (sub_nonneg.mpr hu.2))
  linarith [k_eq n t]

theorem Q_range {dim a b : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4)
    (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    0 ≤ Q dim a b t ∧ Q dim a b t ≤ 2 * qS a b t + 2 * qT a b t := by
  have hna := (nu_positive a ht.le).le
  have hnb := (nu_positive b ht.le).le
  have hT : 0 ≤ qT a b t := add_nonneg (mul_nonneg hna (delta_nonneg b ht.le))
    (mul_nonneg (delta_nonneg a ht.le) hnb)
  have hN : 0 ≤ qN a b t := div_nonneg
    (add_nonneg (mul_nonneg hna (loss_nonneg b hb ht.le))
      (mul_nonneg (loss_nonneg a ha ht.le) hnb)) (by norm_num)
  have hNT : qN a b t ≤ qT a b t / 2 := by
    unfold qN qT
    linarith only [mul_le_mul_of_nonneg_left (loss_le b hb ht) hna,
      mul_le_mul_of_nonneg_right (loss_le a ha ht) hnb]
  have hS := qS_nonneg a b ht.le
  have hX := transverse_nonneg a b ha ht.le
  have hX₀ := mul_nonneg (show 0 ≤ 4 - (dim : ℝ) from sub_nonneg.mpr (by exact_mod_cast h₄)) hX
  have hX₁ := mul_le_mul_of_nonneg_right
    (show 4 - (dim : ℝ) ≤ 2 by linarith [show (2:ℝ) ≤ dim by exact_mod_cast h₂]) hX
  have hX₂ := transverse_le a b ha hb ht
  obtain ⟨hO₀,hO₁⟩ := orbital_range a b ha hb ht
  unfold Q
  constructor <;> linarith


theorem qS_le {a b : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) {r A B : ℝ}
    (h₁ : ∀ s : ℝ, 0 ≤ s → delta a s ≤ A * Real.exp (-r*s))
    (h₂ : ∀ s : ℝ, 0 ≤ s → delta b s ≤ B * Real.exp (-r*s))
    {t : ℝ} (ht : 0 < t) :
    qS a b t ≤ 16 * A * B * t * Real.exp (-r*t) := by
  let M := 16 * A * B * Real.exp (-r*t)
  let W := fun x => gLine a t x * gLine b t (t-x)
  have hc : Continuous W := (segmentData a ha t ht).continuous_g.mul
    ((segmentData b hb t ht).continuous_g.comp (continuous_const.sub continuous_id))
  have hm (x : ℝ) (hx : x ∈ Set.Icc 0 t) : W x ≤ M := by
    have hu := hx.1
    have hv := sub_nonneg.mpr hx.2
    have hga := (g_le a ha hu hv).trans (mul_le_mul_of_nonneg_left (h₁ (t-x) hv) (by norm_num))
    have hgb := (g_le b hb hv hu).trans (mul_le_mul_of_nonneg_left (h₂ x hu) (by norm_num))
    simp only [W, gLine, sub_sub_cancel]
    refine (mul_le_mul hga hgb (g_nn b hv hu) ((g_nn a hu hv).trans hga)).trans_eq ?_
    unfold M
    rw [show -r*t = -r*(t-x) + -r*x by ring, Real.exp_add]
    ring
  have hi := intervalIntegral.integral_mono_on (μ := volume) ht.le
    (hc.intervalIntegrable _ _)
    ((continuous_const (y := M)).intervalIntegrable _ _) hm
  rw [intervalIntegral.integral_const, sub_zero, smul_eq_mul] at hi
  simp only [W, gLine, sub_sub_cancel, M] at hi
  unfold qS
  linarith

theorem nu_le {n : ℕ} (hn : 1 ≤ n) {t r A : ℝ} (ht : 0 ≤ t)
    (hr : 0 < r) (hA : 0 ≤ A) (hδ : delta n t ≤ A * Real.exp (-r*t)) :
    nu n t ≤ 1 + A := by
  rw [nu_eq_one_add_delta n hn ht]
  have h : Real.exp (-r*t) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg (by linarith) ht)
  linarith [mul_le_mul_of_nonneg_left h hA]

theorem qT_le {a b : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) {r A B : ℝ}
    (hr : 0 < r) (hA : 0 ≤ A) (hB : 0 ≤ B) {t : ℝ} (ht : 0 ≤ t)
    (h₁ : delta a t ≤ A * Real.exp (-r*t)) (h₂ : delta b t ≤ B * Real.exp (-r*t)) :
    qT a b t ≤ ((1+A)*B + A*(1+B)) * Real.exp (-r*t) := by
  have hna := nu_le ha ht hr hA h₁
  have hnb := nu_le hb ht hr hB h₂
  unfold qT
  linarith only [mul_le_mul hna h₂ (delta_nonneg b ht) (by positivity),
    mul_le_mul h₁ hnb (nu_positive b ht).le (by positivity)]


theorem absorb {P M r t : ℝ} (hP : 0 ≤ P) (hM : 0 ≤ M) (hr : 0 < r) (ht : 0 ≤ t) :
    (P*t + M) * Real.exp (-r*t) ≤ (P * (2/r) + M) * Real.exp (-(r/2)*t) := by
  have he := Real.add_one_le_exp (r/2*t)
  have he₁ : 1 ≤ Real.exp (r/2*t) := Real.one_le_exp_iff.mpr (by positivity)
  have he₂ : t ≤ 2/r * Real.exp (r/2*t) := by
    rw [div_mul_eq_mul_div, le_div_iff₀ hr]
    linarith
  calc
    _ ≤ ((P * (2/r) + M) * Real.exp (r/2*t)) * Real.exp (-r*t) := by
      exact mul_le_mul_of_nonneg_right
        (by linarith only [mul_le_mul_of_nonneg_left he₂ hP, mul_le_mul_of_nonneg_left he₁ hM])
        (Real.exp_pos _).le
    _ = _ := by rw [mul_assoc, ← Real.exp_add, show r/2*t + -r*t = -(r/2)*t by ring]

end Upper
end OneLoop
