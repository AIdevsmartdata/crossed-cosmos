import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

set_option autoImplicit false
namespace Tension
open MeasureTheory Set

variable {α β : Type*} [MeasurableSpace α] [MeasurableSpace β]
  {μ : Measure α} {ν : Measure β}
  {qIn : α → ℝ} {qOut rOut : β → ℝ}
  {G S : Set α} {G' S' : Set β} {eps eta : ℝ}

/-- The two one-step bounds used by gasLog. The logarithm is tested only on
good outputs in the sector. The full push and the restricted push are distinct. -/
theorem gasMeasure
    (hG' : MeasurableSet G') (hS' : MeasurableSet S')
    (hq : Integrable qOut ν) (hr : Integrable rOut ν) (hr0 : ∀ y, 0 ≤ rOut y)
    (hlog : ∀ y ∈ G' ∩ S', 0 < qOut y ∧ 0 < rOut y ∧
      |Real.log (qOut y / rOut y)| ≤ eta)
    (hretain : (1 - eps) * (∫ x in S, qIn x ∂μ) ≤ ∫ y in S', qOut y ∂ν)
    (hleak : (∫ y in S', rOut y ∂ν) ≤
      (∫ x in G ∩ S, qIn x ∂μ) + eps * ∫ x in G, qIn x ∂μ) :
    (1 - eps) * (∫ x in S, qIn x ∂μ) ≤ (∫ y in S', qOut y ∂ν) ∧
    (∫ y in G' ∩ S', qOut y ∂ν) ≤ Real.exp eta *
      ((∫ x in G ∩ S, qIn x ∂μ) + eps * ∫ x in G, qIn x ∂μ) := by
  refine ⟨hretain, ?_⟩
  have hsub : (∫ y in G' ∩ S', rOut y ∂ν) ≤ ∫ y in S', rOut y ∂ν :=
    setIntegral_mono_set hr.integrableOn (ae_of_all _ hr0)
      (Filter.Eventually.of_forall fun _ hy => hy.2)
  refine le_trans ?_ (mul_le_mul_of_nonneg_left (hsub.trans hleak) (Real.exp_pos eta).le)
  rw [← integral_const_mul]
  refine setIntegral_mono_on hq.integrableOn (hr.const_mul _).integrableOn
    (hG'.inter hS') fun y hy => ?_
  obtain ⟨hqy, hry, h⟩ := hlog y hy
  have hu := Real.exp_le_exp.mpr (abs_le.mp h).2
  rw [Real.exp_log (div_pos hqy hry)] at hu
  exact (div_le_iff₀ hry).mp hu

/-- Derive retention and leakage for a normalized nonnegative kernel.
The second push integrates over G, so no estimate on inflow from bad
inputs outside S is needed. -/
theorem gasMeasureKernel [SigmaFinite μ] [SigmaFinite ν] (K : α → β → ℝ)
    (hG : MeasurableSet G) (hS : MeasurableSet S) (hS' : MeasurableSet S')
    (hq : Integrable qIn μ) (hq0 : ∀ x, 0 ≤ qIn x) (he : 0 ≤ eps)
    (hK : ∀ x, Integrable (K x) ν) (hK0 : ∀ x y, 0 ≤ K x y)
    (hnorm : ∀ x, (∫ y, K x y ∂ν) = 1)
    (hprod : Integrable (fun p : α × β => K p.1 p.2 * qIn p.1) (μ.prod ν))
    (hfull : qOut = fun y => ∫ x, K x y * qIn x ∂μ)
    (hrest : rOut = fun y => ∫ x in G, K x y * qIn x ∂μ)
    (hout : ∀ x ∈ S, (∫ y in S'ᶜ, K x y ∂ν) ≤ eps)
    (hin : ∀ x ∈ G \ S, (∫ y in S', K x y ∂ν) ≤ eps) :
    (1 - eps) * (∫ x in S, qIn x ∂μ) ≤ (∫ y in S', qOut y ∂ν) ∧
    (∫ y in S', rOut y ∂ν) ≤
      (∫ x in G ∩ S, qIn x ∂μ) + eps * ∫ x in G, qIn x ∂μ := by
  have hsplit (x : α) :
      (∫ y in S', K x y ∂ν) + (∫ y in S'ᶜ, K x y ∂ν) = 1 := by
    rw [integral_add_compl hS' (hK x), hnorm]
  have hi : Integrable (fun p : α × β => K p.1 p.2 * qIn p.1)
      (μ.prod (ν.restrict S')) :=
    hprod.mono_measure (Measure.prod_mono le_rfl Measure.restrict_le_self)
  have hiG : Integrable (fun p : α × β => K p.1 p.2 * qIn p.1)
      ((μ.restrict G).prod (ν.restrict S')) :=
    hi.mono_measure (Measure.prod_mono Measure.restrict_le_self le_rfl)
  constructor
  · rw [hfull, ← integral_integral_swap (μ := μ) (ν := ν.restrict S')
      (f := fun x y => K x y * qIn x) hi, ← integral_indicator hS, ← integral_const_mul]
    refine integral_mono ((hq.indicator hS).const_mul _) hi.integral_prod_left fun x => ?_
    change (1 - eps) * S.indicator qIn x ≤ ∫ y in S', K x y * qIn x ∂ν
    rw [integral_mul_const]
    by_cases hx : x ∈ S
    · rw [indicator_of_mem hx]
      exact mul_le_mul_of_nonneg_right (by linarith only [hsplit x, hout x hx]) (hq0 x)
    · rw [indicator_of_notMem hx, mul_zero]
      exact mul_nonneg (integral_nonneg (hK0 x)) (hq0 x)
  · have hcut : (∫ x in G, S.indicator qIn x ∂μ) = ∫ x in G ∩ S, qIn x ∂μ := by
      rw [integral_indicator hS, Measure.restrict_restrict hS, inter_comm]
    rw [hrest, ← integral_integral_swap (μ := μ.restrict G) (ν := ν.restrict S')
      (f := fun x y => K x y * qIn x) hiG, ← hcut, ← integral_const_mul,
      ← integral_add (hq.indicator hS).integrableOn (hq.const_mul eps).integrableOn]
    refine setIntegral_mono_on hiG.integral_prod_left
      ((hq.indicator hS).add (hq.const_mul eps)).integrableOn hG fun x hx => ?_
    change (∫ y in S', K x y * qIn x ∂ν) ≤ S.indicator qIn x + eps * qIn x
    rw [integral_mul_const]
    by_cases hs : x ∈ S
    · rw [indicator_of_mem hs]
      have hc : 0 ≤ ∫ y in S'ᶜ, K x y ∂ν := integral_nonneg (hK0 x)
      have hle : (∫ y in S', K x y ∂ν) ≤ 1 := by linarith only [hsplit x, hc]
      exact (mul_le_of_le_one_left (hq0 x) hle).trans
        (le_add_of_nonneg_right (mul_nonneg he (hq0 x)))
    · rw [indicator_of_notMem hs, zero_add]
      exact mul_le_mul_of_nonneg_right (hin x ⟨hx, hs⟩) (hq0 x)

#print axioms gasMeasure
#print axioms gasMeasureKernel

end Tension
