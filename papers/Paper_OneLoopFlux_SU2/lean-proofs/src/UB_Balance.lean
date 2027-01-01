import UB_Spin

/-!
Scalar comparison of the spin and orbital terms of the cut proof.
The decreasing weight has at least half its mass on the first half.
-/
noncomputable section
open scoped Interval
namespace OneLoop
namespace SpinCut

theorem scalar {t p q : ℝ} (ht : 0 ≤ t) (w d : ℝ → ℝ)
    (hw : Continuous w) (hd : Continuous d)
    (hw₀ : 0 ≤ w 0) (hp : 2 * p ≤ w 0)
    (hw₁ : ∀ s ∈ Set.Icc 0 t, w 0 ≤ w s)
    (hd₁ : ∀ s ∈ Set.Icc 0 t, 0 ≤ d s)
    (hq : q ≤ 2 * d t)
    (hd₂ : AntitoneOn d (Set.Icc 0 t)) :
    w 0 * (∫ s in (0:ℝ)..t, d s) +
        (p * (∫ s in (0:ℝ)..t, d s) + q * ((∫ s in t/2..t, w s) / 2)) ≤
        2 * (∫ s in (0:ℝ)..t, w s * d s) := by
  have hh : 0 ≤ t / 2 := by linarith
  have hl : t/2 ≤ t := by linarith
  have hp₁ : Continuous (fun x => w x * d x) := hw.mul hd
  have hmass : 0 ≤ ∫ s in (0:ℝ)..t, d s := intervalIntegral.integral_nonneg ht hd₁
  have hbase := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
    ((hd.intervalIntegrable 0 t).const_mul (w 0)) (hp₁.intervalIntegrable 0 t)
    (fun s hs => mul_le_mul_of_nonneg_right (hw₁ s hs) (hd₁ s hs))
  rw [intervalIntegral.integral_const_mul] at hbase
  have hleft := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) hh
    ((hd.intervalIntegrable 0 (t/2)).const_mul (w 0)) (hp₁.intervalIntegrable 0 (t/2))
    (fun s hs => mul_le_mul_of_nonneg_right (hw₁ s ⟨hs.1, hs.2.trans hl⟩)
       (hd₁ s ⟨hs.1, hs.2.trans hl⟩))
  rw [intervalIntegral.integral_const_mul] at hleft
  have hright : (∫ s in t/2..t, w s * (q / 2)) ≤ (∫ s in t/2..t, w s * d s) := by
    refine intervalIntegral.integral_mono_on hl ((hw.intervalIntegrable _ _).mul_const _)
      (hp₁.intervalIntegrable _ _) ?_
    intro x hx
    have hu : x ∈ Set.Icc 0 t := ⟨hh.trans hx.1, hx.2⟩
    exact mul_le_mul_of_nonneg_left ((show q / 2 ≤ d t by linarith).trans
      (hd₂ hu ⟨ht,le_rfl⟩ hu.2)) (hw₀.trans (hw₁ _ hu))
  rw [intervalIntegral.integral_mul_const] at hright
  have htime : Continuous (fun x => d (t-x)) := hd.comp (continuous_const.sub continuous_id)
  have he : (∫ s in (0:ℝ)..t/2, d (t-s)) ≤ (∫ s in (0:ℝ)..t/2, d s) := by
    refine intervalIntegral.integral_mono_on hh (htime.intervalIntegrable _ _)
      (hd.intervalIntegrable _ _) ?_
    intro x hx
    exact hd₂ ⟨hx.1, hx.2.trans hl⟩ ⟨sub_nonneg.mpr (hx.2.trans hl), sub_le_self _ hx.1⟩
      (by linarith [hx.2])
  rw [intervalIntegral.integral_comp_sub_left d t, sub_zero, show t - t/2 = t/2 by ring] at he
  have hsum := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hd.intervalIntegrable 0 (t/2)) (hd.intervalIntegrable (t/2) t)
  have hpair := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hp₁.intervalIntegrable 0 (t/2)) (hp₁.intervalIntegrable (t/2) t)
  have hm := mul_le_mul_of_nonneg_left
    (show (∫ s in (0:ℝ)..t, d s) ≤ 2 * (∫ s in (0:ℝ)..t/2, d s) by linarith) hw₀
  linarith only [hm, hpair, hbase, hleft, hright, mul_le_mul_of_nonneg_right hp hmass]

theorem int_lower (b c : ℕ) (hb : 1 ≤ b) (hc : 1 ≤ c) {t : ℝ} (ht : 0 ≤ t) :
    (1 - Real.exp (-2*t))/2 ≤ ∫ s in (0:ℝ)..t, cutDiff b c delta s := by
  have he : Continuous (fun x : ℝ => Real.exp (-2*x)) :=
    (continuous_const.mul continuous_id).rexp
  have h := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
    (he.intervalIntegrable 0 t) ((diff_cont b c).intervalIntegrable 0 t)
    (fun s hs => LossCut.delta_lower b c hb hc hs.1)
  have hD (x : ℝ) : HasDerivAt (fun z : ℝ => Real.exp (-2*z) / (-2)) (Real.exp (-2*x)) x :=
    (((hasDerivAt_id x).const_mul (-2)).exp.div_const (-2)).congr_deriv (by simp)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hD x)
    (he.intervalIntegrable _ _), mul_zero, Real.exp_zero] at h
  linarith

theorem balance (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 < t)
    (tails : ∀ u ∈ Set.Icc 0 t,
      2 * (∫ s in (t-u)..t, cutDiff b c delta s) ≤ cutDiff b c (fun n => gamma n t) u)
    (horb : cutDiff b c (fun n => orbital a n) t ≤
      k a t * (∫ s in (0:ℝ)..t, cutDiff b c delta s) +
      cutDiff b c k t * ((∫ s in t/2..t, gLine a t s) / 2)) :
    gLine a t 0 * ((1 - Real.exp (-2*t))/2) ≤
      cutDiff b c (fun n => qS a n) t - cutDiff b c (fun n => orbital a n) t := by
  have hw := segmentData a ha t ht
  have hn : 0 ≤ gLine a t 0 := g_nn _ le_rfl (sub_nonneg.mpr ht.le)
  have hd : AntitoneOn (cutDiff b c delta) (Set.Icc 0 t) :=
    fun _ hx _ hy hxy => (cut_a b c hb hc).1.antitoneOn hx.1 hy.1 hxy
  have h := scalar ht.le (gLine a t) (cutDiff b c delta) hw.continuous_g (diff_cont b c)
    hn (hw.oneB ht.le).2.2.1 (hw.oneB ht.le).2.2.2
    (fun s hs => (Real.exp_pos _).le.trans (LossCut.delta_lower b c hb hc hs.1))
    ((cut_a b c hb hc).2 t ht.le).2.2.2.2 hd
  have he := mul_le_mul_of_nonneg_left (int_lower b c hb hc ht.le) hn
  linarith only [he, h, spin a b c ha hb hc ht tails, horb]

end SpinCut
#print axioms SpinCut.balance
end OneLoop
