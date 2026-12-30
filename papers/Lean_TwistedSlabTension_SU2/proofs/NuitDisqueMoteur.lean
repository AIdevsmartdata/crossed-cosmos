import NuitDisqueGaz
import NuitGazContrat

/-!
Comparison in the actual 81-copy engine. The cut and uncut actions may
include the *same* constant log Z minus the vacuum term. Accordingly dx
is product Haar itself here. The flag majorant is defined on a finite
set, with value zero on unrealizable patterns.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Matrix.Norms.Frobenius BigOperators Classical
set_option maxRecDepth 8192
set_option maxHeartbeats 4200000

variable {G : Gauge} {n : Side}

def bad (Q : Rep G n) (U : Config G n) := flags Q.p.threshold U

def sharp (Q : Rep G n) (b : Support n) : ℝ :=
  if h : ∃ U, bad Q U = b then (sharpRep Q).activities.gas Q.p (Classical.choose h) else 0

def regular (Q : Rep G n) (Z : ℝ) (U : Config G n) := Real.log Z - Q.exponent U

lemma at_flags (Q : Rep G n) (U : Config G n) :
    sharp Q (bad Q U) = (sharpRep Q).activities.gas Q.p U := by
  have he : ∃ V, bad Q V = bad Q U := ⟨U, rfl⟩
  rw [sharp, dif_pos he]
  exact sharpK_flags Q.activities (p := Q.p) (Classical.choose_spec he)

lemma physical_envelope {Q : Rep G n} {σ C Λ δ w : ℝ} (h : Q.Lawful σ C Λ δ w)
    (hn : ∀ U, 0 ≤ Q.eval U) :
    Disk.Envelope (bad Q) ∅ (Q.activities.gas Q.p) (sharp Q) := by
  constructor
  · intro U
    exact nonneg_of_mul_nonneg_right (a := Real.exp (Q.exponent U)) (hn U) (Real.exp_pos _)
  · intro U hU
    exact Q.activities.gas_one Q.p hU
  · intro U _
    rw [at_flags]
    exact (le_abs_self _).trans (sharpRep_gas h (U := U) (V := U) rfl)

lemma regular_factor (Q : Rep G n) {Z : ℝ} (hZ : 0 < Z) (U : Config G n) :
    Real.exp (-regular Q Z U) * Q.activities.gas Q.p U = Q.eval U / Z := by
  rw [regular, neg_sub, Real.exp_sub, Real.exp_log hZ, Rep.eval]
  ring

lemma flagged_weight (Q : Rep G n) {Z : ℝ} (hZ : 0 < Z) :
    badMass (regular Q Z) (bad Q) ∅ (sharp Q) =
      {U | bad Q U = ∅}ᶜ.indicator (fun U => (sharpRep Q).eval U / Z) := by
  funext U
  by_cases hu : bad Q U = ∅
  · rw [Set.indicator_of_notMem (show U ∉ {U | bad Q U = ∅}ᶜ from not_not.mpr hu)]
    simp [badMass, Disk.flagged, hu]
  · rw [Set.indicator_of_mem (show U ∈ {U | bad Q U = ∅}ᶜ from hu)]
    simp only [badMass, Disk.flagged, if_neg hu, at_flags]
    exact regular_factor (sharpRep Q) hZ U

lemma flagged_integral (Q : Rep G n) {Z : ℝ} (hZ : 0 < Z)
    (S : Set (Config G n)) (μ : Measure (Config G n)) :
    (∫ U in S, badMass (regular Q Z) (bad Q) ∅ (sharp Q) U ∂μ) =
      (∫ U in S \ {U | bad Q U = ∅}, (sharpRep Q).eval U ∂μ) / Z := by
  have hm : MeasurableSet {U | bad Q U = ∅} := RG.flags_measurable_eq _ _
  rw [flagged_weight Q hZ, integral_indicator hm.compl, Measure.restrict_restrict hm.compl,
    Set.inter_comm, ← Set.sdiff_eq, integral_div]

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

/-- These are exactly the gas envelope and flagged-mass hypotheses of
the coarse comparison. The retained probability p is that of the fine
sector, and the denominator is the original Wilson partition function. -/
theorem gas_inputs (B : Org.Bolt A) (N h : ℕ) (cut : h ≤ N) (u v : Om) :
    let H := A.B.bake.make B.history
    let Q := B.history N 0 h
    let Z := gasZ81 H N
    let p := gasP81 H N u v
    0 < p →
    Disk.Envelope (bad Q) ∅ (Q.activities.gas Q.p) (sharp Q) ∧
    Integrable (badMass (regular Q Z) (bad Q) ∅ (sharp Q)) (prior G81 (A.B.a.S.side h 0)) ∧
    (∫ U in tag81 A u v h, badMass (regular Q Z) (bad Q) ∅ (sharp Q) U
      ∂prior G81 (A.B.a.S.side h 0)) ≤ p * TwistedSlab.maxGas81 B h N := by
  let H := A.B.bake.make B.history
  let Q := B.history N 0 h
  have hZ : 0 < gasZ81 H N := partition_pos _
  have act := ((B.sticks N 0).prices h (Nat.zero_le h) cut).1
  dsimp only
  intro hp
  letI : IsFiniteMeasure (prior G81 (A.B.a.S.side h 0)) := by unfold prior; infer_instance
  refine ⟨physical_envelope act.valid (eval_nonneg H B.choice N 0 h cut), ?_, ?_⟩
  · rw [flagged_weight Q hZ]
    exact (((sharpRep Q).envelope (sharpRep_lawful act.valid)).integrable _).div_const _
      |>.indicator (RG.flags_measurable_eq _ _).compl
  · rw [flagged_integral Q hZ]
    have eq : {U | bad Q U = ∅} = goodSites A 0 h := by
      unfold bad Q
      rw [act.point]
    rw [eq]
    exact TwistedSlab.flagged_le_maxGas81 B h N u v hp

#print axioms gas_inputs

end Disk.Engine
