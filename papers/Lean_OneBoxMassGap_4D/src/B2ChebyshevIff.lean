/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2ChebyshevPower
import B2ChebyshevGap

/-! Converse to the packet criterion. The physical rate m is unchanged. -/
noncomputable section
namespace YM.OSGap
set_option autoImplicit false
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
open Filter MeasureTheory
open scoped Topology ComplexOrder
namespace Quad
open TimeKernel Matrix
variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
  {T B : K X} {M w a : ℕ} {q ε : ℝ}

lemma packet_of_pair (hT : possible T) (hB : possible B) (hpos : Analysis.NNKernel T)
    (hz : 0 < round μ T M) (hq : 0 < q) {n : ℕ} (hn : 0 < n)
    (hl : 2*w+4*n^2*a < M) {b : ℝ} (hb : q * (b+b) ≤ 8*(n:ℝ)^2*ε)
    (h₀ : pair μ T B M w 0 / round μ T M < b)
    (hs : pair μ T B M w (4*n^2*a) / round μ T M < b * q^(4*n^2)) :
    PacketCost μ T B M w a q ε := by
  have ht := trace_lim μ hT (by omega : 0 < M)
  have hc' (t : ℕ) : Tendsto (fun k => B2Matrix.C (mat μ T k) (mat μ B k) M w t)
      atTop (𝓝 (pair μ T B M w t / round μ T M)) := by
    refine ((pair_lim μ hT hB M w t).div ht hz.ne').congr ?_
    intro k
    unfold B2Matrix.C B2Matrix.Y B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  refine ⟨n,hn,B2Local.Cheb.span_of_power hn hl,?_⟩
  apply Eventually.frequently
  filter_upwards [ht.eventually (lt_mem_nhds hz),
    (hc' 0).eventually (gt_mem_nhds h₀),(hc' (4*n^2*a)).eventually (gt_mem_nhds hs)]
    with k hZ h0 h
  have hp := safe μ (Analysis.Quad.shrink X k) T hpos
  have hr : ∀ i, 0 ≤ hp.isHermitian.eigenvalues i := fun i => hp.eigenvalues_nonneg i
  have he := B2Local.Cheb.packet_reverse hp.isHermitian hr hZ (mat μ B k) hq hn hl
  have hu := (div_lt_iff₀ (pow_pos hq (4*n^2))).mpr h
  exact le_trans (mul_le_mul_of_nonneg_left (he.trans (add_le_add h0.le hu.le)) hq.le) hb
end Quad

open Set Function Word OS Spec Extraction Table.Pairing Slice Lattice Wilson Cells
open scoped NNReal InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {C : Family G} {f : Extraction.Order} {S : Table C.book}

private lemma late_cov (makes : C.Makes) (H : f.Ordered C S)
    (Q : ProbeT C.book) (t : ℕ) {b : ℝ}
    (hc : cov (Sample.limit S (twoProbes Q (pushTime Q t))) (Sample.limit S (oneProbe Q)) < b) :
    f.late fun j p => stemPair C Q t j p < b := by
  obtain ⟨x,hx,hx'⟩ := pair_rows H (twoProbes Q (pushTime Q t)) (oneProbe Q)
  have hs := stem_late makes f Q t
  unfold Extraction.Order.late at hs ⊢
  filter_upwards [hx,hx'.eventually (gt_mem_nhds hc),hs] with i hi hi' hsi
  filter_upwards [hi.eventually (gt_mem_nhds hi'),hsi] with j hj hsj
  exact hsj ▸ hj

theorem eventual_packet (makes : C.Makes) {q ε b : ℝ} (hq : 0 < q)
    (H : f.Ordered C S) (Q : ProbeT C.book) (R : ℕ) {n : ℕ} (hn : 0 < n)
    (hb : q * (b+b) ≤ 8*(n:ℝ)^2*ε)
    (h₀ : cov (Sample.limit S (twoProbes Q (pushTime Q 0))) (Sample.limit S (oneProbe Q)) < b)
    (hs : cov (Sample.limit S (twoProbes Q (pushTime Q (4*n^2)))) (Sample.limit S (oneProbe Q)) <
      b * q^(4*n^2)) :
    f.late fun j p => PacketReading C Q R j p q ε := by
  have h0 := late_cov makes H Q 0 h₀
  have ht := late_cov makes H Q (4*n^2) hs
  obtain ⟨d,hd,fit⟩ := some_width C Q
  have hp := (C.S.period_strict.tendsto_atTop.comp f.per.cofinal).eventually
    (eventually_gt_atTop (2*d+R+4*n^2+1))
  unfold Extraction.Order.late at h0 ht ⊢
  filter_upwards [hp, f.per.cofinal.eventually (stem0_form C Q 0),
    f.per.cofinal.eventually (stem0_form C Q (4*n^2)),h0,ht] with i hi hf hg hi0 his
  let p := f.per i
  change 2*d+R+4*n^2+1 < (C.S.period p).val at hi
  filter_upwards [f.mesh.cofinal.eventually (brick_exists C Q hd fit),hi0,his]
    with k hk hc0 hcs
  let j := f.mesh k
  obtain ⟨B,hw,hv⟩ := hk p (by omega)
  let l := C.side j p
  let a := (C.S.denominator j).val
  have span (s : ℕ) (hs : s ≤ R+4*n^2+1) : 2*B.width+s*a < (C.side j p).val := by
    rw [hw]
    change 2*(d*a) + s*a < (C.S.period p).val * a
    rw [← Nat.mul_assoc, ← Nat.add_mul]
    exact Nat.mul_lt_mul_of_pos_right (by omega) (C.S.denominator j).property
  refine ⟨B,span R (by omega),hv,?_⟩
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
  refine Quad.packet_of_pair μ (T:=T) (B:=B.pulse (C.beta j p))
    (M:=l.val) (w:=B.width) (a:=a) (Slice.heat_cont _ _)
    (Slice.testB_cont _ _ B.reads) (Slice.step_positive _ hβ) hz hq hn
    (span (4*n^2) (by omega)) hb ?_ ?_
  · have e := pair_form C j p B 0 (by have hw' := (span 0 (by omega)).le; rw [Nat.zero_mul] at hw'; exact hw')
    rw [show B.value (↑(0:ℕ)) = _ from funext (brick_translate B _),← hv] at e
    have hh := hf j
    rw [Nat.zero_mul] at hh
    exact lt_of_eq_of_lt (e.trans hh) hc0
  · have e := pair_form C j p B (4*n^2*a) (span (4*n^2) (by omega)).le
    rw [show B.value (↑(4*n^2*a : ℕ)) = _ from funext (brick_translate B _),← hv] at e
    exact lt_of_eq_of_lt (e.trans (hg j)) hcs

theorem packet_of_decay (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy)
    {m : ℝ} (h : Decay S m) : PacketTest C f m := by
  intro w
  obtain ⟨B,hB⟩ := Bulb.available w.val w.property
  refine ⟨B,hB,?_⟩
  intro ε hε R
  obtain ⟨K,hK⟩ := h w
  let q := Real.exp (-m)
  have hq : 0 < q := Real.exp_pos _
  let b := K+1
  obtain ⟨n,hn⟩ := exists_nat_gt (max 1 (q * (b+b) / ε))
  obtain ⟨hn₁,hn₂⟩ := max_lt_iff.mp hn
  have hn' : 0 < n := by exact_mod_cast (zero_lt_one.trans hn₁)
  have hb : q * (b+b) ≤ 8*(n:ℝ)^2*ε := by
    refine le_trans ((div_lt_iff₀ hε).mp hn₂).le ?_
    exact mul_le_mul_of_nonneg_right (by nlinarith only [hn₁]) hε.le
  have hc (t : ℕ) : cov (S.expect (joined w t)) (S.expect w.val) < b * q^t := by
    have h' := hK t
    rw [show -((t:ℝ))*m = (t:ℝ)*(-m) by ring,Real.exp_nat_mul] at h'
    exact h'.trans_lt (mul_lt_mul_of_pos_right (show K < b by unfold b; exact lt_add_one K) (pow_pos hq _))
  have ht (t : ℕ) := cov_tendsto
    (two_point hs.laws.toSymmetric hs.smooth (w:=w) B hB t)
    (one_point hs.smooth (w:=w) B hB)
  have hc0 := hc 0
  rw [pow_zero,mul_one] at hc0
  apply Eventually.frequently
  filter_upwards [(ht 0).eventually (gt_mem_nhds hc0),
    (ht (4*n^2)).eventually (gt_mem_nhds (hc (4*n^2)))] with i hi hi'
  have ha := eventual_packet makes hq H (lens (w:=w) B i) R hn' hb hi hi'
  unfold Extraction.Order.late at ha
  exact ha.frequently.mono fun _ h' => h'.frequently

theorem packet_iff_decay (makes : C.Makes) (H : f.Ordered C S) (hs : S.Hierarchy) (m : ℝ) :
    PacketTest C f m ↔ Decay S m :=
  ⟨fun h => decay_of_test makes H hs (local_of_packet makes h), packet_of_decay makes H hs⟩

#print axioms eventual_packet
#print axioms packet_iff_decay
end YM.OSGap
