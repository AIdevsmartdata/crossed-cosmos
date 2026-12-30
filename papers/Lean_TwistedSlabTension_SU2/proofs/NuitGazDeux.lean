import NuitDisqueReflexion

/-!
A split can be proved by gluing two independent interior fields along
shared boundary data. Only the product integrand needs an integrability
proof. The two one-sided integrals then come from Fubini.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Disk.Chess
set_option maxHeartbeats 1500000
variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {α : Type*} {edge : α → α → Bool}

lemma product_formula (p : X × X × X → X) (f g : X → X → ℝ) (W : X → ℝ)
    (hp : MeasurePreserving p (μ.prod (μ.prod μ)) μ)
    (hw : Integrable W μ)
    (h : ∀ z x y, W (p (z,x,y)) = f z x * g z y) :
    Integrable (fun z => (∫ x, f z x ∂μ) * (∫ y, g z y ∂μ)) μ ∧
    (∫ u, W u ∂μ) = ∫ z, (∫ x, f z x ∂μ) * (∫ y, g z y ∂μ) ∂μ := by
  let T := W ∘ p
  have ht : Integrable T (μ.prod (μ.prod μ)) := (hp.integrable_comp hw.aestronglyMeasurable).mpr hw
  have he : (fun z => ∫ q, T (z,q) ∂μ.prod μ) =
      (fun z => (∫ x, f z x ∂μ) * (∫ y, g z y ∂μ)) := by
    funext z
    simp only [T, Function.comp_apply,h]
    exact integral_prod_mul _ _
  refine ⟨ht.integral_prod_left.congr (EventuallyEq.of_eq he), ?_⟩
  have hm : (∫ u, W u ∂μ) = ∫ q, T q ∂μ.prod (μ.prod μ) := by
    conv_lhs => rw [← hp.map_eq]
    exact integral_map hp.measurable.aemeasurable (hp.map_eq.symm ▸ hw.aestronglyMeasurable)
  rw [hm,integral_prod _ ht,he]

/-- An abstract realization of the mixed and doubled markings. -/
structure Realization (μ : Measure X) (p : X × X × X → X)
    (W : Pattern α → ℝ) (r : Mirror edge) where
  pres : MeasurePreserving p (μ.prod (μ.prod μ)) μ
  total : Pattern α → X → ℝ
  part : Pattern α → Bool → X → X → ℝ
  integ : ∀ S, Integrable (total S) μ
  mass : ∀ S, W S = ∫ u, total S u ∂μ
  sides : ∀ S z x y, total S (p (z,x,y)) = part S true z x * part S false z y
  copy : ∀ S b d, part (r.double S b) d = part S b

def Realization.split {p : X × X × X → X} {W : Pattern α → ℝ} {r : Mirror edge}
    (A : Realization μ p W r) : Split W r where
  R := X
  mr := inferInstance
  dr := μ
  v S b z := ∫ x, A.part S b z x ∂μ
  mixed S := (A.mass S).trans (product_formula p _ _ _ A.pres (A.integ S) (A.sides S)).2
  doubled S b := by
    let T := r.double S b
    have hh := (product_formula p _ _ _ A.pres (A.integ T) (A.sides T)).2
    simpa only [T,A.copy,sq] using (A.mass T).trans hh
  pair S := (product_formula p _ _ _ A.pres (A.integ S) (A.sides S)).1
  square S b := by
    let T := r.double S b
    have hh := (product_formula p _ _ _ A.pres (A.integ T) (A.sides T)).1
    simpa only [T,A.copy,sq] using hh

#print axioms Realization.split
end Disk.Engine.Planes
