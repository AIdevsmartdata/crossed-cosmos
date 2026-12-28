/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Squares

/-!
# All larger sections

Let `a ≥ b ≥ 4 m`. The doublings of `Squares.lean` reach a square of side `4 · 2 ^ s m`, with `4 · 2 ^ s m ≤ b ≤ 8 · 2 ^ s m`. The step `half_step` lengthens one side and leaves the other one unchanged:
one side becomes `b`, then the other one is doubled until it is close to `a`, and becomes `a`. The gap depends neither on `a` nor on `b`. The text treats the case `a = b`.
-/

noncomputable section

namespace OneBox

open Real

variable {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ}

/-- The largest base of the partition function without twist on the section `4 m × c`; `r` bounds the ratio of the other bases to it, to the power `m`. -/
def SectionState (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (m c : ℕ) (r : ℝ) : Prop :=
  ∃ L : ℝ, 0 < L ∧ (∀ k, 2 ≤ k → L ^ k ≤ V false false false k (4 * m) c) ∧ V false false false (3 * m) (4 * m) c ≤ (1 + r ^ 3) * L ^ (3 * m)

/-- From the square of side `4 m` to the section `4 m × M`, `4 m ≤ M ≤ 8 m`. -/
theorem SquareState.side (h : Cells V) {m M : ℕ} (hm : 0 < m) (h1 : 4 * m ≤ M) (h2 : M ≤ 8 * m) {r x : ℝ} (hr : 0 ≤ r) (st : SquareState V m r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4) : SectionState V m M x := by
  have hM : 2 ≤ M := by omega
  have h4 : 2 ≤ 4 * m := by omega
  obtain ⟨L, hL, low, start⟩ := st
  obtain ⟨J, z, a0, as, az⟩ := h.untwisted false (b := M) (c := 4 * m) hM h4
  obtain ⟨i, hi, -, b⟩ := half_step h hm h4 h1 h2 hr hL low start hx0 hx1 num a0 as az
  have sw : ∀ k, 2 ≤ k → V false false false k (4 * m) M = V false false false k M (4 * m) := fun k hk => h.symm12 _ _ _ hk h4 hM
  refine ⟨z i, hi, fun k hk => ?_, ?_⟩
  · rw [sw k hk]
    exact ((summable_powers a0 one_le_two as hk).le_tsum i fun j _ => pow_nonneg (a0 j) _).trans_eq (az k hk).symm
  · have := b 3 le_rfl
    rw [← pow_mul, mul_comm m 3] at this
    rw [sw _ (by omega)]
    exact this

/-- One side is doubled. -/
theorem SectionState.double (h : Cells V) {m c : ℕ} (hm : 0 < m) (hc : 2 ≤ c) {r x : ℝ} (hr : 0 ≤ r) (st : SectionState V m c r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4) : SectionState V (2 * m) c (x ^ 2) := by
  obtain ⟨L, hL, low, start⟩ := st
  obtain ⟨J, z, a0, as, az⟩ := h.untwisted false (b := 4 * (2 * m)) (c := c) (by omega) hc
  obtain ⟨i, hi, -, b⟩ := half_step h hm hc (by omega : 4 * m ≤ 4 * (2 * m)) (by omega) hr hL low start hx0 hx1 num a0 as az
  refine ⟨z i, hi, fun k hk => ((summable_powers a0 one_le_two as hk).le_tsum i fun j _ => pow_nonneg (a0 j) _).trans_eq (az k hk).symm, ?_⟩
  have := b 6 (by norm_num)
  rw [← pow_mul, show m * 6 = 3 * (2 * m) by ring, show x ^ 6 = (x ^ 2) ^ 3 by ring] at this
  exact this

/-- For `r ≤ 1/5` one may take `x = 2 r`. -/
theorem uniform_side {r : ℝ} (hr : 0 ≤ r) (hr5 : r ≤ 1 / 5) : (1 + r ^ 3) ^ 8 * (1 + (2 * r) ^ 4) ^ 3 ≤ (1 + (2 * r) ^ 3) ^ 4 := by
  have t0 : 0 ≤ r ^ 3 := by positivity
  have t1 : r ^ 3 ≤ (1 / 5) ^ 3 := pow_le_pow_left₀ hr hr5 3
  refine two_level_num (by positivity) (by positivity) (by positivity) ?_
  rw [mul_div_assoc', le_div_iff₀ (by positivity)]
  have e : (8 + 48 * r) * (8 * r ^ 3 + 2) ≤ 64 := by
    calc (8 + 48 * r) * (8 * r ^ 3 + 2) ≤ (8 + 48 * (1 / 5)) * (8 * (1 / 5) ^ 3 + 2) := mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
      _ ≤ 64 := by norm_num
  have := mul_le_mul_of_nonneg_left e t0
  nlinarith

/-- The number `exp (-3/20)`: the ratio of the bases at the time `m`. -/
theorem q_facts {s : ℕ} (hs : 1 ≤ s) : exp (-(3 / 20)) ^ (2 ^ s) ≤ 0.8 := by
  obtain ⟨i, rfl⟩ := Nat.exists_eq_add_of_le' hs
  have e : exp (-(3 / 20)) ^ (2 ^ (i + 1)) = exp (-(3 / 10)) ^ (2 ^ i) := by
    rw [pow_succ, mul_comm, pow_mul, ← exp_nat_mul]
    norm_num
  rw [e]
  exact (pow_le_of_le_one (exp_pos _).le (exp_bounds.2.1.trans (by norm_num)) (by positivity)).trans exp_bounds.2.1

/-- A state at the scale `2 ^ s m` which is good enough for all the later steps. -/
def GoodState (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (m c s : ℕ) : Prop := ∃ r : ℝ, 0 ≤ r ∧ 4 * r ≤ exp (-(3 / 20)) ^ (2 ^ s) ∧ SectionState V (2 ^ s * m) c r

theorem GoodState.succ (h : Cells V) {m c s : ℕ} (hm : 0 < m) (hc : 2 ≤ c) (hs : 1 ≤ s) (g : GoodState V m c s) : GoodState V m c (s + 1) := by
  obtain ⟨r, r0, r1, st⟩ := g
  have r5 : r ≤ 1 / 5 := by linarith [q_facts hs]
  refine ⟨(2 * r) ^ 2, by positivity, ?_, ?_⟩
  · calc 4 * (2 * r) ^ 2 = (4 * r) ^ 2 := by ring
      _ ≤ (exp (-(3 / 20)) ^ (2 ^ s)) ^ 2 := pow_le_pow_left₀ (by positivity) r1 2
      _ = _ := by rw [← pow_mul, pow_succ]
  · have := st.double h (by positivity) hc r0 (x := 2 * r) (by positivity) (by linarith) (uniform_side r0 r5)
    rw [show 2 ^ (s + 1) * m = 2 * (2 ^ s * m) by ring]
    exact this

theorem GoodState.later (h : Cells V) {m c s : ℕ} (hm : 0 < m) (hc : 2 ≤ c) (hs : 1 ≤ s) (g : GoodState V m c s) {t : ℕ} (ht : s ≤ t) : GoodState V m c t := by
  induction t, ht using Nat.le_induction with
  | base => exact g
  | succ t hst ih => exact ih.succ h hm hc (hs.trans hst)

/-- What is proved for the numbers `z` whose power sums are the partition function on a section. -/
def Dominated {J : Type} (z : J → ℝ) (m : ℕ) : Prop := ∃ i, 0 < z i ∧ ∀ j, j ≠ i → z j ≤ z i * exp (-(3 / (20 * m)))

theorem dominated_of_power {J : Type} {z : J → ℝ} {m : ℕ} (hm : 0 < m) (n : ℕ) {y : ℝ} (hy : y ≤ exp (-(3 / 20)) ^ (2 ^ n))
    (hz : ∃ i, 0 < z i ∧ ∀ j, j ≠ i → z j ^ (2 ^ n * m) ≤ y * z i ^ (2 ^ n * m)) : Dominated z m := by
  obtain ⟨i, hi, hj⟩ := hz
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  refine ⟨i, hi, fun j hji => ?_⟩
  refine le_of_pow_le_pow_left₀ (n := 2 ^ n * m) (by positivity) (by positivity) ((hj j hji).trans ?_)
  have e : exp (-(3 / (20 * (m : ℝ)))) ^ (2 ^ n * m) = exp (-(3 / 20)) ^ (2 ^ n) := by
    rw [mul_comm (2 ^ n) m, pow_mul, ← exp_nat_mul]
    congr 2
    field_simp
  rw [mul_pow, e, mul_comm]
  exact mul_le_mul_of_nonneg_left hy (pow_nonneg hi.le _)

/-- From a good state on `(4 · 2 ^ s m) × c` to the section `M × c`, `4 · 2 ^ s m ≤ M ≤ 8 · 2 ^ s m`. -/
theorem GoodState.finish (h : Cells V) {m c s : ℕ} (hm : 0 < m) (hc : 2 ≤ c) (hs : 1 ≤ s) (g : GoodState V m c s) {M : ℕ} (h1 : 4 * (2 ^ s * m) ≤ M) (h2 : M ≤ 8 * (2 ^ s * m))
    {J : Type} {z : J → ℝ} (h0 : ∀ j, 0 ≤ z j) (hs' : Summable fun j => z j ^ 2) (hz : ∀ k, 2 ≤ k → V false false false k M c = ∑' j, z j ^ k) : Dominated z m := by
  obtain ⟨r, r0, r1, L, hL, low, start⟩ := g
  have r5 : r ≤ 1 / 5 := by linarith [q_facts hs]
  obtain ⟨i, hi, a, -⟩ := half_step h (by positivity) hc h1 h2 r0 hL low start (x := 2 * r) (by positivity) (by linarith) (uniform_side r0 r5) h0 hs' hz
  exact dominated_of_power hm s (y := 2 * r) (by linarith) ⟨i, hi, a⟩

/-- From the square of side `4 · 2 ^ s m` with one side lengthened to `c`: all sections `M × c` with `M ≤ 8 · 2 ^ s m`, and a good state at the next scale. -/
theorem first_sides (h : Cells V) {m : ℕ} (hm : 0 < m) (st : SquareState V m 0.214) (s : ℕ) {c : ℕ} (h1 : 4 * (2 ^ s * m) ≤ c) (h2 : c ≤ 8 * (2 ^ s * m)) :
    GoodState V m c (s + 1) ∧ ∀ {M : ℕ}, 4 * (2 ^ s * m) ≤ M → M ≤ 8 * (2 ^ s * m) → ∀ {J : Type} {z : J → ℝ}, (∀ j, 0 ≤ z j) → (Summable fun j => z j ^ 2) →
      (∀ k, 2 ≤ k → V false false false k M c = ∑' j, z j ^ k) → Dominated z m := by
  have hp0 : 0 < 2 ^ s * m := by positivity
  have hc : 2 ≤ c := by omega
  cases s with
  | zero =>
    rw [pow_zero, one_mul] at *
    have ss := st.side h hm h1 h2 (by norm_num) (x := 0.294) (by norm_num) (by norm_num) (by norm_num)
    refine ⟨⟨0.4261 ^ 2, by positivity, ?_, ?_⟩, fun {M} m1 m2 {J z} h0 hs' hz => ?_⟩
    · have e : exp (-(3 / 20)) ^ (2 ^ (0 + 1)) = exp (-(3 / 10)) := by rw [← exp_nat_mul]; norm_num
      rw [e]
      have := exp_bounds.1
      norm_num at this ⊢
      linarith
    · have := ss.double h hm hc (by norm_num) (x := 0.4261) (by norm_num) (by norm_num) (by norm_num)
      simpa using this
    · obtain ⟨L, hL, low, start⟩ := ss
      obtain ⟨i, hi, a, -⟩ := half_step h hm hc m1 m2 (by norm_num) hL low start (x := 0.4261) (by norm_num) (by norm_num) (by norm_num) h0 hs' hz
      refine dominated_of_power hm 0 (y := 0.4261) ?_ ⟨i, hi, by simpa using a⟩
      have := exp_bounds.2.2
      norm_num at this ⊢
      linarith
  | succ n =>
    obtain ⟨r, r0, r1, sq⟩ := iterate h hm st n
    have e : exp (-(3 / 20)) ^ (2 ^ (n + 1)) = exp (-(3 / 10)) ^ (2 ^ n) := by
      rw [pow_succ, mul_comm, pow_mul, ← exp_nat_mul]
      norm_num
    rw [← e] at r1
    rw [show 2 * 2 ^ n * m = 2 ^ (n + 1) * m by ring] at sq
    have r5 : r ≤ 1 / 5 := by linarith [q_facts (by omega : 1 ≤ n + 1)]
    obtain ⟨c1, c2⟩ := uniform_numbers r0 r5
    have hp : 0 < 2 ^ (n + 1) * m := by positivity
    have ss := sq.side h hp h1 h2 r0 (x := 1.37 * r) (by positivity) (by linarith) c1
    refine ⟨⟨(2 * r) ^ 2, by positivity, ?_, ?_⟩, fun {M} m1 m2 {J z} h0 hs' hz => ?_⟩
    · calc 4 * (2 * r) ^ 2 = (4 * r) ^ 2 := by ring
        _ ≤ (exp (-(3 / 20)) ^ (2 ^ (n + 1))) ^ 2 := pow_le_pow_left₀ (by positivity) r1 2
        _ = _ := by rw [← pow_mul, pow_succ _ (n + 1)]
    · have := ss.double h hp hc (by positivity) (x := 2 * r) (by positivity) (by linarith) c2
      rw [show 2 ^ (n + 1 + 1) * m = 2 * (2 ^ (n + 1) * m) by ring]
      exact this
    · obtain ⟨L, hL, low, start⟩ := ss
      obtain ⟨i, hi, a, -⟩ := half_step h hp hc m1 m2 (by positivity) hL low start (x := 2 * r) (by positivity) (by linarith) c2 h0 hs' hz
      exact dominated_of_power hm (n + 1) (y := 2 * r) (by linarith) ⟨i, hi, a⟩

/-- The scale of a side `M ≥ 4 m`. -/
theorem exists_scale {m M : ℕ} (hm : 0 < m) (hM : 4 * m ≤ M) : 4 * (2 ^ Nat.log 2 (M / (4 * m)) * m) ≤ M ∧ M ≤ 8 * (2 ^ Nat.log 2 (M / (4 * m)) * m) := by
  have q0 : M / (4 * m) ≠ 0 := (Nat.div_pos hM (by omega)).ne'
  constructor
  · have := (Nat.le_div_iff_mul_le (by omega : 0 < 4 * m)).1 (Nat.pow_log_le_self 2 q0)
    calc 4 * (2 ^ Nat.log 2 (M / (4 * m)) * m) = 2 ^ Nat.log 2 (M / (4 * m)) * (4 * m) := by ring
      _ ≤ M := this
  · have := (Nat.div_lt_iff_lt_mul (by omega : 0 < 4 * m)).1 (Nat.lt_pow_succ_log_self (b := 2) (by norm_num) (M / (4 * m)))
    calc M ≤ 2 ^ (Nat.log 2 (M / (4 * m)) + 1) * (4 * m) := this.le
      _ = 8 * (2 ^ Nat.log 2 (M / (4 * m)) * m) := by ring

/-- **All larger rectangles.** If the state `r = 0.214` holds on the square of side `4 m`, then on every section `a × b` with `a, b ≥ 4 m` the largest base is simple, and every other base is at most
`exp (-3 / (20 m))` times the largest one. -/
theorem all_rectangles (h : Cells V) {m : ℕ} (hm : 0 < m) (st : SquareState V m 0.214) {a b : ℕ} (ha : 4 * m ≤ a) (hb : 4 * m ≤ b)
    {J : Type} {z : J → ℝ} (h0 : ∀ j, 0 ≤ z j) (hs : Summable fun j => z j ^ 2) (hz : ∀ k, 2 ≤ k → V false false false k a b = ∑' j, z j ^ k) :
    ∃ i, 0 < z i ∧ ∀ j, j ≠ i → z j ≤ z i * exp (-(3 / (20 * m))) := by
  -- it is enough to treat the sections `a × b` with `b ≤ a`
  have key : ∀ {a b : ℕ}, 4 * m ≤ b → b ≤ a → (∀ k, 2 ≤ k → V false false false k a b = ∑' j, z j ^ k) → Dominated z m := fun {a b} hb hba hz => by
    have hb2 : 2 ≤ b := by omega
    obtain ⟨b1, b2⟩ := exists_scale hm hb
    obtain ⟨a1, a2⟩ := exists_scale hm (hb.trans hba)
    have hle : Nat.log 2 (b / (4 * m)) ≤ Nat.log 2 (a / (4 * m)) := Nat.log_mono_right (Nat.div_le_div_right hba)
    obtain ⟨good, first⟩ := first_sides h hm st _ b1 b2
    rcases hle.eq_or_lt with e | e
    · rw [← e] at a1 a2
      exact first a1 a2 h0 hs hz
    · exact (good.later h hm hb2 (by omega) e).finish h hm hb2 (by omega) a1 a2 h0 hs hz
  rcases le_total b a with hba | hab
  · exact key hb hba hz
  · exact key ha hab fun k hk => by rw [h.symm12 _ _ _ hk (by omega) (by omega)]; exact hz k hk

end OneBox
