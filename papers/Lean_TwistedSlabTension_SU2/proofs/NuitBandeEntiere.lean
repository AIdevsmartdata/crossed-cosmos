import NuitBandeSomme
import NuitBandeBornes

/-! Composition and cyclic closure with no exceptional length. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

variable (μ : Measure X) (ν : Measure U)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

theorem laws : Laws μ ν := by
  refine ⟨ker_bounded μ ν,ker_base μ ν,?_,?_⟩
  · intro n m F G hF hG x y
    have hg := Good.cat hF hG
    let H := cat (r := n+1) (s := m+1) F G
    have hm : Measurable (atEnds H x y) :=
      (atEnds_meas hg).comp (f := fun p : Raw X U (n+1+m) => ((x,y),p))
        (measurable_const.prodMk measurable_id)
    have h := factor (inside_mp μ ν n m) _ hm (atEnds_bdd hg x y)
      (fun t => atEnds F x t) (fun t => atEnds G t y)
      (fun t p q => inside_eval F G x y t p q)
    refine (ker_eq_raw μ ν (n := n+1+m) (F := H) hg x y).trans ?_
    simp_rw [ker_eq_raw μ ν hF,ker_eq_raw μ ν hG]
    exact h.1
  · intro n m F G hF hG
    have hg := Good.cat hF hG
    have h := factor (both_mp μ ν n m) _ (close_meas hg) (close_bdd hg)
      (fun w => atEnds F w.1 w.2) (fun w => atEnds G w.2 w.1)
      (fun w p q => both_eval F G w.1 w.2 p q)
    rw [h.1,integral_prod _ h.2]
    simp_rw [ker_eq_raw μ ν hF,ker_eq_raw μ ν hG]

#print axioms laws
end Tension.Strip.Path
