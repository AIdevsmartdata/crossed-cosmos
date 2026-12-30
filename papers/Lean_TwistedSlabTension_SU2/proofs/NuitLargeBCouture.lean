import NuitLargeBSchwarz

/-! Pointwise overlap and Hilbert–Schmidt comparison. -/
set_option autoImplicit false
noncomputable section
namespace Area.Overlap
open MeasureTheory
set_option linter.unusedSectionVars false
set_option maxHeartbeats 650000

variable {X : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X] (μ : Measure X) [IsFiniteMeasure μ]
    {F G K U V : X → X → ℝ}

variable {J : X → X} {n t d : ℕ}

def shift (J : X → X) (K : X → X → ℝ) : X → X → ℝ := fun x => K (J x)

def twist (K : X → X → ℝ) (J : X → X) (n : ℕ) :=
  ∫ x, pow μ K n (J x) x ∂μ

lemma shift_cont (hJ : Continuous J) (hK : Continuous (Function.uncurry K)) :
    Continuous (Function.uncurry (shift J K)) :=
  value hK (hJ.comp continuous_fst) continuous_snd

lemma shift_norm (_hJ : Continuous J) (hp : MeasurePreserving J μ μ)
    (hK : Continuous (Function.uncurry K)) :
    br μ μ (shift J K) (shift J K) = br μ μ K K := by
  let f := fun x => ∫ y, K x y * K x y ∂μ
  have hc : Continuous f := under μ (f := fun x y => K x y * K x y) (hK.mul hK)
  change (∫ x, f (J x) ∂μ) = ∫ x, f x ∂μ
  exact (integral_map hp.measurable.aemeasurable
    (hc.aestronglyMeasurable (μ:=μ.map J))).symm.trans (by rw [hp.map_eq])

lemma pow_nn (pK : ∀ x y, 0 ≤ K x y) (n : ℕ) (x y : X) :
    0 ≤ pow μ K n x y := by
  induction n generalizing x y with
  | zero => exact le_rfl
  | succ n ih =>
    cases n with
    | zero => exact pK x y
    | succ k =>
      exact integral_nonneg fun z => mul_nonneg (pK x z) (ih z y)

lemma even_twist (hK : Continuous (Function.uncurry K)) (sK : ∀ x y, K x y = K y x)
    (J : X → X) (hn : 0 < n) :
    twist μ K J (2*n) = br μ μ (pow μ K n) (shift J (pow μ K n)) := by
  rw [twist,two_mul,br]
  simp only [pow_add μ hK hn hn,shift]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x =>
    integral_congr_ae (Filter.Eventually.of_forall fun y => ?_))
  dsimp only
  rw [pow_symm μ hK sK n y x,mul_comm]

lemma even_id (hK : Continuous (Function.uncurry K)) (sK : ∀ x y, K x y = K y x)
    (hn : 0 < n) :
    twist μ K id (2*n) = br μ μ (pow μ K n) (pow μ K n) :=
  even_twist μ hK sK id hn

lemma shift_join (K F : X → X → ℝ) (J : X → X) :
    shift J (join μ K F) = join μ (shift J K) F := rfl

#print axioms shift_norm
#print axioms even_twist
end Area.Overlap
