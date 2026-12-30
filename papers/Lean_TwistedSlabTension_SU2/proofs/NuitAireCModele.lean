import NuitAireCPuissances
import NuitAireCFermeture

/-! Exact integration of decorated cycles. The matrix indices belong
to the kernel space, the upward links do not. -/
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


lemma integral_product (hp : Cts p) {M : ℕ} (hm : 0 < M) :
    (∫ z, product p z ∂vol μ ν M) = Z μ (K ν p) M := by
  obtain _|n := M
  · omega
  have hg := good_scalar hp (n+1)
  rw [zip_close μ ν _ hg (product p) (fun z => (close_wt p (fun i => (z.1 i,z.2 i))).symm),
    single_cycle μ ν _ hg,Z]
  simp_rw [ker_scalar μ ν hp]

lemma integral_winding (hq : Cts q) (hR : Continuous R) {M : ℕ} (hm : 0 < M) :
    (∫ z, winding q R z ∂vol μ ν M) = Z (μ.prod Measure.count) (L ν q R) M := by
  obtain _|n := M
  · omega
  have hg := good_traced hq hR n
  have ht := pow_continuous (μ.prod Measure.count) (L_cts ν hq hR) (n+1)
  have hc : Continuous (fun x => pow (μ.prod Measure.count) (L ν q R) (n+1) x x) :=
    value ht continuous_id continuous_id
  rw [zip_close μ ν _ hg _ (close_winding q R), single_cycle μ ν _ hg,Z,
    integral_prod _ (finite _ hc)]
  have he (f : Fin d → ℝ) : (∫ i, f i ∂Measure.count) = ∑ i, f i := by
    simp [integral_fintype]
  simp_rw [ker_traced μ ν hq hR,he]

lemma integral_insert (hp : Cts p) (hq : Cts q) (hR : Continuous R) (hB : Continuous B)
    {u M : ℕ} (hu : 0 < u) (hm : u < M) :
    (∫ z, insert p q R B hm z ∂vol μ ν M) = W μ (K ν p) (L ν q R) B u M := by
  obtain _|n := u
  · omega
  obtain ⟨m,rfl⟩ : ∃ m : ℕ, M = n+1+(m+1) := ⟨M-(n+1)-1,by omega⟩
  have hf := good_marked hq hR hB n
  have hg := good_scalar hp (m+1)
  refine (zip_close (n := n+1+m) μ ν _ (hf.cat hg) (insert p q R B hm)
    (close_insert (n := n) (m := m) p q R B)).trans ?_
  refine ((laws μ ν).cycle (n := n) (m := m) _ _ hf hg).trans ?_
  rw [W,Nat.add_sub_cancel_left]
  simp_rw [ker_marked μ ν hq hR hB,ker_scalar μ ν hp]

theorem model [Inv H] (hi : MeasurePreserving Inv.inv ν ν)
    (hp : Cts p) (hq : Cts q) (hR : Continuous R) (hB : Continuous B)
    (hps : ∀ x h y, p y h⁻¹ x = p x h y) (hqs : ∀ x h y, q y h⁻¹ x = q x h y)
    (ht : ∀ h i j, R h⁻¹ i j = R h j i)
    (hb : ∀ x, ∑ i, B x i ^ 2 ≤ 1) {Y E : ℕ → ℝ} {w : ℕ → ℕ → ℝ}
    (hy : ∀ M, 0 < M → Y M = ∫ z, product p z ∂vol μ ν M)
    (hw : ∀ u M, 0 < u → ∀ hm : u < M, w u M = ∫ z, insert p q R B hm z ∂vol μ ν M)
    (he : ∀ M, 0 < M → E M = ∫ z, winding q R z ∂vol μ ν M) :
    Model Y w E := by
  refine ⟨X,inferInstance,inferInstance,inferInstance,inferInstance,inferInstance,inferInstance,
    μ,inferInstance,d,K ν p,L ν q R,B,K_cts ν hp,L_cts ν hq hR,hB,
    K_symm ν hi hp hps,L_symm ν hi hq hR hqs ht,hb,?_,?_,?_⟩
  · exact fun M hm => (hy M hm).trans (integral_product μ ν hp hm)
  · exact fun u M hu hm => (hw u M hu hm).trans (integral_insert μ ν hp hq hR hB hu hm)
  · exact fun M hm => (he M hm).trans (integral_winding μ ν hq hR hm)

#print axioms model
end Area.Cycle
