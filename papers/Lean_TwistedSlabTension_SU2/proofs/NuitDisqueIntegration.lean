import NuitDisqueRadial

/-!
The transverse integral equals twice the polar action. Instead of
changing angular variables, average four isometric copies of each
point to compute the moments of the half angle exactly.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter MeasureTheory Set Real Profile
open scoped Topology ContDiff
set_option maxHeartbeats 850000

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
include hf

lemma integral_orbit (g h : ℝ) :
    (∫ z, mass f g h z) = ∫ z : ℂ, radialMean f g h ‖z‖ := by
  let m := mass f g h
  have hm : Integrable m := mass_int hf g h
  have ht : Integrable (fun z => m (transpose z)) := transpose_pres.integrable_comp_of_integrable hm
  have hn : Integrable (fun z => m (-z)) := (Measure.measurePreserving_neg volume).integrable_comp_of_integrable hm
  have hr : Integrable (fun z => m (-(transpose z))) := transpose_pres.integrable_comp_of_integrable hn
  have he : (∫ z : ℂ, m z + m (transpose z) + m (-z) + m (-(transpose z))) =
      ∫ z : ℂ, 4 * radialMean f g h ‖z‖ :=
    integral_congr_ae (Eventually.of_forall fun z => orbit hf g h z)
  rw [integral_add ((hm.fun_add ht).fun_add hn) hr,integral_add (hm.fun_add ht) hn,
    integral_add hm ht,integral_const_mul,
    transpose_pres.integral_comp' m,
    transpose_pres.integral_comp' (fun z => m (-z)),integral_neg_eq_self] at he
  change (∫ z, m z) = _
  linarith only [he]

omit hf in
lemma weighted_radial (g h : ℝ) {r : ℝ} (hr : 0 < r) :
    r * radialMean f g h r = radialCost g h f r := by
  unfold radialMean radialCost A B D
  field_simp
  ring

lemma integral_cost (g h : ℝ) :
    (∫ z, mass f g h z) = 2 * radialEnergy g h f := by
  rw [integral_orbit hf, integral_fun_norm_addHaar,
    show Module.finrank ℝ ℂ = 2 from Complex.finrank_real_complex]
  have hv : volume.real (Metric.ball (0:ℂ) 1) = π := by
    rw [measureReal_def,Complex.volume_ball]
    simp
  have he : (∫ r in Ioi (0:ℝ), r^(2-1:ℕ) • radialMean f g h r) =
      ∫ r in (0:ℝ)..Profile.radius, radialCost g h f r := by
    rw [intervalIntegral.integral_of_le (by norm_num [Profile.radius])]
    let W := Ioc (0:ℝ) Profile.radius
    have hs : Ioc (0:ℝ) Profile.radius ⊆ Ioi 0 := fun _ hz => hz.1
    rw [← Set.inter_eq_self_of_subset_right hs,← setIntegral_indicator measurableSet_Ioc]
    refine setIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
    have hp : 0 < r := hr
    by_cases hj : r ∈ W
    · rw [indicator_of_mem hj]
      simpa using weighted_radial (f := f) g h hp
    · have hq : Profile.radius ≤ r := le_of_not_gt (fun h => hj ⟨hp,h.le⟩)
      obtain ⟨ha,hb⟩ := null_exterior hf hq
      rw [indicator_of_notMem hj]
      simp [radialMean,A,B,D,ha,hb]
  rw [hv,he]
  unfold radialEnergy radialCost
  simp [mul_assoc]

lemma integral_exact :
    (∫ z, mass f Axis.G₀ Axis.H₁ z) = 2 * Axis.polarEnergy f := by
  rw [integral_cost hf,Axis.polarEnergy_eq]

#print axioms integral_exact
end Disk.Quat
