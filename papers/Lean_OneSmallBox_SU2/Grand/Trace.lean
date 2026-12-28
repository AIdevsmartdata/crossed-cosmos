/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.PowerSums
import D4.M05_Impair

/-!
# Continuous symmetric kernels on a compact space: eigenvectors and traces

For a continuous symmetric kernel `K` on a compact space with a probability measure, the integral operator on the real `L²` has a Hilbert basis of eigenvectors, and
the traces of its powers `K ^ a`, `a ≥ 2`, are the sums of the powers of its eigenvalues. The spectral theorem for compact self-adjoint operators is in Mathlib. The definitions of `cyc`, `iter`, `hs` and of
the operator `kernelCLM` are those of the package `D4` (`D4.ChaineHaar.Noyau`, `D4.MassGap.SlabKernelOperator`). This file repeats `test3d/OneBox/KernelTrace.lean`,
which states the same for the definitions of `Haar3.lean`.
-/

noncomputable section

namespace Grand

open OneBox D4
open MeasureTheory D4.ChaineHaar D4.MassGap.SlabKernelOperator D4.MassGap.KernelEigen

/-! ## Hilbert bases of eigenvectors -/

section Hilbert

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- A vector orthogonal to a Hilbert basis is zero. -/
theorem eq_zero_of_basis {J : Type*} (b : HilbertBasis J ℝ E) {v : E} (h : ∀ j, inner ℝ (b j) v = 0) : v = 0 := by
  have h1 := b.hasSum_inner_mul_inner v v
  simp only [h, mul_zero] at h1
  exact inner_self_eq_zero.1 (h1.unique hasSum_zero)

/-- A compact symmetric operator has a Hilbert basis of eigenvectors. -/
theorem exists_eigenbasis [CompleteSpace E] (T : E →L[ℝ] E) (hc : IsCompactOperator T) (hs : (T : E →ₗ[ℝ] E).IsSymmetric) :
    ∃ (J : Type) (b : HilbertBasis J ℝ E) (l : J → ℝ), ∀ j, T (b j) = l j • b j := by
  have hbot := ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hc hs
  have hcl : ∀ m : ℝ, IsClosed ((Module.End.eigenspace (T : E →ₗ[ℝ] E) m : Submodule ℝ E) : Set E) := fun m => by
    have : ((Module.End.eigenspace (T : E →ₗ[ℝ] E) m : Submodule ℝ E) : Set E) = {v | T v = m • v} := by
      ext v; simp
    rw [this]
    exact isClosed_eq T.continuous (continuous_const_smul m)
  have hcomp : ∀ m : ℝ, CompleteSpace (Module.End.eigenspace (T : E →ₗ[ℝ] E) m) := fun m => (hcl m).completeSpace_coe
  choose w B hB using fun m : ℝ => exists_hilbertBasis ℝ (Module.End.eigenspace (T : E →ₗ[ℝ] E) m)
  have ho := hs.orthogonalFamily_eigenspaces.orthonormal_sigma_orthonormal (v_family := fun m => B m) fun m => (B m).orthonormal
  refine ⟨Σ m : ℝ, w m, HilbertBasis.mkOfOrthogonalEqBot ho ?_, fun a => a.1, fun a => ?_⟩
  · rw [Submodule.eq_bot_iff]
    intro v hv
    have hv' : ∀ a : Σ m : ℝ, w m, inner ℝ ((B a.1 a.2 : Module.End.eigenspace (T : E →ₗ[ℝ] E) a.1) : E) v = 0 := fun a =>
      (Submodule.mem_orthogonal _ v).1 hv _ (Submodule.subset_span ⟨a, rfl⟩)
    have hall : v ∈ (⨆ m, Module.End.eigenspace (T : E →ₗ[ℝ] E) m)ᗮ := by
      rw [Submodule.mem_orthogonal]
      intro u hu
      refine Submodule.iSup_induction _ (motive := fun u => inner ℝ u v = 0) hu (fun m x hx => ?_) (inner_zero_left _) fun x y hx hy => by rw [inner_add_left, hx, hy, add_zero]
      -- `v` is orthogonal to the eigenspace: its projection is orthogonal to a Hilbert basis
      have p0 : (Module.End.eigenspace (T : E →ₗ[ℝ] E) m).orthogonalProjectionOnto v = 0 := by
        exact eq_zero_of_basis (B m) fun j => (Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left _ v).trans (hv' ⟨m, j⟩)
      have := Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left (K := Module.End.eigenspace (T : E →ₗ[ℝ] E) m) ⟨x, hx⟩ v
      rw [← this, p0, inner_zero_right]
    rw [hbot] at hall
    exact (Submodule.mem_bot ℝ).1 hall
  · rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
    exact Module.End.mem_eigenspace_iff.1 (B a.1 a.2).2

/-- A Hilbert basis of a separable space is countable. -/
theorem countable_basis {J : Type*} (b : HilbertBasis J ℝ E) [TopologicalSpace.SeparableSpace E] : Countable J := by
  refine Pairwise.countable_of_isOpen_disjoint (s := fun j => Metric.ball (b j) (1 / 2)) (fun i j hij => ?_) (fun _ => Metric.isOpen_ball) fun j => ⟨b j, Metric.mem_ball_self (by norm_num)⟩
  refine Metric.ball_disjoint_ball ?_
  have h1 : ‖b i - b j‖ ^ 2 = 2 := by
    rw [@norm_sub_sq_real, b.orthonormal.2 hij, b.orthonormal.1 i, b.orthonormal.1 j]
    norm_num
  rw [dist_eq_norm]
  nlinarith [norm_nonneg (b i - b j)]

end Hilbert

/-! ## The operator of a continuous kernel -/

section Kernel

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ} (hc : Continuous (Function.uncurry K)) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C)

include hc in
/-- The integral operator of a continuous kernel on a compact space is compact (Arzelà–Ascoli). The proof adapts `MassGap.KernelEigen.exists_subseq` (Entroptics Mass Gap, I. J. Sessford, v0.4.3, Apache-2.0;
see `NOTICE`). -/
theorem kernel_compact : IsCompactOperator (kernelCLM K C (kmeas hc) hC0 hCb μ μ) := by
  rw [isCompactOperator_iff_exists_mem_nhds_image_subset_compact]
  set G : Lp ℝ 2 μ → BoundedContinuousFunction X ℝ := fun f => imgBCF hc hC0 hCb f with hG
  set A : Set (BoundedContinuousFunction X ℝ) := G '' Metric.closedBall 0 1 with hA
  have hin : ∀ (g : BoundedContinuousFunction X ℝ) (x : X), g ∈ A → g x ∈ Set.Icc (-C) C := by
    rintro g x ⟨f, hf, rfl⟩
    have h1 := abs_kernelFun_le (kmeas hc) hC0 hCb f x
    have h2 : ‖f‖ ≤ 1 := by simpa using hf
    exact abs_le.1 (h1.trans (by nlinarith [norm_nonneg f]))
  have heq : Equicontinuous fun g : A => ⇑(g : BoundedContinuousFunction X ℝ) := by
    intro x₀
    rw [Metric.equicontinuousAt_iff_right]
    intro ε hε
    filter_upwards [modulus hc (ε := ε / 2) (by positivity) x₀] with x hx
    rintro ⟨g, f, hf, rfl⟩
    have h1 := kernelFun_sub_le (μ := μ) hc hCb (by positivity) f hx
    have h2 : ‖f‖ ≤ 1 := by simpa using hf
    change dist (kernelFun K μ (f : X → ℝ) x₀) (kernelFun K μ (f : X → ℝ) x) < ε
    rw [Real.dist_eq, abs_sub_comm]
    nlinarith [norm_nonneg f]
  have hcpt := BoundedContinuousFunction.arzela_ascoli (Set.Icc (-C) C) isCompact_Icc A hin heq
  refine ⟨Metric.closedBall 0 1, Metric.closedBall_mem_nhds 0 one_pos, _, hcpt.image (BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ).continuous, ?_⟩
  rintro _ ⟨f, hf, rfl⟩
  exact ⟨G f, subset_closure ⟨f, hf, rfl⟩, toLp_imgBCF hc hC0 hCb f⟩

omit [CompactSpace X] [BorelSpace X] in
/-- Its powers are the operators of the iterated kernels, at the level of functions: on an eigenvector `f` with the eigenvalue `l`, the iterated kernel gives `l ^ (i + 1) f`. -/
theorem kernelFun_iter (hk : Noyau.Borne K) {f : Lp ℝ 2 μ} {l : ℝ} (hf : kernelFun K μ (f : X → ℝ) =ᵐ[μ] fun x => l * (f : X → ℝ) x) (i : ℕ) :
    kernelFun (Noyau.iter μ K i) μ (f : X → ℝ) =ᵐ[μ] fun x => l ^ (i + 1) * (f : X → ℝ) x := by
  induction i with
  | zero =>
    change kernelFun K μ (f : X → ℝ) =ᵐ[μ] _
    simpa using hf
  | succ i ih =>
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ K i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
    obtain ⟨C, hC⟩ := hk.borne
    obtain ⟨D, hD⟩ := hI.bdd
    have hfi : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
    have step : ∀ x, kernelFun (Noyau.iter μ K (i + 1)) μ (f : X → ℝ) x = kernelFun K μ (kernelFun (Noyau.iter μ K i) μ (f : X → ℝ)) x := fun x => by
      change ∫ y, (∫ t, K x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ t, K x t * (∫ y, Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ) ∂μ
      have hint : Integrable (fun p : X × X => K x p.2 * Noyau.iter μ K i p.2 p.1 * (f : X → ℝ) p.1) (μ.prod μ) := by
        have h1 : Integrable (fun p : X × X => (f : X → ℝ) p.1) (μ.prod μ) := hfi.comp_fst μ
        refine h1.bdd_mul (c := C * D) ?_ (Filter.Eventually.of_forall fun p => ?_)
        · exact ((hk.mes.comp (measurable_const.prodMk measurable_snd)).mul (hI.meas.comp measurable_swap)).aestronglyMeasurable
        · rw [Real.norm_eq_abs, abs_mul]
          exact mul_le_mul (hC _ _) (hD _ _) (abs_nonneg _) ((abs_nonneg _).trans (hC x x))
      calc ∫ y, (∫ t, K x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ y, ∫ t, K x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := by
            simp only [integral_mul_const]
        _ = ∫ t, ∫ y, K x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := integral_integral_swap hint
        _ = _ := by simp only [mul_assoc, integral_const_mul]
    have e1 : kernelFun (Noyau.iter μ K (i + 1)) μ (f : X → ℝ) = fun x => l ^ (i + 1) * kernelFun K μ (f : X → ℝ) x := by
      funext x
      rw [step x, MassGap.KernelPower.kernelFun_congr ih x]
      unfold kernelFun
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
      ring
    rw [e1]
    filter_upwards [hf] with x hx
    rw [hx]
    ring

omit [CompactSpace X] [BorelSpace X] in
/-- The square of the norm of a kernel in `L²(μ ⊗ μ)` is the sum of the squares of the norms of the images of a Hilbert basis. -/
theorem hasSum_hs {R : X → X → ℝ} (hR : Noyau.Borne R) {J : Type} [Countable J] (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) :
    HasSum (fun j => ∫ x, kernelFun R μ (b j : X → ℝ) x ^ 2 ∂μ) (Noyau.hs μ R) := by
  obtain ⟨D₀, hD₀⟩ := hR.borne
  obtain ⟨D, hD0, hD⟩ : ∃ D : ℝ, 0 ≤ D ∧ ∀ x y, |R x y| ≤ D := ⟨max D₀ 0, le_max_right _ _, fun x y => (hD₀ x y).trans (le_max_left _ _)⟩
  -- Parseval for each row
  have row : ∀ x, HasSum (fun j => kernelFun R μ (b j : X → ℝ) x ^ 2) (∫ y, R x y ^ 2 ∂μ) := fun x => by
    have hm : MemLp (R x) 2 μ := memLp_row hR.mes hD μ x
    have h1 := b.hasSum_inner_mul_inner (hm.toLp (R x)) (hm.toLp (R x))
    have h2 : ∀ g : Lp ℝ 2 μ, inner ℝ (hm.toLp (R x)) g = kernelFun R μ (g : X → ℝ) x := fun g => by
      rw [L2.inner_def]
      unfold kernelFun
      refine integral_congr_ae ?_
      filter_upwards [hm.coeFn_toLp] with y hy
      rw [hy]
      simp [mul_comm]
    have h3 : inner ℝ (hm.toLp (R x)) (hm.toLp (R x)) = ∫ y, R x y ^ 2 ∂μ := by
      rw [h2]
      unfold kernelFun
      refine integral_congr_ae ?_
      filter_upwards [hm.coeFn_toLp] with y hy
      rw [hy, pow_two]
    rw [h3] at h1
    refine h1.congr_fun fun j => ?_
    have e1 := h2 (b j)
    have e2 : inner ℝ (b j) (hm.toLp (R x)) = kernelFun R μ (b j : X → ℝ) x := (real_inner_comm _ _).trans e1
    rw [e1, e2, pow_two]
  have hmeas : ∀ j, StronglyMeasurable (kernelFun R μ (b j : X → ℝ)) := fun j => stronglyMeasurable_kernelFun hR.mes (b j)
  have hbd : ∀ j x, |kernelFun R μ (b j : X → ℝ) x| ≤ D := fun j x => by
    have := abs_kernelFun_le hR.mes hD0 hD (b j) x
    rwa [b.orthonormal.1 j, mul_one] at this
  have hint : ∀ j, Integrable (fun x => kernelFun R μ (b j : X → ℝ) x ^ 2) μ := fun j =>
    MassGap.KernelPower.integrable_of_bdd ((hmeas j).measurable.pow_const 2) (C := D ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hbd j x) 2
  have hrow : Integrable (fun x => ∫ y, R x y ^ 2 ∂μ) μ := by
    refine MassGap.KernelPower.integrable_of_bdd (MassGap.KernelPower.measurable_integral_right (F := fun x y => R x y ^ 2) (hR.mes.pow_const 2)) (C := D ^ 2) fun x => ?_
    exact MassGap.KernelPower.abs_integral_le fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hD x y) 2
  have hsm : Summable fun j => ∫ x, ‖kernelFun R μ (b j : X → ℝ) x ^ 2‖ ∂μ := by
    refine summable_of_sum_le (c := ∫ x, ∫ y, R x y ^ 2 ∂μ ∂μ) (fun j => integral_nonneg fun x => norm_nonneg _) fun s => ?_
    have e : ∀ j x, ‖kernelFun R μ (b j : X → ℝ) x ^ 2‖ = kernelFun R μ (b j : X → ℝ) x ^ 2 := fun j x => by rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    simp only [e]
    rw [← integral_finsetSum s fun j _ => hint j]
    exact integral_mono (integrable_finsetSum s fun j _ => hint j) hrow fun x => sum_le_hasSum s (fun j _ => sq_nonneg _) (row x)
  have h := hasSum_integral_of_summable_integral_norm hint hsm
  have e : (∫ x, ∑' j, kernelFun R μ (b j : X → ℝ) x ^ 2 ∂μ) = Noyau.hs μ R := by
    unfold Noyau.hs
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    exact (row x).tsum_eq
  rwa [e] at h

omit [CompactSpace X] [BorelSpace X] in
/-- The scalar product of two kernels in `L²(μ ⊗ μ)`, by polarisation. -/
theorem hasSum_product {R S : X → X → ℝ} (hR : Noyau.Borne R) (hS : Noyau.Borne S) {J : Type} [Countable J] (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) :
    HasSum (fun j => ∫ x, kernelFun R μ (b j : X → ℝ) x * kernelFun S μ (b j : X → ℝ) x ∂μ) (∫ x, ∫ y, R x y * S x y ∂μ ∂μ) := by
  obtain ⟨A, hA⟩ := hR.borne
  obtain ⟨B, hB⟩ := hS.borne
  have hadd : Noyau.Borne fun x y => R x y + S x y := ⟨hR.mes.add hS.mes, A + B, fun x y => (abs_add_le _ _).trans (add_le_add (hA x y) (hB x y))⟩
  have hsub : Noyau.Borne fun x y => R x y - S x y := ⟨hR.mes.sub hS.mes, A + B, fun x y => (abs_sub _ _).trans (add_le_add (hA x y) (hB x y))⟩
  have h := ((hasSum_hs hadd b).sub (hasSum_hs hsub b)).mul_left (1 / 4 : ℝ)
  -- bounded measurable functions
  have ib : ∀ {T : X → X → ℝ}, Noyau.Borne T → ∀ x, Integrable (fun y => T x y) μ := fun {T} hT x => by
    obtain ⟨C, hC⟩ := hT.borne
    exact MassGap.KernelPower.integrable_of_bdd (hT.mes.comp (measurable_const.prodMk measurable_id)) (hC x)
  have fb : ∀ {T : X → X → ℝ}, Noyau.Borne T → ∀ j, Measurable (kernelFun T μ (b j : X → ℝ)) ∧ ∃ C : ℝ, ∀ x, |kernelFun T μ (b j : X → ℝ) x| ≤ C := fun {T} hT j => by
    obtain ⟨C, hC⟩ := hT.borne
    obtain ⟨D, hD0, hD⟩ : ∃ D : ℝ, 0 ≤ D ∧ ∀ x y, |T x y| ≤ D := ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩
    exact ⟨(stronglyMeasurable_kernelFun hT.mes (b j)).measurable, _, abs_kernelFun_le hT.mes hD0 hD (b j)⟩
  have lin : ∀ j x, kernelFun (fun x y => R x y + S x y) μ (b j : X → ℝ) x = kernelFun R μ (b j : X → ℝ) x + kernelFun S μ (b j : X → ℝ) x ∧
      kernelFun (fun x y => R x y - S x y) μ (b j : X → ℝ) x = kernelFun R μ (b j : X → ℝ) x - kernelFun S μ (b j : X → ℝ) x := fun j x => by
    have hi : Integrable (b j : X → ℝ) μ := (Lp.memLp (b j)).integrable one_le_two
    have h1 := integrable_row_mul hR.mes hA hi x
    have h2 := integrable_row_mul hS.mes hB hi x
    unfold kernelFun
    exact ⟨by rw [← integral_add h1 h2]; simp only [add_mul], by rw [← integral_sub h1 h2]; simp only [sub_mul]⟩
  have sq : ∀ {u v : X → ℝ}, Measurable u → Measurable v → (∃ C : ℝ, ∀ x, |u x| ≤ C) → (∃ C : ℝ, ∀ x, |v x| ≤ C) →
      1 / 4 * (∫ x, (u x + v x) ^ 2 ∂μ - ∫ x, (u x - v x) ^ 2 ∂μ) = ∫ x, u x * v x ∂μ := fun {u v} hu hv ⟨C, hC⟩ ⟨D, hD⟩ => by
    have i1 : Integrable (fun x => (u x + v x) ^ 2) μ := MassGap.KernelPower.integrable_of_bdd ((hu.add hv).pow_const 2) (C := (C + D) ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) ((abs_add_le _ _).trans (add_le_add (hC x) (hD x))) 2
    have i2 : Integrable (fun x => (u x - v x) ^ 2) μ := MassGap.KernelPower.integrable_of_bdd ((hu.sub hv).pow_const 2) (C := (C + D) ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) ((abs_sub _ _).trans (add_le_add (hC x) (hD x))) 2
    rw [← integral_sub i1 i2, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    ring
  have e : 1 / 4 * (Noyau.hs μ (fun x y => R x y + S x y) - Noyau.hs μ fun x y => R x y - S x y) = ∫ x, ∫ y, R x y * S x y ∂μ ∂μ := by
    have m : ∀ {T : X → X → ℝ}, Noyau.Borne T → Integrable (fun x => ∫ y, T x y ^ 2 ∂μ) μ := fun {T} hT => by
      obtain ⟨C, hC⟩ := hT.borne
      refine MassGap.KernelPower.integrable_of_bdd (MassGap.KernelPower.measurable_integral_right (F := fun x y => T x y ^ 2) (hT.mes.pow_const 2)) (C := C ^ 2) fun x => ?_
      exact MassGap.KernelPower.abs_integral_le fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC x y) 2
    unfold Noyau.hs
    rw [← integral_sub (m hadd) (m hsub), ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    exact sq (hR.mes.comp (measurable_const.prodMk measurable_id)) (hS.mes.comp (measurable_const.prodMk measurable_id)) ⟨A, hA x⟩ ⟨B, hB x⟩
  rw [e] at h
  refine h.congr_fun fun j => ?_
  obtain ⟨m1, b1⟩ := fb hR j
  obtain ⟨m2, b2⟩ := fb hS j
  rw [← sq m1 m2 b1 b2]
  simp only [(lin j _).1, (lin j _).2]

/-! ## Traces of powers -/

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [BorelSpace X] in
/-- `Tr K ^ (i + 2) = ∫∫ K ^ (i + 1) (x, y) K (x, y)` for a symmetric kernel. -/
theorem cyc_eq (hk : Noyau.Borne K) (hsym : ∀ x y, K x y = K y x) (i : ℕ) : Noyau.cyc μ K (i + 2) = ∫ x, ∫ y, Noyau.iter μ K i x y * K x y ∂μ ∂μ := by
  rw [show i + 2 = i + 1 + 1 from rfl, Noyau.cyc_succ_diag μ hk (i + 1)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  have e : Noyau.iter μ K (i + 1) = MassGap.KernelPower.conv μ (Noyau.iter μ K i) K := by
    have h2 := MassGap.KernelPower.iter_add (μ := μ) (bdd_of_borne hk) i 0
    rw [← iter_eq_kernelPower, ← iter_eq_kernelPower, ← iter_eq_kernelPower] at h2
    exact h2
  change Noyau.iter μ K (i + 1) x x = _
  rw [e]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change Noyau.iter μ K i x y * K y x = _
  rw [hsym y x]

include hc in
/-- **The spectral representation.** The operator of a continuous symmetric kernel has a countable Hilbert basis of eigenvectors `b j`, with real eigenvalues `l j`, and
`Tr K ^ a = ∑ l_j ^ a` for every `a ≥ 2`. -/
theorem exists_spectrum (hsym : ∀ x y, K x y = K y x) :
    ∃ (J : Type) (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) (l : J → ℝ), (∀ j, kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j) = l j • b j) ∧
      ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ K a) := by
  have hk : Noyau.Borne K := ⟨kmeas hc, C, hCb⟩
  have hs := (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  obtain ⟨J, b, l, hl⟩ := exists_eigenbasis _ (kernel_compact (μ := μ) hc hC0 hCb) hs
  have : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  have : SecondCountableTopology (Lp ℝ 2 μ) := Lp.SecondCountableTopology
  have : Countable J := countable_basis b
  refine ⟨J, b, l, hl, fun a ha => ?_⟩
  obtain ⟨i, rfl⟩ := Nat.exists_eq_add_of_le' ha
  have hf : ∀ j, kernelFun K μ (b j : X → ℝ) =ᵐ[μ] fun x => l j * (b j : X → ℝ) x := fun j => by
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
    rw [← h1, hl j, h2]
    rfl
  have hI : Noyau.Borne (Noyau.iter μ K i) := by
    have := (bdd_of_borne hk).iter (μ := μ) i
    rw [← iter_eq_kernelPower] at this
    exact ⟨this.meas, this.bdd⟩
  rw [cyc_eq hk hsym i]
  refine (hasSum_product hI hk b).congr_fun fun j => ?_
  have h1 : ∫ x, (b j : X → ℝ) x ^ 2 ∂μ = 1 := by
    rw [← MassGap.SlabTransferAdjoint.norm_sq_eq_integral, b.orthonormal.1 j, one_pow]
  calc l j ^ (i + 2) = ∫ x, l j ^ (i + 2) * (b j : X → ℝ) x ^ 2 ∂μ := by rw [integral_const_mul, h1, mul_one]
    _ = ∫ x, kernelFun (Noyau.iter μ K i) μ (b j : X → ℝ) x * kernelFun K μ (b j : X → ℝ) x ∂μ := by
      refine integral_congr_ae ?_
      filter_upwards [kernelFun_iter hk (hf j) i, hf j] with x hx hx'
      rw [hx, hx']
      ring

omit [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
theorem exists_bound [Nonempty X] (hc : Continuous (Function.uncurry K)) : ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |K x y| ≤ C := by
  obtain ⟨p, _, hp⟩ := (isCompact_univ (X := X × X)).exists_isMaxOn Set.univ_nonempty hc.abs.continuousOn
  exact ⟨|Function.uncurry K p|, abs_nonneg _, fun x y => isMaxOn_iff.mp hp (x, y) (Set.mem_univ _)⟩

/-- The quadratic form of the kernel is nonnegative. -/
def PosForm (μ : Measure X) (K : X → X → ℝ) : Prop := ∀ f : X → ℝ, Integrable f μ → 0 ≤ ∫ p : X × X, f p.1 * f p.2 * K p.1 p.2 ∂(μ.prod μ)

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [BorelSpace X] in
/-- The eigenvalues of a kernel with a nonnegative quadratic form are nonnegative. -/
theorem eigenvalue_nonneg (hk : Noyau.Borne K) (hP : PosForm μ K) {f : Lp ℝ 2 μ} (hf1 : ‖f‖ = 1) {l : ℝ} (hf : kernelFun K μ (f : X → ℝ) =ᵐ[μ] fun x => l * (f : X → ℝ) x) : 0 ≤ l := by
  have hi : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  obtain ⟨C, hC⟩ := hk.borne
  have hint : Integrable (fun p : X × X => (f : X → ℝ) p.1 * (f : X → ℝ) p.2 * K p.1 p.2) (μ.prod μ) := by
    have h1 := hi.mul_prod hi
    exact h1.mul_bdd (c := C) hk.mes.aestronglyMeasurable (Filter.Eventually.of_forall fun p => by simpa [Real.norm_eq_abs] using hC p.1 p.2)
  have h := hP _ hi
  rw [integral_prod _ hint] at h
  have e : (∫ x, ∫ y, (f : X → ℝ) x * (f : X → ℝ) y * K x y ∂μ ∂μ) = l := by
    have h1 : ∫ x, (f : X → ℝ) x ^ 2 ∂μ = 1 := by rw [← MassGap.SlabTransferAdjoint.norm_sq_eq_integral, hf1, one_pow]
    calc (∫ x, ∫ y, (f : X → ℝ) x * (f : X → ℝ) y * K x y ∂μ ∂μ) = ∫ x, l * (f : X → ℝ) x ^ 2 ∂μ := by
          refine integral_congr_ae ?_
          filter_upwards [hf] with x hx
          have : (∫ y, (f : X → ℝ) x * (f : X → ℝ) y * K x y ∂μ) = (f : X → ℝ) x * kernelFun K μ (f : X → ℝ) x := by
            unfold kernelFun
            rw [← integral_const_mul]
            refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
            ring
          rw [this, hx]
          ring
      _ = l := by rw [integral_const_mul, h1, mul_one]
  rwa [e] at h

include hc in
/-- The traces of the even powers of a continuous symmetric kernel are a sum of powers. -/
theorem cyc_isPowerSum_even (hsym : ∀ x y, K x y = K y x) : IsPowerSum fun a => Noyau.cyc μ K (2 * a) := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC0, hCb⟩ := exists_bound hc
  obtain ⟨J, b, l, -, h⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  refine ⟨J, fun j => l j ^ 2, fun j => sq_nonneg _, ?_, fun k hk => ?_⟩
  · simp only [← pow_mul]
    exact (h (2 * 2) (by norm_num)).summable
  · simp only [← pow_mul]
    exact (h (2 * k) (by omega)).tsum_eq.symm

include hc in
/-- If moreover the quadratic form of the kernel is nonnegative, the traces of all powers `≥ 2` are a sum of powers. -/
theorem cyc_isPowerSum (hsym : ∀ x y, K x y = K y x) (hP : PosForm μ K) : IsPowerSum fun a => Noyau.cyc μ K a := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC0, hCb⟩ := exists_bound hc
  obtain ⟨J, b, l, hl, h⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  refine ⟨J, l, fun j => ?_, (h 2 le_rfl).summable, fun k hk => (h k hk).tsum_eq.symm⟩
  refine eigenvalue_nonneg (μ := μ) ⟨kmeas hc, C, hCb⟩ hP (b.orthonormal.1 j) ?_
  filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
  rw [← h1, hl j, h2]
  rfl

end Kernel

end Grand
