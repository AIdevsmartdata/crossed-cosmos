/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import B2DefMat
noncomputable section
namespace YM.B2Matrix
open scoped Matrix ComplexConjugate BigOperators
open Matrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {r : ι → ℝ} {M w s : ℕ}
  {T X : Matrix ι ι ℂ} {q ε : ℝ}
set_option maxHeartbeats 800000

def D (r : ι → ℝ) : Matrix ι ι ℂ := Matrix.diagonal fun i => (r i : ℂ)

def col (r : ι → ℝ) (X : Matrix ι ι ℂ) (s : ℕ) (i : ι) : ℝ :=
  ∑ j, r j ^ s * ‖X j i‖ ^ 2

def cost (r : ι → ℝ) (X : Matrix ι ι ℂ) (M k : ℕ) : ℝ :=
  ∑ i, r i ^ (M - 2*k) * col r X 0 i

def wt (r : ι → ℝ) (X : Matrix ι ι ℂ) (M k : ℕ) (i : ι) : ℂ :=
  ((r i ^ (M - k) : ℝ) : ℂ) * X i i


omit [DecidableEq ι] in
lemma col_nonneg (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (s : ℕ) (i : ι) :
    0 ≤ col r X s i := by
  exact Finset.sum_nonneg fun j _ => mul_nonneg (pow_nonneg (hr j) _) (sq_nonneg _)

omit [DecidableEq ι] in
lemma cost_nonneg (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (M k : ℕ) :
    0 ≤ cost r X M k := by
  exact Finset.sum_nonneg fun j _ => mul_nonneg (pow_nonneg (hr j) _) (col_nonneg hr _ _ _)


lemma Dpow (r : ι → ℝ) (k : ℕ) :
    (D r)^k = Matrix.diagonal fun i => ((r i ^ k : ℝ) : ℂ) := by
  rw [D, Matrix.diagonal_pow]
  congr 1
  ext i
  simp [Pi.pow_apply]

lemma Dtrace (r : ι → ℝ) (X : Matrix ι ι ℂ) (k : ℕ) :
    ((D r)^k * X).trace = ∑ i, ((r i ^ k : ℝ) : ℂ) * X i i := by
  simp [Dpow, Matrix.trace, Matrix.diagonal_mul]

lemma ZD (r : ι → ℝ) (M : ℕ) : Z (D r) M = ∑ i, r i ^ M := by
  simp only [Z, Dpow, Matrix.trace, Matrix.diag_apply, Matrix.diagonal_apply_eq,
    Complex.re_sum, Complex.ofReal_re]

lemma Y_diag (r : ι → ℝ) (X : Matrix ι ι ℂ) (s : ℕ) (i : ι) :
    Y (D r) X s i i = ((col r X s i : ℝ) : ℂ) := by
  rw [Y, Matrix.mul_assoc, Matrix.mul_apply]
  simp only [Matrix.conjTranspose_apply,
    Dpow, Matrix.diagonal_mul, col, Complex.ofReal_sum]
  refine Finset.sum_congr rfl ?_
  intro j hj
  rw [Complex.ofReal_mul, mul_left_comm, Complex.star_def,
    mul_comm (conj (X j i)), Complex.mul_conj,
    Complex.normSq_eq_norm_sq]

lemma Y_herm (r : ι → ℝ) (X : Matrix ι ι ℂ) (s : ℕ) :
    (Y (D r) X s)ᴴ = Y (D r) X s := by
  have hh : (D r)ᴴ = D r := by
    ext i j
    by_cases h : i = j
    · subst j
      simp [D]
    · simp [D, h, Ne.symm h]
  simp [Y, Matrix.conjTranspose_pow, hh, Matrix.mul_assoc]

lemma C_eq (r : ι → ℝ) (X : Matrix ι ι ℂ) (M w s : ℕ) :
    C (D r) X M w s =
    (∑ i, r i ^ (M - 2*w - s) * col r X s i) / Z (D r) M := by
  simp only [C, Dtrace, Y_diag, ← Complex.ofReal_mul, Complex.re_sum, Complex.ofReal_re]

lemma C_zero (r : ι → ℝ) (X : Matrix ι ι ℂ) (M w : ℕ) :
    C (D r) X M w 0 = cost r X M w / Z (D r) M := by
  rw [C_eq, cost, Nat.sub_zero]

lemma K_eq (r : ι → ℝ) (X : Matrix ι ι ℂ) (M w s : ℕ) :
    K (D r) X M w s = cost r (Y (D r) X s) M (2*w+s) / Z (D r) M := by
  have h : (Y (D r) X s)^2 = Y (D r) (Y (D r) X s) 0 := by
    change _ = (Y (D r) X s)ᴴ * ((D r)^0) * (Y (D r) X s)
    rw [sq, Y_herm, pow_zero, Matrix.mul_one]
  rw [K, h, show M - 4*w - 2*s = M - 2*(2*w+s) - 0 by omega]
  exact C_zero r _ M (2*w+s)

omit [Fintype ι] [DecidableEq ι] in
lemma wt_norm_sq (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (i : ι)
    {k : ℕ} (h : 2*k ≤ M) :
    ‖wt r X M k i‖ ^ 2 = r i ^ M * (r i ^ (M-2*k) * ‖X i i‖ ^ 2) := by
  rw [wt, norm_mul, Complex.norm_of_nonneg (pow_nonneg (hr i) _),
    mul_pow, ← pow_mul, ← mul_assoc, ← pow_add,
    show (M-k)*2=M+(M-2*k) by omega]

omit [DecidableEq ι] in
lemma diagonal_le_col (r : ι → ℝ) (X : Matrix ι ι ℂ) (i : ι) :
    ‖X i i‖ ^ 2 ≤ col r X 0 i := by
  simp only [col, pow_zero, one_mul]
  exact Finset.single_le_sum (f := fun j => ‖X j i‖ ^ 2)
    (fun j _ => sq_nonneg _) (Finset.mem_univ _)

lemma weight_cs (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (i0 : ι)
    {k : ℕ} (h : 2*k ≤ M) :
    ‖∑ i ∈ Finset.univ.erase i0, wt r X M k i‖ ^ 2 ≤
      (Z (D r) M - r i0^M) *
        (cost r X M k - r i0^(M-2*k) * ‖X i0 i0‖^2) := by
  let a (i : ι) := r i ^ M
  let b (i : ι) := r i ^ (M-2*k) * ‖X i i‖^2
  have ha (i : ι) : 0 ≤ a i := pow_nonneg (hr i) _
  have hb (i : ι) : 0 ≤ b i := mul_nonneg (pow_nonneg (hr i) _) (sq_nonneg _)
  have he (i : ι) : ‖wt r X M k i‖ = Real.sqrt (a i) * Real.sqrt (b i) := by
    rw [← Real.sqrt_mul (ha i), show a i*b i = ‖wt r X M k i‖^2 from
      (wt_norm_sq hr X i h).symm, Real.sqrt_sq (norm_nonneg _)]
  let u := Finset.univ.erase i0
  have hu : ∑ i ∈ u, a i = Z (D r) M - r i0 ^ M := by
    unfold u
    rw [ZD, Finset.sum_erase_eq_sub (Finset.mem_univ _)]
  have hw : ∑ i ∈ u, b i ≤ cost r X M k - r i0 ^ (M-2*k) * ‖X i0 i0‖^2 := by
    unfold u
    rw [Finset.sum_erase_eq_sub (Finset.mem_univ _)]
    exact sub_le_sub (Finset.sum_le_sum
      fun i _ => mul_le_mul_of_nonneg_left (diagonal_le_col r X i)
        (pow_nonneg (hr i) (M-2*k))) (le_refl _)
  have hh := pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le u (wt r X M k)) 2
  simp only [he] at hh
  have hc := Finset.sum_mul_sq_le_sq_mul_sq u (fun i => Real.sqrt (a i))
    (fun i => Real.sqrt (b i))
  simp only [Real.sq_sqrt (ha _), Real.sq_sqrt (hb _)] at hc
  rw [← hu]
  exact hh.trans (hc.trans (mul_le_mul_of_nonneg_left hw
    (Finset.sum_nonneg fun i _ => ha i)))

lemma support_sq (hr : ∀ i, 0 ≤ r i) (i0 : ι) :
    0 ≤ Z (D r) M - r i0^M := by
  rw [ZD]
  exact sub_nonneg.mpr (Finset.single_le_sum (f := fun i => r i ^ M)
    (fun i _ => pow_nonneg (hr i) _) (Finset.mem_univ _))

lemma center_ineq {p Z0 v c a d : ℝ} (hd : d ≤ (Z0-p) * (c-v))
    (htri : p*v ≤ 2*a + 2*d) (hp : 0 ≤ Z0-p)
    (hv : 0 ≤ v) (hc : 0 ≤ c) (he : Z0-p ≤ ε*Z0) :
    Z0*v ≤ 2*ε*Z0*c + 2*a := by
  nlinarith only [htri,hd,mul_nonneg hp hv,mul_le_mul_of_nonneg_right he hc]

lemma norm_sub (a b : ℂ) : ‖a-b‖^2 ≤ 2*‖a‖^2 + 2*‖b‖^2 := by
  have hh := pow_le_pow_left₀ (norm_nonneg _) (norm_sub_le a b) 2
  nlinarith only [hh,sq_nonneg (‖a‖-‖b‖)]


lemma center (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (i0 : ι)
    (hZ : 0 < Z (D r) M) (hε : 1 - r i0^M / Z (D r) M ≤ ε) (hMw : 2*w ≤ M) :
    r i0^(M-2*w)*‖X i0 i0‖^2 / Z (D r) M ≤
      2*ε*C (D r) X M w 0 + 2*‖mean (D r) X M w‖^2 := by
  let u := Finset.univ.erase i0
  let a := ∑ i, wt r X M w i
  let b := ∑ i ∈ u, wt r X M w i
  have ab : a-b = wt r X M w i0 := by
    unfold a b u
    rw [Finset.sum_erase_eq_sub (Finset.mem_univ _)]
    abel
  have tri := norm_sub a b
  rw [ab, wt_norm_sq hr X i0 hMw] at tri
  have e : Z (D r) M - r i0^M ≤ ε * Z (D r) M := by
    have := (div_le_iff₀ hZ).mp (show (Z (D r) M-r i0^M)/Z (D r) M ≤ ε by
      rwa [sub_div, div_self (ne_of_gt hZ)])
    exact this
  have h := center_ineq (weight_cs hr X i0 hMw) tri (support_sq hr i0)
    (mul_nonneg (pow_nonneg (hr i0) _) (sq_nonneg _)) (cost_nonneg hr X M w) e
  have he : ‖mean (D r) X M w‖ = ‖a‖ / Z (D r) M := by
    rw [mean, Dtrace, norm_div, Complex.norm_of_nonneg hZ.le]
    rfl
  rw [C_zero, he]
  field_simp
  nlinarith only [h]

lemma head_le (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ) (i0 : ι)
    (hmax : 0 < r i0) (hq : ∀ i, i ≠ i0 → (r i/r i0)^s ≤ q)
    (hq0 : 0 ≤ q) (hMw : 2*w+s ≤ M) :
    r i0 ^ (M-2*w-s) * col r X s i0 ≤
      q * cost r X M w + r i0 ^ (M-2*w) * ‖X i0 i0‖^2 := by
  have col_bd : col r X s i0 ≤
      r i0^s * (q*col r X 0 i0 + ‖X i0 i0‖^2) := by
    simp only [col, pow_zero, one_mul]
    have hi0 : ‖X i0 i0‖^2 = ∑ j, if i0=j then ‖X j i0‖^2 else 0 := by simp
    rw [hi0]
    rw [Finset.mul_sum, ← Finset.sum_add_distrib, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    by_cases h : i0 = i
    · subst i
      simp only [if_true]
      have h₁ := mul_nonneg hq0 (sq_nonneg ‖X i0 i0‖)
      exact mul_le_mul_of_nonneg_left (le_add_of_nonneg_left h₁) (pow_nonneg hmax.le _)
    · rw [if_neg h, add_zero]
      have hi := hq i (Ne.symm h)
      rw [div_pow] at hi
      have hmul := mul_le_mul_of_nonneg_right ((div_le_iff₀ (pow_pos hmax _)).mp hi)
        (sq_nonneg ‖X i i0‖)
      linarith only [hmul]
  have hc : r i0 ^ (M - 2*w) * col r X 0 i0 ≤ cost r X M w :=
    Finset.single_le_sum (f := fun i => r i^(M-2*w)*col r X 0 i)
      (fun i _ => mul_nonneg (pow_nonneg (hr i) _) (col_nonneg hr _ _ _))
      (Finset.mem_univ _)
  have hp := mul_le_mul_of_nonneg_left col_bd (pow_nonneg (hr i0) (M-2*w-s))
  rw [← mul_assoc, ← pow_add, show M-2*w-s+s=M-2*w by omega] at hp
  linarith only [hp,mul_le_mul_of_nonneg_left hc hq0]

lemma outer_tail (hr : ∀ i, 0 ≤ r i) (A : Matrix ι ι ℂ) (i0 : ι)
    (hZ : 0 < Z (D r) M) (hε : 1 - r i0^M / Z (D r) M ≤ ε)
    {k : ℕ} (hMw : 2*k ≤ M) :
    (∑ i ∈ Finset.univ.erase i0, wt r A M k i).re / Z (D r) M ≤
      Real.sqrt (ε * (cost r A M k / Z (D r) M)) := by
  have e : Z (D r) M - r i0^M ≤ ε * Z (D r) M := by
    apply (div_le_iff₀ hZ).mp
    rwa [sub_div, div_self (ne_of_gt hZ)]
  have he := (weight_cs hr A i0 hMw).trans
    ((mul_le_mul_of_nonneg_left (sub_le_self _
      (mul_nonneg (pow_nonneg (hr i0) _) (sq_nonneg _))) (support_sq hr i0)).trans
        (mul_le_mul_of_nonneg_right e (cost_nonneg hr A M k)))
  refine (div_le_div_of_nonneg_right (Complex.re_le_norm _) hZ.le).trans ?_
  apply Real.le_sqrt_of_sq_le
  rw [div_pow]
  refine (div_le_div_of_nonneg_right he (sq_nonneg _)).trans ?_
  apply le_of_eq
  field_simp


lemma boundDiag (X : Matrix ι ι ℂ) (i0 : ι) (hmax : 0 < r i0) (hnn : ∀ i, 0 ≤ r i)
    (hZ : 0 < Z (D r) M) (hq : ∀ i, i ≠ i0 → (r i / r i0)^s ≤ q)
    (hε : 1 - r i0^M / Z (D r) M ≤ ε) (hq0 : 0 ≤ q)
    (hMw : 4*w + 2*s ≤ M) :
    0 ≤ C (D r) X M w s ∧ 0 ≤ K (D r) X M w s ∧
      C (D r) X M w s ≤ (q+2*ε)*C (D r) X M w 0 +
        Real.sqrt (ε*K (D r) X M w s) + 2*‖mean (D r) X M w‖^2 := by
  refine ⟨?_, ?_, ?_⟩
  · rw [C_eq]
    exact div_nonneg (Finset.sum_nonneg fun i _ =>
      mul_nonneg (pow_nonneg (hnn i) _) (col_nonneg hnn _ _ _)) hZ.le
  · rw [K_eq]
    exact div_nonneg (cost_nonneg hnn _ _ _) hZ.le
  let A := Y (D r) X s
  let k := 2*w+s
  have hc : C (D r) X M w s = (∑ i ∈ Finset.univ.erase i0, wt r A M k i).re / Z (D r) M +
      (r i0^(M-2*w-s) * col r X s i0) / Z (D r) M := by
    have htrace : ((D r) ^ (M-2*w-s) * A).trace =
        (∑ i ∈ Finset.univ.erase i0, wt r A M k i) + wt r A M k i0 := by
      rw [Finset.sum_erase_add _ _ (Finset.mem_univ _), Dtrace, Nat.sub_sub]
      rfl
    have hdiag : (wt r A M k i0).re = r i0^(M-2*w-s)*col r X s i0 := by
      unfold wt A k
      rw [Y_diag, ← Complex.ofReal_mul, Complex.ofReal_re, Nat.sub_sub]
    rw [C, htrace, Complex.add_re, add_div, hdiag]
  have ht := outer_tail hnn A i0 hZ hε (k := k) (by unfold k; omega)
  have he := head_le hnn X i0 hmax hq hq0 (M := M) (w := w) (by omega)
  have hd := div_le_div_of_nonneg_right he hZ.le
  rw [add_div, mul_div_assoc q, ← C_zero] at hd
  have hc0 := center hnn X i0 hZ hε (w := w) (by omega)
  rw [hc, K_eq]
  unfold A k at ht
  linarith only [ht,hd,hc0]

def rot (U : unitary (Matrix ι ι ℂ)) :=
  Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U

lemma rot_trace (U : unitary (Matrix ι ι ℂ)) (A : Matrix ι ι ℂ) :
    (rot U A).trace = A.trace := by
  rw [rot, Unitary.conjStarAlgAut_apply, Matrix.trace_mul_cycle,
    show star (U : Matrix ι ι ℂ) * ↑U = 1 from U.property.1, Matrix.one_mul]

lemma rot_Z (U : unitary (Matrix ι ι ℂ)) (T : Matrix ι ι ℂ) (M : ℕ) :
    Z (rot U T) M = Z T M := by
  rw [Z, ← map_pow, rot_trace, Z]

lemma rot_Y (U : unitary (Matrix ι ι ℂ)) (T X : Matrix ι ι ℂ) (s : ℕ) :
    Y (rot U T) (rot U X) s = rot U (Y T X s) := by
  rw [Y, Y, map_mul, map_mul, map_pow, ← Matrix.star_eq_conjTranspose,
    ← Matrix.star_eq_conjTranspose, map_star]

lemma rot_mean (U : unitary (Matrix ι ι ℂ)) (T X : Matrix ι ι ℂ) (M w : ℕ) :
    mean (rot U T) (rot U X) M w = mean T X M w := by
  rw [mean, ← map_pow, ← map_mul, rot_trace, rot_Z, mean]

lemma rot_C (U : unitary (Matrix ι ι ℂ)) (T X : Matrix ι ι ℂ) (M w s : ℕ) :
    C (rot U T) (rot U X) M w s = C T X M w s := by
  rw [C, rot_Y, ← map_pow, ← map_mul, rot_trace, rot_Z, C]

lemma rot_K (U : unitary (Matrix ι ι ℂ)) (T X : Matrix ι ι ℂ) (M w s : ℕ) :
    K (rot U T) (rot U X) M w s = K T X M w s := by
  rw [K, rot_Y, ← map_pow, ← map_pow, ← map_mul, rot_trace, rot_Z, K]

theorem Z_eq_sum (h : T.IsHermitian) (M : ℕ) : Z T M = ∑ i, h.eigenvalues i ^ M := by
  have he : T = rot h.eigenvectorUnitary (D h.eigenvalues) := h.spectral_theorem
  calc
    Z T M = Z (rot h.eigenvectorUnitary (D h.eigenvalues)) M := congrArg (Z · M) he
    _ = _ := by rw [rot_Z, ZD]


/-- Thermal covariance from a finite transfer. A residual mean is allowed.
No smallness or boundedness of the inserted matrix is assumed. -/
theorem bound (hT : T.IsHermitian) (i0 : ι) (hmax : 0 < hT.eigenvalues i0)
    (hnn : ∀ i, 0 ≤ hT.eigenvalues i) (hZ : 0 < Z T M)
    (hq : ∀ i, i ≠ i0 → (hT.eigenvalues i / hT.eigenvalues i0)^s ≤ q)
    (hε : 1 - (hT.eigenvalues i0)^M / Z T M ≤ ε) (hq0 : 0 ≤ q)
    (hε0 : 0 ≤ ε) (hMw : 4*w + 2*s ≤ M) :
    0 ≤ C T X M w s ∧ 0 ≤ K T X M w s ∧
      C T X M w s ≤ (q+2*ε)*C T X M w 0 +
        Real.sqrt (ε*K T X M w s) + 2*‖mean T X M w‖^2 := by
  let U : unitary (Matrix ι ι ℂ) := hT.eigenvectorUnitary
  let A := D hT.eigenvalues
  have he : T = rot U A := hT.spectral_theorem
  have hz : Z T M = Z A M := (congrArg (Z · M) he).trans (rot_Z U A M)
  rw [hz] at hZ hε
  obtain ⟨X₀,hX₀⟩ := (rot U).surjective X
  change rot U X₀ = X at hX₀
  have h := boundDiag X₀ i0 hmax hnn hZ hq hε hq0 hMw
  rw [he, ← hX₀]
  rw [rot_C, rot_K, rot_C, rot_mean]
  exact h

#print axioms YM.B2Matrix.bound
#print axioms YM.B2Matrix.Z_eq_sum
end YM.B2Matrix
