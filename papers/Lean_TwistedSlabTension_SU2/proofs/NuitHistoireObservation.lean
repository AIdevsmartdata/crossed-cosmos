import NuitHistoireRemplit
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 350000
set_option maxRecDepth 8192
variable {n : Side}

lemma extract_meas (n : Side) : Measurable (extract (n := n)) := by
  refine measurable_pi_lambda _ fun i => ?_
  have hu : Measurable (fun y : Carre.Fine n => y i.1.val) := measurable_pi_apply _
  have hv (p : YM.Copies.Part Om) :
      Measurable (fun y : Carre.Fine n => Carre.readLink (sectionAt i.1.val p) (y i.1.val) i.2) :=
    (measurable_pi_apply i.2).comp ((Carre.readLink_meas (sectionAt i.1.val p)).comp hu)
  unfold extract label
  exact via_parts (fun y : Carre.Fine n => y i.1.val) hu
    (fun p y => Carre.readLink (sectionAt i.1.val p) (y i.1.val) i.2) hv

def coord (n : Side) (i : Tile) (U : Carre.Fine n) : Local (Carre.Fine n) (V n) :=
  let W := pull (Carre.mirror i) 0 U
  some (W,extract W)

lemma measurable_some {X Y W : Type} [MeasurableSpace X] [MeasurableSpace Y]
    [MeasurableSpace W] (D : Core Y W) (hD : D.BorelData) (a : Bool)
    (f : X → Y) (g : Y → W) (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun x => D.localValue a (some (f x,g (f x)))) :=
  (hD.meas_value a).comp (hf.prodMk (hg.comp hf))

theorem observable (A : Action n) (u t : ℝ) (hut : u ≤ t) (a : Bool) (i : Tile) :
    Measurable (readAt (A.D u t hut) (coord n) a i) := by
  have hm : Measurable (fun U : Carre.Fine n => pull (Carre.mirror i) 0 U) :=
    (prior_pull (G := G81) _ _).measurable
  exact measurable_some (A.D u t hut) (A.borel u t hut) a (pull (Carre.mirror i) 0)
    extract hm (extract_meas n)

#print axioms observable
end Disk.Engine.Patch81
