import NuitDisqueContrat
import NuitDisqueTrajectoire
import NuitHistoireTirage

/-!
The local law is evaluated from the actual descent kernel on an input
completed by identity links. Locality and independence remain to be
proved for this kernel at fixed gauge. The Wilson disintegration and the
averaging over all representatives of that gauge are exact.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4800000
set_option maxRecDepth 8192

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {s : Atlas} {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}

open scoped Classical in
def extend (n : Side) (v : View n.val 81) : Carre.Input n :=
  fun a e => if he : allowedEdge n.val e then v a ⟨e,he⟩ else 1

lemma extend_meas (n : Side) : Measurable (extend n) := by
  classical
  refine measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e => ?_
  by_cases he : allowedEdge n.val e
  · simp only [extend, dif_pos he]
    exact (measurable_pi_apply _).comp (measurable_pi_apply _)
  · simp only [extend, dif_neg he]
    exact measurable_const

lemma extend_project (n : Side) (v : View n.val 81) :
    project n.val 0 (extend n v) = v := by
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  funext a e
  rw [project_zero]
  simp [extend, e.property]

namespace Geometry
variable (G : Geometry s H J h B q)

def read (i : Tile) (u : Chain.State H) := G.coord i (u h)
lemma read_meas (i : Tile) : Measurable (G.read i) :=
  (G.mc i).comp (measurable_pi_apply _)

def kernel (v : View (H.S.side J 0).val 81) : Measure (Local s.Y s.V) :=
  ((Chain.complete H J).κ (Carre.fixed (H.S.side J 0) false
    (extend (H.S.side J 0) v))).map (G.read 0)

lemma kernel_meas : Measurable G.kernel := by
  let n := H.S.side J 0
  exact (Measure.measurable_map _ (G.read_meas 0)).comp
    ((Chain.complete H J).meas.comp ((Carre.fixed_meas n false).comp (extend_meas n)))

lemma kernel_law (v : View (H.S.side J 0).val 81) : IsProbabilityMeasure (G.kernel v) := by
  letI := (Chain.complete H J).kernel
  constructor
  rw [kernel, Measure.map_apply (G.read_meas 0) MeasurableSet.univ,
    Set.preimage_univ, measure_univ]

/-- At every fixed fine field and quotient representative the four
coarse tile vectors sample disjoint cones. Each kernel argument is the
actual fine view, including the orientation of its edges. -/
def Locality (hn : 2 ≤ (H.S.side J 0).val) : Prop :=
  let n := H.S.side J 0
  ∀ (E : Mark) (U : Carre.Input n) (i : Carre.Tag n (parity E)),
    Measure.map (observe G.coord (fun u : Chain.State H => u h) E)
      ((Chain.complete H J).κ (Carre.rebuild n hn (parity E) i U)) =
        Measure.pi (fun t : ↥E => G.kernel (project n.val t U))

def sampling (hn : 2 ≤ (H.S.side J 0).val) (hl : G.Locality hn) :
    G.Sampling (Chain.complete H J).path := by
  let C := Chain.complete H J
  let n := H.S.side J 0
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  have hm (E : Mark) : Measurable (observe G.coord (fun u : Chain.State H => u h) E) :=
    measurable_pi_lambda _ fun t => G.read_meas t
  refine {
    kernel := G.kernel
    sample := Carre.draws n hn C.κ
    law := G.kernel_law
    average := ?_
    meas := G.md true
    inputs := hm
    conditional := ?_
    independent := ?_ }
  · intro g hg
    let K : ProbabilityTheory.Kernel (View n.val 81) (Local s.Y s.V) :=
      ⟨G.kernel,G.kernel_meas⟩
    exact (hg.stronglyMeasurable.integral_kernel (κ := K)).measurable
  · intro b g hg
    exact Carre.conditional n hn (H.β J 0 J) C.κ C.meas
      (ν := C.ν) (SJ := fun b => C.path.event (target b) J)
      (fun a => C.restrict (tags H J a) (sec_meas (fibers Om) (target a))) b g hg
  · intro E U
    exact Carre.draws_map n hn C.κ C.meas (parity E) U _ (hm E) _ (hl E U)

lemma experiment (ht : G.Typical) (hn : 2 ≤ (H.S.side J 0).val)
    (hl : G.Locality hn) : Experiment H J h B q :=
  ⟨s,G,ht,Chain.State H,inferInstance,_,(Chain.complete H J).prob,
    (Chain.complete H J).path,⟨G.sampling hn hl⟩⟩

#print axioms experiment
end Geometry
end Disk.Engine
