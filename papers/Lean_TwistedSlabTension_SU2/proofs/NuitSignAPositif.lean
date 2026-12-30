import NuitSignATransfert

/-! Order positivity of the unprojected physical transfer and constant
sign of the real vacuum. No assumption on the sign of a chosen vector. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabKernelOperator Area.Wilson Haar3.Aire.Flux
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

theorem transfer_positive (β : ℝ) (S : Sectors) {f : Lp ℝ 2 (μ N M)}
    (hf : ∀ᵐ X ∂μ N M, 0 ≤ f X) :
    ∀ᵐ X ∂μ N M, 0 ≤ transfer β S N M f X := by
  have he : transfer β S N M f = (S.even.top M)⁻¹ • (bare β N M f) := rfl
  rw [he]
  filter_upwards [Lp.coeFn_smul ((S.even.top M)⁻¹) (bare β N M f),bare_ae β f] with X h1 h2
  rw [h1,Pi.smul_apply,smul_eq_mul,h2,kernelFun]
  refine mul_nonneg (inv_nonneg.mpr (S.even.top_pos M (NeZero.pos M)).le)
    (integral_nonneg_of_ae ?_)
  filter_upwards [hf] with Y hY
  exact mul_nonneg (plain_nn β X Y) hY

private lemma saturated {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {x y : E} (hx : ‖x‖ = 1) (hy : ‖y‖ = 1)
    {r : ℝ} (hr : r < 1)
    (ht : 1 ≤ ⟪x,y⟫_ℝ^2 + r*(1 - ⟪x,y⟫_ℝ^2)) : x = y ∨ x = -y := by
  have hi : 1 ≤ ⟪x,y⟫_ℝ^2 := by
    by_contra! h
    linarith only [mul_pos (sub_pos.mpr hr) (sub_pos.mpr h),ht]
  by_cases hu : 0 ≤ ⟪x,y⟫_ℝ
  · have hs : 1 ≤ ⟪x,y⟫_ℝ := le_of_sq_le_sq (by simpa using hi) hu
    left
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    have hn := norm_sub_sq_real x y
    rw [hx,hy] at hn
    nlinarith only [hn,hs]
  · have hs : 1 ≤ -⟪x,y⟫_ℝ := le_of_sq_le_sq (by simpa using hi) (neg_nonneg.mpr (le_of_not_ge hu))
    right
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    have hn := norm_sub_sq_real x (-y)
    rw [hx,norm_neg,hy,inner_neg_right] at hn
    nlinarith only [hn,hs]

theorem Detected.modulus_eq (h : Detected β S N M ψ φ u) :
    modulus ψ = ψ ∨ modulus ψ = -ψ := by
  have hn : ‖modulus ψ‖ = 1 := (modulus_norm _).trans h.even.1
  have hr : factor N < 1 := by
    have hp : (0:ℝ) < N := by exact_mod_cast NeZero.pos N
    exact Real.exp_lt_one_iff.mpr (neg_lt_zero.mpr (by positivity))
  let K := partie (T (N:=N) (M:=M)) (plain β) 1
  have hc : Continuous (Function.uncurry K) := YM.Copies.TwoSigns.even_kernel_cont β
  obtain ⟨C,hC,hK⟩ := OneBox.exists_bound hc
  have hb : ChaineHaar.Noyau.Borne K := ⟨hc.measurable,C,hK⟩
  have ha (x y) : |K x y| ≤ K x y :=
    (abs_of_nonneg ((abs_nonneg _).trans (parts (plain_nn β) T x y))).le
  have he : ⇑(S.even.top M • ψ) =ᵐ[μ N M] kernelFun K (μ N M) ψ :=
    (Lp.coeFn_smul _ _).trans h.even.2.1.symm
  have hh := quadratic hb hb ha ψ (S.even.top M • ψ) _ he
    (coeFn_kernelCLM K C hc.measurable hC hK (μ N M) (μ N M) (modulus ψ))
  rw [real_inner_smul_left,real_inner_self_eq_norm_sq,h.even.1,one_pow,mul_one] at hh
  refine saturated hn h.even.1 hr ?_
  apply le_of_mul_le_mul_left _ (S.even.top_pos M (NeZero.pos M))
  rw [mul_one]
  exact hh.trans (h.even.2.2 C hc.measurable hC hK (modulus ψ) hn)

theorem Detected.vacuum (h : Detected β S N M ψ φ u) :
    (∀ᵐ X ∂μ N M, 0 ≤ ψ X) ∨ (∀ᵐ X ∂μ N M, 0 ≤ (-ψ) X) := by
  have hp : ∀ᵐ X ∂μ N M, 0 ≤ modulus ψ X := by
    filter_upwards [modulus_ae ψ] with X hX
    rw [hX]
    exact abs_nonneg _
  rcases h.modulus_eq with he|he
  · left; rwa [he] at hp
  · right; rwa [he] at hp

#print axioms transfer_positive
#print axioms Detected.vacuum
end Tension.Detect
