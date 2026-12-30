/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Briques
import B2Bornes
import B2BoxGeneral

noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {C : Family G} {S : Table C.book}

lemma beta_late (h : C.Makes) (f : Extraction.Order) :
    f.late fun j p => 0 ≤ C.beta j p := by
  unfold Extraction.Order.late
  refine Eventually.of_forall fun p => Eventually.of_forall fun j => ?_
  have hpair := (h.wilson.represents (f.mesh j) (f.per p) (f.mesh j) le_rfl).band
  change 0 ≤ C.path.β (f.mesh j) (f.per p) (f.mesh j)
  linarith only [hpair.1,hpair.2]

lemma bound_public (C : Family G) (b : ℕ) : BoxTrace C b := by
  intro j p h hp
  exact WilsonAll.closed_ratio G C h hp

def PublicBox (C : Family G) (o : Extraction.Order) (b : ℕ) :=
  ∀ᶠ i in atTop, ∃ᶠ j in atTop, Box C b j (o.per i)

theorem spectrum_of_public_bricks {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes)
    (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b) (hs : PublicBox C o b)
    (h : BrickControl C ⟨.full,(o.refine g).per⟩) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band (mass b)) = 0 :=
  spectrum_of_bricks F makes H hb hs (beta_late makes _) (bound_public C b)
    (@Quad.bornes) h

#print axioms beta_late
#print axioms bound_public
#print axioms spectrum_of_public_bricks
end YM.OSGap
