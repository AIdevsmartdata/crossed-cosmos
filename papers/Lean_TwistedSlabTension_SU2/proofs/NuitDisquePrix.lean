import Mathlib

/-!
Cost of one insertion and the integral cancellation. The good set
of fillings and the uniform price of the action on it are inputs.
-/
set_option autoImplicit false
noncomputable section

namespace Disk
open MeasureTheory

def weight {Y V : Type*} (A : Y → V → Prop)
    (L : Y → V → ℝ) (y : Y) (v : V) : ℝ := by
  classical
  exact if A y v then Real.exp (-L y v) else 0

def mass {Y V : Type*} [MeasurableSpace V] (μ : Measure V)
    (A : Y → V → Prop) (L : Y → V → ℝ) (y : Y) : ℝ :=
  ∫ v, weight A L y v ∂μ

def reading {Y V : Type*} [MeasurableSpace V] (μ : Measure V)
    (A T : Y → V → Prop) (L : Y → V → ℝ)
    (C : Y → Y) (y : Y) (v : V) : ℝ := by
  classical
  exact if T y v then mass μ A L (C y) / mass μ T L y else 0

def PriceGoal {Y V : Type*} [MeasurableSpace V] (μ : Measure V)
    [IsProbabilityMeasure μ] (A T : Y → V → Prop)
    (L : Y → V → ℝ) (C : Y → Y) (B k ε : ℝ) : Prop :=
  Function.Involutive C → 0 < B → 0 < k → 0 ≤ ε → 3*ε ≤ k/5 →
  (∀ y, Integrable (weight A L y) μ ∧ Integrable (weight T L y) μ) →
  (∀ y v, A y v → -ε*B ≤ L y v) →
  (∀ y, (∃ v, A y v) → ∃ S : Set V, MeasurableSet S ∧
    Real.exp (-ε*B) ≤ μ.real S ∧
    ∀ v ∈ S, T (C y) v ∧ L (C y) v ≤ (45.8*k + ε)*B) →
  (∀ y v, 0 ≤ reading μ A T L C y v ∧
    reading μ A T L C y v ≤ Real.exp (46*k*B)) ∧
  (∀ y, (∫ v, reading μ A T L C (C y) v *
    Real.exp (-L (C y) v) ∂μ) = mass μ A L y)

lemma weight_nn {Y V : Type*} (A : Y → V → Prop)
    (L : Y → V → ℝ) (y : Y) (v : V) :
    0 ≤ weight A L y v := by
  classical
  by_cases h : A y v
  · simpa only [weight, if_pos h] using (Real.exp_pos (-L y v)).le
  · simp [weight, h]

lemma mass_nn {Y V : Type*} [MeasurableSpace V] (μ : Measure V)
    (A : Y → V → Prop) (L : Y → V → ℝ) (y : Y) :
    0 ≤ mass μ A L y := integral_nonneg (weight_nn A L y)

theorem diskPrice {Y V : Type*} [MeasurableSpace V] (μ : Measure V)
    [IsProbabilityMeasure μ] (A T : Y → V → Prop)
    (L : Y → V → ℝ) (C : Y → Y) (B k ε : ℝ) :
    PriceGoal μ A T L C B k ε := by
  classical
  intro hC hB hk hε hsmall hInt hLow hFill
  have high (y : Y) : mass μ A L y ≤ Real.exp (ε*B) := by
    have le (v : V) : weight A L y v ≤ Real.exp (ε*B) := by
      by_cases ha : A y v
      · simp only [weight, if_pos ha]
        exact Real.exp_le_exp.mpr (by linarith [hLow y v ha])
      · simp only [weight, if_neg ha]
        exact (Real.exp_pos _).le
    calc
      mass μ A L y ≤ ∫ _v : V, Real.exp (ε*B) ∂μ :=
        integral_mono (hInt y).1 (integrable_const _) le
      _ = Real.exp (ε*B) := by simp
  have vanish (y : Y) (h : ¬ ∃ v, A y v) : mass μ A L y = 0 := by
    have he (v : V) : weight A L y v = 0 := by
      simp only [weight, if_neg (show ¬ A y v from fun hv => h ⟨v,hv⟩)]
    simp [mass, he]
  have low (y : Y) (h : ∃ v, A y v) :
      Real.exp (-(45.8*k+2*ε)*B) ≤ mass μ T L (C y) := by
    obtain ⟨S,hS,hμ,hprice⟩ := hFill y h
    let a := Real.exp (-((45.8*k+ε)*B))
    have less (v : V) : S.indicator (fun _ => a) v ≤ weight T L (C y) v := by
      by_cases hs : v ∈ S
      · obtain ⟨ht,hl⟩ := hprice v hs
        rw [Set.indicator_of_mem hs]
        simp only [weight, if_pos ht, a]
        exact Real.exp_le_exp.mpr (neg_le_neg hl)
      · rw [Set.indicator_of_notMem hs]
        exact weight_nn _ _ _ _
    calc
      Real.exp (-(45.8*k+2*ε)*B) = Real.exp (-ε*B) * a := by
        unfold a
        rw [← Real.exp_add]
        congr 1
        ring
      _ ≤ μ.real S * a := mul_le_mul_of_nonneg_right hμ (Real.exp_pos _).le
      _ = ∫ v, S.indicator (fun _ => a) v ∂μ := by
        rw [integral_indicator hS, setIntegral_const, smul_eq_mul]
      _ ≤ mass μ T L (C y) :=
        integral_mono ((integrable_const a).indicator hS) (hInt (C y)).2 less
  have small (y : Y) :
      mass μ A L y ≤ Real.exp (46*k*B) * mass μ T L (C y) := by
    by_cases h : ∃ v, A y v
    · refine (high y).trans ?_
      calc
        Real.exp (ε*B) ≤ Real.exp (46*k*B) * Real.exp (-(45.8*k+2*ε)*B) := by
          rw [← Real.exp_add, Real.exp_le_exp]
          nlinarith [mul_le_mul_of_nonneg_right hsmall hB.le]
        _ ≤ _ := mul_le_mul_of_nonneg_left (low y h) (Real.exp_pos _).le
    · rw [vanish y h]
      exact mul_nonneg (Real.exp_pos _).le (mass_nn _ _ _ _)
  have canc (y : Y) :
      (mass μ A L y / mass μ T L (C y)) * mass μ T L (C y) =
        mass μ A L y := by
    by_cases h : ∃ v, A y v
    · have hp := lt_of_lt_of_le (Real.exp_pos _) (low y h)
      exact div_mul_cancel₀ _ hp.ne'
    · simp [vanish y h]
  constructor
  · intro y v
    by_cases ht : T y v
    · simp only [reading, if_pos ht]
      refine ⟨div_nonneg (mass_nn _ _ _ _) (mass_nn _ _ _ _), ?_⟩
      rcases (mass_nn μ T L y).eq_or_lt with hz | hp
      · rw [← hz, div_zero]
        exact (Real.exp_pos _).le
      · apply (div_le_iff₀ hp).mpr
        simpa only [hC y] using small (C y)
    · simp only [reading, if_neg ht]
      exact ⟨le_rfl, (Real.exp_pos _).le⟩
  · intro y
    have eq (v : V) : reading μ A T L C (C y) v * Real.exp (-L (C y) v) =
        (mass μ A L y / mass μ T L (C y)) * weight T L (C y) v := by
      by_cases ht : T (C y) v <;> simp [reading, weight, hC y, ht]
    simp_rw [eq]
    rw [integral_const_mul]
    exact canc y

#print axioms diskPrice
end Disk
