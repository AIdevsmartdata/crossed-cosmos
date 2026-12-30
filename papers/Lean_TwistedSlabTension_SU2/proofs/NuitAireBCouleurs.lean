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

variable {d : ℕ} {B : X → Fin d → ℝ}

def project (B : X → Fin d → ℝ) (A : X × Fin d → Y → ℝ) : X → Y → ℝ :=
  fun x y => ∑ i, B x i * A (x,i) y

def beam (B : X → Fin d → ℝ) (A : Y → X × Fin d → ℝ) : Y → X → ℝ :=
  rev (project B (rev A))

lemma project_continuous {A : X × Fin d → Y → ℝ}
    (hB : Continuous B) (hA : Continuous (Function.uncurry A)) :
    Continuous (Function.uncurry (project B A)) := by
  change Continuous (fun p : X × Y => ∑ i, B p.1 i * A (p.1,i) p.2)
  apply continuous_finsetSum
  intro i _
  exact ((continuous_apply i).comp (hB.comp continuous_fst)).mul
    (value hA (continuous_fst.prodMk continuous_const) continuous_snd)

lemma beam_continuous {A : Y → X × Fin d → ℝ}
    (hB : Continuous B) (hA : Continuous (Function.uncurry A)) :
    Continuous (Function.uncurry (beam B A)) :=
  rev_continuous (project_continuous hB (rev_continuous hA))

lemma project_join {A : X × Fin d → Y → ℝ} {C : Y → U → ℝ} (B : X → Fin d → ℝ)
    (hA : Continuous (Function.uncurry A)) (hC : Continuous (Function.uncurry C)) :
    project B (join ν A C) = join ν (project B A) C := by
  funext x z
  simp only [project,join,Finset.sum_mul,← integral_const_mul,← mul_assoc]
  refine (integral_finsetSum _ fun i _ => finite _ ?_).symm
  exact (continuous_const.mul (value hA continuous_const continuous_id)).mul
    (value hC continuous_id continuous_const)

lemma beam_join {A : U → Y → ℝ} {C : Y → X × Fin d → ℝ} (B : X → Fin d → ℝ)
    (hA : Continuous (Function.uncurry A)) (hC : Continuous (Function.uncurry C)) :
    beam B (join ν A C) = join ν A (beam B C) := by
  rw [beam,rev_join,project_join ν B (rev_continuous hC) (rev_continuous hA),rev_join]
  rfl

lemma project_square {A : X × Fin d → Y → ℝ}
    (hb : ∀ x, ∑ i, (B x i)^2 ≤ 1) (x : X) (y : Y) :
    project B A x y * project B A x y ≤ ∑ i, A (x,i) y * A (x,i) y := by
  have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (B x) (fun i => A (x,i) y)
  simp only [sq] at h hb
  exact h.trans (mul_le_of_le_one_left
    (Finset.sum_nonneg fun _ _ => mul_self_nonneg _) (hb x))

lemma count_sum {d : ℕ} (f : Fin d → ℝ) :
    (∫ i, f i ∂Measure.count) = ∑ i, f i := by
  simp [integral_fintype]

lemma br_project {A : X × Fin d → Y → ℝ}
    (hB : Continuous B) (hb : ∀ x, ∑ i, (B x i)^2 ≤ 1)
    (hA : Continuous (Function.uncurry A)) :
    br μ ν (project B A) (project B A) ≤ br (μ.prod Measure.count) ν A A := by
  have hc := project_continuous hB hA
  rw [br_rev μ ν hc hc,br_rev (μ.prod Measure.count) ν hA hA,br,br]
  apply integral_mono
  · exact finite _ (under _ ((rev_continuous hc).mul (rev_continuous hc)))
  · exact finite _ (under _ ((rev_continuous hA).mul (rev_continuous hA)))
  intro y
  have hi : Continuous (fun p : X × Fin d => A p y * A p y) :=
    (value hA continuous_id continuous_const).mul (value hA continuous_id continuous_const)
  simp only [rev]
  rw [integral_prod _ (finite _ hi)]
  apply integral_mono
  · exact finite _ ((value hc continuous_id continuous_const).mul
      (value hc continuous_id continuous_const))
  · exact finite _ (under _ hi)
  intro x
  simp only [count_sum]
  exact project_square hb x y

lemma br_beam {A : Y → X × Fin d → ℝ}
    (hB : Continuous B) (hb : ∀ x, ∑ i, (B x i)^2 ≤ 1)
    (hA : Continuous (Function.uncurry A)) :
    br ν μ (beam B A) (beam B A) ≤ br ν (μ.prod Measure.count) A A := by
  have hc := beam_continuous hB hA
  rw [br_rev ν μ hc hc,br_rev ν _ hA hA]
  exact br_project μ ν hB hb (rev_continuous hA)

#print axioms br_beam
end Area
