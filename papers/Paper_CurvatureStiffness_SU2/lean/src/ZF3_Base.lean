import ZF_Calculus
open MeasureTheory
namespace YM.MK

noncomputable def conv2 (μ : Measure G) (f g : Q → ℝ) (U : Q) : ℝ :=
  ∫ V : G, f (V : Q) * g (star (V : Q) * U) ∂μ

noncomputable def weight2 (μ : Measure G) (f : Q → ℝ) (U V : Q) : ℝ :=
  f V * f (star V * U) / conv2 μ f f U

lemma f3_inv_coe (V : G) : ((V⁻¹ : G) : Q) = star (V : Q) := by
  have a : (V : Q) * (↑(V⁻¹) : Q) = 1 :=
    congrArg (fun w : G => (w : Q)) (mul_inv_cancel V)
  have b : star (V : Q) * (V : Q) = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, norm_coe, one_mul,
      Quaternion.coe_one]
  calc
    _ = star (V : Q) * (V : Q) * (↑(V⁻¹) : Q) := by rw [b, one_mul]
    _ = _ := by rw [mul_assoc, a, mul_one]

lemma f3_cyclic {f : Q → ℝ} (hf : Adm f) {p q : Q} (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) :
    f (p * q) = f (q * p) := by
  apply hf.central <;> try rw [norm_mul, hp, hq, one_mul]
  simp
  <;> ring

noncomputable def f3_starL : Q →L[ℝ] Q where
  toFun := star
  map_add' := star_add
  map_smul' := by
    intro a b
    change star (a • b) = a • star b
    apply QuaternionAlgebra.ext <;> simp
  cont := continuous_star

variable (μ : Measure G) [IsProbabilityMeasure μ]

lemma conv2_pos {f g : Q → ℝ} (hf : Adm f) (hg : Adm g) {U : Q} (hU : ‖U‖ = 1) :
    0 < conv2 μ f g U := by
  let a := fun V : G => f (V : Q) * g (star (V : Q) * U)
  have hc : Continuous a :=
    (hf.smooth.continuous.comp continuous_subtype_val).mul
      (hg.smooth.continuous.comp (continuous_subtype_val.star.mul continuous_const))
  have hp : ∀ V, 0 < a V := fun V =>
    mul_pos (hf.pos _ (norm_coe V)) (hg.pos _ (by rw [norm_mul, norm_star, norm_coe, hU, one_mul]))
  apply (integral_pos_iff_support_of_nonneg (fun V => (hp V).le) (integrable_of_cont μ hc)).2
  rw [show Function.support a = Set.univ from
    Set.eq_univ_of_forall (fun V => (hp V).ne'), measure_univ]
  exact zero_lt_one

theorem weight2_data {f : Q → ℝ} (hf : Adm f) {U : Q} (hU : ‖U‖ = 1) :
    ContDiff ℝ 2 (weight2 μ f U) ∧ (∀ V, ‖V‖ = 1 → 0 < weight2 μ f U V) ∧
    (∫ V : G, weight2 μ f U V ∂μ) = 1 := by
  have hp := conv2_pos μ hf hf hU
  refine ⟨?_, ?_, ?_⟩
  · exact (hf.smooth.mul (hf.smooth.comp (f3_starL.contDiff.mul contDiff_const))).div_const _
  · intro V hV
    exact div_pos (mul_pos (hf.pos V hV) (hf.pos _ (by rw [norm_mul, norm_star, hV, hU, one_mul]))) hp
  · unfold weight2
    rw [integral_div]
    exact div_self hp.ne'

#print axioms weight2_data
end YM.MK
