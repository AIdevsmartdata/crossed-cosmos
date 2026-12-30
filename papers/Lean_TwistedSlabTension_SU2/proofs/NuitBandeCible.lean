import NuitBande
import NuitCoupe
/-! Contract for cutting reflected insertions into paths. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory ChaineHaar

def Sewing : Prop :=
  ∀ {X U : Type} [MeasurableSpace X] [MeasurableSpace U] [InvolutiveInv U]
    (μ : Measure X) (ν : Measure U) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (K : X → X → ℝ) (a : X → U → X → ℝ) (w : ℕ) (F : Read X U w),
    ∀ (_hw : 1 ≤ w),
    MeasurePreserving (fun u : U => u⁻¹) ν ν →
    (∀ x u y, a x u y = a y u⁻¹ x) →
    (∀ x y, K x y = ∫ u, a x u y ∂ν) →
    (∀ x y, K x y = K y x) →
    Measurable (fun z : X × U × X => a z.1 z.2.1 z.2.2) →
    (∃ c : ℝ, ∀ x u y, |a x u y| ≤ c) →
    Measurable (Function.uncurry F) →
    (∃ c : ℝ, ∀ x u, |F x u| ≤ c) →
    ∃ P : X → X → ℝ, Noyau.Borne P ∧
    ∀ v, ∀ hv : w + w ≤ v, ∀ [NeZero v],
    (single μ K P (v-w) = ∫ z : Fin v → X × U,
        (∏ t, a (z t).1 (z t).2 (z (finRotate v t)).1) *
        F (fun t => (z ⟨t.val,by omega⟩).1) (fun t => (z ⟨t.val,by omega⟩).2)
        ∂law (μ.prod ν) v) ∧
    (pair μ K P (v-(w+w)) = ∫ z : Fin v → X × U,
        (∏ t, a (z t).1 (z t).2 (z (finRotate v t)).1) *
        (F (fun t => (z ⟨t.val,by omega⟩).1) (fun t => (z ⟨t.val,by omega⟩).2) *
         F (fun t => (z (-⟨t.val,by omega⟩)).1)
           (fun t => (z (-⟨t.val + 1,by omega⟩)).2⁻¹))
        ∂law (μ.prod ν) v)
end Tension.Strip.Path
