import ZF_Haar
import ZF3_Base
import ZF_MK

/-! K3: one vertex integrated, the other variables fixed. -/

open MeasureTheory
namespace YM.MK

/-- `f` evaluated at `V * M`: the curvature is that of `f` in a conjugated direction. -/
lemma Hs_mul_right {f : Q → ℝ} {J : ℝ} (hJ : Stiff f J) {M V X : Q} (hM : ‖M‖ = 1)
    (hV : ‖V‖ = 1) (hX : UnitIm X) :
    -deriv (deriv (fun t => Real.log (f (V * rot X t * M)))) 0 ≤ J := by
  set Y : Q := star M * X * M with hY
  have hMs : M * star M = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, hM, one_mul,
      Quaternion.coe_one]
  have hsM : star M * M = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, hM, one_mul,
      Quaternion.coe_one]
  have hYre : Y.re = 0 := by
    have h1 : star Y = -Y := by
      have hXs : star X = -X := by
        apply QuaternionAlgebra.ext <;> simp [hX.re]
      rw [hY, star_mul, star_mul, star_star, hXs]
      simp [mul_assoc]
    have := congrArg QuaternionAlgebra.re h1
    simp at this
    linarith
  have hYu : UnitIm Y := ⟨hYre, by rw [hY, norm_mul, norm_mul, norm_star, hM, hX.norm]; ring⟩
  have e : ∀ t, V * rot X t * M = (V * M) * rot Y t := by
    intro t
    have h2 : M * rot Y t = rot X t * M := by
      unfold rot
      rw [mul_add, add_mul, mul_smul_comm, smul_mul_assoc, hY, ← mul_assoc M, ← mul_assoc M,
        hMs, one_mul, Quaternion.coe_commutes]
    rw [mul_assoc, mul_assoc, h2]
  have h := hJ (V * M) Y (by rw [norm_mul, hV, hM, one_mul]) hYu
  unfold Hs at h
  simpa only [e] using h

/-- Stiffness of a product of translates. -/
lemma stiff_prod {ε : Type*} (s : Finset ε) {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ : Stiff f J)
    (M : ε → Q) (hM : ∀ e ∈ s, ‖M e‖ = 1) :
    Stiff (fun V => ∏ e ∈ s, f (V * M e)) (s.card * J) := by
  intro V X hV hX
  have hn : ∀ e ∈ s, ∀ t, ‖V * rot X t * M e‖ = 1 := by
    intro e he t
    rw [norm_mul, norm_mul, hV, norm_rot hX, hM e he]; ring
  have hs : ∀ e ∈ s, ContDiff ℝ (1 + 1) (fun t => Real.log (f (V * rot X t * M e))) := by
    intro e he
    have hc : ContDiff ℝ 2 (fun t => V * rot X t * M e) :=
      (contDiff_const.mul (contDiff_rot X)).mul contDiff_const
    rw [one_add_one_eq_two]
    exact (hf.smooth.comp hc).log (fun t => (hf.pos _ (hn e he t)).ne')
  have e1 : (fun t => Real.log (∏ e ∈ s, f (V * rot X t * M e)))
      = fun t => ∑ e ∈ s, Real.log (f (V * rot X t * M e)) := by
    funext t
    exact Real.log_prod (fun e he => (hf.pos _ (hn e he t)).ne')
  have e2 : deriv (fun t => ∑ e ∈ s, Real.log (f (V * rot X t * M e)))
      = fun t => ∑ e ∈ s, deriv (fun t => Real.log (f (V * rot X t * M e))) t := by
    funext t
    exact deriv_fun_sum (fun e he => ((hs e he).differentiable (by norm_num)) t)
  have e3 : deriv (fun t => ∑ e ∈ s, deriv (fun t => Real.log (f (V * rot X t * M e))) t) 0
      = ∑ e ∈ s, deriv (deriv (fun t => Real.log (f (V * rot X t * M e)))) 0 :=
    deriv_fun_sum (fun e he =>
      ((contDiff_succ_iff_deriv.1 (hs e he)).2.2.differentiable one_ne_zero) 0)
  unfold Hs
  rw [e1, e2, e3, ← Finset.sum_neg_distrib]
  have : ((s.card : ℝ) * J) = ∑ _e ∈ s, J := by rw [Finset.sum_const, nsmul_eq_mul]
  rw [this]
  exact Finset.sum_le_sum (fun e he => Hs_mul_right hJ (hM e he) hV hX)

/-- `F_lower` for an unnormalized density, with the constant `2/(8+K)`. -/
theorem F_lower_unnorm {w : Q → ℝ} (hw : ContDiff ℝ 2 w) (hpos : ∀ q : Q, ‖q‖ = 1 → 0 < w q)
    {K : ℝ} (hK : 0 ≤ K) (hst : Stiff w K) {X : Q} (hX : UnitIm X) :
    2 / (8 + K) * ∫ V : G, w V ∂haarG ≤ ∫ V : G, Ft X V * w V ∂haarG := by
  have cw : Continuous (fun V : G => w V) := hw.continuous.comp continuous_subtype_val
  set m := ∫ V : G, w V ∂haarG with hm
  have m0 : 0 < m := by
    have c : ∀ V : G, 0 < w V := fun V => hpos _ (norm_coe V)
    apply (integral_pos_iff_support_of_nonneg (fun v => (c v).le) (integrable_of_cont haarG cw)).2
    rw [show Function.support (fun V : G => w V) = Set.univ from
      Set.eq_univ_of_forall (fun v => (c v).ne'), measure_univ]
    exact zero_lt_one
  set v : Q → ℝ := fun q => w q / m with hv
  have vd : ContDiff ℝ 2 v := hw.div_const _
  have vp : ∀ q : Q, ‖q‖ = 1 → 0 < v q := fun q hq => div_pos (hpos q hq) m0
  have vm : ∫ V : G, v V ∂haarG = 1 := by
    simp only [hv]
    rw [integral_div, ← hm, div_self m0.ne']
  have vs : Stiff v (16 * (3 * K / 16) / 3) := by
    intro V Y hV hY
    have : 16 * (3 * K / 16) / 3 = K := by ring
    rw [this, hv, Hs_div m0.ne' hpos hw hV hY]
    exact hst V Y hV hY
  have low := F_lower haarG vd vp vm (J := 3 * K / 16) (by linarith) vs hX
  have e : ∫ V : G, Ft X V * v V ∂haarG = (∫ V : G, Ft X V * w V ∂haarG) / m := by
    simp only [hv, ← mul_div_assoc]
    rw [integral_div]
  rw [e] at low
  have h8 : 0 < 8 + K := by linarith
  have eu : 2 * (3 * K / 16) / (3 + 2 * (3 * K / 16)) = K / (8 + K) := by
    have : 0 < 3 + 2 * (3 * K / 16) := by linarith
    field_simp
    ring
  rw [eu] at low
  set u := Real.sqrt (K / (8 + K)) with hu
  have u0 : 0 ≤ u := Real.sqrt_nonneg _
  have u2 : u ^ 2 = K / (8 + K) := Real.sq_sqrt (div_nonneg hK h8.le)
  have h1 : 1 - u ^ 2 = 8 / (8 + K) := by rw [u2]; field_simp; ring
  have u1 : u ≤ 1 := by
    have : 0 ≤ 1 - u ^ 2 := by rw [h1]; positivity
    nlinarith
  have h2 : 2 / (8 + K) ≤ (1 - u) / 2 := by
    have e2 : 2 / (8 + K) = (1 - u ^ 2) / 4 := by rw [h1]; ring
    rw [e2]
    nlinarith [sq_nonneg (1 - u)]
  have h3 := h2.trans low
  rwa [le_div_iff₀ m0] at h3

#print axioms F_lower_unnorm
end YM.MK
