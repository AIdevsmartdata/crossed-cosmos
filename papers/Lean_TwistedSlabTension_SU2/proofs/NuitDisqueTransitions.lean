import NuitDisqueDescente

/-!
The two-coordinate laws are derived from iterated block moves.
A subsequent move only changes the lower part of the path.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {H : YM.RG.History G81} {i j J : ℕ}

def share (H : YM.RG.History G81) (J j : ℕ) (B : Set (fields H j)) (U : fields H (j+1)) :=
  ∫ V in B, block H J j U V ∂haar H j

lemma share_meas (H : YM.RG.History G81) (J j : ℕ) (B : Set (fields H j)) :
    Measurable (share H J j B) := by
  letI : IsProbabilityMeasure (haar H j) := by unfold haar prior; infer_instance
  exact ((block_meas H J j).stronglyMeasurable.integral_prod_right'
    (ν := (haar H j).restrict B)).measurable

lemma share_bound (H : YM.RG.History G81) (J j : ℕ) (B : Set (fields H j))
    (U : fields H (j+1)) : share H J j B U ∈ Set.Icc (0:ℝ) 1 := by
  let d := H.levels.clock.op j 0
  have hk := d.isKernel (H.levels.blocks j 0).branches (H.β J 0 (j+1))
  have hh := hk.positive U
  exact ⟨integral_nonneg hh, (setIntegral_le_integral (hk.integrable U)
    (Eventually.of_forall hh)).trans_eq (hk.total U)⟩

variable (ν : Measure (State H))

lemma same_integral {A : Set (fields H j)} (hA : MeasurableSet A) (h : i ≠ j)
    (g : fields H j → ℝ) (hg : Measurable g) :
    (∫ u in hit H j A, g (u j) ∂ν.bind (move H J i)) =
    ∫ u in hit H j A, g (u j) ∂ν := by
  rw [stabilize ν (measurable_pi_apply j hA) (stable_hit h A),
    ← integral_map (measurable_pi_apply j).aemeasurable hg.aestronglyMeasurable,
    same_map _ h, integral_map (measurable_pi_apply j).aemeasurable hg.aestronglyMeasurable]

def Adjacent (J i : ℕ) : Prop :=
  ∀ A : Set (fields H (i+1)), MeasurableSet A → ∀ B : Set (fields H i), MeasurableSet B →
    ν.real (hit H (i+1) A ∩ hit H i B) =
      ∫ u in hit H (i+1) A, share H J i B (u (i+1)) ∂ν

lemma keep (h : i < j) (had : Adjacent ν J j) :
    Adjacent (ν.bind (move H J i)) J j := by
  intro A hA B hB
  have hs := (stable_hit (Nat.ne_of_lt (show i < j+1 by omega)) A).inter
    (stable_hit (Nat.ne_of_lt h) B)
  rw [measureReal_def, same ν ((measurable_pi_apply _ hA).inter (measurable_pi_apply _ hB)) hs,
    same_integral ν hA (by omega) _ (share_meas H J j B)]
  exact had A hA B hB

lemma make [IsProbabilityMeasure ν] (J i : ℕ) :
    Adjacent (ν.bind (move H J i)) J i := by
  intro A hA B hB
  have ha : MeasurableSet (hit H (i+1) A) := measurable_pi_apply _ hA
  have hb : MeasurableSet (hit H i B) := measurable_pi_apply _ hB
  have hm : Measurable (fun u : State H => share H J i B (u (i+1))) :=
    (share_meas H J i B).comp (measurable_pi_apply _)
  have hi : Integrable (fun u : State H => share H J i B (u (i+1))) ν := by
    refine Integrable.of_bound hm.aestronglyMeasurable 1 (Eventually.of_forall fun u => ?_)
    have hv := share_bound H J i B (u (i+1))
    rw [Real.norm_eq_abs, abs_of_nonneg hv.1]
    exact hv.2
  rw [same_integral ν hA (by omega) _ (share_meas H J i B),
    measureReal_def, Set.inter_comm, ← Measure.restrict_apply hb,
    stabilize ν ha (stable_hit (by omega) A), Measure.bind_apply hb (move_meas H J i).aemeasurable]
  have he (u : State H) : move H J i u (hit H i B) =
      ENNReal.ofReal (share H J i B (u (i+1))) := by
    have hu : put i u ⁻¹' hit H i B = B := by ext v; simp [hit, put]
    rw [move, Measure.map_apply (put_fixed u i) hb, hu, downstairs_apply _ _ hB]
    rfl
  simp_rw [he]
  have hn := fun u : State H => (share_bound H J i B (u (i+1))).1
  rw [← ofReal_integral_eq_lintegral_ofReal hi.integrableOn (Eventually.of_forall hn),
    ENNReal.toReal_ofReal (integral_nonneg hn)]

#print axioms keep
#print axioms make
end Disk.Engine.Chain
