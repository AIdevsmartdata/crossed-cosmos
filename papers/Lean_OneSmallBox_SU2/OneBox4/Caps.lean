/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Rules

/-!
# Caps, and the extrapolation to a longer time (Lemmas 2 and 5 of the text)

A number `x` is a cap for the section `b × c × d` if in each of the eight magnetic sectors the largest base dominates: the other bases are at most `x` times the largest one, and at the time 3 their weight is at most
`x ^ 3` times that of the largest one (`Caps`). The unit of time is here one fourth of the side of the first cube, so the cap of the text is `x ^ 4`.

* `cap`       : the bound (7) of the text;
* `sum_cap`   : the bound (8) of the text. The eight defects are nonnegative, so each is at most their sum. In the form used here: a product of eight numbers instead of a sum of logarithms;
* `W_longer`  : the inequality (6) of the text, with the last time at infinity in the comparison with the two-level model.
-/

noncomputable section

namespace OneBox4

open OneBox

/-! ### The extrapolation for a mean of several sums of powers -/

/-- Hölder's inequality for a finite sum, with a third factor `1`. -/
theorem holder_sum {ι : Type*} [Fintype ι] [Nonempty ι] {a c : ℝ} (ha : 0 ≤ a) (hc : 0 ≤ c) (hac : a + c ≤ 1) {x y : ι → ℝ} (hx : ∀ i, 0 < x i) (hy : ∀ i, 0 < y i) :
    (∑ i, x i ^ a * y i ^ c) / Fintype.card ι ≤ ((∑ i, x i) / Fintype.card ι) ^ a * ((∑ i, y i) / Fintype.card ι) ^ c := by
  have hn : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  obtain ⟨X, hX⟩ : ∃ X, X = (∑ i, x i) / (Fintype.card ι : ℝ) := ⟨_, rfl⟩
  obtain ⟨Y, hY⟩ : ∃ Y, Y = (∑ i, y i) / (Fintype.card ι : ℝ) := ⟨_, rfl⟩
  have X0 : 0 < X := hX ▸ div_pos (Finset.sum_pos (fun i _ => hx i) Finset.univ_nonempty) hn
  have Y0 : 0 < Y := hY ▸ div_pos (Finset.sum_pos (fun i _ => hy i) Finset.univ_nonempty) hn
  rw [← hX, ← hY]
  have one : ∀ i, x i ^ a * y i ^ c ≤ X ^ a * Y ^ c * (a / X * x i + c / Y * y i + (1 - a - c)) := fun i => by
    have h := Real.geom_mean_le_arith_mean3_weighted ha hc (by linarith : 0 ≤ 1 - a - c) (div_nonneg (hx i).le X0.le) (div_nonneg (hy i).le Y0.le) zero_le_one (by ring)
    rw [Real.one_rpow, mul_one, mul_one, Real.div_rpow (hx i).le X0.le, Real.div_rpow (hy i).le Y0.le] at h
    have pX := Real.rpow_pos_of_pos X0 a
    have pY := Real.rpow_pos_of_pos Y0 c
    calc x i ^ a * y i ^ c = X ^ a * Y ^ c * (x i ^ a / X ^ a * (y i ^ c / Y ^ c)) := by field_simp
      _ ≤ X ^ a * Y ^ c * (a * (x i / X) + c * (y i / Y) + (1 - a - c)) := mul_le_mul_of_nonneg_left h (mul_pos pX pY).le
      _ = _ := by ring
  have s := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) => one i
  rw [← Finset.mul_sum, Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at s
  have eX : ∑ i, x i = X * Fintype.card ι := by rw [hX]; field_simp
  have eY : ∑ i, y i = Y * Fintype.card ι := by rw [hY]; field_simp
  rw [eX, eY] at s
  have e : a / X * (X * Fintype.card ι) + c / Y * (Y * Fintype.card ι) + (Fintype.card ι : ℝ) * (1 - a - c) = Fintype.card ι := by field_simp; ring
  rw [e] at s
  exact (div_le_iff₀ hn).2 s

/-- **Lemma 2 (a) of the text.** The extrapolation for the mean of finitely many sums of powers with the same cap `x`. -/
theorem mean_extrapolate {ι : Type*} [Fintype ι] [Nonempty ι] {f : ι → ℕ → ℝ} {x : ℝ} {L : ι → ℝ} {s : ℕ} (hf : ∀ i, Top (f i) x (L i) s) (hx : 0 ≤ x) (hs : 2 ≤ s) {b k P Q : ℕ}
    (hsb : s < b) (hP : 1 ≤ P) (hPQ : P ≤ Q) (hn : (1 + x ^ b) ^ Q ≤ (1 + x ^ s) ^ P) (hk : 2 ≤ k) (hw : P * k + (b * Q - s * P) ≤ Q * k) :
    ((∑ i, f i b) / Fintype.card ι) ^ (Q * k) ≤ ((∑ i, f i s) / Fintype.card ι) ^ (P * k) * ((∑ i, f i k) / Fintype.card ι) ^ (b * Q - s * P) := by
  obtain ⟨N, hN⟩ : ∃ N, N = b * Q - s * P := ⟨_, rfl⟩
  rw [← hN] at hw ⊢
  have hQk : 0 < Q * k := Nat.mul_pos (by omega) (by omega)
  have hQk' : (0 : ℝ) < ((Q * k : ℕ) : ℝ) := by exact_mod_cast hQk
  obtain ⟨a, ha⟩ : ∃ a : ℝ, a = ((P * k : ℕ) : ℝ) / ((Q * k : ℕ) : ℝ) := ⟨_, rfl⟩
  obtain ⟨c, hc⟩ : ∃ c : ℝ, c = (N : ℝ) / ((Q * k : ℕ) : ℝ) := ⟨_, rfl⟩
  have ha0 : 0 ≤ a := by rw [ha]; positivity
  have hc0 : 0 ≤ c := by rw [hc]; positivity
  have hac : a + c ≤ 1 := by rw [ha, hc, ← add_div, div_le_one hQk']; exact_mod_cast hw
  have hra : ∀ {t : ℝ}, 0 ≤ t → (t ^ a) ^ (Q * k) = t ^ (P * k) := fun {t} ht => by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht, ha, div_mul_cancel₀ _ hQk'.ne', Real.rpow_natCast]
  have hrc : ∀ {t : ℝ}, 0 ≤ t → (t ^ c) ^ (Q * k) = t ^ N := fun {t} ht => by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht, hc, div_mul_cancel₀ _ hQk'.ne', Real.rpow_natCast]
  have pos : ∀ i {n : ℕ}, 2 ≤ n → 0 < f i n := fun i {n} hn => (pow_pos (hf i).pos _).trans_le ((hf i).low _ hn)
  have one : ∀ i, f i b ≤ f i s ^ a * f i k ^ c := fun i => by
    have h := hf i
    have ps := (pos i hs).le
    have pk := (pos i hk).le
    have pb := (pos i (by omega : 2 ≤ b)).le
    refine le_of_pow_le_pow_left₀ hQk.ne' (mul_nonneg (Real.rpow_nonneg ps _) (Real.rpow_nonneg pk _)) ?_
    rw [mul_pow, hra ps, hrc pk, pow_mul, pow_mul]
    calc (f i b ^ Q) ^ k ≤ (f i s ^ P * L i ^ N) ^ k := pow_le_pow_left₀ (pow_nonneg pb _) (hN ▸ h.extrapolate hx hs hsb hP hPQ hn) k
      _ = (f i s ^ P) ^ k * (L i ^ k) ^ N := by rw [mul_pow, ← pow_mul (L i), ← pow_mul (L i), mul_comm N k]
      _ ≤ (f i s ^ P) ^ k * f i k ^ N := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (pow_pos h.pos _).le (h.low k hk) N) (pow_nonneg (pow_nonneg ps _) _)
  have mean : ∀ {n : ℕ}, 2 ≤ n → 0 ≤ (∑ i, f i n) / (Fintype.card ι : ℝ) := fun hn => div_nonneg (Finset.sum_nonneg fun i _ => (pos i hn).le) (Nat.cast_nonneg _)
  have h := holder_sum ha0 hc0 hac (fun i => pos i hs) (fun i => pos i hk)
  have h' : (∑ i, f i b) / (Fintype.card ι : ℝ) ≤ ((∑ i, f i s) / Fintype.card ι) ^ a * ((∑ i, f i k) / Fintype.card ι) ^ c :=
    (div_le_div_of_nonneg_right (Finset.sum_le_sum fun i _ => one i) (Nat.cast_nonneg _)).trans h
  calc ((∑ i, f i b) / (Fintype.card ι : ℝ)) ^ (Q * k) ≤ (((∑ i, f i s) / Fintype.card ι) ^ a * ((∑ i, f i k) / Fintype.card ι) ^ c) ^ (Q * k) := pow_le_pow_left₀ (mean (by omega)) h' _
    _ = _ := by rw [mul_pow, hra (mean hs), hrc (mean hk)]

/-! ### Products of numbers close to one -/

/-- `log (1 + δ) ≥ δ - c δ²` for `|δ| ≤ η`, in exponential form. -/
theorem exp_le_one_add {δ η c : ℝ} (h1 : |δ| ≤ η) (hη : η < 1) (hc : 1 / 2 + η / (1 - η) ≤ c) : Real.exp (δ - c * δ ^ 2) ≤ 1 + δ := by
  have hδ : |(-δ)| < 1 := by rw [abs_neg]; exact h1.trans_lt hη
  have pos : 0 < 1 + δ := by linarith [(abs_le.1 h1).1]
  have a0 := abs_nonneg δ
  have t := (abs_le.1 (Real.abs_log_sub_add_sum_range_le hδ 2)).1
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, abs_neg, sub_neg_eq_add] at t
  rw [← Real.le_log_iff_exp_le pos]
  have b : |δ| ^ (2 + 1) / (1 - |δ|) ≤ η / (1 - η) * δ ^ 2 := by
    have e : |δ| ^ (2 + 1) / (1 - |δ|) = |δ| / (1 - |δ|) * δ ^ 2 := by rw [pow_succ, sq_abs]; ring
    rw [e]
    exact mul_le_mul_of_nonneg_right (div_le_div₀ (a0.trans h1) h1 (by linarith) (by linarith)) (sq_nonneg δ)
  have c' := mul_le_mul_of_nonneg_right hc (sq_nonneg δ)
  norm_num at t
  linarith

/-- The product of numbers `1 + δ` with `∑ δ = 0`. -/
theorem prod_one_add_ge {ι : Type*} [Fintype ι] {δ : ι → ℝ} {η c D : ℝ} (hη0 : 0 ≤ η) (hη : η < 1) (hc : 1 / 2 + η / (1 - η) ≤ c) (h : ∀ i, |δ i| ≤ η) (h0 : ∑ i, δ i = 0) (h2 : ∑ i, δ i ^ 2 ≤ D) :
    1 - c * D ≤ ∏ i, (1 + δ i) := by
  have c0 : 0 ≤ c := le_trans (by have : 0 ≤ η / (1 - η) := div_nonneg hη0 (by linarith); linarith) hc
  have p := Finset.prod_le_prod₀ (s := Finset.univ) (fun i _ => (Real.exp_pos (δ i - c * δ i ^ 2)).le) (fun i _ => exp_le_one_add (h i) hη hc)
  rw [← Real.exp_sum, Finset.sum_sub_distrib, h0, ← Finset.mul_sum] at p
  have := Real.add_one_le_exp (0 - c * ∑ i, δ i ^ 2)
  have := mul_le_mul_of_nonneg_left h2 c0
  linarith

/-- Arithmetic and geometric mean. -/
theorem prod_le_pow_mean {ι : Type*} [Fintype ι] [Nonempty ι] {f : ι → ℝ} (hf : ∀ i, 0 ≤ f i) : ∏ i, f i ≤ ((∑ i, f i) / Fintype.card ι) ^ Fintype.card ι := by
  have hn : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  have g := Real.geom_mean_le_arith_mean_weighted (Finset.univ : Finset ι) (fun _ => ((Fintype.card ι : ℝ))⁻¹) f (fun _ _ => (inv_pos.2 hn).le)
    (by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_inv_cancel₀ hn.ne']) (fun i _ => hf i)
  rw [← Finset.mul_sum, inv_mul_eq_div] at g
  have g' := pow_le_pow_left₀ (Finset.prod_nonneg fun i _ => Real.rpow_nonneg (hf i) _) g (Fintype.card ι)
  rw [← Finset.prod_pow] at g'
  refine le_trans (le_of_eq (Finset.prod_congr rfl fun i _ => ?_)) g'
  exact (Real.rpow_inv_natCast_pow (hf i) Fintype.card_ne_zero).symm

/-- If all quotients `f i ^ 4 / g i ^ 3` are at least one, each of them is at most their product. -/
theorem quotient_le_prod {ι : Type*} [Fintype ι] {f g : ι → ℝ} (hg : ∀ i, 0 < g i) (hfg : ∀ i, g i ^ 3 ≤ f i ^ 4) {κ B : ℝ} (hκ : 0 ≤ κ) (hκg : κ ≤ ∏ i, g i) (hB : (∏ i, f i) ^ 4 ≤ B)
    (i : ι) : f i ^ 4 * κ ^ 3 ≤ B * g i ^ 3 := by
  classical
  have e1 := Finset.mul_prod_erase Finset.univ (fun j => f j ^ 4) (Finset.mem_univ i)
  have e2 := Finset.mul_prod_erase Finset.univ (fun j => g j ^ 3) (Finset.mem_univ i)
  have p := Finset.prod_le_prod₀ (s := Finset.univ.erase i) (fun j _ => (pow_pos (hg j) 3).le) (fun j _ => hfg j)
  rw [Finset.prod_pow Finset.univ 4 f] at e1
  rw [Finset.prod_pow Finset.univ 3 g] at e2
  have f0 : 0 ≤ f i ^ 4 := by positivity
  have g0 := (pow_pos (hg i) 3).le
  calc f i ^ 4 * κ ^ 3 ≤ f i ^ 4 * (∏ j, g j) ^ 3 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hκ hκg 3) f0
    _ = g i ^ 3 * (f i ^ 4 * ∏ j ∈ Finset.univ.erase i, g j ^ 3) := by rw [← e2]; ring
    _ ≤ g i ^ 3 * (f i ^ 4 * ∏ j ∈ Finset.univ.erase i, f j ^ 4) := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left p f0) g0
    _ = g i ^ 3 * (∏ j, f j) ^ 4 := by rw [e1]
    _ ≤ g i ^ 3 * B := mul_le_mul_of_nonneg_left hB g0
    _ = _ := mul_comm _ _

/-- A sum of powers which is at most `Y` at the time `p` and at least `D` at the time `q`. (Copied from `test3d/OneBox/Chain.lean`.) -/
theorem top_of_bounds {f : ℕ → ℝ} (hf : IsPowerSum f) {p q : ℕ} (hp : 2 ≤ p) (hpq : p < q) {Y D x : ℝ} (hD0 : 0 < D) (hY : f p ≤ Y) (hD : D ≤ f q)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (hn : Y ^ q * (1 + x ^ q) ^ p ≤ D ^ p * (1 + x ^ p) ^ q) : ∃ L, Top f x L p := by
  have hDp : 0 < D ^ p := pow_pos hD0 p
  have hfp : 0 ≤ f p := hf.nonneg hp
  have hY0 : 0 ≤ Y := hfp.trans hY
  refine hf.top (C := Y ^ q / D ^ p) hp hpq hx0 hx1 (hD0.trans_le hD) ?_ ?_
  · calc f p ^ q ≤ Y ^ q := pow_le_pow_left₀ hfp hY q
      _ = Y ^ q / D ^ p * D ^ p := by field_simp
      _ ≤ Y ^ q / D ^ p * f q ^ p := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hD0.le hD p) (by positivity)
  · rw [div_mul_eq_mul_div, div_le_iff₀ hDp]
    linarith

/-! ### Caps for the eight magnetic sectors -/

/-- `x` is a cap for the section `b × c × d`, for the times 3 and 4. -/
def Caps (w : Fluxes) (b c d : ℕ) (x : ℝ) : Prop := ∀ m, ∃ L, Top (tower w false false false b c d m) x L 3

theorem mean_tower (w : Fluxes) (b c d a : ℕ) : (∑ m, tower w false false false b c d m a) / Fintype.card (Bool × Bool × Bool) = W w a b c d := by
  have s := had_sum fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ a b c d
  simp only [tower]
  rw [s]
  simp only [Fintype.card_prod, Fintype.card_bool, W]
  norm_num

namespace Cells4

variable {w : Fluxes} (h : Cells4 w)
include h

/-- **The bound (7) of the text.** `W₃` and `u` are upper bounds at the time 3, `W₄` is a lower bound of `W` and `v` are upper bounds of the fluxes at the time 4. -/
theorem cap {b c d : ℕ} {W₃ u₁ u₂ u₃ W₄ v₁ v₂ v₃ x : ℝ} (hW3 : W w 3 b c d ≤ W₃) (h1 : U w b c 3 d ≤ u₁) (h2 : U w b d 3 c ≤ u₂) (h3 : U w c d 3 b ≤ u₃)
    (hW4 : W₄ ≤ W w 4 b c d) (k1 : U w b c 4 d ≤ v₁) (k2 : U w b d 4 c ≤ v₂) (k3 : U w c d 4 b ≤ v₃) (hD : 0 < W₄ - (4 * v₁ + 2 * v₂ + v₃)) (hx0 : 0 ≤ x) (hx1 : x < 1)
    (num : (W₃ + (4 * u₁ + 2 * u₂ + u₃)) ^ 4 * (1 + x ^ 4) ^ 3 ≤ (W₄ - (4 * v₁ + 2 * v₂ + v₃)) ^ 3 * (1 + x ^ 3) ^ 4)
    (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : Caps w b c d x := fun m => by
  have a1 := h.tower_le false false false (a := 3) hb hc hd m
  have a2 := h.le_tower false false false (a := 4) hb hc hd m
  unfold W at hW3 hW4
  exact top_of_bounds (h.power false false false b c d m) (by norm_num) (by norm_num) hD (by linarith) (by linarith) hx0 hx1 num

/-- **The bound (8) of the text.** `W₄` is a lower bound of `W` and `v` are upper bounds of the fluxes at the time 4; `B` bounds the power 32 of `W` at the time 3. -/
theorem sum_cap {b c d : ℕ} {B W₄ v₁ v₂ v₃ η c₀ κ x : ℝ} (hB : W w 3 b c d ^ 32 ≤ B) (hW4 : W₄ ≤ W w 4 b c d) (hW₄ : 0 < W₄) (k1 : U w b c 4 d ≤ v₁) (k2 : U w b d 4 c ≤ v₂) (k3 : U w c d 4 b ≤ v₃)
    (hη : 4 * v₁ + 2 * v₂ + v₃ ≤ η * W₄) (hη1 : η < 1) (hc₀ : 1 / 2 + η / (1 - η) ≤ c₀) (hκ0 : 0 < κ) (hκ : κ ≤ 1 - c₀ * (8 * (4 * v₁ ^ 2 + 2 * v₂ ^ 2 + v₃ ^ 2) / W₄ ^ 2))
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : B * (1 + x ^ 4) ^ 3 ≤ (W₄ ^ 8 * κ) ^ 3 * (1 + x ^ 3) ^ 4)
    (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : Caps w b c d x := fun m => by
  obtain ⟨Y, hY⟩ : ∃ Y, Y = W w 4 b c d := ⟨_, rfl⟩
  have hY' : w false false false false false false 4 b c d = Y := hY.symm
  rw [← hY] at hW4
  have Y0 : 0 < Y := hW₄.trans_le hW4
  have v10 : 0 ≤ v₁ := (h.U_nonneg hb).trans k1
  have v20 : 0 ≤ v₂ := (h.U_nonneg hb).trans k2
  have v30 : 0 ≤ v₃ := (h.U_nonneg hc).trans k3
  have η0 : 0 ≤ η := by
    by_contra hcon
    push Not at hcon
    have : η * W₄ < 0 := mul_neg_of_neg_of_pos hcon hW₄
    linarith
  have c0 : 0 ≤ c₀ := le_trans (by have : 0 ≤ η / (1 - η) := div_nonneg η0 (by linarith); linarith) hc₀
  have S : Small (fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 4 b c d) v₁ v₂ v₃ :=
    ⟨fun _ _ => ((h.small false false false (a := 4) hb hc hd).b1 _ _).trans k1, fun _ => ((h.small false false false (a := 4) hb hc hd).b2 _).trans k2,
      (h.small false false false (a := 4) hb hc hd).b3.trans k3⟩
  -- the eight traces at the time 4 are `Y (1 + δ)`
  have dev : ∀ m, |tower w false false false b c d m 4 / Y - 1| ≤ η := fun m => by
    have := S.dev m
    rw [hY'] at this
    have e : tower w false false false b c d m 4 / Y - 1 = (tower w false false false b c d m 4 - Y) / Y := by field_simp
    rw [e, abs_div, abs_of_pos Y0, div_le_iff₀ Y0]
    exact (this.trans hη).trans (mul_le_mul_of_nonneg_left hW4 η0)
  have s1 := had_sum fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 4 b c d
  have s2 := had_sq fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 4 b c d
  have s3 := S.sq
  rw [hY'] at s1 s3
  have card : ((Finset.univ : Finset (Bool × Bool × Bool)).card : ℝ) = 8 := by simp only [Finset.card_univ, Fintype.card_prod, Fintype.card_bool]; norm_num
  have P : κ ≤ ∏ m, tower w false false false b c d m 4 / Y := by
    refine hκ.trans ((prod_one_add_ge (δ := fun m => tower w false false false b c d m 4 / Y - 1) (D := 8 * (4 * v₁ ^ 2 + 2 * v₂ ^ 2 + v₃ ^ 2) / W₄ ^ 2) η0 hη1 hc₀ dev ?_ ?_).trans (le_of_eq ?_))
    · simp only [tower, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, card, ← Finset.sum_div]
      rw [s1]
      field_simp
      norm_num
    · have e : ∀ m, (tower w false false false b c d m 4 / Y - 1) ^ 2 = (tower w false false false b c d m 4 ^ 2 - 2 * Y * tower w false false false b c d m 4 + Y ^ 2) / Y ^ 2 := fun m => by field_simp; ring
      simp only [e, ← Finset.sum_div, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, Finset.sum_const, nsmul_eq_mul, card]
      simp only [tower]
      rw [s1, s2]
      refine div_le_div₀ (by positivity) (by linarith) (by positivity) (pow_le_pow_left₀ hW₄.le hW4 2)
    · exact Finset.prod_congr rfl fun m _ => by ring
  have pos : ∀ m, 0 < tower w false false false b c d m 4 := fun m => by
    have := (abs_le.1 (dev m)).1
    have h1 : 0 < tower w false false false b c d m 4 / Y := by linarith
    exact (div_pos_iff_of_pos_right Y0).1 h1
  have P' : W₄ ^ 8 * κ ≤ ∏ m, tower w false false false b c d m 4 := by
    rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, show Fintype.card (Bool × Bool × Bool) = 8 from rfl, le_div_iff₀ (pow_pos Y0 8)] at P
    calc W₄ ^ 8 * κ ≤ Y ^ 8 * κ := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hW₄.le hW4 8) hκ0.le
      _ = κ * Y ^ 8 := mul_comm _ _
      _ ≤ _ := P
  have n3 : ∀ m, 0 ≤ tower w false false false b c d m 3 := fun m => h.tower_nonneg _ _ _ _ _ _ m (by norm_num)
  have B' : (∏ m, tower w false false false b c d m 3) ^ 4 ≤ B := by
    have g := prod_le_pow_mean n3
    rw [mean_tower] at g
    calc (∏ m, tower w false false false b c d m 3) ^ 4 ≤ (W w 3 b c d ^ Fintype.card (Bool × Bool × Bool)) ^ 4 := pow_le_pow_left₀ (Finset.prod_nonneg fun m _ => n3 m) g 4
      _ = W w 3 b c d ^ 32 := by rw [← pow_mul]; rfl
      _ ≤ B := hB
  have κ1 : 0 < W₄ ^ 8 * κ := by positivity
  have quot := quotient_le_prod pos (fun m => (h.power false false false b c d m).pow_le (p := 3) (q := 4) (by norm_num) (by norm_num)) κ1.le P' B' m
  have κ3 : 0 < (W₄ ^ 8 * κ) ^ 3 := by positivity
  refine (h.power false false false b c d m).top (p := 3) (q := 4) (C := B / (W₄ ^ 8 * κ) ^ 3) (by norm_num) (by norm_num) hx0 hx1 (pos m) ?_ ?_
  · rw [div_mul_eq_mul_div, le_div_iff₀ κ3]
    exact quot
  · rw [div_mul_eq_mul_div, div_le_iff₀ κ3, mul_comm _ ((W₄ ^ 8 * κ) ^ 3)]
    exact num

/-- **The inequality (6) of the text**: a lower bound of `W` at the time `k` from a cap, an upper bound at the time 3 and a lower bound at the time 4. -/
theorem W_longer {b c d : ℕ} {x W₃ W₄ R : ℝ} (H : Caps w b c d x) (hx : 0 ≤ x) (hW3 : W w 3 b c d ≤ W₃) (hW4 : W₄ ≤ W w 4 b c d) (hW₄ : 0 < W₄) (P Q : ℕ) {k : ℕ}
    (hn : (1 + x ^ 4) ^ Q ≤ (1 + x ^ 3) ^ P) (num : W₃ ^ (P * k) * R ^ (4 * Q - 3 * P) ≤ W₄ ^ (Q * k)) (hP : 1 ≤ P := by norm_num) (hPQ : P ≤ Q := by norm_num) (hk : 2 ≤ k := by norm_num)
    (hw : P * k + (4 * Q - 3 * P) ≤ Q * k := by norm_num) : R ≤ W w k b c d := by
  choose L T using H
  have E := mean_extrapolate T hx (by norm_num) (by norm_num) hP hPQ hn hk hw
  simp only [mean_tower] at E
  by_contra hcon
  push Not at hcon
  have w3 : 0 ≤ W w 3 b c d := h.W_nonneg (by norm_num)
  have w4 : 0 < W w 4 b c d := hW₄.trans_le hW4
  have wk : 0 ≤ W w k b c d := h.W_nonneg hk
  have N0 : 4 * Q - 3 * P ≠ 0 := by omega
  have a1 : W₄ ^ (Q * k) ≤ W w 4 b c d ^ (Q * k) := pow_le_pow_left₀ hW₄.le hW4 _
  have a2 : W w 3 b c d ^ (P * k) ≤ W₃ ^ (P * k) := pow_le_pow_left₀ w3 hW3 _
  have a3 : W w k b c d ^ (4 * Q - 3 * P) < R ^ (4 * Q - 3 * P) := pow_lt_pow_left₀ hcon wk N0
  have p3 : 0 < W₃ ^ (P * k) := by
    refine pow_pos (lt_of_lt_of_le ?_ hW3) _
    -- `W` at the time 3 is positive, since it is positive at the time 4
    by_contra h3
    have h3' : W w 3 b c d = 0 := le_antisymm (not_lt.1 h3) w3
    rw [h3', zero_pow (by have : 0 < P * k := Nat.mul_pos (by omega) (by omega); omega), zero_mul] at E
    exact absurd (pow_pos w4 (Q * k)) (not_lt.2 E)
  have := mul_le_mul_of_nonneg_right a2 (pow_nonneg wk (4 * Q - 3 * P))
  have := mul_lt_mul_of_pos_left a3 p3
  linarith

end Cells4

end OneBox4
