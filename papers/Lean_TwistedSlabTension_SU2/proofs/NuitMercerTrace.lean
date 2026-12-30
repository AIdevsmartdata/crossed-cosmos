import NuitMercerSommes

/-! A continuous Gram factor has Hilbert-Schmidt feature map. Use the
square of Parseval in each of two Hilbert bases to identify the first trace. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Mercer
open MeasureTheory Filter
open scoped Topology InnerProductSpace
set_option maxHeartbeats 600000

variable {X E : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
    [BorelSpace X] [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
    {μ : Measure X} [IsProbabilityMeasure μ]

def moment (φ : X → E) (b : Lp ℝ 2 μ) : E := ∫ x, b x • φ x ∂μ

omit [CompleteSpace E] in
theorem moment_integrable {φ : X → E} (hc : Continuous φ) (b : Lp ℝ 2 μ) :
    Integrable (fun x => b x • φ x) μ :=
  ((Lp.memLp b).integrable (by norm_num)).smul_of_top_left
    (hc.memLp_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))

theorem parseval {F I : Type} [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    (e : HilbertBasis I ℝ F) (x : F) :
    HasSum (fun i => ⟪e i, x⟫_ℝ ^ 2) (⟪x,x⟫_ℝ) := by
  refine (e.hasSum_inner_mul_inner x x).congr_fun fun i => ?_
  rw [real_inner_comm x (e i),sq]

theorem coeff {φ : X → E} (hc : Continuous φ) (v : E) (b : Lp ℝ 2 μ) :
    ⟪v, moment φ b⟫_ℝ = ∫ x, b x * ⟪v, φ x⟫_ℝ ∂μ := by
  unfold moment
  rw [← integral_inner (moment_integrable hc b) v]
  simp only [real_inner_smul_right]

lemma coord_trace {φ : X → E} (hc : Continuous φ) {J : Type}
    (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) (v : E) :
    HasSum (fun j => ⟪v, moment φ (b j)⟫_ℝ ^ 2) (∫ x, ⟪v, φ x⟫_ℝ ^ 2 ∂μ) := by
  let f := fun x => ⟪v, φ x⟫_ℝ
  have hf : Continuous f := continuous_const.inner (𝕜 := ℝ) hc
  have hm : MemLp f 2 μ := hf.memLp_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  let g := hm.toLp f
  have hg : (g : X → ℝ) =ᵐ[μ] f := hm.coeFn_toLp
  have hz : ⟪g,g⟫_ℝ = ∫ x, ⟪v, φ x⟫_ℝ ^ 2 ∂μ := by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [hg] with x hx
    rw [Real.inner_apply,hx,sq]
  rw [← hz]
  refine (parseval b g).congr_fun fun j => ?_
  rw [coeff hc v (b j),L2.inner_def]
  congr 1
  refine integral_congr_ae ?_
  filter_upwards [hg] with x hx
  rw [Real.inner_apply,hx]

theorem moment_trace {φ : X → E} (hc : Continuous φ) {J : Type}
    (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) :
    HasSum (fun j => ⟪moment φ (b j),moment φ (b j)⟫_ℝ) (∫ x, ⟪φ x, φ x⟫_ℝ ∂μ) := by
  obtain ⟨I,e,_⟩ := exists_hilbertBasis ℝ E
  let f := fun i j => ⟪e i, moment φ (b j)⟫_ℝ ^ 2
  exact exchange f (fun _ _ => sq_nonneg _) (fun i => coord_trace hc b (e i))
    (fun j => parseval e (moment φ (b j)))
    (integrate (a := fun i x => ⟪e i, φ x⟫_ℝ ^ 2) μ
      (fun _ => (continuous_const.inner (𝕜 := ℝ) hc).pow 2)
      (hc.inner (𝕜 := ℝ) hc) (fun _ _ => sq_nonneg _) (fun x => parseval e (φ x)))

theorem moment_eigenvalue {φ : X → E} (hc : Continuous φ)
    {K : X → X → ℝ} (hk : ∀ x y, ⟪φ x, φ y⟫_ℝ = K x y)
    (b : Lp ℝ 2 μ) (hn : ‖b‖ = 1) (l : ℝ)
    (he : MassGap.SlabKernelOperator.kernelFun K μ b =ᵐ[μ] fun x => l * b x) :
    ⟪moment φ b,moment φ b⟫_ℝ = l := by
  have hnorm : (∫ x, (b x)^2 ∂μ) = 1 := by
    rw [← MassGap.SlabTransferAdjoint.norm_sq_eq_integral, hn, one_pow]
  calc
    _ = ∫ x, b x * ⟪moment φ b, φ x⟫_ℝ ∂μ := coeff hc _ _
    _ = ∫ x, l * (b x)^2 ∂μ := by
      refine integral_congr_ae ?_
      filter_upwards [he] with x hx
      have hy : ⟪φ x, moment φ b⟫_ℝ = l * b x := by
        rw [coeff hc, ← hx]
        unfold MassGap.SlabKernelOperator.kernelFun
        simp only [hk, mul_comm]
      rw [real_inner_comm (φ x) (moment φ b), hy]
      ring
    _ = l := by rw [integral_const_mul, hnorm, mul_one]

#print axioms moment_trace
#print axioms moment_eigenvalue
end Tension.Mercer
