import Mathlib

/-!
# L7, A. Soft gauge insertion

The measure on gauge transformations is a right-invariant probability measure. We write the action in the order A g (A h x) = A (g * h) x. The field measure may have any finite mass. The domain is the same on both sides of the identity. The weight w is strictly positive and integrable on each orbit. Fubini's theorem requires no uniform bound on the reciprocal of its average.

The decomposition into two charts and the final estimates are independent of the insertion identity.
-/

open MeasureTheory

namespace L7

section Measure

variable {X G : Type*} [MeasurableSpace X] [MeasurableSpace G]
  {μ : Measure X} {ν : Measure G} {A : G → X → X} {w F : X → ℝ} {D : Set X}

/-- Average of the weight over the orbit of the field x. -/
noncomputable def gaugeAverage (ν : Measure G) (A : G → X → X) (w : X → ℝ) (x : X) : ℝ :=
  ∫ g, w (A g x) ∂ν

private theorem gauge_change_variables {Y : Type*} [MeasurableSpace Y]
    {ρ σ : Measure Y} {T : Y → Y} {f : Y → ℝ}
    (hT : MeasurePreserving T ρ σ) (hf : Measurable f) :
    (∫ y, f (T y) ∂ρ) = ∫ y, f y ∂σ := by
  have he := integral_map (μ := ρ) hT.measurable.aemeasurable hf.aestronglyMeasurable
  rw [hT.map_eq] at he
  exact he.symm

theorem gaugeAverage_measurable [IsFiniteMeasure ν]
    (hA : Measurable fun p : X × G => A p.2 p.1) (hw : Measurable w) :
    Measurable (gaugeAverage ν A w) :=
  ((hw.comp hA).stronglyMeasurable.integral_prod_right' (ν := ν)).measurable

theorem gaugeAverage_pos [IsProbabilityMeasure ν] (x : X)
    (hw : ∀ y, 0 < w y) (hi : Integrable (fun g => w (A g x)) ν) :
    0 < gaugeAverage ν A w x := by
  refine (integral_pos_iff_support_of_nonneg (fun g => (hw (A g x)).le) hi).2 ?_
  have hs : Function.support (fun g => w (A g x)) = Set.univ := by
    ext g
    simp [(hw (A g x)).ne']
  rw [hs]
  simp

/-- For the product Haar probability measure, `hright` follows coordinate by coordinate from `measurePreserving_pi` and `measurePreserving_mul_right`. -/
theorem gaugeAverage_invariant [Mul G]
    (hright : ∀ g : G, MeasurePreserving (fun h => h * g) ν ν)
    (hmul : ∀ g h x, A g (A h x) = A (g * h) x)
    (hA : Measurable fun p : X × G => A p.2 p.1) (hw : Measurable w)
    (g : G) (x : X) : gaugeAverage ν A w (A g x) = gaugeAverage ν A w x := by
  have hm : Measurable fun h => w (A h x) :=
    (hw.comp hA).comp (measurable_const.prodMk measurable_id)
  unfold gaugeAverage
  simp_rw [hmul]
  exact gauge_change_variables (hright g) hm

/-- Exact identity. The first conclusion also establishes integrability of the left-hand side even when F takes both signs. -/
theorem jaugeDouce [Mul G] [IsFiniteMeasure μ] [IsProbabilityMeasure ν]
    (hright : ∀ g : G, MeasurePreserving (fun h => h * g) ν ν)
    (hmul : ∀ g h x, A g (A h x) = A (g * h) x)
    (hA : Measurable fun p : X × G => A p.2 p.1)
    (hpres : ∀ g, MeasurePreserving (A g) μ μ)
    (hD : MeasurableSet D) (hstable : ∀ g, A g ⁻¹' D = D)
    (hF : Measurable F) (hFi : IntegrableOn F D μ)
    (hinv : ∀ g x, x ∈ D → F (A g x) = F x)
    (hw : Measurable w) (hwpos : ∀ x, 0 < w x)
    (hwi : ∀ x, Integrable (fun g => w (A g x)) ν) :
    IntegrableOn (fun x => F x * (w x / gaugeAverage ν A w x)) D μ ∧
    (∫ x in D, F x * (w x / gaugeAverage ν A w x) ∂μ) = ∫ x in D, F x ∂μ := by
  let N := gaugeAverage ν A w
  let H := fun x => F x * (w x / N x)
  let K := fun (x : X) (g : G) => H (A g x)
  have hN (x : X) : 0 < N x := gaugeAverage_pos x hwpos (hwi x)
  have hmN : Measurable N := gaugeAverage_measurable hA hw
  have hmH : Measurable H := hF.mul (hw.div hmN)
  have hmK : Measurable (Function.uncurry K) := hmH.comp hA
  have hK (x : X) (hx : x ∈ D) (g : G) : K x g = (F x / N x) * w (A g x) := by
    have e : N (A g x) = N x := gaugeAverage_invariant hright hmul hA hw g x
    change F (A g x) * (w (A g x) / N (A g x)) = _
    rw [hinv g x hx, e]
    ring
  -- Integrating the norm over g gives exactly the norm of F.
  change Integrable F (μ.restrict D) at hFi
  have hKi : Integrable (Function.uncurry K) ((μ.restrict D).prod ν) := by
    refine (integrable_prod_iff hmK.aestronglyMeasurable).2 ⟨?_, ?_⟩
    · filter_upwards [ae_restrict_mem hD] with x hx
      change Integrable (fun g => K x g) ν
      simp_rw [hK x hx]
      exact (hwi x).const_mul _
    · refine hFi.norm.congr ?_
      filter_upwards [ae_restrict_mem hD] with x hx
      change ‖F x‖ = ∫ g, ‖K x g‖ ∂ν
      have hwNorm (y : X) : ‖w y‖ = w y := Real.norm_of_nonneg (hwpos y).le
      simp_rw [hK x hx, norm_mul, hwNorm]
      rw [integral_const_mul, norm_div, Real.norm_of_nonneg (hN x).le]
      exact (div_mul_cancel₀ _ (hN x).ne').symm
  have hrest (g : G) : MeasurePreserving (A g) (μ.restrict D) (μ.restrict D) := by
    have hp := (hpres g).restrict_preimage hD
    rwa [hstable g] at hp
  have hchange (g : G) : (∫ x in D, K x g ∂μ) = ∫ x in D, H x ∂μ :=
    gauge_change_variables (hrest g) hmH
  constructor
  · obtain ⟨g, hg⟩ := ((integrable_prod_iff' hmK.aestronglyMeasurable).1 hKi).1.exists
    exact ((hrest g).integrable_comp hmH.aestronglyMeasurable).1 hg
  · calc
      (∫ x in D, H x ∂μ) = ∫ g, ∫ x in D, K x g ∂μ ∂ν := by
        simp_rw [hchange]
        rw [integral_const, probReal_univ, one_smul]
      _ = ∫ x in D, ∫ g, K x g ∂ν ∂μ := (integral_integral_swap (f := K) hKi).symm
      _ = ∫ x in D, F x ∂μ := by
        refine integral_congr_ae ?_
        filter_upwards [ae_restrict_mem hD] with x hx
        simp_rw [hK x hx]
        rw [integral_const_mul]
        exact div_mul_cancel₀ _ (hN x).ne'

/-- Boltzmann weights between zero and one automatically satisfy the integrability assumption on each orbit. -/
theorem gauge_orbit_integrable [IsFiniteMeasure ν]
    (hA : Measurable fun p : X × G => A p.2 p.1) (hw : Measurable w)
    {B : ℝ} (hb : ∀ x, |w x| ≤ B) (x : X) :
    Integrable (fun g => w (A g x)) ν := by
  have hm : Measurable fun g => w (A g x) :=
    (hw.comp hA).comp (measurable_const.prodMk measurable_id)
  refine Integrable.of_bound hm.aestronglyMeasurable B (ae_of_all _ fun g => ?_)
  rw [Real.norm_eq_abs]
  exact hb _

/-- Two disjoint charts exchanged by a measure-preserving symmetry. For SU(2), take σ g = -g at all sites simultaneously. -/
theorem gaugeAverage_two_charts (x : X) {P M : Set G} {σ : G → G}
    (hσ : MeasurePreserving σ ν ν) (hpre : σ ⁻¹' P = M)
    (hsame : ∀ g, A (σ g) x = A g x)
    (hP : MeasurableSet P) (hdisj : Disjoint P M)
    (hm : Measurable fun g => w (A g x)) (hi : Integrable (fun g => w (A g x)) ν) :
    gaugeAverage ν A w x =
      2 * (∫ g in P, w (A g x) ∂ν) + ∫ g in (P ∪ M)ᶜ, w (A g x) ∂ν := by
  have hM : MeasurableSet M := by
    rw [← hpre]
    exact hσ.measurable hP
  have hp := hσ.restrict_preimage hP
  rw [hpre] at hp
  have he := gauge_change_variables hp hm
  simp_rw [hsame] at he
  unfold gaugeAverage
  rw [← integral_add_compl (hP.union hM) hi,
    setIntegral_union hdisj hM hi.integrableOn hi.integrableOn, he, two_mul]

/-- Outside the link chart, a lower bound on N at one representative suffices to bound the quotient on the entire class. -/
theorem gauge_ratio_tail [Mul G]
    (hright : ∀ g : G, MeasurePreserving (fun h => h * g) ν ν)
    (hmul : ∀ g h x, A g (A h x) = A (g * h) x)
    (hA : Measurable fun p : X × G => A p.2 p.1) (hw : Measurable w)
    {g : G} {x : X} {a b : ℝ}
    (hrep : Real.exp (-b) ≤ gaugeAverage ν A w (A g x))
    (hoff : w x ≤ Real.exp (-a)) :
    w x / gaugeAverage ν A w x ≤ Real.exp (b - a) := by
  rw [gaugeAverage_invariant hright hmul hA hw] at hrep
  rw [div_le_iff₀ ((Real.exp_pos _).trans_le hrep)]
  calc
    w x ≤ Real.exp (-a) := hoff
    _ = Real.exp (b - a) * Real.exp (-b) := by rw [← Real.exp_add]; congr 1; ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hrep (Real.exp_pos _).le

end Measure

/-- Relative form of Lemma 5. G is the reference Gaussian mass for one center, S is its tail, and J is the integral over one chart. We compare the gauge tail T with 2 G, including the Gaussian shift. -/
theorem gaugeAverage_ratio_bounds {N J G S T η δ ε : ℝ} (hG : 0 < G)
    (hN : N = 2 * J + T) (hT : 0 ≤ T) (htail : T ≤ ε * (2 * G))
    (hS : S ≤ δ * G)
    (hl : Real.exp (-η) * (G - S) ≤ J) (hu : J ≤ Real.exp η * G) :
    (1 - δ) * Real.exp (-η) ≤ N / (2 * G) ∧ N / (2 * G) ≤ Real.exp η + ε := by
  have hpos : 0 < 2 * G := by positivity
  have htwo : (0 : ℝ) ≤ 2 := by norm_num
  constructor
  · rw [le_div_iff₀ hpos, hN]
    have h := (mul_le_mul_of_nonneg_left (sub_le_sub_left hS G) (Real.exp_pos (-η)).le).trans hl
    calc
      _ = 2 * (Real.exp (-η) * (G - δ * G)) := by ring
      _ ≤ 2 * J := mul_le_mul_of_nonneg_left h htwo
      _ ≤ _ := le_add_of_nonneg_right hT
  · rw [div_le_iff₀ hpos, hN]
    calc
      _ ≤ 2 * (Real.exp η * G) + ε * (2 * G) :=
        add_le_add (mul_le_mul_of_nonneg_left hu htwo) htail
      _ = _ := by ring

section Projection

variable {U E : Type*} [AddCommGroup U] [Module ℝ U]
  [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- A centered representative exists even without inverting d* d. Injectivity of d will help establish integrability of the reference Gaussian. -/
theorem gauge_complete_square (d : U →ₗ[ℝ] E) (x : E) :
    ∃ b : U, d b = (LinearMap.range d).starProjection x ∧
      ∀ φ : U, ‖x - d φ‖ ^ 2 =
        ‖x - (LinearMap.range d).starProjection x‖ ^ 2 + ‖d (φ - b)‖ ^ 2 := by
  let V := LinearMap.range d
  have hp : V.starProjection x ∈ V := V.starProjection_apply_mem x
  obtain ⟨b, hb⟩ := hp
  refine ⟨b, hb, fun φ => ?_⟩
  have horth : Inner.inner ℝ (x - V.starProjection x) (d (φ - b)) = 0 :=
    (Submodule.mem_orthogonal' V _).1
      (Submodule.sub_starProjection_mem_orthogonal (K := V) x) _ ⟨φ - b, rfl⟩
  have he : x - d φ = (x - V.starProjection x) - d (φ - b) := by
    rw [map_sub, hb]
    abel
  rw [he, norm_sub_sq_real, horth]
  ring

/-- Integral over the whole vector space after translation. The measure ρ may be Lebesgue measure in chart coordinates. -/
theorem gauge_gaussian_projection [MeasurableSpace U] {ρ : Measure U}
    (d : U →ₗ[ℝ] E) (x : E) (β : ℝ)
    (hshift : ∀ b : U, MeasurePreserving (fun φ => φ - b) ρ ρ)
    (hm : Measurable fun φ => Real.exp (-(β * ‖d φ‖ ^ 2 / 2))) :
    (∫ φ, Real.exp (-(β * ‖x - d φ‖ ^ 2 / 2)) ∂ρ) =
      Real.exp (-(β * ‖x - (LinearMap.range d).starProjection x‖ ^ 2 / 2)) *
        ∫ φ, Real.exp (-(β * ‖d φ‖ ^ 2 / 2)) ∂ρ := by
  obtain ⟨b, _, hs⟩ := gauge_complete_square d x
  rw [← gauge_change_variables (hshift b) hm, ← integral_const_mul]
  refine integral_congr_ae (ae_of_all _ fun φ => ?_)
  dsimp only
  rw [hs φ, ← Real.exp_add]
  congr 1
  ring

/-- Quantitative relation between the two charts and the gauge quotient. J is the integral over one chart, T is the tail, C is the reference value c_H^V I₀, and W is the weight at x. The second error concerns the logarithm of the multiplicative factor needed for the Laplace comparison. -/
theorem gauge_projection_bounds (d : U →ₗ[ℝ] E) (x : E)
    {β W N C J T ε δ η : ℝ}
    (hC : 0 < C) (hJ : 0 < J) (hW : 0 < W)
    (hN : N = 2 * J + T) (hT : 0 ≤ T) (htail : T ≤ δ * (2 * J))
    (hlocal : |Real.log (J / C) +
      β * ‖x - (LinearMap.range d).starProjection x‖ ^ 2 / 2| ≤ ε)
    (hweight : |Real.log W + β * ‖x‖ ^ 2 / 2| ≤ η) :
    |Real.log (N / (2 * C)) +
      β * ‖x - (LinearMap.range d).starProjection x‖ ^ 2 / 2| ≤ ε + δ ∧
    |Real.log (2 * C * (W / N) *
      Real.exp (β * ‖(LinearMap.range d).starProjection x‖ ^ 2 / 2))| ≤ η + (ε + δ) := by
  have htwo : 0 < 2 * J := by positivity
  have hn : 0 < N := by rw [hN]; exact add_pos_of_pos_of_nonneg htwo hT
  have ht0 : 0 ≤ T / (2 * J) := div_nonneg hT htwo.le
  have ht1 := (div_le_iff₀ htwo).2 htail
  have ht : 0 < 1 + T / (2 * J) := by positivity
  have hlog : |Real.log (1 + T / (2 * J))| ≤ δ := by
    have hge : 1 ≤ 1 + T / (2 * J) := le_add_of_nonneg_right ht0
    rw [abs_of_nonneg (Real.log_nonneg hge)]
    linarith [Real.log_le_sub_one_of_pos ht]
  let P := (LinearMap.range d).starProjection x
  have havg : |Real.log (N / (2 * C)) + β * ‖x - P‖ ^ 2 / 2| ≤ ε + δ := by
    have e : N / (2 * C) = J / C * (1 + T / (2 * J)) := by
      rw [hN]
      field_simp
      <;> ring
    rw [e, Real.log_mul (div_pos hJ hC).ne' ht.ne', add_right_comm]
    exact (abs_add_le _ _).trans (add_le_add hlocal hlog)
  refine ⟨havg, ?_⟩
  obtain ⟨b, hb, hs⟩ := gauge_complete_square d x
  have hpyth : ‖x‖ ^ 2 = ‖x - P‖ ^ 2 + ‖P‖ ^ 2 := by
    simpa only [map_zero, sub_zero, zero_sub, map_neg, norm_neg, hb] using hs 0
  have e : 2 * C * (W / N) = W / (N / (2 * C)) := by
    field_simp
    <;> ring
  have he : Real.log (2 * C * (W / N) * Real.exp (β * ‖P‖ ^ 2 / 2)) =
      (Real.log W + β * ‖x‖ ^ 2 / 2) -
      (Real.log (N / (2 * C)) + β * ‖x - P‖ ^ 2 / 2) := by
    have hleft : 0 < 2 * C * (W / N) := by positivity
    have hden : 0 < N / (2 * C) := by positivity
    rw [Real.log_mul hleft.ne' (Real.exp_pos _).ne', Real.log_exp,
      e, Real.log_div hW.ne' hden.ne', hpyth]
    ring
  change |Real.log (2 * C * (W / N) * Real.exp (β * ‖P‖ ^ 2 / 2))| ≤ _
  rw [he]
  exact (abs_sub _ _).trans (add_le_add hweight havg)

end Projection

end L7
