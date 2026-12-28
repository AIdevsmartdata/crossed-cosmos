/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Chain

/-!
# From one square to the squares of side `2 ^ i` times larger

Step 6 of the proof. It uses only the partition function `Z = V false false false` without twist. If its largest base dominates on the square of side `4 m`, then it dominates on
every square of side `M`, `4 m ≤ M ≤ 8 m`, and more strongly at the side `8 m`. The next file, `Rectangles.lean`, reaches all larger sections.
-/

noncomputable section

namespace OneBox

open Real

variable {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ}

/-- The partition function with the twists `y = z = false` is a sum of powers. -/
theorem Cells.untwisted (h : Cells V) (x : Bool) {b c : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) : IsPowerSum fun a => V x false false a b c :=
  ((((h.power x false false hb hc).add (h.power x true false hb hc)).add (h.power x false true hb hc)).add (h.power x true true hb hc)).congr fun a _ => sum_sectors V x a b c

/-- **One side is lengthened from `4 m` to `M`**, `4 m ≤ M ≤ 8 m`; the other side is `c`. The number `L` is the largest base on the old section, `r` bounds the ratio of the other bases to it
(to the power `m`), and `x` is the new bound for this ratio. -/
theorem half_step (h : Cells V) {m c M : ℕ} (hm : 0 < m) (hc : 2 ≤ c) (h1 : 4 * m ≤ M) (h2 : M ≤ 8 * m) {r x L : ℝ} (hr : 0 ≤ r) (hL : 0 < L)
    (low : ∀ k, 2 ≤ k → L ^ k ≤ V false false false k (4 * m) c) (start : V false false false (3 * m) (4 * m) c ≤ (1 + r ^ 3) * L ^ (3 * m))
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4)
    {J : Type} {z : J → ℝ} (h0 : ∀ j, 0 ≤ z j) (hs : Summable fun j => z j ^ 2) (hz : ∀ k, 2 ≤ k → V false false false k M c = ∑' j, z j ^ k) :
    ∃ i, 0 < z i ∧ (∀ j, j ≠ i → z j ^ m ≤ x * z i ^ m) ∧ ∀ k, 3 ≤ k → V false false false (m * k) M c ≤ (1 + x ^ k) * (z i ^ m) ^ k := by
  have hM : 2 ≤ M := by omega
  have g3 : V false false false (3 * m) M c = V false false false M (3 * m) c := h.symm01 _ _ _ (by omega) hM hc
  have g4 : V false false false (4 * m) M c = V false false false M (4 * m) c := h.symm01 _ _ _ (by omega) hM hc
  have f3 : V false false false (4 * m) (3 * m) c = V false false false (3 * m) (4 * m) c := h.symm01 _ _ _ (by omega) (by omega) hc
  have p := (h.untwisted false (b := 3 * m) (c := c) (by omega) hc).pow_le (p := 4 * m) (q := M) (by omega) h1
  have q0 : 0 ≤ V false false false (3 * m) (4 * m) c := (h.untwisted false (b := 4 * m) (c := c) (by omega) hc).nonneg (by omega : 2 ≤ 3 * m)
  have LM : L ^ M ≤ V false false false (4 * m) M c := g4 ▸ low M (by omega)
  have hrr : 1 ≤ 1 + r ^ 3 := by linarith [pow_nonneg hr 3]
  have key : V false false false (3 * m) M c ^ 4 ≤ (1 + r ^ 3) ^ 8 * V false false false (4 * m) M c ^ 3 := by
    refine le_of_pow_le_pow_left₀ hm.ne' (by have := (pow_pos hL M).trans_le LM; positivity) ?_
    calc (V false false false (3 * m) M c ^ 4) ^ m = V false false false M (3 * m) c ^ (4 * m) := by rw [g3, ← pow_mul]
      _ ≤ V false false false (3 * m) (4 * m) c ^ M := f3 ▸ p
      _ ≤ ((1 + r ^ 3) * L ^ (3 * m)) ^ M := pow_le_pow_left₀ q0 start M
      _ = (1 + r ^ 3) ^ M * (L ^ M) ^ (3 * m) := by rw [mul_pow, ← pow_mul, ← pow_mul, mul_comm M (3 * m)]
      _ ≤ (1 + r ^ 3) ^ (8 * m) * V false false false (4 * m) M c ^ (3 * m) :=
        mul_le_mul (pow_le_pow_right₀ hrr h2) (pow_le_pow_left₀ (pow_pos hL M).le LM _) (by positivity) (by positivity)
      _ = ((1 + r ^ 3) ^ 8 * V false false false (4 * m) M c ^ 3) ^ m := by rw [mul_pow, ← pow_mul, ← pow_mul]
  have zk : ∀ k, 2 ≤ k → ∑' j, (z j ^ m) ^ k = V false false false (m * k) M c := fun k hk => by
    rw [hz (m * k) (hk.trans (Nat.le_mul_of_pos_left k hm))]
    simp only [← pow_mul]
  have z0 : ∀ j, 0 ≤ z j ^ m := fun j => pow_nonneg (h0 j) m
  have zs : Summable fun j => (z j ^ m) ^ 3 := by
    simp only [← pow_mul]
    exact summable_powers h0 one_le_two hs (by omega)
  obtain ⟨i, hi, a1, a2, a3⟩ := family_top (p := 3) (q := 4) (C := (1 + r ^ 3) ^ 8) (x := x) z0 (by norm_num) zs (by norm_num) hx0 hx1
    (by rw [zk 4 (by norm_num), mul_comm m 4]; exact (pow_pos hL M).trans_le LM)
    (by rw [zk 3 (by norm_num), zk 4 (by norm_num), mul_comm m 3, mul_comm m 4]; exact key) num
  have hzi : 0 < z i := lt_of_pow_lt_pow_left₀ m (h0 i) (by rw [zero_pow hm.ne']; exact hi)
  refine ⟨i, hzi, a1, fun k hk => ?_⟩
  have b1 := a3 k hk
  have b2 : (x * z i ^ m) ^ (k - 3) * (∑' j, (z j ^ m) ^ 3 - (z i ^ m) ^ 3) ≤ (x * z i ^ m) ^ (k - 3) * (x ^ 3 * (z i ^ m) ^ 3) :=
    mul_le_mul_of_nonneg_left (by linarith) (pow_nonneg (mul_nonneg hx0 hi.le) _)
  have b3 : (x * z i ^ m) ^ (k - 3) * (x ^ 3 * (z i ^ m) ^ 3) = x ^ k * (z i ^ m) ^ k := by
    rw [← mul_pow x, ← pow_add, ← mul_pow]; congr 1; omega
  rw [zk k (by omega)] at b1
  linarith

/-- The largest base of the partition function without twist on the square of side `4 m`; `r` bounds the ratio of the other bases to it, to the power `m`. -/
def SquareState (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (m : ℕ) (r : ℝ) : Prop :=
  ∃ L : ℝ, 0 < L ∧ (∀ k, 2 ≤ k → L ^ k ≤ V false false false k (4 * m) (4 * m)) ∧ V false false false (3 * m) (4 * m) (4 * m) ≤ (1 + r ^ 3) * L ^ (3 * m)

/-- **From the square of side `4 m` to all squares of side `M`**, `4 m ≤ M ≤ 8 m`. -/
theorem square_step (h : Cells V) {m M : ℕ} (hm : 0 < m) (h1 : 4 * m ≤ M) (h2 : M ≤ 8 * m) {r x y : ℝ} (hr : 0 ≤ r) (st : SquareState V m r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4)
    (hy0 : 0 ≤ y) (hy1 : y < 1) (num' : (1 + x ^ 3) ^ 8 * (1 + y ^ 4) ^ 3 ≤ (1 + y ^ 3) ^ 4)
    {J : Type} {z : J → ℝ} (h0 : ∀ j, 0 ≤ z j) (hs : Summable fun j => z j ^ 2) (hz : ∀ k, 2 ≤ k → V false false false k M M = ∑' j, z j ^ k) :
    ∃ i, 0 < z i ∧ (∀ j, j ≠ i → z j ^ m ≤ y * z i ^ m) ∧ ∀ k, 3 ≤ k → V false false false (m * k) M M ≤ (1 + y ^ k) * (z i ^ m) ^ k := by
  have hM : 2 ≤ M := by omega
  have h4 : 2 ≤ 4 * m := by omega
  obtain ⟨L, hL, low, start⟩ := st
  obtain ⟨J', z', a0, as, az⟩ := h.untwisted false (b := M) (c := 4 * m) hM h4
  obtain ⟨i, hi, -, b⟩ := half_step h hm h4 h1 h2 hr hL low start hx0 hx1 num a0 as az
  have sw : ∀ k, 2 ≤ k → V false false false k (4 * m) M = V false false false k M (4 * m) := fun k hk => h.symm12 _ _ _ hk h4 hM
  refine half_step h hm hM h1 h2 hx0 hi (fun k hk => ?_) ?_ hy0 hy1 num' h0 hs hz
  · rw [sw k hk]
    exact ((summable_powers a0 one_le_two as hk).le_tsum i fun j _ => pow_nonneg (a0 j) _).trans_eq (az k hk).symm
  · have := b 3 le_rfl
    rw [← pow_mul, mul_comm m 3] at this
    rw [sw _ (by omega)]
    exact this

/-- The step to the double side. -/
theorem SquareState.double (h : Cells V) {m : ℕ} (hm : 0 < m) {r x y : ℝ} (hr : 0 ≤ r) (st : SquareState V m r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4)
    (hy0 : 0 ≤ y) (hy1 : y < 1) (num' : (1 + x ^ 3) ^ 8 * (1 + y ^ 4) ^ 3 ≤ (1 + y ^ 3) ^ 4) : SquareState V (2 * m) (y ^ 2) := by
  obtain ⟨J, z, a0, as, az⟩ := h.untwisted false (b := 4 * (2 * m)) (c := 4 * (2 * m)) (by omega) (by omega)
  obtain ⟨i, hi, -, b⟩ := square_step h hm (by omega : 4 * m ≤ 4 * (2 * m)) (by omega) hr st hx0 hx1 num hy0 hy1 num' a0 as az
  refine ⟨z i, hi, fun k hk => ?_, ?_⟩
  · exact ((summable_powers a0 one_le_two as hk).le_tsum i fun j _ => pow_nonneg (a0 j) _).trans_eq (az k hk).symm
  · have := b 6 (by norm_num)
    rw [← pow_mul, show m * 6 = 3 * (2 * m) by ring, show y ^ 6 = (y ^ 2) ^ 3 by ring] at this
    exact this

/-! ## The numbers of the iteration -/

/-- A sufficient condition for the comparison with the two-level model, by `1 + A ≤ exp A` and `2 Y / (Y + 2) ≤ log (1 + Y)`. -/
theorem two_level_num {A X Y : ℝ} (hA : 0 ≤ A) (hX : 0 ≤ X) (hY : 0 ≤ Y) (h : 8 * A + 3 * X ≤ 4 * (2 * Y / (Y + 2))) : (1 + A) ^ 8 * (1 + X) ^ 3 ≤ (1 + Y) ^ 4 := by
  have a : (1 + A) ^ 8 ≤ exp (8 * A) := by
    have := pow_le_pow_left₀ (by positivity) (by linarith [add_one_le_exp A] : 1 + A ≤ exp A) 8
    rwa [← exp_nat_mul, Nat.cast_ofNat] at this
  have b : (1 + X) ^ 3 ≤ exp (3 * X) := by
    have := pow_le_pow_left₀ (by positivity) (by linarith [add_one_le_exp X] : 1 + X ≤ exp X) 3
    rwa [← exp_nat_mul, Nat.cast_ofNat] at this
  have c : exp (4 * (2 * Y / (Y + 2))) ≤ (1 + Y) ^ 4 := by
    have h1 : exp (2 * Y / (Y + 2)) ≤ 1 + Y := (le_log_iff_exp_le (by positivity)).1 (le_log_one_add_of_nonneg hY)
    have := pow_le_pow_left₀ (exp_pos _).le h1 4
    rwa [← exp_nat_mul, Nat.cast_ofNat] at this
  calc (1 + A) ^ 8 * (1 + X) ^ 3 ≤ exp (8 * A) * exp (3 * X) := mul_le_mul a b (by positivity) (exp_pos _).le
    _ = exp (8 * A + 3 * X) := (exp_add _ _).symm
    _ ≤ exp (4 * (2 * Y / (Y + 2))) := exp_le_exp.2 h
    _ ≤ _ := c

/-- For `r ≤ 1/5` one may take `x = 1.37 r` and `y = 2 r`. -/
theorem uniform_numbers {r : ℝ} (hr : 0 ≤ r) (hr5 : r ≤ 1 / 5) :
    (1 + r ^ 3) ^ 8 * (1 + (1.37 * r) ^ 4) ^ 3 ≤ (1 + (1.37 * r) ^ 3) ^ 4 ∧ (1 + (1.37 * r) ^ 3) ^ 8 * (1 + (2 * r) ^ 4) ^ 3 ≤ (1 + (2 * r) ^ 3) ^ 4 := by
  have t0 : 0 ≤ r ^ 3 := by positivity
  have t1 : r ^ 3 ≤ (1 / 5) ^ 3 := pow_le_pow_left₀ hr hr5 3
  constructor
  · refine two_level_num (by positivity) (by positivity) (by positivity) ?_
    rw [mul_div_assoc', le_div_iff₀ (by positivity)]
    have e : (8 + 3 * 1.37 ^ 4 * r) * (1.37 ^ 3 * r ^ 3 + 2) ≤ 8 * 1.37 ^ 3 := by
      calc (8 + 3 * 1.37 ^ 4 * r) * (1.37 ^ 3 * r ^ 3 + 2) ≤ (8 + 3 * 1.37 ^ 4 * (1 / 5)) * (1.37 ^ 3 * (1 / 5) ^ 3 + 2) :=
            mul_le_mul (by nlinarith) (by nlinarith) (by positivity) (by positivity)
        _ ≤ 8 * 1.37 ^ 3 := by norm_num
    have := mul_le_mul_of_nonneg_left e t0
    nlinarith
  · refine two_level_num (by positivity) (by positivity) (by positivity) ?_
    rw [mul_div_assoc', le_div_iff₀ (by positivity)]
    have e : (8 * 1.37 ^ 3 + 48 * r) * (8 * r ^ 3 + 2) ≤ 64 := by
      calc (8 * 1.37 ^ 3 + 48 * r) * (8 * r ^ 3 + 2) ≤ (8 * 1.37 ^ 3 + 48 * (1 / 5)) * (8 * (1 / 5) ^ 3 + 2) :=
            mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
        _ ≤ 64 := by norm_num
    have := mul_le_mul_of_nonneg_left e t0
    nlinarith

/-- `exp (-3/10)` and `exp (-3/20)` against decimal numbers. -/
theorem exp_bounds : (0.729 : ℝ) ≤ exp (-(3 / 10)) ∧ exp (-(3 / 10)) ≤ 0.8 ∧ (0.85 : ℝ) ≤ exp (-(3 / 20)) := by
  refine ⟨?_, ?_, ?_⟩
  · have e : exp (-(3 / 10)) = exp (-(1 / 10)) ^ 3 := by rw [← exp_nat_mul]; norm_num
    rw [e]
    calc (0.729 : ℝ) = 0.9 ^ 3 := by norm_num
      _ ≤ _ := pow_le_pow_left₀ (by norm_num) (by linarith [add_one_le_exp (-(1 / 10) : ℝ)]) 3
  · have a := add_one_le_exp (3 / 10 : ℝ)
    have b : exp (3 / 10) * exp (-(3 / 10)) = 1 := by rw [← exp_add]; norm_num
    nlinarith [exp_pos (-(3 / 10) : ℝ)]
  · linarith [add_one_le_exp (-(3 / 20) : ℝ)]

/-- After the first doubling the ratio is squared at each doubling. -/
theorem iterate (h : Cells V) {m : ℕ} (hm : 0 < m) (st : SquareState V m 0.214) :
    ∀ i : ℕ, ∃ r : ℝ, 0 ≤ r ∧ 4 * r ≤ exp (-(3 / 10)) ^ (2 ^ i) ∧ SquareState V (2 * 2 ^ i * m) r := by
  intro i
  induction i with
  | zero =>
    refine ⟨0.4261 ^ 2, by positivity, ?_, ?_⟩
    · have := exp_bounds.1
      norm_num at this ⊢
      linarith
    · have := st.double h hm (x := 0.294) (y := 0.4261) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      simpa using this
  | succ i ih =>
    obtain ⟨r, r0, r1, s⟩ := ih
    have e0 : exp (-(3 / 10)) ^ (2 ^ i) ≤ 0.8 := (pow_le_of_le_one (exp_pos _).le (exp_bounds.2.1.trans (by norm_num)) (by positivity)).trans exp_bounds.2.1
    have r5 : r ≤ 1 / 5 := by linarith
    obtain ⟨n1, n2⟩ := uniform_numbers r0 r5
    refine ⟨(2 * r) ^ 2, by positivity, ?_, ?_⟩
    · calc 4 * (2 * r) ^ 2 = (4 * r) ^ 2 := by ring
        _ ≤ (exp (-(3 / 10)) ^ (2 ^ i)) ^ 2 := pow_le_pow_left₀ (by positivity) r1 2
        _ = _ := by rw [← pow_mul, pow_succ]
    · have := s.double h (by positivity) r0 (x := 1.37 * r) (y := 2 * r) (by positivity) (by linarith) n1 (by positivity) (by linarith) n2
      rw [show 2 * 2 ^ (i + 1) * m = 2 * (2 * 2 ^ i * m) by ring]
      exact this

end OneBox
