import UB_LossCut
import UB_GammaCut

/-!
Lemma cut (d). On the first half interval the derivative of the
Dirichlet displacement difference is between zero and the total
current difference. Reflection then bounds it on the whole interval.
-/

noncomputable section
open scoped Interval
open Set MeasureTheory

namespace OneLoop
namespace MotionCut

private theorem inc {f g : ℝ → ℝ} {a b : ℝ}
    (hd : ∀ x ∈ Icc a b, HasDerivAt f (g x) x)
    (hp : ∀ x ∈ Icc a b, 0 ≤ g x) :
    MonotoneOn f (Icc a b) := by
  refine monotoneOn_of_hasDerivWithinAt_nonneg (f' := g) (convex_Icc a b) ?_ ?_ ?_
  · exact fun x hx => (hd x hx).continuousAt.continuousWithinAt
  · exact fun x hx => (hd x (interior_subset hx)).hasDerivWithinAt
  · exact fun x hx => hp x (interior_subset hx)

private theorem half {m c : ℝ → ℝ} {t v : ℝ}
    (ht : 0 ≤ t) (hm : Motion m c t)
    (hc : Continuous c) (hp : ∀ x ∈ Icc 0 t, 0 ≤ c x)
    (hi : (∫ x in (0:ℝ)..t/2, c x) = v/2)
    (hv : 0 ≤ v) {u : ℝ} (hu : u ∈ Icc 0 (t / 2)) :
    0 ≤ m u ∧ m u ≤ t / 2 * v := by
  let d := fun x => 2 * ∫ s in x..t/2, c s
  have hd (x : ℝ) (hx : x ∈ Icc 0 (t / 2)) : HasDerivAt m (d x) x :=
    hm.2.2 x ⟨hx.1, by linarith [hx.2]⟩
  have h₀ (x : ℝ) (hx : x ∈ Icc 0 (t / 2)) : 0 ≤ d x := by
    refine mul_nonneg (by norm_num) (intervalIntegral.integral_nonneg hx.2 ?_)
    exact fun s hs => hp s ⟨hx.1.trans hs.1, by linarith [hs.2]⟩
  have h₁ (x : ℝ) (hx : x ∈ Icc 0 (t / 2)) : 0 ≤ v - d x := by
    have hz : 0 ≤ ∫ s in (0:ℝ)..x, c s := intervalIntegral.integral_nonneg hx.1
      (fun s hs => hp s ⟨hs.1, by linarith [hs.2, hx.2]⟩)
    have ha := intervalIntegral.integral_add_adjacent_intervals (μ := volume)
      (hc.intervalIntegrable 0 x) (hc.intervalIntegrable x (t/2))
    unfold d
    linarith
  have h₂ : MonotoneOn (fun x => x * v - m x) (Icc 0 (t / 2)) := by
    refine inc (g := fun x => v - d x) ?_ h₁
    intro x hx
    simpa only [one_mul] using! (((hasDerivAt_id' x).mul_const v).sub (hd x hx))
  have hz : (0:ℝ) ∈ Icc 0 (t / 2) := ⟨le_rfl, by linarith⟩
  have hm₀ := inc hd h₀ hz hu hu.1
  have hm₁ := h₂ hz hu hu.1
  dsimp only at hm₁
  rw [hm.1] at hm₀ hm₁
  exact ⟨hm₀, le_trans (by linarith : m u ≤ u * v)
    (mul_le_mul_of_nonneg_right hu.2 hv)⟩

theorem dirichlet (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t)
    {u : ℝ} (hu : u ∈ Icc 0 t) :
    0 ≤ cutDiff a b (fun n => mD n t) u ∧
    cutDiff a b (fun n => mD n t) u ≤ t / 2 * cutDiff a b k t := by
  let m := cutDiff a b (fun n => mD n t)
  let c := cutDiff a b (fun n => cD n t)
  have h₁ := segmentData (a+b) (by omega) t ht
  have h₂ := segmentData a ha t ht
  have h₃ := segmentData b hb t ht
  have hD := h₁.continuous_D
  have haD := h₂.continuous_D
  have hbD := h₃.continuous_D
  have hda : Continuous (fun s => cD (a+b) t s - cD a t s) := hD.sub haD
  have hc : Continuous c := ((hD.sub haD).sub hbD)
  have hp (s : ℝ) (hs : s ∈ Icc 0 t) : 0 ≤ c s := by
    have h : cD a t s + cD b t s ≤ cD (a+b) t s :=
      cut_b a b ha hb hs.1 (sub_nonneg.mpr hs.2)
    unfold c cutDiff
    linarith
  have hi : (∫ x in (0:ℝ)..t/2, c x) = cutDiff a b k t / 2 := by
    unfold c cutDiff
    rw [intervalIntegral.integral_sub (hda.intervalIntegrable _ _)
      (hbD.intervalIntegrable _ _),
      intervalIntegral.integral_sub (hD.intervalIntegrable _ _) (haD.intervalIntegrable _ _),
      half_mass _ _ hD h₁.mass, half_mass _ _ haD h₂.mass, half_mass _ _ hbD h₃.mass]
    ring
  have hm : Motion m c t := by
    constructor
    · simp only [m, cutDiff, h₁.motion_D.1, h₂.motion_D.1, h₃.motion_D.1, sub_self]
    constructor
    · intro x hx
      simp only [m, cutDiff, h₁.motion_D.2.1 x hx, h₂.motion_D.2.1 x hx, h₃.motion_D.2.1 x hx]
    · intro x hx
      have hd := ((h₁.motion_D.2.2 x hx).sub (h₂.motion_D.2.2 x hx)).sub
        (h₃.motion_D.2.2 x hx)
      unfold c cutDiff
      rw [intervalIntegral.integral_sub (hda.intervalIntegrable _ _)
        (hbD.intervalIntegrable _ _),
        intervalIntegral.integral_sub (hD.intervalIntegrable _ _) (haD.intervalIntegrable _ _),
        mul_sub, mul_sub]
      exact hd
  have hhalf {x : ℝ} (hx : x ∈ Icc 0 (t / 2)) := half ht.le hm hc hp hi (LossCut.k_cut a b ha hb ht.le) hx
  change 0 ≤ m u ∧ m u ≤ _
  rcases le_total u (t / 2) with h | h
  · exact hhalf ⟨hu.1, h⟩
  · rw [← hm.2.1 u hu]
    exact hhalf ⟨sub_nonneg.mpr hu.2, by linarith⟩

theorem gamma_lower (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t u : ℝ}
    (hu : u ∈ Icc 0 t) :
    u * cutDiff a b k t ≤ cutDiff a b (fun n => gamma n t) u := by
  have ht := hu.1.trans hu.2
  have hd : Continuous (cutDiff a b delta) :=
    (((GammaCut.delta_cont (a+b)).sub (GammaCut.delta_cont a)).sub (GammaCut.delta_cont b))
  have hk := ((cut_a a b ha hb).2 t ht).2.2.2.2
  have htu := sub_le_self t hu.1
  have hi := intervalIntegral.integral_mono_on (μ := volume) htu
    (show IntervalIntegrable (fun _ => cutDiff a b delta t) volume (t-u) t from
      intervalIntegrable_const)
    (hd.intervalIntegrable (t-u) t) (fun s hs =>
      (LossCut.strict_drop a b ha hb).antitoneOn
        (show 0 ≤ s from (sub_nonneg.mpr hu.2).trans hs.1) ht hs.2)
  rw [intervalIntegral.integral_const, sub_sub_cancel, smul_eq_mul] at hi
  linarith only [mul_le_mul_of_nonneg_left hk hu.1, hi, cut_c a b ha hb hu.1 hu.2]

end MotionCut

theorem cut_d (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 ≤ t) :
    ∀ u ∈ Set.Icc (0:ℝ) t, 0 ≤ cutDiff a b (fun n => mD n t) u ∧
      cutDiff a b (fun n => mN n t) u ≤ ∫ s in (0:ℝ)..t, cutDiff a b delta s := by
  intro u hu
  rcases ht.eq_or_lt with he | hp
  · subst t
    have hu₀ := le_antisymm hu.2 hu.1
    subst u
    simp [cutDiff, mD, mN, UD, UN, heat_zero, displacement_one_left]
  have h := MotionCut.dirichlet a b ha hb hp hu
  refine ⟨h.1, ?_⟩
  have hi (n : ℕ) (hn : 1 ≤ n) := ((segmentData n hn t hp).two_bound hn ht).1 u hu
  have h₁ := MotionCut.gamma_lower a b ha hb hu
  have h₂ := MotionCut.gamma_lower a b ha hb
    (show t-u ∈ Icc 0 t from ⟨sub_nonneg.mpr hu.2, sub_le_self _ hu.1⟩)
  have hg := cut_c_total a b ha hb ht
  have hm := h.2
  simp only [cutDiff] at h₁ h₂ hg hm ⊢
  rw [hi (a+b) (by omega), hi a ha, hi b hb]
  linarith only [h₁, h₂, hg, hm]

#print axioms cut_d

end OneLoop
