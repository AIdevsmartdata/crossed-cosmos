/- Adapted from YM.Copies.L7.ChampIntegrale for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampGauss

/-!
Gaussian densities of the two real forms. The change of variables by the positive square root follows YM.Further.GaussianScalar.fieldLaw_density (Apache-2.0). The initial measure here is real Euclidean volume.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open MeasureTheory Matrix Finset
open scoped MatrixOrder Matrix

section Euclidean
variable {I : Type} [Fintype I] [DecidableEq I]

omit [DecidableEq I] in
private theorem iso_integralT (β : ℝ) :
    (∫ x : I → ℝ, Real.exp (-(β * (x ⬝ᵥ x) / 2))) =
    Real.sqrt (2 * Real.pi / β) ^ Fintype.card I := by
  let f (_ : I) (y : ℝ) := Real.exp (-(β/2) * y ^ 2)
  have he (x : I → ℝ) : Real.exp (-(β * (x ⬝ᵥ x) / 2)) = ∏ i, f i (x i) := by
    unfold f
    rw [← Real.exp_sum, ← mul_sum, dotProduct]
    simp only [sq]
    congr 1
    ring
  simp_rw [he]
  refine (integral_fintype_prod_eq_prod (μ := fun _ => volume) f).trans ?_
  simp only [f, integral_gaussian, prod_const, card_univ,
    show Real.pi / (β/2) = 2 * Real.pi / β by rw [div_div_eq_mul_div]; ring]

set_option maxHeartbeats 600000 in
theorem quadratic_integralT {M : Matrix I I ℝ} (hM : M.PosSemidef) (hd : 0 < M.det)
    {β : ℝ} (hβ : 0 < β) :
    (∫ x : EuclideanSpace ℝ I, Real.exp (-(β * (x.ofLp ⬝ᵥ (M *ᵥ x.ofLp)) / 2))) =
    Real.exp ((Fintype.card I / 2 : ℝ) * Real.log (2 * Real.pi / β) -
      (1/2) * Real.log M.det) := by
  let g := CFC.sqrt M
  have he : g * g = M := CFC.sqrt_mul_sqrt_self _ hM.nonneg
  have hl : gᵀ = g := by
    simpa [Matrix.IsHermitian] using (Matrix.nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg M)).1
  have hg : g.det ^ 2 = M.det := by rw [sq, ← Matrix.det_mul, he]
  have hw : g.det ≠ 0 := by intro h; rw [h, sq, zero_mul] at hg; exact hd.ne hg
  let G := Matrix.toLin' g
  let f (x : I → ℝ) := Real.exp (-(β * (x ⬝ᵥ x) / 2))
  have hG : Measurable G := G.continuous_of_finiteDimensional.measurable
  have hf : Measurable f := by unfold f dotProduct; fun_prop
  have hx (x : I → ℝ) : x ⬝ᵥ (M *ᵥ x) = G x ⬝ᵥ G x := by
    rw [← he, ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, ← hl, Matrix.vecMul_transpose,
      hl]
    rfl
  calc
    _ = ∫ x : EuclideanSpace ℝ I, f (G x.ofLp) := by simp_rw [hx]; rfl
    _ = ∫ x : I → ℝ, f (G x) :=
      by
        have h := PiLp.volume_preserving_ofLp I
        exact (integral_map h.measurable.aemeasurable (hf.comp hG).aestronglyMeasurable).symm.trans
          (congrArg (fun μ => ∫ x, f (G x) ∂μ) h.map_eq)
    _ = ∫ x, f x ∂(volume.map G) := (integral_map hG.aemeasurable hf.aestronglyMeasurable).symm
    _ = (Real.sqrt M.det)⁻¹ * Real.sqrt (2 * Real.pi / β) ^ Fintype.card I := by
      rw [show volume.map G = ENNReal.ofReal |(g.det)⁻¹| • volume from
            Real.map_matrix_volume_pi_eq_smul_volume_pi hw,
          integral_smul_measure, ENNReal.toReal_ofReal (abs_nonneg _), smul_eq_mul, abs_inv,
          show Real.sqrt M.det = |g.det| by rw [← hg, Real.sqrt_sq_eq_abs]]
      exact congrArg (|(g.det)|⁻¹ * ·) (iso_integralT β)
    _ = _ := by
      have h : 0 < 2 * Real.pi / β := by positivity
      rw [Real.exp_sub, div_eq_inv_mul (Real.exp _) (Real.exp _), show (1/2:ℝ) * Real.log M.det =
        Real.log (Real.sqrt M.det) by rw [Real.log_sqrt hd.le]; ring,
        Real.exp_log (Real.sqrt_pos.mpr hd)]
      congr 1
      rw [← Real.exp_log (pow_pos (Real.sqrt_pos.mpr h) (Fintype.card I)),
        Real.log_pow, Real.log_sqrt h.le]
      ring_nf

end Euclidean

#print axioms quadratic_integralT
end YM.Copies.L7.Carre
