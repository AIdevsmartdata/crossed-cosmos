import NuitHistoireCoordonnees
import NuitGazSurjection

/-!
The base reading is a measurable observation of the original physical
field. Every finite-gauge representative of the untwisted sector passes
the discrete part of the test on each of the four physical tiles.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
variable {n : Side} {u t : ℝ}

lemma coord_zero (U : Carre.Fine n) : coord n 0 U = some (U,extract U) := by
  have hs : Carre.mirror 0 = 1 := by
    have h : (fun d => Disk.Wilson.rev 0 (axesPerm.symm d)) = (fun _ => false) := by
      funext d; fin_cases d <;> decide
    unfold Carre.mirror
    rw [h]
    rfl
  simp [coord,hs]

lemma test_compatible (hn : 12000 < n.val) {U : Carre.Fine n}
    (hU : U ∈ Sector n (Carre.holo false)) (i : Tile) :
    compatible (pull (Carre.mirror i) 0 U) := by
  obtain ⟨r,v,rfl⟩ := (assign (lower hn) ∅ false).onto (atLeastTwo hn) false U hU
  obtain ⟨g,hg⟩ := assembled_gauge hn false r v
  change compatible (pull _ _ (assembled hn false r v))
  rw [hg,Disk.Cut.pull_g]
  apply compatible_gauge
  refine ⟨fun _ => 1,fun e he => ?_⟩
  unfold plain
  rw [fixed_class hn _ _ _ e he]
  simp

def trial (n : Side) (i : Tile) : Finset (Face (Per n)) :=
  (tested n).image (Face.send (Carre.mirror i) 0)

lemma test_pass (hn : 12000 < n.val) {U : Carre.Fine n}
    (hU : U ∈ Sector n (Carre.holo false)) (i : Tile) :
    pass u (pull (Carre.mirror i) 0 U) ↔
      ∀ p ∈ trial n i, G81.chord (faceValue U p) ≤ u := by
  have hc := test_compatible hn hU i
  simp only [pass,hc,true_and,trial,Finset.forall_mem_image]
  exact forall_congr' fun p => forall_congr' fun _ => by
    rw [Face.send_price _ _ _ _ G81.chord G81.chord_inv (fun k g => G81.chord_conj g k)]

variable (A : Action n) (hn : 12000 < n.val) (hc : Central) (hut : u ≤ t)
include hn hc

lemma gauge_coord (g : Site n → G81.El) (U : Carre.Fine n) :
    (A.D u t hut).Same (coord n 0 (Lattice.gauge g U)) (coord n 0 U) := by
  rw [coord_zero,coord_zero]
  apply same_coord A (lower hn) hc u t hut (g := fun x => (g x)⁻¹)
  rw [fill_extract,undo]
  exact fun _ _ _ => rfl

lemma local_coord (U W : Carre.Fine n) (ha : Agrees (Chain.baseTile n) U W) :
    (A.D u t hut).Same (coord n 0 U) (coord n 0 W) := by
  rw [coord_zero,coord_zero]
  apply same_coord A (lower hn) hc u t hut (g := fun _ => 1)
  rw [fill_extract]
  intro e h1 h2
  simpa [Lattice.gauge] using ha e (body_base h1) (body_base h2)

lemma reflect_coord (i : Tile) (U : Carre.Fine n) :
    (A.D u t hut).Same (coord n i U) (coord n 0 (pull (Carre.mirror i) 0 U)) := by
  rw [coord_zero]
  unfold coord
  apply same_coord A (lower hn) hc u t hut (g := fun _ => 1)
  rw [fill_extract]
  intro e _ _
  simp [Lattice.gauge]

#print axioms reflect_coord
#print axioms test_pass
end Disk.Engine.Patch81
