import NuitGazFibre
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius ENNReal
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
lemma linkChange_pres (b c : Fin3 Om) (L R : Link)
    (h : proj Om L * cls Om b * proj Om R = cls Om c) :
    MeasurePreserving (linkChange b c L R) (haarΩ Om) (haarΩ Om) := by
  let m := (groupe Om).probHaar
  let k := massK Om
  let T := fun u : Link => L * u * R
  let τ := fun a => {u : Link | proj Om u = cls Om a}
  have ht : MeasurePreserving T m m :=
    (measurePreserving_mul_right m R).comp (measurePreserving_mul_left m L)
  have he : T ⁻¹' τ c = τ b := by
    ext u
    change proj Om (L * u * R) = cls Om c ↔ proj Om u = cls Om b
    rw [map_mul,map_mul,← h,mul_left_inj,mul_right_inj]
  have hr := ht.restrict_preimage (show MeasurableSet (τ c) from fibers Om _)
  rw [he] at hr
  have ha : MeasurePreserving (readLink c) (m.restrict (τ c)) (k • haarΩ Om) := by
    refine ⟨readLink_meas c,?_⟩
    unfold m τ
    rw [class_measure,Measure.map_map (readLink_meas _) (elt_cont _).measurable]
    have hi : readLink c ∘ (fun g => elt g c) = id := funext (readLink_elt c)
    rw [hi,Measure.map_id]
  have hb : MeasurePreserving (fun g => elt g b) (k • haarΩ Om) (m.restrict (τ b)) :=
    ⟨(elt_cont _).measurable,(class_measure _ _).symm⟩
  have hw : MeasurePreserving (linkChange b c L R) (k • haarΩ Om) (k • haarΩ Om) :=
    ha.comp (hr.comp hb)
  refine ⟨hw.measurable,?_⟩
  have hk : 0 < k := by
    unfold k massK
    refine ENNReal.toNNReal_pos ?_ (measure_ne_top _ _)
    exact ((open_K Om).measure_pos (groupe Om).probHaar ⟨1, (K Om).one_mem⟩).ne'
  have hs := hw.map_eq
  rw [Measure.map_smul] at hs
  ext A _
  have hx := congrArg (fun μ : Measure Fibre => μ A) hs
  simp only [Measure.smul_apply,ENNReal.smul_def,smul_eq_mul] at hx
  exact (ENNReal.mul_right_inj (a := (k:ℝ≥0∞)) (by exact_mod_cast hk.ne') ENNReal.coe_ne_top).mp hx

#print axioms elt_readLink
#print axioms readLink_meas
#print axioms linkChange_pres
end YM.Copies.Carre
