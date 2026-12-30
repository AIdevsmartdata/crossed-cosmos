import ZF_Calculus

/-! The Haar probability of the unit quaternions satisfies all the hypotheses. -/

open MeasureTheory

namespace YM.MK

noncomputable def haarG : Measure G := Measure.haarMeasure ⊤

instance : IsProbabilityMeasure haarG :=
  ⟨by
    have := Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))
    simpa [haarG] using this⟩

instance : haarG.IsHaarMeasure := by unfold haarG; infer_instance

instance : haarG.IsMulLeftInvariant := by infer_instance

lemma eq_haarG (ν : Measure G) [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant] : ν = haarG := by
  have h := Measure.isMulInvariant_eq_smul_of_compactSpace ν haarG
  have h1 := congrArg (fun m : Measure G => m Set.univ) h
  simp only [Measure.smul_apply, measure_univ] at h1
  rw [ENNReal.smul_def, smul_eq_mul, mul_one] at h1
  have h2 : Measure.haarScalarFactor ν haarG = 1 := by exact_mod_cast h1.symm
  rw [h2, one_smul] at h
  exact h

instance : haarG.IsMulRightInvariant := by
  refine ⟨fun g => ?_⟩
  have hm : Measurable (fun x : G => x * g) := measurable_mul_const g
  have : IsProbabilityMeasure (haarG.map (· * g)) :=
    Measure.isProbabilityMeasure_map hm.aemeasurable
  have : (haarG.map (· * g)).IsMulLeftInvariant := by
    refine ⟨fun h => ?_⟩
    have e : (fun x : G => h * x) ∘ (fun x => x * g) = (fun x => x * g) ∘ (fun x => h * x) := by
      funext x; simp [mul_assoc]
    rw [Measure.map_map (measurable_const_mul h) hm, e,
      ← Measure.map_map hm (measurable_const_mul h), map_mul_left_eq_self]
  exact eq_haarG _

instance : haarG.IsInvInvariant := by
  refine ⟨?_⟩
  have : IsProbabilityMeasure haarG.inv := by
    unfold Measure.inv
    exact Measure.isProbabilityMeasure_map measurable_inv.aemeasurable
  exact eq_haarG _

#print axioms haarG

end YM.MK
