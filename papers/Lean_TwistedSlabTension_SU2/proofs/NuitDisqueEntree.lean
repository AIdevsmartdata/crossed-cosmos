import NuitDisqueHaar
import NuitDisqueEtiquette

/-!
A concrete coarse-sector cut from a permutation of all copy-links,
one local Haar symmetry at each link and the finite quotient label.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.Copies
open YM.Copies.Carre
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 2200

variable {A E I : Type} [Fintype A] [Fintype E] [Fintype I]

def exterior (n : Side) (A : Type) [Fintype A] :
    Measure (Fin (orbits Om n) × (A → S.El)) :=
  Measure.count.prod (Measure.pi fun _ => S.probHaar)

def coreHaar (I : Type) [Fintype I] : Measure (I → S.El) := Measure.pi fun _ => S.probHaar

def permuteCut (n : Side) (hn : 2 ≤ n.val) (b : Bool)
    (e : A ⊕ (E × I) ≃ Fin 81 × Lien (Disk.Wilson.Square n.val))
    (change : Fin 81 → Lien (Disk.Wilson.Square n.val) → S.El → S.El)
    (hc : ∀ k l, MeasurePreserving (change k l) S.probHaar S.probHaar) :
    Cut n b (exterior n A) (Measure.pi (fun _ : E => coreHaar I)) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  let j := Fintype.equivFinOfCardEq (card_tags n hn b)
  let α := Fin (orbits Om n)
  let B := α × (A → S.El)
  let C := E → I → S.El
  let label := fun r : B => j.symm r.1
  have he (i : Tag n b) (r : B) : label r = i ↔ r.1 = j i := j.symm_apply_eq
  have hmp := joinWires_pres e change hc
  refine {
    label := label
    slot := ?_
    links := fun p : B × C => joinWires e change (discard p)
    meas := hmp.measurable.comp ((measurable_snd.comp measurable_fst).prodMk measurable_snd)
    preserves := ?_ }
  · intro i
    simp_rw [he]
    exact measurable_fst (measurableSet_singleton _)
  · intro i
    simp_rw [he]
    exact hmp.comp (discard_pres (Measure.pi fun _ : A => S.probHaar)
      (Measure.pi fun _ : E => Measure.pi fun _ : I => S.probHaar) (j i))

#print axioms permuteCut
end Disk.Engine
