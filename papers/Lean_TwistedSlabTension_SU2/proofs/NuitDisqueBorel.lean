import NuitDisqueRecollement

/-!
Borel readings from jointly measurable action and test masks.
The local collar need not have a canonical representative beforehand.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Core
open MeasureTheory
set_option maxHeartbeats 650000

variable {Y V X : Type*} [MeasurableSpace V] [MeasurableSpace Y]
    [MeasurableSpace X] {D : Core Y V}

structure BorelData (D : Core Y V) : Prop where
  tight : MeasurableSet {p : Y × V | D.A p.1 p.2}
  loose : MeasurableSet {p : Y × V | D.T p.1 p.2}
  action : Measurable (Function.uncurry D.L)
  flip : Measurable D.C

namespace BorelData
variable (h : BorelData D)
include h

lemma meas_mass (A : Y → V → Prop) (hA : MeasurableSet {p : Y × V | A p.1 p.2}) :
    Measurable (mass D.dv A D.L) := by
  classical
  have hw : Measurable (Function.uncurry (weight A D.L)) :=
    Measurable.ite hA h.action.neg.exp measurable_const
  exact (hw.stronglyMeasurable.integral_prod_right' (ν := D.dv)).measurable

lemma meas_value (a : Bool) : Measurable (Function.uncurry (D.value a)) := by
  classical
  cases a
  · exact Measurable.ite h.tight measurable_const measurable_const
  · exact Measurable.ite h.loose
      (((h.meas_mass _ h.tight).comp (h.flip.comp measurable_fst)).div
        ((h.meas_mass _ h.loose).comp measurable_fst)) measurable_const

open scoped Classical in
lemma meas_read (a : Bool) {compatible : X → Prop} (hc : MeasurableSet {x | compatible x})
    {field : X → Y × V} (hf : Measurable field) :
    Measurable (fun x => D.localValue a (if compatible x then some (field x) else none)) := by
  have he (x : X) : D.localValue a (if compatible x then some (field x) else none) =
      if compatible x then Function.uncurry (D.value a) (field x) else 0 := by
    by_cases h : compatible x <;> simp [h,localValue,Function.uncurry]
  simp_rw [he]
  exact Measurable.ite hc ((h.meas_value a).comp hf) measurable_const

#print axioms meas_read
end BorelData
end Disk.Core
