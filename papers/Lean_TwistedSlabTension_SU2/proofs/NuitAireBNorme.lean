import NuitAireBTrace

set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000

variable {X : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X]
    [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
    (μ : Measure X) [IsFiniteMeasure μ]
    {d : ℕ} {B : X → Fin d → ℝ} {K : X → X → ℝ}
    {L : X × Fin d → X × Fin d → ℝ}
    (hK : Continuous (Function.uncurry K)) (hL : Continuous (Function.uncurry L))
    (hB : Continuous B) (sK : ∀ x y, K x y = K y x) (sL : ∀ x y, L x y = L y x)
    (bB : ∀ x, ∑ i, (B x i)^2 ≤ 1)
    {m n u s M : ℕ}

local notation "λₘ" => μ.prod (Measure.count (α := Fin d))

def scale {U : Type} (a : ℝ) (A : U → U → ℝ) : U → U → ℝ :=
  fun x y => a⁻¹ * A x y

lemma scale_continuous {A : X → X → ℝ} (a : ℝ) (hA : Continuous (Function.uncurry A)) :
    Continuous (Function.uncurry (scale a A)) :=
  continuous_const.mul hA

lemma scale_br (a b : ℝ) (A C : X → X → ℝ) :
    br μ μ (scale a A) (scale b C) = (a*b)⁻¹ * br μ μ A C := by
  unfold scale
  rw [br_scale,br_swap,br_scale,br_swap,mul_inv,← mul_assoc,mul_comm b⁻¹]

variable {r : ℕ → ℝ} {a : ℝ} (ha : 0 < a)
    (hy : ∀ i : ℕ, 0 < i → Z μ K i = a^i * (1+r i))
    (hr : ∀ i : ℕ, 0 < i → 0 ≤ r i)

include hK sK ha hy in
lemma power_br (hm : 0 < m) (hn : 0 < n) :
    br μ μ (scale (a^m) (pow μ K m)) (scale (a^n) (pow μ K n)) = 1+r (m+n) := by
  rw [scale_br,br_pow μ hK sK hm hn,← _root_.pow_add,hy (m+n) (by omega),
    inv_mul_cancel_left₀ (by positivity)]

include hK sK ha hy hr in
lemma power_diff (hm : 0 < m) (hn : 0 < n) :
    let A := scale (a^m) (pow μ K m)
    let C := scale (a^n) (pow μ K n)
    br μ μ (fun x y => A x y - C x y) (fun x y => A x y - C x y) ≤
      r (2*m) + r (2*n) := by
  dsimp only
  rw [br_diff μ μ (scale_continuous _ (pow_continuous μ hK m))
      (scale_continuous _ (pow_continuous μ hK n)), power_br μ hK sK ha hy hm hm,
    power_br μ hK sK ha hy hn hn,power_br μ hK sK ha hy hm hn,two_mul m,two_mul n]
  linarith only [hr (m+n) (by omega)]

include ha in
lemma scale_diag {A : X → X → ℝ} {x : ℝ}
    (hu : br μ μ A A ≤ a^(2*s)*(1+x)) :
    br μ μ (scale (a^s) A) (scale (a^s) A) ≤ 1+x := by
  rw [scale_br,← _root_.pow_add,← two_mul,inv_mul_le_iff₀ (by positivity)]
  exact hu

#print axioms power_diff
end Area
