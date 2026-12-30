/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Transfert

noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {L : Register G} {C : Family G} {f : Extraction.Order}
  {S : Table C.book}

def TraceBound (C : Family G) (m : ℝ) (j p : ℕ) :=
  let n := C.side j p
  let μ := Slice.trans n G timeAxis
  let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
  Quad.round μ T n.val ^ 2 ≤ (1+defect C m p)^2 * Quad.round μ T (2*n.val)

/-- At fixed cutoff this asks for three identities, the mean, the two-point
measurement (with and without displacement), and one four-point measurement. -/
def ReadBrick (C : Family G) (Q : ProbeT C.book) (t : ℕ) (K : Moment C.book)
    (j p : ℕ) (B : Slice.Brick timeAxis G (C.side j p)) :=
  let n := C.side j p
  let μ := Slice.trans n G timeAxis
  let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
  let X := B.pulse (C.beta j p)
  let Z := Quad.round μ T n.val
  let s := t*(C.S.denominator j).val
  4*B.width + 2*s ≤ n.val ∧ Quad.mean μ T X n.val B.width = 0 ∧
  Quad.pair μ T X n.val B.width s / Z = stemPair C Q t j p ∧
  Quad.pair μ T X n.val B.width 0 / Z = stemPair C Q 0 j p ∧
  Quad.four μ T X n.val B.width s / Z = Moment.grid C K j p

def MatrixBound :=
  ∀ {D L t w : ℕ} {m : ℝ}, 0 < D → 0 < L → 0 ≤ m → 4*w+2*(t*D) ≤ L*D →
    Quad.Bornes (L*D) w (t*D) (Real.exp (-m*t)) (Real.exp (-m*L))

set_option maxHeartbeats 1500000 in
lemma read_bound (matrices : MatrixBound) {j p t : ℕ} {m : ℝ} (hm : 0 < m)
    (hβ : 0 ≤ C.beta j p) (hR : TraceBound C m j p)
    {Q : ProbeT C.book} {K : Moment C.book} {B : Slice.Brick timeAxis G (C.side j p)}
    (hB : ReadBrick C Q t K j p B) :
    stemPair C Q t j p ≤ rhs (Real.exp (-m*t)) (cost C m p)
      (stemPair C Q 0 j p) (Moment.grid C K j p) := by
  let n := C.side j p
  let μ := Slice.trans n G timeAxis
  let T := Slice.heat (n:=n) (G:=G) timeAxis (C.beta j p)
  have hz : 0 < Quad.round μ T n.val := by
    unfold Quad.round μ T
    rw [Slice.Time.partition_seen, Complex.ofReal_re]
    exact Wilson.partition_pos _
  obtain ⟨len,center,ct,c0,ck⟩ := hB
  have hb := matrices (t:=t) (w:=B.width) (C.S.denominator j).property
    (C.S.period p).property hm.le len
  have hr : Quad.round μ T n.val ^ 2 ≤ (1+(4/9)^3*slack C m p)^2 *
      Quad.round μ T (2*n.val) := by
    simpa only [TraceBound,defect,slack,neg_mul] using hR
  letI : @BorelSpace (Slice.Leaf G timeAxis n) (MetricSpace.toPseudoMetricSpace (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace (inferInstance : MeasurableSpace _) := Slice.instBorelSpaceLeaf _
  letI : @SecondCountableTopology (Slice.Leaf G timeAxis n) (MetricSpace.toPseudoMetricSpace (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace := Slice.instSecondCountableTopologyLeaf _
  letI : @CompactSpace (Slice.Leaf G timeAxis n) (MetricSpace.toPseudoMetricSpace (α := Slice.Leaf G timeAxis n)).toUniformSpace.toTopologicalSpace := (inferInstance : CompactSpace (Slice.Leaf G timeAxis n))
  have h := Quad.at_samples μ (T:=T) (B:=B.pulse (C.beta j p))
    (M:=n.val) (w:=B.width) (s:=t*(C.S.denominator j).val)
    (Slice.heat_cont _ _) (Slice.testB_cont _ _ B.reads) (Slice.step_positive _ hβ)
    n.property hz center (Real.exp_pos _) hr hb
  rw [← ct, ← c0, ← ck]
  exact h

def BrickControl (C : Family G) (f : Extraction.Order) : Prop :=
  ∀ (Q : ProbeT C.book) (t : ℕ), ∃ K : Moment C.book, f.late fun j p =>
    ∃ B, ReadBrick C Q t K j p B

def BoxTrace (C : Family G) (b : ℕ) : Prop :=
  ∀ {j p : ℕ}, Box C b j p → 32*b ≤ (C.S.period p).val → TraceBound C (mass b) j p

theorem spectrum_of_bricks {o g : Extraction.Order} (F : Final C (o.refine g) S)
    (makes : C.Makes) (H : (Extraction.Order.mk .full (o.refine g).per).Ordered C S)
    {b : ℕ} (hb : 0 < b)
    (hs : ∀ᶠ i in atTop, ∃ᶠ j in atTop, Box C b j (o.per i))
    (hβ : (Extraction.Order.mk .full (o.refine g).per).late fun j p => 0 ≤ C.beta j p)
    (hR : BoxTrace C b) (hM : MatrixBound)
    (h : BrickControl C ⟨.full,(o.refine g).per⟩) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band (mass b)) = 0 := by
  have hm : 0 < mass b := by unfold mass; positivity
  apply spectral F hm
  refine decay_of_control makes hm H F.room.kernel
    (box:=Box C b) (g.per.cofinal.eventually hs).frequently ?_
  intro Q t
  obtain ⟨K,hK⟩ := h Q t
  refine ⟨K,?_⟩
  have hp := (C.S.period_strict.tendsto_atTop.comp (o.refine g).per.cofinal).eventually
    (eventually_ge_atTop (32*b))
  unfold Extraction.Order.late at hK hβ ⊢
  filter_upwards [hp,hK,hβ] with p hlen hv hbp
  filter_upwards [hv,hbp] with j hj hβj
  intro hbox
  obtain ⟨B,hB⟩ := hj
  exact read_bound hM hm hβj (hR hbox hlen) hB

#print axioms read_bound
#print axioms spectrum_of_bricks
end YM.OSGap
