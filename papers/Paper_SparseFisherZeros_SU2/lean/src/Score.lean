import WilsonG
open MeasureTheory Set Topology Filter
noncomputable section
namespace OneSmallBox
set_option autoImplicit false
set_option maxHeartbeats 1300000

theorem finite_score {X : Type} [MeasurableSpace X] [TopologicalSpace X]
    [CompactSpace X] [OpensMeasurableSpace X] [SecondCountableTopology X]
    {μ : Measure X} [IsFiniteMeasure μ] {S : X → ℝ} (hc : Continuous S) (β : ℝ) :
    HasDerivAt (fun b => ∫ u, Real.exp (-b * S u) ∂μ)
      (∫ u, Real.exp (-β * S u) * (-S u) ∂μ) β := by
  let f := fun (x : ℝ) (u : X) => Real.exp (-x * S u)
  let p := fun (x : ℝ) (u : X) => f x u * (-S u)
  let M := fun u => Real.exp ((|β|+1)*|S u|) * |S u|
  have h (x : ℝ) : Continuous (f x) := (continuous_const.mul hc).rexp
  have hp : Continuous (p β) := (h β).mul hc.neg
  have hm : Continuous M := (continuous_const.mul hc.abs).rexp.mul hc.abs
  apply (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ:=μ) (F:=f) (F':=p) (bound:=M) (Metric.ball_mem_nhds β (one_pos : (0:ℝ) < 1))
    (Eventually.of_forall fun x => (h x).aestronglyMeasurable)
    ((h β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    hp.aestronglyMeasurable _
    (hm.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) _).2
  · filter_upwards with u
    intro x hx
    have hh : |x - β| < 1 := by simpa [Metric.mem_ball, Real.dist_eq] using hx
    have hl : |x| ≤ |β| + 1 := by linarith [abs_sub_abs_le_abs_sub x β]
    have hle : -x * S u ≤ (|β|+1) * |S u| := by
      refine (le_abs_self _).trans ?_
      rw [abs_mul, abs_neg]
      exact mul_le_mul_of_nonneg_right hl (abs_nonneg _)
    change ‖Real.exp (-x * S u) * (-S u)‖ ≤ _
    rw [Real.norm_eq_abs, abs_mul, abs_neg, abs_of_pos (Real.exp_pos _)]
    exact mul_le_mul_of_nonneg_right (Real.exp_le_exp.mpr hle) (abs_nonneg _)
  · filter_upwards with u
    intro x _
    simpa [p, f] using ((hasDerivAt_id' x).neg.mul_const (S u)).exp

local instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _
local instance : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

def negEnergy (a b c d : ℕ) (β : ℝ) : ℝ :=
  (∫ u : Link a b c d → SU2, Real.exp (-β * action a b c d u) * (-action a b c d u)
    ∂(Measure.pi fun _ => haar)) / Z β a b c d

theorem logZ_score (a b c d : ℕ) (β : ℝ) (hp : 0 < Z β a b c d) :
    HasDerivAt (fun t => Real.log (Z t a b c d)) (negEnergy a b c d β) β :=
  (finite_score (μ:=Measure.pi fun _ => haar) (continuous_action a b c d) β).log hp.ne'

def score (n : ℕ) (β : ℝ) : ℝ :=
  4 * negEnergy (3*n/2) (2*n) (2*n) (2*n) β -
  3 * negEnergy (2*n) (2*n) (2*n) (2*n) β

theorem G_score_at (n : ℕ) (β : ℝ)
    (hs : 0 < Z β (3*n/2) (2*n) (2*n) (2*n))
    (hl : 0 < Z β (2*n) (2*n) (2*n) (2*n)) :
    HasDerivAt (G n) (score n β) β :=
  ((logZ_score _ _ _ _ β hs).const_mul 4).sub ((logZ_score _ _ _ _ β hl).const_mul 3)
#print axioms G_score_at
end OneSmallBox
