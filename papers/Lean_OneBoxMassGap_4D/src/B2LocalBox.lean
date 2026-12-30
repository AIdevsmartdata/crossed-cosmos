/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Final
import B2LocalIff

/-! A successful periodic box implies the one-step local criterion. The
reverse implication to the partition functions is not asserted. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction
open scoped NNReal Topology InnerProductSpace ContDiff
set_option autoImplicit false
set_option maxHeartbeats 1400000
variable {G : Gauge} {C : Family G} {S : Table C.book}

/-- If Ordered is already known for a fixed order, frequent periods suffice. -/
theorem local_all_of_success {f : Extraction.Order}
    (makes : C.Makes) (H : f.Ordered C S) (K : S.Hierarchy)
    {b : ℕ} (hb : 0 < b) (hs : Success f (Box C b)) :
    LocalAll C f (mass b) := by
  have hm : 0 < mass b := by unfold mass; positivity
  apply all_of_decay makes H K
  refine decay_of_control makes hm H K hs ?_
  intro Q t
  obtain ⟨A,hA⟩ := wilson_bricks makes f Q t
  refine ⟨A,?_⟩
  have hβ := beta_late makes f
  have hp := (C.S.period_strict.tendsto_atTop.comp f.per.cofinal).eventually
    (eventually_ge_atTop (32*b))
  unfold Extraction.Order.late at hA hβ ⊢
  filter_upwards [hp,hA,hβ] with p hlen hv hbp
  filter_upwards [hv,hbp] with j hj hβj
  intro hbox
  obtain ⟨B,hB⟩ := hj
  exact read_bound (@Quad.bornes) hm hβj (bound_public C b hbox hlen) hB

theorem local_all_of_public_box {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes)
    (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b) (hs : PublicBox C o b) :
    LocalAll C ⟨.full,(o.refine g).per⟩ (mass b) :=
  local_all_of_success makes H F.room.kernel hb (g.per.cofinal.eventually hs).frequently

theorem local_test_of_public_box {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes)
    (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b) (hs : PublicBox C o b) :
    LocalTest C ⟨.full,(o.refine g).per⟩ (mass b) :=
  (local_all_of_public_box F makes H hb hs).test

#print axioms local_all_of_success
#print axioms local_all_of_public_box
#print axioms local_test_of_public_box
end YM.OSGap

