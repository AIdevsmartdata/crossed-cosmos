import NuitAireBSchwarz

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

def overlap (F G : X → X → ℝ) : X → X → ℝ := fun x y => min (F x y) (G x y)

lemma overlap_cont (hF : Continuous (Function.uncurry F)) (hG : Continuous (Function.uncurry G)) :
    Continuous (Function.uncurry (overlap F G)) := hF.min hG

lemma br_bounds (hF : Continuous (Function.uncurry F)) (hG : Continuous (Function.uncurry G))
    (pF : ∀ x y, 0 ≤ F x y) (pG : ∀ x y, 0 ≤ G x y) :
    0 ≤ br μ μ F G ∧
    br μ μ F G ≤ br μ μ (overlap F G) F + br μ μ (overlap F G) G := by
  have hh := overlap_cont hF hG
  refine ⟨integral_nonneg fun x => integral_nonneg fun y => mul_nonneg (pF x y) (pG x y), ?_⟩
  rw [br_prod μ μ hF hG,br_prod μ μ hh hF,br_prod μ μ hh hG]
  refine le_trans ?_ (integral_add (finite (μ.prod μ) (hh.mul hF)) (finite _ (hh.mul hG))).le
  refine integral_mono (finite _ (hF.mul hG))
    ((finite _ (hh.mul hF)).add (finite _ (hh.mul hG))) ?_
  rintro ⟨x,y⟩
  change F x y * G x y ≤ min (F x y) (G x y) * F x y + min (F x y) (G x y) * G x y
  rcases le_total (F x y) (G x y) with h|h
  · rw [min_eq_left h]
    exact le_add_of_nonneg_left (mul_self_nonneg _)
  · rw [min_eq_right h,mul_comm (F x y)]
    exact le_add_of_nonneg_right (mul_self_nonneg _)

lemma join_bound (hF : Continuous (Function.uncurry F)) (hG : Continuous (Function.uncurry G))
    (hK : Continuous (Function.uncurry K)) (pK : ∀ x y, 0 ≤ K x y)
    (h : ∀ x y, F x y ≤ G x y) (x y : X) :
    join μ F K x y ≤ join μ G K x y := by
  refine integral_mono (finite _ ((value hF continuous_const continuous_id).mul
    (value hK continuous_id continuous_const))) (finite _ ((value hG continuous_const continuous_id).mul
      (value hK continuous_id continuous_const))) ?_
  exact fun z => mul_le_mul_of_nonneg_right (h x z) (pK z y)

lemma square_bound (hF : Continuous (Function.uncurry F)) (hG : Continuous (Function.uncurry G))
    (hK : Continuous (Function.uncurry K))
    (pF : ∀ x y, 0 ≤ F x y) (pG : ∀ x y, 0 ≤ G x y) (pK : ∀ x y, 0 ≤ K x y) :
    br μ μ (join μ (overlap F G) K) (join μ (overlap F G) K) ≤
    br μ μ (join μ F K) (join μ G K) := by
  have hh := overlap_cont hF hG
  have h := join_continuous μ hh hK
  have ha := join_continuous μ hF hK
  have hb := join_continuous μ hG hK
  rw [br_prod μ μ h h,br_prod μ μ ha hb]
  refine integral_mono (finite _ (h.mul h)) (finite _ (ha.mul hb)) ?_
  rintro ⟨x,y⟩
  have hx := join_bound μ hh hF hK pK (fun _ _ => min_le_left _ _) x y
  have hy := join_bound μ hh hG hK pK (fun _ _ => min_le_right _ _) x y
  have hn : 0 ≤ join μ (overlap F G) K x y :=
    integral_nonneg fun z => mul_nonneg (le_min (pF x z) (pG x z)) (pK z y)
  exact mul_le_mul hx hy hn (hn.trans hx)

#print axioms square_bound
end Area.Overlap
