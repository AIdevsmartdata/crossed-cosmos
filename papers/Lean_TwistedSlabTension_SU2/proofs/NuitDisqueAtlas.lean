import NuitDisque
import NuitDisqueLiaisons

/-!
Physical specialization of the model. Raw data are disk coordinates,
a collar filling, a two-chart Haar factorization, a truncated action,
a conditional law of the unmodified local readings, and a failure set
for the reference tests. No estimate on marked moments, sector change,
partition ratios, or gas errors is imposed on these data.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

structure Atlas where
  Y : Type
  V : Type
  R : Mark → Type
  mv : MeasurableSpace V
  ml : MeasurableSpace (Local Y V)
  mr : ∀ E, MeasurableSpace (R E)

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {Ω : Type} [MeasurableSpace Ω]

def Atlas.spaces (s : Atlas) (H : YM.RG.History G81) (h : ℕ)
    (Ω : Type) [MeasurableSpace Ω] : Spaces where
  Y := s.Y
  V := s.V
  X := fields H h
  Ω := Ω
  Flag := Support (H.S.side h 0)
  R := s.R
  mv := s.mv
  ml := s.ml
  mx := inferInstance
  mw := inferInstance
  mr := s.mr

structure Geometry (s : Atlas) (H : YM.RG.History G81) (J h : ℕ) (B q : ℝ) where
  D : Core s.Y s.V
  ε : ℝ
  fill : D.Filling B 81 ε
  coord : Tile → fields H h → Local s.Y s.V
  mc : ∀ i, Measurable (coord i)
  md : ∀ a, Measurable (D.localValue a)
  cut : fields H h → ℝ
  mkcut : Measurable cut
  trunc : ∀ z, |act H J h z - cut z| ≤ q
  charts : ∀ E, Charts D (dx H h) (tags H h) coord cut (bad (rep H J h)) E (s.R E)

variable {s : Atlas} {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}
    {ν : Measure Ω}

namespace Geometry
variable (G : Geometry s H J h B q)

lemma meas (a : Bool) (i : Tile) : Measurable (readAt G.D G.coord a i) :=
  (G.md a).comp (G.mc i)

def fails : Set (fields H h) :=
  tags H h false ∩ {z | ¬ (bad (rep H J h) z = ∅ ∧
    ∀ i, readAt G.D G.coord false i z = 1)}

/-- This is a relative error only on the ordinary, unmodified sector.
It involves one event for all four tight tests. -/
def Typical : Prop :=
    (∫ U in G.fails, (rep H J h).eval U ∂dx H h) / gasZ81 H J ≤ gasP81 H J 0 0 * (q/2)

lemma fails_meas : MeasurableSet G.fails := by
  have ht : MeasurableSet (tags H h false) := sec_meas (fibers Om) (target false)
  have he : MeasurableSet {z | ∀ i, readAt G.D G.coord false i z = 1} := by
    rw [Set.setOf_forall]
    exact MeasurableSet.iInter fun i => measurableSet_eq_fun (G.meas false i) measurable_const
  exact ht.inter (((RG.flags_measurable_eq _ _).inter he).compl)

def Sampling (P : PathLaw ν H J) :=
  let n := H.S.side J 0
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  Draws n.val (H.β J 0 J / 81) (gasP81 H J 0 0) G.D ν
    (fun b => P.event (target b) J) G.coord (P.u h)

lemma clean [IsProbabilityMeasure ν] (P : PathLaw ν H J)
    (hs : H.Selected) (hh : h ≤ J) (ht : G.Typical)
    {η : ℝ} (hd : Disagreement ν (fun b => P.event (target b) J)
      (fun b => P.event (target b) h) η)
    (he : η ≤ gasP81 H J 0 0 * (q/2)) (E : Mark) :
    (∫ z in tags H h false, physical G.D G.coord (act H J h) E false
      (clear ∅ ∘ bad (rep H J h)) z ∂dx H h) ∈
      Set.Icc (gasP81 H J 0 0 * (1-q)) (gasP81 H J 0 0 * (1+q)) := by
  rw [← P.clean_eq hs hh G.fill G.meas E]
  have hc : RG.Envelope (cleanTest G.D G.coord (bad (rep H J h)) ∅ E) :=
    (flagEnv (rep H J h) (clear ∅)).mul (valuesEnv G.fill G.meas false E)
  have hi : Integrable (fun ω => cleanTest G.D G.coord (bad (rep H J h)) ∅ E
      (P.u h ω)) ν := by
    obtain ⟨C,hC⟩ := hc.cost
    exact Integrable.of_bound (hc.meas.comp (P.meas h)).aestronglyMeasurable C
      (Eventually.of_forall fun ω => hC _)
  refine typical_integral hd P.fine_ref hi (fun ω => clean_range _ _ _ _ _ _)
    (P.meas h G.fails_meas) ?_ ?_
  · rw [P.marginal hs h hh _ G.fails_meas]
    unfold Typical at ht
    linarith only [ht, he]
  · intro ω hw hω
    have hg : bad (rep H J h) (P.u h ω) = ∅ ∧
        ∀ i, readAt G.D G.coord false i (P.u h ω) = 1 := by
      by_contra hn
      exact hω ⟨hw,hn⟩
    simp only [cleanTest, clear, hg.1, if_true, one_mul]
    exact Finset.prod_eq_one fun i _ => hg.2 i

#print axioms clean
end Geometry
end Disk.Engine
