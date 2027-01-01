import UB_LossCut

/-!
Lemma cut (c). Set w = r-s, then exchange the two times on the triangle
0 ≤ w ≤ r ≤ u. The remainder is a tail of the correlation at time t-w.
-/

noncomputable section
open scoped Matrix Interval
open Set MeasureTheory

namespace OneLoop
namespace GammaCut

private theorem triangle {f : ℝ → ℝ → ℝ} (hf : Continuous (Function.uncurry f))
    {u : ℝ} (hu : 0 ≤ u) :
    IntervalIntegrable (fun w => ∫ r in w..u, f r w) volume 0 u ∧
    (∫ r in (0:ℝ)..u, ∫ w in (0:ℝ)..r, f r w) =
    (∫ w in (0:ℝ)..u, ∫ r in w..u, f r w) := by
  let F : ℝ → ℝ → ℝ := fun r w => (Iic r).indicator (f r) w
  have hi : Integrable (Function.uncurry F)
      ((volume.restrict (Ioc 0 u)).prod (volume.restrict (Ioc 0 u))) := by
    rw [Measure.prod_restrict]
    have hi : IntegrableOn (Function.uncurry f) (Icc 0 u ×ˢ Icc 0 u) :=
      hf.continuousOn.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)
    exact (hi.mono_set (prod_mono Ioc_subset_Icc_self Ioc_subset_Icc_self)).indicator
      (measurableSet_le measurable_snd measurable_fst)
  have hl (r : ℝ) (hr : r ∈ Ioc 0 u) :
      (∫ w in (0:ℝ)..r, f r w) = ∫ w in Ioc (0:ℝ) u, F r w := by
    change _ = ∫ w in Ioc (0:ℝ) u, (Iic r).indicator (f r) w
    have e : Ioc (0:ℝ) u ∩ Iic r = Ioc 0 r := by
      ext w
      simp only [mem_inter_iff, mem_Ioc, mem_Iic]
      exact ⟨fun h => ⟨h.1.1, h.2⟩, fun h => ⟨⟨h.1, h.2.trans hr.2⟩, h.2⟩⟩
    rw [setIntegral_indicator measurableSet_Iic, e, intervalIntegral.integral_of_le hr.1.le]
  have hr (w : ℝ) (hw : w ∈ Ioc 0 u) :
      (∫ r in Ioc (0:ℝ) u, F r w) = ∫ r in w..u, f r w := by
    have e₁ (r : ℝ) : F r w = (Ici w).indicator (fun x => f x w) r := by
      by_cases hw : w ≤ r <;> simp [F, indicator, hw]
    have e₂ : Ioc (0:ℝ) u ∩ Ici w = Icc w u := by
      ext r
      simp only [mem_inter_iff, mem_Ioc, mem_Ici, mem_Icc]
      exact ⟨fun h => ⟨h.2, h.1.2⟩, fun h => ⟨⟨hw.1.trans_le h.1, h.2⟩, h.1⟩⟩
    simp_rw [e₁]
    rw [setIntegral_indicator measurableSet_Ici, e₂, integral_Icc_eq_integral_Ioc,
      intervalIntegral.integral_of_le hw.2]
  constructor
  · rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hu]
    exact hi.integral_prod_right.congr (ae_restrict_of_forall_mem measurableSet_Ioc hr)
  · rw [intervalIntegral.integral_of_le hu, intervalIntegral.integral_of_le hu,
      setIntegral_congr_fun measurableSet_Ioc hl, integral_integral_swap (f := F) hi]
    exact setIntegral_congr_fun measurableSet_Ioc hr


private theorem c_cont (n : ℕ) {α : Type} [TopologicalSpace α] {x y : α → ℝ}
    (hx : Continuous x) (hy : Continuous y) :
    Continuous (fun z => c n (x z) (y z)) := by
  let m := n - 1
  have hd : CEntries (UD m) := heat_cont (step_D_nn m)
  simp only [c, corr, Matrix.trace, Matrix.diag_apply, Matrix.mul_apply]
  refine continuous_finsetSum _ (fun i _ => continuous_finsetSum _ (fun j _ => ?_))
  refine Continuous.mul (continuous_finsetSum _ (fun k _ => ?_)) ((hd j i).comp hy)
  refine Continuous.mul (continuous_finsetSum _ (fun l _ => ?_)) continuous_const
  exact continuous_const.mul ((hd l k).comp hx)

def tail (n : ℕ) (t u w : ℝ) : ℝ :=
  ∫ s in (u-w)..(t-w), cD n (t-w) s

theorem delta_cont (n : ℕ) : Continuous (delta n) :=
  (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).tr

theorem k_cont (n : ℕ) : Continuous (k n) :=
  ((CEntries.const (A (n-1))).mul
    (show CEntries (UD (n-1)) from heat_cont (step_D_nn _))).tr

theorem gLine_cont (n : ℕ) (t : ℝ) : Continuous (gLine n t) :=
  ((((show CEntries (UN (n-1)) from heat_cont (step_N_nn _)).mul
    (CEntries.const (P (n-1)))).mul
    ((show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).reverse t)).mul
      (CEntries.const (P (n-1))ᵀ)).tr


private theorem triangle_current (n : ℕ) {t u : ℝ} (hu : 0 ≤ u) (hut : u ≤ t) :
    IntervalIntegrable (tail n t u) volume 0 u ∧
    gamma n t u = 2 * (∫ s in (t-u)..t, delta n s) + ∫ w in (0:ℝ)..u, tail n t u w := by
  let F : ℝ → ℝ → ℝ := fun r w => c n (r-w) (t-r)
  have hc : Continuous (Function.uncurry F) :=
    c_cont n (continuous_fst.sub continuous_snd) (continuous_const.sub continuous_fst)
  obtain ⟨hi,he⟩ := triangle hc hu
  have hl (r : ℝ) (hr : r ∈ Set.Icc (0:ℝ) u) :
      (∫ w in (0:ℝ)..r, F r w) = 2 * delta n (t-r) + k n (t-r) - gLine n t r := by
    have hv : 0 ≤ t-r := sub_nonneg.mpr (hr.2.trans hut)
    have hc' : Continuous (fun x => c n x (t-r)) := c_cont n continuous_id continuous_const
    have hc'' := one_c n (kernelODE _) hr.1 hv (hc'.intervalIntegrable _ _)
    unfold OneC at hc''
    rw [(delta_deriv n (kernelODE _) hv).deriv] at hc''
    have hp := intervalIntegral.integral_comp_sub_left (fun x => c n x (t-r))
      (a := 0) (b := r) r
    simp only [sub_self, sub_zero] at hp
    change (∫ w in (0:ℝ)..r, c n (r-w) (t-r)) = _
    rw [hp, k_eq, gLine]
    linarith
  have hr (w : ℝ) (hw : w ∈ Set.Icc (0:ℝ) u) :
      (∫ r in w..u, F r w) = k n (t-w) - tail n t u w := by
    have hp := intervalIntegral.integral_comp_sub_right (cD n (t-w)) (a := w) (b := u) w
    simp only [sub_self] at hp
    have hf : (fun r => F r w) = (fun r => cD n (t-w) (r-w)) := by
      funext r
      simp only [F, cD, sub_sub_sub_cancel_right]
    change (∫ r in w..u, (fun r => F r w) r) = _
    rw [hf, hp, tail, ← LossCut.k_mass n (sub_nonneg.mpr (hw.2.trans hut))]
    have hcd : Continuous (cD n (t-w)) :=
      (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).corr_path _
    exact eq_sub_of_add_eq (intervalIntegral.integral_add_adjacent_intervals
      (hcd.intervalIntegrable _ _) (hcd.intervalIntegrable _ _))

  have hk : Continuous (fun w => k n (t-w)) := (k_cont n).comp (continuous_const.sub continuous_id)
  have hd : Continuous (fun w => delta n (t-w)) :=
    (delta_cont n).comp (continuous_const.sub continuous_id)
  have hi' : IntervalIntegrable (tail n t u) volume 0 u := by
    refine ((hk.intervalIntegrable _ _).sub hi).congr ?_
    intro w hw
    rw [Set.uIoc_of_le hu] at hw
    have hw : w ∈ Icc 0 u := ⟨hw.1.le, hw.2⟩
    simp only [Pi.sub_apply, hr w hw, sub_sub_cancel]
  refine ⟨hi', ?_⟩
  have hex : (∫ r in (0:ℝ)..u, 2 * delta n (t-r) + k n (t-r) - gLine n t r) =
      ∫ w in (0:ℝ)..u, k n (t-w) - tail n t u w := by
    exact (intervalIntegral.integral_congr (fun r hr =>
      (hl r (by rwa [Set.uIcc_of_le hu] at hr)).symm)).trans
        (he.trans (intervalIntegral.integral_congr (fun w hw =>
          hr w (by rwa [Set.uIcc_of_le hu] at hw))))
  have hdk : Continuous (fun w => 2 * delta n (t-w) + k n (t-w)) := (continuous_const.mul hd).add hk
  have hd2 : Continuous (fun w => 2 * delta n (t-w)) := continuous_const.mul hd
  rw [intervalIntegral.integral_sub
      (hdk.intervalIntegrable _ _)
      ((gLine_cont n t).intervalIntegrable _ _),
      intervalIntegral.integral_add (hd2.intervalIntegrable _ _)
      (hk.intervalIntegrable _ _), intervalIntegral.integral_const_mul,
      intervalIntegral.integral_comp_sub_left, sub_zero,
      intervalIntegral.integral_sub (hk.intervalIntegrable _ _) hi'] at hex
  unfold gamma
  linarith


private theorem integral_cutDiff (a b : ℕ) {f : ℕ → ℝ → ℝ} {x y : ℝ}
    (hi : ∀ n : ℕ, IntervalIntegrable (f n) volume x y) :
    (∫ s in x..y, cutDiff a b f s) = (∫ s in x..y, f (a+b) s) -
      (∫ s in x..y, f a s) - ∫ s in x..y, f b s := by
  simp only [cutDiff]
  rw [intervalIntegral.integral_sub ((hi (a+b)).sub (hi a)) (hi b),
    intervalIntegral.integral_sub (hi (a+b)) (hi a)]

theorem formula (a b : ℕ) {t u : ℝ} (hu : 0 ≤ u) (hut : u ≤ t) :
    cutDiff a b (fun n => gamma n t) u =
      2 * (∫ s in (t-u)..t, cutDiff a b delta s) +
        ∫ w in (0:ℝ)..u, cutDiff a b (fun n => tail n t u) w := by
  rw [integral_cutDiff a b (fun n => (delta_cont n).intervalIntegrable _ _),
    integral_cutDiff a b (f := fun n => tail n t u)
      (fun n => (triangle_current n hu hut).1)]
  have hm (n : ℕ) := (triangle_current n hu hut).2
  simp only [cutDiff, hm]
  ring

end GammaCut


theorem G_total (n : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    G n t = 2 * ∫ s in (0:ℝ)..t, delta n s := by
  simpa [G, GammaCut.tail] using (GammaCut.triangle_current n ht le_rfl).2

theorem cut_c (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t u : ℝ} (hu : 0 ≤ u) (hut : u ≤ t) :
    2 * (∫ s in (t-u)..t, cutDiff a b delta s) ≤ cutDiff a b (fun n => gamma n t) u := by
  rw [GammaCut.formula a b hu hut]
  refine le_add_of_nonneg_right (intervalIntegral.integral_nonneg hu (fun w hw => ?_))
  have hi (n : ℕ) : Continuous (cD n (t-w)) :=
    (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).corr_path _
  have hm := intervalIntegral.integral_mono_on (μ := volume) (show u-w ≤ t-w by linarith)
    (((hi a).add (hi b)).intervalIntegrable _ _)
    ((hi (a+b)).intervalIntegrable _ _) (fun s hs =>
      cut_b a b ha hb ((sub_nonneg.mpr hw.2).trans hs.1) (sub_nonneg.mpr hs.2))
  simp only [Pi.add_apply] at hm
  rw [intervalIntegral.integral_add ((hi a).intervalIntegrable _ _)
    ((hi b).intervalIntegrable _ _)] at hm
  unfold cutDiff GammaCut.tail
  linarith

theorem cut_c_total (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    cutDiff a b G t = 2 * ∫ s in (0:ℝ)..t, cutDiff a b delta s := by
  clear ha hb
  have he := GammaCut.formula a b ht le_rfl
  simpa [cutDiff, G, GammaCut.tail] using he

#print axioms cut_c
#print axioms cut_c_total

end OneLoop

