import NuitCoupeAvant
import NuitCoupeRangs
import NuitDisqueTanh
import NuitWilsonTout

set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem centers_wilson : CenterAll := by
  intro β N hb hn
  obtain ⟨S,hs⟩ := YM.Copies.TwoSigns.wilson_traces hb hn
  refine ⟨S,hs,Real.tanh (β * (N:ℝ)^2),Signs.tanh_pos (by positivity),Real.tanh_lt_one _,?_⟩
  exact fun M t hm ht => odd_even_bound hb hn hm ht hs

theorem WilsonTraces.flux {β : ℝ} {N M : ℕ} {S : Tension.Sectors}
    (hs : WilsonTraces N β S) (hb : 0 < β) (hn : 1 ≤ N) (hm : 1 ≤ M) :
    (M:ℝ) * (-Real.log (Real.tanh (β * (N:ℝ)^2))) ≤ S.gap M :=
  center_gap_at hm (Signs.tanh_pos (by positivity))
    (fun t ht => odd_even_bound hb hn hm ht hs)

#print axioms centers_wilson
#print axioms WilsonTraces.flux
end TwistedSlab
