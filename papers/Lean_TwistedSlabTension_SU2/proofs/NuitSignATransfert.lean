import NuitSignAPreuve
import NuitSignANorme
import NuitSignBTransfert

/-! The two vectors seen by the unprojected physical transfer. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory Area.Wilson
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

namespace Detected

theorem transfer_even (h : Detected β S N M ψ φ u) :
    transfer β S N M ψ = ψ := by
  have hp := S.even.top_pos M (NeZero.pos M)
  have he := (eigen_plain β hp (by norm_num : (1:ℝ)*1 = 1) h.even.2.1).1
  rw [transfer,ContinuousLinearMap.smul_apply,bare_eigen he,inv_smul_smul₀ hp.ne']

theorem transfer_odd (h : Detected β S N M ψ φ u) :
    transfer β S N M φ = Real.exp (-(S.gap M)) • φ := by
  have hp := S.odd.top_pos M (NeZero.pos M)
  have hq := S.even.top_pos M (NeZero.pos M)
  have ho := (eigen_plain β hp (by norm_num : (-1:ℝ)*(-1) = 1) h.odd.2.1).1
  rw [transfer,ContinuousLinearMap.smul_apply,bare_eigen ho,smul_smul,
    Sectors.gap,neg_sub,Real.exp_sub,Real.exp_log hp,Real.exp_log hq,div_eq_inv_mul]

theorem orthogonal (h : Detected β S N M ψ φ u) : inner ℝ ψ φ = 0 := by
  have he := (eigen_plain β (S.even.top_pos M (NeZero.pos M)) (by norm_num : (1:ℝ)*1 = 1)
    h.even.2.1).2
  have ho := (eigen_plain β (S.odd.top_pos M (NeZero.pos M)) (by norm_num : (-1:ℝ)*(-1) = 1)
    h.odd.2.1).2
  exact orthogonal_slice he ho

#print axioms transfer_even
#print axioms transfer_odd
#print axioms orthogonal
end Detected
end Tension.Detect
