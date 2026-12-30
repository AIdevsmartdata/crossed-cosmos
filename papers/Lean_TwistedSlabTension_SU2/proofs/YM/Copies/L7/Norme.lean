import Mathlib

/-!
# L7. Soft gauge normalizer

Local estimates for Lemma 5. The sums of squares contain no volume factor. The product calculation on a link also applies to quaternions conjugated by the background transport.
-/

open Filter MeasureTheory
open scoped Quaternion Topology

noncomputable section
namespace YM.Copies.L7

theorem norm_sq_quat_parts (q : ℍ[ℝ]) : ‖q‖ ^ 2 = q.re ^ 2 + ‖q.im‖ ^ 2 := by
  have he (v : ℍ[ℝ]) : ‖v‖ ^ 2 = v.re ^ 2 + v.imI ^ 2 + v.imJ ^ 2 + v.imK ^ 2 := by
    rw [sq, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def']
  rw [he, he]; simp; ring

/-- For the positive root, the real part falls short of 1 by at most the squared radius. -/
theorem chart_remainder (q : ℍ[ℝ]) (hu : ‖q‖ = 1) (hr : 0 ≤ q.re) :
    ‖q - 1 - q.im‖ ≤ ‖q.im‖ ^ 2 ∧
    ‖q - 1‖ ^ 2 = ‖q.im‖ ^ 2 + (1 - q.re) ^ 2 ∧ ‖q - 1‖ ≤ 2 * ‖q.im‖ := by
  have hs := norm_sq_quat_parts q
  rw [hu] at hs
  have h1 : q.re ≤ 1 := by nlinarith [sq_nonneg ‖q.im‖]
  have h2 : 1 - q.re ≤ ‖q.im‖ ^ 2 := by nlinarith [mul_nonneg hr (sub_nonneg.mpr h1)]
  have he : ‖q - 1‖ ^ 2 = ‖q.im‖ ^ 2 + (1 - q.re) ^ 2 := by
    have him : (q - 1).im = q.im := by ext <;> simp
    rw [norm_sq_quat_parts, him]; simp; ring
  refine ⟨?_, he, ?_⟩
  · have him : (q - 1 - q.im).im = 0 := by ext <;> simp
    have ht := norm_sq_quat_parts (q - 1 - q.im)
    rw [him] at ht
    simp at ht
    have h3 : ‖q - 1 - q.im‖ = 1 - q.re := by
      exact (sq_eq_sq₀ (norm_nonneg _) (sub_nonneg.mpr h1)).mp (by nlinarith)
    exact h3.le.trans h2
  · nlinarith [norm_nonneg q.im, norm_nonneg (q - 1), sq_nonneg ‖q.im‖,
      mul_nonneg hr (sub_nonneg.mpr h1)]

/-- The product of the three factors on an oriented link, with an explicit constant. -/
theorem gauge_link_expansion (p q r : ℍ[ℝ])
    (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) (hr : ‖r‖ = 1)
    (hp0 : 0 ≤ p.re) (hq0 : 0 ≤ q.re) (hr0 : 0 ≤ r.re) :
    ‖p * q * r - 1 - (p.im + q.im + r.im)‖ ≤
      3 * (‖p.im‖ ^ 2 + ‖q.im‖ ^ 2 + ‖r.im‖ ^ 2) := by
  obtain ⟨hp', _, _⟩ := chart_remainder p hp hp0
  obtain ⟨hq', _, hq''⟩ := chart_remainder q hq hq0
  obtain ⟨hr', _, hr''⟩ := chart_remainder r hr hr0
  have he : p * q * r - 1 - (p.im + q.im + r.im) =
      (p - 1 - p.im) * q * r + (q - 1 - q.im) * r + (r - 1 - r.im) +
      (p.im * (q - 1) * r + p.im * (r - 1) + q.im * (r - 1)) := by
    noncomm_ring
  rw [he]
  refine (norm_add_le _ _).trans ?_
  have hsum (A B C : ℍ[ℝ]) : ‖A + B + C‖ ≤ ‖A‖ + ‖B‖ + ‖C‖ :=
    (norm_add_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)
  refine (add_le_add (hsum _ _ _) (hsum _ _ _)).trans ?_
  simp only [norm_mul, hq, hr, mul_one]
  nlinarith [mul_le_mul_of_nonneg_left hq'' (norm_nonneg p.im),
    mul_le_mul_of_nonneg_left hr'' (norm_nonneg p.im),
    mul_le_mul_of_nonneg_left hr'' (norm_nonneg q.im),
    sq_nonneg (‖p.im‖ - ‖q.im‖), sq_nonneg (‖p.im‖ - ‖r.im‖),
    sq_nonneg (‖q.im‖ - ‖r.im‖)]

variable {I : Type*} [Fintype I]

private theorem sum_square_aux (a : I → ℝ) (ha : ∀ i, 0 ≤ a i) :
    ∑ i, (a i) ^ 2 ≤ (∑ i, a i) ^ 2 := by
  rw [sq (∑ i, a i), Finset.sum_mul]
  exact Finset.sum_le_sum fun i _ => by
    rw [sq]
    exact mul_le_mul_of_nonneg_left
      (Finset.single_le_sum (f := a) (fun j _ => ha j) (Finset.mem_univ i)) (ha i)

/-- Quartic error bound for the gauge weight in a chart. -/
theorem gauge_chord_quartic (u : I → ℍ[ℝ]) (hu : ∀ i, ‖u i‖ = 1)
    (hr : ∀ i, 0 ≤ (u i).re) :
    0 ≤ (∑ i, ‖u i - 1‖ ^ 2) - ∑ i, ‖(u i).im‖ ^ 2 ∧
    (∑ i, ‖u i - 1‖ ^ 2) - (∑ i, ‖(u i).im‖ ^ 2) ≤ (∑ i, ‖(u i).im‖ ^ 2) ^ 2 := by
  have he (i : I) := (chart_remainder (u i) (hu i) (hr i)).2.1
  simp_rw [he]
  rw [Finset.sum_add_distrib, add_sub_cancel_left]
  refine ⟨Finset.sum_nonneg fun _ _ => sq_nonneg _, ?_⟩
  refine le_trans ?_ (sum_square_aux (fun i => ‖(u i).im‖ ^ 2) (fun _ => sq_nonneg _))
  refine Finset.sum_le_sum fun i _ => ?_
  have hs := norm_sq_quat_parts (u i)
  rw [hu i] at hs
  have h1 : (u i).re ≤ 1 := by nlinarith [sq_nonneg ‖(u i).im‖]
  exact pow_le_pow_left₀ (sub_nonneg.mpr h1)
    (by nlinarith [mul_nonneg (hr i) (sub_nonneg.mpr h1)]) _

/-- We bound the error in the action directly using chord lengths. The sum of squares counts both endpoints of each link. In four dimensions the gauge transformations contribute at most 8 H² and the links at most H². -/
theorem gauge_cubic (p q r : I → ℍ[ℝ]) {H : ℝ} (hH : 0 ≤ H)
    (hp : ∀ i, ‖p i‖ = 1) (hq : ∀ i, ‖q i‖ = 1) (hr : ∀ i, ‖r i‖ = 1)
    (hp0 : ∀ i, 0 ≤ (p i).re) (hq0 : ∀ i, 0 ≤ (q i).re) (hr0 : ∀ i, 0 ≤ (r i).re)
    (hs : ∑ i, (‖(p i).im‖ ^ 2 + ‖(q i).im‖ ^ 2 + ‖(r i).im‖ ^ 2) ≤ 9 * H ^ 2) :
    |(∑ i, ‖p i * q i * r i - 1‖ ^ 2) -
      ∑ i, ‖(p i).im + (q i).im + (r i).im‖ ^ 2| ≤ 1000 * H ^ 3 := by
  let a := fun i => ‖(p i).im‖ ^ 2 + ‖(q i).im‖ ^ 2 + ‖(r i).im‖ ^ 2
  have ha (i : I) : 0 ≤ a i := by unfold a; positivity
  have hi (i : I) : a i ≤ 9 * H ^ 2 :=
    (Finset.single_le_sum (f := a) (fun j _ => ha j) (Finset.mem_univ i)).trans hs
  have hb (i : I) : ‖p i * q i * r i - 1‖ + ‖(p i).im + (q i).im + (r i).im‖ ≤ 27 * H := by
    have hsum (A B C : ℍ[ℝ]) : ‖A + B + C‖ ≤ ‖A‖ + ‖B‖ + ‖C‖ :=
      (norm_add_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)
    have he : p i * q i * r i - 1 =
        (p i - 1) * q i * r i + (q i - 1) * r i + (r i - 1) := by noncomm_ring
    rw [he]
    refine (add_le_add (hsum _ _ _) (hsum _ _ _)).trans ?_
    simp only [norm_mul, hq i, hr i, mul_one]
    have hc := hi i
    unfold a at hc
    have hd : ‖(p i).im‖ + ‖(q i).im‖ + ‖(r i).im‖ ≤ 9 * H := by
      have hh : (‖(p i).im‖ + ‖(q i).im‖ + ‖(r i).im‖) ^ 2 ≤ 27 * H ^ 2 := by
        nlinarith [sq_nonneg (‖(p i).im‖ - ‖(q i).im‖), sq_nonneg (‖(p i).im‖ - ‖(r i).im‖),
          sq_nonneg (‖(q i).im‖ - ‖(r i).im‖)]
      nlinarith [sq_nonneg H]
    linarith [(chart_remainder (p i) (hp i) (hp0 i)).2.2,
      (chart_remainder (q i) (hq i) (hq0 i)).2.2, (chart_remainder (r i) (hr i) (hr0 i)).2.2]
  rw [← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  calc
    _ ≤ ∑ i, 3 * a i * (27 * H) := by
      refine Finset.sum_le_sum fun i _ => ?_
      rw [sq_sub_sq, abs_mul, abs_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
      have hc := gauge_link_expansion _ _ _ (hp i) (hq i) (hr i) (hp0 i) (hq0 i) (hr0 i)
      exact mul_le_mul (hb i) ((abs_norm_sub_norm_le _ _).trans hc)
        (abs_nonneg _) (by positivity) |>.trans_eq (mul_comm _ _)
    _ = 3 * (∑ i, a i) * (27 * H) := by rw [← Finset.sum_mul, ← Finset.mul_sum]
    _ ≤ 3 * (9 * H ^ 2) * (27 * H) :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hs (by norm_num)) (by positivity)
    _ ≤ _ := by linarith [pow_nonneg hH 3]


/-- Outside both charts, a Poincaré bound on the gauge transformation gives `hfar`. The sum of squared chord lengths for the links is at most 2 R². -/
theorem gauge_exterior_cost (p q r : I → ℍ[ℝ]) {P H R : ℝ} (hP : 0 < P)
    (hp : ∀ i, ‖p i‖ = 1) (hr : ∀ i, ‖r i‖ = 1)
    (hfar : H ^ 2 ≤ P ^ 2 * ∑ i, ‖p i * r i - 1‖ ^ 2)
    (hq : ∑ i, ‖q i - 1‖ ^ 2 ≤ 2 * R ^ 2)
    (hR : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2) :
    H ^ 2 / (4 * P ^ 2) ≤ ∑ i, ‖p i * q i * r i - 1‖ ^ 2 := by
  have he (i : I) : ‖p i * r i - 1‖ ^ 2 ≤
      2 * (‖p i * q i * r i - 1‖ ^ 2 + ‖q i - 1‖ ^ 2) := by
    have hu : p i * r i - 1 = p i * q i * r i - 1 - p i * (q i - 1) * r i := by
      noncomm_ring
    have hd := norm_sub_le (p i * q i * r i - 1) (p i * (q i - 1) * r i)
    rw [← hu] at hd
    rw [norm_mul, norm_mul, hp i, hr i, one_mul, mul_one] at hd
    exact (pow_le_pow_left₀ (norm_nonneg _) hd 2).trans
      (by nlinarith [sq_nonneg (‖p i * q i * r i - 1‖ - ‖q i - 1‖)])
  have hs := Finset.sum_le_sum (s := Finset.univ) (fun i _ => he i)
  rw [← Finset.mul_sum, Finset.sum_add_distrib] at hs
  rw [div_le_iff₀ (by positivity)]
  linarith [hfar.trans (mul_le_mul_of_nonneg_left hs (sq_nonneg _)),
    mul_le_mul_of_nonneg_left hq (sq_nonneg P)]

section Gaussian

variable {E Y : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [NormedAddCommGroup Y] [NormedSpace ℝ Y]
  (μ : Measure E) [μ.IsAddHaarMeasure] (d : E →ₗ[ℝ] Y)

/-- Exact cost of halving the Gaussian parameter. -/
theorem gauge_half_mass (β : ℝ) :
    (∫ x, Real.exp (-(β * ‖d x‖ ^ 2 / 4)) ∂μ) =
      (Real.sqrt 2) ^ Module.finrank ℝ E * ∫ x, Real.exp (-(β * ‖d x‖ ^ 2 / 2)) ∂μ := by
  let c : ℝ := (Real.sqrt 2)⁻¹
  have hc : 0 < c := by unfold c; positivity
  have hs : c ^ 2 = (2 : ℝ)⁻¹ := by unfold c; rw [inv_pow, Real.sq_sqrt (by norm_num)]
  have he (x : E) : Real.exp (-(β * ‖d x‖ ^ 2 / 4)) =
      Real.exp (-(β * ‖d (c • x)‖ ^ 2 / 2)) := by
    rw [map_smul, norm_smul, Real.norm_of_nonneg hc.le, mul_pow, hs]
    congr 1; ring
  simp_rw [he]
  rw [Measure.integral_comp_smul_of_nonneg μ
    (fun x => Real.exp (-(β * ‖d x‖ ^ 2 / 2))) c (hR := hc.le), smul_eq_mul]
  unfold c
  rw [inv_pow, inv_inv]

/-- Tail of the shifted Gaussian. The factor is 2^(dim E/2) exp(−βH²/(16P²)). -/
theorem gauge_gaussian_tail {β H P : ℝ} (hβ : 0 ≤ β) (hP : 0 < P)
    (hd : ∀ y, ‖y‖ ≤ P * ‖d y‖) {b : E} (hb : ‖b‖ ≤ H / 2)
    (hI : 0 < ∫ y, Real.exp (-(β * ‖d y‖ ^ 2 / 2)) ∂μ) :
    (∫ y in (Metric.closedBall (0 : E) H)ᶜ, Real.exp (-(β * ‖d (y - b)‖ ^ 2 / 2)) ∂μ) ≤
      (Real.sqrt 2) ^ Module.finrank ℝ E * Real.exp (-(β * H ^ 2 / (16 * P ^ 2))) *
        ∫ y, Real.exp (-(β * ‖d y‖ ^ 2 / 2)) ∂μ := by
  let s := (Metric.closedBall (0 : E) H)ᶜ
  let f := fun y : E => Real.exp (-(β * ‖d (y - b)‖ ^ 2 / 2))
  let g := fun y : E => Real.exp (-(β * ‖d (y - b)‖ ^ 2 / 4))
  let K := Real.exp (-(β * H ^ 2 / (16 * P ^ 2)))
  have hp : 0 < K := Real.exp_pos _
  have hf : 0 < ∫ y, f y ∂μ := by
    unfold f
    rw [integral_sub_right_eq_self (fun y => Real.exp (-(β * ‖d y‖ ^ 2 / 2)))]
    exact hI
  have hg : (∫ y, g y ∂μ) =
      (Real.sqrt 2) ^ Module.finrank ℝ E * ∫ y, Real.exp (-(β * ‖d y‖ ^ 2 / 2)) ∂μ := by
    unfold g
    rw [integral_sub_right_eq_self (fun y => Real.exp (-(β * ‖d y‖ ^ 2 / 4)))]
    exact gauge_half_mass μ d β
  have hfi : Integrable f μ := by
    by_contra h; exact hf.ne' (integral_undef h)
  have hgi : Integrable g μ := by
    by_contra h
    have hpos : 0 < ∫ y, g y ∂μ := by rw [hg]; positivity
    exact hpos.ne' (integral_undef h)
  have hbnd (y : E) (hy : y ∈ s) : f y ≤ K * g y := by
    have hy' : H < ‖y‖ := by simpa [s] using hy
    have hw : H ≤ 2 * P * ‖d (y - b)‖ := by
      have ht := norm_add_le (y - b) b
      rw [sub_add_cancel] at ht
      linarith [hd (y - b)]
    have hH : 0 ≤ H := by linarith [norm_nonneg b]
    have hs : β * H ^ 2 / (16 * P ^ 2) ≤ β * ‖d (y - b)‖ ^ 2 / 4 := by
      rw [div_le_iff₀ (by positivity)]
      linarith [mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hH hw 2) hβ]
    unfold f g K
    rw [← Real.exp_add, Real.exp_le_exp]; linarith
  calc
    _ ≤ ∫ y in s, K * g y ∂μ := setIntegral_mono_on hfi.integrableOn
          (hgi.const_mul K).integrableOn measurableSet_closedBall.compl hbnd
    _ ≤ ∫ y, K * g y ∂μ := setIntegral_le_integral (hgi.const_mul K)
          (ae_of_all _ fun _ => mul_nonneg hp.le (Real.exp_pos _).le)
    _ = _ := by rw [integral_const_mul, hg]; unfold K; ring

end Gaussian


def gaugeEta (β H : ℝ) : ℝ := 500 * β * H ^ 3 + H ^ 2

def gaugeDelta (dim : ℕ) (β H P : ℝ) : ℝ :=
  (Real.sqrt 2) ^ dim * Real.exp (-(β * H ^ 2 / (16 * P ^ 2)))

def gaugeEpsilon (V : ℕ) (β H P R : ℝ) : ℝ :=
  β ^ (10 * V) * Real.exp (β * R ^ 2 / 2 - β * H ^ 2 / (8 * P ^ 2))

/-- The term w is the squared norm of the orthogonal component of the field. J is the chart density divided by its value at the center. -/
theorem gauge_local_bounds {β H w A D J : ℝ} (hβ : 0 ≤ β)
    (hJ : 1 ≤ J) (hJ' : J ≤ Real.exp (H ^ 2))
    (hA : |A - (w + D)| ≤ 1000 * H ^ 3) :
    Real.exp (-(gaugeEta β H)) * Real.exp (-(β * w / 2)) * Real.exp (-(β * D / 2)) ≤
      J * Real.exp (-(β * A / 2)) ∧
    J * Real.exp (-(β * A / 2)) ≤
      Real.exp (gaugeEta β H) * Real.exp (-(β * w / 2)) * Real.exp (-(β * D / 2)) := by
  obtain ⟨hl, hu⟩ := abs_le.mp hA
  constructor
  · refine le_trans ?_ (le_mul_of_one_le_left (Real.exp_pos _).le hJ)
    rw [← Real.exp_add, ← Real.exp_add, Real.exp_le_exp, gaugeEta]
    linarith [sq_nonneg H, mul_le_mul_of_nonneg_left hu hβ]
  · refine (mul_le_mul_of_nonneg_right hJ' (Real.exp_pos _).le).trans ?_
    rw [← Real.exp_add, ← Real.exp_add, ← Real.exp_add, Real.exp_le_exp, gaugeEta]
    linarith [mul_le_mul_of_nonneg_left hl hβ]

section Normalizer

variable {E Y : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [NormedAddCommGroup Y] [NormedSpace ℝ Y]
  (μ : Measure E) [μ.IsAddHaarMeasure] (d : E →ₗ[ℝ] Y)

def gaugeI0 (β : ℝ) : ℝ := ∫ y, Real.exp (-(β * ‖d y‖ ^ 2 / 2)) ∂μ

/-- Lemma 5 given the fields, the two charts and coercivity. The upper bound on the tail T is in units of Haar probability measure. The lower bound on B involves no division. -/
theorem gauge_normalizer_bounds {β H P R w N T c : ℝ} {V : ℕ} (hβ : 0 < β) (hP : 0 < P)
    (hd : ∀ y, ‖y‖ ≤ P * ‖d y‖) {b : E} (hb : ‖b‖ ≤ H / 2)
    (hw : w ≤ R ^ 2) (hc : 0 < c) (hI : 0 < gaugeI0 μ d β)
    (hB : 1 ≤ β ^ (10 * V) * (2 * c * gaugeI0 μ d β))
    {A J : E → ℝ}
    (hJ : ∀ x ∈ Metric.closedBall (0 : E) H, 1 ≤ J x ∧ J x ≤ Real.exp (H ^ 2))
    (hA : ∀ x ∈ Metric.closedBall (0 : E) H,
      |A x - (w + ‖d (x - b)‖ ^ 2)| ≤ 1000 * H ^ 3)
    (hi : IntegrableOn (fun x => J x * Real.exp (-(β * A x / 2))) (Metric.closedBall 0 H) μ)
    (hN : N = 2 * c *
      (∫ x in Metric.closedBall (0 : E) H, J x * Real.exp (-(β * A x / 2)) ∂μ) + T)
    (hT : 0 ≤ T ∧ T ≤ Real.exp (-(β * H ^ 2 / (8 * P ^ 2)))) :
    (1 - gaugeDelta (Module.finrank ℝ E) β H P) * Real.exp (-(gaugeEta β H)) ≤
      N / (2 * c * gaugeI0 μ d β * Real.exp (-(β * w / 2))) ∧
    N / (2 * c * gaugeI0 μ d β * Real.exp (-(β * w / 2))) ≤
      Real.exp (gaugeEta β H) + gaugeEpsilon V β H P R := by
  let D := Metric.closedBall (0 : E) H
  let g := fun y : E => Real.exp (-(β * ‖d (y - b)‖ ^ 2 / 2))
  let v := Real.exp (-(β * w / 2))
  let δ := gaugeDelta (Module.finrank ℝ E) β H P
  let η := gaugeEta β H
  let I₀ := gaugeI0 μ d β
  let Z := ∫ x in D, J x * Real.exp (-(β * A x / 2)) ∂μ
  have hv : 0 < v := Real.exp_pos _
  have hpos : 0 < 2 * c * I₀ * v := mul_pos (mul_pos (by positivity) hI) hv
  have hg : (∫ y, g y ∂μ) = I₀ := by
    unfold g
    rw [integral_sub_right_eq_self (fun y => Real.exp (-(β * ‖d y‖ ^ 2 / 2)))]
    rfl
  have hgi : Integrable g μ := by
    by_contra h
    exact hI.ne' (hg.symm.trans (integral_undef h))
  have hs : (∫ x in Dᶜ, g x ∂μ) ≤ δ * I₀ := gauge_gaussian_tail μ d hβ.le hP hd hb hI
  have hs' : (1 - δ) * I₀ ≤ ∫ x in D, g x ∂μ := by
    have hu := integral_add_compl (s := D) measurableSet_closedBall hgi
    rw [hg] at hu
    linarith
  have hcomp (x : E) (hx : x ∈ D) := gauge_local_bounds hβ.le (hJ x hx).1
    (hJ x hx).2 (hA x hx)
  have hl : Real.exp (-η) * v * ((1 - δ) * I₀) ≤ Z := by
    refine (mul_le_mul_of_nonneg_left hs' (mul_pos (Real.exp_pos _) hv).le).trans ?_
    rw [← integral_const_mul]
    exact setIntegral_mono_on (hgi.const_mul _).integrableOn hi measurableSet_closedBall
      (fun x hx => (hcomp x hx).1)
  have hu : Z ≤ Real.exp η * v * I₀ := by
    have hbnd : (∫ x in D, g x ∂μ) ≤ I₀ := hg ▸
      setIntegral_le_integral (s := D) hgi (ae_of_all _ fun _ => (Real.exp_pos _).le)
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hbnd (mul_pos (Real.exp_pos _) hv).le)
    rw [← integral_const_mul]
    exact setIntegral_mono_on hi (hgi.const_mul _).integrableOn measurableSet_closedBall
      (fun x hx => (hcomp x hx).2)
  have ht : T ≤ gaugeEpsilon V β H P R * (2 * c * I₀ * v) := by
    refine hT.2.trans ?_
    have he : -(β * H ^ 2 / (8 * P ^ 2)) ≤
        (β * R ^ 2 / 2 - β * H ^ 2 / (8 * P ^ 2)) + -(β * w / 2) := by
      linarith [mul_le_mul_of_nonneg_left hw hβ.le]
    refine (Real.exp_le_exp.mpr he).trans ?_
    rw [Real.exp_add]
    refine (le_mul_of_one_le_left (by positivity) hB).trans_eq ?_
    unfold gaugeEpsilon v I₀
    ring
  change (1 - δ) * Real.exp (-η) ≤ N / (2 * c * I₀ * v) ∧
    N / (2 * c * I₀ * v) ≤ Real.exp η + gaugeEpsilon V β H P R
  change N = 2 * c * Z + T at hN
  rw [le_div_iff₀ hpos, div_le_iff₀ hpos, hN]
  constructor
  · linarith [mul_le_mul_of_nonneg_left hl (by positivity : 0 ≤ 2 * c), hT.1]
  · linarith [mul_le_mul_of_nonneg_left hu (by positivity : 0 ≤ 2 * c)]

end Normalizer

/-!
## Lower bound on the normalization constant
-/

section LowerBound

variable {E Y : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]
  [NormedAddCommGroup Y] [NormedSpace ℝ Y] (d : E →ₗ[ℝ] Y)

private theorem gauge_gauss_integral {a : ℝ} (ha : 0 < a) :
    (∫ x : E, Real.exp (-a * ‖x‖ ^ 2)) =
      (Real.sqrt (Real.pi / a)) ^ Module.finrank ℝ E := by
  rw [GaussianFourier.integral_rexp_neg_mul_sq_norm ha, Real.sqrt_eq_rpow,
    ← Real.rpow_mul_natCast (by positivity)]
  congr 1
  ring

private theorem gauge_gauss_integrable {a : ℝ} (ha : 0 < a) :
    Integrable (fun x : E => Real.exp (-a * ‖x‖ ^ 2)) := by
  by_contra hn
  have hh := gauge_gauss_integral (E := E) ha
  rw [integral_undef hn] at hh
  exact (by positivity : 0 < (Real.sqrt (Real.pi / a)) ^ Module.finrank ℝ E).ne hh

private theorem gauge_one_site {β : ℝ} (hβ : 2 ≤ β) :
    1 ≤ β ^ 10 * (2 * Real.pi ^ 2)⁻¹ * (Real.sqrt (Real.pi / (8 * β))) ^ 3 := by
  have h : 0 < β := by linarith
  let u := Real.sqrt (Real.pi / (8 * β))
  have hu : (β * u) ^ 2 = β * Real.pi / 8 := by
    unfold u
    rw [mul_pow, Real.sq_sqrt (by positivity)]
    field_simp
  have hu' : 2 / 3 ≤ β * u := by
    have hu0 : 0 ≤ u := Real.sqrt_nonneg _
    nlinarith [mul_le_mul hβ Real.pi_gt_three.le (by norm_num) h.le, mul_nonneg h.le hu0]
  have hpow := mul_le_mul (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2) hβ 7)
    (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2 / 3) hu' 3) (by norm_num) (by positivity)
  rw [mul_right_comm, ← div_eq_mul_inv, le_div_iff₀ (by positivity)]
  change 1 * (2 * Real.pi ^ 2) ≤ β ^ 10 * u ^ 3
  linarith [pow_le_pow_left₀ Real.pi_pos.le Real.pi_lt_four.le 2]

/-- Lower bound on B for standard Euclidean volume. Coercivity gives integrability. The upper bound of 16 gives the lower bound on the integral. -/
theorem gauge_B_lower {β P : ℝ} {V : ℕ} (hβ : 2 ≤ β) (hP : 0 < P)
    (hV : Module.finrank ℝ E = 3 * V)
    (hd : ∀ x, ‖x‖ ≤ P * ‖d x‖) (hu : ∀ x, ‖d x‖ ^ 2 ≤ 16 * ‖x‖ ^ 2) :
    0 < gaugeI0 volume d β ∧
    1 ≤ β ^ (10 * V) * (2 * ((2 * Real.pi ^ 2)⁻¹) ^ V * gaugeI0 volume d β) := by
  have h : 0 < β := by linarith
  have hdi : Integrable (fun x => Real.exp (-(β * ‖d x‖ ^ 2 / 2))) := by
    have hc := d.continuous_of_finiteDimensional
    refine (gauge_gauss_integrable (E := E) (by positivity : 0 < β / (2 * P ^ 2))).mono'
      (by fun_prop) (Filter.Eventually.of_forall fun x => ?_)
    rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_exp, neg_mul, neg_le_neg_iff,
      div_mul_eq_mul_div, div_le_div_iff₀ (by positivity) (by norm_num)]
    have hh := pow_le_pow_left₀ (norm_nonneg _) (hd x) 2
    rw [mul_pow] at hh
    linarith [mul_le_mul_of_nonneg_left hh h.le]
  let u := Real.sqrt (Real.pi / (8 * β))
  have hlow : u ^ (3 * V) ≤ gaugeI0 volume d β := by
    unfold u gaugeI0
    rw [← hV, ← gauge_gauss_integral (by positivity)]
    refine integral_mono (gauge_gauss_integrable (by positivity)) hdi fun x => ?_
    rw [Real.exp_le_exp]
    linarith [mul_le_mul_of_nonneg_left (hu x) h.le]
  have hu0 : 0 < u := by unfold u; positivity
  have hi := lt_of_lt_of_le (by positivity) hlow
  refine ⟨hi, ?_⟩
  have hs := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 1) (gauge_one_site hβ) V
  rw [one_pow, mul_pow, mul_pow, ← pow_mul, ← pow_mul] at hs
  refine hs.trans ?_
  rw [mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  rw [mul_assoc]
  exact (mul_le_mul_of_nonneg_left hlow (by positivity : 0 ≤ ((2 * Real.pi ^ 2)⁻¹) ^ V)).trans
    (by linarith [mul_nonneg (by positivity : 0 ≤ ((2 * Real.pi ^ 2)⁻¹) ^ V) hi.le])

/-- We integrate the exterior weight against a probability measure. -/
theorem gauge_exterior_tail {β : ℝ} {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {S : Set Ω} (hS : MeasurableSet S)
    {A : Ω → ℝ} (hi : Integrable (fun u => Real.exp (-(β * A u / 2))) μ)
    {P H : ℝ} (hβ : 0 ≤ β) (hP : 0 < P) (hfar : ∀ u ∈ S, H ^ 2 / (4 * P ^ 2) ≤ A u) :
    0 ≤ (∫ u in S, Real.exp (-(β * A u / 2)) ∂μ) ∧
    (∫ u in S, Real.exp (-(β * A u / 2)) ∂μ) ≤ Real.exp (-(β * H ^ 2 / (8 * P ^ 2))) := by
  let c := Real.exp (-(β * H ^ 2 / (8 * P ^ 2)))
  have hp : 0 ≤ c := (Real.exp_pos _).le
  refine ⟨integral_nonneg (fun _ => (Real.exp_pos _).le), ?_⟩
  have hc : Integrable (fun _ : Ω => c) μ := integrable_const _
  calc
    _ ≤ ∫ _ in S, c ∂μ := by
      refine setIntegral_mono_on hi.integrableOn hc.integrableOn hS fun u hu => ?_
      apply Real.exp_le_exp.mpr
      have hh := (div_le_iff₀ (by positivity)).mp (hfar u hu)
      rw [neg_le_neg_iff, div_le_iff₀ (by positivity)]
      linarith [mul_le_mul_of_nonneg_left hh hβ]
    _ ≤ ∫ _ : Ω, c ∂μ := setIntegral_le_integral hc (ae_of_all _ fun _ => hp)
    _ = _ := by simp [c]

/-- Lemma 5 with a field A on the space of gauge transformations and its chart W. The identity `hsq` comes from completing the square in `gauge_complete_square`. The measure identity `hsplit` follows from `haar_chart_split` and `chartSpace_integral`. The three pointwise bounds remain explicit. -/
theorem gauge_normalizer {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)
    [IsProbabilityMeasure μ] {S : Set Ω} (hS : MeasurableSet S)
    (A : Ω → ℝ) (hA : Measurable A) (ha0 : ∀ u, 0 ≤ A u)
    (W : E → Ω) (hW : Measurable W) (J : E → ℝ) (hmJ : Measurable J)
    {β P H R : ℝ} {V : ℕ} (hβ : 2 ≤ β) (hP : 0 < P) (hR : P * R ≤ H / 2)
    (hV : Module.finrank ℝ E = 3 * V)
    (hd : ∀ x, ‖x‖ ≤ P * ‖d x‖) (hu : ∀ x, ‖d x‖ ^ 2 ≤ 16 * ‖x‖ ^ 2)
    {a : Y} (ha : ‖a‖ ≤ R) {b : E} {w : ℝ} (hw : 0 ≤ w)
    (hsq : ∀ x, ‖a - d x‖ ^ 2 = w + ‖d (x - b)‖ ^ 2)
    (hJ : ∀ x ∈ Metric.closedBall (0 : E) H, 1 ≤ J x ∧ J x ≤ Real.exp (H ^ 2))
    (hlocal : ∀ x ∈ Metric.closedBall (0 : E) H,
      |A (W x) - ‖a - d x‖ ^ 2| ≤ 1000 * H ^ 3)
    (hfar : ∀ u ∈ S, H ^ 2 / (4 * P ^ 2) ≤ A u)
    (hsplit : (∫ u, Real.exp (-(β * A u / 2)) ∂μ) =
      2 * ((2 * Real.pi ^ 2)⁻¹) ^ V *
        (∫ x in Metric.closedBall (0 : E) H, J x * Real.exp (-(β * A (W x) / 2))) +
      ∫ u in S, Real.exp (-(β * A u / 2)) ∂μ) :
    let N := ∫ u, Real.exp (-(β * A u / 2)) ∂μ
    let B := 2 * ((2 * Real.pi ^ 2)⁻¹) ^ V * gaugeI0 volume d β
    (1 - gaugeDelta (3 * V) β H P) * Real.exp (-(gaugeEta β H)) ≤
      N / (B * Real.exp (-(β * w / 2))) ∧
    N / (B * Real.exp (-(β * w / 2))) ≤
      Real.exp (gaugeEta β H) + gaugeEpsilon V β H P R := by
  have hp : 0 < β := by linarith
  obtain ⟨hi, hB⟩ := gauge_B_lower d hβ hP hV hd hu
  have he := hsq 0
  rw [map_zero, sub_zero, zero_sub, map_neg, norm_neg] at he
  have hrs := pow_le_pow_left₀ (norm_nonneg _) ha 2
  have hdb : ‖d b‖ ≤ R := by nlinarith [norm_nonneg a]
  have hb := (hd b).trans ((mul_le_mul_of_nonneg_left hdb hP.le).trans hR)
  have hc (u : Ω) : Real.exp (-(β * A u / 2)) ≤ 1 :=
    Real.exp_le_one_iff.mpr (neg_nonpos.mpr (div_nonneg (mul_nonneg hp.le (ha0 u)) (by norm_num)))
  have hiF : Integrable (fun u => Real.exp (-(β * A u / 2))) μ := by
    refine (integrable_const (1 : ℝ)).mono' (by fun_prop) (Filter.Eventually.of_forall fun u => ?_)
    rw [Real.norm_of_nonneg (Real.exp_pos _).le]
    exact hc u
  have hiW : IntegrableOn (fun x => J x * Real.exp (-(β * A (W x) / 2)))
      (Metric.closedBall (0 : E) H) volume := by
    have hcst : IntegrableOn (fun _ : E => Real.exp (H ^ 2))
        (Metric.closedBall (0 : E) H) volume := integrableOn_const measure_closedBall_lt_top.ne
    refine Integrable.mono' hcst (by fun_prop) ?_
    filter_upwards [ae_restrict_mem measurableSet_closedBall] with x hx
    have hj0 := zero_le_one.trans (hJ x hx).1
    rw [Real.norm_of_nonneg (mul_nonneg hj0 (Real.exp_pos _).le)]
    exact (mul_le_of_le_one_right hj0 (hc (W x))).trans (hJ x hx).2
  dsimp only
  rw [← hV]
  exact gauge_normalizer_bounds volume d hp hP hd hb
    (by linarith [sq_nonneg ‖d b‖] : w ≤ R ^ 2)
    (by positivity) hi hB hJ (by simpa only [hsq] using hlocal) hiW hsplit
    (gauge_exterior_tail hS hiF hp.le hP hfar)

end LowerBound

/-!
## Poincaré inequality by translations without Fourier coefficients
-/

section Poincare

variable {X : Type*} [AddCommGroup X] [Fintype X]

private theorem gauge_sum_shift (f : X → ℝ) (a : X) :
    (∑ x, f (x + a)) = ∑ x, f x := Fintype.sum_equiv (Equiv.addRight a) _ _ (fun _ => rfl)

private theorem gauge_sum_left (f : X → ℝ) (a : X) :
    (∑ x, f (a + x)) = ∑ x, f x := Fintype.sum_equiv (Equiv.addLeft a) _ _ (fun _ => rfl)

def shiftEnergy (f : X → ℝ) (a : X) := ∑ x, (f (x + a) - f x) ^ 2

private theorem shiftEnergy_add (f : X → ℝ) (a b : X) :
    shiftEnergy f (a + b) ≤ 2 * (shiftEnergy f a + shiftEnergy f b) := by
  have he (x : X) : (f (x + (a + b)) - f x) ^ 2 ≤
      2 * ((f (x + a) - f x) ^ 2 + (f (x + a + b) - f (x + a)) ^ 2) := by
    rw [← add_assoc]
    nlinarith [sq_nonneg (f (x + a + b) - 2 * f (x + a) + f x)]
  have hs := Finset.sum_le_sum (s := Finset.univ) fun x _ => he x
  rw [← Finset.mul_sum, Finset.sum_add_distrib,
    gauge_sum_shift (fun x => (f (x + b) - f x) ^ 2) a] at hs
  exact hs

private theorem shiftEnergy_neg (f : X → ℝ) (a : X) : shiftEnergy f (-a) = shiftEnergy f a := by
  unfold shiftEnergy
  rw [← gauge_sum_shift (fun x => (f (x + -a) - f x) ^ 2) a]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [add_neg_cancel_right, sub_sq_comm]

private theorem shiftEnergy_axis (f : X → ℝ) (a : X) (n : ℕ) :
    shiftEnergy f (n • a) ≤ (n : ℝ) ^ 2 * shiftEnergy f a := by
  have he (x : X) : (f (x + n • a) - f x) ^ 2 ≤
      n * ∑ k ∈ Finset.range n, (f (x + k • a + a) - f (x + k • a)) ^ 2 := by
    have h := Finset.sum_mul_sq_le_sq_mul_sq (Finset.range n) (fun _ => (1 : ℝ))
      (fun k => f (x + (k + 1) • a) - f (x + k • a))
    simp only [one_mul, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one] at h
    rw [Finset.sum_range_sub (fun k => f (x + k • a)), Finset.card_range,
      zero_smul, add_zero] at h
    simpa only [succ_nsmul, ← add_assoc] using h
  have hs := Finset.sum_le_sum (s := Finset.univ) fun x _ => he x
  rw [← Finset.mul_sum, Finset.sum_comm] at hs
  have hm (k : ℕ) : (∑ x, (f (x + k • a + a) - f (x + k • a)) ^ 2) = shiftEnergy f a :=
    gauge_sum_shift (fun x => (f (x + a) - f x) ^ 2) (k • a)
  simp_rw [hm] at hs
  rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul, ← mul_assoc, ← sq] at hs
  exact hs

/-- Any translation of the box splits into four segments. Each can have either sign and has length at most half the largest period. -/
def FourShortPaths (e : Fin 4 → X) (P : ℝ) : Prop :=
  ∀ a : X, ∃ d : Fin 4 → X, a = (d 0 + d 1) + (d 2 + d 3) ∧
    ∀ i, ∃ n : ℕ, (n : ℝ) ≤ P / 2 ∧ (d i = n • e i ∨ d i = -(n • e i))

private theorem short_cyclic {n : ℕ} [NeZero n] {P : ℝ} (hn : (n : ℝ) ≤ P) (x : ZMod n) :
    ∃ k : ℕ, (k : ℝ) ≤ P / 2 ∧ (x = (k : ZMod n) ∨ x = -(k : ZMod n)) := by
  by_cases hx : (x.val : ℝ) ≤ P / 2
  · exact ⟨x.val, hx, Or.inl (ZMod.natCast_zmod_val x).symm⟩
  have hxn := (ZMod.val_lt x).le
  refine ⟨n - x.val, ?_, Or.inr ?_⟩
  · rw [Nat.cast_sub hxn]; linarith
  · rw [Nat.cast_sub hxn, ZMod.natCast_self, ZMod.natCast_zmod_val, zero_sub, neg_neg]

/-- The coordinates follow the order in `IsolatedVacuum.Site`. -/
abbrev GaugeSite (b m n : ℕ) := ZMod b × ZMod b × ZMod m × ZMod n

def gaugeStep (b m n : ℕ) : Fin 4 → GaugeSite b m n :=
  ![(1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)]

theorem gauge_paths {b m n : ℕ} [NeZero b] [NeZero m] [NeZero n] {P : ℝ}
    (hb : (b : ℝ) ≤ P) (hm : (m : ℝ) ≤ P) (hn : (n : ℝ) ≤ P) :
    FourShortPaths (gaugeStep b m n) P := by
  rintro ⟨x, y, z, t⟩
  refine ⟨![(x, 0, 0, 0), (0, y, 0, 0), (0, 0, z, 0), (0, 0, 0, t)], ?_, ?_⟩
  · simp
  intro i
  fin_cases i
  · simpa [gaugeStep, nsmul_eq_mul] using short_cyclic hb x
  · simpa [gaugeStep, nsmul_eq_mul] using short_cyclic hb y
  · simpa [gaugeStep, nsmul_eq_mul] using short_cyclic hm z
  · simpa [gaugeStep, nsmul_eq_mul] using short_cyclic hn t

theorem gauge_shift_four (f : X → ℝ) {e : Fin 4 → X} {P : ℝ}
    (hpath : FourShortPaths e P) (a : X) :
    shiftEnergy f a ≤ P ^ 2 * ∑ i, shiftEnergy f (e i) := by
  obtain ⟨d, rfl, hd⟩ := hpath a
  have hb (i : Fin 4) : shiftEnergy f (d i) ≤ (P / 2) ^ 2 * shiftEnergy f (e i) := by
    obtain ⟨n, hn, hor⟩ := hd i
    have hpos : 0 ≤ shiftEnergy f (e i) := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hl := (shiftEnergy_axis f (e i) n).trans
      (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (Nat.cast_nonneg n) hn 2) hpos)
    rcases hor with hh | hh
    · rwa [hh]
    · rwa [hh, shiftEnergy_neg]
  rw [Fin.sum_univ_four]
  linarith [hb 0, hb 1, hb 2, hb 3, shiftEnergy_add f (d 0) (d 1),
    shiftEnergy_add f (d 2) (d 3), shiftEnergy_add f (d 0 + d 1) (d 2 + d 3)]

private theorem gauge_pair_var (f : X → ℝ) :
    (∑ a, shiftEnergy f a) =
      2 * Fintype.card X * (∑ x, (f x) ^ 2) - 2 * (∑ x, f x) ^ 2 := by
  have he (x : X) : (∑ a, (f (x + a) - f x) ^ 2) =
      (∑ a, f a ^ 2) - 2 * f x * (∑ a, f a) + Fintype.card X * f x ^ 2 := by
    have hh (a : X) : (f (x + a) - f x) ^ 2 =
        f (x + a) ^ 2 - 2 * f x * f (x + a) + f x ^ 2 := by ring
    simp_rw [hh]
    rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
      gauge_sum_left (fun a => f a ^ 2), gauge_sum_left f,
      Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  unfold shiftEnergy
  rw [Finset.sum_comm]
  simp_rw [he]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul, ← Finset.sum_mul, ← Finset.mul_sum, ← Finset.mul_sum]
  ring

/-- The real part is periodic. It suffices to bound the cost of an arbitrary translation once and then average. -/
theorem gauge_poincare_reduce (g : X → ℍ[ℝ]) (hg : ∀ i, ‖g i‖ = 1)
    {P Er Ev : ℝ} (hr : ∀ a, shiftEnergy (fun i => (g i).re) a ≤ P ^ 2 * Er)
    (hv : 2 * (∑ i, ‖(g i).im‖ ^ 2) ≤ P ^ 2 * Ev) :
    min (∑ i, ‖g i - 1‖ ^ 2) (∑ i, ‖g i + 1‖ ^ 2) ≤ P ^ 2 * (Er + Ev) := by
  let n : ℝ := Fintype.card X
  let f := fun i => (g i).re
  let S := ∑ i, f i
  have hn : 0 < n := Nat.cast_pos.mpr Fintype.card_pos
  have hu (i : X) : (f i) ^ 2 + ‖(g i).im‖ ^ 2 = 1 := by
    rw [show f i = (g i).re from rfl, ← norm_sq_quat_parts, hg, one_pow]
  have hsq : (∑ i, f i ^ 2) + (∑ i, ‖(g i).im‖ ^ 2) = n := by
    rw [← Finset.sum_add_distrib]
    simp [hu, n]
  have hpair := Finset.sum_le_sum (s := Finset.univ) (fun a _ => hr a)
  change (∑ a, shiftEnergy f a) ≤ _ at hpair
  rw [gauge_pair_var, Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at hpair
  have he : 2 * n ^ 2 - 2 * S ^ 2 ≤ n * (P ^ 2 * (Er + Ev)) := by
    unfold n S
    linarith [congrArg (fun t : ℝ => 2 * n * t) hsq, mul_le_mul_of_nonneg_left hv hn.le]
  have hb (i : X) : -1 ≤ f i ∧ f i ≤ 1 := by
    constructor <;> nlinarith [hu i, sq_nonneg ‖(g i).im‖]
  have hplus (i : X) : ‖g i - 1‖ ^ 2 = 2 - 2 * f i := by
    have him : (g i - 1).im = (g i).im := by ext <;> simp
    rw [norm_sq_quat_parts, him]
    have h := hu i
    unfold f at h ⊢
    simp; nlinarith
  have hminus (i : X) : ‖g i + 1‖ ^ 2 = 2 + 2 * f i := by
    have him : (g i + 1).im = (g i).im := by ext <;> simp
    rw [norm_sq_quat_parts, him]
    have h := hu i
    unfold f at h ⊢
    simp; nlinarith
  rcases le_total 0 S with hs | hs
  · refine (min_le_left _ _).trans ?_
    have hS : S ≤ n := by
      simpa [n, S] using (Finset.sum_le_sum (s := Finset.univ) (fun i _ => (hb i).2))
    simp_rw [hplus]
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]
    change n * 2 - 2 * S ≤ _
    exact le_of_mul_le_mul_left (by nlinarith [mul_nonneg hs (sub_nonneg.mpr hS)]) hn
  · refine (min_le_right _ _).trans ?_
    have hS : -n ≤ S := by
      simpa [n, S] using (Finset.sum_le_sum (s := Finset.univ) (fun i _ => (hb i).1))
    simp_rw [hminus]
    rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]
    change n * 2 + 2 * S ≤ _
    have hprod := mul_nonneg (neg_nonneg.mpr hs) (show 0 ≤ n + S by linarith)
    exact le_of_mul_le_mul_left (by nlinarith) hn

/-- Quadratic form of the derivative of a site field in direction `i`. The potential `K` transports the field from the next site back to the starting site. -/
def gaugeEnergyDir (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ]) (g : X → ℍ[ℝ]) (i : Fin 4) :=
  ∑ x, ‖K x i * g (x + e i) * star (K x i) - g x‖ ^ 2

/-- The upper bound of 16 holds even when the background is not flat. -/
theorem gauge_energy_upper (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (hK : ∀ x i, ‖K x i‖ = 1) (g : X → ℍ[ℝ]) :
    ∑ i, gaugeEnergyDir e K g i ≤ 16 * ∑ x, ‖g x‖ ^ 2 := by
  have hb (i : Fin 4) : gaugeEnergyDir e K g i ≤ 4 * ∑ x, ‖g x‖ ^ 2 := by
    have hu (x : X) : ‖K x i * g (x + e i) * star (K x i) - g x‖ ^ 2 ≤
        2 * (‖g (x + e i)‖ ^ 2 + ‖g x‖ ^ 2) := by
      refine (pow_le_pow_left₀ (norm_nonneg _) (norm_sub_le _ _) 2).trans ?_
      rw [norm_mul, norm_mul, Quaternion.norm_star, hK, one_mul, mul_one]
      nlinarith [sq_nonneg (‖g (x + e i)‖ - ‖g x‖)]
    have hs := Finset.sum_le_sum (s := Finset.univ) fun x _ => hu x
    rw [← Finset.mul_sum, Finset.sum_add_distrib, gauge_sum_shift (fun x => ‖g x‖ ^ 2)] at hs
    exact hs.trans_eq (by ring)
  rw [Fin.sum_univ_four]
  linarith [hb 0, hb 1, hb 2, hb 3]

-- The same decomposition as in `Vide/Quat.lean`, using only Mathlib.
private theorem gauge_conj_parts (u v : ℍ[ℝ]) (hu : ‖u‖ = 1) :
    (u * v * star u).re = v.re ∧ (u * v * star u).im = u * v.im * star u := by
  have hr (a b : ℍ[ℝ]) : (a * b).re = (b * a).re := by simp only [Quaternion.re_mul]; ring
  have h1 : star u * u = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, hu]; norm_num
  have h2 : u * star u = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, hu]; norm_num
  have h : (u * v * star u).re = v.re := by
    rw [mul_assoc, hr, mul_assoc, h1, mul_one]
  refine ⟨h, ?_⟩
  apply add_left_cancel (a := (v.re : ℍ[ℝ]))
  calc
    _ = u * v * star u := by rw [← h, Quaternion.re_add_im]
    _ = u * ((v.re : ℍ[ℝ]) + v.im) * star u := by rw [Quaternion.re_add_im]
    _ = _ := by rw [mul_add, add_mul, ← Quaternion.coe_commutes, mul_assoc, h2, mul_one]

theorem gauge_energy_parts (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (hK : ∀ x i, ‖K x i‖ = 1) (g : X → ℍ[ℝ]) (i : Fin 4) :
    gaugeEnergyDir e K g i = shiftEnergy (fun x => (g x).re) (e i) +
      gaugeEnergyDir e K (fun x => (g x).im) i := by
  unfold gaugeEnergyDir shiftEnergy
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun x _ => ?_
  have hi (a b : ℍ[ℝ]) : (a - b).im = a.im - b.im := by ext <;> simp
  obtain ⟨hr, hv⟩ := gauge_conj_parts _ (g (x + e i)) (hK x i)
  rw [norm_sq_quat_parts, Quaternion.re_sub, hi, hr, hv]

/-- Lemma 3 for an ordinary gauge transformation. On the torus, use `gauge_paths` for `hpath` and the second conclusion of `Vide.Data.poincare_flat` applied to `v = Im(g)` for `hv`. Only the short directions enter `hv`. -/
theorem gauge_poincare {e : Fin 4 → X} {P : ℝ} {N : ℕ} (hN : (N : ℝ) ≤ P)
    (hpath : FourShortPaths e P) (K : X → Fin 4 → ℍ[ℝ]) (hK : ∀ x i, ‖K x i‖ = 1)
    (g : X → ℍ[ℝ]) (hg : ∀ x, ‖g x‖ = 1)
    (hv : (∑ x, ‖(g x).im‖ ^ 2) ≤ (N : ℝ) ^ 2 / 4 *
      (gaugeEnergyDir e K (fun x => (g x).im) 0 + gaugeEnergyDir e K (fun x => (g x).im) 1)) :
    min (∑ i, ‖g i - 1‖ ^ 2) (∑ i, ‖g i + 1‖ ^ 2) ≤ P ^ 2 * ∑ i, gaugeEnergyDir e K g i := by
  let v := gaugeEnergyDir e K (fun x => (g x).im)
  have hp (i : Fin 4) : 0 ≤ v i := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hn := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (Nat.cast_nonneg N) hN 2)
    (add_nonneg (hp 0) (hp 1))
  have hm : 2 * (∑ i, ‖(g i).im‖ ^ 2) ≤ P ^ 2 * ∑ i, v i := by
    rw [Fin.sum_univ_four]
    change (∑ x, ‖(g x).im‖ ^ 2) ≤ (N : ℝ) ^ 2 / 4 * (v 0 + v 1) at hv
    linarith [mul_nonneg (sq_nonneg P) (hp 2), mul_nonneg (sq_nonneg P) (hp 3),
      mul_nonneg (sq_nonneg P) (add_nonneg (hp 0) (hp 1))]
  simp_rw [gauge_energy_parts e K hK g]
  rw [Finset.sum_add_distrib]
  exact gauge_poincare_reduce g hg (gauge_shift_four _ hpath) hm

/-- For an antiperiodic color component, `b` transport steps send `v` to `−v`. Telescoping gives the factor `b/2`. -/
theorem gauge_antiperiodic {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (T : F →ₗᵢ[ℝ] F) (v : F) {b : ℕ} (ht : T^[b] v = -v) :
    2 * ‖v‖ ≤ b * ‖T v - v‖ := by
  have h (n : ℕ) : ‖T^[n] v - v‖ ≤ n * ‖T v - v‖ := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Function.iterate_succ_apply', Nat.cast_succ, add_mul, one_mul]
      have he : T (T^[n] v) - v = T (T^[n] v - v) + (T v - v) := by rw [map_sub]; abel
      rw [he]
      exact (norm_add_le _ _).trans (add_le_add (by rw [T.norm_map]; exact ih) le_rfl)
  have he : -v - v = -((2 : ℝ) • v) := by rw [two_smul]; abel
  have hh := h b
  rw [ht, he, norm_neg, norm_smul, Real.norm_of_nonneg (by norm_num)] at hh
  exact hh

/-!
## Action on the links of a torus
-/

def gaugeTransport (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ]) (g : X → ℍ[ℝ])
    (l : Fin 4 × X) : ℍ[ℝ] :=
  K l.2 l.1 * g (l.2 + e l.1) * star (K l.2 l.1)

/-- The coordinates are relative to the background `K`. On the link `l = (i,x)`, the field before the gauge transformation is `q l * K x i`. -/
def gaugeAction (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ]) (q : Fin 4 × X → ℍ[ℝ])
    (g : X → ℍ[ℝ]) : ℝ :=
  ∑ l, ‖g l.2 * q l * star (gaugeTransport e K g l) - 1‖ ^ 2

theorem gaugeAction_even (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (q : Fin 4 × X → ℍ[ℝ]) (g : X → ℍ[ℝ]) :
    gaugeAction e K q (fun x => -g x) = gaugeAction e K q g := by
  simp [gaugeAction, gaugeTransport]

theorem gaugeAction_continuous (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (q : Fin 4 × X → ℍ[ℝ]) : Continuous (gaugeAction e K q) := by
  unfold gaugeAction gaugeTransport
  fun_prop

omit [Fintype X] in
private theorem gaugeTransport_norm (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (hK : ∀ x i, ‖K x i‖ = 1) (g : X → ℍ[ℝ]) (l : Fin 4 × X) :
    ‖gaugeTransport e K g l‖ = ‖g (l.2 + e l.1)‖ := by
  rw [gaugeTransport, norm_mul, norm_mul, Quaternion.norm_star, hK, one_mul, mul_one]

/-- Each site appears eight times across the four directions. The approximation is the sum of squares of `a − dφ`, where `a = Im q`, `φ = Im g` and `dφ = Ad(K) φ(x + eᵢ) − φ(x)`. -/
theorem gaugeAction_cubic (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (hK : ∀ x i, ‖K x i‖ = 1) (q : Fin 4 × X → ℍ[ℝ]) (g : X → ℍ[ℝ])
    (hq : ∀ l, ‖q l‖ = 1) (hg : ∀ x, ‖g x‖ = 1)
    (hq0 : ∀ l, 0 ≤ (q l).re) (hg0 : ∀ x, 0 ≤ (g x).re)
    {H : ℝ} (hH : 0 ≤ H) (hQ : (∑ l, ‖(q l).im‖ ^ 2) ≤ H ^ 2)
    (hG : (∑ x, ‖(g x).im‖ ^ 2) ≤ H ^ 2) :
    |gaugeAction e K q g -
      ∑ l, ‖(q l).im - (gaugeTransport e K (fun x => (g x).im) l - (g l.2).im)‖ ^ 2| ≤
        1000 * H ^ 3 := by
  let r := fun l => star (gaugeTransport e K g l)
  have hr (l : Fin 4 × X) : ‖r l‖ = 1 := by
    unfold r
    rw [Quaternion.norm_star, gaugeTransport_norm e K hK, hg]
  have hr0 (l : Fin 4 × X) : 0 ≤ (r l).re := by
    change 0 ≤ (star (K l.2 l.1 * g (l.2 + e l.1) * star (K l.2 l.1))).re
    rw [Quaternion.re_star, (gauge_conj_parts _ _ (hK l.2 l.1)).1]
    exact hg0 _
  have him (l : Fin 4 × X) : (r l).im = -gaugeTransport e K (fun x => (g x).im) l := by
    have hs (u : ℍ[ℝ]) : (star u).im = -u.im := by ext <;> simp
    unfold r gaugeTransport
    rw [hs, (gauge_conj_parts _ _ (hK l.2 l.1)).2]
  have hin : (∑ l : Fin 4 × X, ‖(g l.2).im‖ ^ 2) = 4 * ∑ x, ‖(g x).im‖ ^ 2 := by
    rw [Fintype.sum_prod_type]; simp
  have hout : (∑ l : Fin 4 × X, ‖(r l).im‖ ^ 2) = 4 * ∑ x, ‖(g x).im‖ ^ 2 := by
    simp_rw [him, norm_neg, gaugeTransport_norm e K hK]
    rw [Fintype.sum_prod_type]
    simp_rw [gauge_sum_shift (fun x => ‖(g x).im‖ ^ 2)]
    simp
  have hs : ∑ l : Fin 4 × X,
      (‖(g l.2).im‖ ^ 2 + ‖(q l).im‖ ^ 2 + ‖(r l).im‖ ^ 2) ≤ 9 * H ^ 2 := by
    rw [Finset.sum_add_distrib, Finset.sum_add_distrib, hin, hout]
    linarith
  have hh (l : Fin 4 × X) : (g l.2).im + (q l).im + (r l).im =
      (q l).im - (gaugeTransport e K (fun x => (g x).im) l - (g l.2).im) := by rw [him]; abel
  have he := gauge_cubic (fun l : Fin 4 × X => g l.2) q r hH
    (fun l => hg l.2) hq hr (fun l => hg0 l.2) hq0 hr0 hs
  simp_rw [hh] at he
  exact he

theorem gaugeAction_exterior (e : Fin 4 → X) (K : X → Fin 4 → ℍ[ℝ])
    (hK : ∀ x i, ‖K x i‖ = 1) (q : Fin 4 × X → ℍ[ℝ]) (g : X → ℍ[ℝ])
    (hq : ∀ l, ‖q l‖ = 1) (hg : ∀ x, ‖g x‖ = 1)
    (hq0 : ∀ l, 0 ≤ (q l).re) {P R H : ℝ} (hP : 0 < P) (hR1 : R ^ 2 ≤ 1)
    (hR : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2) (hQ : (∑ l, ‖(q l).im‖ ^ 2) ≤ R ^ 2)
    (hfar : H ^ 2 ≤ min (∑ i, ‖g i - 1‖ ^ 2) (∑ i, ‖g i + 1‖ ^ 2))
    (hpoi : min (∑ i, ‖g i - 1‖ ^ 2) (∑ i, ‖g i + 1‖ ^ 2) ≤
      P ^ 2 * ∑ i, gaugeEnergyDir e K g i) :
    H ^ 2 / (4 * P ^ 2) ≤ gaugeAction e K q g := by
  have ht (l : Fin 4 × X) : ‖gaugeTransport e K g l‖ = 1 := by
    rw [gaugeTransport_norm e K hK, hg]
  have he (l : Fin 4 × X) :
      ‖g l.2 * star (gaugeTransport e K g l) - 1‖ = ‖gaugeTransport e K g l - g l.2‖ := by
    let u := gaugeTransport e K g l
    have hu : star u * u = 1 := by
      rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, show ‖u‖ = 1 from ht l]
      norm_num
    have hh := norm_mul (g l.2 * star u - 1) u
    rw [sub_mul, mul_assoc, hu, mul_one, one_mul, show ‖u‖ = 1 from ht l, mul_one, norm_sub_rev] at hh
    exact hh.symm
  have hq' := (gauge_chord_quartic q hq hq0).2
  have hp := pow_le_pow_left₀ (by positivity : 0 ≤ ∑ l, ‖(q l).im‖ ^ 2) hQ 2
  have hc : ∑ l, ‖q l - 1‖ ^ 2 ≤ 2 * R ^ 2 := by nlinarith [sq_nonneg R]
  refine gauge_exterior_cost (fun l : Fin 4 × X => g l.2) q (fun l => star (gaugeTransport e K g l))
    hP (fun l => hg l.2) (by intro l; rw [Quaternion.norm_star, ht]) ?_ hc hR
  simp_rw [he]
  rw [Fintype.sum_prod_type]
  exact hfar.trans hpoi

end Poincare

#print axioms gaugeAction_even
#print axioms gaugeAction_cubic
#print axioms gaugeAction_exterior
#print axioms gauge_normalizer
#print axioms gauge_B_lower
#print axioms gauge_energy_upper
#print axioms gauge_poincare
#print axioms gauge_paths
#print axioms gauge_shift_four
#print axioms gauge_poincare_reduce
#print axioms gauge_antiperiodic
#print axioms gauge_chord_quartic
#print axioms gauge_cubic
#print axioms gauge_exterior_cost
#print axioms gauge_gaussian_tail
#print axioms gauge_normalizer_bounds

end YM.Copies.L7
