import NuitMercer
import Interface

/-! Spectral sums for a real marked strip, not necessarily symmetric.
The convolution calculation follows OneBox.kernelFun_iter of
YM.Copies.Spectre with an independent left kernel. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory ChaineHaar MassGap.SlabKernelOperator MassGap.KernelEigen
open scoped InnerProductSpace Topology
set_option maxHeartbeats 600000

variable {X : Type} [MeasurableSpace X] [TopologicalSpace X] [CompactSpace X]
    [BorelSpace X] [SecondCountableTopology X]
    {μ : Measure X} [IsProbabilityMeasure μ] {K P : X → X → ℝ}

def join (μ : Measure X) (R S : X → X → ℝ) :=
  ∫ x, ∫ y, R x y * S x y ∂μ ∂μ

def single (μ : Measure X) (K P : X → X → ℝ) (s : ℕ) :=
  join μ P (Noyau.iter μ K (s-1))

def pair (μ : Measure X) (K P : X → X → ℝ) : ℕ → ℝ
  | 0 => Noyau.hs μ P
  | i+1 => join μ P (Noyau.conv μ P (Noyau.iter μ K i))

def row (P : X → X → ℝ) (b : Lp ℝ 2 μ) := ∫ x, kernelFun P μ b x ^ 2 ∂μ
def diag (P : X → X → ℝ) (b : Lp ℝ 2 μ) := ∫ x, kernelFun P μ b x * b x ∂μ

omit [TopologicalSpace X] [CompactSpace X] [BorelSpace X] [SecondCountableTopology X] in
lemma diag_sq (hp : Noyau.Borne P) (b : Lp ℝ 2 μ) (hn : ‖b‖ = 1) :
    diag P b ^ 2 ≤ row P b := by
  obtain ⟨C,hb⟩ := hp.borne
  have hc : 0 ≤ C := by
    obtain ⟨x⟩ := nonempty_of_isProbabilityMeasure μ
    exact (abs_nonneg _).trans (hb x x)
  let A := kernelCLM P C hp.mes hc hb μ μ
  have ha : (A b : X → ℝ) =ᵐ[μ] kernelFun P μ b := coeFn_kernelCLM P C hp.mes hc hb μ μ b
  have h1 : diag P b = ⟪A b, b⟫_ℝ := by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [ha] with x hx
    rw [Real.inner_apply,hx]
  have h2 : row P b = ‖A b‖ ^ 2 := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    refine integral_congr_ae ?_
    filter_upwards [ha] with x hx
    rw [hx]
  rw [h1,h2,← sq_abs]
  exact pow_le_pow_left₀ (abs_nonneg _) (by simpa only [hn,mul_one] using
    (abs_real_inner_le_norm (A b) b)) _

omit [CompactSpace X] [BorelSpace X] in
lemma conv_eigen (hp : Noyau.Borne P) (hk : Noyau.Borne K) {f : Lp ℝ 2 μ} {l : ℝ}
    (hf : kernelFun K μ f =ᵐ[μ] fun x => l * f x) (i : ℕ) (u : X) :
    kernelFun (Noyau.conv μ P (Noyau.iter μ K i)) μ f u = l^(i+1) * kernelFun P μ f u := by
  have hI : MassGap.KernelPower.Bdd (Noyau.iter μ K i) := by
    rw [iter_eq_kernelPower]
    exact (bdd_of_borne hk).iter i
  obtain ⟨C,hC⟩ := hp.borne
  obtain ⟨D,hD⟩ := hI.bdd
  have hfi : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  have step : ∀ x, kernelFun (Noyau.conv μ P (Noyau.iter μ K i)) μ (f : X → ℝ) x = kernelFun P μ (kernelFun (Noyau.iter μ K i) μ (f : X → ℝ)) x := fun x => by
    change ∫ y, (∫ t, P x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ t, P x t * (∫ y, Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ) ∂μ
    have hint : Integrable (fun p : X × X => P x p.2 * Noyau.iter μ K i p.2 p.1 * (f : X → ℝ) p.1) (μ.prod μ) := by
      have h1 : Integrable (fun p : X × X => (f : X → ℝ) p.1) (μ.prod μ) := hfi.comp_fst μ
      refine h1.bdd_mul (c := C * D) ?_ (Filter.Eventually.of_forall fun p => ?_)
      · exact ((hp.mes.comp (measurable_const.prodMk measurable_snd)).mul (hI.meas.comp measurable_swap)).aestronglyMeasurable
      · rw [Real.norm_eq_abs, abs_mul]
        exact mul_le_mul (hC _ _) (hD _ _) (abs_nonneg _) ((abs_nonneg _).trans (hC x x))
    calc ∫ y, (∫ t, P x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ y, ∫ t, P x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := by
          simp only [integral_mul_const]
      _ = ∫ t, ∫ y, P x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := integral_integral_swap hint
      _ = _ := by simp only [mul_assoc, integral_const_mul]
  
  rw [step u, MassGap.KernelPower.kernelFun_congr (OneBox.kernelFun_iter hk hf i) u]
  unfold kernelFun
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  ring

omit [CompactSpace X] [BorelSpace X] in
lemma single_sum {J : Type} [Countable J] (hp : Noyau.Borne P) (hk : Noyau.Borne K)
    (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) (l : J → ℝ)
    (hf : ∀ j, kernelFun K μ (b j) =ᵐ[μ] fun x => l j * b j x)
    (s : ℕ) (hs : 1 ≤ s) :
    HasSum (fun j => diag P (b j) * l j ^ s) (single μ K P s) := by
  obtain ⟨i,rfl⟩ := Nat.exists_eq_add_of_le' hs
  have hi : Noyau.Borne (Noyau.iter μ K i) := by
    have h := (bdd_of_borne hk).iter (μ := μ) i
    rw [← iter_eq_kernelPower] at h
    exact ⟨h.meas,h.bdd⟩
  unfold single
  rw [Nat.add_sub_cancel]
  refine (OneBox.hasSum_product hp hi b).congr_fun fun j => ?_
  unfold diag
  rw [← integral_mul_const]
  refine integral_congr_ae ?_
  filter_upwards [OneBox.kernelFun_iter hk (hf j) i] with x hx
  rw [hx]
  ring

omit [CompactSpace X] [BorelSpace X] in
lemma pair_sum {J : Type} [Countable J] (hp : Noyau.Borne P) (hk : Noyau.Borne K)
    (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) (l : J → ℝ)
    (hf : ∀ j, kernelFun K μ (b j) =ᵐ[μ] fun x => l j * b j x)
    (s : ℕ) :
    HasSum (fun j => row P (b j) * l j ^ s) (pair μ K P s) := by
  cases s with
  | zero =>
    simpa only [pow_zero,mul_one,row,pair] using OneBox.hasSum_hs hp b
  | succ i =>
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ K i) := by
      rw [iter_eq_kernelPower]
      exact (bdd_of_borne hk).iter i
    have h := (bdd_of_borne hp).conv (μ := μ) hI
    have hS : Noyau.Borne (Noyau.conv μ P (Noyau.iter μ K i)) := ⟨h.meas,h.bdd⟩
    refine (OneBox.hasSum_product hp hS b).congr_fun fun j => ?_
    unfold row
    rw [← integral_mul_const]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    dsimp only
    rw [conv_eigen hp hk (hf j)]
    ring

#print axioms single_sum
#print axioms pair_sum
end Tension.Strip
