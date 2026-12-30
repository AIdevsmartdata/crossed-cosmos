import NuitSignBTest

/-! A nonzero eigenvalue of the projected operator gives an eigenvector
of the full operator. Its parity holds almost everywhere. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory ChaineHaar MassGap.SlabKernelOperator MassGap.SlabTransferAdjoint
open Haar3.Aire.Flux
set_option maxHeartbeats 550000

variable {X : Type} [MeasurableSpace X] {μ : Measure X}
  {K : X → X → ℝ} {J : X → X}

lemma integrate_turn (hj : MeasurePreserving J μ μ) (hjj : ∀ x, J (J x) = x)
    (g : X → ℝ) : ∫ y, g (J y) ∂μ = ∫ y, g y ∂μ := by
  let e : X ≃ᵐ X := ⟨⟨J, J, hjj, hjj⟩, hj.measurable, hj.measurable⟩
  exact MeasurePreserving.integral_comp' (f := e) hj g

lemma orthogonal_turn (hj : MeasurePreserving J μ μ) (hjj : ∀ x, J (J x) = x)
    {ψ φ : Lp ℝ 2 μ} (he : ∀ᵐ x ∂μ, ψ (J x) = 1 * ψ x)
    (ho : ∀ᵐ x ∂μ, φ (J x) = -1 * φ x) : inner ℝ ψ φ = 0 := by
  rw [real_inner_Lp]
  have h : (∫ x, ψ (J x) * φ (J x) ∂μ) = -(∫ x, ψ x * φ x ∂μ) := by
    rw [←integral_neg]
    apply integral_congr_ae
    filter_upwards [he,ho] with x hx hy
    rw [hx,hy]
    ring
  linarith only [h,integrate_turn hj hjj (fun x => ψ x * φ x)]

variable [IsProbabilityMeasure μ]

lemma remove_projection (hk : Noyau.Borne K) (hj : MeasurePreserving J μ μ)
    (hjj : ∀ x, J (J x) = x) (hkj : ∀ x y, K (J x) (J y) = K x y)
    {v : Lp ℝ 2 μ} {s : ℝ} (hs : s * s = 1)
    (ho : ∀ᵐ x ∂μ, v (J x) = s * v x) (x : X) :
    kernelFun (partie J K s) μ v x = kernelFun K μ v x := by
  obtain ⟨_,hb⟩ := hk.borne
  have hint (z : X) := integrable_row_mul hk.mes hb ((Lp.memLp v).integrable one_le_two) z
  have hw : (∫ y, K (J x) y * v y ∂μ) = s * (∫ y, K x y * v y ∂μ) := by
    rw [←integrate_turn hj hjj (fun y => K (J x) y * v y),←integral_const_mul]
    apply integral_congr_ae
    filter_upwards [ho] with y hy
    rw [hkj,hy,mul_left_comm]
  have he : (fun y => partie J K s x y * v y) =
      fun y => (1/2:ℝ) * (K x y * v y) + (s/2) * (K (J x) y * v y) := by
    funext y
    rw [partie]
    ring
  rw [kernelFun,kernelFun,he,integral_add ((hint x).const_mul _) ((hint (J x)).const_mul _),
    integral_const_mul,integral_const_mul,hw]
  linear_combination ((∫ y, K x y * v y ∂μ) / 2) * hs

lemma lift_eigen (hk : Noyau.Borne K) (hj : MeasurePreserving J μ μ)
    (hjj : ∀ x, J (J x) = x) (hkj : ∀ x y, K (J x) (J y) = K x y)
    {v : Lp ℝ 2 μ} {a s : ℝ} (ha : 0 < a) (hs : s * s = 1)
    (h : kernelFun (partie J K s) μ v =ᵐ[μ] fun x => a * v x) :
    kernelFun K μ v =ᵐ[μ] (fun x => a * v x) ∧ (∀ᵐ x ∂μ, v (J x) = s * v x) := by
  have hr := representative_ae ha h
  have hv : ∀ᵐ x ∂μ, v (J x) = s * v x := by
    filter_upwards [hr,hj.quasiMeasurePreserving.ae hr] with x hx hy
    exact hy.symm.trans ((representative_parity hjj s hs K a v x).trans
      (congrArg (s * ·) hx))
  refine ⟨?_,hv⟩
  filter_upwards [h] with x hx
  exact (remove_projection hk hj hjj hkj hs hv x).symm.trans hx

#print axioms lift_eigen
#print axioms orthogonal_turn
end Tension.Detect
