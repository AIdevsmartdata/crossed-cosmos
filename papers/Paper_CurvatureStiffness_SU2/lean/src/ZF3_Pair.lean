import ZF_Calculus
open MeasureTheory
namespace YM.MK

noncomputable def pairStep (f : Q → ℝ) (U X : Q) (t : ℝ) (V : G) : ℝ :=
  f ((V : Q) * rot X ((1 / 2) * t)) *
    f ((star (V : Q) * U) * rot X ((1 / 2) * t))

lemma pairStep_pos {f : Q → ℝ} (hf : Adm f) {U X : Q} (hU : ‖U‖ = 1) (hX : UnitIm X)
    (t : ℝ) (V : G) : 0 < pairStep f U X t V := by
  apply mul_pos <;> apply hf.pos <;>
    simp only [norm_mul, norm_star, norm_coe, norm_rot hX, hU, one_mul]

lemma pairStep_log {f : Q → ℝ} (hf : Adm f) {U X : Q}
    (hU : ‖U‖ = 1) (hX : UnitIm X) (V : G) :
    -deriv (deriv (fun s => Real.log (pairStep f U X s V))) 0 =
      (Hs f V X + Hs f (star (V : Q) * U) X) / 4 := by
  let W := star (V : Q) * U
  have hW : ‖W‖ = 1 := by simp [W, norm_mul, norm_coe, hU]
  let L (A : Q) (s : ℝ) := Real.log (f (A * rot X s))
  have hs : ∀ {A : Q}, ‖A‖ = 1 → ContDiff ℝ (1+1) (L A) := by
    intro A hA
    have hc : ContDiff ℝ 2 (fun t => A * rot X t) := contDiff_const.mul (contDiff_rot X)
    rw [one_add_one_eq_two]
    exact (hf.smooth.comp hc).log (fun t =>
      (hf.pos _ (by rw [norm_mul, hA, norm_rot hX, one_mul])).ne')
  have e : (fun s => Real.log (pairStep f U X s V)) =
      fun s => L V (1/2*s) + L W (1/2*s) := by
    funext t
    apply Real.log_mul <;> apply ne_of_gt <;> apply hf.pos <;>
      simp only [norm_mul, norm_star, norm_coe, norm_rot hX, hU, W, one_mul]
  have d₁ := (hs (norm_coe V)).differentiable (by norm_num)
  have d₂ := (hs hW).differentiable (by norm_num)
  have dd₁ := (contDiff_succ_iff_deriv.1 (hs (norm_coe V))).2.2.differentiable one_ne_zero
  have dd₂ := (contDiff_succ_iff_deriv.1 (hs hW)).2.2.differentiable one_ne_zero
  have half : ∀ x : ℝ, HasDerivAt (fun s : ℝ => 1/2*s) (1/2) x := by
    intro x
    simpa using (hasDerivAt_id' x).const_mul ((1:ℝ)/2)
  have d : deriv (fun s => L V (1/2*s) + L W (1/2*s)) =
      fun s => deriv (L V) (1/2*s) * (1/2) + deriv (L W) (1/2*s) * (1/2) := by
    funext s
    exact (((d₁ _).hasDerivAt.comp s (half s)).add
      ((d₂ _).hasDerivAt.comp s (half s))).deriv
  have d' := ((((dd₁ _).hasDerivAt.comp 0 (half 0)).mul_const (1/2)).add
    (((dd₂ _).hasDerivAt.comp 0 (half 0)).mul_const (1/2))).deriv
  rw [e, d]
  change -deriv _ 0 = (-deriv (deriv (L V)) 0 + -deriv (deriv (L W)) 0) / 4
  simp only [Function.comp_def, mul_zero] at d'
  simp only [Pi.add_def] at d'
  rw [d']
  ring

#print axioms pairStep_log
end YM.MK
