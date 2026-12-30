import NuitAireBPuissances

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

def rev (A : X → Y → ℝ) : Y → X → ℝ := fun y x => A x y

lemma rev_continuous {A : X → Y → ℝ} (hA : Continuous (Function.uncurry A)) :
    Continuous (Function.uncurry (rev A)) :=
  value hA continuous_snd continuous_fst

lemma rev_join (A : X → Y → ℝ) (B : Y → U → ℝ) :
    rev (join ν A B) = join ν (rev B) (rev A) := by
  funext u x
  exact integral_congr_ae (Filter.Eventually.of_forall fun y => mul_comm (A x y) (B y u))

lemma rev_symm {A : X → X → ℝ} (hs : ∀ x y, A x y = A y x) : rev A = A :=
  funext fun _ => funext fun _ => hs _ _

def br (A B : X → Y → ℝ) : ℝ := ∫ x, ∫ y, A x y * B x y ∂ν ∂μ

lemma br_swap (A B : X → Y → ℝ) : br μ ν A B = br μ ν B A := by
  simp only [br, mul_comm]

lemma br_nonneg (A : X → Y → ℝ) : 0 ≤ br μ ν A A :=
  integral_nonneg fun _ => integral_nonneg fun _ => mul_self_nonneg _

variable {A B C : X → Y → ℝ}

lemma br_prod (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B)) :
    br μ ν A B = ∫ p : X × Y, A p.1 p.2 * B p.1 p.2 ∂μ.prod ν := by
  exact (integral_prod _ (finite _ (hA.mul hB))).symm

lemma br_rev (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B)) :
    br μ ν A B = br ν μ (rev A) (rev B) :=
  integral_integral_swap (finite _ (hA.mul hB))

lemma br_sub (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B))
    (hC : Continuous (Function.uncurry C)) :
    br μ ν A (fun x y => B x y - C x y) = br μ ν A B - br μ ν A C := by
  rw [br_prod μ ν hA (show Continuous (Function.uncurry fun x y => B x y - C x y) from
    hB.sub hC),br_prod μ ν hA hB,br_prod μ ν hA hC]
  simp only [mul_sub]
  exact integral_sub (finite _ (hA.mul hB)) (finite _ (hA.mul hC))

lemma br_scale (A B : X → Y → ℝ) (c : ℝ) :
    br μ ν A (fun x y => c * B x y) = c * br μ ν A B := by
  simp only [br, mul_left_comm _ c, integral_const_mul]

lemma br_diff (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B)) :
    br μ ν (fun x y => A x y - B x y) (fun x y => A x y - B x y) =
      br μ ν A A + br μ ν B B - 2*br μ ν A B := by
  have hD : Continuous (Function.uncurry fun x y => A x y - B x y) := hA.sub hB
  rw [br_sub μ ν hD hA hB,br_swap _ _ _ A,br_swap _ _ _ B,br_sub μ ν hA hA hB,
      br_sub μ ν hB hA hB,br_swap _ _ B A]
  ring

#print axioms br_diff
end Area
