/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Doubling

/-!
# The numbers of the iteration, and the abstract criteria

With `(p, q) = (1, 2)` the ratio after `k` doublings is at most `(e^{-1/6} θ) ^ (2 ^ k)` for the test `P(m,2m)² ≤ (1 + θ/4) P(2m,2m)`, `0 ≤ θ ≤ 1`.
With `(p, q) = (3, 4)` and the test `P(3m,4m)⁴ ≤ 1.094 P(4m,4m)³` its fourth power times 4 is at most `(e^{-3/2}) ^ (2 ^ k)`.

`A false` and `A true` are the traces over the states which are even under the centre, for the ordinary section and for the section with a twist; `P = A false + A true`. `B` is the trace over the odd states
of the ordinary section.
-/

open OneBox Real

noncomputable section

namespace TwoPhase

/-! ## Times 1 and 2 -/

/-- The condition of the step for `(p, q) = (1, 2)` is stable when both numbers are multiplied by `θ ≤ 1`. -/
theorem num_scale {r x θ : ℝ} (hr : 0 ≤ r) (hx : 0 ≤ x) (h0 : 0 ≤ θ) (h1 : θ ≤ 1) (h : (1 + r) ^ 4 * (1 + x ^ 2) ≤ (1 + x) ^ 2) :
    (1 + θ * r) ^ 4 * (1 + (θ * x) ^ 2) ≤ (1 + θ * x) ^ 2 := by
  have p2 : θ ^ 2 ≤ θ := by nlinarith
  have p3 : θ ^ 3 ≤ θ := by nlinarith [mul_le_mul_of_nonneg_left p2 h0]
  have p4 : θ ^ 4 ≤ θ := by nlinarith [mul_le_mul_of_nonneg_left p3 h0]
  have e : (1 + θ * r) ^ 4 - 1 ≤ θ * ((1 + r) ^ 4 - 1) := by
    nlinarith [mul_le_mul_of_nonneg_right p2 (pow_nonneg hr 2), mul_le_mul_of_nonneg_right p3 (pow_nonneg hr 3), mul_le_mul_of_nonneg_right p4 (pow_nonneg hr 4)]
  have a : ((1 + r) ^ 4 - 1) * (1 + x ^ 2) ≤ 2 * x := by nlinarith
  have b : (θ * x) ^ 2 ≤ x ^ 2 := pow_le_pow_left₀ (mul_nonneg h0 hx) (mul_le_of_le_one_left hx h1) 2
  have c : 0 ≤ (1 + r) ^ 4 - 1 := by linarith [one_le_pow₀ (by linarith : 1 ≤ 1 + r) (n := 4)]
  have d : ((1 + θ * r) ^ 4 - 1) * (1 + (θ * x) ^ 2) ≤ θ * (2 * x) :=
    calc ((1 + θ * r) ^ 4 - 1) * (1 + (θ * x) ^ 2) ≤ θ * ((1 + r) ^ 4 - 1) * (1 + x ^ 2) := mul_le_mul e (by linarith) (by positivity) (mul_nonneg h0 c)
      _ = θ * (((1 + r) ^ 4 - 1) * (1 + x ^ 2)) := by ring
      _ ≤ θ * (2 * x) := mul_le_mul_of_nonneg_left a h0
  nlinarith

/-- The late steps for `(p, q) = (1, 2)`: from `x` to `2.2 x²`. -/
theorem num_late_two {x : ℝ} (h0 : 0 ≤ x) (h1 : x ≤ 0.2278) : (1 + x ^ 2) ^ 4 * (1 + (2.2 * x ^ 2) ^ 2) ≤ (1 + 2.2 * x ^ 2) ^ 2 := by
  obtain ⟨u, hu⟩ : ∃ u, u = x ^ 2 := ⟨_, rfl⟩
  have u0 : 0 ≤ u := hu ▸ sq_nonneg x
  have u1 : u ≤ 0.0519 := by rw [hu]; nlinarith
  rw [← hu]
  have a : (1 + u) ^ 4 - 1 ≤ u * (4 + 6.3 * u) := by nlinarith [mul_nonneg u0 u0, mul_nonneg (mul_nonneg u0 u0) (sub_nonneg.2 u1), mul_nonneg (mul_nonneg (mul_nonneg u0 u0) u0) (sub_nonneg.2 u1)]
  have b : ((1 + u) ^ 4 - 1) * (1 + (2.2 * u) ^ 2) ≤ u * (4 + 6.3 * u) * (1 + (2.2 * u) ^ 2) := mul_le_mul_of_nonneg_right a (by positivity)
  have c : (4 + 6.3 * u) * (1 + (2.2 * u) ^ 2) ≤ 4.4 := by
    calc (4 + 6.3 * u) * (1 + (2.2 * u) ^ 2) ≤ (4 + 6.3 * 0.0519) * (1 + (2.2 * 0.0519) ^ 2) := by gcongr
      _ ≤ 4.4 := by norm_num
  nlinarith [mul_le_mul_of_nonneg_left c u0]

theorem exp_sixth : (0.83 : ℝ) ≤ exp (-(1 / 6)) ∧ exp (-(1 / 6)) ≤ 1 ∧ (0.505 : ℝ) ≤ exp (-(1 / 6)) ^ 4 := by
  refine ⟨by linarith [add_one_le_exp (-(1 / 6) : ℝ)], by rw [← exp_zero]; exact exp_le_exp.2 (by norm_num), ?_⟩
  have e : exp (-(1 / 6)) ^ 4 = exp (-(1 / 30)) ^ 20 := by rw [← exp_nat_mul, ← exp_nat_mul]; congr 1; norm_num
  rw [e]
  calc (0.505 : ℝ) ≤ (29 / 30) ^ 20 := by norm_num
    _ ≤ _ := pow_le_pow_left₀ (by norm_num) (by linarith [add_one_le_exp (-(1 / 30) : ℝ)]) 20

section

variable {κ : ℕ} {P : ℕ → ℕ → ℝ}

/-- `x` is an admissible ratio at the scale `t`, for `(p, q) = (1, 2)`. -/
def Two (κ : ℕ) (P : ℕ → ℕ → ℝ) (t : ℕ) (x : ℝ) : Prop :=
  0 ≤ x ∧ x < 1 ∧ ∃ r, 0 ≤ r ∧ State κ 1 2 P t r ∧ (1 + r ^ 1) ^ (2 * 2) * (1 + x ^ 2) ^ 1 ≤ (1 + x ^ 1) ^ 2

theorem Two.next (h : Plane κ P) {t : ℕ} (ht : κ ≤ t) {x y : ℝ} (T : Two κ P t x) (hy0 : 0 ≤ y) (hy1 : y < 1) (num : (1 + x ^ 2) ^ 4 * (1 + y ^ 2) ≤ (1 + y) ^ 2) : Two κ P (2 * t) y := by
  obtain ⟨x0, x1, r, r0, st, n⟩ := T
  exact ⟨hy0, hy1, x ^ 2, sq_nonneg x, h.double le_rfl one_lt_two ht r0 st x0 x1 n, by simpa using num⟩

theorem Two.late (h : Plane κ P) {t : ℕ} (ht : κ ≤ t) {x : ℝ} (hx : x ≤ 0.2278) (T : Two κ P t x) :
    ∀ n : ℕ, ∃ y, Two κ P (2 ^ n * t) y ∧ y ≤ 0.2278 ∧ 2.2 * y ≤ (2.2 * x) ^ 2 ^ n := by
  intro n
  induction n with
  | zero => exact ⟨x, by simpa using T, hx, by simp⟩
  | succ n ih =>
    obtain ⟨y, Ty, y1, y2⟩ := ih
    have y0 := Ty.1
    have k : κ ≤ 2 ^ n * t := ht.trans (Nat.le_mul_of_pos_left t (by positivity))
    refine ⟨2.2 * y ^ 2, ?_, by nlinarith, ?_⟩
    · rw [pow_succ, mul_comm (2 ^ n) 2, mul_assoc]
      exact Ty.next h k (by positivity) (by nlinarith) (num_late_two y0 y1)
    · calc 2.2 * (2.2 * y ^ 2) = (2.2 * y) ^ 2 := by ring
        _ ≤ ((2.2 * x) ^ 2 ^ n) ^ 2 := pow_le_pow_left₀ (by positivity) y2 2
        _ = _ := by rw [← pow_mul, pow_succ]

/-- **The ratios after `k` doublings**, for the test `P(m,2m)² ≤ (1 + θ/4) P(2m,2m)`. -/
theorem Plane.two (h : Plane κ P) {m : ℕ} (hm : κ ≤ m) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ ≤ 1) (hpos : 0 < P (2 * m) (2 * m)) (test : P m (2 * m) ^ 2 ≤ (1 + θ / 4) * P (2 * m) (2 * m)) :
    ∀ k : ℕ, ∃ x, Two κ P (2 ^ k * m) x ∧ x ≤ (exp (-(1 / 6)) * θ) ^ 2 ^ k := by
  obtain ⟨e1, e2, e3⟩ := exp_sixth
  have q1 : θ ^ 2 ≤ 1 := pow_le_one₀ h0 h1
  have q2 : θ ^ 4 ≤ 1 := pow_le_one₀ h0 h1
  have s0 : State κ 1 2 P m (0.1271 * θ) := by
    refine h.start le_rfl one_lt_two hm hpos (C := 1 + θ / 4) (by simpa using test) (by positivity) (by nlinarith) ?_
    simp only [pow_one]
    nlinarith [mul_nonneg h0 (sub_nonneg.2 q1)]
  have T0 : Two κ P m (0.3431 * θ) := by
    refine ⟨by positivity, by nlinarith, _, by positivity, s0, ?_⟩
    have := num_scale (r := 0.1271) (x := 0.3431) (by norm_num) (by norm_num) h0 h1 (by norm_num)
    simpa [mul_comm] using this
  have T1 : Two κ P (2 * m) (0.3068 * θ ^ 2) := by
    refine T0.next h hm (by positivity) (by nlinarith) ?_
    have := num_scale (r := 0.3431 ^ 2) (x := 0.3068) (by norm_num) (by norm_num) (sq_nonneg θ) q1 (by norm_num)
    rw [mul_pow, mul_comm (0.3431 ^ 2) (θ ^ 2), mul_comm 0.3068 (θ ^ 2)]
    exact this
  have k1 : κ ≤ 2 * m := by omega
  have T2 : Two κ P (2 * (2 * m)) (0.2278 * θ ^ 4) := by
    refine T1.next h k1 (by positivity) (by nlinarith) ?_
    have := num_scale (r := 0.3068 ^ 2) (x := 0.2278) (by norm_num) (by norm_num) (by positivity : (0 : ℝ) ≤ θ ^ 4) q2 (by norm_num)
    rw [show (0.3068 * θ ^ 2) ^ 2 = θ ^ 4 * 0.3068 ^ 2 by ring, mul_comm 0.2278 (θ ^ 4)]
    exact this
  intro k
  match k with
  | 0 => exact ⟨_, by simpa using T0, by simp only [pow_zero, pow_one]; exact mul_le_mul_of_nonneg_right (by linarith) h0⟩
  | 1 =>
    refine ⟨_, by simpa using T1, ?_⟩
    rw [pow_one, mul_pow]
    exact mul_le_mul_of_nonneg_right (by nlinarith) (by positivity)
  | n + 2 =>
    obtain ⟨y, Ty, -, y2⟩ := T2.late h (by omega) (by nlinarith) n
    refine ⟨y, by rw [show 2 ^ (n + 2) * m = 2 ^ n * (2 * (2 * m)) by ring]; exact Ty, ?_⟩
    have a : 2.2 * (0.2278 * θ ^ 4) ≤ (exp (-(1 / 6)) * θ) ^ 4 := by
      rw [mul_pow, ← mul_assoc]
      exact mul_le_mul_of_nonneg_right (by linarith) (by positivity)
    calc y ≤ 2.2 * y := by linarith [Ty.1]
      _ ≤ (2.2 * (0.2278 * θ ^ 4)) ^ 2 ^ n := y2
      _ ≤ ((exp (-(1 / 6)) * θ) ^ 4) ^ 2 ^ n := pow_le_pow_left₀ (by positivity) a _
      _ = _ := by rw [← pow_mul]; congr 1; ring

end

/-! ## Times 3 and 4 -/

/-- A sufficient condition for the comparison with the two-level model, by `1 + A ≤ exp A` and `2 Y / (Y + 2) ≤ log (1 + Y)`. (Copied from `OneBox/Squares.lean` of the one-box test.) -/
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

/-- The late steps for `(p, q) = (3, 4)`: from `x` to `1.4 x²`. -/
theorem num_late_four {x : ℝ} (h0 : 0 ≤ x) (h1 : x ≤ 0.46) : (1 + (x ^ 2) ^ 3) ^ (2 * 4) * (1 + (1.4 * x ^ 2) ^ 4) ^ 3 ≤ (1 + (1.4 * x ^ 2) ^ 3) ^ 4 := by
  obtain ⟨u, hu⟩ : ∃ u, u = x ^ 2 := ⟨_, rfl⟩
  have u0 : 0 ≤ u := hu ▸ sq_nonneg x
  have u1 : u ≤ 0.2116 := by rw [hu]; nlinarith
  rw [← hu]
  refine two_level_num (by positivity) (by positivity) (by positivity) ?_
  rw [mul_div_assoc', le_div_iff₀ (by positivity)]
  have e : (8 + 3 * 1.4 ^ 4 * u) * (1.4 ^ 3 * u ^ 3 + 2) ≤ 8 * 1.4 ^ 3 := by
    calc (8 + 3 * 1.4 ^ 4 * u) * (1.4 ^ 3 * u ^ 3 + 2) ≤ (8 + 3 * 1.4 ^ 4 * 0.2116) * (1.4 ^ 3 * 0.2116 ^ 3 + 2) := by gcongr
      _ ≤ 8 * 1.4 ^ 3 := by norm_num
  have := mul_le_mul_of_nonneg_left e (pow_nonneg u0 3)
  nlinarith

theorem exp_three_halves : (0.2 : ℝ) ≤ exp (-(3 / 2)) ∧ exp (-(3 / 2)) ≤ 0.4 := by
  constructor
  · have e : exp (-(3 / 2)) = exp (-(1 / 10)) ^ 15 := by rw [← exp_nat_mul]; congr 1; norm_num
    rw [e]
    calc (0.2 : ℝ) ≤ 0.9 ^ 15 := by norm_num
      _ ≤ _ := pow_le_pow_left₀ (by norm_num) (by linarith [add_one_le_exp (-(1 / 10) : ℝ)]) 15
  · have a := add_one_le_exp (3 / 2 : ℝ)
    have b : exp (3 / 2) * exp (-(3 / 2)) = 1 := by rw [← exp_add]; norm_num
    nlinarith [exp_pos (-(3 / 2) : ℝ)]

section

variable {κ : ℕ} {P : ℕ → ℕ → ℝ}

/-- `x` is an admissible ratio at the scale `t`, for `(p, q) = (3, 4)`. -/
def Four (κ : ℕ) (P : ℕ → ℕ → ℝ) (t : ℕ) (x : ℝ) : Prop :=
  0 ≤ x ∧ x ≤ 0.46 ∧ ∃ r, 0 ≤ r ∧ State κ 3 4 P t r ∧ (1 + r ^ 3) ^ (2 * 4) * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4

/-- **The ratios after `k` doublings**, for the test `P(3m,4m)⁴ ≤ 1.094 P(4m,4m)³`. -/
theorem Plane.four (h : Plane κ P) {m : ℕ} (hm : κ ≤ m) (hpos : 0 < P (4 * m) (4 * m)) (test : P (3 * m) (4 * m) ^ 4 ≤ 1.094 * P (4 * m) (4 * m) ^ 3) :
    ∀ k : ℕ, ∃ x, Four κ P (2 ^ k * m) x ∧ 4 * x ^ 4 ≤ exp (-(3 / 2)) ^ 2 ^ k := by
  intro k
  induction k with
  | zero =>
    refine ⟨0.46, ⟨by norm_num, le_rfl, 0.3102, by norm_num, ?_, by norm_num⟩, ?_⟩
    · rw [pow_zero, one_mul]
      exact h.start (by norm_num) (by norm_num) hm hpos test (by norm_num) (by norm_num) (by norm_num)
    · rw [pow_zero, pow_one]
      linarith [exp_three_halves.1, (by norm_num : (4 : ℝ) * 0.46 ^ 4 ≤ 0.2)]
  | succ k ih =>
    obtain ⟨x, ⟨x0, x1, r, r0, st, n⟩, b⟩ := ih
    have hk : κ ≤ 2 ^ k * m := hm.trans (Nat.le_mul_of_pos_left m (by positivity))
    refine ⟨1.4 * x ^ 2, ⟨by positivity, by nlinarith, x ^ 2, sq_nonneg x, ?_, num_late_four x0 x1⟩, ?_⟩
    · rw [pow_succ, mul_comm (2 ^ k) 2, mul_assoc]
      exact h.double (by norm_num) (by norm_num) hk r0 st x0 (by linarith) n
    · calc 4 * (1.4 * x ^ 2) ^ 4 = (1.4 ^ 4 / 4) * (4 * x ^ 4) ^ 2 := by ring
        _ ≤ 1 * (4 * x ^ 4) ^ 2 := mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _)
        _ ≤ (exp (-(3 / 2)) ^ 2 ^ k) ^ 2 := by rw [one_mul]; exact pow_le_pow_left₀ (by positivity) b 2
        _ = _ := by rw [← pow_mul, pow_succ]

end

/-! ## The two sections, ordinary and with a twist -/

/-- `A false a b` and `A true a b`: traces of the power `a` of the transfer operator on the ordinary section of width `b`, and on the section with a twist, over the states which are even under the centre.
The exchange of the axes preserves the sum, and the twist decreases the trace. -/
structure Sectors (κ : ℕ) (A : Bool → ℕ → ℕ → ℝ) : Prop where
  pos : 1 ≤ κ
  symm : ∀ {a b}, κ ≤ a → κ ≤ b → A false a b + A true a b = A false b a + A true b a
  family : ∀ (x : Bool) {b}, κ ≤ b → ∃ (J : Type) (z : J → ℝ), Family κ (fun a => A x a b) z
  dom : ∀ {a b}, κ ≤ a → κ ≤ b → A true a b ≤ A false a b

theorem Sectors.plane {κ : ℕ} {A : Bool → ℕ → ℕ → ℝ} (h : Sectors κ A) : Plane κ (fun a b => A false a b + A true a b) where
  pos := h.pos
  symm := h.symm
  family hb := by
    obtain ⟨J, z, F⟩ := h.family false hb
    obtain ⟨J', w, G⟩ := h.family true hb
    exact ⟨J ⊕ J', _, F.union G h.pos⟩

/-- The dominant number of the two sections together belongs to the ordinary section. -/
theorem top_left {κ t p : ℕ} {x : ℝ} {f g : ℕ → ℝ} {J J' : Type} {z : J → ℝ} {w : J' → ℝ} (F : Family κ f z) (G : Family κ g w) (hκ : 1 ≤ κ) (ht : κ ≤ t) (hp : 1 ≤ p) (hx0 : 0 ≤ x) (hx1 : x < 1)
    {i : J ⊕ J'} (D : Dominant t p x (Sum.elim z w) i) (dom : ∀ a, κ ≤ a → g a ≤ f a) : ∃ i₀, i = Sum.inl i₀ := by
  have U := F.union G hκ
  rcases i with i | i
  · exact ⟨i, rfl⟩
  · exfalso
    have hpt : κ ≤ p * t := ht.trans (Nat.le_mul_of_pos_left t hp)
    have a1 := D.total_le U hκ ht hx1 le_rfl hp le_rfl
    have a2 : w i ^ (p * t) ≤ g (p * t) := G.term_le hκ hpt i
    have a3 := dom _ hpt
    have a4 : 0 < w i ^ (p * t) := pow_pos D.pos _
    have a5 : x ^ p < 1 := pow_lt_one₀ hx0 hx1 (by omega)
    change f (p * t) + g (p * t) ≤ (1 + x ^ p) * w i ^ (p * t) at a1
    nlinarith

/-- **The abstract criterion with the times 1 and 2.** `Q` is any number with `e^{-1/6} · 4δ ≤ Q ^ m`. At the times `a ≥ L/2` the weight of all the numbers of the two sections but the largest one is at most
`Q ^ a`. -/
theorem Sectors.gap_two {κ : ℕ} {A : Bool → ℕ → ℕ → ℝ} (h : Sectors κ A) {m : ℕ} (hm : κ ≤ m) {δ : ℝ} (h0 : 0 ≤ δ) (h1 : δ ≤ 1 / 4) (hpos : 0 < A false (2 * m) (2 * m) + A true (2 * m) (2 * m))
    (test : (A false m (2 * m) + A true m (2 * m)) ^ 2 ≤ (1 + δ) * (A false (2 * m) (2 * m) + A true (2 * m) (2 * m))) {L : ℕ} (hL : 2 * m ≤ L) {Q : ℝ} (hQ : 0 ≤ Q)
    (hQm : exp (-(1 / 6)) * (4 * δ) ≤ Q ^ m) {J : Type} {z : J → ℝ} (F : Family κ (fun a => A false a L) z) :
    ∃ i, 0 < z i ∧ (∀ j, j ≠ i → z j ≤ Q * z i) ∧ ∀ a, L ≤ 2 * a → A false a L + A true a L ≤ (1 + Q ^ a) * z i ^ a := by
  have hκ := h.pos
  obtain ⟨k, k1, k2⟩ := exists_scale (q := 2) two_pos (by omega) hL
  have hk : κ ≤ 2 ^ k * m := hm.trans (Nat.le_mul_of_pos_left m (by positivity))
  obtain ⟨x, ⟨x0, x1, r, r0, st, n⟩, b⟩ := h.plane.two hm (θ := 4 * δ) (by positivity) (by linarith) hpos (by rw [mul_div_cancel_left₀ _ (by norm_num : (4 : ℝ) ≠ 0)]; exact test) k
  have hxQ : x ≤ Q ^ (2 ^ k * m) := by
    rw [mul_comm (2 ^ k) m, pow_mul]
    exact b.trans (pow_le_pow_left₀ (by positivity) hQm _)
  obtain ⟨J', w, G⟩ := h.family true (b := L) (by omega)
  obtain ⟨i, D⟩ := h.plane.step le_rfl one_lt_two hk k1 k2 r0 st x0 x1 n (F.union G hκ)
  obtain ⟨i₀, rfl⟩ := top_left F G hκ hk le_rfl x0 x1 D fun a ha => h.dom ha (by omega)
  refine ⟨i₀, D.pos, fun j hj => ?_, fun a ha => D.trace_le (F.union G hκ) hκ hk le_rfl x0 hQ hxQ (by omega)⟩
  refine le_of_pow_le_pow_left₀ (n := 2 ^ k * m) (by omega) (mul_nonneg hQ D.pos.le) ((D.others (Sum.inl j) fun e => hj (Sum.inl.inj e)).trans ?_)
  rw [mul_pow]
  exact mul_le_mul_of_nonneg_right hxQ (pow_nonneg D.pos.le _)

/-! ## The odd states -/

/-- `B a b`: the trace of the power `a` on the ordinary section of width `b` over the states which are odd under the centre. The difference `A false a b - B a b` is the trace with the centre inserted. By the
exchange of the axes it is the trace of the power `b` on the section of width `a` with a twist, over all states, so it is nonnegative and at most `2 A true b a`. -/
structure OddStates (κ : ℕ) (A : Bool → ℕ → ℕ → ℝ) (B : ℕ → ℕ → ℝ) : Prop where
  le : ∀ {a b}, κ ≤ a → κ ≤ b → B a b ≤ A false a b
  near : ∀ {a b}, κ ≤ a → κ ≤ b → A false a b - B a b ≤ 2 * A true b a

/-- Nonnegative numbers with a sum at most `1 + Y` and a sum of squares at least `1 - 2 Y (1 + Y²)`: one of them is at least `1 - 3 Y`, and the sum of the others is at most `4 Y`. -/
theorem one_large {J : Type} {p : J → ℝ} (h0 : ∀ j, 0 ≤ p j) (hs : Summable p) {Y : ℝ} (hY : 0 ≤ Y) (hY1 : Y ≤ 1 / 5) (h1 : ∑' j, p j ≤ 1 + Y) (h2 : 1 - 2 * Y * (1 + Y ^ 2) ≤ ∑' j, p j ^ 2) :
    ∃ i, 1 - 3 * Y ≤ p i ∧ ∑' j, p j ≤ p i + 4 * Y := by
  classical
  have hs1 : Summable fun j => p j ^ 1 := by simpa using hs
  have pos : 0 < 1 - 2 * Y * (1 + Y ^ 2) := by nlinarith [mul_nonneg hY hY]
  have hne : ∃ j, 0 < p j := by
    by_contra h
    push Not at h
    have hz : ∀ j, p j = 0 := fun j => le_antisymm (h j) (h0 j)
    simp only [hz, zero_pow two_ne_zero, tsum_zero] at h2
    linarith
  obtain ⟨i, hi, hmax⟩ := exists_largest h0 le_rfl hs1 hne
  have s2 : Summable fun j => p j ^ 2 := summable_powers h0 le_rfl hs1 one_le_two
  have a1 : ∑' j, p j ^ 2 ≤ p i * ∑' j, p j := by
    rw [← tsum_mul_left]
    refine s2.tsum_le_tsum (fun j => ?_) (hs.mul_left _)
    rw [pow_two]
    exact mul_le_mul_of_nonneg_right (hmax j) (h0 j)
  have a2 : 1 - 2 * Y * (1 + Y ^ 2) ≤ p i * (1 + Y) := (h2.trans a1).trans (mul_le_mul_of_nonneg_left h1 hi.le)
  have a3 : 1 - 3 * Y ≤ p i := by
    by_contra hc
    push Not at hc
    nlinarith [mul_lt_mul_of_pos_right hc (by linarith : 0 < 1 + Y), mul_nonneg hY hY, mul_nonneg (mul_nonneg hY hY) (by linarith : 0 ≤ 1 / 5 - Y)]
  exact ⟨i, a3, by linarith⟩

/-- **The abstract criterion with two phases.** The largest number `z i` of the even states of the ordinary section, one number `y i'` of the odd states close to it, and all the others smaller by the factor `Q`,
`Q ^ (4 m) = e^{-3/2}`. The number `n` counts the doublings: the two largest numbers differ by a factor at least `1 - e^{-(3/2) 2^n}`. At the times `a ≥ L` the weight of all the other numbers of the
ordinary section is at most `2 (Q z i) ^ a`. -/
theorem Sectors.two_phases {κ : ℕ} {A : Bool → ℕ → ℕ → ℝ} {B : ℕ → ℕ → ℝ} (h : Sectors κ A) (o : OddStates κ A B) {m : ℕ} (hm : κ ≤ m) (hpos : 0 < A false (4 * m) (4 * m) + A true (4 * m) (4 * m))
    (test : (A false (3 * m) (4 * m) + A true (3 * m) (4 * m)) ^ 4 ≤ 1.094 * (A false (4 * m) (4 * m) + A true (4 * m) (4 * m)) ^ 3) {L : ℕ} (hL : 4 * m ≤ L) {Q : ℝ} (hQ : 0 ≤ Q)
    (hQm : exp (-(3 / 2)) = Q ^ (4 * m)) {J J' : Type} {z : J → ℝ} {y : J' → ℝ} (F : Family κ (fun a => A false a L) z) (G : Family κ (fun a => B a L) y) :
    ∃ i i', 0 < z i ∧ (∀ j, j ≠ i → z j ≤ Q * z i) ∧ Q * z i < y i' ∧ y i' ≤ z i ∧ (∀ j, j ≠ i' → y j ≤ Q * z i) ∧
      (∃ n : ℕ, L ≤ 2 ^ n * (8 * m) ∧ (1 - exp (-(3 / 2)) ^ 2 ^ n) * z i ≤ y i') ∧ ∀ a, L ≤ a → A false a L + B a L ≤ z i ^ a + y i' ^ a + 2 * (Q * z i) ^ a := by
  have hκ := h.pos
  obtain ⟨k, k1, k2⟩ := exists_scale (q := 4) (by norm_num) (by omega) hL
  obtain ⟨t, ht⟩ : ∃ t, t = 2 ^ k * m := ⟨_, rfl⟩
  have hk : κ ≤ t := ht ▸ hm.trans (Nat.le_mul_of_pos_left m (by positivity))
  have t0 : 0 < t := by omega
  have kL : κ ≤ L := by omega
  obtain ⟨x, ⟨x0, x1', r, r0, st, n⟩, b⟩ := h.plane.four hm hpos test k
  rw [← ht] at k1 k2 st
  have x1 : x < 1 := by linarith
  -- the largest number at the width `L`
  obtain ⟨J₁, w, G₁⟩ := h.family true (b := L) kL
  have U₁ := F.union G₁ hκ
  obtain ⟨i, D⟩ := h.plane.step (by norm_num) (by norm_num) hk k1 k2 r0 st x0 x1 n U₁
  obtain ⟨i₀, rfl⟩ := top_left F G₁ hκ hk (by norm_num) x0 x1 D fun a ha => h.dom ha kL
  -- the largest number at the width `8 t`
  have k8 : κ ≤ 8 * t := by omega
  obtain ⟨J₂, z₂, F₂⟩ := h.family false (b := 8 * t) k8
  obtain ⟨J₃, w₂, G₂⟩ := h.family true (b := 8 * t) k8
  have U₂ := F₂.union G₂ hκ
  obtain ⟨i₂, D₂⟩ := h.plane.step (L := 8 * t) (by norm_num) (by norm_num) hk (by omega) (by omega) r0 st x0 x1 n U₂
  obtain ⟨i₃, rfl⟩ := top_left F₂ G₂ hκ hk (by norm_num) x0 x1 D₂ fun a ha => h.dom ha k8
  obtain ⟨lam, hlam⟩ : ∃ lam, lam = z i₀ := ⟨_, rfl⟩
  have a1 : 0 < lam := hlam ▸ D.pos
  have a3 : ∀ {k a : ℕ}, 3 ≤ k → k * t ≤ a → A false a L + A true a L ≤ (1 + x ^ k) * lam ^ a := fun {k a} h3 ha => by
    rw [hlam]; exact D.total_le U₁ hκ hk x1 h3 (by omega) ha
  have b3 : ∀ {k a : ℕ}, 3 ≤ k → k * t ≤ a → A false a (8 * t) + A true a (8 * t) ≤ (1 + x ^ k) * z₂ i₃ ^ a := fun {k a} h3 ha => D₂.total_le U₂ hκ hk x1 h3 (by omega) ha
  obtain ⟨Y, hYx⟩ : ∃ Y, Y = x ^ 4 := ⟨_, rfl⟩
  have Y0 : 0 ≤ Y := hYx ▸ by positivity
  have Y1 : Y ≤ 1 / 20 := by
    rw [hYx]
    exact (pow_le_pow_left₀ x0 x1' 4).trans (by norm_num)
  rw [← hYx] at b
  -- the section with a twist at the width `8 t` and the time `L`
  have c1 : A true L (8 * t) ≤ Y * z₂ i₃ ^ L := by
    have h1 := b3 (k := 4) (a := L) (by norm_num) (by omega)
    have h2 : z₂ i₃ ^ L ≤ A false L (8 * t) := F₂.term_le hκ kL i₃
    rw [← hYx] at h1
    linarith
  have c2 : z₂ i₃ ^ L ≤ (1 + Y ^ 2) * lam ^ (8 * t) := by
    have h2 : z₂ i₃ ^ L ≤ A false L (8 * t) := F₂.term_le hκ kL i₃
    have h3 : 0 ≤ A true L (8 * t) := G₂.value_nonneg kL
    have h4 := h.symm (a := L) (b := 8 * t) kL k8
    have h5 := a3 (k := 8) (a := 8 * t) (by norm_num) le_rfl
    rw [show x ^ 8 = Y ^ 2 by rw [hYx, ← pow_mul]] at h5
    linarith
  have c3 : A false (8 * t) L - B (8 * t) L ≤ 2 * Y * (1 + Y ^ 2) * lam ^ (8 * t) := by
    have h1 := o.near (a := 8 * t) (b := L) k8 kL
    have h2 := mul_le_mul_of_nonneg_left c2 Y0
    linarith
  -- the odd states at the times `4 t` and `8 t`
  have k4 : κ ≤ 4 * t := by omega
  have d1 : B (4 * t) L ≤ (1 + Y) * lam ^ (4 * t) := by
    have h1 := o.le (a := 4 * t) (b := L) k4 kL
    have h2 := a3 (k := 4) (a := 4 * t) (by norm_num) le_rfl
    have h3 : 0 ≤ A true (4 * t) L := G₁.value_nonneg k4
    rw [← hYx] at h2
    linarith
  have d2 : (1 - 2 * Y * (1 + Y ^ 2)) * lam ^ (8 * t) ≤ B (8 * t) L := by
    have h1 : lam ^ (8 * t) ≤ A false (8 * t) L := hlam ▸ F.term_le hκ k8 i₀
    linarith
  have l4 : 0 < lam ^ (4 * t) := pow_pos a1 _
  have p2 : ∀ j, (y j ^ (4 * t) / lam ^ (4 * t)) ^ 2 = y j ^ (8 * t) / lam ^ (8 * t) := fun j => by
    rw [div_pow, ← pow_mul, ← pow_mul, show 4 * t * 2 = 8 * t by ring]
  obtain ⟨i₁, e1, e2⟩ := one_large (p := fun j => y j ^ (4 * t) / lam ^ (4 * t)) (fun j => div_nonneg (pow_nonneg (G.nonneg j) _) l4.le) ((G.powers hκ k4).div_const _) Y0 (by linarith)
    (by rw [tsum_div_const, ← G.sum k4, div_le_iff₀ l4]; exact d1)
    (by simp only [p2]; rw [tsum_div_const, ← G.sum k8, le_div_iff₀ (pow_pos a1 _)]; exact d2)
  rw [le_div_iff₀ l4] at e1
  -- the powers of `Q`
  have q4 : Q ^ (4 * t) = exp (-(3 / 2)) ^ 2 ^ k := by rw [hQm, ht, ← pow_mul]; congr 1; ring
  have q1 : Q ^ (4 * t) ≤ 0.4 := by
    rw [q4]
    exact (pow_le_of_le_one (exp_pos _).le (exp_three_halves.2.trans (by norm_num)) (by positivity)).trans exp_three_halves.2
  have t4 : 4 * t ≠ 0 := by omega
  have hxQ : x ≤ Q ^ t := by
    refine le_of_pow_le_pow_left₀ (n := 4) (by norm_num) (pow_nonneg hQ t) ?_
    rw [← pow_mul, mul_comm t 4, q4, ← hYx]
    linarith
  have R := G.rest hκ (i := i₁) k4 (Λ := Q * lam) (mul_nonneg hQ a1.le) (by
    rw [tsum_div_const, ← G.sum k4, ← sub_le_iff_le_add', ← sub_div, div_le_iff₀ l4] at e2
    have h1 : 4 * Y * lam ^ (4 * t) ≤ (Q * lam) ^ (4 * t) := by rw [mul_pow, q4]; exact mul_le_mul_of_nonneg_right b l4.le
    linarith)
  have top : y i₁ ≤ lam := by
    -- the powers of the ratio are bounded
    by_contra hc
    push Not at hc
    have h1 : 1 < y i₁ / lam := (one_lt_div a1).2 hc
    obtain ⟨N, hN⟩ := (pow_unbounded_of_one_lt (1 + Y) h1)
    have h2 : 1 + Y < (y i₁ / lam) ^ (4 * t + N) := hN.trans_le (pow_le_pow_right₀ h1.le (by omega))
    rw [div_pow, lt_div_iff₀ (pow_pos a1 _)] at h2
    have h3 : y i₁ ^ (4 * t + N) ≤ B (4 * t + N) L := G.term_le hκ (by omega) i₁
    have h4 := o.le (a := 4 * t + N) (b := L) (by omega) kL
    have h5 := a3 (k := 4) (a := 4 * t + N) (by norm_num) (by omega)
    have h6 : 0 ≤ A true (4 * t + N) L := G₁.value_nonneg (by omega)
    rw [← hYx] at h5
    linarith
  refine ⟨i₀, i₁, D.pos, fun j hj => ?_, ?_, hlam ▸ top, fun j hj => hlam ▸ R.1 j hj, ⟨k, by rw [ht] at k2; linarith, ?_⟩, fun a ha => ?_⟩
  · refine le_of_pow_le_pow_left₀ (n := t) t0.ne' (mul_nonneg hQ D.pos.le) ((D.others (Sum.inl j) fun e => hj (Sum.inl.inj e)).trans ?_)
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_right hxQ (pow_nonneg D.pos.le _)
  · rw [← hlam]
    refine lt_of_pow_lt_pow_left₀ (4 * t) (G.nonneg i₁) ?_
    rw [mul_pow]
    exact (mul_lt_mul_of_pos_right (by linarith) l4).trans_le e1
  · rw [← hlam]
    have h1 : y i₁ ^ (4 * t) ≤ y i₁ * lam ^ (4 * t - 1) := by
      calc y i₁ ^ (4 * t) = y i₁ * y i₁ ^ (4 * t - 1) := by rw [← pow_succ']; congr 1; omega
        _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (G.nonneg _) top _) (G.nonneg _)
    have h2 : lam ^ (4 * t) = lam * lam ^ (4 * t - 1) := by rw [← pow_succ']; congr 1; omega
    refine le_of_mul_le_mul_right ?_ (pow_pos a1 (4 * t - 1))
    rw [mul_assoc, ← h2]
    refine le_trans ?_ (e1.trans h1)
    exact mul_le_mul_of_nonneg_right (by linarith) l4.le
  · have h1 : A false a L + A true a L ≤ (1 + Q ^ a) * z i₀ ^ a := D.trace_le U₁ hκ hk (by norm_num) x0 hQ hxQ (by omega)
    have h2 := R.2 a (by omega)
    have h3 : 0 ≤ A true a L := G₁.value_nonneg (by omega)
    rw [← hlam] at h1 ⊢
    rw [mul_pow] at h2 ⊢
    linarith

end TwoPhase
