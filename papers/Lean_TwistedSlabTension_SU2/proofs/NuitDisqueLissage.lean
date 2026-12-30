import Mathlib

/-!
A smooth almost-identity map of [0,1] with genuine plateaus at both
endpoints. A primitive of a compactly supported mask controls the
derivative by its mass. This avoids any estimate on cutoff derivatives.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Profile
open MeasureTheory Filter Set
open scoped ContDiff
set_option maxHeartbeats 3200000

def mask (s : ℝ) :=
  Real.smoothTransition (20000*s-1) * Real.smoothTransition (20000*(1-s)-1)

lemma smooth_mask : ContDiff ℝ ∞ mask := by
  unfold mask
  exact (Real.smoothTransition.contDiff.comp (by fun_prop)).mul
    (Real.smoothTransition.contDiff.comp (by fun_prop))

lemma mask_bounds (s : ℝ) : mask s ∈ Icc (0:ℝ) 1 :=
  ⟨mul_nonneg (Real.smoothTransition.nonneg _) (Real.smoothTransition.nonneg _),
    mul_le_one₀ (Real.smoothTransition.le_one _) (Real.smoothTransition.nonneg _)
      (Real.smoothTransition.le_one _)⟩

lemma core {s : ℝ} (h : s ∈ Icc (0.0001:ℝ) 0.9999) : mask s = 1 := by
  unfold mask
  rw [Real.smoothTransition.one_of_one_le (by linarith [h.1] : 1 ≤ 20000*s-1),
    Real.smoothTransition.one_of_one_le (by linarith [h.2] : 1 ≤ 20000*(1-s)-1), mul_one]

lemma left_end {s : ℝ} (h : s ≤ 0.00005) : mask s = 0 := by
  unfold mask
  rw [Real.smoothTransition.zero_of_nonpos (by linarith : 20000*s-1 ≤ 0), zero_mul]

lemma right_end {s : ℝ} (h : 0.99995 ≤ s) : mask s = 0 := by
  unfold mask
  rw [Real.smoothTransition.zero_of_nonpos (by linarith : 20000*(1-s)-1 ≤ 0), mul_zero]

def raw (s : ℝ) := ∫ u in (0:ℝ)..s, mask u

lemma raw_deriv (s : ℝ) : HasDerivAt raw (mask s) s :=
  intervalIntegral.integral_hasDerivAt_right (smooth_mask.continuous.intervalIntegrable _ _)
    smooth_mask.continuous.stronglyMeasurable.stronglyMeasurableAtFilter
    smooth_mask.continuous.continuousAt

lemma smooth_raw : ContDiff ℝ ∞ raw := by
  apply contDiff_infty.mpr
  intro n
  cases n with
  | zero =>
    exact contDiff_zero.mpr (continuous_iff_continuousAt.mpr fun s => (raw_deriv s).continuousAt)
  | succ n =>
    push_cast
    apply contDiff_succ_iff_deriv.mpr
    refine ⟨fun s => (raw_deriv s).differentiableAt,fun h => by simp at h,?_⟩
    rw [funext fun s => (raw_deriv s).deriv]
    exact contDiff_infty.mp smooth_mask n

lemma raw_sub (s t : ℝ) : raw t - raw s = ∫ u in s..t, mask u := by
  have hc := smooth_mask.continuous
  exact sub_eq_of_eq_add' (intervalIntegral.integral_add_adjacent_intervals
    (hc.intervalIntegrable 0 s) (hc.intervalIntegrable s t)).symm

lemma raw_bounds {s t : ℝ} (h : s ≤ t) : raw t - raw s ∈ Icc (0:ℝ) (t-s) := by
  rw [raw_sub]
  constructor
  · exact intervalIntegral.integral_nonneg h (fun u _ => (mask_bounds u).1)
  · calc
      _ ≤ ∫ _u in s..t, (1:ℝ) :=
        intervalIntegral.integral_mono_on h (smooth_mask.continuous.intervalIntegrable _ _)
          intervalIntegrable_const (fun u _ => (mask_bounds u).2)
      _ = _ := by simp

lemma mass : 0.9998 ≤ raw 1 := by
  have hc : raw 0.9999 - raw 0.0001 = 0.9998 := by
    rw [raw_sub]
    calc
      _ = ∫ _u in (0.0001:ℝ)..0.9999, (1:ℝ) :=
        intervalIntegral.integral_congr (fun _ hu => core (by
          rw [uIcc_of_le (by norm_num)] at hu; exact hu))
      _ = _ := by norm_num
  have h0 : raw 0 = 0 := by simp [raw]
  linarith only [hc,h0,(raw_bounds (by norm_num : (0:ℝ) ≤ 0.0001)).1,
    (raw_bounds (by norm_num : (0.9999:ℝ) ≤ 1)).1]

lemma positive : 0 < raw 1 := lt_of_lt_of_le (by norm_num) mass

def compress (s : ℝ) := raw s / raw 1
def slope (s : ℝ) := mask s / raw 1
lemma smooth_compress : ContDiff ℝ ∞ compress := smooth_raw.div_const _
lemma derivative (s : ℝ) : HasDerivAt compress (slope s) s := (raw_deriv s).div_const _

lemma slope_bounds (s : ℝ) : slope s ∈ Icc (0:ℝ) 1.0003 :=
  ⟨div_nonneg (mask_bounds s).1 positive.le,
    (div_le_iff₀ positive).mpr (by linarith only [(mask_bounds s).2,mass])⟩

lemma compress_left {s : ℝ} (h : s ≤ 0.00005) : compress s = 0 := by
  have he : raw s = ∫ _u in (0:ℝ)..s, (0:ℝ) := by
    apply intervalIntegral.integral_congr
    intro u hu
    exact left_end (hu.2.trans (max_le (by norm_num) h))
  simp [compress,he]

lemma compress_right {s : ℝ} (h : 0.99995 ≤ s) : compress s = 1 := by
  have he : raw s - raw 1 = ∫ _u in (1:ℝ)..s, (0:ℝ) := by
    rw [raw_sub]
    apply intervalIntegral.integral_congr
    intro u hu
    exact right_end ((le_min (by norm_num) h).trans hu.1)
  simp only [intervalIntegral.integral_zero, sub_eq_zero] at he
  rw [compress,he,div_self positive.ne']

lemma compression {s : ℝ} (hs : s ∈ Icc (0:ℝ) 1) :
    compress s ∈ Icc (0:ℝ) 1 ∧ compress s ≤ 1.0003*s ∧
      1-compress s ≤ 1.0003*(1-s) ∧ s-0.0003 ≤ compress s := by
  have h0 : raw 0 = 0 := by simp [raw]
  have h1 := raw_bounds hs.1
  have h2 := raw_bounds hs.2
  have hd : 1 ≤ 1.0003*raw 1 := by linarith only [mass]
  have ha : raw s ≤ 1.0003*s*raw 1 := by nlinarith [h1.2, mul_le_mul_of_nonneg_right hd hs.1]
  have hb : 1 - compress s ≤ 1.0003*(1-s) := by
    rw [compress, sub_le_comm, le_div_iff₀ positive]
    nlinarith [h2.2, mul_le_mul_of_nonneg_right hd (sub_nonneg.mpr hs.2)]
  exact ⟨⟨div_nonneg (by linarith [h1.1]) positive.le, (div_le_one positive).mpr
    (by linarith [h2.1])⟩,(div_le_iff₀ positive).mpr ha,hb,by linarith [hs.1]⟩

#print axioms compression
end Disk.Profile
