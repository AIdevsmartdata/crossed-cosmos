import NuitLargeA

/-! Scale the sector leakage by the absolute lower bound on sector one.
The residual exponential tends to zero uniformly in the cutoff. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.PairFlux
open YM.RG YM.Lattice YM.Wilson Filter MeasureTheory
open scoped Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 850000

lemma vanishing_error (M C : ℝ) (A : ℕ) (hM : 0 < M) (hC : 0 < C) :
    ∀ᶠ x : ℝ in atTop, ∀ b : ℝ, 0 ≤ b → b ≤ C * (Real.log x)^A →
      M * b^4 * Real.exp (-x/2) * (1/3)^0 ≤ Real.exp (-(mon x)) * Real.exp (-x/4) := by
  have h1 := Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero (4*A)
  have h2 : Tendsto (fun x : ℝ => x/8) atTop atTop := tendsto_id.atTop_div_const (by norm_num)
  have h3 := (h1.comp h2).const_mul (M * C^4 * 8^(4*A))
  rw [mul_zero] at h3
  filter_upwards [h3.eventually (gt_mem_nhds zero_lt_one),mon_sqrt,eventually_ge_atTop (1:ℝ)]
    with x h5 hmon hx
  intro b hb hbc
  simp only [Function.comp_apply] at h5
  have hl0 : 0 ≤ Real.log x := Real.log_nonneg hx
  have hl : Real.log x ≤ x := (Real.log_le_sub_one_of_pos (by linarith)).trans (by linarith)
  have hb' : b ≤ C * x^A := hbc.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hl0 hl A) hC.le)
  have hb4 : b^4 ≤ C^4 * x^(4*A) := by
    refine (pow_le_pow_left₀ hb hb' 4).trans_eq ?_
    rw [mul_pow,← pow_mul,mul_comm A 4]
  have h6 : M * C^4 * 8^(4*A) * ((x/8)^(4*A) * Real.exp (-(x/8))) =
      M * (C^4 * x^(4*A)) * Real.exp (-(x/8)) := by
    rw [div_pow]; field_simp
  rw [h6] at h5
  have h7 : M * b^4 * Real.exp (-(x/8)) ≤ 1 :=
    (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hb4 hM.le) (Real.exp_pos _).le).trans h5.le
  change mon x ≤ x/8 at hmon
  calc
    _ = M * b^4 * Real.exp (-(x/8)) * Real.exp (-x/8 - x/4) := by
      rw [mul_assoc _ (Real.exp (-(x/8))) _, ← Real.exp_add,show -(x/8) + (-x/8-x/4) = -x/2 by ring]; ring
    _ ≤ Real.exp (-x/8-x/4) := mul_le_of_le_one_left (Real.exp_pos _).le h7
    _ ≤ _ := by rw [← Real.exp_add]; exact Real.exp_monotone (by linarith)

lemma nine_scalar {κ w δ η P Q z f : ℝ}
    (hκ : 0 < κ) (hw : 0 < w) (hη : 0 ≤ η) (hη' : η ≤ 1/2)
    (hδ : δ ≤ η*w) (hp : w-δ ≤ P) (hq : Q ≤ η*w+δ)
    (ep : P = κ*z) (eq : Q = κ*f) :
    f ≤ 4*η*z := by
  have h1 := mul_le_mul_of_nonneg_right hη' hw.le
  have hp' : w ≤ 2*P := by linarith
  apply le_of_mul_le_mul_left _ hκ
  rw [mul_left_comm κ,← ep,← eq]
  linarith only [hq,hδ,mul_le_mul_of_nonneg_left hp' hη]

lemma decay (a : ℝ) (ha : 0 < a) :
    ∀ᶠ x : ℝ in atTop, Real.exp (-(mon x)) ≤ a := by
  filter_upwards [mon_large (-Real.log a)] with x hw
  exact (Real.exp_monotone (show -mon x ≤ Real.log a by linarith)).trans_eq (Real.exp_log ha)

#print axioms vanishing_error
end YM.Copies.L7.PairFlux
