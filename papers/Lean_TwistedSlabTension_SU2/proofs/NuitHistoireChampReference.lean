/- Adapted from YM.Copies.L7.ChampReference for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampCarte
import NuitHistoireChampEnergie
import NuitHistoireChampIntegrale

/-!
The Laplace variables are Euclidean. The gauge projector, the two model constants and the integral over the four classes use the same matrices as the symbol.
-/
set_option autoImplicit false
set_option maxHeartbeats 550000
noncomputable section
namespace YM.Copies.L7.Carre
open MeasureTheory Matrix Finset
open scoped Matrix

variable {T : Box} {b m : ℕ} {σ C c β : ℝ} {Q : Symbol}
  {q : Matrix (I2T T b m) (I2T T b m) ℝ}

theorem derivative_matT (v : Tangent0T T b m) :
    (derivativeT T b m v).ofLp = DT T b m *ᵥ v.ofLp := (DT_apply _).symm

theorem projection_matT (hb : 0 < b) (hm : 0 < m) (a : Tangent1T T b m) :
    (LinearMap.range (derivativeT T b m)).starProjection a =
      WithLp.toLp 2 (projectionT T b m *ᵥ a.ofLp) := by
  let D := DT T b m
  let p := projectionT T b m *ᵥ a.ofLp
  apply Submodule.eq_starProjection_of_mem_of_inner_eq_zero
  · refine ⟨WithLp.toLp 2 ((L0T T b m)⁻¹ *ᵥ (Dᵀ *ᵥ a.ofLp)), ?_⟩
    rw [projectionT, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
    exact congrArg (WithLp.toLp 2) (DT_apply _).symm
  · rintro _ ⟨v,rfl⟩
    have hz : Dᵀ *ᵥ (a.ofLp - p) = 0 := by
      unfold p D
      rw [Matrix.mulVec_sub, Matrix.mulVec_mulVec, projection_gradT hb hm, sub_self]
    rw [EuclideanSpace.inner_eq_star_dotProduct, derivative_matT, star_trivial]
    change D *ᵥ v.ofLp ⬝ᵥ (a.ofLp - p) = 0
    rw [dotProduct_comm, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hz, zero_dotProduct]


def faceModelT (q : Matrix (I2T T b m) (I2T T b m) ℝ) (a : Tangent1T T b m) : ℝ :=
  (a.ofLp ⬝ᵥ (((FT T b m)ᵀ * q * FT T b m) *ᵥ a.ofLp)) / 2

theorem faceModelT_measurable (q : Matrix (I2T T b m) (I2T T b m) ℝ) :
    Measurable (faceModelT q) := by
  unfold faceModelT Matrix.mulVec dotProduct
  fun_prop

theorem faceModelT_smul (q : Matrix (I2T T b m) (I2T T b m) ℝ)
    (s : ℝ) (a : Tangent1T T b m) :
    faceModelT q (s • a) = s ^ 2 * faceModelT q a := by
  unfold faceModelT
  change ((s • a.ofLp) ⬝ᵥ (_ *ᵥ (s • a.ofLp))) / 2 = _
  rw [Matrix.mulVec_smul, smul_dotProduct, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  ring

theorem faceModelT_model (hb : 0 < b) (hm : 0 < m)
    (q : Matrix (I2T T b m) (I2T T b m) ℝ) (a : Tangent1T T b m) :
    modelT (faceModelT q) a = (a.ofLp ⬝ᵥ (gaugeBT q *ᵥ a.ofLp)) / 2 := by
  rw [modelT_eq, projection_matT hb hm, gaugeBT, Matrix.add_mulVec,
    dotProduct_add, projection_eqT hb hm, add_div, faceModelT, EuclideanSpace.norm_sq_eq]
  simp [dotProduct, Real.norm_eq_abs, sq]

theorem faceModelT_limits (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) (a : Tangent1T T b m) :
    coercivityT b c * ‖a‖ ^ 2 ≤ modelT (faceModelT q) a ∧
    modelT (faceModelT q) a ≤ (48*C+1/2) * ‖a‖ ^ 2 := by
  rw [faceModelT_model hb hm, EuclideanSpace.norm_sq_eq]
  simpa only [Real.norm_eq_abs, sq_abs] using gauge_limitsT hb hm hq hQ a.ofLp

#print axioms faceModelT_limits


private theorem gaugeBT_posSemidef (hb : 0 < b) (hm : 0 < m)
    (hq : HasSymbolT q Q) (hQ : Admissible Q σ C c) : (gaugeBT q).PosSemidef := by
  have hD : (L0T T b m).PosSemidef := by
    simpa only [L0T, Matrix.conjTranspose_eq_transpose_of_trivial] using
      Matrix.posSemidef_conjTranspose_mul_self (DT T b m)
  simpa only [gaugeBT, projectionT, Matrix.conjTranspose_eq_transpose_of_trivial] using
    ((hq.posSemidef hb hm hQ).conjTranspose_mul_mul_same (FT T b m)).add
      (hD.inv.mul_mul_conjTranspose_same (DT T b m))

theorem gaugeB_formulaT (T : Box) (hb : 0 < b) (hm : 0 < m) (hβ : 0 < β) :
    let V := (vol T b m : ℝ)
    gaugeB_T T b m β = 2 * Real.exp (-V * Real.log (2 * Real.pi ^ 2) +
      (3*V/2)*Real.log (2 * Real.pi / β) - (1/2)*Real.log (L0T T b m).det) := by
  intro V
  have hD : (L0T T b m).PosSemidef := by
    simpa only [L0T, Matrix.conjTranspose_eq_transpose_of_trivial] using
      Matrix.posSemidef_conjTranspose_mul_self (DT T b m)
  have he (v : Tangent0T T b m) :
      ‖derivativeT T b m v‖ ^ 2 = v.ofLp ⬝ᵥ (L0T T b m *ᵥ v.ofLp) := by
    rw [EuclideanSpace.norm_sq_eq, derivative_matT, L0T, ← Matrix.mulVec_mulVec,
      Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
    simp only [Real.norm_eq_abs, sq_abs]
    simp only [dotProduct, sq]
  have hi : gaugeI0 volume (derivativeT T b m) β =
      Real.exp ((Fintype.card (I0T T b m) / 2 : ℝ) * Real.log (2 * Real.pi / β) -
        (1/2) * Real.log (L0T T b m).det) := by
    unfold gaugeI0
    simp_rw [he]
    exact quadratic_integralT hD (det_L0T_pos T hb hm) hβ
  have hs : ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (SiteT T b m) =
      Real.exp (-V * Real.log (2 * Real.pi ^ 2)) := by
    unfold V
    rw [neg_mul, Real.exp_neg, inv_pow, card_siteT, Real.exp_nat_mul, Real.exp_log (by positivity)]
  have hc : (Fintype.card (I0T T b m) : ℝ) = 3*V := by
    unfold I0T
    rw [Fintype.card_prod, card_siteT, Fintype.card_fin]
    push_cast
    ring
  rw [gaugeB_T, hi, hs, hc, mul_assoc, ← Real.exp_add, add_sub_assoc]


theorem faceModelT_ref (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) (hβ : 0 < β) :
    4 * refT β (gaugeB_T T b m β) (faceModelT q) = principal Q T b m β := by
  let V := (vol T b m : ℝ)
  have he (a : Tangent1T T b m) :
      β * modelT (faceModelT q) a = β * (a.ofLp ⬝ᵥ (gaugeBT q *ᵥ a.ofLp)) / 2 := by
    rw [faceModelT_model hb hm, mul_div_assoc]
  have hi : (∫ a, Real.exp (-(β * modelT (faceModelT q) a))) =
      Real.exp ((Fintype.card (I1T T b m) / 2 : ℝ) * Real.log (2 * Real.pi / β) -
        (1/2) * Real.log (gaugeBT q).det) := by
    simp_rw [he]
    exact quadratic_integralT (gaugeBT_posSemidef hb hm hq hQ)
      (det_gaugeBT_pos hb hm hq hQ) hβ
  have ha : (Fintype.card (AreteT T b m) : ℝ) = 4*V := by
    unfold AreteT
    rw [Fintype.card_prod, card_siteT, Fintype.card_fin]
    push_cast
    ring
  have hc : (Fintype.card (I1T T b m) : ℝ) = 12*V := by
    unfold I1T
    rw [Fintype.card_prod, Fintype.card_fin, Nat.cast_mul, ha]
    push_cast
    ring
  have hs : ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) =
      Real.exp (-4*V * Real.log (2 * Real.pi ^ 2)) := by
    rw [neg_mul, ← ha, neg_mul, Real.exp_neg, inv_pow, Real.exp_nat_mul,
      Real.exp_log (by positivity)]
  rw [refT_eq, hi, hs, hc, gaugeB_formulaT T hb hm hβ, ← Real.exp_add, ← add_sub_assoc]
  exact four_classesT hb hm hq hQ β

#print axioms faceModelT_ref

end YM.Copies.L7.Carre
