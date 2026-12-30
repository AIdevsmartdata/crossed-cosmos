import NuitLargeBMinimum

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

lemma moving (hU : Continuous (Function.uncurry U)) (hV : Continuous (Function.uncurry V))
    (hK : Continuous (Function.uncurry K)) (sK : ∀ x y, K x y = K y x)
    (pK : ∀ x y, 0 ≤ K x y) (pU : ∀ x y, 0 ≤ U x y) (pV : ∀ x y, 0 ≤ V x y)
    (he : br μ μ V V = br μ μ U U) :
    br μ μ (join μ U K) (join μ V K) ^ 2 ≤
      4 * (br μ μ (join μ (join μ U K) K) (join μ (join μ V K) K) * br μ μ U U) := by
  let F := join μ U K
  let G := join μ V K
  let H := overlap F G
  let Q := join μ H K
  have hF := join_continuous μ hU hK
  have hG := join_continuous μ hV hK
  have hH := overlap_cont hF hG
  have hQ := join_continuous μ hH hK
  have pF : ∀ x y, 0 ≤ F x y :=
    fun x y => integral_nonneg fun z => mul_nonneg (pU x z) (pK z y)
  have pG : ∀ x y, 0 ≤ G x y :=
    fun x y => integral_nonneg fun z => mul_nonneg (pV x z) (pK z y)
  have hx : br μ μ Q U = br μ μ H F := by
    rw [show Q = join μ H K from rfl,br_join μ μ μ hH hK hU,rev_symm sK]
  have hy : br μ μ Q V = br μ μ H G := by
    rw [show Q = join μ H K from rfl,br_join μ μ μ hH hK hV,rev_symm sK]
  obtain ⟨hl,hu⟩ := br_bounds μ hF hG pF pG
  have hh : br μ μ F G ≤ br μ μ Q U + br μ μ Q V := by rw [hx,hy]; exact hu
  have hs := square_bound μ hF hG hK pF pG pK
  calc
    _ ≤ (br μ μ Q U + br μ μ Q V)^2 := pow_le_pow_left₀ hl hh 2
    _ ≤ 4 * (br μ μ Q Q * br μ μ U U) := by
      have ha := br_cauchy μ μ hQ hU
      have hb := br_cauchy μ μ hQ hV
      rw [he] at hb
      change br μ μ Q U ^ 2 ≤ br μ μ Q Q * br μ μ U U at ha
      change br μ μ Q V ^ 2 ≤ br μ μ Q Q * br μ μ U U at hb
      linarith only [ha,hb,sq_nonneg (br μ μ Q U - br μ μ Q V)]
    _ ≤ _ := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right hs (br_nonneg _ _ _)) (by norm_num)

#print axioms moving
end Area.Overlap
