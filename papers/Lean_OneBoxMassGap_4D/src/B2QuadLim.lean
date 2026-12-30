/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Quad
import B2DefMat

/-! No centering in the discretization. The residual mean vanishes in
the quadrature limit, before either physical limit. -/
noncomputable section
namespace YM.OSGap.Quad
open Filter MeasureTheory TimeKernel Matrix
open scoped Topology ComplexConjugate ComplexOrder

def Bornes (M w s : ℕ) (q e : ℝ) : Prop :=
  ∀ (n : ℕ) (T B : Matrix (Fin n) (Fin n) ℂ), T.PosSemidef →
    0 < B2Matrix.Z T M →
    B2Matrix.Z T M ^ 2 ≤ (1+e/8)^2 * B2Matrix.Z T (2*M) →
    B2Matrix.C T B M w s ≤ (q+2*(3*e/8))*B2Matrix.C T B M w 0 +
      Real.sqrt ((3*e/8)*B2Matrix.K T B M w s) + 2*‖B2Matrix.mean T B M w‖^2

variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
  {T B : K X} {M w s : ℕ} {q e : ℝ}

lemma at_samples (hT : possible T) (hB : possible B) (hpos : Analysis.NNKernel T)
    (hp : 0 < M) (hz : 0 < round μ T M) (hc : mean μ T B M w = 0)
    (he : 0 < e)
    (hr : round μ T M ^ 2 ≤ (1+(4/9)^3*e)^2 * round μ T (2*M))
    (hf : Bornes M w s q e) :
    pair μ T B M w s / round μ T M ≤
    (q + 2*(3*e/8)) * (pair μ T B M w 0 / round μ T M) +
      Real.sqrt ((3*e/8)*(four μ T B M w s / round μ T M)) := by
  have ht := trace_lim μ hT hp
  have ht' := trace_lim μ hT (p:=2*M) (by omega)
  have hz' : 0 < round μ T (2*M) := pos_of_mul_pos_right
    (lt_of_lt_of_le (sq_pos_of_pos hz) hr) (sq_nonneg _)
  have hr' : round μ T M ^ 2 < (1+e/8)^2 * round μ T (2*M) := by
    refine hr.trans_lt (mul_lt_mul_of_pos_right ?_ hz')
    have : 1 + (4/9:ℝ)^3 * e < 1 + e/8 := by linarith
    gcongr
  have hlim (t : ℕ) : Tendsto (fun k => B2Matrix.C (mat μ T k) (mat μ B k) M w t)
      atTop (𝓝 (pair μ T B M w t / round μ T M)) := by
    refine ((pair_lim μ hT hB M w t).div ht hz.ne').congr ?_
    intro k
    unfold B2Matrix.C B2Matrix.Y B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  have hfour : Tendsto (fun k => B2Matrix.K (mat μ T k) (mat μ B k) M w s)
      atTop (𝓝 (four μ T B M w s / round μ T M)) := by
    refine ((four_lim μ hT hB M w s).div ht hz.ne').congr ?_
    intro k
    unfold B2Matrix.K B2Matrix.Y B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  have hmean : Tendsto (fun k => B2Matrix.mean (mat μ T k) (mat μ B k) M w)
      atTop (𝓝 (0:ℂ)) := by
    have hu := (mean_lim μ hT hB M w).div (Complex.continuous_ofReal.continuousAt.tendsto.comp ht)
      (by exact_mod_cast hz.ne')
    rw [hc, zero_div] at hu
    refine hu.congr ?_
    intro k
    unfold B2Matrix.mean B2Matrix.Z
    rw [Matrix.trace_mul_comm]
    rfl
  have hm := (((hlim 0).const_mul (q+2*(3*e/8))).add
    (Real.continuous_sqrt.continuousAt.tendsto.comp (hfour.const_mul (3*e/8)))).add
      ((hmean.norm.pow 2).const_mul 2)
  rw [norm_zero,zero_pow (by decide : (2:ℕ) ≠ 0),mul_zero,add_zero] at hm
  refine le_of_tendsto_of_tendsto (hlim s) hm ?_
  filter_upwards [ht.eventually (lt_mem_nhds hz),
    (ht.pow 2).eventually_lt (ht'.const_mul ((1+e/8)^2)) hr'] with k hk hk'
  exact hf _ _ _ (safe μ _ _ hpos) hk hk'.le

#print axioms at_samples
end YM.OSGap.Quad
