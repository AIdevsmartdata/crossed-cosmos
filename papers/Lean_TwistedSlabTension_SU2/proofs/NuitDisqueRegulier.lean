import NuitDisqueMoteur
import NuitDisqueReference

/-!
The actual engine supplies boundedness of the uncut action and
measurability of every flag event. Only the raw readings, the local
coordinates and the cut action need to be measurable at the disk.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {X Y V : Type*} [MeasurableSpace X] [MeasurableSpace V]
variable {G : Gauge} {n : Side}

lemma flagEnv (Q : Rep G n) (ψ : Support n → ℝ) :
    RG.Envelope (fun U => ψ (bad Q U)) := by
  classical
  let f := fun b : Support n => fun U : Config G n => if bad Q U = b then ψ b else 0
  have he : (fun U => ψ (bad Q U)) = fun U => ∑ b, f b U := by
    funext U
    simp [f]
  rw [he]
  exact RG.Envelope.sum _ f fun b =>
    RG.Envelope.piece (RG.flags_measurable_eq _ _) (RG.Envelope.const _) (RG.Envelope.const _)

lemma prodEnv (f : Tile → X → ℝ) (hf : ∀ i, RG.Envelope (f i)) (E : Mark) :
    RG.Envelope (prodOn f E) := by
  classical
  induction E using Finset.induction_on with
  | empty =>
    rw [show prodOn f ∅ = fun _ => 1 by funext U; simp [prodOn]]
    exact RG.Envelope.const _
  | insert i E hi ih =>
    have he : prodOn f (insert i E) = fun z => f i z * prodOn f E z := by
      funext z; simp [prodOn, hi]
    rw [he]
    exact (hf i).mul ih

variable {D : Core Y V} {B ε : ℝ} {atx : Tile → X → Local Y V}

lemma valuesEnv (h : D.Filling B 81 ε)
    (hm : ∀ a i, Measurable (readAt D atx a i)) (a : Bool) (E : Mark) :
    RG.Envelope (prodOn (readAt D atx a) E) := by
  refine prodEnv _ (fun i => ⟨hm a i,?_⟩) E
  cases a
  · exact ⟨1, fun U => by
      rw [readAt, Real.norm_eq_abs, abs_of_nonneg (D.local_test _).1]
      exact (D.local_test _).2⟩
  · exact ⟨Real.exp (46*81*B), fun U => by
      rw [readAt, Real.norm_eq_abs, abs_of_nonneg (D.local_bound h _).1]
      exact (D.local_bound h _).2⟩

lemma cutEnv {act cut : X → ℝ} {q : ℝ} (ha : RG.Envelope act)
    (hc : Measurable cut) (ht : ∀ z, |act z - cut z| ≤ q) :
    RG.Envelope cut := by
  obtain ⟨C,hC⟩ := ha.cost
  refine ⟨hc, q+C, fun z => ?_⟩
  rw [Real.norm_eq_abs]
  have hl := hC z
  rw [Real.norm_eq_abs] at hl
  have ht' := abs_le.mp (ht z)
  have hl' := abs_le.mp hl
  exact abs_le.mpr ⟨by linarith, by linarith⟩

variable {coord : Tile → Config G n → Local Y V} {Q : Rep G n}
    {σ C Λ δ w Z q : ℝ} {cut : Config G n → ℝ}

lemma regular_inputs (h : D.Filling B 81 ε) (hq : Q.Lawful σ C Λ δ w)
    (hm : ∀ a i, Measurable (readAt D coord a i)) (hc : Measurable cut)
    (ht : ∀ z, |regular Q Z z - cut z| ≤ q)
    (hd : Integrable (badMass (regular Q Z) (bad Q) ∅ (sharp Q)) (prior G n)) (E : Mark) :
    Regular D (prior G n) coord (regular Q Z) cut (Q.activities.gas Q.p)
      (bad Q) ∅ (sharp Q) E := by
  letI : IsProbabilityMeasure (prior G n) := by unfold prior; infer_instance
  have ha : RG.Envelope (regular Q Z) := by
    unfold regular
    simp_rw [sub_eq_add_neg]
    exact (RG.Envelope.const _).add (Q.exponentEnv hq).neg
  have hg : RG.Envelope (Q.activities.gas Q.p) :=
    ⟨Activities.gas_measurable hq.labels.forced, (Activities.gasSeries hq.labels).bound⟩
  refine ⟨fun a ψ _ => ?_, ?_, ?_, hd⟩
  · exact ((((cutEnv ha hc ht).neg.exp).mul (flagEnv Q ψ)).mul (valuesEnv h hm a E)).integrable _
  · exact ((ha.neg.exp.mul hg).mul (valuesEnv h hm true E)).integrable _
  · exact ((ha.neg.exp.mul (flagEnv Q (clear ∅))).mul (valuesEnv h hm false E)).integrable _

#print axioms regular_inputs
end Disk.Engine
