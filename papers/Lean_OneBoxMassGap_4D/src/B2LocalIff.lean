/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalRetour

/-! Conditional, with exact rate and no loss at the endpoint.
At a prescribed error, the smoothing radius may be taken arbitrarily
small. The outer limit is always that of the smoothing radius, followed
inward by period, mesh and finally positive matrix quadrature. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option maxRecDepth 8192
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book} {m : ℝ}

/-- The error can depend on the future word, and all later choices can
depend on the error. The common parameter m cannot depend on the word. -/
def LocalTest (C : Family G) (f : Extraction.Order) (m : ℝ) :=
  ∀ w : Future C.book timeAxis, ∃ B : Bumps w, concentrates (w:=w) B ∧
    ∀ ε : ℝ, 0 < ε → ∀ R : ℕ, ∃ᶠ i in atTop, ∃ᶠ p in atTop, ∃ᶠ j in atTop,
      LocalReading C (lens (w:=w) B i) R (f.mesh j) (f.per p) (Real.exp (-m)) ε

def LocalAll (C : Family G) (f : Extraction.Order) (m : ℝ) :=
  ∀ w : Future C.book timeAxis, ∀ B : Bumps w, concentrates (w:=w) B →
    ∀ ε : ℝ, 0 < ε → ∀ R : ℕ, ∀ᶠ i in atTop,
      f.late fun j p => LocalReading C (lens (w:=w) B i) R j p (Real.exp (-m)) ε

theorem LocalAll.test (h : LocalAll C f m) : LocalTest C f m := by
  intro w
  obtain ⟨B,hB⟩ := Bulb.available w.val w.property
  refine ⟨B,hB,?_⟩
  intro ε hε R
  apply Eventually.frequently
  filter_upwards [h w B hB ε hε R] with i hi
  unfold Extraction.Order.late at hi
  exact hi.frequently.mono fun _ h' => h'.frequently

theorem all_of_decay (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    (h : Decay S m) : LocalAll C f m := by
  intro w B hB ε hε R
  obtain ⟨K,hK⟩ := h w
  let q := Real.exp (-m)
  have hq : 0 < q := Real.exp_pos _
  obtain ⟨n,hn⟩ := exists_nat_gt (K*q/ε)
  have hh : K * q^(n+1) < ((n:ℝ)+1) * q^n * ε := by
    have e := mul_lt_mul_of_pos_right ((div_lt_iff₀ hε).mp hn) (pow_pos hq n)
    rw [pow_succ]
    linarith only [e,mul_pos (pow_pos hq n) hε]
  have he : cov (S.expect (joined w (n+1))) (S.expect w.val) <
      ((n:ℝ)+1) * q^n * ε := by
    have h' := hK (n+1)
    rw [show -((↑(n+1 : ℕ)):ℝ)*m = (↑(n+1:ℕ):ℝ)*(-m) by ring,Real.exp_nat_mul] at h'
    exact h'.trans_lt hh
  have ht := cov_tendsto
    (two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB (n+1))
    (one_point hs.smooth (w:=w) B hB)
  filter_upwards [ht.eventually (gt_mem_nhds he)] with i hi
  exact eventual_reading makes H hq _ R n hi

open private YM.OSGap.grid_visible from B2LocalFinal


private def penalty (q z ε b k : ℝ) : ℝ := q*b + z * Real.sqrt (ε*k)

private lemma limit_penalty {u v w : ℕ → ℝ} {a b k q z ε : ℝ}
    (hu : Tendsto u atTop (𝓝 a)) (hv : Tendsto v atTop (𝓝 b))
    (hw : Tendsto w atTop (𝓝 k))
    (hf : ∃ᶠ i in atTop, u i ≤ penalty q z ε (v i) (w i)) :
    a ≤ penalty q z ε b k := by
  have ht := (hv.const_mul q).add ((Real.continuous_sqrt.continuousAt.tendsto.comp
    (hw.const_mul ε)).const_mul z)
  by_contra! h
  obtain ⟨i,hi,hlt⟩ := (hf.and_eventually (ht.eventually_lt hu h)).exists
  exact hi.not_gt hlt

private lemma rows_penalty {u v w : ℕ → ℕ → ℝ} {a b k q z ε : ℝ}
    (hu : Rows f u a) (hv : Rows f v b) (hw : Rows f w k)
    (hf : ∃ᶠ i in atTop, ∃ᶠ j in atTop,
      u (f.mesh j) (f.per i) ≤ penalty q z ε
        (v (f.mesh j) (f.per i)) (w (f.mesh j) (f.per i))) :
    a ≤ penalty q z ε b k := by
  obtain ⟨x,hx,hx'⟩ := hu
  obtain ⟨y,hy,hy'⟩ := hv
  obtain ⟨r,hr,hr'⟩ := hw
  refine limit_penalty hx' hy' hr' ?_
  refine (hf.and_eventually (hx.and (hy.and hr))).mono ?_
  rintro i ⟨hi,hxi,hyi,hri⟩
  exact limit_penalty hxi hyi hri hi


private lemma cancel_penalty {a b k q z : ℝ}
    (h : ∀ ε : ℝ, 0 < ε → a ≤ penalty q z ε b k) : a ≤ q*b := by
  have he : Tendsto (fun ε : ℝ => penalty q z ε b k) (𝓝[>] 0) (𝓝 (q*b)) := by
    have hh : Tendsto (fun ε : ℝ => ε) (𝓝[>] 0) (𝓝 0) := nhdsWithin_le_nhds
    simpa [Function.comp_def,penalty] using (((Real.continuous_sqrt.continuousAt.tendsto.comp
      (hh.mul_const k)).const_mul z).const_add (q*b))
  refine le_of_tendsto_of_tendsto tendsto_const_nhds he ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact h ε hε

theorem decay_of_test (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    (h : LocalTest C f m) : Decay S m := by
  intro w
  refine ⟨cov (S.expect (joined w 0)) (S.expect w.val), fun t => ?_⟩
  let q := Real.exp (-m)
  obtain ⟨B,hB,hW⟩ := h w
  have ht := one_point hs.smooth (w:=w) B hB
  have hc (u : ℕ) := cov_tendsto (two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB u) ht
  rw [mul_comm _ (Real.exp _), show -(t:ℝ)*m = (t:ℝ)*(-m) by ring,Real.exp_nat_mul]
  change cov (S.expect (joined w t)) (S.expect w.val) ≤
    q^t * cov (S.expect (joined w 0)) (S.expect w.val)
  cases t with
  | zero => simp
  | succ n =>
    refine cancel_penalty (z:=(n:ℝ)+1)
      (k:=cov (S.expect (joined w (2*n+1))) (S.expect w.val)) ?_
    intro ε hε
    refine limit_penalty (hc (n+1)) (hc 0) (hc (2*n+1)) ?_
    refine (hW ε hε (2*n+1)).mono ?_
    intro i hi
    let Q := lens (w:=w) B i
    refine rows_penalty
      (pair_rows H (twoProbes Q (pushTime Q (n+1))) (oneProbe Q))
      (pair_rows H (twoProbes Q (pushTime Q 0)) (oneProbe Q))
      (pair_rows H (twoProbes Q (pushTime Q (2*n+1))) (oneProbe Q)) ?_
    have ha := stem_late makes f Q (n+1)
    have hz := stem_late makes f Q 0
    have he := stem_late makes f Q (2*n+1)
    have hd := f.per.cofinal.eventually
      (YM.OSGap.grid_visible C makes (ε:=ε) (Real.exp_pos (-m)).le Q n)
    unfold Extraction.Order.late at ha hz he
    refine (hi.and_eventually (ha.and (hz.and (he.and hd)))).mono ?_
    rintro p ⟨hp,h1,h0,h2,hb⟩
    refine (hp.and_eventually (h1.and (h0.and h2))).mono ?_
    rintro j ⟨hj,hj1,hj0,hj2⟩
    rw [hj1,hj0,hj2]
    exact hb _ hj

theorem local_iff_decay (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    (m : ℝ) : LocalTest C f m ↔ Decay S m :=
  ⟨decay_of_test makes H hs,fun h => (all_of_decay makes H hs h).test⟩

theorem all_iff_test (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    (m : ℝ) : LocalAll C f m ↔ LocalTest C f m :=
  ⟨LocalAll.test, fun h => all_of_decay makes H hs (decay_of_test makes H hs h)⟩

theorem spectrum_of_local_test (F : Final C f S) (makes : C.Makes) (hm : 0 < m)
    (H : (Extraction.Order.mk .full f.per).Ordered C S)
    (h : LocalTest C ⟨.full,f.per⟩ m) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 :=
  spectral F hm (decay_of_test makes H F.room.kernel h)

#print axioms local_iff_decay
#print axioms all_iff_test
#print axioms spectrum_of_local_test
end YM.OSGap
