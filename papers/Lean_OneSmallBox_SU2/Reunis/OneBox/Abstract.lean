/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Rectangles

/-!
# The one-box test under the hypotheses (S) and (T)

`Z x y z a b c` are eight functions of three lengths. The twist `x` belongs to the axis 0, `y` to the axis 1, `z` to the axis 2. The lengths are multiples of a fixed `d ≥ 1`, and at least 2: with `d = 2` these
are the positive even lengths of Theorem 1 of the text, with `d = 1` all lengths at least 2.
* (S) : `Z` is symmetric under permutations of the axes, the lengths and the twists together (two transpositions generate all of them).
* (T) : with the axis 0 as the time, `Z x y z a b c = Tr (C₂ ^ y C₁ ^ z T_x ^ a)` for a nonnegative operator `T_x` such that `T_x ^ 2` is trace class, and two
  commuting involutions `C₁`, `C₂` which commute with `T_x`. Here this is written with the common eigenvectors: `t j` are the eigenvalues of `T_x`, with multiplicity,
  and the signs `sg (p j) true`, `sg (q j) true` are the eigenvalues of `C₂`, `C₁`. The file `OneBox/Operators.lean` starts from the operators themselves.

By (S) it is enough to ask (T) for the axis 0.
-/

noncomputable section

namespace OneBox

/-- The eigenvalues `t j` of the transfer operator on the section `b × c`, with the twist `x`, and the signs of the two involutions on the eigenvectors. -/
structure Spectrum (d : ℕ) (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (x : Bool) (b c : ℕ) {J : Type} (t : J → ℝ) (p q : J → Bool) : Prop where
  nonneg : ∀ j, 0 ≤ t j
  summable : Summable fun j => t j ^ 2
  trace : ∀ {a : ℕ}, d ∣ a → 2 ≤ a → ∀ y z : Bool, Z x y z a b c = ∑' j, sg (p j) y * sg (q j) z * t j ^ a

/-- The hypotheses (S) and (T) of the text, for the lengths which are multiples of `d` and at least 2. -/
structure TwistedFamily (d : ℕ) (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop where
  symm01 : ∀ (x y z : Bool) {a b c : ℕ}, d ∣ a → d ∣ b → d ∣ c → 2 ≤ a → 2 ≤ b → 2 ≤ c → Z x y z a b c = Z y x z b a c
  symm12 : ∀ (x y z : Bool) {a b c : ℕ}, d ∣ a → d ∣ b → d ∣ c → 2 ≤ a → 2 ≤ b → 2 ≤ c → Z x y z a b c = Z x z y a c b
  transfer : ∀ (x : Bool) {b c : ℕ}, d ∣ b → d ∣ c → 2 ≤ b → 2 ≤ c → ∃ (J : Type) (t : J → ℝ) (p q : J → Bool), Spectrum d Z x b c t p q

theorem abs_sg (h x : Bool) : |sg h x| = 1 := by cases h <;> cases x <;> norm_num [sg]

/-- Orthogonality of the characters. -/
theorem sg_sum (h₁ h₂ p q : Bool) :
    (∑ y : Bool, ∑ z : Bool, sg h₁ y * sg h₂ z * (sg p y * sg q z)) / 4 = if p = h₁ ∧ q = h₂ then 1 else 0 := by
  cases h₁ <;> cases h₂ <;> cases p <;> cases q <;> simp [sg] <;> norm_num

/-- The trace over one sector is a sum of powers, with `d` lattice steps as the unit of time. -/
theorem Spectrum.sector {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} {x : Bool} {b c : ℕ} {J : Type} {t : J → ℝ} {p q : J → Bool} (h : Spectrum d Z x b c t p q)
    (h₁ h₂ : Bool) : IsPowerSum fun a => OneBox.sector Z x h₁ h₂ (d * a) b c := by
  classical
  have hp : ∀ {k : ℕ}, 2 ≤ k → Summable fun j => t j ^ (d * k) := fun {k} hk => summable_powers h.nonneg one_le_two h.summable (hk.trans (Nat.le_mul_of_pos_left k hd))
  have ge0 : ∀ j, 0 ≤ (if p j = h₁ ∧ q j = h₂ then t j ^ d else 0) := fun j => by split_ifs; exacts [pow_nonneg (h.nonneg j) d, le_rfl]
  have le1 : ∀ j, (if p j = h₁ ∧ q j = h₂ then t j ^ d else 0) ^ 2 ≤ t j ^ (d * 2) := fun j => by
    rw [pow_mul]
    refine pow_le_pow_left₀ (ge0 j) ?_ 2
    split_ifs; exacts [le_rfl, pow_nonneg (h.nonneg j) d]
  refine ⟨J, fun j => if p j = h₁ ∧ q j = h₂ then t j ^ d else 0, ge0, Summable.of_nonneg_of_le (fun j => sq_nonneg _) le1 (hp le_rfl), fun k hk => ?_⟩
  have hs : ∀ y z : Bool, Summable fun j => sg (p j) y * sg (q j) z * t j ^ (d * k) := fun y z => by
    refine Summable.of_norm_bounded (hp hk) fun j => ?_
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_sg, abs_sg, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h.nonneg j) _)]
  unfold OneBox.sector
  simp only [h.trace (Dvd.intro k rfl) (hk.trans (Nat.le_mul_of_pos_left k hd))]
  simp only [← tsum_mul_left, Fintype.sum_bool]
  rw [← ((hs true true).mul_left _).tsum_add ((hs true false).mul_left _), ← ((hs false true).mul_left _).tsum_add ((hs false false).mul_left _),
    ← (((hs true true).mul_left _).add ((hs true false).mul_left _)).tsum_add (((hs false true).mul_left _).add ((hs false false).mul_left _)), ← tsum_div_const]
  refine tsum_congr fun j => ?_
  have e := sg_sum h₁ h₂ (p j) (q j)
  simp only [Fintype.sum_bool] at e
  have : (if p j = h₁ ∧ q j = h₂ then t j ^ d else 0) ^ k = (if p j = h₁ ∧ q j = h₂ then 1 else 0) * t j ^ (d * k) := by
    split_ifs
    · rw [one_mul, pow_mul]
    · rw [zero_mul, zero_pow (by omega)]
  rw [this, ← e]
  ring

/-- From (S) and (T) to the form used in the proof, with `d` lattice steps as the unit of length. -/
theorem TwistedFamily.cells {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : TwistedFamily d Z) : Cells fun x y z a b c => Z x y z (d * a) (d * b) (d * c) :=
  have two : ∀ {a : ℕ}, 2 ≤ a → 2 ≤ d * a := fun ha => ha.trans (Nat.le_mul_of_pos_left _ hd)
  { symm01 := fun x y z _ _ _ ha hb hc => h.symm01 x y z (Dvd.intro _ rfl) (Dvd.intro _ rfl) (Dvd.intro _ rfl) (two ha) (two hb) (two hc)
    symm12 := fun x y z _ _ _ ha hb hc => h.symm12 x y z (Dvd.intro _ rfl) (Dvd.intro _ rfl) (Dvd.intro _ rfl) (two ha) (two hb) (two hc)
    power := fun x h₁ h₂ b c hb hc => by
      obtain ⟨J, t, p, q, s⟩ := h.transfer x (Dvd.intro b rfl) (Dvd.intro c rfl) (two hb) (two hc)
      exact s.sector hd h₁ h₂ }

/-! ## From the normalised statement to the general one -/

/-- The state on the square of side `12 l`, from the statement for the unit `l`. -/
theorem squareState_of_unit {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) {l : ℕ} (hl : 0 < l) {L r : ℝ} (hL : 0 < L)
    (low : ∀ k, 2 ≤ k → L ^ k ≤ V false false false (l * k) (l * 12) (l * 12))
    (start : V false false false (l * 9) (l * 12) (l * 12) ≤ (1 + r ^ 3) * L ^ 9) : SquareState V (3 * l) r := by
  obtain ⟨K, hK, hKl⟩ : ∃ K : ℝ, 0 < K ∧ K ^ l = L := ⟨L ^ ((l : ℝ)⁻¹), Real.rpow_pos_of_pos hL _, Real.rpow_inv_natCast_pow hL.le hl.ne'⟩
  have e12 : 4 * (3 * l) = l * 12 := by ring
  refine ⟨K, hK, fun k hk => ?_, ?_⟩
  · rw [e12]
    have p := h.untwisted false (b := l * 12) (c := l * 12) (by omega) (by omega)
    have a := p.pow_le (p := k) (q := l * k) hk (Nat.le_mul_of_pos_left k hl)
    refine le_of_pow_le_pow_left₀ (n := l * k) (by positivity) (p.nonneg hk) (le_trans ?_ a)
    calc (K ^ k) ^ (l * k) = (L ^ k) ^ k := by rw [← hKl, ← pow_mul, ← pow_mul, ← pow_mul]; congr 1; ring
      _ ≤ _ := pow_le_pow_left₀ (pow_pos hL k).le (low k hk) k
  · rw [e12, show 3 * (3 * l) = l * 9 by ring, pow_mul, hKl]
    exact start

/-- **The test, for a family of cells.** The unit of length is arbitrary; the cube has the side `4 l`, the short box the lengths `3 l × 4 l × 4 l`. -/
theorem cells_test {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) {l : ℕ} (hl : 0 < l) (hpos : 0 < flux V false false false (l * 4) (l * 4) (l * 4))
    (h1 : flux V false false false (l * 3) (l * 4) (l * 4) ^ 4 ≤ 1.026 * flux V false false false (l * 4) (l * 4) (l * 4) ^ 3)
    (h2 : flux V false true false (l * 3) (l * 4) (l * 4) ≤ 1 / 10 * flux V false false false (l * 3) (l * 4) (l * 4)) : SquareState V (3 * l) 0.214 := by
  obtain ⟨s, hs, hsW⟩ : ∃ s : ℝ, 0 < s ∧ s ^ 64 * flux V false false false (l * 4) (l * 4) (l * 4) = 1 :=
    ⟨(flux V false false false (l * 4) (l * 4) (l * 4))⁻¹ ^ (((64 : ℕ) : ℝ)⁻¹), Real.rpow_pos_of_pos (inv_pos.2 hpos) _, by
      rw [Real.rpow_inv_natCast_pow (inv_pos.2 hpos).le (by norm_num), inv_mul_cancel₀ hpos.ne']⟩
  have c := (h.unit hl).normalise hs.le
  obtain ⟨L, hL, low, start⟩ := chain c
    (by rw [flux_normalise, flux_unit]; exact hsW)
    (by
      rw [flux_normalise, flux_unit]
      calc (s ^ (3 * 4 * 4) * flux V false false false (l * 3) (l * 4) (l * 4)) ^ 4 = (s ^ 64) ^ 3 * flux V false false false (l * 3) (l * 4) (l * 4) ^ 4 := by ring
        _ ≤ (s ^ 64) ^ 3 * (1.026 * flux V false false false (l * 4) (l * 4) (l * 4) ^ 3) := mul_le_mul_of_nonneg_left h1 (by positivity)
        _ = 1.026 * (s ^ 64 * flux V false false false (l * 4) (l * 4) (l * 4)) ^ 3 := by ring
        _ = 1.026 := by rw [hsW]; norm_num)
    (by
      rw [flux_normalise, flux_normalise, flux_unit, flux_unit]
      have := mul_le_mul_of_nonneg_left h2 (pow_pos hs (3 * 4 * 4)).le
      linarith)
  have hs' : 0 < s ^ 144 := pow_pos hs _
  refine squareState_of_unit h hl (L := L / s ^ 144) (div_pos hL hs') (fun k hk => ?_) ?_
  · have := low k hk
    rw [div_pow, div_le_iff₀ (pow_pos hs' k), ← pow_mul, show 144 * k = k * 12 * 12 by ring]
    linarith
  · have := start
    rw [div_pow, mul_div_assoc', le_div_iff₀ (pow_pos hs' 9), ← pow_mul, show 144 * 9 = 9 * 12 * 12 by norm_num]
    linarith

/-! ## The theorem -/

/-- The theorem of the text with a better conclusion: all sections `M₁ × M₂` with both sides at least `6 n`, and the gap `1 / (10 n)`. -/
theorem one_box_test_rectangles {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (hZ : TwistedFamily d Z) {n : ℕ} (hn : 0 < n) (hdn : 2 * d ∣ n)
    (hpos : 0 < flux Z false false false (2 * n) (2 * n) (2 * n))
    (h1 : flux Z false false false (3 * n / 2) (2 * n) (2 * n) ^ 4 ≤ 1.026 * flux Z false false false (2 * n) (2 * n) (2 * n) ^ 3)
    (h2 : flux Z false true false (3 * n / 2) (2 * n) (2 * n) ≤ 1 / 10 * flux Z false false false (3 * n / 2) (2 * n) (2 * n))
    {M₁ M₂ : ℕ} (hd₁ : d ∣ M₁) (hd₂ : d ∣ M₂) (hM₁ : 6 * n ≤ M₁) (hM₂ : 6 * n ≤ M₂) {J : Type} {t : J → ℝ} {p q : J → Bool} (hs : Spectrum d Z false M₁ M₂ t p q) :
    ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * Real.exp (-(1 / (10 * n))) := by
  obtain ⟨l, rfl⟩ := hdn
  have hl : 0 < l := Nat.pos_of_ne_zero fun h => by simp [h] at hn
  obtain ⟨N₁, rfl⟩ := hd₁
  obtain ⟨N₂, rfl⟩ := hd₂
  have side : ∀ {N : ℕ}, 6 * (2 * d * l) ≤ d * N → 4 * (3 * l) ≤ N := fun {N} h => by
    refine Nat.le_of_mul_le_mul_left ?_ hd
    calc d * (4 * (3 * l)) = 6 * (2 * d * l) := by ring
      _ ≤ d * N := h
  have e1 : 2 * (2 * d * l) = d * (l * 4) := by ring
  have e2 : 3 * (2 * d * l) / 2 = d * (l * 3) := by
    rw [show 3 * (2 * d * l) = d * (l * 3) * 2 by ring, Nat.mul_div_cancel _ two_pos]
  rw [e1] at hpos h1 h2
  rw [e2] at h1 h2
  have hc := hZ.cells hd
  have st := cells_test hc hl hpos h1 h2
  have sm : Summable fun j => (t j ^ d) ^ 2 := by
    simp only [← pow_mul]
    exact summable_powers hs.nonneg one_le_two hs.summable (Nat.le_mul_of_pos_left 2 hd)
  obtain ⟨i, hi, a⟩ := all_rectangles hc (m := 3 * l) (by omega) st (side hM₁) (side hM₂) (z := fun j => t j ^ d) (fun j => pow_nonneg (hs.nonneg j) d) sm (fun k hk => by
    rw [hs.trace (Dvd.intro k rfl) (hk.trans (Nat.le_mul_of_pos_left k hd))]
    refine tsum_congr fun j => ?_
    rw [← pow_mul]
    simp [sg])
  have ti : 0 < t i := lt_of_pow_lt_pow_left₀ d (hs.nonneg i) (by rw [zero_pow hd.ne']; exact hi)
  refine ⟨i, ti, fun j hj => ?_⟩
  refine le_of_pow_le_pow_left₀ hd.ne' (by positivity) ((a j hj).trans (le_of_eq ?_))
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  have hd' : (d : ℝ) ≠ 0 := by exact_mod_cast hd.ne'
  rw [mul_pow, ← Real.exp_nat_mul]
  congr 2
  push_cast
  field_simp
  norm_num

/-- **Theorem 1 of the text.** Assume (S) and (T) for all lengths which are multiples of `d` and at least 2. Let `n` be a positive multiple of `2 d` with `W(2n,2n,2n) > 0`,
`W(3n/2,2n,2n) ^ 4 ≤ 1.026 W(2n,2n,2n) ^ 3` and `w_010(3n/2,2n,2n) ≤ W(3n/2,2n,2n) / 10`. Let `M ≥ 8 n` be a multiple of `d`, and let `t j` be the eigenvalues of the transfer operator
`T_0` on the section `M × M`, repeated according to their multiplicity. Then one of them, `t i`, is positive, and all the others are at most `t i · exp (-1 / (12 n))`:
`log (λ₀ / λ₁) ≥ 1 / (12 n)`. The text has `d = 2`, and `d = 1` in the remark after the theorem. -/
theorem one_box_test {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (hZ : TwistedFamily d Z) {n : ℕ} (hn : 0 < n) (hdn : 2 * d ∣ n)
    (hpos : 0 < flux Z false false false (2 * n) (2 * n) (2 * n))
    (h1 : flux Z false false false (3 * n / 2) (2 * n) (2 * n) ^ 4 ≤ 1.026 * flux Z false false false (2 * n) (2 * n) (2 * n) ^ 3)
    (h2 : flux Z false true false (3 * n / 2) (2 * n) (2 * n) ≤ 1 / 10 * flux Z false false false (3 * n / 2) (2 * n) (2 * n))
    {M : ℕ} (hM : d ∣ M) (hM8 : 8 * n ≤ M) {J : Type} {t : J → ℝ} {p q : J → Bool} (hs : Spectrum d Z false M M t p q) :
    ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * Real.exp (-(1 / (12 * n))) := by
  obtain ⟨i, hi, a⟩ := one_box_test_rectangles hd hZ hn hdn hpos h1 h2 hM hM (by omega) (by omega) hs
  refine ⟨i, hi, fun j hj => (a j hj).trans (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (neg_le_neg ?_)) hi.le)⟩
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  exact one_div_le_one_div_of_le (by positivity) (by linarith)

end OneBox
