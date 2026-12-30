import NuitDisqueEnergie

/-!
A smooth radial competitor with plateaus on both half-lines. The energy
formula uses the original coefficients G and H of the connection.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Profile
open Set Filter
open scoped Topology ContDiff
set_option maxHeartbeats 950000

def radialEnergy (G H : ℝ) (f : ℝ → ℝ) : ℝ :=
  Real.pi * (∫ r in (0:ℝ)..radius,
    (1 / (4*r) + G*r/2) * (deriv f r)^2 +
    (G/(2*r) + 3*r*H/2) * (f r)^2 * (1-f r)^2)

def full (r : ℝ) := if r < 0 then 0 else profile r

lemma agrees {r : ℝ} (hr : 0 ≤ r) : full =ᶠ[𝓝 r] profile := by
  filter_upwards [lt_mem_nhds (show -(0.000001:ℝ) < r by linarith)] with u hu
  by_cases h : u < 0
  · have hh : |u| ≤ 0.000001 := abs_le.mpr ⟨le_of_lt hu,by linarith⟩
    simp [full,h,plateaus.1 _ hh]
  · simp [full,h]

lemma full_smooth : ContDiff ℝ ∞ full := by
  rw [contDiff_iff_contDiffAt]
  intro r
  rcases lt_or_ge r 0 with hr | hr
  · apply (contDiffAt_const (c := (0:ℝ))).congr_of_eventuallyEq
    filter_upwards [gt_mem_nhds hr] with u hu
    exact if_pos hu
  · exact smooth.contDiffAt.congr_of_eventuallyEq (agrees hr)

theorem profile_exists :
    ∃ (f : ℝ → ℝ) (η : ℝ), 0 < η ∧ 4 * η < radius ∧
      ContDiff ℝ ∞ f ∧ (∀ r ≤ η, f r = 0) ∧ (∀ r ≥ radius - η, f r = 1) ∧
      radialEnergy 13.4 (Real.pi^4) f < 45.6 := by
  refine ⟨full,0.000001,by norm_num,by norm_num [radius],full_smooth,?_,?_,?_⟩
  · intro r hr
    rcases lt_or_ge r 0 with hl | hl
    · exact if_pos hl
    · rw [(agrees hl).eq_of_nhds]
      exact plateaus.1 _ (by rwa [abs_of_nonneg hl])
  · intro r hr
    have hl : 0 ≤ r := by unfold radius at hr; linarith
    rw [(agrees hl).eq_of_nhds]
    exact plateaus.2 _ hr
  · apply lt_of_eq_of_lt _ energy
    unfold radialEnergy
    congr 1
    refine intervalIntegral.integral_congr fun r hr => ?_
    have hl : 0 ≤ r := by
      rw [uIcc_of_le (by norm_num [radius] : (0:ℝ) ≤ radius)] at hr
      exact hr.1
    rw [(agrees hl).deriv_eq, (agrees hl).eq_of_nhds]
    rfl

#print axioms profile_exists
end Disk.Profile
