import UB_LossCut

/-!
Orbital bounds for a side cut. The hypotheses here are just the two
displacement inequalities in Lemma cut (d).
-/
noncomputable section
open scoped Matrix Interval
namespace OneLoop
namespace OrbitalCut

private theorem cont_diff {b c : ℕ} {M : ℕ → ℝ → ℝ} (h : ∀ n, Continuous (M n)) :
    Continuous (cutDiff b c M) := ((h (b+c)).sub (h b)).sub (h c)

private theorem integral_diff (b c : ℕ) {t : ℝ} (M : ℕ → ℝ → ℝ)
    (h : ∀ n, Continuous (M n)) :
    (∫ u in (0:ℝ)..t, M (b+c) u) - (∫ u in (0:ℝ)..t, M b u) -
    (∫ u in (0:ℝ)..t, M c u) = ∫ u in (0:ℝ)..t, cutDiff b c M u := by
  have hab : Continuous (fun u => M (b+c) u - M b u) := (h (b+c)).sub (h b)
  unfold cutDiff
  rw [intervalIntegral.integral_sub (hab.intervalIntegrable _ _)
    ((h c).intervalIntegrable _ _), intervalIntegral.integral_sub
    ((h (b+c)).intervalIntegrable _ _) ((h b).intervalIntegrable _ _)]

private theorem corr_cont (n : ℕ) (t : ℝ) : Continuous (cD n t) :=
  (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).corr_path t

private theorem d_cont (n : ℕ) (t : ℝ) : Continuous (mD n t) :=
  (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).motion_path t

private theorem n_cont (n : ℕ) (t : ℝ) : Continuous (mN n t) :=
  (show CEntries (UN (n-1)) from heat_cont (step_N_nn _)).motion_path t

theorem transverse_cut (a b c : ℕ) (ha : 1 ≤ a) {t : ℝ} (ht : 0 ≤ t)
    (h : ∀ u ∈ Set.Icc 0 t, 0 ≤ cutDiff b c (fun n => mD n t) u) :
    0 ≤ cutDiff b c (fun n => transverse a n) t := by
  let M := fun (n : ℕ) (u : ℝ) => cD a t u * mD n t u
  have hM (n : ℕ) : Continuous (M n) := (corr_cont a t).mul (d_cont n t)
  change 0 ≤ (∫ u in (0:ℝ)..t, M (b+c) u) - (∫ u in (0:ℝ)..t, M b u) -
    (∫ u in (0:ℝ)..t, M c u)
  rw [integral_diff b c M hM]
  refine intervalIntegral.integral_nonneg ht (fun u hu => ?_)
  have hp := mul_nonneg (show 0 ≤ cD a t u from c_nn a ha hu.1 (sub_nonneg.mpr hu.2))
    (h u hu)
  simp only [cutDiff, M, mul_sub] at hp ⊢
  exact hp

theorem mixed_cut (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 < t)
    (h : ∀ u ∈ Set.Icc 0 t, cutDiff b c (fun n => mN n t) u ≤
      ∫ s in (0:ℝ)..t, cutDiff b c delta s) :
    cutDiff b c (fun n => orbital a n) t ≤
      k a t * (∫ s in (0:ℝ)..t, cutDiff b c delta s) +
      cutDiff b c k t * ((∫ s in t/2..t, gLine a t s) / 2) := by
  let M := fun (n : ℕ) (u : ℝ) => cD a t u * mN n t u + cD n t u * mN a t u
  let C := fun n => cD n t
  let L := ∫ s in (0:ℝ)..t, cutDiff b c delta s
  let R := (∫ s in t/2..t, gLine a t s) / 2
  have hM (n : ℕ) : Continuous (M n) :=
    ((corr_cont a t).mul (n_cont n t)).add ((corr_cont n t).mul (n_cont a t))
  have hC (n : ℕ) : Continuous (C n) := corr_cont n t
  have h₁ : Continuous (fun u => cD a t u * L) := (corr_cont a t).mul continuous_const
  have h₂ : Continuous (fun u => cutDiff b c C u * R) :=
    (cont_diff hC).mul continuous_const
  have hi : (∫ u in (0:ℝ)..t, cutDiff b c C u) = cutDiff b c k t := by
    rw [← integral_diff b c C hC]
    unfold C cutDiff
    rw [LossCut.k_mass _ ht.le, LossCut.k_mass _ ht.le, LossCut.k_mass _ ht.le]
  change (∫ u in (0:ℝ)..t, M (b+c) u) - (∫ u in (0:ℝ)..t, M b u) -
    (∫ u in (0:ℝ)..t, M c u) ≤ k a t * L + cutDiff b c k t * R
  rw [integral_diff b c M hM]
  calc
    _ ≤ (∫ u in (0:ℝ)..t, cD a t u * L + cutDiff b c C u * R) := by
      refine intervalIntegral.integral_mono_on ht.le
        ((cont_diff hM).intervalIntegrable _ _)
        ((h₁.add h₂).intervalIntegrable _ _) (fun u hu => ?_)
      have hv : 0 ≤ t-u := sub_nonneg.mpr hu.2
      have hca : 0 ≤ cD a t u := c_nn a ha hu.1 hv
      have hd : 0 ≤ cutDiff b c C u := by
        have hcb : C b u + C c u ≤ C (b+c) u := cut_b b c hb hc hu.1 hv
        unfold cutDiff
        linarith
      have hb₁ := mul_le_mul_of_nonneg_left
        (show cutDiff b c (fun n => mN n t) u ≤ L from h u hu) hca
      have hb₂ := mul_le_mul_of_nonneg_left
        (show mN a t u ≤ R from ((segmentData a ha t ht).two_bound ha ht.le).2.1 u hu) hd
      simp only [cutDiff, M, C] at hb₁ hb₂ ⊢
      linarith only [hb₁, hb₂]
    _ = _ := by
      rw [intervalIntegral.integral_add (h₁.intervalIntegrable _ _)
        (h₂.intervalIntegrable _ _), intervalIntegral.integral_mul_const,
        intervalIntegral.integral_mul_const, hi, LossCut.k_mass _ ht.le]

end OrbitalCut

theorem cut_orbital (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 < t)
    (h : ∀ u ∈ Set.Icc 0 t, 0 ≤ cutDiff b c (fun n => mD n t) u ∧
      cutDiff b c (fun n => mN n t) u ≤ ∫ s in (0:ℝ)..t, cutDiff b c delta s) :
    0 ≤ cutDiff b c (fun n => transverse a n) t ∧
    cutDiff b c (fun n => orbital a n) t ≤
      k a t * (∫ s in (0:ℝ)..t, cutDiff b c delta s) +
      cutDiff b c k t * ((∫ s in t/2..t, gLine a t s) / 2) :=
  ⟨OrbitalCut.transverse_cut a b c ha ht.le (fun u hu => (h u hu).1),
    OrbitalCut.mixed_cut a b c ha hb hc ht (fun u hu => (h u hu).2)⟩

#print axioms cut_orbital
end OneLoop
