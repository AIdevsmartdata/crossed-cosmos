import NuitHistoireCones
import NuitHistoireOrientation

/-!
Physical sampling from disjoint cones and the unshifted reflection of
the disk coordinates. The assumptions are geometric support and symmetry
of the reading. No conditional probability identity is assumed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ} {ι X : Type*} [MeasurableSpace X]

namespace Chain
private lemma origin {c f : Side} (r : Ratio c f) : r.embed 0 = 0 := by
  exact map_zero r.root

theorem travelUp_env (J : ℕ) {F : fields H h → ℂ} (hF : RG.Envelope F) (hi : h ≤ i) :
    RG.Envelope (travelUp H J hi F) := by
  induction i, hi using Nat.le_induction with
  | base => rwa [travelUp_self]
  | succ i hi ih =>
    rw [travelUp_succ H J hi]
    exact pulled _ ih (H.levels.blocks i 0).branches _

theorem travelUp_pull (J : ℕ) (k : Signed) {F : fields H h → ℂ} (hF : RG.Envelope F)
    (hi : h ≤ i) :
    travelUp H J hi (F ∘ pull k 0) = travelUp H J hi F ∘ pull k 0 := by
  induction i, hi using Nat.le_induction with
  | base => simp
  | succ i hi ih =>
    rw [travelUp_succ H J hi,travelUp_succ H J hi,ih]
    have he := transfer_shift (H.levels.clock.op i 0) (travelUp_env J hF hi)
      (H.levels.blocks i 0).branches (H.β J 0 (i+1)) k 0
    rw [origin] at he
    exact he

namespace Cones
variable (C : Cones H h J ι) {f : ι → fields H h → X}

def pick {κ : Type*} (e : κ → ι) (he : Injective e) : Cones H h J κ where
  region j t := C.region j (e t)
  covers j h1 h2 t := C.covers j h1 h2 (e t)
  apart j h1 h2 _ _ ht := C.apart j h1 h2 (he.ne ht)

variable {C}

theorem Reads.pick {κ : Type*} (hr : C.Reads f) (e : κ → ι) (he : Injective e) :
    (C.pick e he).Reads (f ∘ e) :=
  ⟨fun t => hr.measurable (e t), fun t _ hA => hr.inside (e t) hA⟩

theorem Reads.change (hr : C.Reads f) (hh : h ≤ J) (t r : ι) (k : Signed)
    (hs : ∀ A : Set X, MeasurableSet A → test (f t) A = test (f r) A ∘ pull k 0)
    (U V : fields H J) (g : Site (H.S.side J 0) → G81.El)
    (ha : Agrees (C.region J r) (pull k 0 U) V) :
    ((complete H J).κ (gauge g U)).map (fun u => f t (u h)) =
    ((complete H J).κ V).map (fun u => f r (u h)) := by
  ext A hA
  have hμ (W : fields H J) (i : ι) : IsProbabilityMeasure
      (((complete H J).κ W).map (fun u => f i (u h))) := by
    letI := (complete H J).kernel W
    constructor
    have hm : Measurable (fun u : State H => f i (u h)) :=
      (hr.measurable i).comp (measurable_pi_apply h)
    rw [Measure.map_apply hm MeasurableSet.univ, Set.preimage_univ,measure_univ]
  have he := hs A hA
  apply (ENNReal.toReal_eq_toReal_iff' (measure_ne_top _ _) (measure_ne_top _ _)).mp
  apply Complex.ofReal_injective
  change (((_ : Measure X).real A : ℝ) : ℂ) = ((_ : Measure X).real A : ℂ)
  rw [read_one hh _ _ (hr.measurable t) hA,read_one hh _ _ (hr.measurable r) hA,
    (C.propagate (hr.inside t hA) hh le_rfl).gauge, he,
    travelUp_pull J k (borel_bounded (hr.inside r hA))]
  exact (C.propagate (hr.inside r hA) hh le_rfl).localSites _ _ ha

end Cones
end Chain

open Disk.Wilson
attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {s : Atlas} {B q : ℝ}
namespace Geometry
variable (G : Geometry s H J h B q)

structure Footprint where
  cones : Chain.Cones H h J Tile
  readings : cones.Reads G.coord
  symmetry : ∀ t (A : Set (Local s.Y s.V)), MeasurableSet A →
    Chain.Cones.test (G.coord t) A =
      Chain.Cones.test (G.coord 0) A ∘ pull (Carre.mirror t) 0
  cut : cones.region J 0 ⊆ Carre.zone (H.S.side J 0)

def centered (v : View (H.S.side J 0).val 81) : Measure (Local s.Y s.V) :=
  ((Chain.complete H J).κ (Carre.recenter (Carre.fixed (H.S.side J 0) false
    (extend (H.S.side J 0) v)))).map (G.read 0)

theorem centered_meas : Measurable G.centered := by
  let n := H.S.side J 0
  exact (Measure.measurable_map _ (G.read_meas 0)).comp
    ((Chain.complete H J).meas.comp ((Carre.recenter_meas n).comp
      ((Carre.fixed_meas n false).comp (extend_meas n))))

theorem centered_law (v : View (H.S.side J 0).val 81) :
    IsProbabilityMeasure (G.centered v) := by
  letI := (Chain.complete H J).kernel
  constructor
  rw [centered, Measure.map_apply (G.read_meas 0) MeasurableSet.univ,
      Set.preimage_univ,measure_univ]

private lemma shift_gauge {n : Side} (g : Site n → G81.El) (U : Carre.Fine n) :
    Carre.recenter (gauge g U) =
      gauge (fun y => g (y + Carre.offset n)) (Carre.recenter U) := by
  funext e
  simp only [Carre.recenter,Lattice.translate,Lattice.gauge]
  rw [add_right_comm]

variable {G}

theorem Footprint.disjointLaw (D : G.Footprint) (hh : h ≤ J)
    (hn : 2 ≤ (H.S.side J 0).val) (E : Mark) (U : Carre.Input (H.S.side J 0))
    (i : Carre.Tag (H.S.side J 0) (parity E)) :
    let n := H.S.side J 0
    Measure.map (observe G.coord (fun u : Chain.State H => u h) E)
       ((Chain.complete H J).κ (Carre.recenter (Carre.rebuild n hn (parity E) i U))) =
       Measure.pi (fun t : ↥E => G.centered (project n.val t U)) := by
  let n := H.S.side J 0
  let b := parity E
  let W := Carre.recenter (Carre.fixed n b U)
  let g := fun y => Carre.fiberGauge n hn b i (y + Carre.offset n)
  dsimp only [Carre.rebuild]
  rw [shift_gauge]
  refine ((D.readings.pick (fun t : ↥E => t.val) Subtype.val_injective).joint
    hh (gauge g W)).trans ?_
  congr 1
  funext t
  exact D.readings.change hh t.val 0 (Carre.mirror t.val) (D.symmetry t.val) W
    (Carre.recenter (Carre.fixed n false (extend n (project n.val t U)))) g
    (fun e h1 h2 => Carre.agrees_project t.val b U e (D.cut h1) (D.cut h2))

def Footprint.sampling (D : G.Footprint) (hh : h ≤ J) (hn : 2 ≤ (H.S.side J 0).val) :
    G.Sampling (Chain.complete H J).path := by
  let C := Chain.complete H J
  let n := H.S.side J 0
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  let k := C.κ ∘ Carre.recenter
  have hk : Measurable k := C.meas.comp (Carre.recenter_meas n)
  have hm (E : Mark) : Measurable (observe G.coord (fun u : Chain.State H => u h) E) :=
    measurable_pi_lambda _ fun t => G.read_meas t
  refine {
    kernel := G.centered
    sample := Carre.draws n hn k
    law := G.centered_law
    average := ?_
    meas := G.md true
    inputs := hm
    conditional := ?_
    independent := ?_ }
  · intro g hg
    let K : ProbabilityTheory.Kernel (View n.val 81) (Local s.Y s.V) :=
      ⟨G.centered,G.centered_meas⟩
    exact (hg.stronglyMeasurable.integral_kernel (κ := K)).measurable
  · intro b g hg
    exact Carre.conditional n hn (H.β J 0 J) k hk
      (ν := C.ν) (SJ := fun b => C.path.event (target b) J)
      (fun a => (C.restrict (tags H J a) (sec_meas (fibers Om) (target a))).trans
        (Carre.bind_recenter n _ a C.κ C.meas)) b g hg
  · intro E U
    exact Carre.draws_map n hn k hk (parity E) U _ (hm E) _ (D.disjointLaw hh hn E U)

theorem Footprint.experiment (D : G.Footprint) (hh : h ≤ J) (hn : 2 ≤ (H.S.side J 0).val)
    (ht : G.Typical) : Experiment H J h B q :=
  ⟨s,G,ht,Chain.State H,inferInstance,_,(Chain.complete H J).prob,
    (Chain.complete H J).path,⟨D.sampling hh hn⟩⟩

#print axioms Footprint.experiment
end Geometry
end Disk.Engine
