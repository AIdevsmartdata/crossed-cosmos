/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Sectors

/-!
# From the two inequalities on one box to the square of side `12`

The unit of length is `n / 2`: the cube has the side `4` and the short box the lengths `3 × 4 × 4`. `W` is the mean of the eight partition functions, normalised to `1` on the cube, and `H = w_100` the flux read
by the twist of the axis 0, the time. On a section, `W + H` and `W - H` are the traces over the states without electric flux, for the two twists of the section; both are sums of powers. We write `W(t)` for the time `t`.

On each section we have a lower bound of `W` at the later time `q`, an upper bound at the earlier time `p`, and bounds of `H` at both times. By `family_top` this bounds, for both signs, the ratio `x` of the second
eigenvalue to the largest one. Then `Top.mean_extrapolate`, with a rational number `P / Q ≥ log (1 + x ^ q) / log (1 + x ^ p)`, gives a lower bound of `W` at a much later time `w`. By the symmetry of the axes this
is a value of `W` at the time `q` on the next section. The upper bounds on the next section come from the inequalities (7) and (8) of the text.

| section   | p, q | upper bound of `W(p)` | lower bound of `W(q)` | `x`       | `P / Q` | `w`   |
|-----------|------|-----------------------|-----------------------|-----------|---------|-------|
| `4 × 4`   | 3, 4 | `1.00644`             | `1`                   | `0.2696`  | `3/11`  | 6, 12 |
| `6 × 4`   | 3, 4 | `1.01354`             | `0.9967`              | `0.35472` | `4/11`  | 6     |
| `6 × 6`   | 3, 4 | `1.02116`             | `0.98323`             | `0.37519` | `5/13`  | 12    |
| `12 × 6`  | 4, 6 | `1.03877 u ^ 2`       | `u ^ 3`               | `0.46246` | `2/9`   | 12    |
| `12 × 12` | 4, 6 | `1.09346 w ^ 2`       | `w ^ 3`               | `0.5955`  |         |       |

Here `u ^ 3 = W(6; 12, 6)`, `u ≥ 0.96551`, and `w ^ 3 = W(6; 12, 12)`, `w ≥ 0.92606`. In the end the three sectors with electric flux are added; at the time `9` on the section `12 × 12` the weight of all the other
states is at most `0.214 ^ 3` times that of the largest one. The chain of the text has two more sections and stops at the side `16`. All decimal numbers are rounded to at most five digits, in the safe
direction; each comparison is checked by `norm_num` in rational arithmetic. No logarithm is evaluated.
-/

noncomputable section

namespace OneBox

/-! ## Three small tools -/

/-- A sum of powers which is at most `U` at the time `p` and at least `D` at the time `q`. -/
theorem IsPowerSum.top_of_bounds {f : ℕ → ℝ} (hf : IsPowerSum f) {p q : ℕ} (hp : 2 ≤ p) (hpq : p < q) {U D x : ℝ} (hD0 : 0 < D) (hU : f p ≤ U) (hD : D ≤ f q)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (hn : U ^ q * (1 + x ^ q) ^ p ≤ D ^ p * (1 + x ^ p) ^ q) : ∃ L, Top f x L p := by
  have hDp : 0 < D ^ p := pow_pos hD0 p
  have hfp : 0 ≤ f p := hf.nonneg hp
  have hU0 : 0 ≤ U := hfp.trans hU
  refine hf.top (C := U ^ q / D ^ p) hp hpq hx0 hx1 (hD0.trans_le hD) ?_ ?_
  · calc f p ^ q ≤ U ^ q := pow_le_pow_left₀ hfp hU q
      _ = U ^ q / D ^ p * D ^ p := by field_simp
      _ ≤ U ^ q / D ^ p * f q ^ p := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hD0.le hD p) (by positivity)
  · rw [div_mul_eq_mul_div, div_le_iff₀ hDp]
    linarith

/-- From `(2 a) ^ p ≤ (2 b) ^ q` and `b ≤ B` to `a ≤ A`. -/
theorem flux_bound {a b A B : ℝ} {p q : ℕ} (h : (2 * a) ^ p ≤ (2 * b) ^ q) (hb0 : 0 ≤ b) (hb : b ≤ B) (hp : p ≠ 0) (hA : 0 ≤ A) (hn : (2 * B) ^ q ≤ (2 * A) ^ p) : a ≤ A := by
  have h1 : (2 * b) ^ q ≤ (2 * B) ^ q := pow_le_pow_left₀ (by linarith) (by linarith) q
  have h2 := le_of_pow_le_pow_left₀ hp (by linarith) (h.trans (h1.trans hn))
  linarith

/-- A lower bound for `t` from `1 ≤ c * t ^ n`-type inequalities. -/
theorem lower_bound {t s A B c : ℝ} {n : ℕ} (hn : n ≠ 0) (ht : 0 ≤ t) (hAB : c ≤ A * t ^ n) (hAs : A ≤ B) (hs : B * s ^ n ≤ c) (hB : 0 < B) : s ≤ t := by
  by_contra h
  push Not at h
  have h1 : t ^ n < s ^ n := pow_lt_pow_left₀ h ht hn
  have h2 : A * t ^ n ≤ B * t ^ n := mul_le_mul_of_nonneg_right hAs (pow_nonneg ht n)
  have h3 : B * t ^ n < B * s ^ n := mul_lt_mul_of_pos_left h1 hB
  linarith

section Chain

variable {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ}

/-- the weight without flux -/
local notation "W" => flux V false false false
/-- the weight of one unit of flux along the axis 0, 1, 2 -/
local notation "w₁₀₀" => flux V true false false
local notation "w₀₁₀" => flux V false true false
local notation "w₀₀₁" => flux V false false true
local notation "w₁₁₀" => flux V true true false

/-! ## The section `4 × 4` -/

/-- What is proved on the section `4 × 4`. -/
structure Stage44 (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop where
  W3 : flux V false false false 3 4 4 ≤ 1.00644
  small : 10 * flux V false true false 3 4 4 ≤ flux V false false false 3 4 4
  Q : flux V false true false 4 4 4 ≤ 0.05899
  H3 : flux V true false false 3 4 4 ≤ 0.05102
  W6 : 0.9967 ≤ flux V false false false 6 4 4
  H6 : flux V true false false 6 4 4 ≤ 0.09308
  H12 : flux V true false false 12 4 4 ≤ 0.19421

theorem stage44 (h : Cells V) (h1 : W 4 4 4 = 1) (h2 : W 3 4 4 ^ 4 ≤ 1.026) (h3 : w₀₁₀ 3 4 4 ≤ 1 / 10 * W 3 4 4) : Stage44 V := by
  have hW3 : W 3 4 4 ≤ 1.00644 := le_of_pow_le_pow_left₀ four_ne_zero (by norm_num) (h2.trans (by norm_num))
  have hq : w₀₁₀ 3 4 4 ≤ 0.100644 := by linarith
  have hQ : w₀₁₀ 4 4 4 ≤ 0.05899 :=
    flux_bound (h.lengthen true false (m := 1) (p := 3) (q := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) hq (by norm_num) (by norm_num) (by norm_num)
  have e4 : w₁₀₀ 4 4 4 = w₀₁₀ 4 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
  have H40 : 0 ≤ w₁₀₀ 4 4 4 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have H30 : 0 ≤ w₁₀₀ 3 4 4 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have H4 : w₁₀₀ 4 4 4 ≤ 0.05899 := e4 ▸ hQ
  have fp := h.plus false false (b := 4) (c := 4) (by norm_num) (by norm_num)
  have fm := h.minus false false (b := 4) (c := 4) (by norm_num) (by norm_num)
  have p34 := fp.pow_le (p := 3) (q := 4) (by norm_num) (by norm_num)
  have m34 := fm.pow_le (p := 3) (q := 4) (by norm_num) (by norm_num)
  have p3 := fp.nonneg (k := 3) (by norm_num)
  have m3 := fm.nonneg (k := 3) (by norm_num)
  simp only [h1] at p34 m34
  have hH3 : w₁₀₀ 3 4 4 ≤ 0.05102 := by
    have a : (0.95542 : ℝ) ^ 4 ≤ (W 3 4 4 - w₁₀₀ 3 4 4) ^ 4 :=
      ((by norm_num : (0.95542 : ℝ) ^ 4 ≤ (1 - 0.05899) ^ 3).trans (pow_le_pow_left₀ (by norm_num) (by linarith) 3)).trans m34
    have := le_of_pow_le_pow_left₀ four_ne_zero m3 a
    linarith
  -- the two ratios `X(3)^4 / X(4)^3` are at least one, and their product is at most `A^8 / (1 - Q^2)^3`
  have prod3 : (W 3 4 4 + w₁₀₀ 3 4 4) * (W 3 4 4 - w₁₀₀ 3 4 4) ≤ 1.00644 ^ 2 := by nlinarith [sq_nonneg (w₁₀₀ 3 4 4)]
  have prod3' := pow_le_pow_left₀ (mul_nonneg p3 m3) prod3 4
  rw [mul_pow] at prod3'
  have prod4 : (1 - 0.05899 ^ 2 : ℝ) ≤ (1 + w₁₀₀ 4 4 4) * (1 - w₁₀₀ 4 4 4) := by nlinarith
  have prod4' := pow_le_pow_left₀ (by norm_num) prod4 3
  rw [mul_pow] at prod4'
  have pos4p : 0 < (1 + w₁₀₀ 4 4 4) ^ 3 := by positivity
  have pos4m : 0 < (1 - w₁₀₀ 4 4 4) ^ 3 := pow_pos (by linarith) 3
  have x0 : (1.00644 ^ 2) ^ 4 / (1 - 0.05899 ^ 2) ^ 3 * (1 + (0.2696 : ℝ) ^ 4) ^ 3 ≤ (1 + 0.2696 ^ 3) ^ 4 := by norm_num
  have K0 : (0 : ℝ) < (1 - 0.05899 ^ 2) ^ 3 := by norm_num
  obtain ⟨L, tp⟩ := fp.top (p := 3) (q := 4) (C := (1.00644 ^ 2) ^ 4 / (1 - 0.05899 ^ 2) ^ 3) (x := 0.2696) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by simp only [h1]; linarith) (by
      simp only [h1]
      rw [div_mul_eq_mul_div, le_div_iff₀ K0]
      have a := mul_le_mul_of_nonneg_left prod4' (pow_nonneg p3 4)
      have b := mul_le_mul_of_nonneg_left m34 (mul_nonneg (pow_nonneg p3 4) pos4p.le)
      have c := mul_le_mul_of_nonneg_right prod3' pos4p.le
      nlinarith) x0
  obtain ⟨M, tm⟩ := fm.top (p := 3) (q := 4) (C := (1.00644 ^ 2) ^ 4 / (1 - 0.05899 ^ 2) ^ 3) (x := 0.2696) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by simp only [h1]; linarith) (by
      simp only [h1]
      rw [div_mul_eq_mul_div, le_div_iff₀ K0]
      have a := mul_le_mul_of_nonneg_left prod4' (pow_nonneg m3 4)
      have b := mul_le_mul_of_nonneg_left p34 (mul_nonneg (pow_nonneg m3 4) pos4m.le)
      have c := mul_le_mul_of_nonneg_right prod3' pos4m.le
      nlinarith) x0
  have W30 : 0 ≤ W 3 4 4 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  have mean : ∀ a : ℕ, (W a 4 4 + w₁₀₀ a 4 4 + (W a 4 4 - w₁₀₀ a 4 4)) / 2 = W a 4 4 := fun a => by ring
  have E6 := tp.mean_extrapolate tm (b := 4) (w := 6) (P := 3) (Q := 11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have E12 := tp.mean_extrapolate tm (b := 4) (w := 12) (P := 3) (Q := 11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simp only [mean, h1] at E6 E12
  have hW6 : 0.9967 ≤ W 6 4 4 :=
    lower_bound (n := 11 * 4 - 3 * 3) (B := 1.00644 ^ 18) (by norm_num) (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (by simpa using E6)
      (pow_le_pow_left₀ W30 hW3 18) (by norm_num) (by norm_num)
  have hW12 : 0.99341 ≤ W 12 4 4 :=
    lower_bound (n := 11 * 4 - 3 * 3) (B := 1.00644 ^ 36) (by norm_num) (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (by simpa using E12)
      (pow_le_pow_left₀ W30 hW3 36) (by norm_num) (by norm_num)
  have p46 := fp.pow_le_mul (m := 2) (p := 2) (q := 3) (by norm_num) (by norm_num) (by norm_num)
  have p412 := fp.pow_le_mul (m := 4) (p := 1) (q := 3) (by norm_num) (by norm_num) (by norm_num)
  norm_num [h1] at p46 p412
  have up : (1 + w₁₀₀ 4 4 4) ^ 3 ≤ (1.05899 : ℝ) ^ 3 := pow_le_pow_left₀ (by linarith) (by linarith) 3
  refine ⟨hW3, by linarith, hQ, hH3, hW6, ?_, ?_⟩
  · have := le_of_pow_le_pow_left₀ two_ne_zero (by norm_num : (0 : ℝ) ≤ 0.9967 + 0.09308) (p46.trans (up.trans (by norm_num)))
    linarith
  · have : (1.05899 : ℝ) ^ 3 ≤ 0.99341 + 0.19421 := by norm_num
    linarith

/-! ## The section `6 × 4` -/

/-- Lengthening one side by the factor `3 / 2`: `W` at the new length, from `W ≤ U` and a flux `≤ e` at the old one. -/
theorem longer (h : Cells V) {b c : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) {U v E : ℝ} (hU0 : 0 < U) (hU : W 4 b c ≤ U) (he : w₁₀₀ 4 b c ≤ E) (hE : 10 * E ≤ U) (hv : 0 ≤ v)
    (hvU : U ^ 3 ≤ v ^ 2) : W 6 b c ≤ v * (1 + 382 / 1000 * (E / U) ^ 2) := by
  have hp := (h.plus false false hb hc).pow_le_mul (m := 2) (p := 2) (q := 3) (by norm_num) (by norm_num) (by norm_num)
  have hm := (h.minus false false hb hc).pow_le_mul (m := 2) (p := 2) (q := 3) (by norm_num) (by norm_num) (by norm_num)
  have m0 := (h.minus false false hb hc).nonneg (k := 4) (by norm_num)
  have e0 : 0 ≤ w₁₀₀ 4 b c := h.nonneg_first (by norm_num) hb hc
  norm_num at hp hm
  have key := three_halves hU0 e0 (by linarith) hv hvU (hp.trans (pow_le_pow_left₀ (by linarith [h.nonneg false false (a := 4) (by norm_num) hb hc]) (by linarith) 3))
    (hm.trans (pow_le_pow_left₀ m0 (by linarith) 3))
  have mono : (w₁₀₀ 4 b c / U) ^ 2 ≤ (E / U) ^ 2 := pow_le_pow_left₀ (by positivity) (div_le_div_of_nonneg_right he hU0.le) 2
  have := mul_le_mul_of_nonneg_left mono hv
  linarith

/-- What is proved on the section `6 × 4`. -/
structure Stage64 (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop where
  W3 : flux V false false false 3 6 4 ≤ 1.01354
  H3 : flux V true false false 3 6 4 ≤ 0.0163
  H4 : flux V true false false 4 6 4 ≤ 0.02027
  W6 : 0.98323 ≤ flux V false false false 6 6 4

theorem stage64 (h : Cells V) (s : Stage44 V) : Stage64 V := by
  have W3 : W 3 6 4 ≤ 1.01354 := by
    have e1 : W 3 6 4 = W 6 3 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have e2 : W 4 3 4 = W 3 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have e3 : w₁₀₀ 4 3 4 = w₀₁₀ 3 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have := longer h (b := 3) (c := 4) (U := 1.00644) (v := 1.00968) (E := 0.100644) (by norm_num) (by norm_num) (by norm_num) (e2 ▸ s.W3) (by rw [e3]; linarith [s.small, s.W3])
      (by norm_num) (by norm_num) (by norm_num)
    rw [e1]
    exact this.trans (by norm_num)
  have H3 : w₁₀₀ 3 6 4 ≤ 0.0163 := by
    have e1 : w₁₀₀ 3 6 4 = w₀₁₀ 6 3 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have e2 : w₀₁₀ 4 3 4 = w₁₀₀ 3 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [e1]
    exact flux_bound (h.lengthen true false (m := 2) (p := 2) (q := 3) (b := 3) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (e2 ▸ s.H3) (by norm_num) (by norm_num) (by norm_num)
  have H4 : w₁₀₀ 4 6 4 ≤ 0.02027 := by
    have e1 : w₁₀₀ 4 6 4 = w₀₁₀ 6 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [e1]
    exact flux_bound (h.lengthen true false (m := 2) (p := 2) (q := 3) (b := 4) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) s.Q (by norm_num) (by norm_num) (by norm_num)
  have W4 : 0.9967 ≤ W 4 6 4 := by
    have e1 : W 4 6 4 = W 6 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    exact e1 ▸ s.W6
  have H30 : 0 ≤ w₁₀₀ 3 6 4 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have H40 : 0 ≤ w₁₀₀ 4 6 4 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨L, tp⟩ := (h.plus false false (b := 6) (c := 4) (by norm_num) (by norm_num)).top_of_bounds (p := 3) (q := 4) (U := 1.01354 + 0.0163) (D := 0.9967) (x := 0.35472)
    (by norm_num) (by norm_num) (by norm_num) (by linarith) (by linarith) (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨M, tm⟩ := (h.minus false false (b := 6) (c := 4) (by norm_num) (by norm_num)).top_of_bounds (p := 3) (q := 4) (U := 1.01354) (D := 0.9967 - 0.02027) (x := 0.35472)
    (by norm_num) (by norm_num) (by norm_num) (by linarith) (by linarith) (by norm_num) (by norm_num) (by norm_num)
  have mean : ∀ a : ℕ, (W a 6 4 + w₁₀₀ a 6 4 + (W a 6 4 - w₁₀₀ a 6 4)) / 2 = W a 6 4 := fun a => by ring
  have E6 := tp.mean_extrapolate tm (b := 4) (w := 6) (P := 4) (Q := 11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simp only [mean] at E6
  norm_num at E6
  have W30 : 0 ≤ W 3 6 4 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  refine ⟨W3, H3, H4, ?_⟩
  exact lower_bound (n := 32) (B := 1.01354 ^ 24) (c := 0.9967 ^ 66) (by norm_num) (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num))
    ((pow_le_pow_left₀ (by norm_num) W4 66).trans E6) (pow_le_pow_left₀ W30 W3 24) (by norm_num) (by norm_num)

/-! ## The section `6 × 6` -/

/-- What is proved on the section `6 × 6`: `W(4) ^ 3` is at most `1.01835 ^ 3` times `W(12)`. -/
structure Stage66 (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop where
  H4 : flux V true false false 4 6 6 ≤ 0.00409
  W4 : 0.98323 ≤ flux V false false false 4 6 6
  W12 : flux V false false false 4 6 6 ^ 3 ≤ 1.01835 ^ 3 * flux V false false false 12 6 6

theorem stage66 (h : Cells V) (s : Stage44 V) (t : Stage64 V) : Stage66 V := by
  have e1 : ∀ a : ℕ, 2 ≤ a → W a 6 6 = W 6 6 a := fun a ha => h.swap02 _ _ _ ha (by norm_num) (by norm_num)
  have e2 : ∀ a : ℕ, 2 ≤ a → w₁₀₀ a 6 6 = w₀₀₁ 6 6 a := fun a ha => h.swap02 _ _ _ ha (by norm_num) (by norm_num)
  have W3 : W 3 6 6 ≤ 1.02116 := by
    have f1 : W 4 6 3 = W 3 6 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₁₀₀ 4 6 3 = w₀₀₁ 3 6 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f3 : w₀₀₁ 3 6 4 = w₀₀₁ 6 3 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f4 : w₀₀₁ 4 3 4 = w₀₀₁ 3 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f5 : w₀₀₁ 3 4 4 = w₀₁₀ 3 4 4 := h.swap12 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have hq : w₀₀₁ 4 3 4 ≤ 0.100644 := by rw [f4, f5]; linarith [s.small, s.W3]
    have he : w₁₀₀ 4 6 3 ≤ 0.04516 := by
      rw [f2, f3]
      exact flux_bound (h.lengthen false true (m := 2) (p := 2) (q := 3) (b := 3) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
        (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) hq (by norm_num) (by norm_num) (by norm_num)
    have := longer h (b := 6) (c := 3) (U := 1.01354) (v := 1.02038) (E := 0.04516) (by norm_num) (by norm_num) (by norm_num) (f1 ▸ t.W3) he (by norm_num) (by norm_num) (by norm_num)
    rw [e1 3 (by norm_num)]
    exact this.trans (by norm_num)
  have fl : ∀ {a : ℕ} {B A : ℝ}, 2 ≤ a → w₁₀₀ a 6 4 ≤ B → 0 ≤ A → (2 * B) ^ 3 ≤ (2 * A) ^ 2 → w₁₀₀ a 6 6 ≤ A := fun {a B A} ha hB hA hn => by
    have f1 : w₀₀₁ 4 6 a = w₁₀₀ a 6 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) ha
    rw [e2 a ha]
    exact flux_bound (h.lengthen false true (m := 2) (p := 2) (q := 3) (b := 6) (c := a) (by norm_num) (by norm_num) (by norm_num) (by norm_num) ha)
      (h.nonneg _ _ (by norm_num) (by norm_num) ha) (f1 ▸ hB) (by norm_num) hA hn
  have H3 : w₁₀₀ 3 6 6 ≤ 0.00295 := fl (by norm_num) t.H3 (by norm_num) (by norm_num)
  have H4 : w₁₀₀ 4 6 6 ≤ 0.00409 := fl (by norm_num) t.H4 (by norm_num) (by norm_num)
  have W4 : 0.98323 ≤ W 4 6 6 := e1 4 (by norm_num) ▸ t.W6
  have H30 : 0 ≤ w₁₀₀ 3 6 6 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have H40 : 0 ≤ w₁₀₀ 4 6 6 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨L, tp⟩ := (h.plus false false (b := 6) (c := 6) (by norm_num) (by norm_num)).top_of_bounds (p := 3) (q := 4) (U := 1.02116 + 0.00295) (D := 0.98323) (x := 0.37519)
    (by norm_num) (by norm_num) (by norm_num) (by linarith) (by linarith) (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨M, tm⟩ := (h.minus false false (b := 6) (c := 6) (by norm_num) (by norm_num)).top_of_bounds (p := 3) (q := 4) (U := 1.02116) (D := 0.98323 - 0.00409) (x := 0.37519)
    (by norm_num) (by norm_num) (by norm_num) (by linarith) (by linarith) (by norm_num) (by norm_num) (by norm_num)
  have mean : ∀ a : ℕ, (W a 6 6 + w₁₀₀ a 6 6 + (W a 6 6 - w₁₀₀ a 6 6)) / 2 = W a 6 6 := fun a => by ring
  have E12 := tp.mean_extrapolate tm (b := 4) (w := 12) (P := 5) (Q := 13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simp only [mean] at E12
  norm_num at E12
  have W30 : 0 ≤ W 3 6 6 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  have W120 : 0 ≤ W 12 6 6 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  refine ⟨H4, W4, ?_⟩
  by_contra hcon
  push Not at hcon
  have a1 : (1.01835 ^ 3 * W 12 6 6) ^ 37 < (W 4 6 6 ^ 3) ^ 37 := pow_lt_pow_left₀ hcon (by positivity) (by norm_num)
  have a2 : W 3 6 6 ^ 60 ≤ 1.02116 ^ 60 := pow_le_pow_left₀ W30 W3 60
  have a3 : (0.98323 : ℝ) ^ 45 ≤ W 4 6 6 ^ 45 := pow_le_pow_left₀ (by norm_num) W4 45
  have a4 : (1.02116 : ℝ) ^ 60 ≤ 0.98323 ^ 45 * 1.01835 ^ 111 := by norm_num
  have p4 : 0 < W 4 6 6 := lt_of_lt_of_le (by norm_num) W4
  -- `W4 ^ 156 * m ^ 111 ≤ U ^ 60 * (m ^ 3 W12) ^ 37 < U ^ 60 * W4 ^ 111`
  have b1 : W 4 6 6 ^ 156 * 1.01835 ^ 111 ≤ 1.02116 ^ 60 * (1.01835 ^ 3 * W 12 6 6) ^ 37 := by
    have c1 : W 4 6 6 ^ 156 ≤ 1.02116 ^ 60 * W 12 6 6 ^ 37 := E12.trans (mul_le_mul_of_nonneg_right a2 (pow_nonneg W120 _))
    have c2 := mul_le_mul_of_nonneg_right c1 (by positivity : (0 : ℝ) ≤ 1.01835 ^ 111)
    refine c2.trans (le_of_eq ?_)
    ring
  have b2 : 1.02116 ^ 60 * (1.01835 ^ 3 * W 12 6 6) ^ 37 < 1.02116 ^ 60 * (W 4 6 6 ^ 3) ^ 37 := mul_lt_mul_of_pos_left a1 (by positivity)
  have b3 : W 4 6 6 ^ 45 * 1.01835 ^ 111 * W 4 6 6 ^ 111 < 1.02116 ^ 60 * W 4 6 6 ^ 111 := by
    have d1 : W 4 6 6 ^ 45 * 1.01835 ^ 111 * W 4 6 6 ^ 111 = W 4 6 6 ^ 156 * 1.01835 ^ 111 := by ring
    have d2 : (W 4 6 6 ^ 3) ^ 37 = W 4 6 6 ^ 111 := by rw [← pow_mul]
    rw [d1, ← d2]
    exact b1.trans_lt b2
  have b4 := lt_of_mul_lt_mul_right b3 (pow_pos p4 111).le
  have b5 := mul_le_mul_of_nonneg_right a3 (by positivity : (0 : ℝ) ≤ 1.01835 ^ 111)
  linarith

/-! ## The section `12 × 6` -/

theorem cube_root {x : ℝ} (hx : 0 ≤ x) : ∃ u : ℝ, 0 ≤ u ∧ u ^ 3 = x :=
  ⟨x ^ (((3 : ℕ) : ℝ)⁻¹), Real.rpow_nonneg hx _, Real.rpow_inv_natCast_pow hx three_ne_zero⟩

/-- What is proved on the section `12 × 6`, with `w = W(12; 12, 6) ^ (1/3)`. -/
structure Stage126 (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (w : ℝ) : Prop where
  cube : w ^ 3 = flux V false false false 12 12 6
  low : 0.92606 ≤ w
  W4 : flux V false false false 4 12 6 ≤ 1.04567 * w
  H4 : flux V true false false 4 12 6 ≤ 0.00004

theorem stage126 (h : Cells V) (s : Stage44 V) (t : Stage66 V) : ∃ w, Stage126 V w := by
  have W40 : 0 < W 4 6 6 := lt_of_lt_of_le (by norm_num) t.W4
  have P0 : 0 ≤ W 12 6 6 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨u, hu0, hu⟩ := cube_root P0
  have W4u : W 4 6 6 ≤ 1.01835 * u := le_of_pow_le_pow_left₀ three_ne_zero (by positivity) (by rw [mul_pow, hu]; exact t.W12)
  have hul : 0.96551 ≤ u := by linarith [t.W4]
  have hu2 : (0.96551 : ℝ) ^ 2 ≤ u ^ 2 := pow_le_pow_left₀ (by norm_num) hul 2
  have hu3 : (0.96551 : ℝ) ^ 3 ≤ u ^ 3 := pow_le_pow_left₀ (by norm_num) hul 3
  -- the flux along the side which is doubled
  have hE : w₁₀₀ 6 4 6 ≤ 0.04017 := by
    have f1 : w₁₀₀ 6 4 6 = w₀₀₁ 6 4 6 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₀₁ 4 4 6 = w₁₀₀ 6 4 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1]
    exact flux_bound (h.lengthen false true (m := 2) (p := 2) (q := 3) (b := 4) (c := 6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (f2 ▸ s.H6) (by norm_num) (by norm_num) (by norm_num)
  have E0 : 0 ≤ w₁₀₀ 6 4 6 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have W4 : W 4 12 6 ≤ 1.03877 * u ^ 2 := by
    have f1 : W 4 12 6 = W 12 4 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : W 6 4 6 = W 4 6 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have d := h.double false false (a := 6) (b := 4) (c := 6) (by norm_num) (by norm_num) (by norm_num)
    norm_num at d
    rw [f2] at d
    have a1 := pow_le_pow_left₀ W40.le W4u 2
    have a2 := pow_le_pow_left₀ E0 hE 2
    rw [f1]
    norm_num at a1 a2 hu2 ⊢
    nlinarith
  have H4 : w₁₀₀ 4 12 6 ≤ 0.00004 := by
    have f1 : w₁₀₀ 4 12 6 = w₀₁₀ 12 4 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₁₀ 6 4 6 = w₁₀₀ 4 6 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1]
    exact flux_bound (h.lengthen true false (m := 6) (p := 1) (q := 2) (b := 4) (c := 6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (f2 ▸ t.H4) (by norm_num) (by norm_num) (by norm_num)
  have H6 : w₁₀₀ 6 12 6 ≤ 0.00026 := by
    have f1 : w₁₀₀ 6 12 6 = w₀₁₀ 12 6 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₁₀ 4 6 6 = w₁₀₀ 6 4 6 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1]
    exact flux_bound (h.lengthen true false (m := 4) (p := 1) (q := 3) (b := 6) (c := 6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (f2 ▸ hE) (by norm_num) (by norm_num) (by norm_num)
  have W6 : W 6 12 6 = u ^ 3 := (h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)).trans hu.symm
  have H40 : 0 ≤ w₁₀₀ 4 12 6 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have H60 : 0 ≤ w₁₀₀ 6 12 6 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have up : 0 < u := lt_of_lt_of_le (by norm_num) hul
  norm_num at hu2 hu3
  obtain ⟨L, tp⟩ := (h.plus false false (b := 12) (c := 6) (by norm_num) (by norm_num)).top_of_bounds (p := 4) (q := 6) (U := 1.03882 * u ^ 2) (D := u ^ 3) (x := 0.46246)
    (by norm_num) (by norm_num) (by positivity) (by nlinarith) (by linarith) (by norm_num) (by norm_num) (by
      have n : (1.03882 : ℝ) ^ 6 * (1 + 0.46246 ^ 6) ^ 4 ≤ (1 + 0.46246 ^ 4) ^ 6 := by norm_num
      calc (1.03882 * u ^ 2) ^ 6 * (1 + (0.46246 : ℝ) ^ 6) ^ 4 = u ^ 12 * (1.03882 ^ 6 * (1 + 0.46246 ^ 6) ^ 4) := by ring
        _ ≤ u ^ 12 * (1 + 0.46246 ^ 4) ^ 6 := mul_le_mul_of_nonneg_left n (by positivity)
        _ = _ := by ring)
  obtain ⟨M, tm⟩ := (h.minus false false (b := 12) (c := 6) (by norm_num) (by norm_num)).top_of_bounds (p := 4) (q := 6) (U := 1.03877 * u ^ 2) (D := 0.99971 * u ^ 3) (x := 0.46246)
    (by norm_num) (by norm_num) (by positivity) (by linarith) (by nlinarith) (by norm_num) (by norm_num) (by
      have n : (1.03877 : ℝ) ^ 6 * (1 + 0.46246 ^ 6) ^ 4 ≤ 0.99971 ^ 4 * (1 + 0.46246 ^ 4) ^ 6 := by norm_num
      calc (1.03877 * u ^ 2) ^ 6 * (1 + (0.46246 : ℝ) ^ 6) ^ 4 = u ^ 12 * (1.03877 ^ 6 * (1 + 0.46246 ^ 6) ^ 4) := by ring
        _ ≤ u ^ 12 * (0.99971 ^ 4 * (1 + 0.46246 ^ 4) ^ 6) := mul_le_mul_of_nonneg_left n (by positivity)
        _ = _ := by ring)
  have mean : ∀ a : ℕ, (W a 12 6 + w₁₀₀ a 12 6 + (W a 12 6 - w₁₀₀ a 12 6)) / 2 = W a 12 6 := fun a => by ring
  have E12 := tp.mean_extrapolate tm (b := 6) (w := 12) (P := 2) (Q := 9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simp only [mean, W6] at E12
  norm_num at E12
  obtain ⟨w, hw0, hw⟩ := cube_root (h.nonneg false false (a := 12) (b := 12) (c := 6) (by norm_num) (by norm_num) (by norm_num))
  have W40' : 0 ≤ W 4 12 6 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  have key : u ^ 2 ≤ 1.00664 * w := by
    refine le_of_pow_le_pow_left₀ (n := 138) (by norm_num) (by positivity) ?_
    have a1 : (u ^ 3) ^ 108 ≤ (1.03877 * u ^ 2) ^ 24 * (w ^ 3) ^ 46 := by
      rw [hw]
      exact E12.trans (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ W40' W4 24) (pow_nonneg (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) _))
    have a2 : u ^ 48 * (u ^ 2) ^ 138 ≤ u ^ 48 * (1.03877 ^ 24 * w ^ 138) := by
      calc u ^ 48 * (u ^ 2) ^ 138 = (u ^ 3) ^ 108 := by rw [← pow_mul, ← pow_add, ← pow_mul]
        _ ≤ (1.03877 * u ^ 2) ^ 24 * (w ^ 3) ^ 46 := a1
        _ = _ := by rw [mul_pow, ← pow_mul, ← pow_mul]; ring
    have a3 := le_of_mul_le_mul_left a2 (pow_pos up 48)
    have a4 : (1.03877 : ℝ) ^ 24 ≤ 1.00664 ^ 138 := by norm_num
    calc (u ^ 2) ^ 138 ≤ 1.03877 ^ 24 * w ^ 138 := a3
      _ ≤ 1.00664 ^ 138 * w ^ 138 := mul_le_mul_of_nonneg_right a4 (pow_nonneg hw0 _)
      _ = (1.00664 * w) ^ 138 := (mul_pow _ _ _).symm
  exact ⟨w, hw, by linarith, by linarith, H4⟩

/-! ## The section `12 × 12` -/

/-- The weight of one unit of flux along the axis 2 at the time `6` on the section `12 × 12`. -/
theorem last_flux (h : Cells V) (s : Stage44 V) : w₀₀₁ 6 12 12 ≤ 0.00089 := by
  have b0 : w₀₁₀ 12 4 4 ≤ 0.00083 :=
    flux_bound (h.lengthen true false (m := 4) (p := 1) (q := 3) (b := 4) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) s.Q (by norm_num) (by norm_num) (by norm_num)
  have b1 : |w₁₁₀ 4 12 4| ≤ 0.00083 := by
    have f : w₁₁₀ 4 12 4 = w₁₁₀ 12 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f]
    exact (h.abs_le true false (by norm_num) (by norm_num) (by norm_num)).trans b0
  have a1 : w₀₁₀ 4 12 4 ≤ 0.19421 := by
    have f : w₀₁₀ 4 12 4 = w₁₀₀ 12 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    exact f ▸ s.H12
  have a0 : 0 ≤ w₀₁₀ 4 12 4 := h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)
  have c1 : w₀₁₀ 12 12 4 ≤ 0.00733 := by
    have hp := (h.plus true false (b := 12) (c := 4) (by norm_num) (by norm_num)).pow_le_mul (m := 4) (p := 1) (q := 3) (by norm_num) (by norm_num) (by norm_num)
    have hm := (h.minus true false (b := 12) (c := 4) (by norm_num) (by norm_num)).pow_le_mul (m := 4) (p := 1) (q := 3) (by norm_num) (by norm_num) (by norm_num)
    norm_num at hp hm
    have e : w₀₁₀ 12 12 4 ≤ w₀₁₀ 4 12 4 ^ 3 + 3 * w₀₁₀ 4 12 4 * w₁₁₀ 4 12 4 ^ 2 := by nlinarith
    have q1 := pow_le_pow_left₀ a0 a1 3
    have q2 : w₁₁₀ 4 12 4 ^ 2 ≤ 0.00083 ^ 2 := by rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) b1 2
    have q3 : w₀₁₀ 4 12 4 * w₁₁₀ 4 12 4 ^ 2 ≤ 0.19421 * 0.00083 ^ 2 := mul_le_mul a1 q2 (sq_nonneg _) (by norm_num)
    norm_num at q1 q3 ⊢
    linarith
  have c2 : w₀₀₁ 4 12 12 ≤ 0.00733 := by
    have f1 : w₀₀₁ 4 12 12 = w₁₀₀ 12 12 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₁₀₀ 12 12 4 = w₀₁₀ 12 12 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1, f2]; exact c1
  exact flux_bound (h.lengthen false true (m := 2) (p := 2) (q := 3) (b := 12) (c := 12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
    (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) c2 (by norm_num) (by norm_num) (by norm_num)

/-- **Steps 0 to 5 of the proof.** On the square `12 × 12` the partition function without twist is close to the power of its largest base at the time `9`. -/
theorem chain (h : Cells V) (h1 : W 4 4 4 = 1) (h2 : W 3 4 4 ^ 4 ≤ 1.026) (h3 : w₀₁₀ 3 4 4 ≤ 1 / 10 * W 3 4 4) :
    ∃ L : ℝ, 0 < L ∧ (∀ k, 2 ≤ k → L ^ k ≤ V false false false k 12 12) ∧ V false false false 9 12 12 ≤ (1 + 0.214 ^ 3) * L ^ 9 := by
  have s := stage44 h h1 h2 h3
  obtain ⟨w, t⟩ := stage126 h s (stage66 h s (stage64 h s))
  have w0 : 0 < w := lt_of_lt_of_le (by norm_num) t.low
  have w2 : (0.92606 : ℝ) ^ 2 ≤ w ^ 2 := pow_le_pow_left₀ (by norm_num) t.low 2
  have w3 : (0.92606 : ℝ) ^ 3 ≤ w ^ 3 := pow_le_pow_left₀ (by norm_num) t.low 3
  have hE : w₁₀₀ 6 12 4 ≤ 0.00323 := by
    have f1 : w₁₀₀ 6 12 4 = w₀₁₀ 12 6 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₁₀ 4 6 4 = w₁₀₀ 6 4 4 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1]
    exact flux_bound (h.lengthen true false (m := 4) (p := 1) (q := 3) (b := 6) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (f2 ▸ s.H6) (by norm_num) (by norm_num) (by norm_num)
  have E0 : 0 ≤ w₁₀₀ 6 12 4 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  have W4 : W 4 12 12 ≤ (1.04567 * w) ^ 2 + 0.00323 ^ 2 := by
    have f1 : W 4 12 12 = W 12 12 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : W 6 12 4 = W 4 12 6 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have d := h.double false false (a := 6) (b := 12) (c := 4) (by norm_num) (by norm_num) (by norm_num)
    norm_num at d
    rw [f2] at d
    rw [f1]
    exact d.trans (add_le_add (pow_le_pow_left₀ (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) t.W4 2) (pow_le_pow_left₀ E0 hE 2))
  have H4 : w₁₀₀ 4 12 12 ≤ 0.00001 := by
    have f1 : w₁₀₀ 4 12 12 = w₀₀₁ 12 12 4 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₀₁ 6 12 4 = w₁₀₀ 4 12 6 := h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1]
    exact flux_bound (h.lengthen false true (m := 6) (p := 1) (q := 2) (b := 12) (c := 4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num))
      (h.nonneg _ _ (by norm_num) (by norm_num) (by norm_num)) (f2 ▸ t.H4) (by norm_num) (by norm_num) (by norm_num)
  have W6 : W 6 12 12 = w ^ 3 := (h.swap02 _ _ _ (by norm_num) (by norm_num) (by norm_num)).trans t.cube.symm
  have H60 : 0 ≤ w₁₀₀ 6 12 12 := h.nonneg_first (by norm_num) (by norm_num) (by norm_num)
  norm_num at w2 w3
  have hX := h.plus false false (b := 12) (c := 12) (by norm_num) (by norm_num)
  obtain ⟨L, tp⟩ := hX.top_of_bounds (p := 4) (q := 6) (U := 1.09346 * w ^ 2) (D := w ^ 3) (x := 0.5955)
    (by norm_num) (by norm_num) (by positivity) (by norm_num at W4 ⊢; nlinarith) (by linarith) (by norm_num) (by norm_num) (by
      have n : (1.09346 : ℝ) ^ 6 * (1 + 0.5955 ^ 6) ^ 4 ≤ (1 + 0.5955 ^ 4) ^ 6 := by norm_num
      calc (1.09346 * w ^ 2) ^ 6 * (1 + (0.5955 : ℝ) ^ 6) ^ 4 = w ^ 12 * (1.09346 ^ 6 * (1 + 0.5955 ^ 6) ^ 4) := by ring
        _ ≤ w ^ 12 * (1 + 0.5955 ^ 4) ^ 6 := mul_le_mul_of_nonneg_left n (by positivity)
        _ = _ := by ring)
  have hL := tp.pos
  have u6 := tp.upper (by norm_num) (k := 6) (by norm_num)
  have u9 := tp.upper (by norm_num) (k := 9) (by norm_num)
  have L6 : 0.7602 ≤ L ^ 6 := by
    have : (0.92606 : ℝ) ^ 3 ≤ (1 + 0.5955 ^ 6) * L ^ 6 := by norm_num at u6 ⊢; linarith
    norm_num at this ⊢
    linarith
  have L9 : 0.6628 ≤ L ^ 9 := by
    refine le_of_pow_le_pow_left₀ two_ne_zero (pow_pos hL 9).le ?_
    calc (0.6628 : ℝ) ^ 2 ≤ 0.7602 ^ 3 := by norm_num
      _ ≤ (L ^ 6) ^ 3 := pow_le_pow_left₀ (by norm_num) L6 3
      _ = (L ^ 9) ^ 2 := by ring
  -- the three sectors with electric flux
  have g1 := last_flux h s
  have T : ∀ h₁ h₂ : Bool, w₀₀₁ 6 12 12 = flux V false h₁ h₂ 6 12 12 ∨ flux V false h₁ h₂ 6 12 12 ≤ w₀₀₁ 6 12 12 → sector V false h₁ h₂ 9 12 12 ≤ 0.00008 := fun h₁ h₂ hh => by
    have b1 : flux V false h₁ h₂ 6 12 12 ≤ 0.00089 := hh.elim (fun e => e ▸ g1) fun e => e.trans g1
    have b2 := h.abs_le h₁ h₂ (a := 6) (b := 12) (c := 12) (by norm_num) (by norm_num) (by norm_num)
    have b3 : sector V false h₁ h₂ 6 12 12 ≤ 0.00178 := by
      rw [sector_false]
      linarith [le_abs_self (flux V true h₁ h₂ 6 12 12)]
    have hS := h.power false h₁ h₂ (b := 12) (c := 12) (by norm_num) (by norm_num)
    have b4 := hS.pow_le_mul (m := 3) (p := 2) (q := 3) (by norm_num) (by norm_num) (by norm_num)
    norm_num at b4
    exact le_of_pow_le_pow_left₀ two_ne_zero (by norm_num) (b4.trans ((pow_le_pow_left₀ (hS.nonneg (by norm_num)) b3 3).trans (by norm_num)))
  have T01 := T false true (Or.inl rfl)
  have T10 := T true false (Or.inl (h.swap12 _ _ _ (by norm_num) (by norm_num) (by norm_num)))
  have T11 := T true true (Or.inr (by
    have f1 : flux V false true true 6 12 12 = flux V true false true 12 6 12 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    have f2 : w₀₀₁ 6 12 12 = w₀₀₁ 12 6 12 := h.swap01 _ _ _ (by norm_num) (by norm_num) (by norm_num)
    rw [f1, f2]
    exact (le_abs_self _).trans (h.abs_le false true (by norm_num) (by norm_num) (by norm_num))))
  refine ⟨L, hL, fun k hk => ?_, ?_⟩
  · have n : ∀ h₁ h₂ : Bool, 0 ≤ sector V false h₁ h₂ k 12 12 := fun h₁ h₂ => (h.power false h₁ h₂ (b := 12) (c := 12) (by norm_num) (by norm_num)).nonneg hk
    have := tp.low k hk
    rw [sum_sectors V false k 12 12, sector_false V false false]
    linarith [n true false, n false true, n true true]
  · rw [sum_sectors V false 9 12 12, sector_false V false false]
    have n : (0.5955 : ℝ) ^ 9 + 0.00024 / 0.6628 ≤ 0.214 ^ 3 := by norm_num
    have n' := mul_le_mul_of_nonneg_right n (pow_pos hL 9).le
    have n'' : (0.00024 : ℝ) ≤ 0.00024 / 0.6628 * L ^ 9 := by
      rw [div_mul_eq_mul_div, le_div_iff₀ (by norm_num)]
      linarith
    linarith

end Chain

end OneBox
