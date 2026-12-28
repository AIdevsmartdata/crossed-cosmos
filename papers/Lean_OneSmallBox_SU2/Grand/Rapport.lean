/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Boites
import OneBox4.Rounds
import D4.M08_HaarCourt

/-!
# One box for SU(2) in four dimensions: gap, limit, area law

The lattice is fixed and `β ≥ 0` is fixed. `n` is a positive multiple of 4. The hypothesis is about one box; it is not proved here.

* `Conclusions β n`   : (a) the gap `1 / (5 n)` per lattice step of the transfer operator on every section with even sides `≥ 2 n`; (b) one limit along the periodic boxes; (c) the area law;
* `entree`            : the conclusions, from the state `State (boite β) m 3 (4 m) (4 m) (4 m) 0.1582` with `n = 4 m`;
* `entree_lambda`     : the conclusions, from a number `lam > 0` with `lam ^ (2k) ≤ Z(2n, 2n, 2n, 2k)` for `k ≥ 2` and `Z(2n, 2n, 2n, n) ≤ (1 + 0.1582 ^ 2) lam ^ n`;
* `entree_valeur_propre` : the conclusions, from the eigenvalue `c` of the ground state on the section `(2n)³` and `Z(2n, 2n, 2n, n) ≤ (1 + 0.1582 ^ 2) c ^ n`;
* `une_boite_rapport` : the conclusions, from the test `Z(2n, 2n, 2n, 3n/2) ^ 4 ≤ 1.014 Z(2n, 2n, 2n, 2n) ^ 3`.
-/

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

/-- The even powers of the eigenvalue of an eigenfunction are at most the traces of the same powers of the kernel. -/
theorem eigenvalue_pow_le (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ K φ c) {k : ℕ} (hk : 1 ≤ k) :
    c ^ (2 * k) ≤ Noyau.cyc μ K (2 * k) := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC0, hCb⟩ := exists_bound hc
  obtain ⟨hφm, ⟨B, hB⟩, hφ1, -, heig, -⟩ := hφ
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  set T := kernelCLM K C (kmeas hc) hC0 hCb μ μ with hT
  have hs : (T : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ).IsSymmetric := (D4.MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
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
  obtain ⟨j, hj⟩ : ∃ j, l j = c := by
    by_contra hcon
    push Not at hcon
    refine hΨ0 (eq_zero_of_basis b fun j => ?_)
    have h1 : inner ℝ (T (b j)) Ψ = inner ℝ (b j) (T Ψ) := hs (b j) Ψ
    rw [hl j, hTΨ, real_inner_smul_left, real_inner_smul_right] at h1
    have h2 : (l j - c) * inner ℝ (b j) Ψ = 0 := by linarith
    exact (mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 (hcon j))
  rw [← hj]
  exact le_hasSum (htr (2 * k) (by omega)) j fun i _ => by rw [pow_mul]; positivity

end Kernel

/-- From a ratio of the eigenvalues of the transfer operator to the form `SortieR` of the gap, for SU(2). -/
theorem sortie_of_ratio (β : ℝ) (U V W : ℕ) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1)
    (H : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (ZHaar β U V W a)) → ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * q) :
    Rectangles.SortieR β U V W 1 q := by
  have hsym := noyauT_symm β U V W
  obtain ⟨C, hC0, hkb, φ, c, hφ, hnorm⟩ := existe_estPropre_norme (mesTranche U V W) (noyauT_continu β U V W) hsym (noyauT_pos β U V W)
  have hp := (signe_estPropre_SU2Haar β U V W hφ).1
  rw [abs_of_pos hp] at hnorm
  have H' : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc (mesTranche U V W) (noyauT β U V W) a)) → ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * q :=
    fun h => H fun a ha => by rw [ZHaar_cyc]; exact h a ha
  have hb := norm_orthogonal_le (noyauT_continu β U V W) hsym hC0 hkb hφ hp hnorm hq0 hq1 H'
  refine ⟨C, hC0, hkb, φ, c, q, hφ, hp, hnorm, hq0, (pow_one q).le, fun f hf => ⟨fun j => ?_, fun lam hf0 hfl => ?_⟩⟩
  · have h1 := (AxePair.tous_pas_noyau (mesTranche U V W) hsym (kmeas (noyauT_continu β U V W)) hC0 hkb hφ le_rfl (sq_nonneg q) (fun g hg => by
      have := hb g hg
      rw [hnorm] at this
      rw [pow_one, pow_one, mul_one]
      calc _ ≤ _ := this
        _ = _ := by ring) f hf).2 j
    rw [pow_mul q]
    exact h1
  · have h1 := hb f hf
    have h2 : kernelCLM (noyauT β U V W) C (kmeas (noyauT_continu β U V W)) hC0 hkb (mesTranche U V W) (mesTranche U V W) f = lam • f := hfl
    rw [h2, norm_smul, mul_pow] at h1
    have h3 := le_of_mul_le_mul_right h1 (pow_pos (norm_pos_iff.2 hf0) 2)
    have h4 := le_of_pow_le_pow_left₀ two_ne_zero (mul_nonneg hp.le hq0) h3
    rw [pow_one, pow_one]
    calc |lam| ≤ c * q := h4
      _ = q * c := mul_comm _ _
      _ = _ := by rw [hnorm]; rfl

/-! ## The conclusions -/

/-- The three conclusions for the coupling `β`, with the length `n`.
(a) For all even `U, V, W ≥ 2 n`: `SortieR β U V W 1 (exp (-(1 / (5 n))))`, the gap `1 / (5 n)` per lattice step of the transfer operator of SU(2) on the section `U × V × W`.
(b) For every bounded measurable function of links contained in a cube of side `d`: one limit of its mean value along the periodic boxes, with an explicit error.
(c) For every rectangle `R × T` the limit of the Wilson loop satisfies `0 ≤ ν ≤ exp (-3 R T / (1400 n) ^ 2)`. -/
structure Conclusions (β : ℝ) (n : ℕ) : Prop where
  gap : ∀ U V W : ℕ, Even U → Even V → Even W → 2 * n ≤ U → 2 * n ≤ V → 2 * n ≤ W → Rectangles.SortieR β U V W 1 (Real.exp (-(1 / (5 * (n : ℝ)))))
  limit : ∀ (I : Type) (d : ℕ) (S : Limite4D.Cylindre.Support I d) (F : (I → unitary (Quaternion ℝ)) → ℝ) (M : ℝ), Measurable F → (∀ u, |F u| ≤ M) →
    ∃ ν : ℝ, Limite4D.Converge (Limite4D.Cylindre.moyenneLocale β S F) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ, max (260 * n) (2 * d + 1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |Limite4D.Cylindre.moyenneLocale β S F n₁ n₂ n₃ n₄ - ν| ≤ Limite4D.borne n d M m
  area : ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → ∃ ν : ℝ, Limite4D.Converge (Limite4D.Rectangle.Wilson β R T) ν ∧ 0 ≤ ν ∧ ν ≤ Real.exp (-(3 / (1400 * (n : ℝ)) ^ 2) * R * T) ∧
    ∀ a b c d m : ℕ, max (260 * n) (2 * max R T + 1) ≤ m → m ≤ a → m ≤ b → m ≤ c → m ≤ d →
      |Limite4D.Rectangle.Wilson β R T a b c d - ν| ≤ Limite4D.borne n (max R T) 1 m

/-! ## (a) The gap -/

theorem gap_of_state (β : ℝ) {m : ℕ} (hm : 0 < m) (st : State (boite β) m 3 (4 * m) (4 * m) (4 * m) 0.1582) {U V W : ℕ} (eU : Even U) (eV : Even V) (eW : Even W)
    (hU : 2 * (4 * m) ≤ U) (hV : 2 * (4 * m) ≤ V) (hW : 2 * (4 * m) ≤ W) : Rectangles.SortieR β U V W 1 (Real.exp (-(1 / (5 * ((4 * m : ℕ) : ℝ))))) := by
  obtain ⟨N₁, rfl⟩ := eU.two_dvd
  obtain ⟨N₂, rfl⟩ := eV.two_dvd
  obtain ⟨N₃, rfl⟩ := eW.two_dvd
  have h := boites β
  have st3 := free_cut h hm (cut_of_cube (a := N₁) (b := N₂) (c := N₃) (by omega) (by omega) (by omega) st)
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  refine sortie_of_ratio β _ _ _ (Real.exp_pos _).le ((Real.exp_lt_exp.2 (neg_neg_of_pos (by positivity))).trans_eq Real.exp_zero) fun {J l} hl => ?_
  have hl2 : ∀ k, 2 ≤ k → HasSum (fun j => (l j ^ 2) ^ k) (boite β k N₁ N₂ N₃) := fun k hk => by
    rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega)]
    simp only [← pow_mul]
    exact hl (2 * k) (by omega)
  obtain ⟨i, hi, a⟩ := gap_of_cut h (m := 2 * (2 * (2 * m))) (g := 2 * (1 / (5 * ((4 * m : ℕ) : ℝ)))) (by omega) free_factors (by norm_num) (by norm_num) (by positivity) (by
    have e : -(2 * (1 / (5 * ((4 * m : ℕ) : ℝ))) * ((2 * (2 * (2 * m)) : ℕ) : ℝ)) = -((32 : ℕ) / 40) := by push_cast; field_simp; norm_num
    rw [e]
    exact le_trans (by norm_num) (exp_fortieths 32)) st3 (fun j => sq_nonneg (l j)) (hl2 2 le_rfl).summable (fun k hk => (hl2 k hk).tsum_eq.symm)
  refine ⟨i, fun h0 => by simp [h0] at hi, fun j hj => le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_⟩
  rw [mul_pow, sq_abs, sq_abs, ← Real.exp_nat_mul]
  refine (a j hj).trans (le_of_eq ?_)
  congr 2
  push_cast
  ring

/-! ## The old test, for (b) and (c) -/

/-- Two rounds of lengthening go from the state on the section `(2n)³` to the test `Petite` of the package `D4` on the box `(4n)³ × 2n`, `(4n)⁴`: the excess is at most `2 · 0.3858 ^ 4 < 0.045`. -/
theorem petite_of_state (β : ℝ) {m : ℕ} (hm : 0 < m) (st : State (boite β) m 3 (4 * m) (4 * m) (4 * m) 0.1582) : QuatreVersSix.Petite (FHaar β) (4 * m) := by
  have h := boites β
  have s0 : CutAt (boite β) (8 * m) (8 * m) (8 * m) m 4 3 0.1582 := cut_of_cube (by omega) (by omega) (by omega) st
  have s2 := (s0.step h hm (by norm_num) le_rfl (by norm_num) (by norm_num) free_1a).step h hm (by norm_num) (by norm_num) (by norm_num) (by norm_num) free_1b
  unfold CutAt at s2
  rw [min_self] at s2
  obtain ⟨J, z, i, h0, hs, hz, hi, -, b⟩ := s2
  have up := b 4 le_rfl
  have low : z i ^ (8 * m) ≤ boite β (8 * m) (8 * m) (8 * m) (8 * m) := by
    rw [hz _ (by omega)]
    exact (summable_powers h0 one_le_two hs (by omega)).le_tsum i fun j _ => pow_nonneg (h0 j) _
  rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega)] at up low
  have hzi : 0 < z i ^ m := pow_pos hi m
  unfold QuatreVersSix.Petite FHaar
  rw [show 4 * m * 4 = 2 * (8 * m) by ring, show 4 * m * 2 = 2 * (m * 4) by ring]
  have l1 := Real.log_le_log (ZHaar_pos β _ _ _ _) up
  have l2 := Real.log_le_log (pow_pos hi _) low
  rw [Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow] at l1
  rw [Real.log_pow] at l2
  have l3 : Real.log (1 + 0.3858 ^ 4) ≤ 0.3858 ^ 4 := by
    have := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + 0.3858 ^ 4 by positivity)
    linarith
  push_cast at l1 l2
  have l4 : (0.3858 : ℝ) ^ 4 ≤ 0.029 := by norm_num
  linarith

/-! ## The common entry -/

/-- **The common entry point.** From the state with the number `0.1582` on the section `(2n)³`, `n = 4 m`, to the three conclusions. -/
theorem entree {β : ℝ} (hβ : 0 ≤ β) {m : ℕ} (hm : 0 < m) (st : State (boite β) m 3 (4 * m) (4 * m) (4 * m) 0.1582) : Conclusions β (4 * m) where
  gap U V W eU eV eW hU hV hW := gap_of_state β hm st eU eV eW hU hV hW
  limit I d S F M hF hM := Limite4D.Cylindre.limite_periodique_liens β hβ (by omega) (QuatreVersSix.cible_haar hβ (by omega) (petite_of_state β hm st)) S hF hM
  area R T hR hT := TYAube.loi_aire β hβ (by omega) (QuatreVersSix.cible_haar hβ (by omega) (petite_of_state β hm st)) R T hR hT

/-- A bound at the time `2 m` gives the state: the sum of the cubes is at most the power `3/2` of the sum of the squares. -/
theorem state_of_two {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {m : ℕ} (hm : 0 < m) {r L : ℝ} (hr : 0 ≤ r) (hL : 0 < L) (low : ∀ k, 2 ≤ k → L ^ k ≤ P k (4 * m) (4 * m) (4 * m))
    (start : P (2 * m) (4 * m) (4 * m) (4 * m) ≤ (1 + r ^ 2) * L ^ (2 * m)) : State P m 3 (4 * m) (4 * m) (4 * m) r := by
  classical
  obtain ⟨J, t, h0, hs, ht'⟩ := h.power (4 * m) (4 * m) (4 * m)
  have ht : ∀ k, 2 ≤ k → P k (4 * m) (4 * m) (4 * m) = ∑' j, t j ^ k := ht'
  obtain ⟨i, hi, -, hLi⟩ := exists_base h0 hs hL fun k hk => (low k hk).trans_eq (ht k hk)
  refine cube_of_bounds h hm (L := t i) hr hi (fun k hk => ?_) ?_
  · rw [ht k hk]
    exact (summable_powers h0 one_le_two hs hk).le_tsum i fun j _ => pow_nonneg (h0 j) _
  -- the family of the `m`-th powers, without its largest member
  obtain ⟨w, hw⟩ : ∃ w : J → ℝ, w = fun j => if j = i then 0 else t j ^ m := ⟨_, rfl⟩
  have w0 : ∀ j, 0 ≤ w j := fun j => by simp only [hw]; split_ifs; exacts [le_rfl, pow_nonneg (h0 j) m]
  have wt : ∀ j, w j ≤ t j ^ m := fun j => by simp only [hw]; split_ifs; exacts [pow_nonneg (h0 j) m, le_rfl]
  have ts : ∀ {k}, 2 ≤ k → Summable fun j => (t j ^ m) ^ k := fun {k} hk => by
    simp only [← pow_mul]
    exact summable_powers h0 one_le_two hs (hk.trans (Nat.le_mul_of_pos_left k hm))
  have ws : ∀ {k}, 2 ≤ k → Summable fun j => w j ^ k := fun {k} hk =>
    Summable.of_nonneg_of_le (fun j => pow_nonneg (w0 j) _) (fun j => pow_le_pow_left₀ (w0 j) (wt j) k) (ts hk)
  have split : ∀ k, 2 ≤ k → P (k * m) (4 * m) (4 * m) (4 * m) = t i ^ (k * m) + ∑' j, w j ^ k := fun k hk => by
    rw [ht (k * m) (hk.trans (Nat.le_mul_of_pos_right k hm)), (summable_powers h0 one_le_two hs (hk.trans (Nat.le_mul_of_pos_right k hm))).tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    simp only [hw]
    split_ifs
    · rw [zero_pow (by omega)]
    · rw [← pow_mul, mul_comm]
  have two : ∑' j, w j ^ 2 ≤ (r * t i ^ m) ^ 2 := by
    have := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hL.le hLi (2 * m)) (by linarith [pow_nonneg hr 2] : 0 ≤ 1 + r ^ 2)
    have e : (r * t i ^ m) ^ 2 = r ^ 2 * t i ^ (2 * m) := by rw [mul_pow, ← pow_mul, mul_comm m 2]
    rw [e]
    linarith [split 2 le_rfl]
  have R0 : 0 ≤ r * t i ^ m := mul_nonneg hr (pow_pos hi m).le
  have each : ∀ j, w j ≤ r * t i ^ m := fun j =>
    le_of_pow_le_pow_left₀ two_ne_zero R0 (((ws le_rfl).le_tsum j fun l _ => pow_nonneg (w0 l) _).trans two)
  have three : ∑' j, w j ^ 3 ≤ (r * t i ^ m) ^ 3 := by
    calc ∑' j, w j ^ 3 ≤ ∑' j, r * t i ^ m * w j ^ 2 := by
          refine (ws (by norm_num)).tsum_le_tsum (fun j => ?_) ((ws le_rfl).mul_left _)
          rw [pow_succ']
          exact mul_le_mul_of_nonneg_right (each j) (sq_nonneg _)
      _ = r * t i ^ m * ∑' j, w j ^ 2 := tsum_mul_left
      _ ≤ r * t i ^ m * (r * t i ^ m) ^ 2 := mul_le_mul_of_nonneg_left two R0
      _ = _ := by ring
  have e : (r * t i ^ m) ^ 3 = r ^ 3 * t i ^ (3 * m) := by rw [mul_pow, ← pow_mul, mul_comm m 3]
  rw [e] at three
  linarith [split 3 (by norm_num)]

/-- **The entry in terms of the partition function and of one number `lam`** (the largest eigenvalue of the transfer operator on the section `(2n)³` is such a number). If `lam > 0`,
`lam ^ (2k) ≤ Z(2n, 2n, 2n, 2k)` for all `k ≥ 2`, and `Z(2n, 2n, 2n, n) ≤ (1 + 0.1582 ^ 2) lam ^ n`, then the three conclusions hold with the length `n`. -/
theorem entree_lambda {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) {lam : ℝ} (hlam : 0 < lam) (low : ∀ k, 2 ≤ k → lam ^ (2 * k) ≤ ZHaar β (2 * n) (2 * n) (2 * n) (2 * k))
    (start : ZHaar β (2 * n) (2 * n) (2 * n) n ≤ (1 + 0.1582 ^ 2) * lam ^ n) : Conclusions β n := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  refine entree hβ hm (state_of_two (boites β) hm (L := lam ^ 2) (by norm_num) (pow_pos hlam 2) (fun k hk => ?_) ?_)
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega), ← pow_mul]
    exact low k hk
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega), ← pow_mul, show 2 * (2 * m) = 4 * m by ring]
    exact start

/-- **The entry in terms of the ground state.** `φ` is a normalised eigenfunction of the transfer kernel on the section `(2n)³`, with the eigenvalue `c` (`EstPropre`: `|c|` is the norm of the operator;
such a pair exists by `D4.ChaineHaar.existe_estPropre_norme`). If `Z(2n, 2n, 2n, n) ≤ (1 + 0.1582 ^ 2) c ^ n`, then the three conclusions hold with the length `n`. -/
theorem entree_valeur_propre {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) {φ : Rectangles.TrancheR (2 * n) (2 * n) (2 * n) → ℝ} {c : ℝ}
    (hφ : Noyau.EstPropre (mesTranche (2 * n) (2 * n) (2 * n)) (noyauT β (2 * n) (2 * n) (2 * n)) φ c)
    (start : ZHaar β (2 * n) (2 * n) (2 * n) n ≤ (1 + 0.1582 ^ 2) * c ^ n) : Conclusions β n :=
  entree_lambda hβ hn h4 (signe_estPropre_SU2Haar β _ _ _ hφ).1
    (fun k hk => by rw [ZHaar_cyc]; exact eigenvalue_pow_le (noyauT_continu β _ _ _) (noyauT_symm β _ _ _) hφ (by omega)) start

/-- **One box, for SU(2) in four dimensions, on the lattice, at fixed `β ≥ 0`.** If `Z(2n, 2n, 2n, 3n/2) ^ 4 ≤ 1.014 Z(2n, 2n, 2n, 2n) ^ 3` for one positive multiple `n` of 4, then the three conclusions hold at
the same `β`: the gap `1 / (5 n)`, one limit, and the area law. The hypothesis is not proved here. -/
theorem une_boite_rapport {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hR : ZHaar β (2 * n) (2 * n) (2 * n) (3 * n / 2) ^ 4 ≤ 1.014 * ZHaar β (2 * n) (2 * n) (2 * n) (2 * n) ^ 3) : Conclusions β n := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  refine entree hβ hm (start_without_twist (boites β) hm ?_ ?_)
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega)]
    exact ZHaar_pos β _ _ _ _
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega), boite_of_pos β (by omega) (by omega) (by omega) (by omega)]
    rwa [show 3 * (4 * m) / 2 = 2 * (3 * m) by omega] at hR

end Grand

#print axioms Grand.boites
#print axioms Grand.entree
#print axioms Grand.entree_lambda
#print axioms Grand.entree_valeur_propre
#print axioms Grand.une_boite_rapport
