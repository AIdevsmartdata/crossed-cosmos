import YM.Copies.L7.Interfaces
/- Crude Gaussian cost.
Scalar and entrywise estimates. -/
noncomputable section
namespace YM.Copies.L7

-- Use Matrix.det_apply', norm_sum_le, Fintype.card_perm and Finset.prod_le_prod.
theorem det4_norm_bound {M : Matrix (Fin 4) (Fin 4) ℂ} {B : ℝ} (hb : 0 ≤ B)
    (hm : ∀ i j, ‖M i j‖ ≤ B) : ‖M.det‖ ≤ 24 * B^4 := by
  classical
  rw [Matrix.det_apply']
  refine (norm_sum_le _ _).trans ?_
  calc
    _ ≤ ∑ _σ : Equiv.Perm (Fin 4), B ^ 4 := by
      apply Finset.sum_le_sum
      intro σ _hσ
      have hprod : ‖∏ i, M (σ i) i‖ ≤ B ^ 4 := by
        rw [norm_prod]
        calc
          ∏ i, ‖M (σ i) i‖ ≤ ∏ _i : Fin 4, B := by
            apply Finset.prod_le_prod
            · intro i _hi
              exact norm_nonneg _
            · intro i _hi
              exact hm (σ i) i
          _ = B ^ 4 := by simp
      rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h | h
      · simpa [h] using hprod
      · simpa [h] using hprod
    _ = 24 * B ^ 4 := by
      simp [Fintype.card_perm, Nat.factorial]


-- Expand Matrix.mul_apply. For every entry bound each sum over six faces.
theorem gram4_norm_bound {ι : Type} [Fintype ι] (hc : Fintype.card ι = 6)
    (D : Matrix ι (Fin 4) ℂ) (Q : Matrix ι ι ℂ) {B : ℝ} (hb : 0 ≤ B)
    (hD : ∀ i j, ‖D i j‖ ≤ 2) (hQ : ∀ i j, ‖Q i j‖ ≤ B)
    (i j : Fin 4) : ‖(D.conjTranspose * Q * D) i j‖ ≤ 144 * B := by
  simp only [Matrix.mul_apply, Finset.sum_mul]
  calc
    ‖∑ x : ι, ∑ y : ι, D.conjTranspose i y * Q y x * D x j‖
        ≤ ∑ x : ι, ∑ y : ι, ‖D.conjTranspose i y * Q y x * D x j‖ := by
      refine (norm_sum_le _ _).trans ?_
      exact Finset.sum_le_sum fun x _ => norm_sum_le _ _
    _ ≤ ∑ _x : ι, ∑ _y : ι, (4 * B : ℝ) := by
      apply Finset.sum_le_sum
      intro x _
      apply Finset.sum_le_sum
      intro y _
      calc
        ‖D.conjTranspose i y * Q y x * D x j‖ =
            ‖D y i‖ * ‖Q y x‖ * ‖D x j‖ := by
          simp [Matrix.conjTranspose_apply, norm_mul]
        _ ≤ 2 * B * 2 := by
          exact mul_le_mul
            (mul_le_mul (hD y i) (hQ y x) (norm_nonneg _) (by norm_num))
            (hD x j) (norm_nonneg _) (mul_nonneg (by norm_num) hb)
        _ = 4 * B := by ring
    _ = 144 * B := by
      simp [hc]
      ring


def detCap (C : ℝ) : ℝ := 24 * (144*C+4)^4

lemma norm_grad_exp (t : ℝ) : ‖Complex.exp (Complex.I * (t:ℂ))‖ = 1 := by
  rw [Complex.norm_exp]
  simp

lemma grad_le (k : Mom) (i : Dir) : ‖grad k i‖ ≤ 2 := by
  apply (norm_sub_le _ _).trans
  rw [norm_grad_exp, norm_one]
  norm_num

lemma curl_le (k : Mom) (q : Face) (i : Dir) : ‖curl k q i‖ ≤ 2 := by
  unfold curl
  have hn := q.property.ne
  split_ifs with h1 h2 h3
  · exact False.elim (hn (h2.symm.trans h1))
  · simpa only [sub_zero] using grad_le k q.val.1
  · simp only [zero_sub, norm_neg]; exact grad_le _ _
  · norm_num

lemma det_le {Q : Symbol} {C : ℝ} (hc : 0 ≤ C)
    (hu : ∀ k i j, ‖Q k i j‖ ≤ C) (k : Mom) : ‖(oneForm Q k).det‖ ≤ detCap C := by
  refine det4_norm_bound (B := 144*C+4) (by positivity) ?_
  intro i j
  have hcard : Fintype.card Face = 6 := by decide
  refine (norm_add_le _ _).trans (add_le_add
    (gram4_norm_bound hcard (curl k) (Q k) hc (curl_le k) (hu k) i j) ?_)
  unfold longPart
  rw [norm_mul, norm_star]
  exact (mul_le_mul (grad_le k i) (grad_le k j) (norm_nonneg _) (by norm_num)).trans_eq (by norm_num)

lemma q_real_bound {Q : Symbol} {σ C c : ℝ} (h : Admissible Q σ C c) :
    ∀ k i j, ‖Q k i j‖ ≤ C := by
  obtain ⟨E,he,_,hb⟩ := h.extension
  intro k i j
  rw [← he k]
  exact hb _ (fun d => by simp [h.strip_pos]) i j


-- Split off z.re=0 (Real.log_zero = 0), otherwise use Real.log_abs and Complex.abs_re_le_norm.
theorem upper_logdet_real {z : ℂ} {M : ℝ} (h : ‖z‖ ≤ M) :
    Real.log z.re ≤ M := by
  have hM : 0 ≤ M := (norm_nonneg z).trans h
  rcases eq_or_ne z.re 0 with hz | hz
  · simp [hz, hM]
  · calc
      Real.log z.re = Real.log |z.re| := (Real.log_abs z.re).symm
      _ ≤ |z.re| - 1 := Real.log_le_sub_one_of_pos (abs_pos.mpr hz)
      _ ≤ |z.re| := by linarith
      _ ≤ ‖z‖ := Complex.abs_re_le_norm z
      _ ≤ M := h


-- k=2π(j+1/2)/b. Use Complex.exp_nat_mul, Complex.exp_add, Complex.exp_pi_mul_I and Complex.exp_two_pi_mul_I. 
theorem anti_mode {b : ℕ} (hb : 0 < b) (j : ℕ) :
   Complex.exp (Complex.I * (((2 * Real.pi * ((j:ℝ)+1/2) / b : ℝ) : ℂ))) ^ b = -1 := by
  rw [← Complex.exp_nat_mul]
  have hb' : (b : ℂ) ≠ 0 := by exact_mod_cast hb.ne'
  have h : (b : ℂ) * (Complex.I * (((2 * Real.pi * ((j : ℝ) + 1 / 2) / b : ℝ) : ℂ))) =
      (j : ℂ) * (2 * Real.pi * Complex.I) + Real.pi * Complex.I := by
    push_cast
    field_simp [hb']
    <;> ring
  rw [h, Complex.exp_add, Complex.exp_nat_mul, Complex.exp_two_pi_mul_I,
    Complex.exp_pi_mul_I]
  norm_num


-- Euler's formula then Complex.sq_norm, or expand squared norm with real inner product.
theorem grad_cos (k : ℝ) :
   ‖Complex.exp (Complex.I * (k:ℂ)) - 1‖ ^ 2 = 2 - 2*Real.cos k := by
  have hre : (Complex.exp (Complex.I * (k : ℂ))).re = Real.cos k := by
    simp [Complex.exp_re]
  have him : (Complex.exp (Complex.I * (k : ℂ))).im = Real.sin k := by
    simp [Complex.exp_im]
  rw [Complex.sq_norm]
  simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.one_re,
    Complex.one_im, hre, him, sub_zero]
  nlinarith [Real.sin_sq_add_cos_sq k]


-- First prove by induction ‖z^n-1‖ ≤ n*‖z-1‖, subtract z then use triangle and hz. 
theorem anti_grad {b : ℕ} {z : ℂ} (hb : 0 < b) (hz : ‖z‖ = 1) (ha : z^b = -1) :
   1 / (b:ℝ)^2 ≤ ‖z-1‖ ^ 2 := by
  have hpow : ∀ n : ℕ, ‖z ^ n - 1‖ ≤ (n : ℝ) * ‖z - 1‖ := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [show z ^ (n + 1) - 1 = z * (z ^ n - 1) + (z - 1) by
        rw [pow_succ]
        ring]
      calc
        ‖z * (z ^ n - 1) + (z - 1)‖ ≤ ‖z * (z ^ n - 1)‖ + ‖z - 1‖ :=
          norm_add_le _ _
        _ = ‖z‖ * ‖z ^ n - 1‖ + ‖z - 1‖ := by rw [norm_mul]
        _ ≤ ‖z‖ * ((n : ℝ) * ‖z - 1‖) + ‖z - 1‖ := by gcongr
        _ = ((n + 1 : ℕ) : ℝ) * ‖z - 1‖ := by
          rw [hz]
          push_cast
          ring
  have hnorm : ‖z ^ b - 1‖ = (2 : ℝ) := by
    rw [ha]
    norm_num
  have htwo : (2 : ℝ) ≤ (b : ℝ) * ‖z - 1‖ := by
    rw [← hnorm]
    exact hpow b
  have hB : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb
  apply (div_le_iff₀ (pow_pos hB 2)).2
  nlinarith [sq_nonneg ((b : ℝ) * ‖z - 1‖ - 2)]

lemma mode_lower {T : Box} {b m : ℕ} (hb : 0 < b) (c : Colour) (l : Mode T b m) :
    1/(b:ℝ)^2 ≤ lam (momentum (T:=T) (b:=b) (m:=m) c l) := by
  let k := momentum (T:=T) (b:=b) (m:=m) c l
  obtain ⟨i,hi,hs⟩ : ∃ i : Dir, halfShift c i = 1/2 ∧ side T b m i = b := by
    by_cases h : c = 0
    · refine ⟨1, ?_, rfl⟩
      subst c
      norm_num [halfShift]
    · refine ⟨0, ?_, rfl⟩
      simp [halfShift, h]
  have hz : Complex.exp (Complex.I * (k i:ℂ)) ^ b = -1 := by
    dsimp only [k, momentum]
    rw [hi, show (side T b m i : ℝ) = (b:ℝ) by exact_mod_cast hs]
    exact anti_mode hb (l i).val
  have ht := anti_grad hb (norm_grad_exp (k i)) hz
  rw [grad_cos] at ht
  exact ht.trans (Finset.single_le_sum (f := fun j => 2 - 2*Real.cos (k j))
    (fun j _ => (grad_cos (k j)) ▸ sq_nonneg _) (Finset.mem_univ _))

lemma ell_lower {Q : Symbol} {C : ℝ} (hc : 0 ≤ C)
    (hu : ∀ k i j, ‖Q k i j‖ ≤ C) {T : Box} {b m : ℕ} (hb : 0 < b)
    (c : Colour) (l : Mode T b m) :
    -(2*(b:ℝ)+detCap C) ≤ ell Q (momentum (T:=T) (b:=b) (m:=m) c l) := by
  let k := momentum (T:=T) (b:=b) (m:=m) c l
  have hb' : (0:ℝ) < b := by exact_mod_cast hb
  have hl := Real.log_le_log (by positivity) (mode_lower (T:=T) (b:=b) (m:=m) hb c l)
  rw [Real.log_div one_ne_zero (by positivity), Real.log_one, Real.log_pow] at hl
  have hm := upper_logdet_real (det_le hc hu k)
  have hc' : 0 ≤ detCap C := by unfold detCap; positivity
  change _ ≤ Real.log (lam k) at hl
  change _ ≤ Real.log (lam k) - 1/2 * Real.log (oneForm Q k).det.re
  push_cast at hl
  linarith [Real.log_le_sub_one_of_pos hb']

lemma vol_long3 (b : ℕ) : vol .long b 3 = 81*b^4 := by
  simp [vol, side, Fin.prod_univ_four]
  <;> ring

lemma mode_card (T : Box) (b m : ℕ) : Fintype.card (Mode T b m) = vol T b m := by
  classical
  unfold Mode vol
  rw [Fintype.card_pi]
  simp

lemma modes_lower {Q : Symbol} {C : ℝ} (hc : 0 ≤ C)
    (hu : ∀ k i j, ‖Q k i j‖ ≤ C) {T : Box} {b m : ℕ} (hb : 0 < b) :
    3 * (vol T b m:ℝ) * (-(2*(b:ℝ)+detCap C)) ≤ modeSum T b m (ell Q) := by
  calc
    _ = ∑ _c : Colour, ∑ _l : Mode T b m, (-(2*(b:ℝ)+detCap C)) := by
      simp only [Finset.sum_const, Finset.card_univ, mode_card, nsmul_eq_mul, Colour,
        Fintype.card_fin]
      push_cast
      ring
    _ ≤ _ := Finset.sum_le_sum fun c _ => Finset.sum_le_sum fun l _ =>
      ell_lower hc hu (T:=T) (m:=m) hb c l

#print axioms mode_lower
#print axioms modes_lower
end YM.Copies.L7
