import NuitBandeValeur
import NuitBandeLois

/-! Regularity with endpoints fixed or free. The first step also
fixes the normalization of all longer path kernels. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory ChaineHaar
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n : ℕ}

lemma atEnds_meas {F : Read X U (n+1)} (h : Good F) :
    Measurable (fun z : (X × X) × Raw X U n => atEnds F z.1.1 z.1.2 z.2) := by
  refine h.1.comp (f := fun z : (X × X) × Raw X U n =>
    (ends z.1.1 z.1.2 z.2.1,z.2.2)) (Measurable.prodMk ?_ measurable_snd.snd)
  refine measurable_pi_lambda _ fun i => ?_
  refine Fin.lastCases ?_ (fun j => ?_) i
  · simp only [ends_last]
    exact measurable_fst.snd
  · simp only [ends_cast]
    refine Fin.cases ?_ (fun j => ?_) j
    · simp only [Fin.cons_zero]
      exact measurable_fst.fst
    · simp only [Fin.cons_succ]
      exact (measurable_pi_apply j).comp measurable_snd.fst

variable (μ : Measure X) (ν : Measure U) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

lemma ker_eq_raw {F : Read X U (n+1)} (h : Good F) (x y : X) :
    ker μ ν n F x y = ∫ p, atEnds F x y p ∂raw μ ν n := by
  have hm : Measurable (atEnds F x y) :=
    (atEnds_meas h).comp (f := fun p : Raw X U n => ((x,y),p))
      (measurable_const.prodMk measurable_id)
  obtain ⟨C,hC⟩ := h.2
  have hi : Integrable (atEnds F x y) (raw μ ν n) :=
    MassGap.KernelPower.integrable_of_bdd hm (C := C) fun p => hC _ _
  exact (integral_prod _ hi).symm

lemma ker_bounded (F : Read X U (n+1)) (h : Good F) : Noyau.Borne (ker μ ν n F) := by
  have he : ker μ ν n F = fun x y => ∫ p, atEnds F x y p ∂raw μ ν n :=
    funext fun x => funext (ker_eq_raw μ ν h x)
  rw [he]
  obtain ⟨C,hC⟩ := h.2
  refine ⟨((atEnds_meas h).stronglyMeasurable.integral_prod_right'
    (ν := raw μ ν n)).measurable, C,fun x y => ?_⟩
  exact MassGap.KernelPower.abs_integral_le (fun p => hC _ _)

lemma ker_base (a : X → U → X → ℝ) (x y : X) :
    ker μ ν 0 (wt a) x y = ∫ u, a x u y ∂ν := by
  have hu : (∫ u : Fin 1 → U, a x (u 0) y ∂law ν 1) = ∫ u, a x u y ∂ν := by
    have h := integral_fintype_prod_eq_prod (μ := fun _ : Fin 1 => ν)
      (fun (_ : Fin 1) u => a x u y)
    simp only [Fin.prod_univ_one] at h
    exact h
  have h0 (p : Fin 0 → X) (u : Fin 1 → U) :
      wt a (ends x y p) u = a x (u 0) y := by
    rw [wt,Fin.prod_univ_one,ends_cast]
    have he : (0 : Fin 1).succ = Fin.last 1 := rfl
    rw [he,ends_last]
    rfl
  unfold ker
  simp_rw [h0,hu]
  rw [integral_const,probReal_univ,one_smul]

#print axioms ker_base
#print axioms ker_bounded
end Tension.Strip.Path
