/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.KernelGap

/-!
# A kernel with an involution: two eigenvectors, one even and one odd, and a gap on their orthogonal

`K` is a continuous, symmetric, strictly positive kernel on a compact space, `σ` a measure preserving involution with `K (σ x) (σ y) = K x y`. The parts `partie σ K 1` and `partie σ K (-1)` are the
kernels of `K` on the even and on the odd functions. If in each of the two spectra one number dominates, then `K` has an even positive eigenvector `ψ`, an odd eigenvector `φ`, and a small norm on the
orthogonal of both. This extends `OneBox.gap_of_ratio` to two eigenvectors; the proof of `gap_ground` follows the one given there.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar OneBox MassGap.SlabKernelOperator MassGap.KernelEigen Haar3.Aire.Flux Haar3.Torsions

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ}

/-- The norm on the orthogonal of one vector of a basis of eigenvectors. -/
theorem norm_on_orthogonal (hc : Continuous (Function.uncurry K)) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C) (hsym : ∀ x y, K x y = K y x)
    {J : Type} (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) {l : J → ℝ} (hl : ∀ j, kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j) = l j • b j) {i : J} {θ : ℝ} (h : ∀ j, j ≠ i → |l j| ≤ θ)
    {f : X → ℝ} (hf : MemLp f 2 μ) (hfi : inner ℝ (b i) (hf.toLp f) = 0) : ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ θ ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  set T := kernelCLM K C (kmeas hc) hC0 hCb μ μ with hT
  have hs : (T : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  have hsy : ∀ u v : Lp ℝ 2 μ, inner ℝ (T u) v = inner ℝ u (T v) := fun u v => hs u v
  set F := hf.toLp f with hF
  have hP : ∀ v : Lp ℝ 2 μ, HasSum (fun j => inner ℝ (b j) v ^ 2) (‖v‖ ^ 2) := fun v => by
    have := b.hasSum_inner_mul_inner v v
    rw [real_inner_self_eq_norm_sq] at this
    refine this.congr_fun fun j => ?_
    rw [real_inner_comm, pow_two]
  have hbound : ‖T F‖ ^ 2 ≤ θ ^ 2 * ‖F‖ ^ 2 := by
    refine hasSum_le (fun j => ?_) (hP (T F)) ((hP F).mul_left (θ ^ 2))
    rw [← hsy (b j) F, hl j, real_inner_smul_left, mul_pow]
    by_cases hj : j = i
    · rw [hj, hfi]; simp
    · refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg _)
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) (h j hj) 2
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

/-- **One eigenvector.** If all the eigenvalues but `l i ≠ 0` are at most `θ` in absolute value, there is a continuous eigenfunction for `l i`, and on its orthogonal the norm is at most `θ`. -/
theorem gap_at_index (hc : Continuous (Function.uncurry K)) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C) (hsym : ∀ x y, K x y = K y x)
    {J : Type} (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) {l : J → ℝ} (hl : ∀ j, kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j) = l j • b j) {i : J} (hi : l i ≠ 0) {θ : ℝ} (h : ∀ j, j ≠ i → |l j| ≤ θ) :
    ∃ φ : X → ℝ, Continuous φ ∧ φ ≠ 0 ∧ (∀ x, ∫ y, K x y * φ y ∂μ = l i * φ x) ∧
      ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * φ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ θ ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  obtain ⟨φ, hφ⟩ : ∃ φ : X → ℝ, φ = fun x => (l i)⁻¹ * kernelFun K μ (b i : X → ℝ) x := ⟨_, rfl⟩
  have hae : φ =ᵐ[μ] (b i : X → ℝ) := by
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b i), Lp.coeFn_smul (l i) (b i)] with x h1 h2
    rw [hφ]
    change (l i)⁻¹ * kernelFun K μ (b i : X → ℝ) x = _
    rw [← h1, hl i, h2, Pi.smul_apply, smul_eq_mul, inv_mul_cancel_left₀ hi]
  refine ⟨φ, ?_, ?_, fun x => ?_, fun f hf hfφ => ?_⟩
  · rw [hφ]
    exact continuous_const.mul (continuous_kernelFun hc hC0 hCb (b i))
  · intro h0
    have h1 : b i = 0 := by
      refine Lp.ext ?_
      filter_upwards [hae, Lp.coeFn_zero ℝ 2 μ] with x h1 h2
      rw [← h1, h2, h0]
    have h2 := b.orthonormal.1 i
    rw [h1, norm_zero] at h2
    exact zero_ne_one h2
  · have h1 : ∫ y, K x y * φ y ∂μ = kernelFun K μ (b i : X → ℝ) x := MassGap.KernelPower.kernelFun_congr hae x
    rw [h1, hφ, mul_inv_cancel_left₀ hi]
  · refine norm_on_orthogonal hc hC0 hCb hsym b hl h hf ?_
    rw [L2.inner_def, ← hfφ]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp, hae] with x h1 h2
    rw [h1, ← h2]
    simp

/-- **The ground state.** Let `ψ` be a positive eigenfunction for the eigenvalue `c`, the norm of the operator. If the eigenvalue `l i` dominates the others by the factor `q < 1`, then `l i = c`, and on the
orthogonal of `ψ` the norm is at most `c q`. -/
theorem gap_ground (hc : Continuous (Function.uncurry K)) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C) (hsym : ∀ x y, K x y = K y x)
    {ψ : X → ℝ} {c : ℝ} (hc0 : 0 < c) (hψc : Continuous ψ) (hψ0 : ∀ x, 0 < ψ x) (heig : ∀ x, ∫ y, K x y * ψ y ∂μ = c * ψ x) (hcn : c = ‖kernelCLM K C (kmeas hc) hC0 hCb μ μ‖)
    {J : Type} (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) {l : J → ℝ} (hl : ∀ j, kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j) = l j • b j) {i : J} {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1)
    (h : ∀ j, j ≠ i → |l j| ≤ |l i| * q) :
    l i = c ∧ ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (c * q) ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  set T := kernelCLM K C (kmeas hc) hC0 hCb μ μ with hT
  have hs : (T : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  have hsy : ∀ u v : Lp ℝ 2 μ, inner ℝ (T u) v = inner ℝ u (T v) := fun u v => hs u v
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
  have hle : ∀ j, |l j| ≤ c := fun j => by
    have h1 := T.le_opNorm (b j)
    rwa [hl j, norm_smul, b.orthonormal.1 j, mul_one, mul_one, Real.norm_eq_abs, ← hcn] at h1
  have horth : ∀ j, l j ≠ c → inner ℝ (b j) Ψ = 0 := fun j hj => by
    have h1 := hsy (b j) Ψ
    rw [hl j, hTΨ, real_inner_smul_left, real_inner_smul_right] at h1
    have h2 : (l j - c) * inner ℝ (b j) Ψ = 0 := by linarith
    exact (mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 hj)
  have small : ∀ j, j ≠ i → |l j| < c := fun j hj => (h j hj).trans_lt (by nlinarith [mul_le_mul_of_nonneg_right (hle i) hq0])
  have hne' : ∀ j, j ≠ i → l j ≠ c := fun j hj e => by
    have := small j hj
    rw [e, abs_of_pos hc0] at this
    exact lt_irrefl _ this
  -- the top eigenvalue is `c`, and the ground state is a multiple of `b i`
  have hci : l i = c := by
    by_contra hne
    refine hΨ0 (eq_zero_of_basis b fun j => ?_)
    by_cases hj : j = i
    · exact horth j (by rw [hj]; exact hne)
    · exact horth j (hne' j hj)
  refine ⟨hci, fun f hf hfψ => norm_on_orthogonal hc hC0 hCb hsym b hl (i := i) (fun j hj => ?_) hf ?_⟩
  · have := h j hj
    rwa [hci, abs_of_pos hc0] at this
  · set F := hf.toLp f with hF
    have hFΨ : inner ℝ F Ψ = 0 := by
      rw [L2.inner_def, ← hfψ]
      refine integral_congr_ae ?_
      filter_upwards [hf.coeFn_toLp, hψL.coeFn_toLp] with x h1 h2
      rw [h1, h2]
      simp [mul_comm]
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

/-- **One vacuum from the traces.** This is `OneBox.gap_of_ratio`, and it keeps a relation `R` between the largest eigenvalue and the traces: `H` speaks of any family of real numbers whose power sums are the
traces of the powers of the kernel. -/
theorem one_vacuum (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) (hpos : ∀ x y, 0 < K x y) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) {R : ℝ → Prop}
    (H : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ K a)) → (PosForm μ K → ∀ j, 0 ≤ l j) → ∃ i, (∀ j, j ≠ i → |l j| ≤ |l i| * q) ∧ R |l i|) :
    ∃ (ψ : X → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) ∧
      (∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (lam * q) ^ 2 * ∫ x, f x ^ 2 ∂μ) ∧ R lam := by
  obtain ⟨C, hC0, hCb, ψ, c, hc0, hψc, hψ0, heig, hcn⟩ := exists_ground_state (μ := μ) hc hsym hpos
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  obtain ⟨i, h1, h2⟩ := H htr fun hP j => by
    refine eigenvalue_nonneg (μ := μ) ⟨kmeas hc, C, hCb⟩ hP (b.orthonormal.1 j) ?_
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
    rw [← h1, hl j, h2]
    rfl
  obtain ⟨hci, g⟩ := gap_ground hc hC0 hCb hsym hc0 hψc hψ0 heig hcn b hl hq0 hq1 h1
  rw [hci, abs_of_pos hc0] at h2
  exact ⟨ψ, c, hc0, hψc, hψ0, heig, g, h2⟩

/-! ## The even and the odd part -/

section Parity

variable {σ : X → X}

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
theorem even_left (hσσ : ∀ x, σ (σ x) = x) (x y : X) : partie σ K 1 (σ x) y = partie σ K 1 x y := by
  unfold partie; rw [hσσ]; ring

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
theorem odd_left (hσσ : ∀ x, σ (σ x) = x) (x y : X) : partie σ K (-1) (σ x) y = -partie σ K (-1) x y := by
  unfold partie; rw [hσσ]; ring

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
theorem even_add_odd (x y : X) : K x y = partie σ K 1 x y + partie σ K (-1) x y := by
  unfold partie; ring

/-- **Two vacua from the traces.** `H` speaks of any two families of real numbers whose power sums are the traces of the powers of the even and of the odd part of the kernel. `R` is any relation between the two
largest numbers which one wants to keep. -/
theorem two_vacua (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) (hpos : ∀ x y, 0 < K x y) (hσc : Continuous σ) (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x)
    (hKσ : ∀ x y, K (σ x) (σ y) = K x y) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) {R : ℝ → ℝ → Prop}
    (H : ∀ {J J' : Type} {l : J → ℝ} {l' : J' → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ (partie σ K 1) a)) → (∀ a, 2 ≤ a → HasSum (fun j => l' j ^ a) (Noyau.cyc μ (partie σ K (-1)) a)) →
      (PosForm μ (partie σ K 1) → ∀ j, 0 ≤ l j) → (PosForm μ (partie σ K (-1)) → ∀ j, 0 ≤ l' j) →
        ∃ i i', (∀ j, j ≠ i → |l j| ≤ |l i| * q) ∧ q * |l i| < |l' i'| ∧ |l' i'| ≤ |l i| ∧ (∀ j, j ≠ i' → |l' j| ≤ q * |l i|) ∧ R |l i| |l' i'|) :
    ∃ (ψ φ : X → ℝ) (lam mu : ℝ), 0 < lam ∧ q * lam < |mu| ∧ |mu| ≤ lam ∧ Continuous ψ ∧ Continuous φ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ψ (σ x) = ψ x) ∧ (∀ x, φ (σ x) = -φ x) ∧
      (∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) ∧ (∀ x, ∫ y, K x y * φ y ∂μ = mu * φ x) ∧ φ ≠ 0 ∧
      (∀ f : X → ℝ, MemLp f 2 μ → ∫ x, f x * ψ x ∂μ = 0 → ∫ x, f x * φ x ∂μ = 0 → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (q * lam) ^ 2 * ∫ x, f x ^ 2 ∂μ) ∧
      R lam |mu| ∧ (PosForm μ (partie σ K (-1)) → 0 < mu) := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  have pc := partie_continue hσc hc 1
  have mc := partie_continue hσc hc (-1)
  have ps := partie_symm hσσ hsym hKσ 1
  have ms := partie_symm hσσ hsym hKσ (-1)
  obtain ⟨C, hC0, hCb, ψ, c, hc0, hψc, hψ0, heig, hcn⟩ := exists_ground_state (μ := μ) pc ps (partie_pos hpos)
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) pc hC0 hCb ps
  obtain ⟨C', hC0', hCb'⟩ := exists_bound mc
  obtain ⟨J', b', l', hl', htr'⟩ := exists_spectrum (μ := μ) mc hC0' hCb' ms
  have nn' : PosForm μ (partie σ K (-1)) → ∀ j, 0 ≤ l' j := fun hP j => by
    refine eigenvalue_nonneg (μ := μ) ⟨kmeas mc, C', hCb'⟩ hP (b'.orthonormal.1 j) ?_
    filter_upwards [coeFn_kernelCLM _ C' (kmeas mc) hC0' hCb' μ μ (b' j), Lp.coeFn_smul (l' j) (b' j)] with x h1 h2
    rw [← h1, hl' j, h2]
    rfl
  obtain ⟨i, i', h1, h2, h3, h4, h5⟩ := H htr htr' (fun hP j => by
    refine eigenvalue_nonneg (μ := μ) ⟨kmeas pc, C, hCb⟩ hP (b.orthonormal.1 j) ?_
    filter_upwards [coeFn_kernelCLM _ C (kmeas pc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
    rw [← h1, hl j, h2]
    rfl) nn'
  obtain ⟨hci, g⟩ := gap_ground pc hC0 hCb ps hc0 hψc hψ0 heig hcn b hl hq0 hq1 h1
  rw [hci, abs_of_pos hc0] at h2 h3 h4 h5
  have hi' : l' i' ≠ 0 := by
    intro h0
    rw [h0, abs_zero] at h2
    exact absurd h2 (not_lt.2 (mul_nonneg hq0 hc0.le))
  obtain ⟨φ, hφc, hφ0, heig', g'⟩ := gap_at_index mc hC0' hCb' ms b' hl' hi' h4
  -- change of variables, and the integrals of a part against a function of the other parity
  let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
  have hsub : ∀ u : X → ℝ, ∫ y, u (σ y) ∂μ = ∫ y, u y ∂μ := fun u => MeasurePreserving.integral_comp' (f := e) hσ u
  have pr : ∀ x y, partie σ K 1 x (σ y) = partie σ K 1 x y := fun x y => by rw [ps, even_left hσσ, ps]
  have mr : ∀ x y, partie σ K (-1) x (σ y) = -partie σ K (-1) x y := fun x y => by rw [ms, odd_left hσσ, ms]
  have ψe : ∀ x, ψ (σ x) = ψ x := fun x => by
    have a := heig (σ x)
    simp only [even_left hσσ] at a
    rw [heig x] at a
    exact (mul_left_cancel₀ hc0.ne' a).symm
  have φo : ∀ x, φ (σ x) = -φ x := fun x => by
    have a := heig' (σ x)
    simp only [odd_left hσσ, neg_mul, integral_neg] at a
    rw [heig' x] at a
    have a' : l' i' * φ (σ x) = l' i' * -φ x := by linarith
    exact mul_left_cancel₀ hi' a'
  have zero_of_neg : ∀ u : X → ℝ, (∀ y, u (σ y) = -u y) → ∫ y, u y ∂μ = 0 := fun u hu => by
    have a := hsub u
    simp only [hu, integral_neg] at a
    linarith
  -- sections of the two parts against an integrable function
  have int : ∀ {T : X → X → ℝ}, Continuous (Function.uncurry T) → ∀ {u : X → ℝ}, Integrable u μ → ∀ x, Integrable (fun y => T x y * u y) μ := fun {T} hT {u} hu x => by
    obtain ⟨D, -, hD⟩ := exists_bound hT
    exact integrable_row_mul (kmeas hT) hD hu x
  have split : ∀ {u : X → ℝ}, Integrable u μ → ∀ x, ∫ y, K x y * u y ∂μ = ∫ y, partie σ K 1 x y * u y ∂μ + ∫ y, partie σ K (-1) x y * u y ∂μ := fun {u} hu x => by
    rw [← integral_add (int pc hu x) (int mc hu x)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    change K x y * u y = partie σ K 1 x y * u y + partie σ K (-1) x y * u y
    rw [← add_mul, ← even_add_odd]
  have lin : ∀ {g h : X → ℝ}, Integrable g μ → Integrable h μ → ∀ s t : ℝ, ∫ x, (s * g x + t * h x) ∂μ = s * ∫ x, g x ∂μ + t * ∫ x, h x ∂μ := fun {g h} hg hh s t => by
    rw [integral_add (hg.const_mul s) (hh.const_mul t), integral_const_mul, integral_const_mul]
  have prod : ∀ {u v : X → ℝ}, MemLp u 2 μ → MemLp v 2 μ → Integrable (fun x => u x * v x) μ := fun hu hv => hu.integrable_mul hv
  have bdd : ∀ {u : X → ℝ}, Continuous u → MemLp u 2 μ := fun {u} hu => by
    obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn hu.continuousOn
    exact MemLp.of_bound hu.aestronglyMeasurable B (Filter.Eventually.of_forall fun x => hB x (Set.mem_univ x))
  refine ⟨ψ, φ, c, l' i', hc0, h2, h3, hψc, hφc, hψ0, ψe, φo, fun x => ?_, fun x => ?_, hφ0, fun f hf fψ fφ => ?_, h5, fun hP => lt_of_le_of_ne (nn' hP i') hi'.symm⟩
  · rw [split ((bdd hψc).integrable one_le_two) x, heig x, zero_of_neg (fun y => partie σ K (-1) x y * ψ y) (fun y => by rw [mr, ψe]; ring), add_zero]
  · rw [split ((bdd hφc).integrable one_le_two) x, heig' x, zero_of_neg (fun y => partie σ K 1 x y * φ y) (fun y => by rw [pr, φo]; ring), zero_add]
  · -- the even and the odd part of `f`
    have hfσ : MemLp (fun x => f (σ x)) 2 μ := hf.comp_measurePreserving hσ
    have hfi : Integrable f μ := hf.integrable one_le_two
    have hfσi : Integrable (fun x => f (σ x)) μ := hfσ.integrable one_le_two
    obtain ⟨f₁, hf₁⟩ : ∃ f₁ : X → ℝ, f₁ = fun x => 1 / 2 * f x + 1 / 2 * f (σ x) := ⟨_, rfl⟩
    obtain ⟨f₂, hf₂⟩ : ∃ f₂ : X → ℝ, f₂ = fun x => 1 / 2 * f x + -(1 / 2) * f (σ x) := ⟨_, rfl⟩
    have m₁ : MemLp f₁ 2 μ := hf₁ ▸ (hf.const_mul _).add (hfσ.const_mul _)
    have m₂ : MemLp f₂ 2 μ := hf₂ ▸ (hf.const_mul _).add (hfσ.const_mul _)
    -- the images of the two parts of the kernel
    obtain ⟨u, hu⟩ : ∃ u : X → ℝ, u = fun x => ∫ y, partie σ K 1 x y * f y ∂μ := ⟨_, rfl⟩
    obtain ⟨v, hv⟩ : ∃ v : X → ℝ, v = fun x => ∫ y, partie σ K (-1) x y * f y ∂μ := ⟨_, rfl⟩
    have cont : ∀ {T : X → X → ℝ}, Continuous (Function.uncurry T) → Continuous fun x => ∫ y, T x y * f y ∂μ := fun {T} hT => by
      obtain ⟨D, hD0, hD⟩ := exists_bound hT
      have a := continuous_kernelFun hT hD0 hD (hf.toLp f)
      have a' : kernelFun T μ (hf.toLp f : X → ℝ) = fun x => ∫ y, T x y * f y ∂μ := funext fun x => MassGap.KernelPower.kernelFun_congr hf.coeFn_toLp x
      rwa [a'] at a
    have uc : Continuous u := hu ▸ cont pc
    have vc : Continuous v := hv ▸ cont mc
    have ue : ∀ x, u (σ x) = u x := fun x => by rw [hu]; simp only [even_left hσσ]
    have vo : ∀ x, v (σ x) = -v x := fun x => by rw [hv]; simp only [odd_left hσσ, neg_mul, integral_neg]
    have uL := bdd uc
    have vL := bdd vc
    have e0 : ∫ x, u x * v x ∂μ = 0 := zero_of_neg _ fun x => by rw [ue, vo]; ring
    have e1 : ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ = ∫ x, u x ^ 2 ∂μ + ∫ x, v x ^ 2 ∂μ := by
      have a : ∀ x, (∫ y, K x y * f y ∂μ) ^ 2 = 1 * (u x ^ 2 + v x ^ 2) + 2 * (u x * v x) := fun x => by rw [split hfi x, hu, hv]; ring
      have a2 : Integrable (fun x => u x ^ 2 + v x ^ 2) μ := uL.integrable_sq.add vL.integrable_sq
      simp only [a]
      rw [lin a2 (prod uL vL), e0, integral_add uL.integrable_sq vL.integrable_sq]
      ring
    have hσi : ∀ {T : X → X → ℝ}, Continuous (Function.uncurry T) → ∀ x, Integrable (fun y => T x y * f (σ y)) μ := fun hT x => int hT hfσi x
    have k₁ : ∀ x, ∫ y, partie σ K 1 x y * f₁ y ∂μ = u x := fun x => by
      have a : ∫ y, partie σ K 1 x y * f (σ y) ∂μ = u x := by
        have a0 := hsub fun y => partie σ K 1 x y * f y
        simp only [pr] at a0
        rw [a0, hu]
      have a' : ∀ y, partie σ K 1 x y * f₁ y = 1 / 2 * (partie σ K 1 x y * f y) + 1 / 2 * (partie σ K 1 x y * f (σ y)) := fun y => by rw [hf₁]; ring
      simp only [a']
      rw [lin (int pc hfi x) (hσi pc x), a, hu]
      ring
    have k₂ : ∀ x, ∫ y, partie σ K (-1) x y * f₂ y ∂μ = v x := fun x => by
      have a : ∫ y, partie σ K (-1) x y * f (σ y) ∂μ = -v x := by
        have a0 := hsub fun y => partie σ K (-1) x y * f y
        simp only [mr, neg_mul, integral_neg] at a0
        rw [hv]
        linarith
      have a' : ∀ y, partie σ K (-1) x y * f₂ y = 1 / 2 * (partie σ K (-1) x y * f y) + -(1 / 2) * (partie σ K (-1) x y * f (σ y)) := fun y => by rw [hf₂]; ring
      simp only [a']
      rw [lin (int mc hfi x) (hσi mc x), a, hv]
      ring
    have o₁ : ∫ x, f₁ x * ψ x ∂μ = 0 := by
      have a : ∫ x, f (σ x) * ψ x ∂μ = 0 := by
        rw [← fψ, ← hsub fun x => f x * ψ x]
        simp only [ψe]
      have a' : ∀ x, f₁ x * ψ x = 1 / 2 * (f x * ψ x) + 1 / 2 * (f (σ x) * ψ x) := fun x => by rw [hf₁]; ring
      simp only [a']
      rw [lin (prod hf (bdd hψc)) (prod hfσ (bdd hψc)), a, fψ]
      ring
    have o₂ : ∫ x, f₂ x * φ x ∂μ = 0 := by
      have a : ∫ x, f (σ x) * φ x ∂μ = 0 := by
        have a0 := hsub fun x => f x * φ x
        simp only [φo, mul_neg, integral_neg, fφ] at a0
        linarith
      have a' : ∀ x, f₂ x * φ x = 1 / 2 * (f x * φ x) + -(1 / 2) * (f (σ x) * φ x) := fun x => by rw [hf₂]; ring
      simp only [a']
      rw [lin (prod hf (bdd hφc)) (prod hfσ (bdd hφc)), a, fφ]
      ring
    have n : ∫ x, f₁ x ^ 2 ∂μ + ∫ x, f₂ x ^ 2 ∂μ = ∫ x, f x ^ 2 ∂μ := by
      have a : ∫ x, f (σ x) ^ 2 ∂μ = ∫ x, f x ^ 2 ∂μ := hsub fun x => f x ^ 2
      rw [← integral_add m₁.integrable_sq m₂.integrable_sq]
      have a' : ∀ x, f₁ x ^ 2 + f₂ x ^ 2 = 1 / 2 * f x ^ 2 + 1 / 2 * f (σ x) ^ 2 := fun x => by rw [hf₁, hf₂]; ring
      simp only [a']
      rw [lin hf.integrable_sq hfσ.integrable_sq, a]
      ring
    have r₁ := g f₁ m₁ o₁
    have r₂ := g' f₂ m₂ o₂
    simp only [k₁] at r₁
    simp only [k₂] at r₂
    rw [e1, ← n, mul_add]
    rw [mul_comm c q] at r₁
    exact add_le_add r₁ r₂

end Parity

end TwoPhase
