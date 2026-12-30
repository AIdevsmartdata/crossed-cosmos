/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2ChebyshevMat
import B2LocalIff

/-! Conditional criterion using only the normalized squared norm
of the recurrent packet on finite quadratures. The small-cost hypothesis
is open. The packet length is fixed before the quadrature. -/
noncomputable section
namespace YM.OSGap
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option maxRecDepth 8192
open Filter MeasureTheory
open scoped Topology ComplexOrder
namespace Quad
open TimeKernel Matrix B2Local.Cheb
variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
  {T B : K X} {M w a : ℕ} {q ε : ℝ}

def PacketCost (T B : K X) (M w a : ℕ) (q ε : ℝ) : Prop :=
  ∃ n : ℕ, 0 < n ∧ 2*(w+n*a) < M ∧ ∃ᶠ k in atTop,
    q * B2Matrix.C (mat μ T k) (packet (mat μ T k) (mat μ B k) a q n) M (w+n*a) 0
      ≤ 8*(n:ℝ)^2*ε

theorem few_of_packet (hT : possible T) (hpos : Analysis.NNKernel T)
    (hz : 0 < round μ T M) (hq : 0 < q)
    (h : PacketCost μ T B M w a q ε) :
    Few μ T B M w a q ε := by
  obtain ⟨n,hn,hl,hk⟩ := h
  have ha : a ≤ n*a := by simpa using Nat.mul_le_mul_right a hn
  have ht := trace_lim μ hT (by omega : 0 < M)
  refine (hk.and_eventually (ht.eventually (lt_mem_nhds hz))).mono ?_
  rintro k ⟨hh,hZ⟩
  have hp := safe μ (Analysis.Quad.shrink X k) T hpos
  have hr : ∀ i, 0 ≤ hp.isHermitian.eigenvalues i := fun i => hp.eigenvalues_nonneg i
  have hb := matrix_bound hp.isHermitian hr hZ (mat μ B k) hq
    (by omega : 2*w+a < M) hl
  exact ⟨hp.isHermitian,(mul_le_mul_iff_right₀ (by positivity :
    0 < 8*(n:ℝ)^2)).mp (hb.trans hh)⟩
end Quad

open Set Function Word OS Spec Extraction Table.Pairing Slice Lattice Wilson Cells
open scoped NNReal InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {C : Family G} {f : Extraction.Order} {S : Table C.book}

def PacketReading (C : Family G) (Q : ProbeT C.book) (R j p : ℕ) (q ε : ℝ) :=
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
    Quad.PacketCost μ T (B.pulse (C.beta j p)) n.val B.width a q ε

lemma reading_of_packet (makes : C.Makes) {q ε : ℝ} (hq : 0 < q)
    {Q : ProbeT C.book} {R j p : ℕ} (h : PacketReading C Q R j p q ε) :
    LocalReading C Q R j p q ε := by
  obtain ⟨B,hB,hv,hk⟩ := h
  refine ⟨B,hB,hv,?_⟩
  let l := C.side j p
  let a := (C.S.denominator j).val
  let μ : Measure (Slice.Leaf G timeAxis l) := Slice.trans l G timeAxis
  let T := Slice.heat (n:=l) (G:=G) timeAxis (C.beta j p)
  have hz : 0 < Quad.round μ T l.val := by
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
  exact Quad.few_of_packet μ (T:=T) (B:=B.pulse (C.beta j p))
    (M:=l.val) (w:=B.width) (a:=a) (Slice.heat_cont _ _)
    (Slice.step_positive _ hβ) hz hq hk

def PacketTest (C : Family G) (f : Extraction.Order) (m : ℝ) :=
  ∀ w : Future C.book timeAxis, ∃ B : Bumps w, concentrates (w:=w) B ∧
    ∀ ε : ℝ, 0 < ε → ∀ R : ℕ, ∃ᶠ i in atTop, ∃ᶠ p in atTop, ∃ᶠ j in atTop,
      PacketReading C (lens (w:=w) B i) R (f.mesh j) (f.per p) (Real.exp (-m)) ε

theorem local_of_packet (makes : C.Makes) {m : ℝ} (h : PacketTest C f m) :
    LocalTest C f m := by
  intro w
  obtain ⟨B,hB,hk⟩ := h w
  refine ⟨B,hB,?_⟩
  intro ε hε R
  exact (hk ε hε R).mono fun _ hi => hi.mono fun _ hp =>
    hp.mono fun _ hj => reading_of_packet makes (Real.exp_pos _) hj

theorem spectrum_of_packet (F : Final C f S) {m : ℝ} (hm : 0 < m)
    (H : (Extraction.Order.mk .full f.per).Ordered C S)
    (h : PacketTest C ⟨.full,f.per⟩ m) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 :=
  spectral F hm (decay_of_test F.room.cutoff H F.room.kernel
    (local_of_packet F.room.cutoff h))

#print axioms Quad.few_of_packet
#print axioms spectrum_of_packet
end YM.OSGap
