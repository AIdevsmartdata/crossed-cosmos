import NuitAireB

/-! Composition and associativity of continuous real kernels. -/
set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false

variable {X Y U V : Type} [TopologicalSpace X] [T2Space X] [TopologicalSpace Y] [T2Space Y]
    [TopologicalSpace U] [T2Space U] [TopologicalSpace V] [T2Space V]

lemma value {A : X → Y → ℝ} (hA : Continuous (Function.uncurry A))
    {x : U → X} {y : U → Y} (hx : Continuous x) (hy : Continuous y) :
    Continuous (fun p => A (x p) (y p)) :=
  hA.comp (hx.prodMk hy)

variable [MeasurableSpace Y] [BorelSpace Y] [CompactSpace Y]
    [SecondCountableTopology Y] (μ : Measure Y) [IsFiniteMeasure μ]

lemma finite {f : Y → ℝ} (hf : Continuous f) : Integrable f μ :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

lemma under [FirstCountableTopology X] [CompactSpace X] {f : X → Y → ℝ} (hf : Continuous (Function.uncurry f)) :
    Continuous (fun x => ∫ y, f x y ∂μ) := by
  have h := continuous_parametric_integral_of_continuous
    (μ := μ) (f := f) hf isCompact_univ
  simpa only [Measure.restrict_univ] using h

def join (A : X → Y → ℝ) (B : Y → U → ℝ) : X → U → ℝ :=
  fun x z => ∫ y, A x y * B y z ∂μ

lemma join_continuous [FirstCountableTopology X] [FirstCountableTopology U]
    [CompactSpace X] [CompactSpace U] {A : X → Y → ℝ} {B : Y → U → ℝ}
    (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B)) :
    Continuous (Function.uncurry (join μ A B)) := by
  refine under μ (f := fun p : X × U => fun y => A p.1 y * B y p.2) ?_
  exact (value hA (continuous_fst.comp continuous_fst) continuous_snd).mul
    (value hB continuous_snd (continuous_snd.comp continuous_fst))

variable [MeasurableSpace U] [BorelSpace U] [CompactSpace U]
    [SecondCountableTopology U] (ν : Measure U) [IsFiniteMeasure ν]

lemma join_assoc {A : X → Y → ℝ} {B : Y → U → ℝ} {C : U → V → ℝ}
    (hA : Continuous (Function.uncurry A)) (hB : Continuous (Function.uncurry B))
    (hC : Continuous (Function.uncurry C)) :
    join μ A (join ν B C) = join ν (join μ A B) C := by
  funext x z
  simp only [join, ← integral_const_mul, ← integral_mul_const, ← mul_assoc]
  refine integral_integral_swap (finite _ ?_)
  exact ((value hA continuous_const continuous_fst).mul
    (value hB continuous_fst continuous_snd)).mul
      (value hC continuous_snd continuous_const)

#print axioms join_assoc
end Area
