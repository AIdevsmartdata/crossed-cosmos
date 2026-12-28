/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.KernelTrace

/-!
# From the eigenvalues to the gap of the operator

Let `K` be a continuous, symmetric and strictly positive kernel on a compact space with a probability measure. If one eigenvalue is simple and all the others are smaller than it by the factor `q < 1`
in absolute value, then the operator has a continuous, strictly positive eigenfunction `ψ`, and on its orthogonal the norm of the operator is at most `q` times the largest eigenvalue.
-/

noncomputable section

namespace OneBox

open MeasureTheory ChaineHaar MassGap.SlabKernelOperator MassGap.KernelEigen

/-- The integral operator with the kernel `K` has a continuous, strictly positive eigenfunction, with an eigenvalue `lam > 0`; and on the orthogonal of this function its norm on `L²(μ)` is at most `q lam`. -/
def HasGap {X : Type} [TopologicalSpace X] [MeasurableSpace X] (μ : Measure X) (K : X → X → ℝ) (q : ℝ) : Prop :=
  ∃ (ψ : X → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) ∧
    ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (lam * q) ^ 2 * ∫ x, f x ^ 2 ∂μ

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ}

/-- A strictly positive ground state, with the bound `C` for which the eigenvalue is the norm of the operator. -/
theorem exists_ground_state (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) (hpos : ∀ x y, 0 < K x y) :
    ∃ (C : ℝ) (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C) (ψ : X → ℝ) (c : ℝ), 0 < c ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ∫ y, K x y * ψ y ∂μ = c * ψ x) ∧
      c = ‖kernelCLM K C (kmeas hc) hC0 hCb μ μ‖ := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC0, hCb, φ, c, hφ, hcn⟩ := existe_estPropre_norme μ hc hsym hpos
  obtain ⟨ε, hε, hlow⟩ := minore_noyau_compact hc hpos
  have hk : Noyau.Borne K := ⟨kmeas hc, C, hCb⟩
  obtain ⟨hc0, hsign⟩ := signe_estPropre μ hk hε hlow hφ
  rw [abs_of_pos hc0] at hcn
  -- one of `φ`, `-φ` is positive
  obtain ⟨ψ, hψ, m, hm, hmψ⟩ : ∃ ψ : X → ℝ, Noyau.EstPropre μ K ψ c ∧ ∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ ψ x := by
    rcases hsign with ⟨m, hm, h⟩ | ⟨m, hm, h⟩
    · exact ⟨φ, hφ, m, hm, h⟩
    · exact ⟨fun x => -φ x, estPropre_neg hφ, m, hm, fun x => le_neg.1 (h x)⟩
  obtain ⟨hψm, ⟨B, hB⟩, -, -, heig, -⟩ := hψ
  refine ⟨C, hC0, hCb, ψ, c, hc0, ?_, fun x => hm.trans_le (hmψ x), heig, hcn⟩
  -- `ψ = K ψ / c` is continuous
  have hL : MemLp ψ 2 μ := MemLp.of_bound hψm.aestronglyMeasurable B (Filter.Eventually.of_forall fun x => by simpa [Real.norm_eq_abs] using hB x)
  have h1 := continuous_kernelFun hc hC0 hCb (hL.toLp ψ)
  have h2 : ψ = fun x => c⁻¹ * kernelFun K μ (hL.toLp ψ : X → ℝ) x := by
    funext x
    rw [MassGap.KernelPower.kernelFun_congr hL.coeFn_toLp x]
    unfold kernelFun
    rw [heig x, inv_mul_cancel_left₀ hc0.ne']
  rw [h2]
  exact continuous_const.mul h1

/-- **The gap from the traces.** The hypothesis `H` speaks of any family of real numbers `l` whose power sums are the traces of the powers of the kernel; if the quadratic form of the kernel is
nonnegative, `H` may use that the numbers are nonnegative. -/
theorem gap_of_ratio (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) (hpos : ∀ x y, 0 < K x y) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1)
    (H : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ K a)) → (PosForm μ K → ∀ j, 0 ≤ l j) → ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * q) :
    HasGap μ K q := by
  obtain ⟨C, hC0, hCb, ψ, c, hc0, hψc, hψ0, heig, hcn⟩ := exists_ground_state (μ := μ) hc hsym hpos
  refine ⟨ψ, c, hc0, hψc, hψ0, heig, fun f hf hfψ => ?_⟩
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  set T := kernelCLM K C (kmeas hc) hC0 hCb μ μ with hT
  have hs : (T : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  have hsy : ∀ u v : Lp ℝ 2 μ, inner ℝ (T u) v = inner ℝ u (T v) := fun u v => hs u v
  obtain ⟨i, hi, hrest'⟩ := H htr fun hP j => by
    refine eigenvalue_nonneg (μ := μ) ⟨kmeas hc, C, hCb⟩ hP (b.orthonormal.1 j) ?_
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
    rw [← h1, ← hT, hl j, h2]
    rfl
  have hrest : ∀ j, j ≠ i → l j ^ 2 ≤ l i ^ 2 * q ^ 2 := fun j hj => by
    have := pow_le_pow_left₀ (abs_nonneg _) (hrest' j hj) 2
    rwa [mul_pow, sq_abs, sq_abs] at this
  -- the ground state as a vector
  have hψL : MemLp ψ 2 μ := by
    obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn hψc.continuousOn
    exact MemLp.of_bound hψc.aestronglyMeasurable B (Filter.Eventually.of_forall fun x => hB x (Set.mem_univ x))
  set Ψ := hψL.toLp ψ with hΨ
  have hTΨ : T Ψ = c • Ψ := by
    refine Lp.ext ?_
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ Ψ, Lp.coeFn_smul c Ψ, hψL.coeFn_toLp] with x h1 h2 h3
    rw [h1, h2, MassGap.KernelPower.kernelFun_congr hψL.coeFn_toLp x]
    unfold kernelFun
    rw [heig x, Pi.smul_apply, h3, smul_eq_mul]
  have hΨ0 : Ψ ≠ 0 := by
    intro h0
    have h1 : (Ψ : X → ℝ) =ᵐ[μ] ψ := hψL.coeFn_toLp
    have h2 : (Ψ : X → ℝ) =ᵐ[μ] 0 := by rw [h0]; exact Lp.coeFn_zero ℝ 2 μ
    obtain ⟨x, hx1, hx2⟩ := (h1.and h2).exists
    have := hψ0 x
    rw [← hx1, hx2] at this
    exact lt_irrefl _ this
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
  have hci2 : l i ^ 2 = c ^ 2 := by rw [hci]
  have hother : ∀ j, j ≠ i → l j ^ 2 ≤ (c * q) ^ 2 := fun j hj => by
    have := hrest j hj
    rw [hci2] at this
    calc l j ^ 2 ≤ c ^ 2 * q ^ 2 := this
      _ = _ := by ring
  have hne' : ∀ j, j ≠ i → l j ≠ c := fun j hj h => by
    have h1 := hother j hj
    rw [h] at h1
    nlinarith [pow_pos hc0 2]
  -- the vector `f`
  set F := hf.toLp f with hF
  have hFΨ : inner ℝ F Ψ = 0 := by
    rw [L2.inner_def, ← hfψ]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp, hψL.coeFn_toLp] with x h1 h2
    rw [h1, h2]
    simp [mul_comm]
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
  have hbound : ‖T F‖ ^ 2 ≤ (c * q) ^ 2 * ‖F‖ ^ 2 := by
    refine hasSum_le (fun j => ?_) (hP (T F)) ((hP F).mul_left ((c * q) ^ 2))
    rw [← hsy (b j) F, hl j, real_inner_smul_left, mul_pow]
    by_cases hj : j = i
    · rw [hj, hFi]; simp
    · exact mul_le_mul_of_nonneg_right (hother j hj) (sq_nonneg _)
  have e1 : ‖T F‖ ^ 2 = ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    refine integral_congr_ae ?_
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ F] with x h1
    rw [h1, MassGap.KernelPower.kernelFun_congr hf.coeFn_toLp x]
    rfl
  have e2 : ‖F‖ ^ 2 = ∫ x, f x ^ 2 ∂μ := by
    rw [MassGap.SlabTransferAdjoint.norm_sq_eq_integral]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp] with x h1
    rw [h1]
  rw [← e1, ← e2]
  exact hbound

/-- What the gap says of the eigenvalues: every eigenvalue on `L²(μ)` other than that of the ground state is at most `lam r` in absolute value. -/
theorem eigenvalue_le {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ} (hK : Measurable (Function.uncurry K)) {C : ℝ} (hC : ∀ x y, |K x y| ≤ C)
    (hsym : ∀ x y, K x y = K y x) {ψ : X → ℝ} {lam r : ℝ} (hlam : 0 < lam) (hr : 0 ≤ r) (hψm : Measurable ψ) {B : ℝ} (hψB : ∀ x, |ψ x| ≤ B) (heig : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x)
    (hgap : ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (lam * r) ^ 2 * ∫ x, f x ^ 2 ∂μ)
    {f : X → ℝ} (hf : MemLp f 2 μ) (hf0 : 0 < ∫ x, f x ^ 2 ∂μ) {l : ℝ} (hl : ∀ᵐ x ∂μ, ∫ y, K x y * f y ∂μ = l * f x) (hne : l ≠ lam) : |l| ≤ lam * r := by
  have hfi : Integrable f μ := hf.integrable one_le_two
  -- the function is orthogonal to the ground state
  have horth : ∫ x, f x * ψ x ∂μ = 0 := by
    have hint : Integrable (fun p : X × X => K p.1 p.2 * ψ p.1 * f p.2) (μ.prod μ) := by
      have h1 : Integrable (fun p : X × X => f p.2) (μ.prod μ) := hfi.comp_snd μ
      refine h1.bdd_mul (c := C * B) (hK.mul (hψm.comp measurable_fst)).aestronglyMeasurable (Filter.Eventually.of_forall fun p => ?_)
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (hC _ _) (hψB _) (abs_nonneg _) ((abs_nonneg _).trans (hC p.1 p.2))
    have e1 : ∫ x, ∫ y, K x y * ψ x * f y ∂μ ∂μ = l * ∫ x, f x * ψ x ∂μ := by
      rw [← integral_const_mul]
      refine integral_congr_ae ?_
      filter_upwards [hl] with x hx
      have : (∫ y, K x y * ψ x * f y ∂μ) = ψ x * ∫ y, K x y * f y ∂μ := by
        rw [← integral_const_mul]
        refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
        ring
      rw [this, hx]
      ring
    have e2 : ∫ x, ∫ y, K x y * ψ x * f y ∂μ ∂μ = lam * ∫ x, f x * ψ x ∂μ := by
      rw [integral_integral_swap hint, ← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
      change ∫ x, K x y * ψ x * f y ∂μ = lam * (f y * ψ y)
      rw [integral_mul_const]
      simp only [hsym _ y]
      rw [heig y]
      ring
    have e3 : (l - lam) * ∫ x, f x * ψ x ∂μ = 0 := by rw [sub_mul, ← e1, ← e2, sub_self]
    exact (mul_eq_zero.1 e3).resolve_left (sub_ne_zero.2 hne)
  have h1 := hgap f hf horth
  have h2 : ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ = l ^ 2 * ∫ x, f x ^ 2 ∂μ := by
    rw [← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [hl] with x hx
    rw [hx, mul_pow]
  rw [h2] at h1
  have h3 := le_of_mul_le_mul_right h1 hf0
  exact abs_le_of_sq_le_sq h3 (mul_nonneg hlam.le hr)

end OneBox
