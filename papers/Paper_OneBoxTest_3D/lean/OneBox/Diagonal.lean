/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Operators

/-!
# From eigenvalues to operators

A `Spectrum` (eigenvalues of `T` and signs of the two involutions on common eigenvectors) is realised by diagonal operators on `ℓ²`. So hypothesis (T) in the form `TransferData` follows from the form
`Spectrum`, and the abstract theorem with operators applies to every family for which the eigenvalues are known.
-/

noncomputable section

namespace OneBox

open Filter Topology

variable {J : Type}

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

/-! ## Hypothesis (T) from the eigenvalues -/

theorem diag_mul (c c' : J → ℂ) (C C' D : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) (hC' : ∀ j, ‖c' j‖ ≤ C') (hD : ∀ j, ‖c j * c' j‖ ≤ D) :
    diag c C hC * diag c' C' hC' = diag (fun j => c j * c' j) D hD := by
  ext f j
  change c j * (c' j * f j) = c j * c' j * f j
  ring

theorem diag_congr {c c' : J → ℂ} (h : c = c') (C : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) : diag c C hC = diag c' C (h ▸ hC) := by subst h; rfl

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

/-- **Hypothesis (T) with operators, from the eigenvalues.** -/
theorem Spectrum.transferData {d : ℕ} {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} {x : Bool} {b c : ℕ} {t : J → ℝ} {p q : J → Bool} (h : Spectrum d Z x b c t p q) :
    Nonempty (TransferData d Z x b c (L2 J)) := by
  obtain ⟨r, hr, -, htr⟩ := exists_root h.nonneg one_le_two h.summable
  have bt : ∀ j, ‖(t j : ℂ)‖ ≤ r := fun j => by rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (h.nonneg j)]; exact htr j
  have bs : ∀ (u : J → Bool) (y : Bool) (j : J), ‖((sg (u j) y : ℝ) : ℂ)‖ ≤ 1 := fun u y j => by rw [Complex.norm_real, Real.norm_eq_abs, abs_sg]
  let T : L2 J →L[ℂ] L2 J := diag (fun j => (t j : ℂ)) r bt
  let S : (J → Bool) → Bool → (L2 J →L[ℂ] L2 J) := fun u y => diag (fun j => ((sg (u j) y : ℝ) : ℂ)) 1 (bs u y)
  have hS : ∀ u y, insertion (S u true) y = S u y := fun u y => by
    cases y
    · ext f j
      change f j = ((sg (u j) false : ℝ) : ℂ) * f j
      simp [sg]
    · rfl
  have sq : ∀ u, S u true * S u true = 1 := fun u => by
    ext f j
    change ((sg (u j) true : ℝ) : ℂ) * (((sg (u j) true : ℝ) : ℂ) * f j) = f j
    cases u j <;> simp [sg]
  have comm : ∀ (c c' : J → ℂ) (C C' : ℝ) (hC : ∀ j, ‖c j‖ ≤ C) (hC' : ∀ j, ‖c' j‖ ≤ C'), diag c C hC * diag c' C' hC' = diag c' C' hC' * diag c C hC := fun c c' C C' hC hC' => by
    ext f j
    change c j * (c' j * f j) = c' j * (c j * f j)
    ring
  have hpow : ∀ {a : ℕ}, 2 ≤ a → Summable fun j => t j ^ a := fun ha => summable_powers h.nonneg one_le_two h.summable ha
  have tr : ∀ {a : ℕ}, 2 ≤ a → ∀ y z : Bool, ∀ {τ : ℝ}, HasSum (fun j => sg (p j) y * sg (q j) z * t j ^ a) τ → HasTrace (S p y * S q z * T ^ a) τ := fun {a} ha y z τ hτ => by
    have b1 : ∀ j, ‖((sg (p j) y * sg (q j) z * t j ^ a : ℝ) : ℂ)‖ ≤ r ^ a := fun j => by
      rw [Complex.norm_real, Real.norm_eq_abs, abs_mul, abs_mul, abs_sg, abs_sg, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h.nonneg j) a)]
      exact pow_le_pow_left₀ (h.nonneg j) (htr j) a
    have e : S p y * S q z * T ^ a = diag (fun j => ((sg (p j) y * sg (q j) z * t j ^ a : ℝ) : ℂ)) (r ^ a) b1 := by
      rw [show T ^ a = _ from diag_pow _ _ _ a]
      ext f j
      change ((sg (p j) y : ℝ) : ℂ) * (((sg (q j) z : ℝ) : ℂ) * ((t j : ℂ) ^ a * f j)) = ((sg (p j) y * sg (q j) z * t j ^ a : ℝ) : ℂ) * f j
      push_cast
      ring
    rw [e]
    exact fun {_} f => diag_trace _ _ b1 hτ f
  refine ⟨⟨T, S q true, S p true, ⟨diag_symm t r bt, fun f => ?_⟩, diag_symm _ 1 (bs q true), diag_symm _ 1 (bs p true), sq q, sq p, comm _ _ _ _ _ _, comm _ _ _ _ _ _, comm _ _ _ _ _ _, ?_, fun {a} hda ha y z => ?_⟩⟩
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
    exact mul_nonneg (h.nonneg j) (by nlinarith [sq_nonneg (f j).re, sq_nonneg (f j).im])
  · refine ⟨∑' j, t j ^ 2, ?_⟩
    have h1 : HasTrace (S p false * S q false * T ^ 2) (∑' j, t j ^ 2) := fun {_} f => tr le_rfl false false (by simpa [sg] using h.summable.hasSum) f
    have e : S p false * S q false * T ^ 2 = T ^ 2 := by
      rw [← hS p false, ← hS q false]
      simp [insertion]
    rwa [e] at h1
  · rw [hS, hS]
    refine tr ha y z ?_
    rw [h.trace hda ha y z]
    refine Summable.hasSum (Summable.of_norm_bounded (hpow ha) fun j => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_sg, abs_sg, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h.nonneg j) _)]

/-! ## From the four sectors to one family of eigenvalues -/

/-- Inversion of the characters: the partition function with the twists `y`, `z` from the four sectors. -/
theorem sector_inversion (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (x y z : Bool) (a b c : ℕ) :
    V x y z a b c = ∑ h : Bool × Bool, sg h.1 y * sg h.2 z * OneBox.sector V x h.1 h.2 a b c := by
  rw [Fintype.sum_prod_type]
  unfold OneBox.sector
  cases y <;> cases z <;> simp [sg] <;> ring

/-- `Cells`, the form of (S) and (T) used in the proof, gives (S) and (T) in the form `TwistedFamily`. -/
theorem Cells.twistedFamily {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) : TwistedFamily 1 V where
  symm01 x y z _ _ _ _ _ _ ha hb hc := h.symm01 x y z ha hb hc
  symm12 x y z _ _ _ _ _ _ ha hb hc := h.symm12 x y z ha hb hc
  transfer x b c _ _ hb hc := by
    choose K z z0 zs hz using fun u : Bool × Bool => h.power x u.1 u.2 hb hc
    have hs : ∀ {a : ℕ}, 2 ≤ a → ∀ u, Summable fun j => z u j ^ a := fun ha u => summable_powers (z0 u) one_le_two (zs u) ha
    refine ⟨Σ u, K u, fun j => z j.1 j.2, fun j => j.1.1, fun j => j.1.2, fun j => z0 _ _, ?_, fun {a} _ ha y z' => ?_⟩
    · exact (summable_sigma_of_nonneg fun j => sq_nonneg _).2 ⟨fun u => zs u, Summable.of_finite⟩
    · have h1 : ∀ u : Bool × Bool, HasSum (fun j : K u => sg u.1 y * sg u.2 z' * z u j ^ a) (sg u.1 y * sg u.2 z' * OneBox.sector V x u.1 u.2 a b c) := fun u => by
        have h2 : OneBox.sector V x u.1 u.2 a b c = ∑' j, z u j ^ a := hz u a ha
        rw [h2]
        exact (hs ha u).hasSum.mul_left _
      have h2 : Summable fun j : Σ u, K u => sg j.1.1 y * sg j.1.2 z' * z j.1 j.2 ^ a := by
        refine Summable.of_norm_bounded (g := fun j : Σ u, K u => z j.1 j.2 ^ a) ((summable_sigma_of_nonneg fun j => pow_nonneg (z0 _ _) _).2 ⟨fun u => hs ha u, Summable.of_finite⟩) fun j => ?_
        rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_sg, abs_sg, one_mul, one_mul, abs_of_nonneg (pow_nonneg (z0 _ _) _)]
      rw [h2.tsum_sigma' fun u => (h1 u).summable, tsum_fintype, sector_inversion V x y z' a b c]
      exact Finset.sum_congr rfl fun u _ => (h1 u).tsum_eq.symm

end OneBox
