import NuitAireBProduit

/-! Positive powers and reversal of symmetric continuous kernels. -/
set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false

variable {X : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X] (μ : Measure X) [IsFiniteMeasure μ]
    {K : X → X → ℝ} (hK : Continuous (Function.uncurry K))

lemma pow_step {n : ℕ} (hn : 0 < n) :
    pow μ K (n+1) = join μ K (pow μ K n) := by
  cases n with
  | zero => omega
  | succ n => rfl

include hK

lemma pow_continuous (n : ℕ) : Continuous (Function.uncurry (pow μ K n)) := by
  induction n with
  | zero => exact continuous_const
  | succ n ih =>
    by_cases hn : 0 < n
    · rw [pow_step μ hn]
      exact join_continuous μ hK ih
    · rw [show n = 0 by omega]
      exact hK

lemma pow_join {m n : ℕ} (hm : 0 < m) (hn : 0 < n) :
    pow μ K (m+n) = join μ (pow μ K m) (pow μ K n) := by
  induction m with
  | zero => omega
  | succ m ih =>
    by_cases h : 0 < m
    · rw [Nat.succ_add,pow_step μ (show 0 < m+n by omega),ih h,pow_step μ h,
        join_assoc μ μ hK (pow_continuous μ hK m) (pow_continuous μ hK n)]
    · rw [show m=0 by omega, Nat.zero_add, Nat.one_add]
      exact pow_step μ hn

lemma pow_add {m n : ℕ} (hm : 0 < m) (hn : 0 < n) (x y : X) :
    pow μ K (m+n) x y = ∫ z, pow μ K m x z * pow μ K n z y ∂μ := by
  rw [pow_join μ hK hm hn]
  rfl

lemma pow_symm (hs : ∀ x y, K x y = K y x) (n : ℕ) (x y : X) :
    pow μ K n x y = pow μ K n y x := by
  induction n generalizing x y with
  | zero => rfl
  | succ n ih =>
    by_cases h : 0 < n
    · conv_lhs => rw [pow_add μ hK h (by omega : 0 < 1)]
      conv_rhs => rw [Nat.add_comm, pow_add μ hK (by omega : 0 < 1) h]
      refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
      change pow μ K n x z * K z y = K y z * pow μ K n z x
      rw [ih,hs z y,mul_comm]
    · rw [show n=0 by omega]
      exact hs x y

#print axioms pow_add
#print axioms pow_symm
end Area
