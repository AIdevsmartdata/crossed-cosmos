import NuitSignBAction

/-! Domination of the odd sector by the even sector requires only pointwise
nonnegativity of the unprojected kernel. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory ChaineHaar MassGap.SlabKernelOperator MassGap.SlabTransferAdjoint
open Haar3.Aire.Flux

lemma parts {X : Type} {K : X → X → ℝ} (h : ∀ x y, 0 ≤ K x y)
    (J : X → X) (x y : X) :
    |partie J K (-1) x y| ≤ partie J K 1 x y := by
  unfold partie
  exact abs_le.mpr ⟨by linarith only [h x y],by linarith only [h (J x) y]⟩

variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {L R : X → X → ℝ}

lemma kernel_abs (hl : Noyau.Borne L) (hr : Noyau.Borne R)
    (h : ∀ x y, |L x y| ≤ R x y) (f : Lp ℝ 2 μ) (x : X) :
    |kernelFun L μ f x| ≤ kernelFun R μ (modulus f) x := by
  obtain ⟨_,h₁⟩ := hl.borne
  obtain ⟨_,h₂⟩ := hr.borne
  refine abs_integral_le_integral_abs.trans (integral_mono_ae
    (integrable_row_mul hl.mes h₁ ((Lp.memLp f).integrable one_le_two) x).abs
    (integrable_row_mul hr.mes h₂ ((Lp.memLp (modulus f)).integrable one_le_two) x) ?_)
  filter_upwards [modulus_ae f] with y hy
  rw [abs_mul,hy]
  exact mul_le_mul_of_nonneg_right (h x y) (abs_nonneg _)

lemma quadratic (hl : Noyau.Borne L) (hr : Noyau.Borne R)
    (h : ∀ x y, |L x y| ≤ R x y) (f u v : Lp ℝ 2 μ)
    (hu : ⇑u =ᵐ[μ] kernelFun L μ f) (hv : ⇑v =ᵐ[μ] kernelFun R μ (modulus f)) :
    inner ℝ u f ≤ inner ℝ v (modulus f) := by
  rw [real_inner_Lp,real_inner_Lp]
  refine integral_mono_ae ((Lp.memLp u).integrable_mul (Lp.memLp f))
    ((Lp.memLp v).integrable_mul (Lp.memLp (modulus f))) ?_
  filter_upwards [hu,hv,modulus_ae f] with x hx hy hz
  simp only [hx,hy,hz]
  refine (le_abs_self _).trans ?_
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_right (kernel_abs hl hr h f x) (abs_nonneg _)

#print axioms quadratic
end Tension.Detect
