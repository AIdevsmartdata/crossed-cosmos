/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import VersSpectre
import YM.Euclid.RPPeak
import YM.Extraction.Pairs

/-! Reduction from smeared lattice integrals to the OS spectral assertion.
No estimates of Wilson partition functions are assumed implicitly. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Extraction Table.Pairing
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

abbrev ProbeT (L : Register G) := Table.PastTest L timeAxis

def offset4 (d n : ℕ) : Points d := points fun _ => (n:ℝ) • basis timeAxis

theorem single_shift {d : ℕ} (n : ℕ) {x : Points d}
    (h : single x timeAxis) : single (x + offset4 d n) timeAxis := by
  constructor
  · intro i j e
    apply h.1
    change x i + (n:ℝ) • basis timeAxis = x j + (n:ℝ) • basis timeAxis at e
    exact add_right_cancel e
  intro i
  change 0 < x i timeAxis + ((n:ℝ) • basis timeAxis) timeAxis
  exact add_pos_of_pos_of_nonneg (h.2 i) (by simp)

def pushTime (Q : ProbeT L) (n : ℕ) : ProbeT L := by
  let d := offset4 Q.n n
  let g : Points Q.n → Points Q.n := fun x => x + (-d)
  have hc : ContDiff ℝ ∞ g := contDiff_id.add contDiff_const
  have hs : ∀ x ∈ tsupport (Q.f ∘ g), single x timeAxis := by
    intro x hx
    have hg : g x ∈ tsupport Q.f := tsupport_comp_subset_preimage Q.f hc.continuous hx
    simpa [g,d] using single_shift n (stays Q hg)
  exact ⟨Q.n, Q.v, ⟨Q.f ∘ g, Q.f.contDiff.comp hc,
    Q.f.hasCompactSupport.comp_homeomorph (Homeomorph.addRight (-d)),
    fun x hx => (hs x hx).1⟩, fun x hx => (hs x hx).2⟩

def oneProbe (Q : ProbeT L) : Sample L := ⟨Q.n,Q.v,Q.f⟩
def twoProbes (Q V : ProbeT L) : Sample L :=
  ⟨_, tied Q.v V.v timeAxis, withOther Q V⟩

lemma grid_one (Q : ProbeT C.book) (j p : ℕ) :
    Sample.grid C (oneProbe Q) j p =
      Wilson.moment (C.beta j p) (Banks.stem C Q j p) := by
  change Order.smears C j p Q.v Q.f = _
  unfold Order.smears Wilson.moment Banks.stem
  rw [integral_finsetSum _ (fun r _ => Wilson.continuous_integrable _ (Banks.elementary C Q r)),
      Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  unfold Banks.base Banks.weightValue
  rw [integral_const_mul, C.num, mul_assoc]

lemma grid_pair (H : C.Makes) (f : Extraction.Order) (Q V : ProbeT C.book) :
    f.late fun j p => Sample.grid C (twoProbes Q V) j p =
    Cells.form (C.beta j p) (Banks.plane C j p timeAxis)
      (Banks.stem C V j p) (Banks.stem C Q j p) := by
  have hv := (Order.fused f (fun w => C.sufficient w.1 Q.v)).mp (Order.witnesses Q.v f)
  unfold Order.late at *
  filter_upwards [hv,f.per.cofinal.eventually (reading C.S Q.f)] with k hk he
  filter_upwards [hk] with j hj
  exact Banks.at_cut C Q V hj he H

lemma carry_realize {d : ℕ} (v : Fin d → L.Token) (x : Points d) (n : ℕ) :
    realize v (x + offset4 d n) = carry (realize v x) ((n:ℝ) • basis timeAxis) := by
  simp [carry,realize,List.map_ofFn,Function.comp_def,offset4]

#print axioms YM.OSGap.grid_one
#print axioms YM.OSGap.grid_pair
#print axioms YM.OSGap.pushTime
end YM.OSGap
