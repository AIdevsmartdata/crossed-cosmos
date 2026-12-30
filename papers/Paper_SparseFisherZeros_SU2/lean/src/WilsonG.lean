import StatementGrand
noncomputable section
namespace OneSmallBox
open MeasureTheory Set Topology
set_option autoImplicit false
set_option maxHeartbeats 1300000

-- Inherited by the transfer construction in Grand.PortWilson.
local instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _
local instance : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

theorem continuous_halfTrace : Continuous halfTrace := by
  have hm : Continuous fun g : SU2 => (g : Matrix (Fin 2) (Fin 2) ℂ) :=
    continuous_subtype_val
  have ht : Continuous fun g : SU2 => Matrix.trace (g : Matrix (Fin 2) (Fin 2) ℂ) := by
    change Continuous fun g : SU2 => ∑ i : Fin 2, (g : Matrix (Fin 2) (Fin 2) ℂ) i i
    apply continuous_finsetSum
    intro i _
    exact (continuous_apply i).comp ((continuous_apply i).comp hm)
  exact (Complex.continuous_re.comp ht).div_const 2

theorem continuous_action (a b c d : ℕ) : Continuous (action a b c d) := by
  unfold action
  apply continuous_finsetSum
  intro p _
  apply Continuous.sub continuous_const
  apply continuous_halfTrace.comp
  unfold plaquette
  fun_prop

theorem continuous_Z (a b c d : ℕ) : Continuous fun β => Z β a b c d := by
  have h : Continuous (fun x : ℝ × (Link a b c d → SU2) =>
      Real.exp (-x.1 * action a b c d x.2)) :=
    (continuous_fst.neg.mul ((continuous_action a b c d).comp continuous_snd)).rexp
  unfold Z
  exact continuousOn_univ.mp
    (continuousOn_integral_of_compact_support isCompact_univ h.continuousOn (by simp))

/-- N = 2 n. These are the two *periodic* Wilson partition functions,
with half trace, the product Haar probability and no twist. -/
def G (n : ℕ) (β : ℝ) : ℝ :=
  4 * Real.log (Z β (3*n/2) (2*n) (2*n) (2*n)) -
  3 * Real.log (Z β (2*n) (2*n) (2*n) (2*n))

def threshold : ℝ := Real.log 1.01402
end OneSmallBox
