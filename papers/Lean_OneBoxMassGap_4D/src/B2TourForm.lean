/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Tour
import B2Retour
import B2Paquets

noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {L : Register G} (C : Family G)

lemma return_shift (j p : ℕ) (B : Brick timeAxis G (C.side j p))
    (t : Per (C.side j p)) (U : Config G (C.side j p)) :
    B.reflect.value (-t-↑B.width) U =
      star (B.value t ((Banks.plane C j p timeAxis).pullC G U)) := by
  apply brick_return (Banks.plane C j p timeAxis) B t
  simp [level,Banks.plane,Kind.shift]

lemma mirror_symm (j p : ℕ) (B : Brick timeAxis G (C.side j p))
    (s : ℕ) (U : Config G (C.side j p)) :
    Tour.measure B s (-↑(2*B.width+s)) U =
      star (Tour.measure B s 0 ((Banks.plane C j p timeAxis).pullC G U)) := by
  let R := (Banks.plane C j p timeAxis).pullC G
  have h := return_shift C j p B (↑B.width+s) U
  have g : B.reflect.value 0 (R U) = star (B.value (-↑B.width) U) := by
    simpa [R] using return_shift C j p B (-↑B.width) (R U)
  unfold Tour.measure
  change _ = star (B.reflect.value 0 (R U) * _)
  rw [g,star_mul,star_star,zero_add,← h]
  congr 2 <;> push_cast <;> ring

lemma four_form (j p : ℕ) (B : Brick timeAxis G (C.side j p))
    (s : ℕ) (hs : 4*B.width+2*s ≤ (C.side j p).val) :
    let n := C.side j p
    let μ := Slice.trans n G timeAxis
    let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
    Quad.four μ T (B.pulse (C.beta j p)) n.val B.width s / Quad.round μ T n.val =
      (Cells.form (C.beta j p) (Banks.plane C j p timeAxis)
        (Tour.measure B s 0) (Tour.measure B s 0)).re := by
  dsimp only
  rw [Tour.four_eq B _ s (-↑(2*B.width+s)) hs,neg_add_cancel]
  unfold Cells.form
  simp_rw [mirror_symm C j p B]
  congr 2
  funext U
  exact mul_comm _ _

lemma pair_form (j p : ℕ) (B : Brick timeAxis G (C.side j p))
    (s : ℕ) (hs : 2*B.width+s ≤ (C.side j p).val) :
    let n := C.side j p
    let μ := Slice.trans n G timeAxis
    let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
    Quad.pair μ T (B.pulse (C.beta j p)) n.val B.width s / Quad.round μ T n.val =
      (Cells.form (C.beta j p) (Banks.plane C j p timeAxis)
        (B.value ↑s) (B.value 0)).re := by
  dsimp only
  rw [Tour.pair_eq B _ s (-↑B.width) hs]
  unfold Tour.measure Cells.form
  simp_rw [brick_reflect C j p B,neg_add_cancel,zero_add]
  congr 2
  funext U
  exact mul_comm _ _

#print axioms four_form
#print axioms pair_form
end YM.OSGap
