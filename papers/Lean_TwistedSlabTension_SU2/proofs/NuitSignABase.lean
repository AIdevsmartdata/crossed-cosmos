import NuitSignA
import NuitMercer

/-! Spectral inequality on the actual real L² space, with the coefficient
at the leading vector kept, and a bound on the entire complement. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabKernelOperator
open scoped InnerProductSpace
set_option maxHeartbeats 600000

variable {E I : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

lemma sector_bound (b : HilbertBasis I ℝ E) (A : E →L[ℝ] E) (hs : A.IsSymmetric)
    {l : I → ℝ} (he : ∀ i, A (b i) = l i • b i) {j : I} {r : ℝ}
    (ht : ∀ i, i ≠ j → l i ≤ l j * r) {f : E} (hn : ‖f‖ = 1) :
    ⟪A f,f⟫_ℝ ≤ l j * (⟪f,b j⟫_ℝ ^ 2 + r * (1 - ⟪f,b j⟫_ℝ ^ 2)) := by
  classical
  have hh (i : I) : ⟪A f,b i⟫_ℝ * ⟪b i,f⟫_ℝ = l i * ⟪f,b i⟫_ℝ ^ 2 := by
    have heq : ⟪A f,b i⟫_ℝ = ⟪f,A (b i)⟫_ℝ := hs _ _
    rw [heq,he,real_inner_smul_right,real_inner_comm (b i) f]
    ring
  have h : HasSum (fun i => l i * ⟪f,b i⟫_ℝ ^ 2) ⟪A f,f⟫_ℝ :=
    (b.hasSum_inner_mul_inner (A f) f).congr_fun fun i => (hh i).symm
  have g : HasSum (fun i => ⟪f,b i⟫_ℝ ^ 2) 1 := by
    simpa only [real_inner_comm _ f,real_inner_self_eq_norm_sq,hn,one_pow]
      using Mercer.parseval b f
  have h1 := hasSum_ite_sub_hasSum h j
  have h2 := (hasSum_ite_sub_hasSum g j).mul_left (l j * r)
  have hc := hasSum_le (fun i => ?_) h1 h2
  · linarith only [hc]
  · by_cases hi : i = j
    · simp [hi]
    · simp only [if_neg hi]
      exact mul_le_mul_of_nonneg_right (ht i hi) (sq_nonneg _)

variable {X : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
  [BorelSpace X] [SecondCountableTopology X] {μ : Measure X} [IsProbabilityMeasure μ]

def Head (K : X → X → ℝ) (μ : Measure X) [IsProbabilityMeasure μ] (a r : ℝ) (v : Lp ℝ 2 μ) : Prop :=
  ‖v‖ = 1 ∧ (kernelFun K μ v =ᵐ[μ] fun x => a * v x) ∧
  ∀ C (hc : Measurable (Function.uncurry K)) (hC : 0 ≤ C) (hK : ∀ x y, |K x y| ≤ C)
    (f : Lp ℝ 2 μ), ‖f‖ = 1 →
    ⟪kernelCLM K C hc hC hK μ μ f,f⟫_ℝ ≤ a * (⟪f,v⟫_ℝ^2 + r * (1 - ⟪f,v⟫_ℝ^2))

theorem head_of_moments (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ}
    (hc : Continuous (Function.uncurry K)) (hs : ∀ x y, K x y = K y x)
    (hp : YM.Analysis.NNKernel (fun x y => (K x y : ℂ)))
    {M : ℕ} (hm : 1 ≤ M) {S : Sector}
    (hy : ∀ t, 1 ≤ t → ChaineHaar.Noyau.cyc μ K t = S.Y M t)
    {r : ℝ} (hr : 0 ≤ r) (ht : S.r M M ≤ r ^ M) :
    ∃ v, Head K μ (S.top M) r v := by
  obtain ⟨I,b,l,hl,he,h⟩ := Mercer.spectrum μ hc hs hp
  obtain ⟨j,hj,hj'⟩ := leading_separated hm hl (fun t h' => (hy t h') ▸ h t h') hr ht
  refine ⟨b j,b.orthonormal.1 _,by rw [← hj]; exact he j,?_⟩
  intro C hc' hC hK f hf
  let A := kernelCLM K C hc' hC hK μ μ
  have hA : A.IsSymmetric :=
    (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C hc' hC hK μ hs).isSymmetric
  have hv (i : I) : A (b i) = l i • b i := by
    apply Lp.ext
    filter_upwards [coeFn_kernelCLM K C hc' hC hK μ μ (b i),he i,
      Lp.coeFn_smul (l i) (b i)] with x h1 h2 h3
    rw [h1,h2,h3]
    rfl
  rw [← hj] at hj' ⊢
  exact sector_bound b A hA hv hj' hf

#print axioms head_of_moments
end Tension.Detect
