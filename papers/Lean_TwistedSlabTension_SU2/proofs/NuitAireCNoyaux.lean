import NuitAireC

/-! Continuity and symmetry after integrating the upward links. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000

variable {X H : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X]
    [TopologicalSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [CompactSpace H] [SecondCountableTopology H] {d : ℕ}

def Cts (p : X → H → X → ℝ) :=
  Continuous fun z : (X × X) × H => p z.1.1 z.2 z.1.2

variable {p q : X → H → X → ℝ} {R : H → Mat d} (ν : Measure H) [IsProbabilityMeasure ν]

lemma Cts.eval {Y : Type} [TopologicalSpace Y] {x y : Y → X} {h : Y → H}
    (hp : Cts p) (hx : Continuous x) (hh : Continuous h) (hy : Continuous y) :
    Continuous (fun z => p (x z) (h z) (y z)) := by
  unfold Cts at hp
  exact hp.comp ((hx.prodMk hy).prodMk hh)

lemma K_cts (hp : Cts p) : Continuous (Function.uncurry (K ν p)) :=
  under ν (f := fun z : X × X => fun h => p z.1 h z.2) hp

lemma entry (hR : Continuous R) (i j : Fin d) : Continuous (fun h => R h i j) :=
  (continuous_apply j).comp ((continuous_apply i).comp
    (show Continuous (fun h => (R h : Fin d → Fin d → ℝ)) from hR))

lemma L_cts (hq : Cts q) (hR : Continuous R) :
    Continuous (Function.uncurry (L ν q R)) := by
  refine under ν (f := fun z : (X × Fin d) × (X × Fin d) =>
    fun h => q z.1.1 h z.2.1 * R h z.1.2 z.2.2) ?_
  refine (hq.eval (by fun_prop) continuous_snd (by fun_prop)).mul ?_
  have ht : Continuous (fun w : H × (Fin d × Fin d) => R w.1 w.2.1 w.2.2) :=
    continuous_prod_of_discrete_right.mpr fun ij => entry hR ij.1 ij.2
  exact ht.comp (f := fun z : ((X × Fin d) × (X × Fin d)) × H =>
    (z.2,z.1.1.2,z.1.2.2)) (by fun_prop)

variable [Inv H] (hi : MeasurePreserving Inv.inv ν ν)
include hi

lemma K_symm (hp : Cts p) (hb : ∀ x h y, p y h⁻¹ x = p x h y) (x y : X) :
    K ν p x y = K ν p y x := by
  have hc : Continuous (fun h => p y h x) := hp.eval continuous_const continuous_id continuous_const
  unfold K
  conv_rhs => rw [← hi.map_eq, integral_map hi.measurable.aemeasurable hc.aestronglyMeasurable]
  exact integral_congr_ae (Filter.Eventually.of_forall fun h => (hb x h y).symm)

lemma L_symm (hq : Cts q) (hR : Continuous R) (hb : ∀ x h y, q y h⁻¹ x = q x h y)
    (ht : ∀ h i j, R h⁻¹ i j = R h j i) (x y : X × Fin d) :
    L ν q R x y = L ν q R y x := by
  have hc : Continuous (fun h => q y.1 h x.1 * R h y.2 x.2) :=
    (hq.eval continuous_const continuous_id continuous_const).mul
      (entry hR y.2 x.2)
  unfold L
  conv_rhs => rw [← hi.map_eq, integral_map hi.measurable.aemeasurable hc.aestronglyMeasurable]
  refine integral_congr_ae (Filter.Eventually.of_forall fun h => ?_)
  change _ = q y.1 h⁻¹ x.1 * R h⁻¹ y.2 x.2
  rw [hb,ht]

#print axioms L_cts
#print axioms L_symm
end Area.Cycle
