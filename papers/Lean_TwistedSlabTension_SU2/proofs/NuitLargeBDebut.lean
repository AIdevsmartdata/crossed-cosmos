import NuitLargeBCouture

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

theorem advance (hK : Continuous (Function.uncurry K)) (sK : ∀ x y, K x y = K y x)
    (pK : ∀ x y, 0 ≤ K x y) (hJ : Continuous J) (hp : MeasurePreserving J μ μ)
    (hn : 0 < n) :
    twist μ K J (2*(n+d)) ^ 2 ≤
      4 * (twist μ K J (2*(n+d+d)) * twist μ K id (2*n)) := by
  have hc := pow_continuous μ hK n
  have hs := shift_cont hJ hc
  have hx := shift_norm μ hJ hp hc
  have hy := pow_nn μ pK n
  have hz : ∀ x y, 0 ≤ shift J (pow μ K n) x y := fun x y => hy (J x) y
  by_cases hd : 0 < d
  · rw [even_twist μ hK sK J (show 0 < n+d by omega),
      even_twist μ hK sK J (show 0 < n+d+d by omega),even_id μ hK sK hn,
      pow_join μ hK (show 0 < n+d by omega) hd,pow_join μ hK hn hd,
      shift_join,shift_join,shift_join]
    exact moving μ hc hs (pow_continuous μ hK d) (pow_symm μ hK sK d)
      (pow_nn μ pK d) hy hz hx
  · rw [show d = 0 by omega,Nat.add_zero,
      even_twist μ hK sK J hn,even_id μ hK sK hn]
    have hb := br_cauchy μ μ hc hs
    rw [hx,← sq] at hb
    have hu := le_of_pow_le_pow_left₀ (by decide : (2:ℕ) ≠ 0) (br_nonneg μ μ _) hb
    have hl := (br_bounds μ hc hs hy hz).1
    rw [sq]
    exact (mul_le_mul_of_nonneg_left hu hl).trans
      (le_mul_of_one_le_left (mul_nonneg hl (br_nonneg _ _ _)) (by norm_num))

#print axioms advance
end Area.Overlap
