/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import YM.TimeKernel.Unit
/-! Reduction to positive matrices by the public quadrature. -/
noncomputable section
namespace YM.OSGap.Quad
open Filter MeasureTheory TimeKernel Matrix
open scoped Topology ComplexConjugate
variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]
  [MetricSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]

def round (T : K X) (p : ℕ) := (closed μ (List.replicate p T)).re
def mean (T B : K X) (M w : ℕ) :=
  closed μ (B :: List.replicate (M-w) T)
def block (T B : K X) (s : ℕ) :=
  (op B :: List.replicate s T) ++ [B]
def pair (T B : K X) (M w s : ℕ) :=
  (closed μ (block T B s ++ List.replicate (M-2*w-s) T)).re
def four (T B : K X) (M w s : ℕ) :=
  (closed μ (block T B s ++ block T B s ++ List.replicate (M-4*w-2*s) T)).re
abbrev mat (T : K X) (k : ℕ) := sample μ (Analysis.Quad.shrink X k) T

lemma trace_lim {T : K X} (hT : possible T) {p : ℕ} (hp : 0 < p) :
    Tendsto (fun k => ((mat μ T k ^ p).trace).re) atTop (𝓝 (round μ T p)) := by
  have b : List.replicate p T ≠ [] := by simp [hp.ne']
  have c := learns μ (List.replicate p T) b (fun i hi => (List.mem_replicate.mp hi).2.symm ▸ hT)
  simpa only [List.map_replicate,List.prod_replicate,round,mat,Function.comp_def] using (Complex.continuous_re.continuousAt.tendsto.comp c)

lemma mean_lim {T B : K X} (hT : possible T) (hB : possible B) (M w : ℕ) :
    Tendsto (fun k => (mat μ B k * mat μ T k ^ (M-w)).trace) atTop (𝓝 (mean μ T B M w)) := by
  have c := learns μ (B :: List.replicate (M-w) T) (by simp) (by
    intro i hi
    rcases List.mem_cons.mp hi with rfl|e
    · exact hB
    rw [(List.mem_replicate.mp e).2]
    exact hT)
  simpa only [List.map_cons,List.prod_cons,List.map_replicate,List.prod_replicate,mean,mat] using c

omit [MeasurableSpace X] [BorelSpace X] [CompactSpace X] [SecondCountableTopology X] in
lemma possible_block {T B : K X} (hT : possible T) (hB : possible B) (s : ℕ)
    (i) (hi : i ∈ block T B s) : possible i := by
  rcases List.mem_append.mp hi with a|b
  · rcases List.mem_cons.mp a with rfl|e
    · exact (hB.comp continuous_swap).star
    rw [(List.mem_replicate.mp e).2]
    exact hT
  rw [List.mem_singleton.mp b]
  exact hB

lemma pair_lim {T B : K X} (hT : possible T) (hB : possible B) (M w s : ℕ) :
    Tendsto (fun k =>
      ((mat μ B k)ᴴ * mat μ T k ^ s * mat μ B k * mat μ T k ^ (M-2*w-s)).trace.re)
      atTop (𝓝 (pair μ T B M w s)) := by
  have c := learns μ (block T B s ++ List.replicate (M-2*w-s) T) (by simp [block]) (by
    intro i hi
    rcases List.mem_append.mp hi with a|b
    · exact possible_block hT hB s i a
    rw [(List.mem_replicate.mp b).2]
    exact hT)
  simpa only [Function.comp_def,block,List.map_append,List.prod_append,List.map_cons,List.prod_cons,
    List.map_replicate,List.prod_replicate,List.map_nil,List.prod_nil,mul_one,← oriented,pair,mat]
    using (Complex.continuous_re.continuousAt.tendsto.comp c)

lemma four_lim {T B : K X} (hT : possible T) (hB : possible B) (M w s : ℕ) :
    Tendsto (fun k =>
      (((mat μ B k)ᴴ * mat μ T k ^ s * mat μ B k)^2 * mat μ T k ^ (M-4*w-2*s)).trace.re)
      atTop (𝓝 (four μ T B M w s)) := by
  have c := learns μ (block T B s ++ block T B s ++ List.replicate (M-4*w-2*s) T)
    (by simp [block]) (by
      intro i hi
      rcases List.mem_append.mp hi with a|b
      · exact (List.mem_append.mp a).elim (possible_block hT hB s i) (possible_block hT hB s i)
      rw [(List.mem_replicate.mp b).2]
      exact hT)
  simpa only [Function.comp_def,block,List.map_append,List.prod_append,List.map_cons,List.prod_cons,
    List.map_replicate,List.prod_replicate,List.map_nil,List.prod_nil,mul_one,← oriented,
    four,mat,pow_two] using (Complex.continuous_re.continuousAt.tendsto.comp c)

#print axioms YM.OSGap.Quad.four_lim
end YM.OSGap.Quad
