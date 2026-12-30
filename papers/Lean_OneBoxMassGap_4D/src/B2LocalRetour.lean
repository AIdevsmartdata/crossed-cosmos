/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalFinal

/-! Converse finite-size estimate. Any strictly small measured moment
forces small excess at one step, for all sufficiently late quadratures. -/
noncomputable section
namespace YM.OSGap
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option maxRecDepth 8192
open Filter MeasureTheory
open scoped Topology ComplexOrder
namespace Quad
open TimeKernel Matrix
variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
  {T B : K X} {M w a : ℕ} {q ε : ℝ}

theorem few_of_small_pair (hT : possible T) (hB : possible B) (hpos : Analysis.NNKernel T)
    (hz : 0 < round μ T M) (hq : 0 < q) (n : ℕ) (hl : 2*w+(2*n+1)*a < M)
    (hc : pair μ T B M w ((n+1)*a) / round μ T M < ((n:ℝ)+1) * q^n * ε) :
    Few μ T B M w a q ε := by
  have ht := trace_lim μ hT (by omega : 0 < M)
  have hc' (t : ℕ) : Tendsto (fun k => B2Matrix.C (mat μ T k) (mat μ B k) M w t)
      atTop (𝓝 (pair μ T B M w t / round μ T M)) := by
    refine ((pair_lim μ hT hB M w t).div ht hz.ne').congr ?_
    intro k
    unfold B2Matrix.C B2Matrix.Y B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  unfold Few
  apply Eventually.frequently
  filter_upwards [ht.eventually (lt_mem_nhds hz),
    (hc' ((n+1)*a)).eventually (gt_mem_nhds hc)] with k hZ h
  have hn := safe μ (Analysis.Quad.shrink X k) T hpos
  have hr : ∀ i, 0 ≤ hn.isHermitian.eigenvalues i := fun i => hn.eigenvalues_nonneg i
  have hb := B2Local.matrix_bounds hn.isHermitian hr hZ (mat μ B k) hq.le n hl
  exact ⟨hn.isHermitian, ((mul_lt_mul_iff_right₀ (by positivity :
    0 < ((n:ℝ)+1) * q^n)).mp (hb.2.2.2.trans_lt h)).le⟩
end Quad

open Set Function Word OS Spec Extraction Table.Pairing Slice Lattice Wilson Cells
open scoped NNReal InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {C : Family G} {f : Extraction.Order} {S : Table C.book}

lemma small_stem_reading (C : Family G) (makes : C.Makes) {q ε : ℝ} (hq : 0 < q)
    (f : Extraction.Order) (Q : ProbeT C.book) (R n : ℕ) :
    f.late fun j p => stemPair C Q (n+1) j p < ((n:ℝ)+1) * q^n * ε →
      LocalReading C Q R j p q ε := by
  obtain ⟨d,hd,fit⟩ := some_width C Q
  have hp := (C.S.period_strict.tendsto_atTop.comp f.per.cofinal).eventually
    (eventually_gt_atTop (2*d+R+2*n+1))
  unfold Extraction.Order.late
  filter_upwards [hp, f.per.cofinal.eventually (stem0_form C Q (n+1))] with i hi hf
  let p := f.per i
  change 2*d+R+2*n+1 < (C.S.period p).val at hi
  filter_upwards [f.mesh.cofinal.eventually (brick_exists C Q hd fit)] with k hk
  let j := f.mesh k
  intro hc
  obtain ⟨B,hb,hv⟩ := hk p (by omega)
  let l := C.side j p
  let a := (C.S.denominator j).val
  have span (s : ℕ) (hs : s ≤ R+2*n+1) : 2*B.width+s*a < (C.side j p).val := by
    rw [hb]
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
  refine Quad.few_of_small_pair μ (T:=T) (B:=B.pulse (C.beta j p))
    (M:=l.val) (w:=B.width) (a:=a) (Slice.heat_cont _ _)
    (Slice.testB_cont _ _ B.reads) (Slice.step_positive _ hβ) hz hq n
    (span (2*n+1) (by omega)) ?_
  have e1 := pair_form C j p B ((n+1)*a) (span (n+1) (by omega)).le
  rw [show B.value (↑((n+1)*a)) = _ from funext (brick_translate B _),← hv] at e1
  exact lt_of_eq_of_lt (e1.trans (hf j)) hc

lemma eventual_reading (makes : C.Makes) (H : f.Ordered C S)
    {q ε : ℝ} (hq : 0 < q) (Q : ProbeT C.book) (R n : ℕ)
    (hc : cov (Sample.limit S (twoProbes Q (pushTime Q (n+1)))) (Sample.limit S (oneProbe Q)) <
      ((n:ℝ)+1) * q^n * ε) :
    f.late fun j p => LocalReading C Q R j p q ε := by
  obtain ⟨x,hx,hx'⟩ := pair_rows H (twoProbes Q (pushTime Q (n+1))) (oneProbe Q)
  have hs := stem_late makes f Q (n+1)
  have hd := small_stem_reading C makes (ε:=ε) hq f Q R n
  unfold Extraction.Order.late at hs hd ⊢
  filter_upwards [hx,hx'.eventually (gt_mem_nhds hc),hs,hd] with i hi hi' hsi hdi
  filter_upwards [hi.eventually (gt_mem_nhds hi'),hsi,hdi] with j hj hsj hdj
  exact hdj (hsj ▸ hj)

#print axioms eventual_reading
end YM.OSGap

