import NuitDisqueChemin

/-!
One canonical move in the space of histories. Only coordinate i is
overwritten, by the density of the actual block from i+1. The untouched
coordinates retain their full joint law.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 380000
set_option maxRecDepth 1200

abbrev State (H : YM.RG.History G81) := ∀ j, fields H j
variable {H : YM.RG.History G81} {i j J : ℕ}

def put (i : ℕ) (u : State H) (v : fields H i) : State H := Function.update u i v

private lemma change_meas (V : ℕ → Type*) [∀ j, MeasurableSpace (V j)] (i : ℕ) :
    Measurable (fun p : (∀ j, V j) × V i => Function.update p.1 i p.2) := by
  refine measurable_pi_lambda _ fun j => ?_
  by_cases hj : j = i
  · subst j
    simp only [Function.update_self]
    exact measurable_snd
  · simp only [Function.update_of_ne hj]
    exact (measurable_pi_apply (X := V) j).comp measurable_fst

lemma put_meas (H : YM.RG.History G81) (i : ℕ) :
    Measurable (fun p : State H × fields H i => put i p.1 p.2) :=
  change_meas (fields H) i

lemma put_fixed (u : State H) (i : ℕ) : Measurable (put i u) :=
  (put_meas H i).comp (measurable_const.prodMk measurable_id)

abbrev haar (H : YM.RG.History G81) (i : ℕ) := prior G81 (H.S.side i 0)
abbrev block (H : YM.RG.History G81) (J i : ℕ) :=
  (H.levels.clock.op i 0).density (G := G81) (H.β J 0 (i+1))

lemma block_meas (H : YM.RG.History G81) (J i : ℕ) :
    Measurable fun p : fields H (i+1) × fields H i => block H J i p.1 p.2 :=
  (H.levels.clock.op i 0).density_meas (H.levels.blocks i 0).branches _

def downstairs (H : YM.RG.History G81) (J i : ℕ) (U : fields H (i+1)) :
    Measure (fields H i) :=
  (haar H i).withDensity (fun v => ENNReal.ofReal (block H J i U v))

lemma downstairs_apply (J : ℕ) (U : fields H (i+1)) {A : Set (fields H i)}
    (hA : MeasurableSet A) :
    downstairs H J i U A = ENNReal.ofReal (∫ v in A, block H J i U v ∂haar H i) := by
  rw [downstairs, withDensity_apply _ hA]
  exact (ofReal_integral_eq_lintegral_ofReal
    ((H.levels.clock.op i 0).density_integrable (H.β J 0 (i+1)) U).integrableOn
    (Eventually.of_forall fun v => (H.levels.clock.op i 0).density_positive _ U v)).symm

instance downstairs_prob (H : YM.RG.History G81) (J i : ℕ) (U : fields H (i+1)) :
    IsProbabilityMeasure (downstairs H J i U) := by
  constructor
  rw [downstairs_apply J U MeasurableSet.univ, Measure.restrict_univ, block, haar,
    (H.levels.clock.op i 0).density_total (H.levels.blocks i 0).branches, ENNReal.ofReal_one]

def move (H : YM.RG.History G81) (J i : ℕ) (u : State H) : Measure (State H) :=
  (downstairs H J i (u (i+1))).map (put i u)

instance move_prob (H : YM.RG.History G81) (J i : ℕ) (u : State H) :
    IsProbabilityMeasure (move H J i u) := by
  constructor
  rw [move, Measure.map_apply (put_fixed u i) MeasurableSet.univ,
    Set.preimage_univ, measure_univ]

private lemma modified_meas {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    (μ : Measure Y) [IsProbabilityMeasure μ] (f : X → Y → X) (k : X → Y → ℝ)
    (hf : Measurable (fun p : X × Y => f p.1 p.2))
    (hk : Measurable (fun p : X × Y => k p.1 p.2)) :
    Measurable fun u => (μ.withDensity (fun v => ENNReal.ofReal (k u v))).map (f u) := by
  refine Measure.measurable_of_measurable_coe _ fun A hA => ?_
  let g := ((fun p : X × Y => f p.1 p.2) ⁻¹' A).indicator
    (fun p => ENNReal.ofReal (k p.1 p.2))
  have hg : Measurable g := hk.ennreal_ofReal.indicator (hf hA)
  have he : (fun u => (μ.withDensity (fun v => ENNReal.ofReal (k u v))).map (f u) A) =
      fun u => ∫⁻ v, g (u,v) ∂μ := by
    funext u
    have hu : Measurable (f u) := hf.comp (measurable_const.prodMk measurable_id)
    rw [Measure.map_apply hu hA, withDensity_apply _ (hu hA), ← lintegral_indicator (hu hA)]
    rfl
  rw [he]
  exact hg.lintegral_prod_right'

private lemma lifted_meas {X Y Z : Type*}
    [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Z]
    (μ : Measure Y) [IsProbabilityMeasure μ] (f : X → Y → X) (k : Z → Y → ℝ)
    (g : X → Z) (hg : Measurable g)
    (hf : Measurable (fun p : X × Y => f p.1 p.2))
    (hk : Measurable (fun p : Z × Y => k p.1 p.2)) :
    Measurable fun u => (μ.withDensity (fun v => ENNReal.ofReal (k (g u) v))).map (f u) :=
  modified_meas μ f (fun u v => k (g u) v) hf
    (hk.comp ((hg.comp measurable_fst).prodMk measurable_snd))

lemma move_meas (H : YM.RG.History G81) (J i : ℕ) : Measurable (move H J i) :=
  lifted_meas (haar H i) (put i) (block H J i) (fun u => u (i+1))
    (measurable_pi_apply (i+1)) (put_meas H i) (block_meas H J i)

def Stable (i : ℕ) (A : Set (State H)) : Prop :=
  ∀ u v, put i u v ∈ A ↔ u ∈ A

abbrev hit (H : YM.RG.History G81) (j : ℕ) (A : Set (fields H j)) : Set (State H) :=
  (fun u => u j) ⁻¹' A

lemma stable_hit (h : i ≠ j) (A : Set (fields H j)) : Stable i (hit H j A) := by
  intro u v
  simp [hit, put, Ne.symm h]

lemma Stable.inter {A B : Set (State H)} (hA : Stable i A) (hB : Stable i B) :
    Stable i (A ∩ B) := fun u v => and_congr (hA u v) (hB u v)

variable (ν : Measure (State H))

lemma stabilize {A : Set (State H)} (hA : MeasurableSet A) (h : Stable i A) :
    (ν.bind (move H J i)).restrict A = (ν.restrict A).bind (move H J i) := by
  ext B hB
  have hm := (move_meas H J i).aemeasurable (μ := ν)
  rw [Measure.restrict_apply hB, Measure.bind_apply (hB.inter hA) hm,
    Measure.bind_apply hB (move_meas H J i).aemeasurable, ← lintegral_indicator hA]
  refine lintegral_congr_ae (Eventually.of_forall fun u => ?_)
  dsimp only
  rw [move, Measure.map_apply (put_fixed u i) (hB.inter hA)]
  by_cases hu : u ∈ A
  · rw [Set.indicator_of_mem hu, move, Measure.map_apply (put_fixed u i) hB]
    congr 1
    ext v
    exact and_iff_left ((h u v).mpr hu)
  · rw [Set.indicator_of_notMem hu]
    have he : put i u ⁻¹' (B ∩ A) = ∅ := by
      ext v
      exact iff_of_false (fun hv => hu ((h u v).mp hv.2)) (by simp)
    rw [he, measure_empty]

lemma same {A : Set (State H)} (hA : MeasurableSet A) (h : Stable i A) :
    ν.bind (move H J i) A = ν A := by
  have he := congrArg (fun μ : Measure (State H) => μ Set.univ) (stabilize (J := J) ν hA h)
  simpa only [Measure.restrict_apply_univ, Measure.bind_apply MeasurableSet.univ
    (move_meas H J i).aemeasurable, measure_univ, lintegral_one] using he

lemma same_map (h : i ≠ j) :
    (ν.bind (move H J i)).map (fun u => u j) = ν.map (fun u => u j) := by
  ext A hA
  rw [Measure.map_apply (measurable_pi_apply _) hA, Measure.map_apply (measurable_pi_apply _) hA]
  exact same ν (measurable_pi_apply j hA) (stable_hit h A)

#print axioms same_map
end Disk.Engine.Chain
