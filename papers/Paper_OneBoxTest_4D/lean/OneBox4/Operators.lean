/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Test

/-!
# The test, from operators on Hilbert spaces

Hypothesis (T) of the text with the operators themselves (`TransferData` in `Statement4D.lean`) gives the form with eigenvalues which the proof uses. A bounded operator `T ≥ 0` with a trace class square is
compact, and it has a Hilbert basis of common eigenvectors with three commuting symmetric involutions which commute with it. The first two sections are copied from `test3d/OneBox/Operators.lean`;
the construction of the common basis is the same with three involutions instead of two.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D Filter Topology

variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-! ## A Hilbert–Schmidt operator is compact (copied from `test3d/OneBox/Operators.lean`) -/

theorem rank_one_compact [CompleteSpace H] (u v : H) : IsCompactOperator fun x : H => inner ℂ u x • v := by
  have h1 : IsCompactOperator (innerSL ℂ u) := isCompactOperator_of_locallyCompactSpace_dom (innerSL ℂ u)
  exact h1.clm_comp (ContinuousLinearMap.toSpanSingleton ℂ v)

/-- Parseval's identity in a Hilbert basis. -/
theorem parseval {J : Type} (e : HilbertBasis J ℂ H) (x : H) : HasSum (fun j => ‖inner ℂ (e j) x‖ ^ 2) (‖x‖ ^ 2) := by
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
        exact mul_le_mul (ht _ Finset.sdiff_disjoint) (sum_le_hasSum _ (fun j _ => sq_nonneg _) (parseval e x)) (Finset.sum_nonneg fun j _ => sq_nonneg _) (sq_nonneg ε)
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

/-- The part `u ± C u` of a vector. -/
def part (C : H →L[ℂ] H) (r : Bool) (u : H) : H := u + csign r • C u

theorem part_eigen {C : H →L[ℂ] H} (hC : ∀ v, C (C v) = v) (r : Bool) (u : H) : C (part C r u) = csign r • part C r u := by
  rw [part, map_add, map_smul, hC, smul_add, smul_smul, csign_sq, one_smul, add_comm]

theorem part_keep {S C : H →L[ℂ] H} (hSC : ∀ v, S (C v) = C (S v)) {m : ℂ} {u : H} (hu : S u = m • u) (r : Bool) : S (part C r u) = m • part C r u := by
  rw [part, map_add, map_smul, hSC, hu, map_smul, smul_add, smul_comm m]

theorem part_add (C : H →L[ℂ] H) (u : H) : part C false u + part C true u = (2 : ℂ) • u := by
  simp only [part, csign, Bool.false_eq_true, ite_false, ite_true, one_smul, neg_smul]
  module

/-- The common eigenspace. -/
def commonSpace (T : H →L[ℂ] H) (C : Fin 3 → (H →L[ℂ] H)) (i : ℂ × (Fin 3 → Bool)) : Submodule ℂ H :=
  Module.End.eigenspace (T : H →ₗ[ℂ] H) i.1 ⊓ ⨅ k, Module.End.eigenspace (C k : H →ₗ[ℂ] H) (csign (i.2 k))

theorem mem_commonSpace {T : H →L[ℂ] H} {C : Fin 3 → (H →L[ℂ] H)} {i : ℂ × (Fin 3 → Bool)} {v : H} :
    v ∈ commonSpace T C i ↔ T v = i.1 • v ∧ ∀ k, C k v = csign (i.2 k) • v := by
  simp only [commonSpace, Submodule.mem_inf, Submodule.mem_iInf, Module.End.mem_eigenspace_iff, ContinuousLinearMap.coe_coe]

/-- **Common Hilbert basis of eigenvectors** of a compact symmetric operator and three commuting symmetric involutions which commute with it. -/
theorem exists_common_basis [CompleteSpace H] {T : H →L[ℂ] H} {C : Fin 3 → (H →L[ℂ] H)} (hT : (T : H →ₗ[ℂ] H).IsSymmetric) (hc : IsCompactOperator T)
    (hC : ∀ k, (C k : H →ₗ[ℂ] H).IsSymmetric) (sq : ∀ k, C k * C k = 1) (cT : ∀ k, T * C k = C k * T) (cC : ∀ k l, C k * C l = C l * C k) :
    ∃ (J : Type) (e : HilbertBasis J ℂ H) (t : J → ℝ) (p : J → Fin 3 → Bool), ∀ j, T (e j) = (t j : ℂ) • e j ∧ ∀ k, C k (e j) = csign (p j k) • e j := by
  have hbot := ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hc hT
  have a : ∀ k v, C k (C k v) = v := fun k v => DFunLike.congr_fun (sq k) v
  have b : ∀ k v, T (C k v) = C k (T v) := fun k v => DFunLike.congr_fun (cT k) v
  have c : ∀ k l v, C k (C l v) = C l (C k v) := fun k l v => DFunLike.congr_fun (cC k l) v
  let S : ℂ × (Fin 3 → Bool) → Submodule ℂ H := commonSpace T C
  have hcl : ∀ i, IsClosed ((S i : Submodule ℂ H) : Set H) := fun i => by
    have : ((S i : Submodule ℂ H) : Set H) = {v | T v = i.1 • v} ∩ ⋂ k, {v | C k v = csign (i.2 k) • v} := by
      ext v
      simp only [Set.mem_inter_iff, Set.mem_iInter]
      exact mem_commonSpace
    rw [this]
    exact (isClosed_eq T.continuous (continuous_const_smul _)).inter (isClosed_iInter fun k => isClosed_eq (C k).continuous (continuous_const_smul _))
  have hcomp : ∀ i, CompleteSpace (S i) := fun i => (hcl i).completeSpace_coe
  -- a nonzero vector of `S i` forces `i.1` to be real
  have hreal : ∀ i {v : H}, v ∈ S i → v ≠ 0 → (starRingEnd ℂ) i.1 = i.1 := fun i v hv hv0 =>
    hT.conj_eigenvalue_eq_self (Module.End.hasEigenvalue_of_hasEigenvector ⟨Module.End.mem_eigenspace_iff.2 (mem_commonSpace.1 hv).1, hv0⟩)
  have horth : OrthogonalFamily ℂ (fun i => S i) fun i => (S i).subtypeₗᵢ := by
    intro i j hij v w
    change inner ℂ (v : H) (w : H) = 0
    by_cases hv0 : (v : H) = 0
    · rw [hv0, inner_zero_left]
    obtain ⟨v1, v2⟩ := mem_commonSpace.1 v.2
    obtain ⟨w1, w2⟩ := mem_commonSpace.1 w.2
    by_cases e1 : i.1 = j.1
    · obtain ⟨k, hk⟩ : ∃ k, i.2 k ≠ j.2 k := by
        by_contra hne
        push Not at hne
        exact hij (Prod.ext e1 (funext hne))
      exact inner_eigen (hC k) (v2 k) (w2 k) (csign_conj _) fun h => hk (csign_injective h)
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
      -- the eight parts of `u` are in the common eigenspaces
      have mem : ∀ s : Fin 3 → Bool, part (C 0) (s 0) (part (C 1) (s 1) (part (C 2) (s 2) u)) ∈ S (m, s) := fun s => by
        refine mem_commonSpace.2 ⟨part_keep (b 0) (part_keep (b 1) (part_keep (b 2) hu' _) _) _, fun k => ?_⟩
        fin_cases k
        · exact part_eigen (a 0) _ _
        · exact part_keep (c 1 0) (part_eigen (a 1) _ _) _
        · exact part_keep (c 2 0) (part_keep (c 2 1) (part_eigen (a 2) _ _) _) _
      have zero : ∀ r₀ r₁ r₂ : Bool, inner ℂ (part (C 0) r₀ (part (C 1) r₁ (part (C 2) r₂ u))) v = 0 := fun r₀ r₁ r₂ => hS _ (mem ![r₀, r₁, r₂])
      -- a vector is half the sum of its two parts
      have half : ∀ (k : Fin 3) (x : H), inner ℂ (part (C k) false x) v = 0 → inner ℂ (part (C k) true x) v = 0 → inner ℂ x v = 0 := fun k x h1 h2 => by
        have h4 : inner ℂ ((2 : ℂ) • x) v = 0 := by rw [← part_add (C k) x, inner_add_left, h1, h2, add_zero]
        rw [inner_smul_left] at h4
        exact (mul_eq_zero.1 h4).resolve_left (by simp)
      exact half 2 u (half 1 _ (half 0 _ (zero _ _ _) (zero _ _ _)) (half 0 _ (zero _ _ _) (zero _ _ _)))
        (half 1 _ (half 0 _ (zero _ _ _) (zero _ _ _)) (half 0 _ (zero _ _ _) (zero _ _ _)))
    rw [hbot] at hall
    exact (Submodule.mem_bot ℂ).1 hall
  refine ⟨Σ i, W i, HilbertBasis.mkOfOrthogonalEqBot ho hdense, fun a => a.1.1.re, fun a => a.1.2, fun a => ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  obtain ⟨v1, v2⟩ := mem_commonSpace.1 (B a.1 a.2).2
  have hn : ((B a.1 a.2 : S a.1) : H) ≠ 0 := fun h0 => by
    have h := (B a.1).orthonormal.1 a.2
    have h0' : B a.1 a.2 = 0 := Subtype.ext h0
    rw [h0', norm_zero] at h
    exact zero_ne_one h
  have hre : ((a.1.1.re : ℝ) : ℂ) = a.1.1 := Complex.conj_eq_iff_re.1 (hreal a.1 (B a.1 a.2).2 hn)
  exact ⟨by rw [hre]; exact v1, v2⟩

/-! ## From the operators to their eigenvalues -/

theorem insertion_apply {C : H →L[ℂ] H} {v : H} {p : Bool} (h : C v = csign p • v) (y : Bool) : (if y then C else 1) v = ((sg p y : ℝ) : ℂ) • v := by
  cases y
  · cases p <;> simp [sg]
  · rw [ite_eq_left rfl, h]
    cases p <;> simp [csign, sg]

theorem pow_apply_eigen {T : H →L[ℂ] H} {v : H} {t : ℝ} (h : T v = (t : ℂ) • v) (a : ℕ) : (T ^ a) v = ((t ^ a : ℝ) : ℂ) • v := by
  induction a with
  | zero => simp
  | succ a ih =>
    have e : (T ^ (a + 1)) v = T ((T ^ a) v) := by rw [pow_succ']; rfl
    rw [e, ih, map_smul, h, smul_smul]
    push_cast
    rw [pow_succ]

/-- The operators of hypothesis (T) have a common Hilbert basis of eigenvectors, and `Z` is the sum of the powers of the eigenvalues with the signs of the involutions. -/
theorem exists_spectrum [CompleteSpace H] {Z : Twist → (Fin 4 → ℕ) → ℝ} {m : Twist} {M : Fin 3 → ℕ} (D : TransferData Z m M H) :
    ∃ (J : Type) (e : HilbertBasis J ℂ H) (t : J → ℝ) (p : J → Fin 3 → Bool), (∀ j, D.T (e j) = (t j : ℂ) • e j) ∧ (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
      ∀ a, Even a → 0 < a → ∀ κ : Twist, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
        Z κ (Fin.cons a M : Fin 4 → ℕ) = ∑' j, (∏ i : Fin 3, OneBoxTest4D.sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a := by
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
  obtain ⟨J, e, t, p, h⟩ := exists_common_basis hT (compact_of_summable D.T e₀ (hsq e₀)) D.C_symm D.C_sq D.T_C D.C_C
  have hn : ∀ j, ‖e j‖ = 1 := fun j => e.orthonormal.1 j
  have hin : ∀ j (r : ℝ), Complex.reCLM (inner ℂ (e j) ((r : ℂ) • e j)) = r := fun j r => by
    rw [inner_smul_right, inner_self_eq_norm_sq_to_K, hn j]
    simp
  refine ⟨J, e, t, p, fun j => (h j).1, fun j => ?_, ?_, fun a ha ha0 κ hκ => ?_⟩
  · have h1 := D.T_pos.re_inner_nonneg_right (e j)
    rw [(h j).1] at h1
    change 0 ≤ Complex.reCLM (inner ℂ (e j) ((t j : ℂ) • e j)) at h1
    rwa [hin] at h1
  · refine (hsq e).congr fun j => ?_
    rw [(h j).1, norm_smul, hn j, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  · have h1 := ((D.trace a ha ha0 κ hκ) e).mapL Complex.reCLM
    have h2 : HasSum (fun j => (∏ i : Fin 3, OneBoxTest4D.sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a) (Z κ (Fin.cons a M : Fin 4 → ℕ)) := by
      refine h1.congr_fun fun j => ?_
      rw [Fin.prod_univ_three]
      change sg (p j 0) (κ p01) * sg (p j 1) (κ p02) * sg (p j 2) (κ p03) * t j ^ a = _
      have e1 : ((if κ p01 then D.C 0 else 1) * (if κ p02 then D.C 1 else 1) * (if κ p03 then D.C 2 else 1) * D.T ^ a) (e j) =
          ((sg (p j 0) (κ p01) * sg (p j 1) (κ p02) * sg (p j 2) (κ p03) * t j ^ a : ℝ) : ℂ) • e j := by
        change (if κ p01 then D.C 0 else 1) ((if κ p02 then D.C 1 else 1) ((if κ p03 then D.C 2 else 1) ((D.T ^ a) (e j)))) = _
        rw [pow_apply_eigen (h j).1]
        simp only [map_smul, insertion_apply ((h j).2 2), insertion_apply ((h j).2 1), insertion_apply ((h j).2 0), smul_smul]
        push_cast
        congr 1
        ring
      exact ((congrArg (fun v => Complex.reCLM (inner ℂ (e j) v)) e1).trans (hin j _)).symm
    exact h2.tsum_eq.symm

/-- (S) and (T) with operators give (S) and (T) with eigenvalues. -/
theorem family_of_operators {Z : Twist → (Fin 4 → ℕ) → ℝ} (hS : AxisSymmetric Z) (hT : HasTransferOperators Z) : TwistedFamily Z where
  symmetry := hS
  transfer m M hM := by
    obtain ⟨H', _, _, _, ⟨D⟩⟩ := hT m M hM
    obtain ⟨J, -, t, p, -, h0, hs, ht⟩ := exists_spectrum D
    exact ⟨J, t, p, h0, hs, ht⟩

/-- From the gap for the eigenvalues to the gap for the operator. -/
theorem operatorGap_of_eigenvalues {T : H →L[ℂ] H} (hT : (T : H →ₗ[ℂ] H).IsSymmetric) {J : Type} (e : HilbertBasis J ℂ H) {t : J → ℝ} (ht : ∀ j, T (e j) = (t j : ℂ) • e j) (h0 : ∀ j, 0 ≤ t j)
    {g : ℝ} (hg : Gap t g) : OperatorGap T g := by
  obtain ⟨i, hi, a⟩ := hg
  refine ⟨e i, t i, e.orthonormal.1 i, hi, ht i, fun v hv => ?_⟩
  refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
  rw [mul_pow]
  refine hasSum_le (fun j => ?_) (parseval e (T v)) ((parseval e v).mul_left _)
  have hs : inner ℂ (e j) (T v) = (t j : ℂ) * inner ℂ (e j) v := by
    have h3 : inner ℂ (T (e j)) v = inner ℂ (e j) (T v) := hT (e j) v
    rw [← h3, ht j, inner_smul_left]
    simp
  rw [hs, norm_mul, mul_pow]
  by_cases hj : j = i
  · rw [hj, hv]; simp
  · refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg _)
    rw [Complex.norm_real, Real.norm_eq_abs, sq_abs]
    exact pow_le_pow_left₀ (h0 j) (a j hj) 2

/-- The eigenvalues of the operator without twist give the traces of the statement. -/
theorem traces_of_operators [CompleteSpace H] {Z : Twist → (Fin 4 → ℕ) → ℝ} {M : ℕ} (D : TransferData Z (fun _ => false) ![M, M, M] H) {g : ℝ}
    (G : ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) → Gap t g) : OperatorGap D.T g := by
  obtain ⟨J, e, t, p, h1, h0, hs, ht⟩ := exists_spectrum D
  refine operatorGap_of_eigenvalues D.T_pos.isSymmetric e h1 h0 (G ⟨h0, hs, fun a ha ha0 => ?_⟩)
  have := ht a ha ha0 (fun _ => false) fun _ _ => rfl
  simp only [sign_false, Finset.prod_const_one, one_mul] at this
  exact this

/-- (T) without twist, as a special case of (T) with twists: the three involutions are the identity. -/
def withTwists {Z : (Fin 4 → ℕ) → ℝ} {M : Fin 3 → ℕ} (D : TransferDataWithoutTwist Z M H) (m : Twist) : TransferData (fun _ => Z) m M H where
  T := D.T
  C _ := 1
  T_pos := D.T_pos
  C_symm _ _ _ := rfl
  C_sq _ := mul_one 1
  T_C _ := by rw [mul_one, one_mul]
  C_C _ _ := rfl
  sq_trace := D.sq_trace
  trace a ha ha0 κ _ := by
    simp only [ite_self, mul_one, one_mul]
    exact D.trace a ha ha0

end OneBox4
