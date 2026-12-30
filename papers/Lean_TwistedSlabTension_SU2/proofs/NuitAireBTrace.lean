import NuitAireBSchwarz
import NuitAireBCouleurs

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

include hK sK in
lemma br_pow (hm : 0 < m) (hn : 0 < n) :
    br μ μ (pow μ K m) (pow μ K n) = Z μ K (m+n) := by
  simp only [Z,br,pow_add μ hK hm hn]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x =>
    integral_congr_ae (Filter.Eventually.of_forall fun y =>
      congrArg (fun t => pow μ K m x y * t) (pow_symm μ hK sK n x y)))

include hK sK in
lemma br_self (hn : 0 < n) :
    br μ μ (pow μ K n) (pow μ K n) = Z μ K (2*n) := by
  rw [two_mul,br_pow μ hK sK hn hn]

include hK sK in
lemma W_br (L : X × Fin d → X × Fin d → ℝ) (B : X → Fin d → ℝ) (u M : ℕ) :
    W μ K L B u M = br μ μ
      (project B (beam B (pow λₘ L u))) (pow μ K (M-u)) := by
  refine integral_congr_ae (Filter.Eventually.of_forall fun x =>
    integral_congr_ae (Filter.Eventually.of_forall fun y => ?_))
  dsimp only
  rw [pow_symm μ hK sK (M-u) y x]
  congr 1
  simp only [project,beam,rev,Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

include hL sL hB in
lemma join_beam (hu : 0 < u) :
    join λₘ (rev (beam B (pow λₘ L u))) (beam B (pow λₘ L u)) =
      project B (beam B (pow λₘ L (2*u))) := by
  have hh := pow_continuous λₘ hL u
  have hr : rev (beam B (pow λₘ L u)) = project B (pow λₘ L u) := by
    change project B (rev (pow λₘ L u)) = _
    rw [rev_symm (pow_symm λₘ hL sL u)]
  rw [hr,two_mul,pow_join λₘ hL hu hu,beam_join λₘ B hh hh,
    project_join λₘ B hh (beam_continuous hB hh)]

#print axioms W_br
#print axioms join_beam
end Area
