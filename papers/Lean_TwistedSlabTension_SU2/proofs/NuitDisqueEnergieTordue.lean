import NuitDisqueTorsion
import NuitDisqueProfilLisse

/-!
The actual short-coordinate moments satisfy the radial energy budget.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Profile
open Set Filter Axis
open scoped Topology ContDiff
set_option maxHeartbeats 950000

def radialCost (G H : ℝ) (f : ℝ → ℝ) (r : ℝ) :=
  (1 / (4*r) + G*r/2) * (deriv f r)^2 +
    (G/(2*r) + 3*r*H/2) * (f r)^2 * (1-f r)^2

lemma radial_continuous (G H : ℝ) {η : ℝ} (hη : 0 < η) {f : ℝ → ℝ}
    (hf : ContDiff ℝ ∞ f) (hz : ∀ r ≤ η, f r = 0) : Continuous (radialCost G H f) := by
  rw [continuous_iff_continuousAt]
  intro r
  by_cases hr : r = 0
  · subst r
    have he : radialCost G H f =ᶠ[𝓝 (0:ℝ)] fun _ => 0 := by
      filter_upwards [gt_mem_nhds hη] with r hr
      have hd : f =ᶠ[𝓝 r] fun _ => 0 := by
        filter_upwards [gt_mem_nhds hr] with t ht
        exact hz t ht.le
      simp [radialCost,hd.deriv_eq,hd.eq_of_nhds]
    exact continuousAt_const.congr_of_eventuallyEq he
  · have hc := hf.continuous
    have hd := hf.continuous_deriv (by simp)
    unfold radialCost
    fun_prop (disch := positivity)

lemma comparison_axes {η : ℝ} (hη : 0 < η) {f : ℝ → ℝ}
    (hf : ContDiff ℝ ∞ f) (hz : ∀ r ≤ η, f r = 0) :
    radialEnergy G₀ H₁ f ≤ radialEnergy 13.4 (Real.pi^4) f := by
  apply mul_le_mul_of_nonneg_left _ Real.pi_pos.le
  refine intervalIntegral.integral_mono_on (by norm_num [radius])
    ((radial_continuous G₀ H₁ hη hf hz).intervalIntegrable _ _)
    ((radial_continuous 13.4 (Real.pi^4) hη hf hz).intervalIntegrable _ _) ?_
  intro r hr
  have hr' := hr.1
  have hg := g_le.le
  have hh := h_le
  gcongr

theorem twisted_profile :
    ∃ (f : ℝ → ℝ) (η : ℝ), 0 < η ∧ 4 * η < radius ∧
      ContDiff ℝ ∞ f ∧ (∀ r ≤ η, f r = 0) ∧ (∀ r ≥ radius - η, f r = 1) ∧
      radialEnergy G₀ H₁ f < 45.6 := by
  obtain ⟨f,η,h,h',hf,hz,ho,he⟩ := profile_exists
  exact ⟨f,η,h,h',hf,hz,ho,(comparison_axes h hf hz).trans_lt he⟩

#print axioms twisted_profile
end Disk.Profile
