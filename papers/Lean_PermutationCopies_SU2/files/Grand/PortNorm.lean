/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Boites
noncomputable section

namespace Grand

open OneBox OneBox4 D4
open MeasureTheory D4.ChaineHaar D4.ChaineHaar.Haar D4.MassGap.SlabKernelOperator D4.MassGap.KernelEigen

/-! ## From the eigenvalues to the operator -/

section Kernel

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ}

/-- **The gap from the traces.** `φ` is an eigenfunction whose eigenvalue `c > 0` is the norm of the operator. The hypothesis `H` speaks of any family of real numbers `l` whose power sums are the traces of
the powers of the kernel: one of them is larger than all the others by the factor `1 / q`. Then on the orthogonal of `φ` the norm of the operator is at most `q c`. -/
theorem norm_orthogonal_le (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C) {φ : X → ℝ} {c : ℝ}
    (hφ : Noyau.EstPropre μ K φ c) (hc0 : 0 < c) (hcn : c = ‖kernelCLM K C (kmeas hc) hC0 hCb μ μ‖) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1)
    (H : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ K a)) → ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * q)
    (F : Lp ℝ 2 μ) (hF : ∫ y, φ y * (F : X → ℝ) y ∂μ = 0) : ‖kernelCLM K C (kmeas hc) hC0 hCb μ μ F‖ ^ 2 ≤ (c * q) ^ 2 * ‖F‖ ^ 2 := by
  obtain ⟨hφm, ⟨B, hB⟩, hφ1, -, heig, -⟩ := hφ
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  set T := kernelCLM K C (kmeas hc) hC0 hCb μ μ with hT
  have hs : (T : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := (D4.MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  have hsy : ∀ u v : Lp ℝ 2 μ, inner ℝ (T u) v = inner ℝ u (T v) := fun u v => hs u v
  obtain ⟨i, hi, hrest'⟩ := H htr
  have hrest : ∀ j, j ≠ i → l j ^ 2 ≤ l i ^ 2 * q ^ 2 := fun j hj => by
    have := pow_le_pow_left₀ (abs_nonneg _) (hrest' j hj) 2
    rwa [mul_pow, sq_abs, sq_abs] at this
  -- the ground state as a vector
  have hψL : MemLp φ 2 μ := MemLp.of_bound hφm.aestronglyMeasurable B (Filter.Eventually.of_forall fun x => by simpa [Real.norm_eq_abs] using hB x)
  set Ψ := hψL.toLp φ with hΨ
  have hTΨ : T Ψ = c • Ψ := by
    refine Lp.ext ?_
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ Ψ, Lp.coeFn_smul c Ψ, hψL.coeFn_toLp] with x h1 h2 h3
    rw [h1, h2, D4.MassGap.KernelPower.kernelFun_congr hψL.coeFn_toLp x]
    unfold kernelFun
    rw [heig x, Pi.smul_apply, h3, smul_eq_mul]
  have hΨ0 : Ψ ≠ 0 := by
    intro h0
    have h1 : (Ψ : X → ℝ) =ᵐ[μ] φ := hψL.coeFn_toLp
    have h2 : (Ψ : X → ℝ) =ᵐ[μ] 0 := by rw [h0]; exact Lp.coeFn_zero ℝ 2 μ
    have h3 : ∫ x, φ x ^ 2 ∂μ = 0 := by
      refine integral_eq_zero_of_ae ?_
      filter_upwards [h1, h2] with x hx1 hx2
      rw [← hx1, hx2]
      simp
    rw [h3] at hφ1
    exact zero_ne_one hφ1
  -- every eigenvalue is at most the norm
  have hle : ∀ j, l j ^ 2 ≤ c ^ 2 := fun j => by
    have h1 := T.le_opNorm (b j)
    rw [hl j, norm_smul, b.orthonormal.1 j, mul_one, mul_one, Real.norm_eq_abs, ← hcn] at h1
    rw [← sq_abs]
    exact pow_le_pow_left₀ (abs_nonneg _) h1 2
  have horth : ∀ j, l j ≠ c → inner ℝ (b j) Ψ = 0 := fun j hj => by
    have h1 := hsy (b j) Ψ
    rw [hl j, hTΨ, real_inner_smul_left, real_inner_smul_right] at h1
    have h2 : (l j - c) * inner ℝ (b j) Ψ = 0 := by linarith
    exact (mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 hj)
  have hq2 : q ^ 2 < 1 := by nlinarith
  -- the top eigenvalue is `c`, and the ground state is a multiple of `b i`
  have hci : l i = c := by
    by_contra hne
    refine hΨ0 (eq_zero_of_basis b fun j => ?_)
    by_cases hj : l j = c
    · exfalso
      have hji : j ≠ i := fun h => hne (h ▸ hj)
      have h1 := hrest j hji
      rw [hj] at h1
      have h3 := mul_le_mul_of_nonneg_right (hle i) (sq_nonneg q)
      have h4 : c ^ 2 * q ^ 2 < c ^ 2 * 1 := mul_lt_mul_of_pos_left hq2 (pow_pos hc0 2)
      linarith
    · exact horth j hj
  have hother : ∀ j, j ≠ i → l j ^ 2 ≤ (c * q) ^ 2 := fun j hj => by
    have := hrest j hj
    rw [hci] at this
    calc l j ^ 2 ≤ c ^ 2 * q ^ 2 := this
      _ = _ := by ring
  have hne' : ∀ j, j ≠ i → l j ≠ c := fun j hj h => by
    have h1 := hother j hj
    rw [h] at h1
    nlinarith [pow_pos hc0 2]
  have hFΨ : inner ℝ F Ψ = 0 := by
    rw [L2.inner_def, ← hF]
    refine integral_congr_ae ?_
    filter_upwards [hψL.coeFn_toLp] with x h2
    rw [h2]
    simp
  have hFi : inner ℝ (b i) F = 0 := by
    have h1 := b.hasSum_inner_mul_inner F Ψ
    rw [hFΨ] at h1
    have h2 : HasSum (fun j => inner ℝ F (b j) * inner ℝ (b j) Ψ) (inner ℝ F (b i) * inner ℝ (b i) Ψ) := by
      refine hasSum_single i fun j hj => ?_
      rw [horth j (hne' j hj), mul_zero]
    have h3 := h2.unique h1
    have h4 : inner ℝ (b i) Ψ ≠ 0 := fun h0 => hΨ0 (eq_zero_of_basis b fun j => by
      by_cases hj : j = i
      · rw [hj]; exact h0
      · exact horth j (hne' j hj))
    rw [real_inner_comm]
    exact (mul_eq_zero.1 h3).resolve_right h4
  -- Parseval for `T F`
  have hP : ∀ v : Lp ℝ 2 μ, HasSum (fun j => inner ℝ (b j) v ^ 2) (‖v‖ ^ 2) := fun v => by
    have := b.hasSum_inner_mul_inner v v
    rw [real_inner_self_eq_norm_sq] at this
    refine this.congr_fun fun j => ?_
    rw [real_inner_comm, pow_two]
  refine hasSum_le (fun j => ?_) (hP (T F)) ((hP F).mul_left ((c * q) ^ 2))
  rw [← hsy (b j) F, hl j, real_inner_smul_left, mul_pow]
  by_cases hj : j = i
  · rw [hj, hFi]; simp
  · exact mul_le_mul_of_nonneg_right (hother j hj) (sq_nonneg _)
end Kernel
end Grand
