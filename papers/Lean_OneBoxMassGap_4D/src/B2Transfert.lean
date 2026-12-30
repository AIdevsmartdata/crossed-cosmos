/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Fini
import B2QuadLim
import YM.Slice.Calendar

noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

def slack (C : Family G) (m : ℝ) (p : ℕ) :=
  Real.exp (-m * ((C.S.period p).val : ℝ))

def cost (C : Family G) (m : ℝ) (p : ℕ) := 3 * slack C m p / 8

def rhs (q e v r : ℝ) := (q+2*e)*v + Real.sqrt (e*r)

lemma integral_limit {u v w : ℕ → ℕ → ℝ} {a b k m q : ℝ}
    (hm : 0 < m) (hu : Rows f u a) (hv : Rows f v b) (hw : Rows f w k)
    (hf : ∃ᶠ i in atTop, ∃ᶠ j in atTop,
      u (f.mesh j) (f.per i) ≤ rhs q (cost C m (f.per i))
       (v (f.mesh j) (f.per i)) (w (f.mesh j) (f.per i))) :
    a ≤ q*b := by
  obtain ⟨x,hx,hx'⟩ := hu
  obtain ⟨y,hy,hy'⟩ := hv
  obtain ⟨z,hz,hz'⟩ := hw
  have he : Tendsto (fun i => cost C m (f.per i)) atTop (𝓝 0) := by
    have ht : Tendsto (fun k => ((C.S.period (f.per k)).val : ℝ)) atTop atTop :=
      tendsto_natCast_atTop_atTop.comp (C.S.period_strict.tendsto_atTop.comp f.per.cofinal)
    simpa [cost,slack,neg_mul,Function.comp_def] using
      ((Real.tendsto_exp_neg_atTop_nhds_zero.comp (ht.const_mul_atTop hm)).const_mul 3).div_const 8
  have ht : Tendsto (fun i => rhs q (cost C m (f.per i)) (y i) (z i)) atTop (𝓝 (q*b)) := by
    simpa [rhs,Function.comp_def] using ((((he.const_mul 2).const_add q).mul hy').add
      (Real.continuous_sqrt.continuousAt.tendsto.comp (he.mul hz')))
  by_contra! h
  obtain ⟨i,⟨hi,hxi,hyi,hzi⟩,hlt⟩ :=
    ((hf.and_eventually (hx.and (hy.and hz))).and_eventually (ht.eventually_lt hx' h)).exists
  have ht' : Tendsto (fun j => rhs q (cost C m (f.per i))
      (v (f.mesh j) (f.per i)) (w (f.mesh j) (f.per i))) atTop
      (𝓝 (rhs q (cost C m (f.per i)) (y i) (z i))) :=
    (hyi.const_mul _).add (Real.continuous_sqrt.continuousAt.tendsto.comp (hzi.const_mul _))
  obtain ⟨j,hj,hjl⟩ := (hi.and_eventually (ht'.eventually_lt hxi hlt)).exists
  exact hj.not_gt hjl

def StemControl (C : Family G) (f : Extraction.Order) (m : ℝ)
    (box : ℕ → ℕ → Prop) : Prop :=
  ∀ (Q : ProbeT C.book) (n : ℕ), ∃ K : Moment C.book, f.late fun j k => box j k →
    stemPair C Q n j k ≤ rhs (Real.exp (-m*n)) (cost C m k)
       (stemPair C Q 0 j k) (Moment.grid C K j k)

lemma decay_of_control {box : ℕ → ℕ → Prop} {m : ℝ}
    (makes : C.Makes) (hm : 0 < m) (H : f.Ordered C S) (hs : S.Hierarchy)
    (hb : Success f box) (h : StemControl C f m box) : Decay S m := by
  intro w
  refine ⟨cov (S.expect (joined w 0)) (S.expect w.val), fun n => ?_⟩
  obtain ⟨B,hB⟩ := Bulb.available w.val w.property
  have hB' : concentrates (w:=w) B := hB
  have ht := one_point hs.smooth (w:=w) B hB'
  have ht' := two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB'
  rw [mul_comm _ (Real.exp _), show -(n:ℝ)*m = -m*n by ring]
  refine le_of_tendsto_of_tendsto (cov_tendsto (ht' n) ht)
    ((cov_tendsto (ht' 0) ht).const_mul _) (Eventually.of_forall ?_)
  intro i
  let Q := lens (w:=w) B i
  obtain ⟨K,hK⟩ := h Q n
  refine (integral_limit (C:=C) hm
    (pair_rows H (twoProbes Q (pushTime Q n)) (oneProbe Q))
    (pair_rows H (twoProbes Q (pushTime Q 0)) (oneProbe Q)) (moment_rows H K) ?_)
  have ha := stem_late makes f Q n
  have hz := stem_late makes f Q 0
  unfold Success at hb
  unfold Extraction.Order.late at hK ha hz
  refine (hb.and_eventually (hK.and (ha.and hz))).mono fun k hk => ?_
  refine (hk.1.and_eventually (hk.2.1.and (hk.2.2.1.and hk.2.2.2))).mono fun j hj => ?_
  rw [hj.2.2.1,hj.2.2.2]
  exact hj.2.1 hj.1

#print axioms decay_of_control
end YM.OSGap
