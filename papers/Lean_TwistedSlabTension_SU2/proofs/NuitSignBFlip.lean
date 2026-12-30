import NuitSignBAction

/-! A real multiplication observable is symmetric. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect.Observable
open MeasureTheory MassGap.SlabTransferAdjoint
open scoped InnerProductSpace

variable {X : Type} [MeasurableSpace X] {μ : Measure X}

lemma flip (u : Observable X) (φ ψ : Lp ℝ 2 μ) :
    ⟪φ,u.act μ ψ⟫_ℝ = ⟪ψ,u.act μ φ⟫_ℝ := by
  rw [real_inner_Lp,real_inner_Lp]
  apply integral_congr_ae
  filter_upwards [u.act_ae ψ,u.act_ae φ] with x hx hy
  rw [hx,hy]
  ring

lemma symmetric (u : Observable X) (μ : Measure X) : (u.act μ).IsSymmetric := by
  intro φ ψ
  exact (real_inner_comm _ _).trans (u.flip ψ φ)

lemma contractive (u : Observable X) (μ : Measure X) : ‖u.act μ‖ ≤ 1 :=
  (u.act μ).opNorm_le_bound zero_le_one fun f => by rw [one_mul]; exact u.norm_act f

#print axioms flip
#print axioms symmetric
#print axioms contractive
end Tension.Detect.Observable
