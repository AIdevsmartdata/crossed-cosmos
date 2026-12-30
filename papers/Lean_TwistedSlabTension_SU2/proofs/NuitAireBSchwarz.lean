import NuitAireBInterne

set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false
set_option maxHeartbeats 800000

variable {X Y U V : Type} [TopologicalSpace X] [T2Space X] [TopologicalSpace Y] [T2Space Y]
    [TopologicalSpace U] [T2Space U] [TopologicalSpace V] [T2Space V]
    [MeasurableSpace X] [BorelSpace X] [CompactSpace X]
    [MeasurableSpace Y] [BorelSpace Y] [CompactSpace Y]
    [MeasurableSpace U] [BorelSpace U] [CompactSpace U]
    [MeasurableSpace V] [BorelSpace V] [CompactSpace V]
    [SecondCountableTopology X] [SecondCountableTopology Y]
    [SecondCountableTopology U] [SecondCountableTopology V]
    (μ : Measure X) [IsFiniteMeasure μ] (ν : Measure Y) [IsFiniteMeasure ν]
    (ρ : Measure U) [IsFiniteMeasure ρ] (σ : Measure V) [IsFiniteMeasure σ]

lemma br_cauchy {A B : X → Y → ℝ} (hA : Continuous (Function.uncurry A))
    (hB : Continuous (Function.uncurry B)) :
    br μ ν A B ^ 2 ≤ br μ ν A A * br μ ν B B := by
  have h : ∀ t : ℝ, 0 ≤ br μ ν B B * (t * t) + (-2 * br μ ν A B) * t + br μ ν A A := by
    intro t
    have hc : Continuous (Function.uncurry fun x y => t * B x y) :=
      continuous_const.mul hB
    have hx := br_nonneg μ ν (fun x y => A x y - t * B x y)
    rw [br_diff μ ν hA hc,br_scale,br_swap _ _ _ B,br_scale,br_scale] at hx
    linarith only [hx]
  have h' := discrim_le_zero h
  unfold discrim at h'
  linarith only [h']

lemma br_join {A : X → Y → ℝ} {B : Y → U → ℝ} {C : X → U → ℝ}
    (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B))
    (hC : Continuous (Function.uncurry C)) :
    br μ ρ (join ν A B) C = br μ ν A (join ρ C (rev B)) := by
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  simp only [join,rev,← integral_const_mul,← integral_mul_const]
  have hi : Integrable (Function.uncurry fun z y => A x y * B y z * C x z) (ρ.prod ν) :=
    finite _ (((value hA continuous_const continuous_snd).mul
      (value hB continuous_snd continuous_fst)).mul (value hC continuous_const continuous_fst))
  rw [integral_integral_swap hi]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y =>
    integral_congr_ae (Filter.Eventually.of_forall fun z => ?_))
  ring

lemma br_join_left {A : X → Y → ℝ} {B : Y → U → ℝ} {C : X → U → ℝ}
    (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B))
    (hC : Continuous (Function.uncurry C)) :
    br μ ρ (join ν A B) C = br ν ρ B (join μ (rev A) C) := by
  rw [br_rev μ ρ (join_continuous ν hA hB) hC,rev_join,
    br_join ρ ν μ (rev_continuous hB) (rev_continuous hA) (rev_continuous hC),
    br_rev ν ρ hB (join_continuous μ (rev_continuous hA) hC),rev_join]

lemma br_square {A : X → Y → ℝ} {B : Y → U → ℝ}
    (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B)) :
    br μ ρ (join ν A B) (join ν A B) =
      br ν ν (join μ (rev A) A) (join ρ B (rev B)) := by
  rw [br_join μ ν ρ hA hB (join_continuous ν hA hB),
      ← join_assoc ν ρ hA hB (rev_continuous hB),br_swap,
      br_join_left μ ν ν hA (join_continuous ρ hB (rev_continuous hB)) hA,
      br_swap]

#print axioms br_cauchy
#print axioms br_square
end Area
