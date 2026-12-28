/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Operators

/-!
# From eigenvalues to operators

The eigenvalues of `T` and the signs of the three involutions on common eigenvectors are realised by diagonal operators on `ℓ²`. So the two forms of hypothesis (T), with eigenvalues (`TwistedFamily`) and with
operators (`TransferData`), say the same. In particular the examples of `Examples.lean` are examples for the theorem with operators too.
The first section is copied from `test3d/OneBox/Diagonal.lean`.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D Filter Topology

variable {J : Type}

/-! ## Diagonal operators (copied from `test3d/OneBox/Diagonal.lean`) -/

/-- The Hilbert space `ℓ²(J)`. -/
abbrev L2 (J : Type) := lp (fun _ : J => ℂ) 2

theorem memlp_iff {f : J → ℂ} : Memℓp (E := fun _ : J => ℂ) f 2 ↔ Summable fun j => ‖f j‖ ^ 2 := by
  have h := memℓp_gen_iff (E := fun _ : J => ℂ) (f := f) (p := 2) (by norm_num)
  simpa using h

theorem norm_sq_eq (f : L2 J) : ‖f‖ ^ 2 = ∑' j, ‖f j‖ ^ 2 := by
  have h := lp.norm_rpow_eq_tsum (p := 2) (by norm_num) f
  simpa using h

/-- Multiplication by a bounded family. -/
def diag (c : J → ℂ) (C : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) : L2 J →L[ℂ] L2 J :=
  LinearMap.mkContinuous
    { toFun := fun f => ⟨fun j => c j * f j, memlp_iff.2 (Summable.of_nonneg_of_le (fun j => sq_nonneg _)
        (fun j => by
          rw [norm_mul, mul_pow]
          exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) (hC j) 2) (sq_nonneg _)) ((memlp_iff.1 f.2).mul_left (C ^ 2)))⟩
      map_add' := fun f g => by
        ext j
        change c j * (f j + g j) = c j * f j + c j * g j
        ring
      map_smul' := fun a f => by
        ext j
        change c j * (a * f j) = a * (c j * f j)
        ring } |C| fun f => by
    refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
    rw [mul_pow, norm_sq_eq, norm_sq_eq, ← tsum_mul_left]
    have h2 := (memlp_iff.1 f.2).mul_left (|C| ^ 2)
    have hle : ∀ j, ‖c j * f j‖ ^ 2 ≤ |C| ^ 2 * ‖f j‖ ^ 2 := fun j => by
      rw [norm_mul, mul_pow]
      exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) ((hC j).trans (le_abs_self C)) 2) (sq_nonneg _)
    exact (Summable.of_nonneg_of_le (fun j => sq_nonneg _) hle h2).tsum_le_tsum hle h2

@[simp] theorem diag_apply (c : J → ℂ) (C : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) (f : L2 J) (j : J) : diag c C hC f j = c j * f j := rfl

theorem diag_symm (c : J → ℝ) (C : ℝ) (hC : ∀ j, ‖(c j : ℂ)‖ ≤ C) : (diag (fun j => (c j : ℂ)) C hC : L2 J →ₗ[ℂ] L2 J).IsSymmetric := fun f g => by
  change inner ℂ (diag (fun j => (c j : ℂ)) C hC f) g = inner ℂ f (diag (fun j => (c j : ℂ)) C hC g)
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  refine tsum_congr fun j => ?_
  simp only [diag_apply, RCLike.inner_apply, map_mul, Complex.conj_ofReal]
  ring

/-- A double sum: if every column of nonnegative numbers `a j k` has the sum `1`, then `∑ c_j a_jk = ∑ c_j`, for an absolutely summable family `c`. -/
theorem double_sum {K : Type} {a : J → K → ℝ} (ha0 : ∀ j k, 0 ≤ a j k) (ha : ∀ j, HasSum (a j) 1) {c : J → ℝ} {τ : ℝ} (hτ : HasSum c τ) :
    HasSum (fun p : K × J => c p.2 * a p.2 p.1) τ := by
  have hnn : ∀ p : J × K, 0 ≤ |c p.1| * a p.1 p.2 := fun p => mul_nonneg (abs_nonneg _) (ha0 _ _)
  have hin : ∀ j, HasSum (fun k => |c j| * a j k) |c j| := fun j => by simpa using (ha j).mul_left |c j|
  have hF : Summable fun p : J × K => |c p.1| * a p.1 p.2 := by
    refine (summable_prod_of_nonneg hnn).2 ⟨fun j => (hin j).summable, ?_⟩
    simp only [(hin _).tsum_eq]
    exact hτ.summable.abs
  have hdouble : Summable fun p : J × K => c p.1 * a p.1 p.2 := by
    refine Summable.of_norm_bounded hF fun p => ?_
    rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (ha0 _ _)]
  have h := hdouble.hasSum
  have hin' : ∀ j, HasSum (fun k => c j * a j k) (c j) := fun j => by simpa using (ha j).mul_left (c j)
  have h1 := h.prod_fiberwise hin'
  rw [h1.unique hτ] at h
  exact (Equiv.prodComm K J).hasSum_iff.2 h

/-- The trace of a diagonal operator with summable entries, in any Hilbert basis. -/
theorem diag_trace (c : J → ℝ) (C : ℝ) (hC : ∀ j, ‖(c j : ℂ)‖ ≤ C) {τ : ℝ} (hτ : HasSum c τ) : HasTrace (diag (fun j => (c j : ℂ)) C hC) τ := by
  classical
  intro K e
  -- `∑_k |e_k(j)|² = 1`
  have hcol : ∀ j, HasSum (fun k => ‖(e k : L2 J) j‖ ^ 2) 1 := fun j => by
    let δ : L2 J := lp.single 2 j (1 : ℂ)
    have h := (e.hasSum_inner_mul_inner δ δ).mapL Complex.reCLM
    have h1 : ∀ v : L2 J, inner ℂ δ v = v j := fun v => by simp [δ, lp.inner_single_left]
    have h2 : ∀ v : L2 J, inner ℂ v δ = (starRingEnd ℂ) (v j) := fun v => by rw [← inner_conj_symm, h1]
    have h3 : Complex.reCLM (inner ℂ δ δ) = 1 := by rw [h1]; simp [δ]
    rw [h3] at h
    refine h.congr_fun fun k => ?_
    rw [h1, h2, Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.reCLM_apply, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  have hswap := double_sum (a := fun j k => ‖(e k : L2 J) j‖ ^ 2) (fun j k => sq_nonneg _) hcol hτ
  have hrow : ∀ k, HasSum (fun j => c j * ‖(e k : L2 J) j‖ ^ 2) (inner ℂ (e k) (diag (fun j => (c j : ℂ)) C hC (e k))).re := fun k => by
    have h := (lp.hasSum_inner (e k) (diag (fun j => (c j : ℂ)) C hC (e k))).mapL Complex.reCLM
    refine h.congr_fun fun j => ?_
    rw [diag_apply, RCLike.inner_apply, Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.reCLM_apply, Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im]
    ring
  have hre := hswap.prod_fiberwise hrow
  have hreal : ∀ k, inner ℂ (e k) (diag (fun j => (c j : ℂ)) C hC (e k)) = (((inner ℂ (e k) (diag (fun j => (c j : ℂ)) C hC (e k))).re : ℝ) : ℂ) := fun k => by
    refine (Complex.conj_eq_iff_re.1 ?_).symm
    rw [inner_conj_symm]
    exact diag_symm c C hC (e k) (e k)
  rw [← Complex.hasSum_ofReal] at hre
  exact hre.congr_fun hreal

theorem diag_pow (c : J → ℂ) (C : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) (a : ℕ) : diag c C hC ^ a = diag (fun j => c j ^ a) (C ^ a) (fun j => by rw [norm_pow]; exact pow_le_pow_left₀ (norm_nonneg _) (hC j) a) := by
  induction a with
  | zero =>
    ext f j
    change f j = c j ^ 0 * f j
    rw [pow_zero, one_mul]
  | succ a ih =>
    rw [pow_succ, ih]
    ext f j
    change c j ^ a * (c j * f j) = c j ^ (a + 1) * f j
    ring

/-! ## Hypothesis (T) with operators, from the eigenvalues -/

theorem transferData_of_eigenvalues {Z : Twist → (Fin 4 → ℕ) → ℝ} {m : Twist} {M : Fin 3 → ℕ} {t : J → ℝ} {p : J → Fin 3 → Bool} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2)
    (ht : ∀ a, Even a → 0 < a → ∀ κ : Twist, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
      Z κ (Fin.cons a M : Fin 4 → ℕ) = ∑' j, (∏ i : Fin 3, OneBoxTest4D.sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a) :
    Nonempty (TransferData Z m M (L2 J)) := by
  obtain ⟨r, hr, -, htr⟩ := exists_root h0 one_le_two hs
  have bt : ∀ j, ‖(t j : ℂ)‖ ≤ r := fun j => by rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (h0 j)]; exact htr j
  have bs : ∀ (i : Fin 3) (y : Bool) (j : J), ‖((sg (p j i) y : ℝ) : ℂ)‖ ≤ 1 := fun i y j => by rw [Complex.norm_real, Real.norm_eq_abs, abs_sg]
  let T : L2 J →L[ℂ] L2 J := diag (fun j => (t j : ℂ)) r bt
  let S : Fin 3 → Bool → (L2 J →L[ℂ] L2 J) := fun i y => diag (fun j => ((sg (p j i) y : ℝ) : ℂ)) 1 (bs i y)
  have hS : ∀ i y, (if y then S i true else 1) = S i y := fun i y => by
    cases y
    · ext f j
      change f j = ((sg (p j i) false : ℝ) : ℂ) * f j
      simp [sg]
    · rfl
  have sq : ∀ i, S i true * S i true = 1 := fun i => by
    ext f j
    change ((sg (p j i) true : ℝ) : ℂ) * (((sg (p j i) true : ℝ) : ℂ) * f j) = f j
    cases p j i <;> simp [sg]
  have comm : ∀ (c c' : J → ℂ) (C C' : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) (hC' : ∀ j, ‖c' j‖ ≤ C'), diag c C hC * diag c' C' hC' = diag c' C' hC' * diag c C hC := fun c c' C C' hC hC' => by
    ext f j
    change c j * (c' j * f j) = c' j * (c j * f j)
    ring
  have hpow : ∀ {a : ℕ}, 2 ≤ a → Summable fun j => t j ^ a := fun ha => summable_powers h0 one_le_two hs ha
  have tr : ∀ {a : ℕ}, 2 ≤ a → ∀ x y z : Bool, ∀ {τ : ℝ}, HasSum (fun j => sg (p j 0) x * sg (p j 1) y * sg (p j 2) z * t j ^ a) τ → HasTrace (S 0 x * S 1 y * S 2 z * T ^ a) τ := fun {a} ha x y z τ hτ => by
    have b1 : ∀ j, ‖((sg (p j 0) x * sg (p j 1) y * sg (p j 2) z * t j ^ a : ℝ) : ℂ)‖ ≤ r ^ a := fun j => by
      rw [Complex.norm_real, Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_sg, abs_sg, abs_sg, one_mul, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h0 j) a)]
      exact pow_le_pow_left₀ (h0 j) (htr j) a
    have e : S 0 x * S 1 y * S 2 z * T ^ a = diag (fun j => ((sg (p j 0) x * sg (p j 1) y * sg (p j 2) z * t j ^ a : ℝ) : ℂ)) (r ^ a) b1 := by
      rw [show T ^ a = _ from diag_pow _ _ _ a]
      ext f j
      change ((sg (p j 0) x : ℝ) : ℂ) * (((sg (p j 1) y : ℝ) : ℂ) * (((sg (p j 2) z : ℝ) : ℂ) * ((t j : ℂ) ^ a * f j))) = ((sg (p j 0) x * sg (p j 1) y * sg (p j 2) z * t j ^ a : ℝ) : ℂ) * f j
      push_cast
      ring
    rw [e]
    exact fun {_} f => diag_trace _ _ b1 hτ f
  refine ⟨⟨T, fun i => S i true, ⟨diag_symm t r bt, fun f => ?_⟩, fun i => diag_symm _ 1 (bs i true), sq, fun i => comm _ _ _ _ _ _, fun i j => comm _ _ _ _ _ _, ?_, fun a ha ha0 κ hκ => ?_⟩⟩
  · -- positivity
    change 0 ≤ RCLike.re (inner ℂ (T f) f)
    have h1 := (lp.hasSum_inner (T f) f).mapL Complex.reCLM
    refine h1.nonneg fun j => ?_
    change 0 ≤ (inner ℂ ((t j : ℂ) * f j) (f j)).re
    rw [RCLike.inner_apply, map_mul, Complex.conj_ofReal]
    have : (f j * ((t j : ℂ) * (starRingEnd ℂ) (f j))).re = t j * ((f j).re * (f j).re + (f j).im * (f j).im) := by
      simp only [Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im]
      ring
    rw [this]
    exact mul_nonneg (h0 j) (by nlinarith [sq_nonneg (f j).re, sq_nonneg (f j).im])
  · refine ⟨∑' j, t j ^ 2, ?_⟩
    have h1 : HasTrace (S 0 false * S 1 false * S 2 false * T ^ 2) (∑' j, t j ^ 2) := fun {_} f => tr le_rfl false false false (by simpa [sg] using hs.hasSum) f
    have e : S 0 false * S 1 false * S 2 false * T ^ 2 = T ^ 2 := by
      rw [← hS 0 false, ← hS 1 false, ← hS 2 false]
      simp
    rwa [e] at h1
  · rw [hS, hS, hS]
    have a2 : 2 ≤ a := by obtain ⟨b, hb⟩ := ha; omega
    have key : HasSum (fun j => sg (p j 0) (κ p01) * sg (p j 1) (κ p02) * sg (p j 2) (κ p03) * t j ^ a) (Z κ (Fin.cons a M : Fin 4 → ℕ)) := by
      rw [ht a ha ha0 κ hκ]
      have e : ∀ j, (∏ i : Fin 3, OneBoxTest4D.sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a = sg (p j 0) (κ p01) * sg (p j 1) (κ p02) * sg (p j 2) (κ p03) * t j ^ a := fun j => by
        rw [Fin.prod_univ_three]
        rfl
      simp only [e]
      refine Summable.hasSum (Summable.of_norm_bounded (hpow a2) fun j => ?_)
      rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_sg, abs_sg, abs_sg, one_mul, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h0 j) _)]
    exact fun {_} f => tr a2 _ _ _ key f

/-- The two forms of (T) agree. -/
theorem family_iff_operators {Z : Twist → (Fin 4 → ℕ) → ℝ} : TwistedFamily Z ↔ AxisSymmetric Z ∧ HasTransferOperators Z := by
  refine ⟨fun h => ⟨h.symmetry, fun m M hM => ?_⟩, fun h => family_of_operators h.1 h.2⟩
  obtain ⟨J, t, p, h0, hs, ht⟩ := h.transfer m M hM
  exact ⟨L2 J, inferInstance, inferInstance, inferInstance, transferData_of_eigenvalues h0 hs ht⟩

end OneBox4
