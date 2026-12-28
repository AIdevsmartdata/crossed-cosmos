/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Abstract

/-!
# The one-box test, from operators on Hilbert spaces

Hypothesis (T) of the text is written here with the operators themselves: for each section and each twist `x` of the axis 0 there are a Hilbert space `H`, a bounded operator `T ≥ 0` and two self-adjoint
involutions `C₁`, `C₂` which commute with `T` and with each other, such that `T ^ 2` is trace class and the partition functions with the four twists `y`, `z` are the traces of `C₂ ^ y C₁ ^ z T ^ a`, for every
length `a ≥ 2` which is a multiple of `d`. The trace of `S` is `∑ ⟨e_j, S e_j⟩` over any Hilbert basis (`HasTrace`).
-/

noncomputable section

namespace OneBox

open Filter Topology

variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- `S` has the trace `τ`: the sum of the diagonal elements is `τ` in every Hilbert basis. -/
def HasTrace (S : H →L[ℂ] H) (τ : ℝ) : Prop := ∀ {J : Type} (e : HilbertBasis J ℂ H), HasSum (fun j => inner ℂ (e j) (S (e j))) (τ : ℂ)

/-- `C` if the twist is present, `1` otherwise. -/
def insertion (C : H →L[ℂ] H) (y : Bool) : H →L[ℂ] H := if y then C else 1

/-- **Hypothesis (T)** for the section `b × c`, with the twist `x` of the axis 0, which is the time. -/
structure TransferData (d : ℕ) (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (x : Bool) (b c : ℕ) (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] where
  T : H →L[ℂ] H
  C₁ : H →L[ℂ] H
  C₂ : H →L[ℂ] H
  T_pos : T.IsPositive
  C₁_symm : (C₁ : H →ₗ[ℂ] H).IsSymmetric
  C₂_symm : (C₂ : H →ₗ[ℂ] H).IsSymmetric
  C₁_sq : C₁ * C₁ = 1
  C₂_sq : C₂ * C₂ = 1
  T_C₁ : T * C₁ = C₁ * T
  T_C₂ : T * C₂ = C₂ * T
  C₁_C₂ : C₁ * C₂ = C₂ * C₁
  sq_trace : ∃ τ : ℝ, HasTrace (T ^ 2) τ
  trace : ∀ {a : ℕ}, d ∣ a → 2 ≤ a → ∀ y z : Bool, HasTrace (insertion C₂ y * insertion C₁ z * T ^ a) (Z x y z a b c)

/-! ## A Hilbert–Schmidt operator is compact -/

theorem rank_one_compact [CompleteSpace H] (u v : H) : IsCompactOperator fun x : H => inner ℂ u x • v := by
  have h1 : IsCompactOperator (innerSL ℂ u) := isCompactOperator_of_locallyCompactSpace_dom (innerSL ℂ u)
  exact h1.clm_comp (ContinuousLinearMap.toSpanSingleton ℂ v)

theorem compact_of_summable [CompleteSpace H] (T : H →L[ℂ] H) {J : Type} (e : HilbertBasis J ℂ H) (hs : Summable fun j => ‖T (e j)‖ ^ 2) : IsCompactOperator T := by
  classical
  -- finite rank approximations
  let F : Finset J → H →L[ℂ] H := fun s => ∑ j ∈ s, (innerSL ℂ (e j)).smulRight (T (e j))
  have hF : ∀ s x, F s x = ∑ j ∈ s, inner ℂ (e j) x • T (e j) := fun s x => by
    simp [F]
  have hcomp : ∀ s, IsCompactOperator (F s) := fun s => by
    have h : (F s : H → H) = fun x => ∑ j ∈ s, inner ℂ (e j) x • T (e j) := funext (hF s)
    rw [h]
    induction s using Finset.induction_on with
    | empty =>
      simp only [Finset.sum_empty]
      exact isCompactOperator_zero
    | insert j s hj ih =>
      simp only [Finset.sum_insert hj]
      exact (rank_one_compact (e j) (T (e j))).add (ih (funext (hF s)))
  have hT : ∀ x, HasSum (fun j => inner ℂ (e j) x • T (e j)) (T x) := fun x => by
    have := (e.hasSum_repr x).mapL T
    simpa [e.repr_apply_apply] using this
  have hP : ∀ x, HasSum (fun j => ‖inner ℂ (e j) x‖ ^ 2) (‖x‖ ^ 2) := fun x => by
    have h := (e.hasSum_inner_mul_inner x x).mapL Complex.reCLM
    have h2 : (Complex.reCLM (inner ℂ x x) : ℝ) = ‖x‖ ^ 2 := by
      rw [inner_self_eq_norm_sq_to_K]
      simp [← Complex.ofReal_pow]
    rw [h2] at h
    refine h.congr_fun fun j => ?_
    have hc : inner ℂ x (e j) = (starRingEnd ℂ) (inner ℂ (e j) x) := (inner_conj_symm _ _).symm
    rw [hc, Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.reCLM_apply, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  -- the norm of the rest
  have hrest : ∀ (s : Finset J) (ε : ℝ), 0 < ε → (∀ t : Finset J, Disjoint t s → ∑ j ∈ t, ‖T (e j)‖ ^ 2 ≤ ε ^ 2) → ‖F s - T‖ ≤ ε := fun s ε hε ht => by
    refine ContinuousLinearMap.opNorm_le_bound _ hε.le fun x => ?_
    rw [sub_apply, hF, norm_sub_rev]
    have hlim : Tendsto (fun t : Finset J => ‖∑ j ∈ t, inner ℂ (e j) x • T (e j) - ∑ j ∈ s, inner ℂ (e j) x • T (e j)‖) atTop (𝓝 ‖T x - ∑ j ∈ s, inner ℂ (e j) x • T (e j)‖) :=
      ((hT x).sub_const _).norm
    refine le_of_tendsto hlim ?_
    filter_upwards [eventually_ge_atTop s] with t hst
    rw [← Finset.sum_sdiff hst, add_sub_cancel_right]
    calc ‖∑ j ∈ t \ s, inner ℂ (e j) x • T (e j)‖ ≤ ∑ j ∈ t \ s, ‖T (e j)‖ * ‖inner ℂ (e j) x‖ := (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => by rw [norm_smul, mul_comm])
      _ ≤ ε * ‖x‖ := by
        refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ((Finset.sum_mul_sq_le_sq_mul_sq _ _ _).trans ?_)
        rw [mul_pow]
        exact mul_le_mul (ht _ Finset.sdiff_disjoint) (sum_le_hasSum _ (fun j _ => sq_nonneg _) (hP x)) (Finset.sum_nonneg fun j _ => sq_nonneg _) (sq_nonneg ε)
  refine isCompactOperator_of_tendsto (l := atTop) (F := F) ?_ (Eventually.of_forall hcomp)
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨s, h⟩ := summable_iff_vanishing_norm.1 hs ((ε / 2) ^ 2) (by positivity)
  refine ⟨s, fun t hst => ?_⟩
  rw [dist_eq_norm]
  refine (hrest t (ε / 2) (by positivity) fun u hu => ?_).trans_lt (by linarith)
  have := h u (hu.mono_right hst)
  exact (le_abs_self _).trans this.le

/-! ## Common eigenvectors -/

/-- The sign `1` for `false`, `-1` for `true`, as a complex number. -/
def csign (p : Bool) : ℂ := if p then -1 else 1

theorem csign_sq (p : Bool) : csign p * csign p = 1 := by cases p <;> norm_num [csign]

theorem csign_conj (p : Bool) : (starRingEnd ℂ) (csign p) = csign p := by cases p <;> simp [csign]

theorem csign_injective {p q : Bool} (h : csign p = csign q) : p = q := by
  cases p <;> cases q <;> first | rfl | (exfalso; norm_num [csign] at h)

/-- Eigenvectors of a symmetric operator with two different real eigenvalues are orthogonal. -/
theorem inner_eigen {S : H →L[ℂ] H} (hS : (S : H →ₗ[ℂ] H).IsSymmetric) {u v : H} {m n : ℂ} (hu : S u = m • u) (hv : S v = n • v) (hm : (starRingEnd ℂ) m = m) (hmn : m ≠ n) :
    inner ℂ u v = 0 := by
  have h : inner ℂ (S u) v = inner ℂ u (S v) := hS u v
  rw [hu, hv, inner_smul_left, inner_smul_right, hm] at h
  have h2 : (m - n) * inner ℂ u v = 0 := by rw [sub_mul, h, sub_self]
  exact (mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 hmn)

/-- A vector orthogonal to a Hilbert basis is zero. -/
theorem zero_of_basis {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℂ E] {J : Type} (b : HilbertBasis J ℂ E) {v : E} (h : ∀ j, inner ℂ (b j) v = 0) : v = 0 := by
  have h1 := b.hasSum_inner_mul_inner v v
  simp only [h, mul_zero] at h1
  exact inner_self_eq_zero.1 (h1.unique hasSum_zero)

/-- The common eigenspace. -/
def commonSpace (T C₁ C₂ : H →L[ℂ] H) (i : ℂ × Bool × Bool) : Submodule ℂ H :=
  Module.End.eigenspace (T : H →ₗ[ℂ] H) i.1 ⊓ (Module.End.eigenspace (C₂ : H →ₗ[ℂ] H) (csign i.2.1) ⊓ Module.End.eigenspace (C₁ : H →ₗ[ℂ] H) (csign i.2.2))

theorem mem_commonSpace {T C₁ C₂ : H →L[ℂ] H} {i : ℂ × Bool × Bool} {v : H} :
    v ∈ commonSpace T C₁ C₂ i ↔ T v = i.1 • v ∧ C₂ v = csign i.2.1 • v ∧ C₁ v = csign i.2.2 • v := by
  simp only [commonSpace, Submodule.mem_inf, Module.End.mem_eigenspace_iff, ContinuousLinearMap.coe_coe]

/-- **Common Hilbert basis of eigenvectors** of a compact symmetric operator and two commuting symmetric involutions which commute with it. -/
theorem exists_common_basis [CompleteSpace H] {T C₁ C₂ : H →L[ℂ] H} (hT : (T : H →ₗ[ℂ] H).IsSymmetric) (hc : IsCompactOperator T)
    (h1 : (C₁ : H →ₗ[ℂ] H).IsSymmetric) (h2 : (C₂ : H →ₗ[ℂ] H).IsSymmetric) (s1 : C₁ * C₁ = 1) (s2 : C₂ * C₂ = 1) (c1 : T * C₁ = C₁ * T) (c2 : T * C₂ = C₂ * T) (c12 : C₁ * C₂ = C₂ * C₁) :
    ∃ (J : Type) (e : HilbertBasis J ℂ H) (t : J → ℝ) (p q : J → Bool), ∀ j, T (e j) = (t j : ℂ) • e j ∧ C₂ (e j) = csign (p j) • e j ∧ C₁ (e j) = csign (q j) • e j := by
  have hbot := ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hc hT
  have a1 : ∀ v, C₁ (C₁ v) = v := fun v => DFunLike.congr_fun s1 v
  have a2 : ∀ v, C₂ (C₂ v) = v := fun v => DFunLike.congr_fun s2 v
  have b1 : ∀ v, T (C₁ v) = C₁ (T v) := fun v => DFunLike.congr_fun c1 v
  have b2 : ∀ v, T (C₂ v) = C₂ (T v) := fun v => DFunLike.congr_fun c2 v
  have b12 : ∀ v, C₁ (C₂ v) = C₂ (C₁ v) := fun v => DFunLike.congr_fun c12 v
  let S : ℂ × Bool × Bool → Submodule ℂ H := commonSpace T C₁ C₂
  have hcl : ∀ i, IsClosed ((S i : Submodule ℂ H) : Set H) := fun i => by
    have : ((S i : Submodule ℂ H) : Set H) = {v | T v = i.1 • v} ∩ ({v | C₂ v = csign i.2.1 • v} ∩ {v | C₁ v = csign i.2.2 • v}) := by
      ext v; exact mem_commonSpace
    rw [this]
    exact (isClosed_eq T.continuous (continuous_const_smul _)).inter ((isClosed_eq C₂.continuous (continuous_const_smul _)).inter (isClosed_eq C₁.continuous (continuous_const_smul _)))
  have hcomp : ∀ i, CompleteSpace (S i) := fun i => (hcl i).completeSpace_coe
  -- a nonzero vector of `S i` forces `i.1` to be real
  have hreal : ∀ i {v : H}, v ∈ S i → v ≠ 0 → (starRingEnd ℂ) i.1 = i.1 := fun i v hv hv0 =>
    hT.conj_eigenvalue_eq_self (Module.End.hasEigenvalue_of_hasEigenvector ⟨Module.End.mem_eigenspace_iff.2 (mem_commonSpace.1 hv).1, hv0⟩)
  have horth : OrthogonalFamily ℂ (fun i => S i) fun i => (S i).subtypeₗᵢ := by
    intro i j hij v w
    change inner ℂ (v : H) (w : H) = 0
    by_cases hv0 : (v : H) = 0
    · rw [hv0, inner_zero_left]
    obtain ⟨v1, v2, v3⟩ := mem_commonSpace.1 v.2
    obtain ⟨w1, w2, w3⟩ := mem_commonSpace.1 w.2
    by_cases e1 : i.1 = j.1
    · by_cases e2 : i.2.1 = j.2.1
      · by_cases e3 : i.2.2 = j.2.2
        · exact absurd (Prod.ext e1 (Prod.ext e2 e3)) hij
        · exact inner_eigen h1 v3 w3 (csign_conj _) fun h => e3 (csign_injective h)
      · exact inner_eigen h2 v2 w2 (csign_conj _) fun h => e2 (csign_injective h)
    · exact inner_eigen hT v1 w1 (hreal i v.2 hv0) e1
  choose W B hB using fun i => exists_hilbertBasis ℂ (S i)
  have ho := horth.orthonormal_sigma_orthonormal (v_family := fun i => B i) fun i => (B i).orthonormal
  have hdense : (Submodule.span ℂ (Set.range fun a : Σ i, W i => (S a.1).subtypeₗᵢ (B a.1 a.2)))ᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro v hv
    have hv' : ∀ a : Σ i, W i, inner ℂ ((B a.1 a.2 : S a.1) : H) v = 0 := fun a => (Submodule.mem_orthogonal _ v).1 hv _ (Submodule.subset_span ⟨a, rfl⟩)
    -- `v` is orthogonal to every common eigenspace
    have hS : ∀ i {u : H}, u ∈ S i → inner ℂ u v = 0 := fun i u hu => by
      have p0 : (S i).orthogonalProjectionOnto v = 0 := zero_of_basis (B i) fun j => (Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left _ v).trans (hv' ⟨i, j⟩)
      have := Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left (K := S i) ⟨u, hu⟩ v
      rw [← this, p0, inner_zero_right]
    have hall : v ∈ (⨆ m, Module.End.eigenspace (T : H →ₗ[ℂ] H) m)ᗮ := by
      rw [Submodule.mem_orthogonal]
      intro u hu
      refine Submodule.iSup_induction _ (motive := fun u => inner ℂ u v = 0) hu (fun m u hu => ?_) (inner_zero_left _) fun x y hx hy => by rw [inner_add_left, hx, hy, add_zero]
      have hu' : T u = m • u := Module.End.mem_eigenspace_iff.1 hu
      -- the four parts of `u`
      obtain ⟨A, hA⟩ : ∃ A : Bool → H, ∀ r, A r = u + csign r • C₁ u := ⟨_, fun _ => rfl⟩
      obtain ⟨P, hP⟩ : ∃ P : Bool → Bool → H, ∀ s r, P s r = A r + csign s • C₂ (A r) := ⟨_, fun _ _ => rfl⟩
      have A1 : ∀ r, C₁ (A r) = csign r • A r := fun r => by
        rw [hA, map_add, map_smul, a1, smul_add, smul_smul, csign_sq, one_smul, add_comm]
      have A2 : ∀ r, T (A r) = m • A r := fun r => by
        rw [hA, map_add, map_smul, b1, hu', map_smul, smul_add, smul_comm m]
      have part : ∀ s r : Bool, P s r ∈ S (m, s, r) := fun s r => by
        refine mem_commonSpace.2 ⟨?_, ?_, ?_⟩
        · change T (P s r) = m • P s r
          rw [hP, map_add, map_smul, b2, A2, map_smul, smul_add, smul_comm m]
        · change C₂ (P s r) = csign s • P s r
          rw [hP, map_add, map_smul, a2, smul_add, smul_smul, csign_sq, one_smul, add_comm]
        · change C₁ (P s r) = csign r • P s r
          rw [hP, map_add, map_smul, b12, A1, map_smul, smul_add, smul_comm (csign r)]
      have sum4 : P false false + P false true + (P true false + P true true) = (4 : ℂ) • u := by
        simp only [hP, hA, csign, Bool.false_eq_true, ite_false, ite_true, one_smul, neg_smul, map_add, map_neg]
        module
      have h4 : inner ℂ ((4 : ℂ) • u) v = 0 := by
        rw [← sum4, inner_add_left, inner_add_left, inner_add_left, hS _ (part false false), hS _ (part false true), hS _ (part true false), hS _ (part true true)]
        simp
      rw [inner_smul_left] at h4
      exact (mul_eq_zero.1 h4).resolve_left (by simp)
    rw [hbot] at hall
    exact (Submodule.mem_bot ℂ).1 hall
  refine ⟨Σ i, W i, HilbertBasis.mkOfOrthogonalEqBot ho hdense, fun a => a.1.1.re, fun a => a.1.2.1, fun a => a.1.2.2, fun a => ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  obtain ⟨v1, v2, v3⟩ := mem_commonSpace.1 (B a.1 a.2).2
  have hn : ((B a.1 a.2 : S a.1) : H) ≠ 0 := fun h0 => by
    have h := (B a.1).orthonormal.1 a.2
    have h0' : B a.1 a.2 = 0 := Subtype.ext h0
    rw [h0', norm_zero] at h
    exact zero_ne_one h
  have hre : ((a.1.1.re : ℝ) : ℂ) = a.1.1 := Complex.conj_eq_iff_re.1 (hreal a.1 (B a.1 a.2).2 hn)
  exact ⟨by rw [hre]; exact v1, v2, v3⟩

/-! ## From the operators to their eigenvalues -/

theorem insertion_apply {C : H →L[ℂ] H} {v : H} {p : Bool} (h : C v = csign p • v) (y : Bool) : insertion C y v = ((sg p y : ℝ) : ℂ) • v := by
  cases y
  · cases p <;> simp [insertion, sg]
  · rw [show insertion C true = C from rfl, h]
    cases p <;> simp [csign, sg]

theorem pow_apply_eigen {T : H →L[ℂ] H} {v : H} {t : ℝ} (h : T v = (t : ℂ) • v) (a : ℕ) : (T ^ a) v = ((t ^ a : ℝ) : ℂ) • v := by
  induction a with
  | zero => simp
  | succ a ih =>
    have e : (T ^ (a + 1)) v = T ((T ^ a) v) := by rw [pow_succ']; rfl
    rw [e, ih, map_smul, h, smul_smul]
    push_cast
    rw [pow_succ]

/-- The operators of hypothesis (T) have a common Hilbert basis of eigenvectors, and the eigenvalues form a `Spectrum`. -/
theorem TransferData.exists_spectrum [CompleteSpace H] {d : ℕ} {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} {x : Bool} {b c : ℕ} (D : TransferData d Z x b c H) :
    ∃ (J : Type) (e : HilbertBasis J ℂ H) (t : J → ℝ) (p q : J → Bool), (∀ j, D.T (e j) = (t j : ℂ) • e j) ∧ Spectrum d Z x b c t p q := by
  have hT : (D.T : H →ₗ[ℂ] H).IsSymmetric := D.T_pos.isSymmetric
  -- the trace of `T ^ 2`
  have hsq : ∀ {J : Type} (e : HilbertBasis J ℂ H), Summable fun j => ‖D.T (e j)‖ ^ 2 := fun {J} e => by
    obtain ⟨τ, hτ⟩ := D.sq_trace
    have h := (hτ e).mapL Complex.reCLM
    refine (h.congr_fun fun j => ?_).summable
    have e1 : (D.T ^ 2) (e j) = D.T (D.T (e j)) := by simp [pow_two]
    have e2 : inner ℂ (e j) (D.T (D.T (e j))) = inner ℂ (D.T (e j)) (D.T (e j)) := (hT (e j) (D.T (e j))).symm
    rw [e1, e2, inner_self_eq_norm_sq_to_K]
    simp [← Complex.ofReal_pow]
  obtain ⟨w₀, e₀, -⟩ := exists_hilbertBasis ℂ H
  obtain ⟨J, e, t, p, q, h⟩ := exists_common_basis hT (compact_of_summable D.T e₀ (hsq e₀)) D.C₁_symm D.C₂_symm D.C₁_sq D.C₂_sq D.T_C₁ D.T_C₂ D.C₁_C₂
  have hn : ∀ j, ‖e j‖ = 1 := fun j => e.orthonormal.1 j
  have hin : ∀ j (r : ℝ), Complex.reCLM (inner ℂ (e j) ((r : ℂ) • e j)) = r := fun j r => by
    rw [inner_smul_right, inner_self_eq_norm_sq_to_K, hn j]
    simp
  refine ⟨J, e, t, p, q, fun j => (h j).1, fun j => ?_, ?_, fun {a} ha ha0 y z => ?_⟩
  · have h1 := D.T_pos.re_inner_nonneg_right (e j)
    rw [(h j).1] at h1
    change 0 ≤ Complex.reCLM (inner ℂ (e j) ((t j : ℂ) • e j)) at h1
    rwa [hin] at h1
  · refine (hsq e).congr fun j => ?_
    rw [(h j).1, norm_smul, hn j, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  · have h1 := ((D.trace ha ha0 y z) e).mapL Complex.reCLM
    have h2 : HasSum (fun j => sg (p j) y * sg (q j) z * t j ^ a) (Z x y z a b c) := by
      refine h1.congr_fun fun j => ?_
      have e1 : (insertion D.C₂ y * insertion D.C₁ z * D.T ^ a) (e j) = ((sg (p j) y * sg (q j) z * t j ^ a : ℝ) : ℂ) • e j := by
        change insertion D.C₂ y (insertion D.C₁ z ((D.T ^ a) (e j))) = _
        rw [pow_apply_eigen (h j).1, map_smul, insertion_apply (h j).2.2, map_smul, map_smul, insertion_apply (h j).2.1, smul_smul, smul_smul]
        push_cast
        congr 1
        ring
      rw [e1, hin]
    exact h2.tsum_eq.symm

/-- **The test with operators.** Assume (S), and (T) in the form `TransferData`, for all lengths which are multiples of `d` and at least 2. Under the two inequalities on the boxes
`(3n/2) × 2n × 2n` and `2n × 2n × 2n`, `2 d ∣ n`, the transfer operator `T` without twist on the section `M₁ × M₂`, for all multiples `M₁, M₂ ≥ 6 n` of `d`, has a unit eigenvector `Ω` with an eigenvalue
`lam > 0`, and `‖T v‖ ≤ lam exp (-1 / (10 n)) ‖v‖` for every `v` orthogonal to `Ω`. Theorem 1 of the text is the case `M₁ = M₂ ≥ 8 n`, with `1 / (12 n)`. -/
theorem one_box_test_operators {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ}
    (symm01 : ∀ (x y z : Bool) {a b c : ℕ}, d ∣ a → d ∣ b → d ∣ c → 2 ≤ a → 2 ≤ b → 2 ≤ c → Z x y z a b c = Z y x z b a c)
    (symm12 : ∀ (x y z : Bool) {a b c : ℕ}, d ∣ a → d ∣ b → d ∣ c → 2 ≤ a → 2 ≤ b → 2 ≤ c → Z x y z a b c = Z x z y a c b)
    (transfer : ∀ (x : Bool) {b c : ℕ}, d ∣ b → d ∣ c → 2 ≤ b → 2 ≤ c →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (TransferData d Z x b c H))
    {n : ℕ} (hn : 0 < n) (hdn : 2 * d ∣ n) (hpos : 0 < flux Z false false false (2 * n) (2 * n) (2 * n))
    (h1 : flux Z false false false (3 * n / 2) (2 * n) (2 * n) ^ 4 ≤ 1.026 * flux Z false false false (2 * n) (2 * n) (2 * n) ^ 3)
    (h2 : flux Z false true false (3 * n / 2) (2 * n) (2 * n) ≤ 1 / 10 * flux Z false false false (3 * n / 2) (2 * n) (2 * n))
    {M₁ M₂ : ℕ} (hd₁ : d ∣ M₁) (hd₂ : d ∣ M₂) (hM₁ : 6 * n ≤ M₁) (hM₂ : 6 * n ≤ M₂) [CompleteSpace H] (D : TransferData d Z false M₁ M₂ H) :
    ∃ (Ω : H) (lam : ℝ), ‖Ω‖ = 1 ∧ 0 < lam ∧ D.T Ω = (lam : ℂ) • Ω ∧ ∀ v, inner ℂ Ω v = 0 → ‖D.T v‖ ≤ lam * Real.exp (-(1 / (10 * n))) * ‖v‖ := by
  have hZ : TwistedFamily d Z := ⟨symm01, symm12, fun x b c hb hc hb0 hc0 => by
    obtain ⟨H', _, _, _, ⟨D'⟩⟩ := transfer x hb hc hb0 hc0
    obtain ⟨J, -, t, p, q, -, s⟩ := D'.exists_spectrum
    exact ⟨J, t, p, q, s⟩⟩
  obtain ⟨J, e, t, p, q, ht, s⟩ := D.exists_spectrum
  obtain ⟨i, hi, a⟩ := one_box_test_rectangles hd hZ hn hdn hpos h1 h2 hd₁ hd₂ hM₁ hM₂ s
  refine ⟨e i, t i, e.orthonormal.1 i, hi, ht i, fun v hv => ?_⟩
  have hP : ∀ u : H, HasSum (fun j => ‖inner ℂ (e j) u‖ ^ 2) (‖u‖ ^ 2) := fun u => by
    have h := (e.hasSum_inner_mul_inner u u).mapL Complex.reCLM
    have h2 : (Complex.reCLM (inner ℂ u u) : ℝ) = ‖u‖ ^ 2 := by
      rw [inner_self_eq_norm_sq_to_K]
      simp [← Complex.ofReal_pow]
    rw [h2] at h
    refine h.congr_fun fun j => ?_
    have hc : inner ℂ u (e j) = (starRingEnd ℂ) (inner ℂ (e j) u) := (inner_conj_symm _ _).symm
    rw [hc, Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.reCLM_apply, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
  rw [mul_pow]
  refine hasSum_le (fun j => ?_) (hP (D.T v)) ((hP v).mul_left _)
  have hs : inner ℂ (e j) (D.T v) = (t j : ℂ) * inner ℂ (e j) v := by
    have h3 : inner ℂ (D.T (e j)) v = inner ℂ (e j) (D.T v) := D.T_pos.isSymmetric (e j) v
    rw [← h3, ht j, inner_smul_left]
    simp
  rw [hs, norm_mul, mul_pow]
  by_cases hj : j = i
  · rw [hj, hv]; simp
  · refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg _)
    rw [Complex.norm_real, Real.norm_eq_abs, sq_abs]
    exact pow_le_pow_left₀ (s.nonneg j) (a j hj) 2

end OneBox
