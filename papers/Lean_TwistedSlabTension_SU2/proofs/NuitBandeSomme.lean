import NuitBandeBon
import NuitBandeValeur
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

section Integrals
variable {Y V : Type} [MeasurableSpace Y] [MeasurableSpace V]
variable {μ : Measure X} {ν : Measure U} {ξ : Measure Y} {η : Measure V}
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    [IsProbabilityMeasure ξ]

lemma factor {b : X × U × Y → V} (hp : MeasurePreserving b (μ.prod (ν.prod ξ)) η)
    (F : V → ℝ) (hm : Measurable F) (hb : ∃ C : ℝ, ∀ z, |F z| ≤ C)
    (f : X → U → ℝ) (g : X → Y → ℝ)
    (h : ∀ x u y, F (b (x,u,y)) = f x u * g x y) :
    ((∫ z, F z ∂η) = ∫ x, (∫ u, f x u ∂ν) * (∫ y, g x y ∂ξ) ∂μ) ∧
    Integrable (fun x => (∫ u, f x u ∂ν) * (∫ y, g x y ∂ξ)) μ := by
  obtain ⟨C,hC⟩ := hb
  have hi : Integrable (fun p => F (b p)) (μ.prod (ν.prod ξ)) :=
    Integrable.of_bound (hm.comp hp.measurable).aestronglyMeasurable C
      (Filter.Eventually.of_forall fun p => by rw [Real.norm_eq_abs]; exact hC _)
  have he : (fun x => ∫ q : U × Y, F (b (x,q)) ∂ν.prod ξ) =
      fun x => (∫ u, f x u ∂ν) * (∫ y, g x y ∂ξ) := by
    funext x
    simp_rw [h]
    exact integral_prod_mul _ _
  rw [← he]
  refine ⟨?_,hi.integral_prod_left⟩
  rw [← hp.map_eq, integral_map hp.measurable.aemeasurable hm.aestronglyMeasurable]
  exact integral_prod _ hi
end Integrals

lemma close_meas {F : Read X U (n+1)} (hF : Good F) : Measurable (close F) := by
  have hm : Measurable (fun z : Fin (n+1) → X × U =>
      (Fin.snoc (fun i => (z i).1) (z 0).1 : Fin (n+1+1) → X)) := by
    apply measurable_pi_lambda
    intro i
    refine Fin.lastCases ?_ (fun j => ?_) i <;> simp only [Fin.snoc_last,Fin.snoc_castSucc] <;> fun_prop
  exact hF.1.comp (hm.prodMk (show Measurable (fun z : Fin (n+1) → X × U =>
    fun i => (z i).2) by fun_prop))

lemma close_bdd {F : Read X U (n+1)} (hF : Good F) :
    ∃ c : ℝ, ∀ z, |close F z| ≤ c := by
  obtain ⟨c,hc⟩ := hF.2
  exact ⟨c,fun z => hc _ _⟩

lemma atEnds_bdd {F : Read X U (n+1)} (hF : Good F) (x y : X) :
    ∃ c : ℝ, ∀ p : Raw X U n, |atEnds F x y p| ≤ c := by
  obtain ⟨c,hc⟩ := hF.2
  exact ⟨c,fun p => hc _ _⟩

end Tension.Strip.Path
