import NuitGazCopiesSegment
import NuitGazCopiesSwap

/-!
Physical one-band and two-band formulas before integrating over the
section endpoints. The measure on temporal links is invariant under
the inverse appearing in the second band.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory Disk Disk.Wilson
open scoped BigOperators
set_option maxHeartbeats 590000
set_option maxRecDepth 4096

lemma inverse_preserving (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] :
    MeasurePreserving (fun u : U k L => u⁻¹) (ν k L) (ν k L) := by
  unfold ν
  have := inverse_haar S.El
  exact measurePreserving_pi _ _ fun (_ : Fin k) =>
    measurePreserving_pi _ _ fun (_ : Site L) => Measure.measurePreserving_inv (haarP S.El)

lemma front_zero : Front {0} := by unfold Front; decide
lemma front_two : Front {0,2} := by unfold Front; decide
lemma mirror_zero : ({0} : Mark) ∪ mirrorMarks {0} = {0,1} := by decide
lemma mirror_two : ({0,2} : Mark) ∪ mirrorMarks {0,2} = Finset.univ := by decide
lemma flip_two : flipMarks {0,1} = {0,2} := by decide
lemma flip_all : flipMarks Finset.univ = Finset.univ := by decide

variable {N M v k : ℕ} [NeZero N] [NeZero v]
  [∀ i, NeZero (layout N M i)] [∀ i, NeZero (sides N M N i)]

theorem marked_one_band (hN : 4 ≤ N) (he : Even N) (hM : 0 < M) (hv : N ≤ v)
    (β : ℝ) (f : View N k → ℝ) (E : Mark) (hE : Front E) :
    marked β f E M v = ∫ z : Pile k N M v,
      pileWeight k (layout N M) β z *
      markFn β f E (fun t => (z ⟨t.val,by omega⟩).1)
        (fun t => (z ⟨t.val,by omega⟩).2)
      ∂pileLaw k (layout N M) v := by
  haveI := sides_pos (N := N) (by omega) hM (t := v) (by omega)
  rw [marked_pile (by omega) hM (by omega)]
  exact integral_congr_ae (Filter.Eventually.of_forall fun z =>
    congrArg (_ * ·) (markFn_fwd hN he hv β f E hE z))

theorem marked_pair_band (hN : 4 ≤ N) (he : Even N) (hM : 0 < M) (hv : N ≤ v)
    (β : ℝ) (f : View N k → ℝ) (E : Mark) (hE : Front E) :
    marked β f (E ∪ mirrorMarks E) M v = ∫ z : Pile k N M v,
      pileWeight k (layout N M) β z *
      (markFn β f E (fun t => (z ⟨t.val,by omega⟩).1)
        (fun t => (z ⟨t.val,by omega⟩).2) *
      markFn β f E (fun t => (z (-⟨t.val,by omega⟩)).1)
        (fun t => (z (-⟨t.val + 1,by omega⟩)).2⁻¹))
      ∂pileLaw k (layout N M) v := by
  haveI := sides_pos (N := N) (by omega) hM (t := v) (by omega)
  rw [marked_pile (by omega) hM (by omega)]
  exact integral_congr_ae (Filter.Eventually.of_forall fun z =>
    congrArg (_ * ·) (markFn_pair hN he hv β f E hE z))

#print axioms marked_one_band
#print axioms marked_pair_band
#print axioms inverse_preserving
end YM.Copies.TwoSigns.Bare
