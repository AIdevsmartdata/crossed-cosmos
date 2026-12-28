import WeakSpatialGap.GapFromExchange

/-!
# Gap, file 4: mixing of the free motion of one link, with an explicit time (Doeblin)
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u

section
variable {X : Type u} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ]

theorem iter_mass {q : X → X → ℝ} (hq : Continuous (Function.uncurry q))
    (hm : ∀ x, ∫ y, q x y ∂μ = 1) (n : ℕ) (x : X) : ∫ y, iter μ q n x y ∂μ = 1 := by
  have := iter_eigen μ (ψ := fun _ => 1) (lam := 1) hq continuous_const (by simpa using hm) n x
  simpa using this

/-- Doeblin: a symmetric Markov kernel with `c ≤ q ≤ M` satisfies `|qⁿ⁺¹ - 1| ≤ (1 - c)ⁿ M`. -/
theorem iter_sub_one_le {q : X → X → ℝ} (hq : Continuous (Function.uncurry q))
    (hs : ∀ x y, q x y = q y x) (hm : ∀ x, ∫ y, q x y ∂μ = 1) {c M : ℝ}
    (hc : ∀ x y, c ≤ q x y) (hc1 : c ≤ 1) (hM : ∀ x y, |q x y - 1| ≤ M) (n : ℕ) (x y : X) :
    |iter μ q n x y - 1| ≤ (1 - c) ^ n * M := by
  induction n generalizing x y with
  | zero => rw [pow_zero, one_mul]; exact hM x y
  | succ n ih =>
    have cn := cont_right (iter_cont μ hq n) x
    have cq := cont_left hq y
    have hm' : ∫ w, q w y ∂μ = 1 := by simp only [hs _ y]; exact hm y
    have hn := iter_mass μ hq hm n x
    have i1 : Integrable (fun w => iter μ q n x w * q w y) μ := integrable_cont μ (cn.mul cq)
    have i2 : Integrable (fun w => iter μ q n x w) μ := integrable_cont μ cn
    have i3 : Integrable (fun w => q w y) μ := integrable_cont μ cq
    have e : iter μ q (n + 1) x y - 1 = ∫ w, (iter μ q n x w - 1) * (q w y - c) ∂μ := by
      have : ∀ w, (iter μ q n x w - 1) * (q w y - c) =
          iter μ q n x w * q w y - c * iter μ q n x w - q w y + c := fun w => by ring
      simp only [this]
      have p1 : Integrable (fun w => iter μ q n x w * q w y - c * iter μ q n x w) μ :=
        i1.sub (i2.const_mul c)
      have p2 : Integrable (fun w => iter μ q n x w * q w y - c * iter μ q n x w - q w y) μ :=
        p1.sub i3
      rw [integral_add p2 (integrable_const _), integral_sub p1 i3, integral_sub i1 (i2.const_mul c),
        integral_const_mul, hn, hm']
      simp [iter]
      ring
    have e2 : ∫ w, ((1 - c) ^ n * M) * (q w y - c) ∂μ = (1 - c) ^ (n + 1) * M := by
      rw [integral_const_mul, integral_sub i3 (integrable_const _), hm']
      simp only [integral_const, probReal_univ, smul_eq_mul]; ring
    rw [e, ← e2, ← Real.norm_eq_abs]
    refine norm_integral_le_of_norm_le
      (integrable_cont μ (by fun_prop)) (Eventually.of_forall fun w => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (sub_nonneg.2 (hc w y))]
    exact mul_le_mul_of_nonneg_right (ih x w) (sub_nonneg.2 (hc w y))

/-- Mixing with an explicit time: `c * n ≥ log (M / δ)` is enough. -/
theorem iter_mixing {q : X → X → ℝ} (hq : Continuous (Function.uncurry q))
    (hs : ∀ x y, q x y = q y x) (hm : ∀ x, ∫ y, q x y ∂μ = 1) {c M δ : ℝ}
    (hc : ∀ x y, c ≤ q x y) (hc1 : c ≤ 1) (hM0 : 0 < M) (hM : ∀ x y, |q x y - 1| ≤ M) (hδ : 0 < δ)
    {n : ℕ} (hn : Real.log (M / δ) ≤ c * n) (x y : X) : |iter μ q n x y - 1| ≤ δ := by
  refine (iter_sub_one_le μ hq hs hm hc hc1 hM n x y).trans ?_
  have h1 : (1 - c) ^ n ≤ Real.exp (-(c * n)) := by
    have : (1 - c) ≤ Real.exp (-c) := by have := Real.add_one_le_exp (-c); linarith
    calc (1 - c) ^ n ≤ Real.exp (-c) ^ n := pow_le_pow_left₀ (by linarith) this n
      _ = _ := by rw [← Real.exp_nat_mul]; congr 1; ring
  have h2 : Real.exp (-(c * n)) ≤ δ / M := by
    rw [← Real.exp_log (div_pos hδ hM0)]
    refine Real.exp_le_exp.2 ?_
    rw [← inv_div M δ, Real.log_inv]; linarith
  calc (1 - c) ^ n * M ≤ δ / M * M := mul_le_mul_of_nonneg_right (h1.trans h2) hM0.le
    _ = δ := by field_simp

end

/-- The gap does not see a constant factor of the kernel. -/
theorem HasGap.const_mul {Y : Type u} [TopologicalSpace Y] [MeasurableSpace Y] {ν : Measure Y}
    {T : Y → Y → ℝ} {m a : ℝ} (ha : 0 < a) (h : HasGap ν T m) :
    HasGap ν (fun U V => a * T U V) m := by
  obtain ⟨ψ, lam, h1, h2, h3, h4, h5⟩ := h
  have e : ∀ (g : Y → ℝ) U, ∫ V, a * T U V * g V ∂ν = a * ∫ V, T U V * g V ∂ν := fun g U => by
    rw [← integral_const_mul]; simp only [mul_assoc]
  refine ⟨ψ, a * lam, mul_pos ha h1, h2, h3, fun U => ?_, fun f hf ho => ?_⟩
  · rw [e, h4]; ring
  · simp only [e, mul_pow]
    rw [integral_const_mul]
    have := mul_le_mul_of_nonneg_left (h5 f hf ho) (sq_nonneg a)
    refine this.trans_eq ?_
    ring

/-- A larger gap bound implies a smaller one. -/
theorem HasGap.mono {Y : Type u} [TopologicalSpace Y] [MeasurableSpace Y] {ν : Measure Y}
    {T : Y → Y → ℝ} {m m' : ℝ} (hm : m' ≤ m) (h : HasGap ν T m) : HasGap ν T m' := by
  obtain ⟨ψ, lam, h1, h2, h3, h4, h5⟩ := h
  refine ⟨ψ, lam, h1, h2, h3, h4, fun f hf ho => (h5 f hf ho).trans ?_⟩
  refine mul_le_mul_of_nonneg_right ?_ (integral_nonneg fun U => sq_nonneg _)
  refine pow_le_pow_left₀ (by positivity) ?_ 2
  exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (by linarith)) h1.le

end WeakSpatial
