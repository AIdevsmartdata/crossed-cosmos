import NuitDisqueCartesien
import NuitDisqueStabilite

/-!
The energy density on the transverse plane after averaging in both
short directions. It is zero on a neighbourhood of the origin and
outside the disk.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter MeasureTheory Set Real Profile
open scoped Topology ContDiff
set_option maxHeartbeats 850000

def k (z : ℂ) := (1-z.re/‖z‖)/2
def mass (f : ℝ → ℝ) (g h : ℝ) (z : ℂ) :=
  Cartesian ‖z‖ (f ‖z‖) (deriv f ‖z‖) (k z) g h

def radialMean (f : ℝ → ℝ) (g h r : ℝ) :=
  A r (deriv f r) + B r (f r) (deriv f r) * g / 2 + D (f r) * (3*h/8)

def transpose := Complex.measurableEquivRealProd.trans
  (MeasurableEquiv.prodComm.trans Complex.measurableEquivRealProd.symm)

lemma transpose_norm (z : ℂ) : ‖transpose z‖ = ‖z‖ := by
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [← Complex.normSq_eq_norm_sq,← Complex.normSq_eq_norm_sq]
  change z.im*z.im + z.re*z.re = z.re*z.re + z.im*z.im
  ring

lemma transpose_pres : MeasurePreserving transpose volume volume :=
  Complex.volume_preserving_equiv_real_prod.symm.comp
    (Measure.measurePreserving_swap.comp Complex.volume_preserving_equiv_real_prod)

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
include hf

lemma null_centre :
    ∃ η : ℝ, 0 < η ∧ ∀ g h : ℝ, ∀ z : ℂ, ‖z‖ < η → mass f g h z = 0 := by
  obtain ⟨η,hη,_,_,hz,_,_⟩ := hf
  refine ⟨η,hη,fun g h z hz' => ?_⟩
  have he : f =ᶠ[𝓝 ‖z‖] fun _ => 0 := by
    filter_upwards [gt_mem_nhds hz'] with t ht
    exact hz t ht.le
  simp [mass,Cartesian,A,B,D,he.deriv_eq,he.eq_of_nhds]

lemma null_exterior {r : ℝ} (hr : Profile.radius ≤ r) : f r = 1 ∧ deriv f r = 0 := by
  obtain ⟨η,hη,_,_,_,hz,_⟩ := hf
  have he : f =ᶠ[𝓝 r] fun _ => 1 := by
    filter_upwards [lt_mem_nhds (show Profile.radius-η < r by linarith)] with u hu
    exact hz u hu.le
  exact ⟨he.eq_of_nhds,by simp [he.deriv_eq]⟩

lemma mass_out (g h : ℝ) {z : ℂ} (hz : Profile.radius ≤ ‖z‖) : mass f g h z = 0 := by
  obtain ⟨a,b⟩ := null_exterior hf hz
  simp [mass,Cartesian,A,B,D,a,b]

lemma mass_cont (g h : ℝ) : Continuous (mass f g h) := by
  rw [continuous_iff_continuousAt]
  intro z
  by_cases hz : z = 0
  · subst z
    obtain ⟨η,hη,he⟩ := null_centre hf
    apply (continuousAt_const (y := (0:ℝ))).congr_of_eventuallyEq
    filter_upwards [Metric.ball_mem_nhds (0:ℂ) hη] with w hw
    exact he g h w (by simpa [Metric.mem_ball] using hw)
  · obtain ⟨η,_,_,h,_,_,_⟩ := hf
    have hc := h.continuous
    have hd := h.continuous_deriv (by simp)
    have hp := norm_pos_iff.mpr hz
    unfold mass Cartesian A B D k
    fun_prop (disch := positivity)

lemma mass_int (g h : ℝ) : Integrable (mass f g h) := by
  apply (mass_cont hf g h).integrable_of_hasCompactSupport
  apply HasCompactSupport.of_support_subset_isCompact (isCompact_closedBall (0:ℂ) Profile.radius)
  intro z hz
  rw [Metric.mem_closedBall,dist_zero_right]
  exact le_of_not_gt fun h' => hz (mass_out hf g h h'.le)

lemma orbit (g h : ℝ) (z : ℂ) :
    mass f g h z + mass f g h (transpose z) + mass f g h (-z) +
      mass f g h (-(transpose z)) = 4 * radialMean f g h ‖z‖ := by
  by_cases hz : z = 0
  · subst z
    obtain ⟨η,hη,_,_,h₀,_,_⟩ := hf
    have he : f =ᶠ[𝓝 0] fun _ => 0 := by
      filter_upwards [gt_mem_nhds hη] with t ht
      exact h₀ t ht.le
    have hz' : transpose 0 = 0 := rfl
    simp [hz',mass,Cartesian,A,B,D,radialMean,he.eq_of_nhds,he.deriv_eq]
  have hs : (z.re/‖z‖)^2 + (z.im/‖z‖)^2 = 1 := by
    have he : z.re^2 + z.im^2 = ‖z‖^2 := by
      rw [← Complex.normSq_eq_norm_sq]; simp [Complex.normSq_apply,sq]
    rw [div_pow,div_pow,← add_div,he,div_self (pow_ne_zero _ (norm_ne_zero_iff.mpr hz))]
  unfold mass k radialMean
  have he : (transpose z).re = z.im := rfl
  simp only [norm_neg,Complex.neg_re,transpose_norm,he,neg_div,sub_neg_eq_add]
  exact rotation_four _ _ _ _ _ _ _ hs

#print axioms mass_int
#print axioms orbit
end Disk.Quat
