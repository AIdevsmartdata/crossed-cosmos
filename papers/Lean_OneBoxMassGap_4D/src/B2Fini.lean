/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Lissage

/-! Spectral conclusion from an explicitly finite-lattice hypothesis. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

def stemPair (C : Family G) (Q : ProbeT C.book) (n j k : ℕ) :=
  cov (Cells.form (C.beta j k) (Banks.plane C j k timeAxis)
      (Banks.stem C (pushTime Q n) j k) (Banks.stem C Q j k))
    (Wilson.moment (C.beta j k) (Banks.stem C Q j k))

lemma stem_late (hm : C.Makes) (f : Extraction.Order) (Q : ProbeT C.book) (n : ℕ) :
    f.late fun j k => pairGrid C (twoProbes Q (pushTime Q n)) (oneProbe Q) j k =
      stemPair C Q n j k := by
  have hp := grid_pair hm f Q (pushTime Q n)
  unfold Extraction.Order.late at *
  filter_upwards [hp] with k hk
  filter_upwards [hk] with j hj
  rw [pairGrid,hj,grid_one,stemPair]

def Stems (C : Family G) (f : Extraction.Order) (m : ℝ)
    (box : ℕ → ℕ → Prop) : Prop :=
  ∀ (Q : ProbeT C.book) (n : ℕ), ∃ K : Moment C.book, f.late fun j k => box j k →
    Nonempty (Columns (stemPair C Q n j k) (stemPair C Q 0 j k)
      (Moment.grid C K j k) (defect C m k) (Real.exp (-(n:ℝ)*m)))

lemma decay_of_stems {box : ℕ → ℕ → Prop} {m : ℝ}
    (makes : C.Makes) (hm : 0 < m) (H : f.Ordered C S) (hs : S.Hierarchy)
    (hb : Success f box) (h : Stems C f m box) : Decay S m := by
  intro w
  refine ⟨cov (S.expect (joined w 0)) (S.expect w.val), fun n => ?_⟩
  obtain ⟨B,hB⟩ := Bulb.available w.val w.property
  have hB' : concentrates (w:=w) B := hB
  let q := Real.exp (-(n:ℝ)*m)
  have hq : q ≤ 1 := Real.exp_le_one_iff.mpr
    (mul_nonpos_of_nonpos_of_nonneg (by simp) hm.le)
  have ht := one_point hs.smooth (w:=w) B hB'
  have ht' := two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB'
  rw [mul_comm _ (Real.exp _)]
  refine le_of_tendsto_of_tendsto (cov_tendsto (ht' n) ht)
    ((cov_tendsto (ht' 0) ht).const_mul q) (Eventually.of_forall ?_)
  intro i
  let Q := lens (w:=w) B i
  obtain ⟨K,hK⟩ := h Q n
  refine (two_limits (C:=C) hm (Real.exp_pos _).le hq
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

theorem spectrum_of_stems {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes) (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b)
    (hs : ∀ᶠ i in atTop, ∃ᶠ j in atTop, Box C b j (o.per i))
    (h : Stems C ⟨.full,(o.refine g).per⟩ (mass b) (Box C b)) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band (mass b)) = 0 := by
  have hm : 0 < mass b := by unfold mass; positivity
  apply spectral F hm
  exact decay_of_stems makes hm H F.room.kernel (g.per.cofinal.eventually hs).frequently h

#print axioms decay_of_stems
#print axioms spectrum_of_stems
end YM.OSGap
