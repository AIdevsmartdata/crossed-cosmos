import NuitAireCModele
import NuitAireCUn

/-! The two orientations of a rectangle. In the first the positive
step is decorated throughout the measured part. In the second the
unmeasured part alone retains the positive step. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
set_option maxRecDepth 3000

variable {X H : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X]
    [TopologicalSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [CompactSpace H] [SecondCountableTopology H] {d n : ℕ}
    {p q : X → H → X → ℝ} {R : H → Mat d} {B : X → Fin d → ℝ}

variable (μ : Measure X) (ν : Measure H)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

variable [Inv H] (hi : MeasurePreserving Inv.inv ν ν)
    {Y E : ℕ → ℝ} {w : ℕ → ℕ → ℝ}
include hi

lemma scalar_model (hp : Cts p) (hq : Cts q)
    (hps : ∀ x h y, p y h⁻¹ x = p x h y) (hqs : ∀ x h y, q y h⁻¹ x = q x h y)
    {b : X → ℝ} (hc : Continuous b) (hb : ∀ x, |b x| ≤ 1)
    (hy : ∀ M, 0 < M → Y M = ∫ z, product p z ∂vol μ ν M)
    (hw : ∀ u M, 0 < u → ∀ hm : u < M,
      w u M = ∫ z : Pair X H M,
        mixed p q u z * (b (z.1 ⟨0,by omega⟩) * b (z.1 ⟨u,hm⟩)) ∂vol μ ν M)
    (he : ∀ M, 0 < M → E M = ∫ z, product q z ∂vol μ ν M) :
    Model Y w E := by
  refine model μ ν hi hp hq (R := fun _ => (1 : Mat 1)) (B := fun x _ => b x)
    continuous_const (continuous_pi fun _ => hc) hps hqs
    (fun _ => one_inv) ?_ hy ?_ ?_
  · intro x
    have hu := sq_le_sq.mpr (show |b x| ≤ |(1 : ℝ)| by simpa using hb x)
    simpa using hu
  · intro u M hu hm
    simp_rw [insert_one]
    exact hw u M hu hm
  · intro M hm
    simp_rw [winding_one]
    exact he M hm

lemma matrix_model (hp : Cts p) (hR : Continuous R) (hB : Continuous B)
    (hps : ∀ x h y, p y h⁻¹ x = p x h y)
    (ht : ∀ h i j, R h⁻¹ i j = R h j i)
    (hb : ∀ x, ∑ i, B x i ^ 2 ≤ 1)
    (hy : ∀ M, 0 < M → Y M = ∫ z, product p z ∂vol μ ν M)
    (hw : ∀ u M, 0 < u → ∀ hm : u < M, w u M = ∫ z : Pair X H M, product p z *
        (∑ i, ∑ j, B (z.1 ⟨0,by omega⟩) i *
           ((List.ofFn fun k : Fin u => R (z.2 (Fin.castLE hm.le k))).prod) i j *
           B (z.1 ⟨u,hm⟩) j) ∂vol μ ν M)
    (he : ∀ M, 0 < M → E M = ∫ z, winding p R z ∂vol μ ν M) :
    Model Y w E := by
  refine model μ ν hi hp hp hR hB hps hps ht hb hy ?_ he
  intro u M hu hm
  simp_rw [insert,mixed_self]
  exact hw u M hu hm

#print axioms scalar_model
#print axioms matrix_model
end Area.Cycle
