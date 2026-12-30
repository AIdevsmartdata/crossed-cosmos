import NuitDisqueRegulier
import NuitDisqueMarginale
import NuitDisqueChangement
import NuitDisqueLecture
import NuitDisqueCouple
import NuitHistoireDepliage

/-!
The two physical sectors on one and the same chain. All expectations
below use the uncut representative and the actual Haar measure, with
Wilson partition gasZ81 in the Radon-Nikodym derivative.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {H : YM.RG.History G81} {h J : ℕ}

def target (b : Bool) : Target := {fun i => cls Om (Carre.holo b i)}
abbrev tags (H : YM.RG.History G81) (h : ℕ) (b : Bool) :=
  Sec (proj Om) (H.S.side h 0) (target b)
abbrev dx (H : YM.RG.History G81) (h : ℕ) := YM.Wilson.prior G81 (H.S.side h 0)
abbrev rep (H : YM.RG.History G81) (J h : ℕ) := H.rep J 0 h
abbrev act (H : YM.RG.History G81) (J h : ℕ) := regular (rep H J h) (gasZ81 H J)
abbrev gas (H : YM.RG.History G81) (J h : ℕ) :=
  (rep H J h).activities.gas (rep H J h).p

structure GasAt (H : YM.RG.History G81) (h J : ℕ) (g : ℝ) : Prop where
  envelope : Disk.Envelope (bad (rep H J h)) ∅ (gas H J h) (sharp (rep H J h))
  dirty : Integrable (badMass (act H J h) (bad (rep H J h)) ∅ (sharp (rep H J h))) (dx H h)
  bound : (∫ U in tags H h false, badMass (act H J h) (bad (rep H J h))
    ∅ (sharp (rep H J h)) U ∂dx H h) ≤ gasP81 H J 0 0 * g

lemma gas_at (E : GasEngine H.levels H) (hh : h ≤ J) (hp : 0 < gasP81 H J 0 0) :
    GasAt H h J (maxGas81 E.N h J) := by
  let G := E.A.B.bake.make E.N.history
  have he : G = H := E.history
  have hg : GasAt G h J (maxGas81 E.N h J) := by
    obtain ⟨hl,hi,hb⟩ := gas_inputs E.N J h hh 0 0
      (show 0 < gasP81 G J 0 0 by rwa [he])
    exact ⟨hl,hi,hb⟩
  rwa [he] at hg

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    {Y V : Type*} [MeasurableSpace V]
    {coord : Tile → fields H h → Local Y V} {D : Core Y V} {B ε : ℝ}

namespace PathLaw
variable (P : PathLaw ν H J)

lemma fine_ref : ν.real (P.event (target false) J) = gasP81 H J 0 0 :=
  congrArg ENNReal.toReal (P.initial.measure_preimage
    (sec_meas (fibers Om) (target false)).nullMeasurableSet)

variable [IsProbabilityMeasure ν]

lemma probe_eq (hs : H.Selected) (hh : h ≤ J) (fill : D.Filling B 81 ε)
    (hm : ∀ a i, Measurable (readAt D coord a i)) (E : Mark) :
    (∫ ω in P.event (target (parity E)) h, probe D coord (P.u h) E ω ∂ν) =
    ∫ z in tags H h (parity E), physical D coord (act H J h) E true (gas H J h) z
      ∂dx H h := by
  refine (P.restricted hs h hh (sec_meas (fibers Om) (target (parity E))) _
    (valuesEnv fill hm true E).meas).trans ?_
  exact integral_congr_ae (Eventually.of_forall fun z =>
    congrArg (· * prodOn (readAt D coord true) E z) (regular_factor (rep H J h)
      (show 0 < gasZ81 H J from YM.Wilson.partition_pos _) z).symm)

lemma clean_eq (hs : H.Selected) (hh : h ≤ J) (fill : D.Filling B 81 ε)
    (hm : ∀ a i, Measurable (readAt D coord a i)) (E : Mark) :
    (∫ ω in P.event (target false) h, cleanTest D coord (bad (rep H J h)) ∅ E (P.u h ω) ∂ν) =
    ∫ z in tags H h false, physical D coord (act H J h) E false
      (clear ∅ ∘ bad (rep H J h)) z ∂dx H h := by
  have hc : RG.Envelope (cleanTest D coord (bad (rep H J h)) ∅ E) :=
    (flagEnv (rep H J h) (clear ∅)).mul (valuesEnv fill hm false E)
  refine (P.restricted hs h hh (sec_meas (fibers Om) (target false)) _ hc.meas).trans ?_
  apply integral_congr_ae
  refine Eventually.of_forall fun z => ?_
  have hZ : 0 < gasZ81 H J := YM.Wilson.partition_pos _
  change (rep H J h).eval z / gasZ81 H J * _ = _
  rw [← regular_factor (rep H J h) hZ z]
  by_cases hb : bad (rep H J h) z = ∅
  · have hg := (rep H J h).activities.gas_one (rep H J h).p hb
    simp [hg, cleanTest, physical, term, act, clear, hb]
  · simp [cleanTest, physical, term, act, clear, hb]

#print axioms fine_ref
#print axioms probe_eq
#print axioms clean_eq
end PathLaw
end Disk.Engine
