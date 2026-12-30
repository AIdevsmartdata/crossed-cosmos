import NuitDisqueRecollement

/-!
Coordinate-free dependence of the two readings on a gauge orbit.
The two substitutions in the numerator and denominator may differ.
In particular, the flipped collar need only agree up to a site gauge.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Core
open MeasureTheory
set_option maxHeartbeats 650000

variable {Y V : Type*} [MeasurableSpace V] {D : Core Y V}

structure Change (D : Core Y V) (y z : Y) where
  act : V → V
  pres : MeasurePreserving act D.dv D.dv
  tight : ∀ v, D.A z (act v) ↔ D.A y v
  loose : ∀ v, D.T z (act v) ↔ D.T y v
  action : ∀ v, D.T y v → D.L z (act v) = D.L y v

namespace Change
variable {y z : Y} (g : Change D y z)

lemma mass_eq (p : Y → V → Prop) (hi : Integrable (weight p D.L z) D.dv)
    (hp : ∀ v, p z (g.act v) ↔ p y v) (hs : ∀ v, p y v → D.T y v) :
    mass D.dv p D.L z = mass D.dv p D.L y := by
  classical
  have hm : AEStronglyMeasurable (weight p D.L z) (D.dv.map g.act) := by
    rw [g.pres.map_eq]
    exact hi.aestronglyMeasurable
  unfold mass
  rw [← g.pres.map_eq, integral_map g.pres.measurable.aemeasurable hm, g.pres.map_eq]
  refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
  by_cases hv : p y v
  · simp [weight,hv,hp,g.action v (hs v hv)]
  · simp [weight,hv,hp]

include g in
lemma tight_eq : mass D.dv D.A D.L z = mass D.dv D.A D.L y :=
  g.mass_eq D.A (D.integ z).1 g.tight (D.sub y)

include g in
lemma loose_eq : mass D.dv D.T D.L z = mass D.dv D.T D.L y :=
  g.mass_eq D.T (D.integ z).2 g.loose (fun _ => id)

lemma value_eq (g' : Change D (D.C y) (D.C z)) (a : Bool) (v : V) :
    D.value a z (g.act v) = D.value a y v := by
  classical
  cases a
  · simp [value,g.tight]
  · simp [value,F,reading,g.loose,g.loose_eq,g'.tight_eq]

end Change

inductive Same (D : Core Y V) : Option (Y × V) → Option (Y × V) → Prop
  | none : Same D none none
  | some (y z : Y) (v : V) (g : Change D y z) (k : Change D (D.C y) (D.C z)) :
      Same D (some (y,v)) (some (z,g.act v))

lemma Same.read {p q : Option (Y × V)} (h : Same D p q) (a : Bool) :
    D.localValue a p = D.localValue a q := by
  cases h with
  | none => rfl
  | some y z v g k => exact (g.value_eq k a v).symm

#print axioms Same.read
end Disk.Core
