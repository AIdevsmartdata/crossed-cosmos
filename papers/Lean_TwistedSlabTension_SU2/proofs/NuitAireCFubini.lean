import NuitAireC

/-! A single marked path can be closed directly, even for one edge.
The complementary path used in the insertion formula has positive length. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
variable {X H : Type} [MeasurableSpace X] [MeasurableSpace H] {n l d : ℕ}

lemma good_sum {ι : Type} [Fintype ι] (F : ι → Read X H n)
    (hF : ∀ i, Good (F i)) : Good (∑ i, F i) := by
  choose c hc using fun i => (hF i).2
  refine ⟨?_, ∑ i, c i, fun x h => ?_⟩
  · simp only [Function.uncurry_def, Finset.sum_apply]
    exact Finset.measurable_sum _ fun i _ => (hF i).1
  · simp only [Finset.sum_apply]
    exact (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => hc i x h)

lemma close_first (F : Read X H (n+1)) (x : X) (p : Raw X H n) :
    close F (first (x,p)) = atEnds F x x p := by
  apply congrArg₂ F _ rfl
  funext i
  change (Fin.snoc (fun j => (first (x,p) j).1) (first (x,p) 0).1 :
    Fin (n+1+1) → X) i = ends x x p.1 i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · rw [Fin.snoc_last, ends_last]
    simp [first]
  · rw [Fin.snoc_castSucc,ends_cast]
    rfl

variable (μ : Measure X) (ν : Measure H)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

lemma ker_sum {ι : Type} [Fintype ι] (F : ι → Read X H (n+1))
    (hF : ∀ i, Good (F i)) (x y : X) :
    ker μ ν n (∑ i, F i) x y = ∑ i, ker μ ν n (F i) x y := by
  rw [ker_eq_raw μ ν (good_sum F hF)]
  simp_rw [fun i => ker_eq_raw μ ν (hF i) x y]
  simp only [atEnds,Finset.sum_apply]
  refine integral_finsetSum _ fun i _ => ?_
  have hm : Measurable (atEnds (F i) x y) :=
    (atEnds_meas (hF i)).comp (f := fun p : Raw X H n => ((x,y),p))
      (measurable_const.prodMk measurable_id)
  obtain ⟨c,hc⟩ := atEnds_bdd (hF i) x y
  exact MassGap.KernelPower.integrable_of_bdd hm (C := c) hc

lemma single_cycle (F : Read X H (n+1)) (hF : Good F) :
    (∫ z, close F z ∂law (μ.prod ν) (n+1)) = ∫ x, ker μ ν n F x x ∂μ := by
  have hp := first_mp μ ν n
  have hm := close_meas hF
  obtain ⟨C,hC⟩ := close_bdd hF
  have hi : Integrable (fun p : X × Raw X H n => close F (first p)) (μ.prod (raw μ ν n)) :=
    Integrable.of_bound (hm.comp hp.measurable).aestronglyMeasurable C
      (Filter.Eventually.of_forall fun p => by rw [Real.norm_eq_abs]; exact hC _)
  rw [← hp.map_eq, integral_map hp.measurable.aemeasurable hm.aestronglyMeasurable,
    integral_prod _ hi]
  simp_rw [close_first,ker_eq_raw μ ν hF]

lemma zip_close (F : Read X H (n+1)) (hF : Good F)
    (G : Pair X H (n+1) → ℝ)
    (e : ∀ z, G z = close F (fun i => (z.1 i,z.2 i))) :
    (∫ z, G z ∂vol μ ν (n+1)) = ∫ z, close F z ∂law (μ.prod ν) (n+1) := by
  have hp := zip_mp μ ν (n+1)
  rw [← hp.map_eq, integral_map hp.measurable.aemeasurable (close_meas hF).aestronglyMeasurable]
  exact integral_congr_ae (Filter.Eventually.of_forall e)

#print axioms single_cycle
#print axioms ker_sum
end Area.Cycle
