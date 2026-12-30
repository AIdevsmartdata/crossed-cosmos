import NuitDisqueTrajectoire
import YM.Next.UV_STRESS.Insides

/-!
Test a cylinder at level h under the actual history kernel, at a fixed
initial field U. The expectation is the iterated RG pullback from h to J.
All intermediate laws are the ones used by the sampled path.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 520000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ}

abbrev probeBack (H : YM.RG.History G81) (J i : ℕ) :=
  YM.Next.UVStress.back (G := G81) (H.levels.clock.op i 0) (H.β J 0 (i+1))

def travelUp (H : YM.RG.History G81) (J : ℕ) (hi : h ≤ i)
    (F : fields H h → ℂ) : fields H i → ℂ :=
  Nat.leRecOn (C := fun k => fields H k → ℂ) hi (fun {k} => probeBack H J k) F

@[simp] theorem travelUp_self (H : YM.RG.History G81) (J : ℕ) (F : fields H h → ℂ) :
    travelUp H J (le_refl h) F = F := Nat.leRecOn_self _

theorem travelUp_succ (H : YM.RG.History G81) (J : ℕ) (hi : h ≤ i)
    (F : fields H h → ℂ) :
    travelUp H J (Nat.le_succ_of_le hi) F = probeBack H J i (travelUp H J hi F) := by
  unfold travelUp
  rw [Nat.leRecOn_succ hi]

theorem travelUp_first (H : YM.RG.History G81) (J : ℕ) (hi : h < i)
    (F : fields H h → ℂ) :
    travelUp H J hi.le F = travelUp H J hi (probeBack H J h F) := by
  induction i, hi using Nat.le_induction with
  | base => rw [travelUp_succ H J (le_refl h),travelUp_self,travelUp_self]
  | succ i hi ih =>
    rw [travelUp_succ H J (Nat.le_of_lt hi),travelUp_succ H J hi,ih]

def segment (H : YM.RG.History G81) (hi : i ≤ J) : Segment H J i :=
  Nat.decreasingInduction (motive := fun m _ => Segment H J m)
    (fun _ hm C => next C hm) (first H J) hi

@[simp] theorem segment_top (H : YM.RG.History G81) (J : ℕ) :
    segment H (le_refl J) = first H J :=
  Nat.decreasingInduction_self ..

theorem segment_step (H : YM.RG.History G81) (hi : i < J) :
    segment H hi.le = next (segment H hi) hi :=
  Nat.decreasingInduction_succ_left ..

private lemma test_bound {F : fields H i → ℂ} (hf : Envelope F)
    (ν : Measure (State H)) [IsFiniteMeasure ν] :
    Integrable (fun u => F (u i)) ν := by
  obtain ⟨C,hC⟩ := hf.cost
  exact Integrable.of_bound (hf.meas.comp (measurable_pi_apply i)).aestronglyMeasurable
    C (Eventually.of_forall fun u => hC _)

open ProbabilityTheory in
private lemma bind_integral (μ : Measure (State H)) [IsProbabilityMeasure μ]
    {F : fields H i → ℂ} (hF : Envelope F) :
    (∫ u, F (u i) ∂μ.bind (move H J i)) =
      ∫ v, ∫ u, F (u i) ∂move H J i v ∂μ := by
  let κ := Kernel.const Unit μ
  let η : Kernel (State H) (State H) := ⟨move H J i,move_meas H J i⟩
  letI := bind_prob μ (move H J i) (move_meas H J i)
  exact Kernel.integral_comp (a := ()) (κ := κ) (η := η)
    (test_bound hF (μ.bind (move H J i)))

private theorem weighted_read {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    (μ : Measure X) (w : X → ℝ) (hw : Measurable w) (hp : ∀ x, 0 ≤ w x)
    (g : X → Y) (hg : Measurable g) (p : Y → X) (hm : Measurable p)
    (he : ∀ x, p (g x) = x) (F : X → ℂ) (hF : Measurable F) :
    (∫ y, F (p y) ∂(μ.withDensity (fun x => ENNReal.ofReal (w x))).map g) =
      ∫ x, w x • F x ∂μ := by
  have hh : Measurable (fun y => F (p y)) := hF.comp hm
  rw [integral_map hg.aemeasurable hh.aestronglyMeasurable]
  simp only [he]
  rw [integral_withDensity_eq_integral_toReal_smul hw.ennreal_ofReal
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  apply integral_congr_ae
  refine Eventually.of_forall fun x => ?_
  dsimp only
  rw [ENNReal.toReal_ofReal (hp x)]

theorem move_integral (J : ℕ) (v : State H) {F : fields H i → ℂ} (hF : Envelope F) :
    (∫ u, F (u i) ∂move H J i v) = probeBack H J i F (v (i+1)) := by
  have hp : Measurable (fun x : fields H i => (v (i+1),x)) :=
    measurable_const.prodMk measurable_id
  have hk := (block_meas H J i).comp hp
  exact weighted_read (haar H i) (block H J i (v (i+1))) hk
    (fun x => (H.levels.clock.op i 0).density_positive (G := G81) (H.β J 0 (i+1)) (v (i+1)) x)
    (put i v) (put_fixed v i) (fun u => u i) (measurable_pi_apply i)
    (fun x => by simp [put]) F hF.meas

theorem segment_integral (hh : h ≤ J) (U : fields H J) {F : fields H h → ℂ} (hF : Envelope F) :
    (∫ u, F (u h) ∂(segment H hh).κ U) = travelUp H J hh F U := by
  induction hh using Nat.decreasingInduction with
  | self =>
    rw [segment_top,travelUp_self]
    change (∫ u, F (u J) ∂Measure.dirac (put J (fun _ => 1) U)) = F U
    simp [put]
  | of_succ i hi ih =>
    have hback : Envelope (probeBack H J i F) :=
      pulled _ hF (H.levels.blocks i 0).branches _
    let C := segment H hi
    letI := C.kernel U
    rw [segment_step H hi, travelUp_first H J hi]
    change (∫ u, F (u i) ∂(C.κ U).bind (move H J i)) = _
    rw [bind_integral _ hF]
    simp_rw [move_integral J _ hF]
    exact ih hback

theorem segment_lower (hi : i ≤ h) (hh : h ≤ J) (U : fields H J) :
    ((segment H (hi.trans hh)).κ U).map (fun u => u h) =
      ((segment H hh).κ U).map (fun u => u h) := by
  induction hi using Nat.decreasingInduction with
  | self => rfl
  | of_succ i hi ih =>
    have hii : i < h := hi
    have hij := hii.trans_le hh
    rw [segment_step H hij]
    exact (same_map (J := J) ((segment H hij).κ U) hii.ne).trans ih

theorem complete_integral (hh : h ≤ J) (U : fields H J) {F : fields H h → ℂ} (hF : Envelope F) :
    (∫ u, F (u h) ∂(complete H J).κ U) = travelUp H J hh F U := by
  have he : ((complete H J).κ U).map (fun u => u h) =
      ((segment H hh).κ U).map (fun u => u h) := segment_lower (Nat.zero_le h) hh U
  rw [← integral_map (measurable_pi_apply h).aemeasurable hF.meas.aestronglyMeasurable,
      he,integral_map (measurable_pi_apply h).aemeasurable hF.meas.aestronglyMeasurable]
  exact segment_integral hh U hF

#print axioms complete_integral
end Disk.Engine.Chain
