/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalQuad
import B2Centrage
import B2TourForm

/-! Conditional gap from local transition weights at a single physical
spacing. VisibleTransitions is OPEN for the Wilson family of interest.
No global finite-volume gap or trace-ratio hypothesis appears here. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 8192
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

/-- Width R means enough room outside the insertion to make measurements
at any fixed distance. The brick may depend on R, not on the quadrature. -/
def LocalReading (C : Family G) (Q : ProbeT C.book) (R j p : ℕ) (q ε : ℝ) :=
  let n := C.side j p
  letI : @BorelSpace (Slice.Leaf G timeAxis n) (MetricSpace.toPseudoMetricSpace
    (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace
    (inferInstance : MeasurableSpace _) := Slice.instBorelSpaceLeaf _
  letI : @SecondCountableTopology (Slice.Leaf G timeAxis n)
    (MetricSpace.toPseudoMetricSpace (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace :=
    Slice.instSecondCountableTopologyLeaf _
  letI : @CompactSpace (Slice.Leaf G timeAxis n) (MetricSpace.toPseudoMetricSpace
    (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace :=
    (inferInstance : CompactSpace (Slice.Leaf G timeAxis n))
  let μ : Measure (Slice.Leaf G timeAxis n) := Slice.trans n G timeAxis
  let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
  let a := (C.S.denominator j).val
  ∃ B : Brick timeAxis G (C.side j p), 2*B.width + R*a < n.val ∧
    stem0 C Q j p = B.value 0 ∧
    Quad.Few μ T (B.pulse (C.beta j p)) n.val B.width a q ε

def LocalProbe (C : Family G) (f : Extraction.Order) (q : ℝ) (Q : ProbeT C.book) :=
  ∀ ε : ℝ, 0 < ε → ∀ R : ℕ, ∃ᶠ i in atTop, ∃ᶠ j in atTop,
    LocalReading C Q R (f.mesh j) (f.per i) q ε

/-- Only one family of smooth approximations per future word. Spacings,
tolerances, volumes and mesh indices need not be uniform in the word. -/
def VisibleTransitions (C : Family G) (f : Extraction.Order) (m : ℝ) :=
  ∀ w : Future C.book timeAxis, ∃ B : Bumps w, concentrates (w:=w) B ∧
    ∀ᶠ i in atTop, LocalProbe C f (Real.exp (-m)) (lens (w:=w) B i)

private lemma asymptotic_bound {u v w : ℕ → ℕ → ℝ} {a b k q z : ℝ}
    (hu : Rows f u a) (hv : Rows f v b) (hw : Rows f w k)
    (hf : ∀ ε : ℝ, 0 < ε → ∃ᶠ i in atTop, ∃ᶠ j in atTop,
      u (f.mesh j) (f.per i) ≤ q * v (f.mesh j) (f.per i) +
        z * Real.sqrt (ε*w (f.mesh j) (f.per i))) :
    a ≤ q*b := by
  obtain ⟨x,hx,hx'⟩ := hu
  obtain ⟨y,hy,hy'⟩ := hv
  obtain ⟨r,hr,hr'⟩ := hw
  have he : Tendsto (fun ε : ℝ => q*b + z * Real.sqrt (ε*k)) (𝓝[>] 0) (𝓝 (q*b)) := by
    have hh : Tendsto (fun ε : ℝ => ε) (𝓝[>] 0) (𝓝 0) := nhdsWithin_le_nhds
    simpa [Function.comp_def] using (((Real.continuous_sqrt.continuousAt.tendsto.comp
      (hh.mul_const k)).const_mul z).const_add (q*b))
  refine le_of_tendsto_of_tendsto tendsto_const_nhds he ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have ht := (hy'.const_mul q).add ((Real.continuous_sqrt.continuousAt.tendsto.comp
    (hr'.const_mul ε)).const_mul z)
  by_contra! h
  obtain ⟨i,⟨hi,hxi,hyi,hri⟩,hlt⟩ :=
    (((hf ε hε).and_eventually (hx.and (hy.and hr))).and_eventually (ht.eventually_lt hx' h)).exists
  have ht' := (hyi.const_mul q).add ((Real.continuous_sqrt.continuousAt.tendsto.comp
    (hri.const_mul ε)).const_mul z)
  obtain ⟨j,hj,hjl⟩ := (hi.and_eventually (ht'.eventually_lt hxi hlt)).exists
  exact hj.not_gt hjl


private lemma grid_visible (C : Family G) (makes : C.Makes) {q ε : ℝ} (hq : 0 ≤ q)
    (Q : ProbeT C.book) (n : ℕ) :
    ∀ᶠ p in atTop, ∀ j, LocalReading C Q (2*n+1) j p q ε →
      stemPair C Q (n+1) j p ≤ q^(n+1) * stemPair C Q 0 j p +
        ((n:ℝ)+1) * Real.sqrt (ε * stemPair C Q (2*n+1) j p) := by
  filter_upwards [stem0_form C Q (n+1), stem0_form C Q 0, stem0_form C Q (2*n+1)]
    with p hf hz he
  intro j hj
  obtain ⟨B,hl,hv,hW⟩ := hj
  let l := C.side j p
  let μ : Measure (Slice.Leaf G timeAxis l) := Slice.trans l G timeAxis
  let T := Slice.heat (n:=l) (G:=G) timeAxis (C.beta j p)
  let a := (C.S.denominator j).val
  have hp : 0 < Quad.round μ T l.val := by
    unfold Quad.round μ T
    rw [Slice.Time.partition_seen, Complex.ofReal_re]
    exact Wilson.partition_pos _
  letI : @BorelSpace (Slice.Leaf G timeAxis l) (MetricSpace.toPseudoMetricSpace
    (α := Slice.Leaf G timeAxis l)).toUniformSpace.toTopologicalSpace
    (inferInstance : MeasurableSpace _) := Slice.instBorelSpaceLeaf _
  letI : @SecondCountableTopology (Slice.Leaf G timeAxis l)
    (MetricSpace.toPseudoMetricSpace (α := Slice.Leaf G timeAxis l)).toUniformSpace.toTopologicalSpace :=
    Slice.instSecondCountableTopologyLeaf _
  letI : @CompactSpace (Slice.Leaf G timeAxis l) (MetricSpace.toPseudoMetricSpace
    (α := Slice.Leaf G timeAxis l)).toUniformSpace.toTopologicalSpace :=
    (inferInstance : CompactSpace (Slice.Leaf G timeAxis l))
  have hβ : 0 ≤ C.beta j p := by
    have hh := (makes.wilson.represents j p j le_rfl).band
    change 0 ≤ C.path.β j p j
    linarith only [hh.1,hh.2]
  have h := Quad.local_bound μ (T:=T) (B:=B.pulse (C.beta j p)) (M:=l.val)
    (w:=B.width) (a:=a) (Slice.heat_cont _ _) (Slice.testB_cont _ _ B.reads)
    (Slice.step_positive _ hβ) hp hq n hl hW
  have h1 := Nat.mul_le_mul_right a (show n+1 ≤ 2*n+1 by omega)
  change 2*B.width + (2*n+1)*a < (C.side j p).val at hl
  have e1 := pair_form C j p B ((n+1)*a) (by omega)
  have e0 := pair_form C j p B 0 (by omega)
  have e2 := pair_form C j p B ((2*n+1)*a) (by omega)
  rw [show B.value (↑((n+1)*a)) = _ from funext (brick_translate B _),← hv] at e1
  rw [show B.value (↑(0:ℕ)) = _ from funext (brick_translate B _),← hv] at e0
  rw [show B.value (↑((2*n+1)*a)) = _ from funext (brick_translate B _),← hv] at e2
  have hz0 := hz j
  simp only [Nat.zero_mul] at hz0
  rw [← e1.trans (hf j), ← e0.trans hz0, ← e2.trans (he j)]
  exact h

lemma visible_cov (makes : C.Makes) (H : f.Ordered C S) (Q : ProbeT C.book)
    {q : ℝ} (hq : 0 ≤ q) (h : LocalProbe C f q Q) (t : ℕ) :
    cov (Sample.limit S (twoProbes Q (pushTime Q t))) (Sample.limit S (oneProbe Q)) ≤
      q^t * cov (Sample.limit S (twoProbes Q (pushTime Q 0))) (Sample.limit S (oneProbe Q)) := by
  cases t with
  | zero => simp
  | succ n =>
    refine asymptotic_bound (z:=(n:ℝ)+1)
      (pair_rows H (twoProbes Q (pushTime Q (n+1))) (oneProbe Q))
      (pair_rows H (twoProbes Q (pushTime Q 0)) (oneProbe Q))
      (pair_rows H (twoProbes Q (pushTime Q (2*n+1))) (oneProbe Q)) ?_
    intro ε hε
    have ha := stem_late makes f Q (n+1)
    have hz := stem_late makes f Q 0
    have he := stem_late makes f Q (2*n+1)
    have hd := f.per.cofinal.eventually (grid_visible C makes (ε:=ε) hq Q n)
    unfold Extraction.Order.late at ha hz he
    refine ((h ε hε (2*n+1)).and_eventually (ha.and (hz.and (he.and hd)))).mono ?_
    rintro i ⟨hi,h1,h0,h2,hb⟩
    refine (hi.and_eventually (h1.and (h0.and h2))).mono ?_
    rintro j ⟨hj,hj1,hj0,hj2⟩
    rw [hj1,hj0,hj2]
    exact hb _ hj

theorem decay_of_local (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    {m : ℝ} (h : VisibleTransitions C f m) : Decay S m := by
  intro w
  refine ⟨cov (S.expect (joined w 0)) (S.expect w.val), fun n => ?_⟩
  obtain ⟨B,hB,hW⟩ := h w
  have ht := one_point hs.smooth (w:=w) B hB
  have ht' := two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB
  rw [mul_comm _ (Real.exp _), show -(n:ℝ)*m = (n:ℝ)*(-m) by ring,Real.exp_nat_mul]
  refine le_of_tendsto_of_tendsto (cov_tendsto (ht' n) ht)
    ((cov_tendsto (ht' 0) ht).const_mul _) ?_
  filter_upwards [hW] with i hi
  exact visible_cov makes H _ (Real.exp_pos _).le hi n

theorem spectrum_of_local (F : Final C f S) (makes : C.Makes) {m : ℝ} (hm : 0 < m)
    (H : (Extraction.Order.mk .full f.per).Ordered C S)
    (h : VisibleTransitions C ⟨.full,f.per⟩ m) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 :=
  spectral F hm (decay_of_local makes H F.room.kernel h)

#print axioms visible_cov
#print axioms spectrum_of_local
end YM.OSGap
