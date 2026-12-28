import WeakSpatialGap.Mixing
import WeakSpatialGap.KernelProducts

/-!
# Linear mixing time, file 2: Cauchy–Schwarz, and a contraction from ratio bounds

If two rows of a symmetric Markov kernel never differ by more than a factor `1 / ε`, one step
divides the oscillation of a function by `(1 + ε) / (1 - ε)`. For `ε = 3/5` the factor is 4.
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

/-- Cauchy–Schwarz for continuous functions: `h² ≤ f g` pointwise gives `(∫ h)² ≤ (∫ f) (∫ g)`. -/
theorem sq_integral_le [Nonempty X] {f g h : X → ℝ} (hf : Continuous f) (hg : Continuous g)
    (hh : Continuous h) (f0 : ∀ x, 0 < f x) (hle : ∀ x, h x ^ 2 ≤ f x * g x) :
    (∫ x, h x ∂μ) ^ 2 ≤ (∫ x, f x ∂μ) * ∫ x, g x ∂μ := by
  have F0 : 0 < ∫ x, f x ∂μ := integral_pos_of_cont μ hf f0
  set F := ∫ x, f x ∂μ with hF
  set G := ∫ x, g x ∂μ with hG
  set H := ∫ x, h x ∂μ with hH
  have p : ∀ x, 2 * (H * F) * h x ≤ H ^ 2 * f x + F ^ 2 * g x := fun x => by
    refine le_of_mul_le_mul_left ?_ (f0 x)
    nlinarith [sq_nonneg (H * f x - F * h x), mul_le_mul_of_nonneg_left (hle x) (sq_nonneg F)]
  have i := integral_mono ((integrable_cont μ hh).const_mul (2 * (H * F)))
    (((integrable_cont μ hf).const_mul (H ^ 2)).add ((integrable_cont μ hg).const_mul (F ^ 2))) p
  simp only [Pi.add_apply] at i
  rw [integral_add ((integrable_cont μ hf).const_mul _) ((integrable_cont μ hg).const_mul _),
    integral_const_mul, integral_const_mul, integral_const_mul, ← hF, ← hG, ← hH] at i
  refine le_of_mul_le_mul_left ?_ F0
  nlinarith

/-- One step of a Markov kernel with comparable rows contracts the oscillation. -/
theorem osc_step [Nonempty X] {K : X → X → ℝ} (hK : Continuous (Function.uncurry K))
    (hm : ∀ x, ∫ y, K x y ∂μ = 1) {ε : ℝ} (h0 : 0 ≤ ε) (hr : ∀ x x' w, ε * K x w ≤ K x' w)
    {F : X → ℝ} (hF : Continuous F) {a : ℝ} (ha : ∀ w w', F w - F w' ≤ a) (x x' : X) :
    ∫ w, K x w * F w ∂μ - ∫ w, K x' w * F w ∂μ ≤ a * ((1 - ε) / (1 + ε)) := by
  obtain ⟨w₀, -, hw₀⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hF.continuousOn
  have c := cont_right hK x
  have c' := cont_right hK x'
  have i := integrable_cont μ c
  have i' := integrable_cont μ c'
  have e : ∫ w, K x w * F w ∂μ - ∫ w, K x' w * F w ∂μ =
      ∫ w, (K x w - K x' w) * (F w - F w₀) ∂μ := by
    have : ∀ w, (K x w - K x' w) * (F w - F w₀) =
        (K x w * F w - K x' w * F w) - (K x w - K x' w) * F w₀ := fun w => by ring
    simp only [this]
    have j : Integrable (fun w => K x w * F w) μ := integrable_cont μ (c.mul hF)
    have j' : Integrable (fun w => K x' w * F w) μ := integrable_cont μ (c'.mul hF)
    have j1 : Integrable (fun w => K x w * F w - K x' w * F w) μ := j.sub j'
    have j2 : Integrable (fun w => (K x w - K x' w) * F w₀) μ := (i.sub i').mul_const _
    rw [integral_sub j1 j2, integral_sub j j', integral_mul_const, integral_sub i i', hm, hm]
    ring
  have e2 : ∫ w, a / (1 + ε) * (K x w - ε * K x' w) ∂μ = a * ((1 - ε) / (1 + ε)) := by
    rw [integral_const_mul, integral_sub i (i'.const_mul ε), integral_const_mul, hm, hm]
    ring
  rw [e, ← e2]
  refine integral_mono (integrable_cont μ (by fun_prop)) (integrable_cont μ (by fun_prop)) fun w => ?_
  have g0 : 0 ≤ F w - F w₀ := sub_nonneg.2 (isMinOn_iff.1 hw₀ w (Set.mem_univ _))
  have g1 := ha w w₀
  have r1 := hr x x' w
  have r2 := hr x' x w
  have he : 0 < 1 + ε := by linarith
  simp only
  rw [div_mul_eq_mul_div, le_div_iff₀ he]
  rcases le_total (K x' w) (K x w) with h | h
  · have h1 : (K x w - K x' w) * (F w - F w₀) ≤ (K x w - K x' w) * a :=
      mul_le_mul_of_nonneg_left g1 (sub_nonneg.2 h)
    nlinarith
  · have h1 : (K x w - K x' w) * (F w - F w₀) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.2 h) g0
    have h2 : 0 ≤ a * (K x w - ε * K x' w) := mul_nonneg (g0.trans g1) (by linarith)
    nlinarith

/-- A symmetric Markov kernel with `ε K(x,·) ≤ K(x',·)`: exponential convergence to 1. -/
theorem iter_osc [Nonempty X] {K : X → X → ℝ} (hK : Continuous (Function.uncurry K))
    (hs : ∀ x y, K x y = K y x) (hm : ∀ x, ∫ y, K x y ∂μ = 1) {ε : ℝ} (h0 : 0 < ε) (h1 : ε ≤ 1)
    (hr : ∀ x x' w, ε * K x w ≤ K x' w) (k : ℕ) (x x' y : X) :
    iter μ K k x y - iter μ K k x' y ≤ (1 / ε - 1) * ((1 - ε) / (1 + ε)) ^ k := by
  induction k generalizing x x' with
  | zero =>
    have hm' : ∫ w, K w y ∂μ = 1 := by simp only [hs _ y]; exact hm y
    have h2 : ε * K x y ≤ 1 := by
      have := integral_mono (integrable_const (ε * K x y)) (integrable_cont μ (cont_left hK y))
        fun w => hr x w y
      simpa [hm'] using this
    have h3 := hr x x' y
    rw [pow_zero, mul_one]
    change K x y - K x' y ≤ _
    have h4 : K x y ≤ 1 / ε := by rw [le_div_iff₀ h0]; linarith
    have h5 : (1 - ε) * K x y ≤ (1 - ε) * (1 / ε) :=
      mul_le_mul_of_nonneg_left h4 (sub_nonneg.2 h1)
    have h6 : (1 - ε) * (1 / ε) = 1 / ε - 1 := by field_simp
    linarith
  | succ k ih =>
    have e : ∀ z, iter μ K (k + 1) z y = ∫ w, K z w * iter μ K k w y ∂μ := fun z => by
      have h2 := iter_add μ hK 0 k z y
      rwa [Nat.zero_add] at h2
    rw [e, e, pow_succ, ← mul_assoc]
    exact osc_step μ hK hm h0.le hr (cont_left (iter_cont μ hK k) y) (fun w w' => ih w w') x x'

theorem iter_sub_one_le_ratio [Nonempty X] {K : X → X → ℝ} (hK : Continuous (Function.uncurry K))
    (hs : ∀ x y, K x y = K y x) (hm : ∀ x, ∫ y, K x y ∂μ = 1) {ε : ℝ} (h0 : 0 < ε) (h1 : ε ≤ 1)
    (hr : ∀ x x' w, ε * K x w ≤ K x' w) (k : ℕ) (x y : X) :
    |iter μ K k x y - 1| ≤ (1 / ε - 1) * ((1 - ε) / (1 + ε)) ^ k := by
  have c := cont_left (iter_cont μ hK k) y
  have i := integrable_cont μ c
  have hm' : ∫ w, iter μ K k w y ∂μ = 1 := by
    simp only [iter_symm μ hK hs k _ y]; exact iter_mass μ hK hm k y
  have o := iter_osc μ hK hs hm h0 h1 hr k
  rw [abs_le]
  constructor
  · have := integral_mono i (integrable_const (iter μ K k x y +
      (1 / ε - 1) * ((1 - ε) / (1 + ε)) ^ k)) fun w => by have := o w x y; simp only; linarith
    rw [hm'] at this
    simp only [integral_const, probReal_univ, smul_eq_mul, one_mul] at this
    linarith
  · have := integral_mono (integrable_const (iter μ K k x y -
      (1 / ε - 1) * ((1 - ε) / (1 + ε)) ^ k)) i fun w => by have := o x w y; simp only; linarith
    rw [hm'] at this
    simp only [integral_const, probReal_univ, smul_eq_mul, one_mul] at this
    linarith

end
end WeakSpatial
