import WilsonG
import TheoremeA

/-! Module B: the Wilson partition function at complex coupling. -/
noncomputable section
namespace YM.Zeros
open MeasureTheory OneSmallBox Complex
set_option autoImplicit false

local instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _
local instance : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

/-- Same integrand as `Z`, complex coupling. -/
noncomputable def Zc (a b c d : ℕ) (z : ℂ) : ℂ :=
  ∫ u : Link a b c d → SU2, Complex.exp (-z * (action a b c d u : ℂ)) ∂(Measure.pi fun _ => haar)

theorem Zc_ofReal (a b c d : ℕ) (β : ℝ) : Zc a b c d (β : ℂ) = ((Z β a b c d : ℝ) : ℂ) := by
  unfold Zc Z
  rw [← integral_complex_ofReal]
  congr 1
  funext u
  push_cast
  rfl

theorem abs_halfTrace_le_one (g : SU2) : |halfTrace g| ≤ 1 := by
  have h := fun i => entry_norm_bound_of_unitary (Matrix.mem_specialUnitaryGroup_iff.1 g.2).1 i i
  unfold halfTrace
  rw [Matrix.trace_fin_two, Complex.add_re, abs_div, abs_two, div_le_one (by norm_num)]
  refine (abs_add_le _ _).trans ?_
  have h0 := (Complex.abs_re_le_norm _).trans (h 0)
  have h1 := (Complex.abs_re_le_norm _).trans (h 1)
  linarith

theorem action_nonneg (a b c d : ℕ) (u : Link a b c d → SU2) : 0 ≤ action a b c d u := by
  unfold action
  refine Finset.sum_nonneg fun p _ => ?_
  have h := (abs_le.1 (abs_halfTrace_le_one (plaquette a b c d u p))).2
  linarith

theorem action_le (a b c d : ℕ) (u : Link a b c d → SU2) :
    action a b c d u ≤ 12 * ((a * b * c * d : ℕ) : ℝ) := by
  have hp : Fintype.card Plane = 6 := by decide
  have h : action a b c d u ≤ ∑ _p : Site a b c d × Plane, (2 : ℝ) := by
    unfold action
    refine Finset.sum_le_sum fun p _ => ?_
    have h := (abs_le.1 (abs_halfTrace_le_one (plaquette a b c d u p))).1
    linarith
  refine h.trans (le_of_eq ?_)
  rw [Finset.sum_const, Finset.card_univ]
  simp only [nsmul_eq_mul, Fintype.card_prod, Fintype.card_fin, hp]
  push_cast
  ring

private lemma norm_weight (a b c d : ℕ) (z : ℂ) (u : Link a b c d → SU2) :
    ‖Complex.exp (-z * (action a b c d u : ℂ))‖ = Real.exp (-z.re * action a b c d u) := by
  rw [Complex.norm_exp]
  simp

private lemma norm_weight_le (a b c d : ℕ) (z : ℂ) {r : ℝ} (hr : |z.re| ≤ r)
    (u : Link a b c d → SU2) :
    ‖Complex.exp (-z * (action a b c d u : ℂ))‖ ≤ Real.exp (12 * ((a * b * c * d : ℕ) : ℝ) * r) := by
  rw [norm_weight]
  apply Real.exp_le_exp.2
  have h0 := action_nonneg a b c d u
  have h1 := action_le a b c d u
  have h2 : -z.re ≤ r := (neg_le_abs _).trans hr
  have h3 : 0 ≤ r := (abs_nonneg _).trans hr
  calc -z.re * action a b c d u ≤ r * action a b c d u := mul_le_mul_of_nonneg_right h2 h0
    _ ≤ r * (12 * ((a * b * c * d : ℕ) : ℝ)) := mul_le_mul_of_nonneg_left h1 h3
    _ = _ := by ring

private lemma continuous_weight (a b c d : ℕ) (z : ℂ) :
    Continuous fun u : Link a b c d → SU2 => Complex.exp (-z * (action a b c d u : ℂ)) :=
  Complex.continuous_exp.comp
    (continuous_const.mul (Complex.continuous_ofReal.comp (continuous_action a b c d)))

theorem differentiable_Zc (a b c d : ℕ) : Differentiable ℂ (Zc a b c d) := by
  intro z₀
  let μ : Measure (Link a b c d → SU2) := Measure.pi fun _ => haar
  let N : ℝ := 12 * ((a * b * c * d : ℕ) : ℝ)
  have key := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (x₀ := z₀)
    (s := Metric.ball z₀ 1)
    (F := fun z u => Complex.exp (-z * (action a b c d u : ℂ)))
    (F' := fun z u => Complex.exp (-z * (action a b c d u : ℂ)) * -(action a b c d u : ℂ))
    (bound := fun _ => Real.exp (N * (‖z₀‖ + 1)) * N)
    (Metric.ball_mem_nhds _ one_pos)
    (Filter.Eventually.of_forall fun z => (continuous_weight a b c d z).aestronglyMeasurable)
    ((continuous_weight a b c d z₀).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    ((continuous_weight a b c d z₀).mul
      (Complex.continuous_ofReal.comp (continuous_action a b c d)).neg).aestronglyMeasurable
    (Filter.Eventually.of_forall fun u z hz => by
      have hz' : |z.re| ≤ ‖z₀‖ + 1 := by
        have h1 : ‖z - z₀‖ < 1 := by rwa [Metric.mem_ball, dist_eq_norm] at hz
        have h2 := norm_le_insert' z z₀
        exact (Complex.abs_re_le_norm z).trans (by linarith)
      rw [norm_mul, norm_neg, Complex.norm_real, Real.norm_of_nonneg (action_nonneg a b c d u)]
      exact mul_le_mul (norm_weight_le a b c d z hz' u) (action_le a b c d u)
        (action_nonneg a b c d u) (Real.exp_pos _).le)
    (integrable_const _)
    (Filter.Eventually.of_forall fun u z _ => by
      have h := ((hasDerivAt_neg z).mul_const (action a b c d u : ℂ)).cexp
      simpa using h)
  exact key.2.differentiableAt

theorem norm_Zc_le (a b c d : ℕ) (z : ℂ) :
    ‖Zc a b c d z‖ ≤ Real.exp (12 * ((a * b * c * d : ℕ) : ℝ) * |z.re|) := by
  unfold Zc
  refine (norm_integral_le_of_norm_le_const
    (Filter.Eventually.of_forall fun u => norm_weight_le a b c d z le_rfl u)).trans ?_
  simp

theorem Z_lower (a b c d : ℕ) (β : ℝ) :
    Real.exp (-(12 * ((a * b * c * d : ℕ) : ℝ) * |β|)) ≤ Z β a b c d := by
  let μ : Measure (Link a b c d → SU2) := Measure.pi fun _ => haar
  have hc : Continuous fun u : Link a b c d → SU2 => Real.exp (-β * action a b c d u) :=
    (continuous_const.mul (continuous_action a b c d)).rexp
  have h : ∫ _u, Real.exp (-(12 * ((a * b * c * d : ℕ) : ℝ) * |β|)) ∂μ ≤
      ∫ u, Real.exp (-β * action a b c d u) ∂μ := by
    refine integral_mono (integrable_const _)
      (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) fun u => ?_
    apply Real.exp_le_exp.2
    have h1 := mul_le_mul (le_abs_self β) (action_le a b c d u) (action_nonneg a b c d u) (abs_nonneg β)
    linarith
  simpa [Z, μ] using h

end YM.Zeros

#print axioms YM.Zeros.Zc_ofReal
#print axioms YM.Zeros.differentiable_Zc
#print axioms YM.Zeros.action_nonneg
#print axioms YM.Zeros.action_le
#print axioms YM.Zeros.norm_Zc_le
#print axioms YM.Zeros.Z_lower
