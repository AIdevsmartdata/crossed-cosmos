import ZF3_Base
open MeasureTheory
namespace YM.MK

variable (μ : Measure G) [μ.IsMulRightInvariant]

/-- Divide a displacement into two transports. The class function on
the second factor absorbs the change of frame. -/
theorem conv2_transport {f g : Q → ℝ} (hg : Adm g) {U X : Q}
    (hU : ‖U‖ = 1) (hX : UnitIm X) (s t : ℝ) :
    conv2 μ f g (U * rot X (s + t)) =
      ∫ V : G, f ((V : Q) * rot X s) *
        g ((star (V : Q) * U) * rot X t) ∂μ := by
  unfold conv2
  rw [← integral_mul_right_eq_self (μ := μ)
    (fun V : G => f (V : Q) * g (star (V : Q) * (U * rot X (s+t)))) (grot X hX s)]
  apply integral_congr_ae
  filter_upwards with V
  rw [coe_mul_grot, star_mul, add_comm s t, ← rot_add hX t s]
  have he : rot X s * star (rot X s) = 1 := by
    have := congrArg (fun w : G => (w : Q)) (mul_inv_cancel (grot X hX s))
    change rot X s * (↑((grot X hX s)⁻¹) : Q) = 1 at this
    rwa [f3_inv_coe] at this
  have hn : ‖star (V : Q) * (U * (rot X t * rot X s))‖ = 1 := by
    simp only [norm_mul, norm_star, norm_coe, norm_rot hX, hU, one_mul]
  rw [mul_assoc (star (rot X s)), f3_cyclic hg (by rw [norm_star, norm_rot hX]) hn]
  simp only [mul_assoc, he, mul_one]

/-- The two conditional distributions have the same central factor. -/
theorem conv2_swap [μ.IsInvInvariant] {f : Q → ℝ}
    (hf : Adm f) (h : Q → ℝ) {U : Q} (hU : ‖U‖ = 1) :
    (∫ V : G, h (star (V : Q) * U) * (f (V : Q) * f (star (V : Q) * U)) ∂μ) =
      ∫ V : G, h (V : Q) * (f (V : Q) * f (star (V : Q) * U)) ∂μ := by
  let W : G := ⟨U, by simpa using hU⟩
  let a := fun V : G => h (V : Q) * (f (V : Q) * f (star (V : Q) * U))
  have hs : (∫ V : G, a (V⁻¹ * W) ∂μ) = ∫ V : G, a V ∂μ :=
    (integral_inv_eq_self (fun V : G => a (V * W)) μ).trans (integral_mul_right_eq_self a W)
  refine Eq.trans ?_ hs
  apply integral_congr_ae
  filter_upwards with V
  have eq : ((V⁻¹ * W : G) : Q) = star (V : Q) * U := by
    change (↑(V⁻¹) : Q) * U = _
    rw [f3_inv_coe]
  have eU : U * star U = 1 := by
    have hh := congrArg (fun w : G => (w : Q)) (mul_inv_cancel W)
    change U * (↑(W⁻¹) : Q) = 1 at hh
    rwa [f3_inv_coe] at hh
  dsimp only [a]
  rw [eq, star_mul, star_star, f3_cyclic hf (p := star U * (V : Q)) (by rw [norm_mul, norm_star, hU, norm_coe, one_mul]) hU,
    ← mul_assoc U (star U), eU, one_mul, mul_comm (f (V : Q))]
end YM.MK


