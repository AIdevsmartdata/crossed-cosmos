import NuitAireCDecore

/-! Composition on an open path. The sum over an intermediate matrix
index is integration for counting measure, without any dimension factor. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
set_option maxRecDepth 3000

variable {X H : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X]
    [TopologicalSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [CompactSpace H] [SecondCountableTopology H] {d n : ℕ}
    {p q : X → H → X → ℝ} {R : H → Mat d} {B : X → Fin d → ℝ}

variable (μ : Measure X) (ν : Measure H)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]


lemma ker_scalar (hp : Cts p) (n : ℕ) (x y : X) :
    ker μ ν n (wt p) x y = pow μ (K ν p) (n+1) x y := by
  induction n generalizing x y with
  | zero => exact ker_base μ ν p x y
  | succ n ih =>
    have e := (laws μ ν).compose (n := n) (m := 0) (wt p) (wt p)
      (good_scalar hp _) (good_scalar hp _) x y
    rw [cat_wt] at e
    rw [pow_add μ (K_cts ν hp) (Nat.succ_pos n) (Nat.succ_pos 0)]
    refine e.trans (integral_congr_ae (Filter.Eventually.of_forall fun z => ?_))
    exact congrArg₂ (· * ·) (ih x z) (ker_base μ ν p z y)

lemma ker_decor_one (q : X → H → X → ℝ) (R : H → Mat d) (i j : Fin d) (x y : X) :
    ker μ ν 0 (decor q R i j) x y = L ν q R (x,i) (y,j) := by
  rw [decor_one]
  exact ker_base μ ν _ x y

lemma count_join (A C : X × Fin d → X × Fin d → ℝ)
    (ha : Continuous (Function.uncurry A)) (hc : Continuous (Function.uncurry C))
    (x y : X × Fin d) :
    (∫ z, A x z * C z y ∂μ.prod Measure.count) =
      ∑ k, ∫ z, A x (z,k) * C (z,k) y ∂μ := by
  have ht : Continuous (fun z => A x z * C z y) :=
    (value ha continuous_const continuous_id).mul (value hc continuous_id continuous_const)
  rw [integral_prod _ (finite _ ht)]
  have he (f : Fin d → ℝ) : (∫ i, f i ∂Measure.count) = ∑ i, f i := by
    simp [integral_fintype]
  simp_rw [he]
  refine integral_finsetSum _ fun i _ => finite _ ?_
  exact ht.comp (continuous_id.prodMk continuous_const)

lemma ker_decor (hq : Cts q) (hR : Continuous R) (n : ℕ) (i j : Fin d) (x y : X) :
    ker μ ν n (decor q R i j) x y = pow (μ.prod Measure.count) (L ν q R) (n+1) (x,i) (y,j) := by
  induction n generalizing i j x y with
  | zero => exact ker_decor_one μ ν q R i j x y
  | succ n ih =>
    have hl := L_cts ν hq hR
    rw [decor_step,ker_sum μ ν _ (fun k => (good_decor hq hR n i k).cat
        (good_decor hq hR 0 k j)),
      pow_add _ hl (Nat.succ_pos n) (Nat.succ_pos 0),
      count_join μ _ _ (pow_continuous _ hl _) (pow_continuous _ hl _)]
    refine Finset.sum_congr rfl fun k _ => ?_
    have e := (laws μ ν).compose (n := n) (m := 0) (decor q R i k) (decor q R k j)
      (good_decor hq hR n i k) (good_decor hq hR 0 k j) x y
    refine e.trans (integral_congr_ae (Filter.Eventually.of_forall fun z => ?_))
    exact congrArg₂ (· * ·) (ih i k x z) (ker_decor_one μ ν q R k j z y)

lemma ker_ends (F : Read X H (n+1)) (B : X → Fin d → ℝ) (i j : Fin d) (x y : X) :
    ker μ ν n (endsValue B i j F) x y = B x i * ker μ ν n F x y * B y j := by
  have h0 (a : Fin n → X) : ends x y a 0 = x := by simp [ends]
  unfold ker endsValue
  simp_rw [h0,ends_last,integral_mul_const,integral_const_mul]

lemma ker_marked (hq : Cts q) (hR : Continuous R) (hB : Continuous B)
    (n : ℕ) (x y : X) :
    ker μ ν n (marked q R B) x y =
      ∑ i, ∑ j, B x i * pow (μ.prod Measure.count) (L ν q R) (n+1) (x,i) (y,j) * B y j := by
  unfold marked
  have hh (i j : Fin d) := good_ends hB (good_decor hq hR n i j) i j
  rw [ker_sum μ ν _ (fun i => good_sum _ (hh i))]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [ker_sum μ ν _ (hh i)]
  simp_rw [ker_ends,ker_decor μ ν hq hR]

lemma ker_traced (hq : Cts q) (hR : Continuous R) (n : ℕ) (x : X) :
    ker μ ν n (traced q R) x x =
      ∑ i, pow (μ.prod Measure.count) (L ν q R) (n+1) (x,i) (x,i) := by
  unfold traced
  rw [ker_sum μ ν _ (fun i => good_decor hq hR n i i)]
  simp_rw [ker_decor μ ν hq hR]

#print axioms ker_marked
#print axioms ker_traced
end Area.Cycle
