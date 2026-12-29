/-
Apache-2.0. The real/imaginary coordinate isometry is adapted from
Vortex/Chart.lean, copyright (c) 2026 Kévin Rémondière. The finite
product argument below credits its sources separately.
-/
import Mathlib

/-!
# L7. Haar dans la carte de la partie imaginaire

La direction d'un point uniforme dans la boule quaternionique est de loi
de Haar. Sur la demi-boule réelle positive, on effectue deux changements
de variables successifs. À partie imaginaire y fixée on pose
t = √(r² − ‖y‖²), puis à r fixé on pose y = r x. Les deux facteurs sont
r/t et r³. Il n'y a pas de dérivation d'un déterminant à quatre variables.
-/

open MeasureTheory Set
open scoped ENNReal Quaternion

noncomputable section
namespace YM.Copies.L7

local instance : MeasurableSpace ℍ[ℝ] := borel _
local instance : BorelSpace ℍ[ℝ] := ⟨rfl⟩

abbrev ChartVec := EuclideanSpace ℝ (Fin 3)
abbrev ChartGroup := unitary ℍ[ℝ]

def imVec (x : ChartVec) : ℍ[ℝ] := ⟨0, x 0, x 1, x 2⟩

theorem norm_sq_chartPair (t : ℝ) (x : ChartVec) :
    ‖(t : ℍ[ℝ]) + imVec x‖ ^ 2 = t ^ 2 + ‖x‖ ^ 2 := by
  rw [sq, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def',
    EuclideanSpace.norm_sq_eq, Fin.sum_univ_three]
  simp [imVec]
  ring

private def quatPair : WithLp 2 (ℝ × ChartVec) ≃ₗᵢ[ℝ] ℍ[ℝ] where
  toFun x := ((x.fst : ℝ) : ℍ[ℝ]) + imVec x.snd
  invFun q := WithLp.toLp 2 (q.re, !₂[q.imI, q.imJ, q.imK])
  map_add' x y := by ext <;> simp [imVec]
  map_smul' c x := by ext <;> simp [imVec]
  left_inv x := by
    apply WithLp.ofLp_injective
    refine Prod.ext ?_ ?_
    · simp [imVec]
    · ext i; fin_cases i <;> simp [imVec]
  right_inv q := by ext <;> simp [imVec]
  norm_map' x := by
    have h : ‖((x.fst : ℝ) : ℍ[ℝ]) + imVec x.snd‖ ^ 2 = ‖x‖ ^ 2 := by
      rw [norm_sq_chartPair, WithLp.prod_norm_sq_eq_of_L2]; simp
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h

private theorem pair_preserving :
    MeasurePreserving (fun p : ℝ × ChartVec => (p.1 : ℍ[ℝ]) + imVec p.2)
      volume volume :=
  quatPair.measurePreserving.comp
    (WithLp.volume_preserving_symm_measurableEquiv_toLp_prod ℝ ChartVec).symm

theorem chartGroup_norm (u : ChartGroup) : ‖(u : ℍ[ℝ])‖ = 1 := by
  have h := (Unitary.mem_iff.mp u.property).1
  rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self] at h
  have hh := Quaternion.coe_injective (h.trans Quaternion.coe_one.symm)
  nlinarith [norm_nonneg (u : ℍ[ℝ])]

private theorem unit_of_norm {q : ℍ[ℝ]} (h : ‖q‖ = 1) : q ∈ unitary ℍ[ℝ] := by
  refine Unitary.mem_iff.mpr ⟨?_, ?_⟩
  · rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, h]; norm_num
  · rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, h]; norm_num

def chartCap : Set ChartGroup := {u | 0 < (u : ℍ[ℝ]).re}

theorem measurableSet_chartCap : MeasurableSet chartCap :=
  measurableSet_lt measurable_const (Quaternion.continuous_re.measurable.comp measurable_subtype_coe)

/-- La valeur extérieure à la boule n'est jamais utilisée dans les intégrales. -/
def chartW (x : ChartVec) : ChartGroup :=
  if h : ‖x‖ < 1 then
    ⟨(Real.sqrt (1 - ‖x‖ ^ 2) : ℍ[ℝ]) + imVec x, unit_of_norm (by
      have hp : 0 < 1 - ‖x‖ ^ 2 := by nlinarith [norm_nonneg x]
      apply (sq_eq_sq₀ (norm_nonneg _) zero_le_one).mp
      rw [norm_sq_chartPair, Real.sq_sqrt hp.le]; ring)⟩
  else 1

theorem chartW_coe {x : ChartVec} (hx : ‖x‖ < 1) :
    (chartW x : ℍ[ℝ]) = (Real.sqrt (1 - ‖x‖ ^ 2) : ℍ[ℝ]) + imVec x := by
  rw [chartW, dif_pos hx]

theorem chartW_mem {x : ChartVec} (hx : ‖x‖ < 1) : chartW x ∈ chartCap := by
  change 0 < (chartW x : ℍ[ℝ]).re
  rw [chartW_coe hx]
  simpa [imVec] using Real.sqrt_pos.mpr (by nlinarith [norm_nonneg x] : 0 < 1 - ‖x‖ ^ 2)

theorem measurable_chartW : Measurable chartW := by
  have e : (fun x => (chartW x : ℍ[ℝ])) =
      fun x : ChartVec => if ‖x‖ < 1 then
        (Real.sqrt (1 - ‖x‖ ^ 2) : ℍ[ℝ]) + imVec x else 1 := by
    funext x
    by_cases h : ‖x‖ < 1
    · rw [if_pos h, chartW_coe h]
    · rw [if_neg h, chartW, dif_neg h]; rfl
  have hm : Measurable (fun x => (chartW x : ℍ[ℝ])) := by
    rw [e]
    exact (pair_preserving.measurable.comp
      ((((measurable_norm.pow_const 2).const_sub 1).sqrt).prodMk measurable_id)).ite
        (measurableSet_lt measurable_norm measurable_const) measurable_const
  exact hm.subtype_mk

def chartJ (x : ChartVec) : ℝ := (Real.sqrt (1 - ‖x‖ ^ 2))⁻¹

def chartDensity (x : ChartVec) : ℝ := (2 * Real.pi ^ 2)⁻¹ * chartJ x

theorem measurable_chartDensity : Measurable chartDensity :=
  ((measurable_norm.pow_const 2).const_sub 1).sqrt.inv.const_mul _

theorem chartDensity_nonneg (x : ChartVec) : 0 ≤ chartDensity x := by
  unfold chartDensity chartJ
  positivity

/-! ## Direction uniforme -/

open Classical in
private def direction (q : ℍ[ℝ]) : ChartGroup :=
  if h : q = 0 then 1 else ⟨‖q‖⁻¹ • q, unit_of_norm (by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.mpr h)])⟩

private theorem direction_coe {q : ℍ[ℝ]} (hq : q ≠ 0) :
    (direction q : ℍ[ℝ]) = ‖q‖⁻¹ • q := by rw [direction, dif_neg hq]

private theorem measurable_direction : Measurable direction := by
  classical
  have h : Measurable (fun q => (direction q : ℍ[ℝ])) := by
    have e : (fun q => (direction q : ℍ[ℝ])) =
        fun q : ℍ[ℝ] => if q = 0 then 1 else ‖q‖⁻¹ • q := by
      funext q; by_cases hq : q = 0
      · rw [direction, dif_pos hq, if_pos hq]; rfl
      · rw [direction_coe hq, if_neg hq]
    rw [e]
    exact measurable_const.ite (measurableSet_singleton _) (measurable_norm.inv.smul measurable_id)
  exact h.subtype_mk

private theorem direction_pos {r : ℝ} (hr : 0 < r) (u : ChartGroup) :
    direction (r • (u : ℍ[ℝ])) = u := by
  have h : ‖r • (u : ℍ[ℝ])‖ = r := by
    rw [norm_smul, chartGroup_norm, mul_one, Real.norm_of_nonneg hr.le]
  apply Subtype.ext
  have hne : r • (u : ℍ[ℝ]) ≠ 0 := norm_ne_zero_iff.mp (by rw [h]; exact hr.ne')
  rw [direction_coe hne, h, inv_smul_smul₀ hr.ne']

private def quatRight (u : ChartGroup) : ℍ[ℝ] ≃ₗᵢ[ℝ] ℍ[ℝ] where
  toFun q := q * (u : ℍ[ℝ])
  invFun q := q * star (u : ℍ[ℝ])
  map_add' x y := add_mul _ _ _
  map_smul' c x := smul_mul_assoc c x _
  left_inv x := by
    change x * (u : ℍ[ℝ]) * star (u : ℍ[ℝ]) = x
    rw [mul_assoc, (Unitary.mem_iff.mp u.property).2, mul_one]
  right_inv x := by
    change x * star (u : ℍ[ℝ]) * (u : ℍ[ℝ]) = x
    rw [mul_assoc, (Unitary.mem_iff.mp u.property).1, mul_one]
  norm_map' x := by
    change ‖x * (u : ℍ[ℝ])‖ = ‖x‖
    rw [norm_mul, chartGroup_norm, mul_one]

private theorem direction_right (u : ChartGroup) {q : ℍ[ℝ]} (hq : q ≠ 0) :
    direction (quatRight u q) = direction q * u := by
  apply Subtype.ext
  change (direction (quatRight u q) : ℍ[ℝ]) = (direction q : ℍ[ℝ]) * (u : ℍ[ℝ])
  have hne : quatRight u q ≠ 0 := norm_ne_zero_iff.mp (by
    rw [(quatRight u).norm_map]; exact norm_ne_zero_iff.mpr hq)
  rw [direction_coe hne, direction_coe hq,
    (quatRight u).norm_map, smul_mul_assoc]
  rfl

private theorem quat_ball_volume :
    (volume : Measure ℍ[ℝ]) (Metric.ball 0 1) = ENNReal.ofReal (Real.pi ^ 2 / 2) := by
  have hd : Module.finrank ℝ ℍ[ℝ] = 4 := by
    rw [Quaternion.linearIsometryEquivTuple.toLinearEquiv.finrank_eq]; simp
  rw [InnerProductSpace.volume_ball_of_dim_even (k := 2) (by simp [hd]),
    ENNReal.ofReal_one, one_pow, one_mul]
  norm_num

variable (ν : Measure ChartGroup) [ν.IsMulLeftInvariant] [IsProbabilityMeasure ν]

private theorem direction_integral {f : ChartGroup → ℝ≥0∞} (hf : Measurable f) :
    (∫⁻ q in Metric.ball (0 : ℍ[ℝ]) 1, f (direction q)) =
      ENNReal.ofReal (Real.pi ^ 2 / 2) * ∫⁻ u, f u ∂ν := by
  let B := Metric.ball (0 : ℍ[ℝ]) 1
  let m := (volume : Measure ℍ[ℝ]).restrict B
  have hi (u : ChartGroup) :
      (∫⁻ q, f (direction q) ∂m) = ∫⁻ q, f (direction q * u) ∂m := by
    change (∫⁻ q in B, f (direction q)) = ∫⁻ q in B, f (direction q * u)
    have hbi : Measurable (B.indicator (fun q => f (direction q))) :=
      (hf.comp measurable_direction).indicator measurableSet_ball
    rw [← lintegral_indicator measurableSet_ball, ← lintegral_indicator measurableSet_ball]
    refine ((quatRight u).measurePreserving.lintegral_comp hbi).symm.trans ?_
    have hn : ∀ᵐ q : ℍ[ℝ], q ≠ 0 := compl_mem_ae_iff.mpr (measure_singleton 0)
    refine lintegral_congr_ae (hn.mono fun q hq => ?_)
    have he : quatRight u q ∈ B ↔ q ∈ B := by
      simp only [B, Metric.mem_ball, dist_zero_right, (quatRight u).norm_map]
    change B.indicator (fun z => f (direction z)) (quatRight u q) =
      B.indicator (fun z => f (direction z * u)) q
    by_cases h : q ∈ B
    · rw [indicator_of_mem (he.mpr h), indicator_of_mem h]; exact congrArg f (direction_right u hq)
    · rw [indicator_of_notMem (mt he.mp h), indicator_of_notMem h]
  have hm : Measurable (Function.uncurry (fun u q => f (direction q * u))) :=
    hf.comp ((measurable_direction.comp measurable_snd).mul measurable_fst)
  have he (q : ℍ[ℝ]) : (∫⁻ u, f (direction q * u) ∂ν) = ∫⁻ u, f u ∂ν :=
    (measurePreserving_mul_left ν (direction q)).lintegral_comp hf
  calc
    _ = ∫⁻ _ : ChartGroup, (∫⁻ q, f (direction q) ∂m) ∂ν := by
      rw [lintegral_const, measure_univ, mul_one]
    _ = ∫⁻ u, ∫⁻ q, f (direction q * u) ∂m ∂ν := lintegral_congr hi
    _ = ∫⁻ q, ∫⁻ u, f (direction q * u) ∂ν ∂m := lintegral_lintegral_swap hm.aemeasurable
    _ = _ := by
      simp_rw [he]
      have hm' : m univ = ENNReal.ofReal (Real.pi ^ 2 / 2) := by
        unfold m; rw [Measure.restrict_apply_univ]; exact quat_ball_volume
      rw [lintegral_const, hm', mul_comm]

/-! ## Substitution dans la tranche à partie imaginaire fixée -/

private def height (y : ChartVec) (r : ℝ) : ℝ := Real.sqrt (r ^ 2 - ‖y‖ ^ 2)

private theorem height_image (y : ChartVec) : height y '' Ioi ‖y‖ = Ioi 0 := by
  ext t
  constructor
  · rintro ⟨r, hr, rfl⟩
    change ‖y‖ < r at hr
    exact Real.sqrt_pos.mpr (by nlinarith [norm_nonneg y])
  · intro ht
    change 0 < t at ht
    refine ⟨Real.sqrt (t ^ 2 + ‖y‖ ^ 2), ?_, ?_⟩
    · exact (Real.lt_sqrt (norm_nonneg _)).mpr (by nlinarith)
    · rw [height, Real.sq_sqrt (by positivity), add_sub_cancel_right, Real.sqrt_sq ht.le]

private theorem height_inj (y : ChartVec) : InjOn (height y) (Ioi ‖y‖) := by
  intro r hr s hs h
  change ‖y‖ < r at hr
  change ‖y‖ < s at hs
  have hn := norm_nonneg y
  have he := congrArg (fun t : ℝ => t ^ 2) h
  dsimp only [height] at he
  rw [Real.sq_sqrt (by nlinarith), Real.sq_sqrt (by nlinarith)] at he
  exact (sq_eq_sq₀ (hn.trans hr.le) (hn.trans hs.le)).mp (by linarith)

private theorem height_deriv (y : ChartVec) (r : ℝ) (hr : r ∈ Ioi ‖y‖) :
    HasDerivWithinAt (height y) (r / height y r) (Ioi ‖y‖) r := by
  change ‖y‖ < r at hr
  have hp : 0 < r ^ 2 - ‖y‖ ^ 2 := by nlinarith [norm_nonneg y]
  have hd : HasDerivAt (fun s : ℝ => s ^ 2 - ‖y‖ ^ 2) (2 * r) r := by
    simpa using (((hasDerivAt_id' r).pow 2).sub_const (‖y‖ ^ 2))
  have he : 2 * r / (2 * Real.sqrt (r ^ 2 - ‖y‖ ^ 2)) = r / height y r := by
    unfold height
    rw [mul_div_mul_left _ _ (by norm_num : (2 : ℝ) ≠ 0)]
  have hs := hd.sqrt hp.ne'
  rw [he] at hs
  exact hs.hasDerivWithinAt

private def slice (F : ℍ[ℝ] → ℝ≥0∞) (y : ChartVec) (r : ℝ) : ℝ≥0∞ :=
  (Ioi ‖y‖).indicator (fun s =>
    ENNReal.ofReal |s / height y s| * F ((height y s : ℍ[ℝ]) + imVec y)) r

private theorem measurable_slice {F : ℍ[ℝ] → ℝ≥0∞} (hF : Measurable F) :
    Measurable (Function.uncurry (slice F)) := by
  have ht : Measurable (fun p : ChartVec × ℝ => height p.1 p.2) := by
    unfold height; fun_prop
  have hs := (measurable_snd.div ht).abs.ennreal_ofReal.mul
    (hF.comp (pair_preserving.measurable.comp (ht.prodMk measurable_fst)))
  have he : Function.uncurry (slice F) =
      {p : ChartVec × ℝ | ‖p.1‖ < p.2}.indicator (fun p =>
        ENNReal.ofReal |p.2 / height p.1 p.2| *
          F ((height p.1 p.2 : ℍ[ℝ]) + imVec p.1)) := by
    funext p
    simp only [Function.uncurry, slice, Set.indicator, mem_Ioi, mem_setOf_eq]
  rw [he]
  exact hs.indicator (measurableSet_lt measurable_fst.norm measurable_snd)

private theorem slice_integral {F : ℍ[ℝ] → ℝ≥0∞} (hF : Measurable F)
    (hzero : ∀ q : ℍ[ℝ], q.re ≤ 0 → F q = 0) :
    (∫⁻ q, F q) = ∫⁻ r in Ioi (0 : ℝ), ∫⁻ y, slice F y r := by
  have he (y : ChartVec) :
      (∫⁻ t : ℝ, F ((t : ℍ[ℝ]) + imVec y)) = ∫⁻ r in Ioi (0 : ℝ), slice F y r := by
    have hpos : (∫⁻ t : ℝ, F ((t : ℍ[ℝ]) + imVec y)) =
        ∫⁻ t in Ioi (0 : ℝ), F ((t : ℍ[ℝ]) + imVec y) := by
      rw [← lintegral_indicator measurableSet_Ioi]
      refine lintegral_congr fun t => ?_
      by_cases ht : t ∈ Ioi (0 : ℝ)
      · rw [indicator_of_mem ht]
      · rw [indicator_of_notMem ht]
        exact hzero _ (by simpa [imVec] using (not_lt.mp ht : t ≤ 0))
    have hsub : Ioi ‖y‖ ⊆ Ioi (0 : ℝ) := Ioi_subset_Ioi (norm_nonneg y)
    rw [hpos, ← height_image y,
      lintegral_image_eq_lintegral_abs_deriv_mul measurableSet_Ioi (height_deriv y) (height_inj y)]
    unfold slice
    rw [setLIntegral_indicator measurableSet_Ioi]
    rw [height_image y, inter_eq_left.mpr hsub]
  have hm : Measurable (fun p : ℝ × ChartVec => F ((p.1 : ℍ[ℝ]) + imVec p.2)) :=
    hF.comp pair_preserving.measurable
  rw [← pair_preserving.lintegral_comp hF, Measure.volume_eq_prod,
    lintegral_prod_symm _ hm.aemeasurable]
  refine (lintegral_congr he).trans ?_
  exact lintegral_lintegral_swap (measurable_slice hF).aemeasurable

/-! ## Dilatation de la partie imaginaire à rayon fixé -/

private theorem scale_three {f : ChartVec → ℝ≥0∞} (hf : Measurable f) {r : ℝ} (hr : 0 < r) :
    (∫⁻ y, f y) = ENNReal.ofReal (r ^ 3) * ∫⁻ x, f (r • x) := by
  have he := lintegral_map (μ := (volume : Measure ChartVec)) hf (measurable_const_smul r)
  have hd : Module.finrank ℝ ChartVec = 3 := by simp
  rw [Measure.map_addHaar_smul _ hr.ne', lintegral_smul_measure, smul_eq_mul,
    hd, abs_of_pos (by positivity)] at he
  rw [← he, ← mul_assoc, ← ENNReal.ofReal_mul (by positivity),
    mul_inv_cancel₀ (by positivity), ENNReal.ofReal_one, one_mul]

private theorem slice_scaled (F : ℍ[ℝ] → ℝ≥0∞) {r : ℝ} (hr : 0 < r) (x : ChartVec) :
    slice F (r • x) r =
      (Metric.ball (0 : ChartVec) 1).indicator (fun z =>
        ENNReal.ofReal (chartJ z) * F (r • (chartW z : ℍ[ℝ]))) x := by
  have hn : ‖r • x‖ = r * ‖x‖ := by rw [norm_smul, Real.norm_of_nonneg hr.le]
  have hm : r ∈ Ioi ‖r • x‖ ↔ ‖x‖ < 1 := by
    rw [mem_Ioi, hn]
    constructor
    · intro h; exact (mul_lt_mul_iff_right₀ hr).mp (by rwa [mul_one])
    · intro h; simpa using (mul_lt_mul_of_pos_left h hr)
  have hb : x ∈ Metric.ball (0 : ChartVec) 1 ↔ ‖x‖ < 1 := by simp
  unfold slice
  by_cases hx : ‖x‖ < 1
  · rw [indicator_of_mem (hm.mpr hx), indicator_of_mem (hb.mpr hx)]
    have he : height (r • x) r = r * Real.sqrt (1 - ‖x‖ ^ 2) := by
      rw [height, hn, mul_pow, show r ^ 2 - r ^ 2 * ‖x‖ ^ 2 = r ^ 2 * (1 - ‖x‖ ^ 2) by ring,
        Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hr.le]
    have hc : |r / height (r • x) r| = chartJ x := by
      rw [he, div_mul_eq_div_div, div_self hr.ne', one_div, abs_of_nonneg (by positivity)]
      rfl
    have hq : (height (r • x) r : ℍ[ℝ]) + imVec (r • x) = r • (chartW x : ℍ[ℝ]) := by
      rw [chartW_coe hx, he]
      ext <;> simp [imVec]
    rw [hc, hq]
  · rw [indicator_of_notMem (mt hm.mp hx), indicator_of_notMem (mt hb.mp hx)]

private theorem radial_mass :
    (∫⁻ r in Ioo (0 : ℝ) 1, ENNReal.ofReal (r ^ 3)) = ENNReal.ofReal (1 / 4) := by
  rw [Measure.restrict_congr_set Ioo_ae_eq_Ioc, ← ofReal_integral_eq_lintegral_ofReal]
  · rw [← intervalIntegral.integral_of_le zero_le_one, integral_pow]
    norm_num
  · exact (Continuous.integrableOn_Icc (by fun_prop)).mono_set Ioc_subset_Icc_self
  · exact (ae_restrict_mem measurableSet_Ioc).mono fun _ hr => (pow_pos hr.1 3).le

private def cone (f : ChartGroup → ℝ≥0∞) (q : ℍ[ℝ]) : ℝ≥0∞ :=
  (Metric.ball (0 : ℍ[ℝ]) 1 ∩ {z | 0 < z.re}).indicator (fun z => f (direction z)) q

private theorem measurable_cone {f : ChartGroup → ℝ≥0∞} (hf : Measurable f) :
    Measurable (cone f) :=
  (hf.comp measurable_direction).indicator
    (measurableSet_ball.inter (measurableSet_lt measurable_const Quaternion.continuous_re.measurable))

private theorem slice_meas_fixed {F : ℍ[ℝ] → ℝ≥0∞} (hF : Measurable F) (r : ℝ) :
    Measurable (fun y => slice F y r) := by
  change Measurable (Function.uncurry (slice F) ∘ (fun y : ChartVec => (y, r)))
  exact (measurable_slice hF).comp (measurable_id.prodMk measurable_const)

set_option maxHeartbeats 400000 in
private theorem cone_integral {f : ChartGroup → ℝ≥0∞} (hf : Measurable f) :
    (∫⁻ q, cone f q) = ENNReal.ofReal (1 / 4) *
      ∫⁻ x in Metric.ball (0 : ChartVec) 1, ENNReal.ofReal (chartJ x) * f (chartW x) := by
  have hz (q : ℍ[ℝ]) (hq : q.re ≤ 0) : cone f q = 0 :=
    indicator_of_notMem (fun h => (not_lt.mpr hq) h.2) _
  let M := ∫⁻ x in Metric.ball (0 : ChartVec) 1, ENNReal.ofReal (chartJ x) * f (chartW x)
  have he (r : ℝ) (hr : r ∈ Ioi (0 : ℝ)) :
      (∫⁻ y, slice (cone f) y r) = (Iio (1 : ℝ)).indicator (fun t => ENNReal.ofReal (t ^ 3) * M) r := by
    change 0 < r at hr
    have hm := slice_meas_fixed (F := cone f) (measurable_cone hf) r
    rw [scale_three hm hr]
    simp_rw [slice_scaled _ hr]
    rw [lintegral_indicator measurableSet_ball]
    have hn (u : ChartGroup) : ‖r • (u : ℍ[ℝ])‖ = r := by
      rw [norm_smul, chartGroup_norm, mul_one, Real.norm_of_nonneg hr.le]
    by_cases h : r < 1
    · rw [indicator_of_mem (show r ∈ Iio (1 : ℝ) from h)]
      refine congrArg (ENNReal.ofReal (r ^ 3) * ·) (setLIntegral_congr_fun measurableSet_ball ?_)
      intro x hx
      have hp : 0 < (chartW x : ℍ[ℝ]).re := chartW_mem (by simpa using hx)
      have hs : r • (chartW x : ℍ[ℝ]) ∈ Metric.ball (0 : ℍ[ℝ]) 1 ∩ {z | 0 < z.re} := by
        refine ⟨by rw [Metric.mem_ball, dist_zero_right, hn]; exact h, ?_⟩
        change 0 < (r • (chartW x : ℍ[ℝ])).re
        simpa using mul_pos hr hp
      dsimp only
      rw [cone, indicator_of_mem hs, direction_pos hr]
    · have hzero (x : ChartVec) : cone f (r • (chartW x : ℍ[ℝ])) = 0 := by
        unfold cone
        refine indicator_of_notMem (fun hh => h ?_) _
        have hh' := hh.1
        rwa [Metric.mem_ball, dist_zero_right, hn] at hh'
      rw [indicator_of_notMem (show r ∉ Iio (1 : ℝ) from h)]
      simp [hzero]
  rw [slice_integral (measurable_cone hf) hz, setLIntegral_congr_fun measurableSet_Ioi he,
    setLIntegral_indicator measurableSet_Iio, inter_comm, Ioi_inter_Iio,
    lintegral_mul_const _ (by fun_prop), radial_mass]

private theorem cone_cap {f : ChartGroup → ℝ≥0∞} (hf : Measurable f) :
    (∫⁻ q, cone f q) =
      ENNReal.ofReal (Real.pi ^ 2 / 2) * ∫⁻ u in chartCap, f u ∂ν := by
  rw [← lintegral_indicator measurableSet_chartCap,
    ← direction_integral ν (hf.indicator measurableSet_chartCap),
    ← lintegral_indicator measurableSet_ball]
  have hn : ∀ᵐ q : ℍ[ℝ], q ≠ 0 := compl_mem_ae_iff.mpr (measure_singleton 0)
  refine lintegral_congr_ae (hn.mono fun q hq => ?_)
  have he : direction q ∈ chartCap ↔ 0 < q.re := by
    change 0 < (direction q : ℍ[ℝ]).re ↔ _
    rw [direction_coe hq]
    have hp := inv_pos.mpr (norm_pos_iff.mpr hq)
    simpa using (mul_pos_iff_of_pos_left hp : 0 < ‖q‖⁻¹ * q.re ↔ 0 < q.re)
  by_cases hb : q ∈ Metric.ball (0 : ℍ[ℝ]) 1
  · rw [indicator_of_mem hb]
    by_cases hr : 0 < q.re
    · rw [cone, indicator_of_mem (show q ∈ Metric.ball (0 : ℍ[ℝ]) 1 ∩ {z | 0 < z.re}
        from ⟨hb, hr⟩), indicator_of_mem (he.mpr hr)]
    · rw [cone, indicator_of_notMem (show q ∉ Metric.ball (0 : ℍ[ℝ]) 1 ∩ {z | 0 < z.re}
        from fun h => hr h.2), indicator_of_notMem (mt he.mp hr)]
  · rw [indicator_of_notMem hb, cone, indicator_of_notMem
      (show q ∉ Metric.ball (0 : ℍ[ℝ]) 1 ∩ {z | 0 < z.re} from fun h => hb h.1)]

/-- La mesure de Haar probabilité sur la calotte réelle positive.
L'intégrande est mesurable à valeurs dans les réels positifs étendus. -/
theorem haar_chart {f : ChartGroup → ℝ≥0∞} (hf : Measurable f) :
    (∫⁻ u in chartCap, f u ∂ν) =
      ∫⁻ x in Metric.ball (0 : ChartVec) 1, ENNReal.ofReal (chartDensity x) * f (chartW x) := by
  have he := (cone_cap ν hf).symm.trans (cone_integral hf)
  apply (ENNReal.mul_right_inj (a := ENNReal.ofReal (Real.pi ^ 2 / 2))
    (by positivity) ENNReal.ofReal_ne_top).mp
  rw [he, ← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top,
    ← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine setLIntegral_congr_fun measurableSet_ball fun x _ => ?_
  rw [← mul_assoc, ← mul_assoc, ← ENNReal.ofReal_mul (by positivity),
    ← ENNReal.ofReal_mul (by positivity)]
  have hc : 1 / 4 * chartJ x = Real.pi ^ 2 / 2 * chartDensity x := by
    unfold chartDensity
    field_simp
    ring
  rw [hc]

theorem haar_chart_preserving :
    MeasurePreserving chartW
      ((volume.restrict (Metric.ball (0 : ChartVec) 1)).withDensity
        (fun x => ENNReal.ofReal (chartDensity x))) (ν.restrict chartCap) := by
  refine ⟨measurable_chartW, ?_⟩
  ext s hs
  have hf : Measurable (s.indicator (1 : ChartGroup → ℝ≥0∞)) := measurable_one.indicator hs
  have hm : Measurable (fun x => s.indicator (1 : ChartGroup → ℝ≥0∞) (chartW x)) :=
    hf.comp measurable_chartW
  rw [← lintegral_indicator_one hs, ← lintegral_indicator_one hs, lintegral_map hf measurable_chartW,
    lintegral_withDensity_eq_lintegral_mul _ measurable_chartDensity.ennreal_ofReal hm]
  exact (haar_chart ν hf).symm

/-! ## Produits finis

La décomposition suivant la première coordonnée et le lemme sur les
mesures produits sont adaptés de YM/Work/F05/PiDensity.lean, Apache-2.0.
La décomposition y adapte integral_fin_nat_prod_eq_prod de Mathlib,
copyright (c) 2023 Xavier Roblot, Apache-2.0.
-/

private theorem chartProdFin {n : ℕ} (μ : Fin n → Measure ChartVec)
    [∀ i, SigmaFinite (μ i)] (f : Fin n → ChartVec → ℝ≥0∞) (hf : ∀ i, Measurable (f i)) :
    (∫⁻ x : Fin n → ChartVec, ∏ i, f i (x i) ∂Measure.pi μ) = ∏ i, ∫⁻ x, f i x ∂μ i := by
  induction n with
  | zero => simp
  | succ n ih =>
    let W := (measurePreserving_piFinSuccAbove μ 0).symm
    calc
      _ = ∫⁻ x : ChartVec × (Fin n → ChartVec),
          f 0 x.1 * ∏ i : Fin n, f i.succ (x.2 i) ∂((μ 0).prod (Measure.pi fun i => μ i.succ)) := by
            rw [W.lintegral_map_equiv]
            simp_rw [MeasurableEquiv.piFinSuccAbove_symm_apply, Fin.insertNthEquiv,
              Fin.prod_univ_succ, Fin.insertNth_zero, Equiv.coe_fn_mk, Fin.cons_succ,
              Fin.zero_succAbove, cast_eq, Fin.cons_zero]
      _ = (∫⁻ x, f 0 x ∂μ 0) * (∫⁻ x : Fin n → ChartVec,
          ∏ i : Fin n, f i.succ (x i) ∂Measure.pi fun i => μ i.succ) :=
            lintegral_prod_mul (hf 0).aemeasurable
              (g := fun x : Fin n → ChartVec => ∏ i : Fin n, f i.succ (x i))
              (by apply Measurable.aemeasurable; fun_prop)
      _ = _ := by
            rw [ih (fun i : Fin n => μ i.succ) (fun i => f i.succ) (fun i => hf i.succ),
              Fin.prod_univ_succ]

variable {I : Type} [Fintype I]

private theorem chartProdIntegral (μ : I → Measure ChartVec) [∀ i, SigmaFinite (μ i)]
    (f : I → ChartVec → ℝ≥0∞) (hf : ∀ i, Measurable (f i)) :
    (∫⁻ x : I → ChartVec, ∏ i, f i (x i) ∂Measure.pi μ) = ∏ i, ∫⁻ x, f i x ∂μ i := by
  let e := (Fintype.equivFin I).symm
  rw [(measurePreserving_piCongrLeft μ e).lintegral_map_equiv]
  simp_rw [← e.prod_comp, MeasurableEquiv.coe_piCongrLeft, Equiv.piCongrLeft_apply_apply]
  exact chartProdFin _ _ (fun i => hf (e i))

private theorem chartProdMeasure (μ : I → Measure ChartVec) [∀ i, SigmaFinite (μ i)]
    (f : I → ChartVec → ℝ≥0∞) (hf : ∀ i, Measurable (f i))
    [∀ i, SigmaFinite ((μ i).withDensity (f i))] :
    (Measure.pi μ).withDensity (fun x => ∏ i, f i (x i)) =
      Measure.pi (fun i => (μ i).withDensity (f i)) := by
  refine Eq.symm (Measure.pi_eq (fun s hs => ?_))
  simp_rw [withDensity_apply _ (hs _), withDensity_apply _ (.univ_pi hs), Measure.restrict_pi_pi]
  exact chartProdIntegral _ _ hf

def chartDomain (I : Type) : Set (I → ChartVec) :=
  univ.pi (fun _ => Metric.ball (0 : ChartVec) 1)

def chartCaps (I : Type) : Set (I → ChartGroup) := univ.pi (fun _ => chartCap)

def chartWeight (x : I → ChartVec) : ℝ := ∏ i, chartDensity (x i)

theorem chartWeight_eq (x : I → ChartVec) :
    chartWeight x = ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card I * ∏ i, chartJ (x i) := by
  simp [chartWeight, chartDensity, Finset.prod_mul_distrib]

theorem measurable_chartWeight : Measurable (chartWeight (I := I)) :=
  Finset.measurable_prod _ fun i _ => measurable_chartDensity.comp (measurable_pi_apply i)

theorem chartWeight_nonneg (x : I → ChartVec) : 0 ≤ chartWeight x :=
  Finset.prod_nonneg fun _ _ => chartDensity_nonneg _

theorem haar_chart_pi_preserving :
    MeasurePreserving (fun (x : I → ChartVec) i => chartW (x i))
      ((volume.restrict (chartDomain I)).withDensity (fun x => ENNReal.ofReal (chartWeight x)))
      ((Measure.pi fun _ : I => ν).restrict (chartCaps I)) := by
  let μ := (volume : Measure ChartVec).restrict (Metric.ball 0 1)
  let d := fun x => ENNReal.ofReal (chartDensity x)
  have : SigmaFinite μ := by unfold μ; infer_instance
  have : SigmaFinite (μ.withDensity d) := SigmaFinite.withDensity_ofReal _
  have hm : (volume : Measure (I → ChartVec)).restrict (chartDomain I) =
      Measure.pi (fun _ => μ) := Measure.restrict_pi_pi ..
  have hd : (fun x : I → ChartVec => ENNReal.ofReal (chartWeight x)) =
      fun x => ∏ i, d (x i) := by
    funext x
    exact ENNReal.ofReal_prod_of_nonneg (s := Finset.univ) (fun i _ => chartDensity_nonneg (x i))
  have hp := chartProdMeasure (fun _ : I => μ) (fun _ => d)
    (fun _ => measurable_chartDensity.ennreal_ofReal)
  rw [hm, hd, hp, chartCaps, Measure.restrict_pi_pi]
  exact measurePreserving_pi _ _ (fun _ : I => haar_chart_preserving ν)

/-- Formule produit pour un nombre quelconque de sites ou de liens. -/
theorem haar_chart_pi {F : (I → ChartGroup) → ℝ≥0∞} (hF : Measurable F) :
    (∫⁻ u in chartCaps I, F u ∂Measure.pi fun _ => ν) =
      ∫⁻ x in chartDomain I, ENNReal.ofReal (chartWeight x) * F (fun i => chartW (x i)) := by
  have hp := haar_chart_pi_preserving (I := I) ν
  rw [← hp.lintegral_comp hF]
  exact lintegral_withDensity_eq_lintegral_mul _
    measurable_chartWeight.ennreal_ofReal (hF.comp hp.measurable)

/-- Version réelle, avec la convention de Mathlib pour les intégrales de Bochner. -/
theorem haar_chart_pi_real {F : (I → ChartGroup) → ℝ} (hF : Measurable F) :
    (∫ u in chartCaps I, F u ∂Measure.pi fun _ => ν) =
      ∫ x in chartDomain I, chartWeight x * F (fun i => chartW (x i)) := by
  have hp := haar_chart_pi_preserving (I := I) ν
  have he := integral_map (μ := (volume.restrict (chartDomain I)).withDensity
      (fun x => ENNReal.ofReal (chartWeight x))) hp.measurable.aemeasurable hF.aestronglyMeasurable
  rw [hp.map_eq] at he
  rw [he, integral_withDensity_eq_integral_toReal_smul measurable_chartWeight.ennreal_ofReal
    (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  dsimp only
  rw [ENNReal.toReal_ofReal (chartWeight_nonneg _), smul_eq_mul]


/-! ## Inverse et restriction à une boule de la norme euclidienne totale -/

def chartIm (u : ChartGroup) : ChartVec := (quatPair.symm (u : ℍ[ℝ])).snd

theorem measurable_chartIm : Measurable chartIm :=
  measurable_snd.comp ((WithLp.volume_preserving_symm_measurableEquiv_toLp_prod
    ℝ ChartVec).measurable.comp
      (quatPair.symm.continuous.measurable.comp measurable_subtype_coe))

theorem chartIm_chartW {x : ChartVec} (hx : ‖x‖ < 1) : chartIm (chartW x) = x := by
  unfold chartIm
  rw [chartW_coe hx]
  exact congrArg (fun z : WithLp 2 (ℝ × ChartVec) => z.snd)
    (quatPair.symm_apply_apply (WithLp.toLp 2 (Real.sqrt (1 - ‖x‖ ^ 2), x)))

theorem chartIm_decompose (u : ChartGroup) :
    ((u : ℍ[ℝ]).re : ℍ[ℝ]) + imVec (chartIm u) = (u : ℍ[ℝ]) :=
  quatPair.apply_symm_apply (u : ℍ[ℝ])

theorem chartIm_norm_sq (u : ChartGroup) :
    (u : ℍ[ℝ]).re ^ 2 + ‖chartIm u‖ ^ 2 = 1 := by
  rw [← norm_sq_chartPair, chartIm_decompose, chartGroup_norm, one_pow]

theorem chartIm_mem {u : ChartGroup} (hu : u ∈ chartCap) : ‖chartIm u‖ < 1 := by
  change 0 < (u : ℍ[ℝ]).re at hu
  nlinarith [chartIm_norm_sq u, sq_pos_of_pos hu]

theorem chartW_chartIm {u : ChartGroup} (hu : u ∈ chartCap) : chartW (chartIm u) = u := by
  apply Subtype.ext
  rw [chartW_coe (chartIm_mem hu)]
  have he : 1 - ‖chartIm u‖ ^ 2 = (u : ℍ[ℝ]).re ^ 2 := by linarith [chartIm_norm_sq u]
  change 0 < (u : ℍ[ℝ]).re at hu
  rw [he, Real.sqrt_sq hu.le, chartIm_decompose]

theorem measurable_chartIm_pi {α : Type} :
    Measurable (fun u : α → ChartGroup => fun i => chartIm (u i)) := by
  apply measurable_pi_lambda
  intro i
  exact measurable_chartIm.comp (measurable_pi_apply i)

/-- Le domaine peut coupler toutes les variables, par exemple la boule
fermée de rayon H dans la norme euclidienne totale. -/
theorem haar_chart_patch {S : Set (I → ChartVec)} (hS : MeasurableSet S)
    (hsub : S ⊆ chartDomain I) {F : (I → ChartGroup) → ℝ} (hF : Measurable F) :
    (∫ u in (fun u : I → ChartGroup => fun i => chartIm (u i)) ⁻¹' S ∩ chartCaps I,
        F u ∂Measure.pi fun _ => ν) = ∫ x in S, chartWeight x * F (fun i => chartW (x i)) := by
  let A := (fun u : I → ChartGroup => fun i => chartIm (u i)) ⁻¹' S
  have ha : MeasurableSet A :=
    measurable_chartIm_pi hS
  have he := haar_chart_pi_real ν (hF.indicator ha)
  rw [setIntegral_indicator ha, inter_comm] at he
  refine he.trans ?_
  have hd : MeasurableSet (chartDomain I) := MeasurableSet.univ_pi fun _ => measurableSet_ball
  calc
    _ = ∫ x in chartDomain I,
        S.indicator (fun y => chartWeight y * F (fun i => chartW (y i))) x := by
      refine setIntegral_congr_fun hd fun x hx => ?_
      have hx' (i : I) : ‖x i‖ < 1 := by simpa using hx i (mem_univ i)
      have hiff : (fun i => chartW (x i)) ∈ A ↔ x ∈ S := by
        change (fun i => chartIm (chartW (x i))) ∈ S ↔ _
        simp_rw [fun i => chartIm_chartW (hx' i)]
      by_cases h : x ∈ S
      · rw [indicator_of_mem h, indicator_of_mem (hiff.mpr h)]
      · rw [indicator_of_notMem h, indicator_of_notMem (mt hiff.mp h), mul_zero]
    _ = _ := by rw [setIntegral_indicator hS, inter_eq_right.mpr hsub]

def chartBall (I : Type) [Fintype I] (H : ℝ) : Set (I → ChartVec) :=
  {x | ∑ i, ‖x i‖ ^ 2 ≤ H ^ 2}

theorem measurableSet_chartBall (H : ℝ) : MeasurableSet (chartBall I H) :=
  measurableSet_le (show Measurable (fun x : I → ChartVec => ∑ i, ‖x i‖ ^ 2)
    from by fun_prop) measurable_const

theorem chartBall_subset {H : ℝ} (hH : H ^ 2 < 1) : chartBall I H ⊆ chartDomain I := by
  intro x hx i _
  have hs : ‖x i‖ ^ 2 ≤ H ^ 2 :=
    (Finset.single_le_sum (f := fun j => ‖x j‖ ^ 2) (fun _ _ => sq_nonneg _)
      (Finset.mem_univ i)).trans hx
  rw [Metric.mem_ball, dist_zero_right]
  nlinarith

def chartPatch (I : Type) [Fintype I] (H : ℝ) : Set (I → ChartGroup) :=
  (fun u => fun i => chartIm (u i)) ⁻¹' chartBall I H ∩ chartCaps I

theorem measurableSet_chartPatch (H : ℝ) : MeasurableSet (chartPatch I H) :=
  (measurable_chartIm_pi
    (measurableSet_chartBall H)).inter (MeasurableSet.univ_pi fun _ => measurableSet_chartCap)

theorem chartPatch_outside {H : ℝ} (hH : H ^ 2 ≤ 1) {u : I → ChartGroup}
    (hu : u ∉ chartPatch I H) : H ^ 2 ≤ ∑ i, ‖(u i : ℍ[ℝ]) - 1‖ ^ 2 := by
  by_contra! h
  have he (v : ChartGroup) :
      ‖(v : ℍ[ℝ]) - 1‖ ^ 2 = ((v : ℍ[ℝ]).re - 1) ^ 2 + ‖chartIm v‖ ^ 2 := by
    rw [← norm_sq_chartPair]
    have hq : (((v : ℍ[ℝ]).re - 1 : ℝ) : ℍ[ℝ]) + imVec (chartIm v) = (v : ℍ[ℝ]) - 1 := by
      rw [Quaternion.coe_sub, Quaternion.coe_one, sub_add_eq_add_sub, chartIm_decompose]
    rw [hq]
  apply hu
  constructor
  · change (∑ i, ‖chartIm (u i)‖ ^ 2) ≤ H ^ 2
    exact (Finset.sum_le_sum (s := Finset.univ) fun i _ =>
      show ‖chartIm (u i)‖ ^ 2 ≤ ‖(u i : ℍ[ℝ]) - 1‖ ^ 2 from by
        rw [he]; exact le_add_of_nonneg_left (sq_nonneg _)).trans h.le
  · intro i _
    have hi : ‖(u i : ℍ[ℝ]) - 1‖ ^ 2 < 1 :=
      (Finset.single_le_sum (f := fun j => ‖(u j : ℍ[ℝ]) - 1‖ ^ 2)
        (fun _ _ => sq_nonneg _) (Finset.mem_univ i)).trans_lt (h.trans_le hH)
    rw [he] at hi
    change 0 < (u i : ℍ[ℝ]).re
    nlinarith [sq_nonneg ‖chartIm (u i)‖]

/-! ## Les deux cartes centrées en ±1 -/

def chartReflect (u : I → ChartGroup) (i : I) : ChartGroup :=
  (⟨-1, unit_of_norm (by simp)⟩ : ChartGroup) * u i

omit [Fintype I] in
theorem chartReflect_coe (u : I → ChartGroup) (i : I) :
    (chartReflect u i : ℍ[ℝ]) = -(u i : ℍ[ℝ]) := by
  change (-1 : ℍ[ℝ]) * ↑(u i) = _
  rw [neg_one_mul]

theorem chartReflect_preserving :
    MeasurePreserving (chartReflect (I := I)) (Measure.pi fun _ => ν) (Measure.pi fun _ => ν) :=
  measurePreserving_pi _ _ (fun _ : I =>
    measurePreserving_mul_left ν (⟨-1, unit_of_norm (by simp)⟩ : ChartGroup))

def chartExterior (I : Type) [Fintype I] (H : ℝ) : Set (I → ChartGroup) :=
  (chartPatch I H ∪ chartReflect ⁻¹' chartPatch I H)ᶜ

theorem chartExterior_far {H : ℝ} (hH : H ^ 2 ≤ 1) {u : I → ChartGroup}
    (hu : u ∈ chartExterior I H) :
    H ^ 2 ≤ min (∑ i, ‖(u i : ℍ[ℝ]) - 1‖ ^ 2) (∑ i, ‖(u i : ℍ[ℝ]) + 1‖ ^ 2) := by
  refine le_min (chartPatch_outside hH (fun h => hu (Or.inl h))) ?_
  have he (i : I) : (chartReflect u i : ℍ[ℝ]) - 1 = -((u i : ℍ[ℝ]) + 1) := by
    rw [chartReflect_coe]; abel
  simpa only [he, norm_neg] using
    (chartPatch_outside (u := chartReflect u) hH (fun h => hu (Or.inr h)))

/-- Les deux boules ont la même intégrale pour tout poids invariant par
changement global de signe. La formule sépare explicitement le reste. -/
theorem haar_chart_split [Nonempty I] {H : ℝ} (hH : H ^ 2 < 1)
    {F : (I → ChartGroup) → ℝ} (hF : Measurable F)
    (hi : Integrable F (Measure.pi fun _ => ν)) (heven : ∀ u, F (chartReflect u) = F u) :
    (∫ u, F u ∂Measure.pi fun _ => ν) =
      2 * ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card I *
      (∫ x in chartBall I H, (∏ i, chartJ (x i)) * F (fun i => chartW (x i))) +
      ∫ u in chartExterior I H, F u ∂Measure.pi fun _ => ν := by
  let μ := Measure.pi fun _ : I => ν
  let S := chartPatch I H
  let T := chartReflect ⁻¹' S
  have hs : MeasurableSet S := measurableSet_chartPatch H
  have hp := chartReflect_preserving (I := I) ν
  have ht : MeasurableSet T := hp.measurable hs
  have hd : Disjoint S T := by
    refine Set.disjoint_left.mpr fun u hu hv => ?_
    obtain ⟨i⟩ := ‹Nonempty I›
    have hu' : 0 < (u i : ℍ[ℝ]).re := hu.2 i (mem_univ _)
    have hv' : 0 < (chartReflect u i : ℍ[ℝ]).re := hv.2 i (mem_univ _)
    rw [chartReflect_coe, Quaternion.re_neg] at hv'
    linarith
  have hneg : (∫ u in T, F u ∂μ) = ∫ u in S, F u ∂μ := by
    have hh := integral_map (μ := Measure.pi fun _ : I => ν) hp.measurable.aemeasurable (hF.indicator hs).aestronglyMeasurable
    rw [hp.map_eq, integral_indicator hs] at hh
    refine Eq.trans ?_ hh.symm
    rw [← integral_indicator ht]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    dsimp only
    by_cases h : chartReflect u ∈ S
    · rw [indicator_of_mem h, indicator_of_mem (show u ∈ T from h), heven]
    · rw [indicator_of_notMem h, indicator_of_notMem (show u ∉ T from h)]
  have he : (∫ u in S, F u ∂μ) =
      ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card I *
        ∫ x in chartBall I H, (∏ i, chartJ (x i)) * F (fun i => chartW (x i)) := by
    refine (haar_chart_patch ν (measurableSet_chartBall H) (chartBall_subset hH) hF).trans ?_
    simp_rw [chartWeight_eq, mul_assoc]
    rw [integral_const_mul]
  have hall := integral_add_compl (s := S ∪ T) (hs.union ht) hi
  change (∫ u in S ∪ T, F u ∂μ) + (∫ u in chartExterior I H, F u ∂μ) = _ at hall
  rw [setIntegral_union hd ht hi.integrableOn hi.integrableOn, hneg, he] at hall
  rw [← hall]
  ring

/-- Espace euclidien de dimension 3 fois le nombre de variables. -/
abbrev ChartSpace (I : Type) := EuclideanSpace ℝ (I × Fin 3)

def chartTuple (x : ChartSpace I) (i : I) : ChartVec :=
  WithLp.toLp 2 fun j => x (i, j)

-- Changement d'indices d'après YM/SectorNext/GAUSSIAN_SECTOR_CHANGE/Counting
-- et YM/AnalyticNext/CONNECTED_ACTIVITY_JETS_E6/Sift (Apache-2.0).
private theorem chart_curry :
    MeasurePreserving (MeasurableEquiv.curry I (Fin 3) ℝ) volume volume := by
  let e := MeasurableEquiv.curry I (Fin 3) ℝ
  suffices h : MeasurePreserving e.symm volume volume by exact h.symm
  refine ⟨e.symm.measurable, Eq.symm (Measure.pi_eq (μ := fun _ : I × Fin 3 =>
    (volume : Measure ℝ)) (fun s hs => ?_))⟩
  have he : e.symm ⁻¹' (univ.pi s) = univ.pi (fun i => univ.pi (fun j => s (i, j))) := by
    ext x; constructor
    · intro h i _ j _; exact h (i, j) (mem_univ _)
    · intro h i _; exact h i.1 (mem_univ _) i.2 (mem_univ _)
  rw [Measure.map_apply e.symm.measurable (MeasurableSet.univ_pi hs), he]
  simp_rw [volume_pi_pi, Fintype.prod_prod_type]

theorem chartSpace_preserving :
    MeasurePreserving (chartTuple (I := I)) volume volume :=
  (measurePreserving_pi (μ := fun _ : I => (volume : Measure (Fin 3 → ℝ)))
    (ν := fun _ : I => (volume : Measure ChartVec))
    (fun _ => PiLp.volume_preserving_toLp (Fin 3))).comp
      (chart_curry.comp (PiLp.volume_preserving_ofLp (I × Fin 3)))

theorem chartSpace_norm (x : ChartSpace I) : ‖x‖ ^ 2 = ∑ i, ‖chartTuple x i‖ ^ 2 := by
  simp_rw [EuclideanSpace.norm_sq_eq, Fintype.sum_prod_type]
  rfl

theorem chartSpace_dim : Module.finrank ℝ (ChartSpace I) = 3 * Fintype.card I := by
  simp [ChartSpace, Fintype.card_prod, Nat.mul_comm]

theorem chartSpace_integral {H : ℝ} (hH : 0 ≤ H) {f : (I → ChartVec) → ℝ}
    (hf : Measurable f) :
    (∫ x in chartBall I H, f x) =
      ∫ y in Metric.closedBall (0 : ChartSpace I) H, f (chartTuple y) := by
  have hp := chartSpace_preserving (I := I)
  have he : chartTuple ⁻¹' chartBall I H = Metric.closedBall (0 : ChartSpace I) H := by
    ext x
    change (∑ i, ‖chartTuple x i‖ ^ 2) ≤ H ^ 2 ↔ _
    rw [← chartSpace_norm, Metric.mem_closedBall, dist_zero_right]
    exact pow_le_pow_iff_left₀ (norm_nonneg x) hH (by norm_num)
  have hh := integral_map (μ := volume) hp.measurable.aemeasurable
    (hf.indicator (measurableSet_chartBall H)).aestronglyMeasurable
  rw [hp.map_eq, integral_indicator (measurableSet_chartBall H)] at hh
  refine hh.trans ?_
  rw [← integral_indicator measurableSet_closedBall, ← he]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x => by
    dsimp only
    by_cases h : chartTuple x ∈ chartBall I H
    · rw [indicator_of_mem h, indicator_of_mem (mem_preimage.mpr h)]
    · rw [indicator_of_notMem h, indicator_of_notMem (mt mem_preimage.mp h)])

def chartGauge (x : ChartSpace I) : I → ChartGroup := fun i => chartW (chartTuple x i)

def chartJac (x : ChartSpace I) : ℝ := ∏ i, chartJ (chartTuple x i)

/-- Identification de la partie imaginaire avec les coordonnées du champ.
La somme des carrés n'est pas divisée par le volume. -/
theorem chartGauge_parts {x : ChartSpace I} (hx : ‖x‖ < 1) :
    (∀ i, 0 ≤ (chartGauge x i : ℍ[ℝ]).re) ∧
    (∀ i, (chartGauge x i : ℍ[ℝ]).im = imVec (chartTuple x i)) ∧
    (∑ i, ‖(chartGauge x i : ℍ[ℝ]).im‖ ^ 2) = ‖x‖ ^ 2 := by
  have hb (i : I) : ‖chartTuple x i‖ < 1 := by
    have hh := Finset.single_le_sum (f := fun j => ‖chartTuple x j‖ ^ 2)
      (fun _ _ => sq_nonneg _) (Finset.mem_univ i)
    rw [← chartSpace_norm] at hh
    nlinarith [norm_nonneg x]
  have hi (i : I) : (chartGauge x i : ℍ[ℝ]).im = imVec (chartTuple x i) := by
    rw [chartGauge, chartW_coe (hb i)]
    ext <;> simp [imVec]
  refine ⟨fun i => (show 0 < (chartGauge x i : ℍ[ℝ]).re from chartW_mem (hb i)).le, hi, ?_⟩
  rw [chartSpace_norm]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [hi]
  simpa using norm_sq_chartPair 0 (chartTuple x i)

theorem measurable_chartExterior (H : ℝ) : MeasurableSet (chartExterior I H) := by
  have hm : Measurable (chartReflect (I := I)) := by
    apply measurable_pi_lambda; intro i
    exact measurable_const.mul (measurable_pi_apply i)
  exact ((measurableSet_chartPatch H).union (hm (measurableSet_chartPatch H))).compl

theorem measurable_chartGauge : Measurable (chartGauge (I := I)) := by
  apply measurable_pi_lambda; intro i
  exact measurable_chartW.comp ((measurable_pi_apply i).comp chartSpace_preserving.measurable)

theorem measurable_chartJ : Measurable chartJ := by unfold chartJ; fun_prop

theorem measurable_chartJac : Measurable (chartJac (I := I)) :=
  Finset.measurable_prod _ fun i =>
    fun _ => measurable_chartJ.comp ((measurable_pi_apply i).comp chartSpace_preserving.measurable)

/-- Identité hsplit du lemme 5 dans les mêmes coordonnées euclidiennes
que la gaussienne de référence. -/
theorem haar_chart_normalizer [Nonempty I] {H β : ℝ}
    (hH : H ^ 2 < 1) (hH0 : 0 ≤ H) (hβ : 0 ≤ β)
    {A : (I → ChartGroup) → ℝ} (hA : Measurable A) (ha0 : ∀ u, 0 ≤ A u)
    (heven : ∀ u, A (chartReflect u) = A u) :
    (∫ u, Real.exp (-(β * A u / 2)) ∂Measure.pi fun _ => ν) =
      2 * ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card I *
      (∫ x in Metric.closedBall (0 : ChartSpace I) H,
          chartJac x * Real.exp (-(β * A (chartGauge x) / 2))) +
        ∫ u in chartExterior I H, Real.exp (-(β * A u / 2)) ∂Measure.pi fun _ => ν := by
  let F := fun u => Real.exp (-(β * A u / 2))
  have hF : Measurable F := by unfold F; fun_prop
  have hi : Integrable F (Measure.pi fun _ => ν) := by
    refine (integrable_const (1 : ℝ)).mono' hF.aestronglyMeasurable
      (Filter.Eventually.of_forall fun u => ?_)
    change ‖Real.exp (-(β * A u / 2))‖ ≤ 1
    rw [Real.norm_of_nonneg (Real.exp_pos _).le]
    exact Real.exp_le_one_iff.mpr (neg_nonpos.mpr
      (div_nonneg (mul_nonneg hβ (ha0 u)) (by norm_num)))
  have hF' (u : I → ChartGroup) : F (chartReflect u) = F u := by unfold F; rw [heven]
  refine (haar_chart_split ν hH hF hi hF').trans ?_
  have hW : Measurable (fun x : I → ChartVec => fun i => chartW (x i)) := by
    apply measurable_pi_lambda; intro i
    exact measurable_chartW.comp (measurable_pi_apply i)
  have hj : Measurable (fun x : I → ChartVec => ∏ i, chartJ (x i)) :=
    Finset.measurable_prod _ fun i _ => measurable_chartJ.comp (measurable_pi_apply i)
  have hh : Measurable (fun x : I → ChartVec =>
      (∏ i, chartJ (x i)) * F (fun i => chartW (x i))) := hj.mul (hF.comp hW)
  rw [chartSpace_integral hH0 hh]
  rfl

/-! ## Raccord à la représentation de SUtwo

Les calculs matriciels adaptent Relecture.mat, Relecture.versSU2 et
Relecture.haar_transporte de Reunis/Haar3.lean (Kévin Rémondière,
Apache-2.0) à la double inclusion employée dans YM/Gauge/MatrixGroup.
Le groupe cible est le sous-groupe de U(2) de déterminant un.
-/

namespace ChartRepresentation

abbrev Mat := Matrix (Fin 2) (Fin 2) ℂ

def matrices : Subgroup (Matrix.unitaryGroup (Fin 2) ℂ) where
  carrier := {U | U.val.det = 1}
  one_mem' := Matrix.det_one
  mul_mem' {U V} hU hV := by
    change (U.val * V.val).det = 1
    rw [Matrix.det_mul, hU, hV, one_mul]
  inv_mem' {U} hU := by
    change (star U.val).det = 1
    rw [Matrix.star_eq_conjTranspose, Matrix.det_conjTranspose, hU, star_one]

/-- The usual map from the quaternions to `M₂(ℂ)`. -/
def mat (q : Quaternion ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![⟨q.re, q.imI⟩, ⟨q.imJ, q.imK⟩; ⟨-q.imJ, q.imK⟩, ⟨q.re, -q.imI⟩]

set_option linter.unreachableTactic false in
set_option linter.unusedTactic false in
theorem mat_one : mat 1 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [mat] <;> rfl

theorem mat_mul (p q : Quaternion ℝ) : mat (p * q) = mat p * mat q := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    simp [mat, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

theorem mat_star (q : Quaternion ℝ) : mat (star q) = star (mat q) := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [mat, Matrix.star_apply]

theorem mat_det (q : Quaternion ℝ) : (mat q).det = ((q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 : ℝ) : ℂ) := by
  rw [Matrix.det_fin_two]
  apply Complex.ext <;> simp [mat, pow_two] <;> ring

theorem mat_trace (q : Quaternion ℝ) : (mat q).trace = ((2 * q.re : ℝ) : ℂ) := by
  rw [Matrix.trace_fin_two]
  apply Complex.ext <;> simp [mat]
  ring

theorem mat_continue : Continuous mat := by
  refine continuous_matrix fun i j => ?_
  fin_cases i <;> fin_cases j <;> simp only [mat] <;>
  · refine (Complex.equivRealProdCLM.symm.continuous).comp (Continuous.prodMk ?_ ?_) <;>
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_imI
    | exact Quaternion.continuous_imJ
    | exact Quaternion.continuous_imK
    | exact Quaternion.continuous_imJ.neg
    | exact Quaternion.continuous_imI.neg

theorem unit_coords (u : unitary (Quaternion ℝ)) :
    (u : Quaternion ℝ).re ^ 2 + (u : Quaternion ℝ).imI ^ 2 + (u : Quaternion ℝ).imJ ^ 2 +
      (u : Quaternion ℝ).imK ^ 2 = 1 := by
  have h : star (u : Quaternion ℝ) * (u : Quaternion ℝ) = 1 := (Unitary.mem_iff.1 u.2).1
  rw [Quaternion.star_mul_self, Quaternion.normSq_def'] at h
  exact Quaternion.coe_injective (h.trans Quaternion.coe_one.symm)


private theorem chartMat_unit (u : ChartGroup) :
    mat (u : ℍ[ℝ]) ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  apply Matrix.mem_unitaryGroup_iff.mpr
  rw [← mat_star, ← mat_mul, (Unitary.mem_iff.mp u.property).2, mat_one]

def chartToSU2 : ChartGroup →* ↥matrices where
  toFun u := ⟨⟨mat u, chartMat_unit u⟩, by
    change (mat (u : ℍ[ℝ])).det = 1
    rw [mat_det, unit_coords]; simp⟩
  map_one' := Subtype.ext (Subtype.ext mat_one)
  map_mul' u v := Subtype.ext (Subtype.ext (mat_mul u v))

theorem chartToSU2_continuous : Continuous chartToSU2 :=
  Continuous.subtype_mk (Continuous.subtype_mk
    (mat_continue.comp continuous_subtype_val) _) _

theorem chartToSU2_injective : Function.Injective chartToSU2 := by
  intro u v h
  have hm : mat (u : Quaternion ℝ) = mat (v : Quaternion ℝ) := congrArg (fun U : ↥matrices => U.val.val) h
  have h00 := congrFun (congrFun hm 0) 0
  have h01 := congrFun (congrFun hm 0) 1
  simp only [mat, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_fin_one, Complex.mk.injEq] at h00 h01
  apply Subtype.ext
  ext
  · exact h00.1
  · exact h00.2
  · exact h01.1
  · exact h01.2

theorem chartToSU2_surjective : Function.Surjective chartToSU2 := by
  intro U
  let A := U.val.val
  have hdet : A.det = 1 := U.property
  have hU : A ∈ unitary Mat := U.val.property
  have hs : star A = Matrix.adjugate A := by
    have h1 : star A * A = 1 :=
      (Unitary.mem_iff.1 hU).1
    calc star A
        = star A *
            (A * Matrix.adjugate A) := by
          rw [Matrix.mul_adjugate, hdet, one_smul, mul_one]
      _ = _ := by rw [← mul_assoc, h1, one_mul]
  rw [Matrix.adjugate_fin_two] at hs
  have h11 : A 1 1 = star (A 0 0) := by
    have := congrFun (congrFun hs 0) 0
    simpa [Matrix.star_apply] using this.symm
  have h10 : A 1 0 = - star (A 0 1) := by
    have h := congrFun (congrFun hs 1) 0
    have h' : star (A 0 1) = - A 1 0 := by
      simpa [Matrix.star_apply] using h
    rw [h', neg_neg]
  let q : Quaternion ℝ := ⟨(A 0 0).re, (A 0 0).im,
    (A 0 1).re, (A 0 1).im⟩
  have hq : mat q = A := by
    ext i j
    fin_cases i <;> fin_cases j
    · apply Complex.ext <;> simp [mat, q]
    · apply Complex.ext <;> simp [mat, q]
    · change _ = A 1 0
      rw [h10]; apply Complex.ext <;> simp [mat, q]
    · change _ = A 1 1
      rw [h11]; apply Complex.ext <;> simp [mat, q]
  have hn : q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
    have := mat_det q
    rw [hq, hdet] at this
    exact_mod_cast this.symm
  have hqu : q ∈ unitary (Quaternion ℝ) := by
    have h1 : Quaternion.normSq q = 1 := by rw [Quaternion.normSq_def']; exact hn
    refine Unitary.mem_iff.2 ⟨?_, ?_⟩
    · rw [Quaternion.star_mul_self, h1]; simp
    · rw [Quaternion.self_mul_star, h1]; simp
  exact ⟨⟨q, hqu⟩, Subtype.ext (Subtype.ext hq)⟩

/-- **`unitary (Quaternion ℝ)` is SU(2)**: an isomorphism of groups. -/
def isoSU2 : unitary (Quaternion ℝ) ≃* ↥matrices :=
  MulEquiv.ofBijective chartToSU2 ⟨chartToSU2_injective, chartToSU2_surjective⟩


theorem chartToSU2_trace (u : ChartGroup) :
    (chartToSU2 u).val.val.trace.re / 2 = (u : ℍ[ℝ]).re := by
  change (mat (u : ℍ[ℝ])).trace.re / 2 = _
  rw [mat_trace]; simp

local instance : SecondCountableTopology Mat :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology (Matrix.unitaryGroup (Fin 2) ℂ) :=
  TopologicalSpace.Subtype.secondCountableTopology _
local instance : SecondCountableTopology ↥matrices :=
  TopologicalSpace.Subtype.secondCountableTopology _
local instance : MeasurableSpace ↥matrices := borel _
local instance : BorelSpace ↥matrices := ⟨rfl⟩

local instance : CompactSpace ChartGroup := by
  have he : (unitary ℍ[ℝ] : Set ℍ[ℝ]) = Metric.sphere 0 1 := by
    ext q
    rw [mem_sphere_zero_iff_norm]
    exact ⟨fun h => chartGroup_norm ⟨q, h⟩, unit_of_norm⟩
  apply isCompact_iff_compactSpace.mp
  rw [he]
  exact isCompact_sphere _ _

local instance : CompactSpace ↥matrices := by
  refine ⟨?_⟩
  rw [← Set.range_eq_univ.mpr chartToSU2_surjective]
  exact isCompact_range chartToSU2_continuous

theorem chartToSU2_preserving (ρ : Measure ChartGroup) [ρ.IsHaarMeasure]
    [IsProbabilityMeasure ρ] (σ : Measure ↥matrices) [σ.IsHaarMeasure]
    [IsProbabilityMeasure σ] : MeasurePreserving chartToSU2 ρ σ := by
  have : (Measure.map chartToSU2 ρ).IsHaarMeasure :=
    Measure.isHaarMeasure_map_of_isFiniteMeasure ρ chartToSU2
      chartToSU2_continuous chartToSU2_surjective
  have : IsProbabilityMeasure (Measure.map chartToSU2 ρ) :=
    (Measure.isProbabilityMeasure_map_iff chartToSU2_continuous.measurable.aemeasurable).mpr
      inferInstance
  exact ⟨chartToSU2_continuous.measurable, Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _⟩

end ChartRepresentation

#print axioms haar_chart
#print axioms haar_chart_pi
#print axioms haar_chart_pi_real
#print axioms haar_chart_patch
#print axioms chartPatch_outside
#print axioms chartExterior_far
#print axioms haar_chart_split
#print axioms chartGauge_parts
#print axioms chartSpace_integral
#print axioms haar_chart_normalizer
#print axioms ChartRepresentation.isoSU2
#print axioms ChartRepresentation.chartToSU2_preserving

end YM.Copies.L7
