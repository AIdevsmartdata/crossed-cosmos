import YM.Copies.Uniforme

/-!
# NEW FILE. The bare coupling along a history follows asymptotic freedom
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology

variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- The bare coupling per copy, at the finest of `J` levels, divided by the logarithm of the number of fine cells per
coarse cell, tends to `11/(3π²)`. -/
theorem coupling_law {H : History (groupe Ω)} (h : H.Selected) (p : ℕ) :
    Tendsto (fun J => H.β J p J / Fintype.card Ω / Real.log (H.S.denominator J).val) atTop (𝓝 (11 / (3 * Real.pi^2))) := by
  have hk : (0:ℝ) < Fintype.card Ω := by exact_mod_cast Fintype.card_pos_iff.mpr ⟨(0:Ω)⟩
  have hscale := H.S.divergent
  let x := H.levels.clock.bar
  have h1 : Tendsto (fun J => H.β J p J / H.S.scale J) atTop (𝓝 (groupe Ω).slopeConstant) := by
    rw [Metric.tendsto_nhds]
    intro ε hε
    have h2 : ∀ᶠ J in atTop, |x| / H.S.scale J < ε/2 := by
      have := (tendsto_const_nhds (x := |x|)).div_atTop hscale
      exact this.eventually (gt_mem_nhds (by positivity))
    filter_upwards [h.running (ε/3) (by positivity), h2, hscale.eventually (eventually_gt_atTop 0)] with J h3 h4 h5
    have h6 := h3 J p le_rfl
    change |H.β J p J - (x + (groupe Ω).slopeConstant * H.S.scale J)| ≤ ε/3 * H.S.scale J at h6
    rw [Real.dist_eq]
    have h8 : H.β J p J / H.S.scale J - (groupe Ω).slopeConstant =
        (H.β J p J - (x + (groupe Ω).slopeConstant * H.S.scale J)) / H.S.scale J + x / H.S.scale J := by
      field_simp; ring
    rw [h8]
    calc _ ≤ |(H.β J p J - (x + (groupe Ω).slopeConstant * H.S.scale J)) / H.S.scale J| + |x / H.S.scale J| := abs_add_le _ _
      _ = |H.β J p J - (x + (groupe Ω).slopeConstant * H.S.scale J)| / H.S.scale J + |x| / H.S.scale J := by
        rw [abs_div, abs_div, abs_of_pos h5]
      _ < ε := by
        have : |H.β J p J - (x + (groupe Ω).slopeConstant * H.S.scale J)| / H.S.scale J ≤ ε/3 := (div_le_iff₀ h5).mpr h6
        linarith
  have h2 : ∀ J, H.S.scale J = Real.log (H.S.denominator J).val := fun J => by unfold Schedule.scale Schedule.a; rw [inv_inv]
  have h3 := h1.div_const (Fintype.card Ω : ℝ)
  rw [slope_groupe, mul_div_cancel_left₀ _ hk.ne'] at h3
  refine h3.congr fun J => ?_
  rw [h2]; ring
end YM.Copies
