import NuitSignBPhase
import NuitSignBMonotone

/-! A pointwise odd sign from the two eigenspaces of a real transfer kernel.
The representatives are obtained by applying each integral operator once. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory ChaineHaar MassGap.SlabKernelOperator
open Haar3.Aire.Flux
set_option maxHeartbeats 850000

variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ} {J : X → X} {φ ψ : Lp ℝ 2 μ} {a b : ℝ}

def representative (R : X → X → ℝ) (c : ℝ) (f : Lp ℝ 2 μ) (x : X) :=
  c⁻¹ * kernelFun R μ f x

lemma representative_meas (h : Noyau.Borne K) (a : ℝ) (φ : Lp ℝ 2 μ) :
    Measurable (representative K a φ) :=
  (stronglyMeasurable_kernelFun h.mes φ).measurable.const_mul _

omit [IsProbabilityMeasure μ] in
lemma representative_ae (ha : 0 < a) (ho : kernelFun K μ φ =ᵐ[μ] fun x => a * φ x) :
    representative K a φ =ᵐ[μ] ⇑φ := by
  filter_upwards [ho] with x hx
  rw [representative,hx,inv_mul_cancel_left₀ ha.ne']

omit [IsProbabilityMeasure μ] in
lemma representative_parity (hjj : ∀ x, J (J x) = x) (s : ℝ) (hs : s*s = 1)
    (K : X → X → ℝ) (a : ℝ) (φ : Lp ℝ 2 μ) (x : X) :
    representative (partie J K s) a φ (J x) = s * representative (partie J K s) a φ x := by
  rw [representative,representative,mul_left_comm s, kernelFun,kernelFun]
  apply congrArg (a⁻¹ * ·)
  rw [← integral_const_mul]
  apply integral_congr_ae
  filter_upwards with y
  rw [←mul_assoc s,partie,partie,hjj]
  linear_combination -(K (J x) y * φ y / 2) * hs

lemma signed_vector (hl : Noyau.Borne K) (hj : Measurable J)
    (hjj : ∀ x, J (J x) = x) (ha : 0 < a) (hb : 0 < b)
    (ho : kernelFun (partie J K (-1)) μ φ =ᵐ[μ] fun x => a * φ x)
    (he : kernelFun (partie J K 1) μ ψ =ᵐ[μ] fun x => b * ψ x) :
    ∃ u : Observable X, (∀ x, u.val (J x) = -u.val x) ∧
      (∀ x z, (∀ s y, partie J K s x y = partie J K s z y) → u.val x = u.val z) ∧
      (∀ᵐ x ∂μ, u.val x = phase (φ x * ψ x)) := by
  refine ⟨signal (representative_meas (partie_borne hj hl (-1)) a φ)
    (representative_meas (partie_borne hj hl 1) b ψ),?_,?_,?_⟩
  · intro x
    simp only [signal,representative_parity hjj (-1) (by norm_num),
      representative_parity hjj 1 (by norm_num),one_mul,neg_mul,phase_neg]
  · intro x z hx
    simp only [signal,representative,kernelFun,hx]
  · filter_upwards [representative_ae ha ho,representative_ae hb he] with x hx hy
    simp only [signal,hx,hy]

lemma eigen_lower (hl : Noyau.Borne K) (hj : Measurable J) (hn : ∀ x y, 0 ≤ K x y)
    (hφ : ‖φ‖ = 1)
    (ho : kernelFun (partie J K (-1)) μ φ =ᵐ[μ] fun x => a * φ x)
    (C : ℝ) (hc : Measurable (Function.uncurry (partie J K 1)))
    (hC : 0 ≤ C) (hK : ∀ x y, |partie J K 1 x y| ≤ C) :
    a ≤ inner ℝ (kernelCLM (partie J K 1) C hc hC hK μ μ (modulus φ)) (modulus φ) := by
  have ha : ⇑(a • φ) =ᵐ[μ] kernelFun (partie J K (-1)) μ φ :=
    (Lp.coeFn_smul a φ).trans ho.symm
  have hu := quadratic (partie_borne hj hl (-1)) (partie_borne hj hl 1)
    (parts hn J) φ (a • φ) _ ha (coeFn_kernelCLM _ _ hc hC hK μ μ (modulus φ))
  rwa [real_inner_smul_left,real_inner_self_eq_norm_sq,hφ,one_pow,mul_one] at hu

#print axioms signed_vector
#print axioms eigen_lower
end Tension.Detect
