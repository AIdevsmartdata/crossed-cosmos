import NuitMercerTrace

/-! Spectral expansion including the first moment for continuous real
kernels of positive type. Use the public Gram construction and the compact
kernel spectral theorem in YM.Copies.Spectre. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Mercer
open MeasureTheory Filter ChaineHaar PlanLean2
open MassGap.SlabKernelOperator MassGap.KernelEigen
open scoped Topology InnerProductSpace
set_option maxHeartbeats 600000

variable {X : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
    [BorelSpace X] [SecondCountableTopology X]

theorem plant_cont {K : X → X → ℝ} (hc : Continuous (Function.uncurry K))
    (G : YM.Kernel.Gram (fun x y => (K x y : ℂ))) :
    Continuous G.plant := by
  letI : InnerProductSpace ℝ G.H.space := InnerProductSpace.rclikeToReal ℂ G.H.space
  have hg (x y) : ⟪G.plant x,G.plant y⟫_ℝ = K x y := by
    rw [real_inner_eq_re_inner ℂ, G.measure, RCLike.re_to_complex, Complex.ofReal_re]
  have hnorm (x y) : dist (G.plant x) (G.plant y) =
      Real.sqrt (K x x - 2 * K x y + K y y) := by
    rw [dist_eq_norm, ← Real.sqrt_sq (norm_nonneg _),norm_sub_sq_real,
      ← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq,hg,hg,hg]
  rw [continuous_iff_continuousAt]
  intro y
  rw [ContinuousAt,tendsto_iff_dist_tendsto_zero]
  have hh : Continuous fun x => dist (G.plant x) (G.plant y) := by
    simp only [hnorm]
    have h1 : Continuous (fun x => K x x) := hc.comp (f := fun x => (x,x))
      (continuous_id.prodMk continuous_id)
    have h2 : Continuous (fun x => K x y) := hc.comp (f := fun x => (x,y))
      (continuous_id.prodMk continuous_const)
    exact ((h1.sub (continuous_const.mul h2)).add continuous_const).sqrt
  simpa only [dist_self] using hh.tendsto y

theorem spectrum (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ}
    (hc : Continuous (Function.uncurry K)) (hs : ∀ x y, K x y = K y x)
    (hp : YM.Analysis.NNKernel (fun x y => (K x y : ℂ))) :
    ∃ (I : Type) (b : HilbertBasis I ℝ (Lp ℝ 2 μ)) (l : I → ℝ), (∀ i, 0 ≤ l i) ∧
      (∀ i, kernelFun K μ (b i) =ᵐ[μ] fun x => l i * b i x) ∧
      ∀ a, 1 ≤ a → HasSum (fun i => (l i) ^ a) (Noyau.cyc μ K a) := by
  haveI : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨G⟩ := YM.Kernel.host hp
  letI : InnerProductSpace ℝ G.H.space := InnerProductSpace.rclikeToReal ℂ G.H.space
  have hg (x y) : ⟪G.plant x,G.plant y⟫_ℝ = K x y := by
    rw [real_inner_eq_re_inner ℂ, G.measure, RCLike.re_to_complex, Complex.ofReal_re]
  have hφ := plant_cont hc G
  obtain ⟨C,hC,hb⟩ := OneBox.exists_bound hc
  obtain ⟨I,b,l,he,h⟩ := OneBox.exists_spectrum (μ := μ) hc hC hb hs
  have hf (i) : kernelFun K μ (b i) =ᵐ[μ] fun x => l i * b i x := by
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC hb μ μ (b i),
      Lp.coeFn_smul (l i) (b i)] with x h1 h2
    rw [← h1, he i, h2]
    rfl
  have hm (i) := moment_eigenvalue hφ hg (b i) (b.orthonormal.1 i) (l i) (hf i)
  refine ⟨I,b,l,fun i => ?_,hf,fun a ha => ?_⟩
  · rw [← hm i,real_inner_self_eq_norm_sq]
    exact sq_nonneg _
  by_cases ha' : 2 ≤ a
  · exact h a ha'
  have ha1 : a = 1 := by omega
  subst a
  have hK : Noyau.Borne K := ⟨hc.measurable,C,hb⟩
  have heq : Noyau.cyc μ K 1 = ∫ x, K x x ∂μ := by
    have e0 : traceTordue μ K id 1 = Noyau.cyc μ K 1 := traceTordue_id μ K 1
    rw [← e0]
    exact Haar3.Aire.Flux.cyc_tordu μ hK measurable_id 0
  rw [heq]
  simpa only [pow_one, hm, hg] using moment_trace hφ b

#print axioms spectrum
end Tension.Mercer
