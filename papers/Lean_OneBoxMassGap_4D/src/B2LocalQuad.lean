/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalMat
import B2Quad

/-! Quadrature version. There is no assumption of convergence of spectral
projections and no normalization of the top eigenvalue. -/
noncomputable section
namespace YM.OSGap.Quad
open Filter MeasureTheory TimeKernel Matrix
open scoped Topology ComplexConjugate ComplexOrder
variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
  {T B : K X} {M w a : ℕ} {q ε : ℝ}

def Few (T B : K X) (M w a : ℕ) (q ε : ℝ) : Prop :=
  ∃ᶠ k in atTop, ∃ h : (mat μ T k).IsHermitian,
    B2Local.W h (mat μ B k) M w a q ≤ ε

theorem local_bound (hT : possible T) (hB : possible B) (hpos : Analysis.NNKernel T)
    (hz : 0 < round μ T M) (hq : 0 ≤ q) (n : ℕ) (hl : 2*w+(2*n+1)*a < M)
    (hW : Few μ T B M w a q ε) :
    pair μ T B M w ((n+1)*a) / round μ T M ≤
      q^(n+1) * (pair μ T B M w 0 / round μ T M) +
      ((n:ℝ)+1) * Real.sqrt (ε * (pair μ T B M w ((2*n+1)*a) / round μ T M)) := by
  have ht := trace_lim μ hT (by omega : 0 < M)
  have hc (t : ℕ) : Tendsto (fun k => B2Matrix.C (mat μ T k) (mat μ B k) M w t)
      atTop (𝓝 (pair μ T B M w t / round μ T M)) := by
    refine ((pair_lim μ hT hB M w t).div ht hz.ne').congr ?_
    intro k
    unfold B2Matrix.C B2Matrix.Y B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  have he := ((hc 0).const_mul (q^(n+1))).add
    ((Real.continuous_sqrt.continuousAt.tendsto.comp
      ((hc ((2*n+1)*a)).const_mul ε)).const_mul ((n:ℝ)+1))
  by_contra! h
  unfold Few at hW
  obtain ⟨k,⟨hs,hw⟩,hp,hk⟩ := (hW.and_eventually
    ((ht.eventually (lt_mem_nhds hz)).and (he.eventually_lt (hc ((n+1)*a)) h))).exists
  have hn := safe μ (Analysis.Quad.shrink X k) T hpos
  have hr : ∀ i, 0 ≤ hs.eigenvalues i := fun i => hn.eigenvalues_nonneg i
  have hb := B2Local.matrix_bounds hs hr hp (mat μ B k) hq n hl
  exact hk.not_ge (hb.2.2.1.trans (add_le_add_right
    (mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt
      (mul_le_mul_of_nonneg_right hw hb.2.1)) (by positivity)) _))

#print axioms local_bound
end YM.OSGap.Quad

