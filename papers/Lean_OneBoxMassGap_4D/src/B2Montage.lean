/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Briques
import B2TourForm
import B2Centrage
import B2ProduitMoment

/-! The three measured identities on a Wilson torus. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
set_option maxHeartbeats 960000
set_option maxRecDepth 8192
variable {G : Gauge} {L : Register G} (C : Family G)

def Mirrors (Q A : ProbeT C.book) (d j p : ℕ) : Prop :=
  ∀ U : Config G (C.side j p), Banks.stem C A j p U =
    star (Banks.stem C Q j p ((Banks.plane C j p timeAxis).pullC G
      (translate (Time.offset timeAxis ((d*(C.S.denominator j).val : ℕ) :
        Per (C.side j p))) U)))

theorem measure_eq (Q A : ProbeT C.book) (d t j p : ℕ)
    (B : Brick timeAxis G (C.side j p)) (hb : B.width=d*(C.S.denominator j).val)
    (hv : stem0 C Q j p = B.value 0) (hm : Mirrors C Q A d j p)
    (ht : ∀ U : Config G (C.side j p), Banks.stem C Q j p
        (translate (Time.offset timeAxis (((d+t)*(C.S.denominator j).val : ℕ) :
          Per (C.side j p))) U) = Banks.stem C (pushTime Q (d+t)) j p U) :
    Tour.measure B (t*(C.S.denominator j).val) 0 =
      Spread.centered C A (pushTime Q (d+t)) j p
        (Wilson.moment (C.beta j p) (Banks.stem C Q j p)) := by
  funext U
  have hr : B.reflect.value 0 U = star (B.value 0
      ((Banks.plane C j p timeAxis).pullC G (translate
       (Time.offset timeAxis (↑B.width)) U))) := by
    rw [← brick_reflect C j p B, Time.translation,neg_add_cancel]
  unfold Tour.measure
  rw [hr,zero_add,brick_translate B (↑B.width+↑(t*(C.S.denominator j).val)) U,← hv,hb,← Nat.cast_add,← Nat.add_mul]
  unfold Spread.centered stem0
  rw [star_sub, hm U, ht U]

def hasMirror (C : Family G) (f : Extraction.Order) :=
  ∀ (Q : ProbeT C.book) (d : ℕ), fits Q d →
    ∃ A : ProbeT C.book, (∀ t, Before A (pushTime Q (d+t))) ∧ f.late (Mirrors C Q A d)

theorem brick_control (f : Extraction.Order) (hc : C.Makes) (hm : hasMirror C f) :
    BrickControl C f := by
  intro Q t
  obtain ⟨d,hd,fit⟩ := some_width C Q
  obtain ⟨A,hA,hM⟩ := hm Q d fit
  refine ⟨Spread.packet A (pushTime Q (d+t)) (hA t) Q,?_⟩
  have hk := four_product hc f A (pushTime Q (d+t)) (hA t) Q
  have hp := (C.S.period_strict.tendsto_atTop.comp f.per.cofinal).eventually
    (eventually_gt_atTop (4*d+2*t))
  unfold Extraction.Order.late at hM hk ⊢
  filter_upwards [hp,hM,hk,f.per.cofinal.eventually (stem_translate C Q (d+t)),
    f.per.cofinal.eventually (stem0_form C Q t),
    f.per.cofinal.eventually (stem0_form C Q 0)] with l hl hml hkl htl hf hz
  let p := f.per l
  change 4*d+2*t < (C.S.period p).val at hl
  filter_upwards [hml,hkl,f.mesh.cofinal.eventually (brick_exists C Q hd fit)] with i hi hki hbi
  let j := f.mesh i
  obtain ⟨B,hb,hv⟩ := hbi p (by omega)
  let s := t*(C.S.denominator j).val
  have hlen : 4*B.width+2*s ≤ (C.side j p).val := by
    rw [hb]
    change 4*(d*(C.S.denominator j).val)+2*(t*(C.S.denominator j).val) ≤
      (C.S.period p).val * (C.S.denominator j).val
    rw [← Nat.mul_assoc, ← Nat.mul_assoc, ← Nat.add_mul]
    exact Nat.mul_le_mul_right _ hl.le
  refine ⟨B,hlen,?_,?_,?_,?_⟩
  · apply Tour.centered
    · change B.width ≤ (C.side j p).val
      omega
    rw [← hv]
    exact stem0_mean C Q j p
  · have eq := pair_form C j p B s (by omega)
    rw [show B.value (↑s) = _ from funext (brick_translate B (↑s)),← hv] at eq
    exact eq.trans (hf j)
  · have eq := pair_form C j p B 0 (by omega)
    rw [show B.value (↑(0:ℕ)) = _ from funext (brick_translate B (↑(0:ℕ))),← hv] at eq
    simpa only [Nat.zero_mul] using eq.trans (by simpa only [Nat.zero_mul] using hz j)
  · have eq := four_form C j p B s hlen
    rw [measure_eq C Q A d t j p B hb hv hi (htl j)] at eq
    exact eq.trans hki.symm

#print axioms measure_eq
#print axioms brick_control
end YM.OSGap
