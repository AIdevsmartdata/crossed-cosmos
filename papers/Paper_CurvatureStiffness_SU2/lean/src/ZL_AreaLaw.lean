import ZF_Confinement

/-! Area law with explicit constants for the coefficient of the fundamental representation. -/

open Real MeasureTheory

namespace YM.MK

/-- For `n ≥ nstar β + 1`, the mean of `Re V` against `F β n` is at most `exp(-sigma β * 4 ^ n)`. -/
theorem fundamental_area_law_explicit {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : nstar β + 1 ≤ n) :
    |∫ V : G, (V : Q).re * F β n V ∂haarG| ≤ Real.exp (-sigma β * 4 ^ n) := by
  have cre : Continuous (fun V : G => (V : Q).re) :=
    Quaternion.continuous_re.comp continuous_subtype_val
  have cF : Continuous (fun V : G => F β n V) := cont_sph (adm_F β n).smooth.continuous
  have zre : ∫ V : G, (V : Q).re ∂haarG = 0 := by
    let m : G := ⟨-1, by simp⟩
    have h := integral_mul_left_eq_self (μ := haarG) (fun V : G => (V : Q).re) m
    have e : ∀ V : G, ((m * V : G) : Q).re = -(V : Q).re := by
      intro V
      show ((-1 : Q) * V).re = _
      rw [neg_one_mul, Quaternion.re_neg]
    simp_rw [e] at h
    rw [integral_neg] at h
    linarith
  have i1 : Integrable (fun V : G => (V : Q).re * (F β n V - 1)) haarG :=
    integrable_of_cont haarG (cre.mul (cF.sub continuous_const))
  have e : ∫ V : G, (V : Q).re * F β n V ∂haarG
      = ∫ V : G, (V : Q).re * (F β n V - 1) ∂haarG := by
    have e2 : ∀ V : G, (V : Q).re * F β n V
        = (V : Q).re * (F β n V - 1) + (V : Q).re := by intro V; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall e2),
      integral_add i1 (integrable_of_cont haarG cre), zre, add_zero]
  rw [e, ← Real.norm_eq_abs]
  have h := norm_integral_le_of_norm_le_const (μ := haarG)
    (f := fun V : G => (V : Q).re * (F β n V - 1)) (C := Real.exp (-sigma β * 4 ^ n))
    (Filter.Eventually.of_forall fun V => by
      rw [Real.norm_eq_abs, abs_mul]
      have h1 : |(V : Q).re| ≤ 1 := by
        have h := (norm_one_iff (V : Q)).1 (norm_coe V)
        refine (pow_le_one_iff_of_nonneg (abs_nonneg _) two_ne_zero).1 ?_
        rw [sq_abs]
        nlinarith [sq_nonneg (V : Q).imI, sq_nonneg (V : Q).imJ, sq_nonneg (V : Q).imK]
      have h2 := confinement_explicit hβ hn (norm_coe V)
      simpa using mul_le_mul h1 h2 (abs_nonneg _) zero_le_one)
  simpa using h

end YM.MK

#print axioms YM.MK.fundamental_area_law_explicit
