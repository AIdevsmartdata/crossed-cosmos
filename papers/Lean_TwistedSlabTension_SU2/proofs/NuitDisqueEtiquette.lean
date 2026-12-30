import NuitDisqueDecoupe

/-!
The exterior carries one finite quotient label. Counting these labels
before integrating the continuous exterior gives unit mass per label.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory
set_option maxHeartbeats 600000
set_option maxRecDepth 1500

variable {T R V : Type} [Fintype T] [MeasurableSpace T] [MeasurableSingletonClass T]
    [MeasurableSpace R] [MeasurableSpace V]
    (dr : Measure R) (dv : Measure V) [IsProbabilityMeasure dr] [IsProbabilityMeasure dv]

def discard (p : (T × R) × V) := (p.1.2,p.2)

omit [Fintype T] in
lemma discard_pres (i : T) : MeasurePreserving discard
    (((Measure.count.prod dr).prod dv).restrict {p | p.1.1 = i}) (dr.prod dv) := by
  have hm : Measurable (discard (T := T) (R := R) (V := V)) :=
    (measurable_snd.comp measurable_fst).prodMk measurable_snd
  refine ⟨hm,?_⟩
  ext A hA
  let e : (T × R) × V ≃ᵐ T × R × V := MeasurableEquiv.prodAssoc
  have hs : MeasurableSet ({i} ×ˢ A) := (measurableSet_singleton i).prod hA
  have he : discard ⁻¹' A ∩ {p : (T × R) × V | p.1.1 = i} = e ⁻¹' ({i} ×ˢ A) := by
    ext p
    exact and_comm
  rw [Measure.map_apply hm hA, Measure.restrict_apply (hm hA), he]
  exact ((measurePreserving_prodAssoc (Measure.count (α := T)) dr dv).measure_preimage
    hs.nullMeasurableSet).trans (by rw [Measure.prod_prod, Measure.count_singleton, one_mul])

#print axioms discard_pres
end Disk.Engine
