/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.PowerSums

/-!
# All larger sections, in four dimensions

Step 3 of the text. It uses only a partition function `P a b c d` without twist: `P` is symmetric in its four sides, and as a function of one side it is a sum of powers.

`State P m k₀ b c d r` says: on the section `b × c × d` the largest base dominates; at the time `m` all the other bases are at most `r` times the largest one, and at the times `k m`, `k ≥ k₀`, their sum is at
most `r ^ k` times its power.
One side is lengthened from `a m` to `M ≤ B m` by `State.side`: the number `r` is replaced by a larger number `x`. Three such steps, one for each side, are a `Step`.
A round goes from the scale `m` to the scale `2 m`: the sides go from `4 m` to `8 m`, either at once (`Cut.next`) or through `6 m` (`Cut.next'`); then the last number `z` becomes `z ^ 2`.
The second way passes for larger `r`. For small `r` one has `z ≤ c r` with a constant `c`, so `c ^ 2 r` is squared at each scale, and the gap does not depend on the section.

The text treats cubes, and doubles the sides at once. Here the three sides of the section are arbitrary: at the scale `m` a side `a` is replaced by `min a (4 m)`; it is lengthened with the scale until it
reaches `a`, and then it stays. The step for one side is the one of `test3d/OneBox/Squares.lean`.
-/

noncomputable section

namespace OneBox4

open OneBox

open Real

/-- A partition function without twist on the boxes `a × b × c × d`: symmetric in the four axes, and a sum of powers in the first length. -/
structure Boxes (P : ℕ → ℕ → ℕ → ℕ → ℝ) : Prop where
  symm01 : ∀ a b c d, P a b c d = P b a c d
  symm12 : ∀ a b c d, P a b c d = P a c b d
  symm23 : ∀ a b c d, P a b c d = P a b d c
  power : ∀ b c d, IsPowerSum fun a => P a b c d

variable {P : ℕ → ℕ → ℕ → ℕ → ℝ}

/-- On the section `b × c × d` the base `z i` is the largest one; at the time `m` the others are at most `r` times `z i ^ m`, and their sum is small in the same way at the times `k m`, `k ≥ k₀`. -/
def State (P : ℕ → ℕ → ℕ → ℕ → ℝ) (m k₀ b c d : ℕ) (r : ℝ) : Prop :=
  ∃ (J : Type) (z : J → ℝ) (i : J), (∀ j, 0 ≤ z j) ∧ Summable (fun j => z j ^ 2) ∧ (∀ k, 2 ≤ k → P k b c d = ∑' j, z j ^ k) ∧
    0 < z i ∧ (∀ j, j ≠ i → z j ^ m ≤ r * z i ^ m) ∧ ∀ k, k₀ ≤ k → P (m * k) b c d ≤ (1 + r ^ k) * (z i ^ m) ^ k

/-! ## Changes which cost nothing -/

theorem State.mono {m k₀ b c d : ℕ} {r r' : ℝ} (hr : 0 ≤ r) (hrr : r ≤ r') (st : State P m k₀ b c d r) : State P m k₀ b c d r' := by
  obtain ⟨J, z, i, h0, hs, hz, hi, a, b⟩ := st
  exact ⟨J, z, i, h0, hs, hz, hi, fun j hj => (a j hj).trans (mul_le_mul_of_nonneg_right hrr (pow_pos hi m).le),
    fun k hk => (b k hk).trans (mul_le_mul_of_nonneg_right (by linarith [pow_le_pow_left₀ hr hrr k]) (pow_pos (pow_pos hi m) k).le)⟩

theorem State.later {m k₀ k₁ b c d : ℕ} {r : ℝ} (hk : k₀ ≤ k₁) (st : State P m k₀ b c d r) : State P m k₁ b c d r := by
  obtain ⟨J, z, i, h0, hs, hz, hi, a, b⟩ := st
  exact ⟨J, z, i, h0, hs, hz, hi, a, fun k h => b k (hk.trans h)⟩

theorem State.congr {m k₀ b c d b' c' d' : ℕ} {r : ℝ} (e : ∀ k, P k b c d = P k b' c' d') (st : State P m k₀ b c d r) : State P m k₀ b' c' d' r := by
  unfold State at *
  simpa only [e] using st

/-- The scale `2 m` instead of `m`, on the same section. -/
theorem State.twice {m k₀ b c d : ℕ} {r : ℝ} (st : State P m (2 * k₀) b c d r) : State P (2 * m) k₀ b c d (r ^ 2) := by
  obtain ⟨J, z, i, h0, hs, hz, hi, a, b⟩ := st
  refine ⟨J, z, i, h0, hs, hz, hi, fun j hj => ?_, fun k hk => ?_⟩
  · calc z j ^ (2 * m) = (z j ^ m) ^ 2 := by rw [← pow_mul, mul_comm]
      _ ≤ (r * z i ^ m) ^ 2 := pow_le_pow_left₀ (pow_nonneg (h0 j) m) (a j hj) 2
      _ = r ^ 2 * z i ^ (2 * m) := by rw [mul_pow, ← pow_mul, mul_comm m 2]
  · have := b (2 * k) (by omega)
    calc P (2 * m * k) _ _ _ = P (m * (2 * k)) _ _ _ := by congr 1; ring
      _ ≤ (1 + r ^ (2 * k)) * (z i ^ m) ^ (2 * k) := this
      _ = (1 + (r ^ 2) ^ k) * (z i ^ (2 * m)) ^ k := by rw [← pow_mul, ← pow_mul, ← pow_mul]; ring_nf

/-! ## One side is lengthened -/

/-- **One side is lengthened from `a m` to `M`**, `a m ≤ M ≤ B m`; the two other sides are `c`, `d`. The bound is read at the times `p m < a m`. The number `x` is the new bound for the ratio. -/
theorem State.side (h : Boxes P) {m k₀ p a B M c d : ℕ} (hm : 0 < m) (hp : 2 ≤ p) (hk : k₀ ≤ p) (hpa : p < a) (h1 : a * m ≤ M) (h2 : M ≤ B * m) {r x : ℝ} (hr : 0 ≤ r)
    (st : State P m k₀ (a * m) c d r) (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ p) ^ B * (1 + x ^ a) ^ p ≤ (1 + x ^ p) ^ a) : State P m p M c d x := by
  obtain ⟨J₀, z₀, i₀, a0, as, az, hL₀, -, b₀⟩ := st
  obtain ⟨L, hLdef⟩ : ∃ L, L = z₀ i₀ := ⟨_, rfl⟩
  rw [← hLdef] at hL₀ b₀
  have hL := hL₀
  have pm2 : 2 ≤ p * m := hp.trans (Nat.le_mul_of_pos_right p hm)
  have am2 : 2 ≤ a * m := by nlinarith
  have low : ∀ k, 2 ≤ k → L ^ k ≤ P k (a * m) c d := fun k hk => by
    rw [az k hk, hLdef]
    exact (summable_powers a0 one_le_two as hk).le_tsum i₀ fun j _ => pow_nonneg (a0 j) _
  have start : P (p * m) (a * m) c d ≤ (1 + r ^ p) * L ^ (p * m) := by
    have := b₀ p hk
    rwa [← pow_mul, mul_comm m p] at this
  obtain ⟨J, z, h0, hs, hz⟩ := h.power M c d
  have g3 : P (p * m) M c d = P M (p * m) c d := h.symm01 _ _ _ _
  have g4 : P (a * m) M c d = P M (a * m) c d := h.symm01 _ _ _ _
  have f3 : P (a * m) (p * m) c d = P (p * m) (a * m) c d := h.symm01 _ _ _ _
  have q := (h.power (p * m) c d).pow_le (p := a * m) (q := M) am2 h1
  have q0 : 0 ≤ P (p * m) (a * m) c d := (h.power (a * m) c d).nonneg pm2
  have LM : L ^ M ≤ P (a * m) M c d := g4 ▸ low M (am2.trans h1)
  have hrr : 1 ≤ 1 + r ^ p := by linarith [pow_nonneg hr p]
  have key : P (p * m) M c d ^ a ≤ (1 + r ^ p) ^ B * P (a * m) M c d ^ p := by
    refine le_of_pow_le_pow_left₀ hm.ne' (by have := (pow_pos hL M).trans_le LM; positivity) ?_
    calc (P (p * m) M c d ^ a) ^ m = P M (p * m) c d ^ (a * m) := by rw [g3, ← pow_mul]
      _ ≤ P (p * m) (a * m) c d ^ M := f3 ▸ q
      _ ≤ ((1 + r ^ p) * L ^ (p * m)) ^ M := pow_le_pow_left₀ q0 start M
      _ = (1 + r ^ p) ^ M * (L ^ M) ^ (p * m) := by rw [mul_pow, ← pow_mul, ← pow_mul, mul_comm M (p * m)]
      _ ≤ (1 + r ^ p) ^ (B * m) * P (a * m) M c d ^ (p * m) :=
        mul_le_mul (pow_le_pow_right₀ hrr h2) (pow_le_pow_left₀ (pow_pos hL M).le LM _) (by positivity) (by positivity)
      _ = ((1 + r ^ p) ^ B * P (a * m) M c d ^ p) ^ m := by rw [mul_pow, ← pow_mul, ← pow_mul]
  have zk : ∀ k, 2 ≤ k → ∑' j, (z j ^ m) ^ k = P (m * k) M c d := fun k hk => by
    rw [show P (m * k) M c d = _ from hz (m * k) (hk.trans (Nat.le_mul_of_pos_left k hm))]
    simp only [← pow_mul]
  have z0 : ∀ j, 0 ≤ z j ^ m := fun j => pow_nonneg (h0 j) m
  have zs : Summable fun j => (z j ^ m) ^ p := by
    simp only [← pow_mul]
    exact summable_powers h0 one_le_two hs (by rw [mul_comm]; exact pm2)
  obtain ⟨i, hi, a1, a2, a3⟩ := family_top (p := p) (q := a) (C := (1 + r ^ p) ^ B) (x := x) z0 (by omega) zs hpa hx0 hx1
    (by rw [zk a (by omega), mul_comm m a]; exact (pow_pos hL M).trans_le LM)
    (by rw [zk p hp, zk a (by omega), mul_comm m p, mul_comm m a]; exact key) num
  have hzi : 0 < z i := lt_of_pow_lt_pow_left₀ m (h0 i) (by rw [zero_pow hm.ne']; exact hi)
  refine ⟨J, z, i, h0, hs, hz, hzi, a1, fun k hk => ?_⟩
  have b1 := a3 k hk
  have b2 : (x * z i ^ m) ^ (k - p) * (∑' j, (z j ^ m) ^ p - (z i ^ m) ^ p) ≤ (x * z i ^ m) ^ (k - p) * (x ^ p * (z i ^ m) ^ p) :=
    mul_le_mul_of_nonneg_left (by linarith) (pow_nonneg (mul_nonneg hx0 hi.le) _)
  have b3 : (x * z i ^ m) ^ (k - p) * (x ^ p * (z i ^ m) ^ p) = x ^ k * (z i ^ m) ^ k := by
    rw [← mul_pow x, ← pow_add, ← mul_pow]; congr 1; omega
  rw [zk k (hp.trans hk)] at b1
  linarith

/-- The same step for a side `s` which is cut at the scale: from `min s (a m)` to `min s (B m)`. If `s ≤ a m`, nothing changes. -/
theorem State.cut_side (h : Boxes P) {m k₀ p a B s c d : ℕ} (hm : 0 < m) (hp : 2 ≤ p) (hk : k₀ ≤ p) (hpa : p < a) (haB : a ≤ B) {r x : ℝ} (hr : 0 ≤ r) (hrx : r ≤ x)
    (st : State P m k₀ (min s (a * m)) c d r) (hx1 : x < 1) (num : (1 + r ^ p) ^ B * (1 + x ^ a) ^ p ≤ (1 + x ^ p) ^ a) : State P m p (min s (B * m)) c d x := by
  have haB' : a * m ≤ B * m := Nat.mul_le_mul_right m haB
  rcases le_or_gt s (a * m) with ha | ha
  · rw [min_eq_left ha] at st
    rw [min_eq_left (ha.trans haB')]
    exact (st.mono hr hrx).later hk
  · rw [min_eq_right ha.le] at st
    exact st.side h hm hp hk hpa (le_min ha.le haB') (min_le_right _ _) hr (hr.trans hrx) hx1 num

/-! ## Three sides, and one round -/

/-- The three numbers `x`, `y`, `z` for the step from the sides `a m` to the sides `B m`, read at the time `p m`: one number for each side which is lengthened. -/
structure Step (a B p : ℕ) (r x y z : ℝ) : Prop where
  r0 : 0 ≤ r
  rx : r ≤ x
  xy : x ≤ y
  yz : y ≤ z
  z1 : z < 1
  first : (1 + r ^ p) ^ B * (1 + x ^ a) ^ p ≤ (1 + x ^ p) ^ a
  second : (1 + x ^ p) ^ B * (1 + y ^ a) ^ p ≤ (1 + y ^ p) ^ a
  third : (1 + y ^ p) ^ B * (1 + z ^ a) ^ p ≤ (1 + z ^ p) ^ a

/-- The state at the scale `m` for a section `a × b × c`, with every side cut at `A m`. -/
def CutAt (P : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c m A k₀ : ℕ) (r : ℝ) : Prop := State P m k₀ (min a (A * m)) (min b (A * m)) (min c (A * m)) r

theorem CutAt.step (h : Boxes P) {a b c m A B p k₀ : ℕ} (hm : 0 < m) (hp : 2 ≤ p) (hk : k₀ ≤ p) (hpA : p < A) (hAB : A ≤ B) {r x y z : ℝ} (st : CutAt P a b c m A k₀ r) (N : Step A B p r x y z) :
    CutAt P a b c m B p z := by
  have x0 := N.r0.trans N.rx
  have y0 := x0.trans N.xy
  have s1 := State.cut_side h hm hp hk hpA hAB N.r0 N.rx st (by linarith [N.xy, N.yz, N.z1]) N.first
  have s2 := State.cut_side h hm hp le_rfl hpA hAB x0 N.xy (s1.congr (b' := min b (A * m)) (c' := min a (B * m)) (d' := min c (A * m)) fun k => h.symm12 _ _ _ _) (by linarith [N.yz, N.z1]) N.second
  have s3 := State.cut_side h hm hp le_rfl hpA hAB y0 N.yz (s2.congr (b' := min c (A * m)) (c' := min b (B * m)) (d' := min a (B * m)) fun k => (h.symm23 _ _ _ _).trans (h.symm12 _ _ _ _)) N.z1 N.third
  exact s3.congr (b' := min a (B * m)) (c' := min b (B * m)) (d' := min c (B * m)) fun k => (h.symm23 _ _ _ _).trans ((h.symm12 _ _ _ _).trans (h.symm23 _ _ _ _))

/-- The state at the scale `m`: every side is cut at `4 m`, and the times are at least `3 m`. -/
def Cut (P : ℕ → ℕ → ℕ → ℕ → ℝ) (a b c m : ℕ) (r : ℝ) : Prop := CutAt P a b c m 4 3 r

theorem CutAt.rescale {a b c m k₀ : ℕ} {r : ℝ} (hk : k₀ ≤ 6) (st : CutAt P a b c m 8 k₀ r) : Cut P a b c (2 * m) (r ^ 2) := by
  have := (State.later (k₁ := 2 * 3) hk st).twice
  unfold Cut CutAt
  rw [show 4 * (2 * m) = 8 * m by ring]
  exact this

/-- One round at once: from `4 m` to `8 m`. -/
abbrev Round := Step 4 8 3

/-- **From the scale `m` to the scale `2 m`**, the sides are doubled at once. -/
theorem Cut.next (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) {r x y z : ℝ} (st : Cut P a b c m r) (N : Round r x y z) : Cut P a b c (2 * m) (z ^ 2) :=
  (CutAt.step h hm (by norm_num) le_rfl (by norm_num) (by norm_num) st N).rescale (by norm_num)

/-- **From the scale `m` to the scale `2 m`** through the sides `6 m`: first the factor `3/2`, read at the time `3 m`, then the factor `4/3`, read at the time `4 m`. -/
theorem Cut.next' (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) {r x y z x' y' z' : ℝ} (st : Cut P a b c m r) (N : Step 4 6 3 r x y z) (N' : Step 6 8 4 z x' y' z') : Cut P a b c (2 * m) (z' ^ 2) :=
  ((CutAt.step h hm (by norm_num) le_rfl (by norm_num) (by norm_num) st N).step h hm (by norm_num) (by norm_num) (by norm_num) (by norm_num) N').rescale (by norm_num)

/-! ## One rule for all small `r` -/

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

/-- If the numbers `a r`, `b r` pass at the largest value `ρ` of `r`, they pass for all smaller `r`. -/
theorem linear_num {a b ρ r : ℝ} (ha : 0 < a) (hb : 0 < b) (hr : 0 ≤ r) (hrρ : r ≤ ρ) (hn : (8 * a ^ 3 + 3 * b ^ 4 * ρ) * (b ^ 3 * ρ ^ 3 + 2) ≤ 8 * b ^ 3) :
    (1 + (a * r) ^ 3) ^ 8 * (1 + (b * r) ^ 4) ^ 3 ≤ (1 + (b * r) ^ 3) ^ 4 := by
  have t0 : 0 ≤ r ^ 3 := by positivity
  have t1 : r ^ 3 ≤ ρ ^ 3 := pow_le_pow_left₀ hr hrρ 3
  have hρ : 0 ≤ ρ := hr.trans hrρ
  refine two_level_num (by positivity) (by positivity) (by positivity) ?_
  rw [mul_div_assoc', le_div_iff₀ (by positivity)]
  have e : (8 * a ^ 3 + 3 * b ^ 4 * r) * (b ^ 3 * r ^ 3 + 2) ≤ 8 * b ^ 3 :=
    (mul_le_mul (add_le_add_right (mul_le_mul_of_nonneg_left hrρ (by positivity)) _) (add_le_add_left (mul_le_mul_of_nonneg_left t1 (by positivity)) _) (by positivity)
      (by positivity)).trans hn
  calc (8 * (a * r) ^ 3 + 3 * (b * r) ^ 4) * ((b * r) ^ 3 + 2) = r ^ 3 * ((8 * a ^ 3 + 3 * b ^ 4 * r) * (b ^ 3 * r ^ 3 + 2)) := by ring
    _ ≤ r ^ 3 * (8 * b ^ 3) := mul_le_mul_of_nonneg_left e t0
    _ = 4 * (2 * (b * r) ^ 3) := by ring

/-- Three factors `c₁ ≤ c₂ ≤ c₃` such that `c₁ r`, `c₂ r`, `c₃ r` are allowed in a round for every `r ≤ ρ`. -/
structure Factors (c₁ c₂ c₃ ρ : ℝ) : Prop where
  p1 : 1 ≤ c₁
  p2 : c₁ ≤ c₂
  p3 : c₂ ≤ c₃
  s3 : c₃ * ρ < 1
  n1 : (8 * 1 ^ 3 + 3 * c₁ ^ 4 * ρ) * (c₁ ^ 3 * ρ ^ 3 + 2) ≤ 8 * c₁ ^ 3
  n2 : (8 * c₁ ^ 3 + 3 * c₂ ^ 4 * ρ) * (c₂ ^ 3 * ρ ^ 3 + 2) ≤ 8 * c₂ ^ 3
  n3 : (8 * c₂ ^ 3 + 3 * c₃ ^ 4 * ρ) * (c₃ ^ 3 * ρ ^ 3 + 2) ≤ 8 * c₃ ^ 3

theorem Factors.round {c₁ c₂ c₃ ρ r : ℝ} (F : Factors c₁ c₂ c₃ ρ) (hr : 0 ≤ r) (hrρ : r ≤ ρ) : Round r (c₁ * r) (c₂ * r) (c₃ * r) := by
  have p1 : 0 < c₁ := zero_lt_one.trans_le F.p1
  have p2 : 0 < c₂ := p1.trans_le F.p2
  have p3 : 0 < c₃ := p2.trans_le F.p3
  refine ⟨hr, le_mul_of_one_le_left hr F.p1, mul_le_mul_of_nonneg_right F.p2 hr, mul_le_mul_of_nonneg_right F.p3 hr, (mul_le_mul_of_nonneg_left hrρ p3.le).trans_lt F.s3, ?_,
    linear_num p1 p2 hr hrρ F.n2, linear_num p2 p3 hr hrρ F.n3⟩
  simpa only [one_mul] using linear_num one_pos p1 hr hrρ F.n1

/-- The number `c₃ ^ 2 r` is squared at each doubling of the scale. -/
theorem Cut.iterate (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) {c₁ c₂ c₃ ρ r θ : ℝ} (F : Factors c₁ c₂ c₃ ρ) (hr : 0 ≤ r) (hrρ : r ≤ ρ) (hθ : c₃ ^ 2 * r ≤ θ) (hθ1 : θ ≤ 1) (st : Cut P a b c m r) :
    ∀ i : ℕ, ∃ s : ℝ, 0 ≤ s ∧ s ≤ ρ ∧ c₃ ^ 2 * s ≤ θ ^ (2 ^ i) ∧ Cut P a b c (2 ^ i * m) s := by
  have p3 : 1 ≤ c₃ := F.p1.trans (F.p2.trans F.p3)
  have θ0 : 0 ≤ θ := (by positivity : 0 ≤ c₃ ^ 2 * r).trans hθ
  intro i
  induction i with
  | zero => exact ⟨r, hr, hrρ, by simpa using hθ, by simpa using st⟩
  | succ i ih =>
    obtain ⟨s, s0, s1, s2, S⟩ := ih
    refine ⟨(c₃ * s) ^ 2, by positivity, ?_, ?_, ?_⟩
    · have : c₃ ^ 2 * s ≤ 1 := s2.trans (pow_le_one₀ θ0 hθ1)
      calc (c₃ * s) ^ 2 = c₃ ^ 2 * s * s := by ring
        _ ≤ 1 * s := mul_le_mul_of_nonneg_right this s0
        _ ≤ ρ := by rw [one_mul]; exact s1
    · calc c₃ ^ 2 * (c₃ * s) ^ 2 = (c₃ ^ 2 * s) ^ 2 := by ring
        _ ≤ (θ ^ (2 ^ i)) ^ 2 := pow_le_pow_left₀ (by positivity) s2 2
        _ = _ := by rw [← pow_mul, pow_succ]
    · have := S.next h (by positivity) (F.round s0 s1)
      rw [show 2 ^ (i + 1) * m = 2 * (2 ^ i * m) by ring]
      exact this

/-! ## From bounds of the partition function to a state -/

/-- If the powers of `L` are at most the power sums of a family, the family has a largest member, and it is at least `L`: otherwise the powers of `L` grow faster than the sums. -/
theorem exists_base {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2) {L : ℝ} (hL : 0 < L) (low : ∀ k, 2 ≤ k → L ^ k ≤ ∑' j, t j ^ k) :
    ∃ i, 0 < t i ∧ (∀ j, t j ≤ t i) ∧ L ≤ t i := by
  have hne : ∃ j, 0 < t j := by
    by_contra hcon
    push Not at hcon
    have hz' : ∀ j, t j = 0 := fun j => le_antisymm (hcon j) (h0 j)
    have := low 2 le_rfl
    simp only [hz', zero_pow two_ne_zero, tsum_zero] at this
    exact absurd (pow_pos hL 2) (not_lt.2 this)
  obtain ⟨i, hi, hmax⟩ := exists_largest h0 one_le_two hs hne
  refine ⟨i, hi, hmax, ?_⟩
  by_contra hcon
  push Not at hcon
  obtain ⟨S, hS⟩ : ∃ S, S = ∑' j, t j ^ 2 := ⟨_, rfl⟩
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (S / L ^ 2) ((one_lt_div hi).2 hcon)
  have b1 : ∑' j, t j ^ (n + 2) ≤ t i ^ n * S := by
    rw [hS, ← tsum_mul_left]
    refine (summable_powers h0 one_le_two hs (by omega)).tsum_le_tsum (fun j => ?_) (hs.mul_left _)
    rw [pow_add]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (h0 j) (hmax j) n) (sq_nonneg _)
  have b2 := (low (n + 2) (by omega)).trans b1
  rw [div_pow, div_lt_div_iff₀ (pow_pos hL 2) (pow_pos hi n)] at hn
  rw [pow_add] at b2
  linarith

/-- **A state from bounds by the powers of one number `L`**: `L ^ k ≤ P(k)` for all `k ≥ 2`, and `P(3 m) ≤ (1 + r ^ 3) L ^ (3 m)`. The family `t` is any family with the power sums `P`. -/
theorem state_of_bounds {m b c d : ℕ} (hm : 0 < m) {r L : ℝ} (hr : 0 ≤ r) (hL : 0 < L) (low : ∀ k, 2 ≤ k → L ^ k ≤ P k b c d) (start : P (3 * m) b c d ≤ (1 + r ^ 3) * L ^ (3 * m))
    {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2) (ht : ∀ k, 2 ≤ k → P k b c d = ∑' j, t j ^ k) :
    ∃ i, 0 < t i ∧ (∀ j, j ≠ i → t j ^ m ≤ r * t i ^ m) ∧ ∀ k, 3 ≤ k → P (m * k) b c d ≤ (1 + r ^ k) * (t i ^ m) ^ k := by
  classical
  obtain ⟨i, hi, -, hLi⟩ := exists_base h0 hs hL fun k hk => (low k hk).trans_eq (ht k hk)
  -- the family without its largest member
  obtain ⟨w, hw⟩ : ∃ w : J → ℝ, w = fun j => if j = i then 0 else t j := ⟨_, rfl⟩
  have w0 : ∀ j, 0 ≤ w j := fun j => by simp only [hw]; split_ifs; exacts [le_rfl, h0 j]
  have wt : ∀ j, w j ≤ t j := fun j => by simp only [hw]; split_ifs; exacts [h0 j, le_rfl]
  have ws : ∀ {k}, 2 ≤ k → Summable fun j => w j ^ k := fun {k} hk =>
    Summable.of_nonneg_of_le (fun j => pow_nonneg (w0 j) _) (fun j => pow_le_pow_left₀ (w0 j) (wt j) k) (summable_powers h0 one_le_two hs hk)
  have split : ∀ k, 2 ≤ k → P k b c d = t i ^ k + ∑' j, w j ^ k := fun k hk => by
    rw [ht k hk, (summable_powers h0 one_le_two hs hk).tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    simp only [hw]
    split_ifs
    · rw [zero_pow (by omega)]
    · rfl
  have rest : ∑' j, w j ^ (3 * m) ≤ (r * t i ^ m) ^ 3 := by
    have := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hL.le hLi (3 * m)) (by linarith [pow_nonneg hr 3] : 0 ≤ 1 + r ^ 3)
    have e : (r * t i ^ m) ^ 3 = r ^ 3 * t i ^ (3 * m) := by rw [mul_pow, ← pow_mul, mul_comm m 3]
    rw [e]
    linarith [split (3 * m) (by omega)]
  have each : ∀ j, w j ^ m ≤ r * t i ^ m := fun j => by
    refine le_of_pow_le_pow_left₀ three_ne_zero (mul_nonneg hr (pow_pos hi m).le) (le_trans ?_ rest)
    rw [← pow_mul, mul_comm m 3]
    exact (ws (by omega : 2 ≤ 3 * m)).le_tsum j fun l _ => pow_nonneg (w0 l) _
  refine ⟨i, hi, fun j hj => ?_, fun k hk => ?_⟩
  · have := each j
    simpa only [hw, ite_eq_right hj] using this
  · have hk2 : 2 ≤ m * k := by nlinarith
    rw [split (m * k) hk2]
    have b1 : ∑' j, w j ^ (m * k) ≤ (r * t i ^ m) ^ (k - 3) * ∑' j, w j ^ (3 * m) := by
      rw [← tsum_mul_left]
      refine (ws hk2).tsum_le_tsum (fun j => ?_) ((ws (by omega : 2 ≤ 3 * m)).mul_left _)
      have e : w j ^ (m * k) = (w j ^ m) ^ (k - 3) * w j ^ (3 * m) := by rw [← pow_mul, ← pow_add]; congr 1; rw [mul_comm 3 m, ← Nat.mul_add]; congr 1; omega
      rw [e]
      exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (pow_nonneg (w0 j) _) (each j) _) (pow_nonneg (w0 j) _)
    have b2 := b1.trans (mul_le_mul_of_nonneg_left rest (pow_nonneg (mul_nonneg hr (pow_pos hi m).le) _))
    have e : (r * t i ^ m) ^ (k - 3) * (r * t i ^ m) ^ 3 = r ^ k * (t i ^ m) ^ k := by rw [← pow_add, ← mul_pow]; congr 1; omega
    rw [e] at b2
    rw [pow_mul]
    linarith

/-- The first state, on the cube of side `4 m`. -/
theorem cube_of_bounds (h : Boxes P) {m : ℕ} (hm : 0 < m) {r L : ℝ} (hr : 0 ≤ r) (hL : 0 < L) (low : ∀ k, 2 ≤ k → L ^ k ≤ P k (4 * m) (4 * m) (4 * m))
    (start : P (3 * m) (4 * m) (4 * m) (4 * m) ≤ (1 + r ^ 3) * L ^ (3 * m)) : State P m 3 (4 * m) (4 * m) (4 * m) r := by
  obtain ⟨J, t, h0, hs, ht⟩ := h.power (4 * m) (4 * m) (4 * m)
  obtain ⟨i, hi, a, b⟩ := state_of_bounds hm hr hL low start h0 hs ht
  exact ⟨J, t, i, h0, hs, ht, hi, a, b⟩

/-- The state does not depend on the family of bases: it holds for every family with the same power sums. -/
theorem State.dominated {m b c d : ℕ} (hm : 0 < m) {r : ℝ} (hr : 0 ≤ r) (st : State P m 3 b c d r)
    {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2) (ht : ∀ k, 2 ≤ k → P k b c d = ∑' j, t j ^ k) : ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ^ m ≤ r * t i ^ m := by
  obtain ⟨J', z, i', z0, zs, hz, hi', -, B⟩ := st
  obtain ⟨i, hi, a, -⟩ := state_of_bounds hm hr hi' (fun k hk => by rw [hz k hk]; exact (summable_powers z0 one_le_two zs hk).le_tsum i' fun j _ => pow_nonneg (z0 j) _)
    (by have := B 3 le_rfl; rwa [← pow_mul, mul_comm m 3] at this) h0 hs ht
  exact ⟨i, hi, a⟩

/-! ## The gap -/

/-- From the ratio at the time `m` to the gap. -/
theorem gap_of_ratio_at {J : Type} {t : J → ℝ} {m : ℕ} (hm : 0 < m) {z g : ℝ} (hz : z ≤ exp (-(g * m)))
    (H : ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ^ m ≤ z * t i ^ m) : ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * exp (-g) := by
  obtain ⟨i, hi, hj⟩ := H
  refine ⟨i, hi, fun j hji => ?_⟩
  refine le_of_pow_le_pow_left₀ hm.ne' (by positivity) ((hj j hji).trans ?_)
  have e : exp (-g) ^ m = exp (-(g * m)) := by
    rw [← exp_nat_mul]
    congr 1
    ring
  rw [mul_pow, e, mul_comm]
  exact mul_le_mul_of_nonneg_left hz (pow_nonneg hi.le _)

/-- **All larger sections, from a small `r`.** If `c₃ ^ 2 r ≤ exp (-g m)` at one scale `m`, the gap on the section `a × b × c` is at least `g`. -/
theorem gap_of_cut (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) {c₁ c₂ c₃ ρ r g : ℝ} (F : Factors c₁ c₂ c₃ ρ) (hr : 0 ≤ r) (hrρ : r ≤ ρ) (hg : 0 ≤ g) (hθ : c₃ ^ 2 * r ≤ exp (-(g * m)))
    (st : Cut P a b c m r) {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2) (hz : ∀ k, 2 ≤ k → P k a b c = ∑' j, t j ^ k) :
    ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * exp (-g) := by
  have p3 : 1 ≤ c₃ := F.p1.trans (F.p2.trans F.p3)
  have hθ1 : exp (-(g * m)) ≤ 1 := exp_le_one_iff.2 (by have : (0 : ℝ) ≤ m := Nat.cast_nonneg m; nlinarith)
  -- a scale at which no side is cut
  obtain ⟨n, hn⟩ : ∃ n : ℕ, a + b + c ≤ 2 ^ n := ⟨a + b + c, Nat.lt_two_pow_self.le⟩
  have big : 2 ^ n ≤ 4 * (2 ^ n * m) := by nlinarith [Nat.one_le_two_pow (n := n)]
  obtain ⟨s, s0, -, s2, S⟩ := st.iterate h hm F hr hrρ hθ hθ1 n
  unfold Cut CutAt at S
  rw [min_eq_left (by omega), min_eq_left (by omega), min_eq_left (by omega)] at S
  refine gap_of_ratio_at (m := 2 ^ n * m) (by positivity) (z := s) ?_ (S.dominated (by positivity) s0 h0 hs hz)
  calc s = 1 * s := (one_mul s).symm
    _ ≤ c₃ ^ 2 * s := mul_le_mul_of_nonneg_right (by nlinarith) s0
    _ ≤ exp (-(g * m)) ^ (2 ^ n) := s2
    _ = exp (-(g * ((2 ^ n * m : ℕ) : ℝ))) := by
      rw [← exp_nat_mul]
      congr 1
      push_cast
      ring

/-- On sections with all sides at least `4 m` the first state is the one on the cube of side `4 m`. -/
theorem cut_of_cube {a b c m : ℕ} {r : ℝ} (ha : 4 * m ≤ a) (hb : 4 * m ≤ b) (hc : 4 * m ≤ c) (st : State P m 3 (4 * m) (4 * m) (4 * m) r) : Cut P a b c m r := by
  unfold Cut CutAt
  rwa [min_eq_right ha, min_eq_right hb, min_eq_right hc]

/-- `(39/40) ^ k ≤ exp (-(k / 40))`. -/
theorem exp_fortieths (k : ℕ) : (39 / 40 : ℝ) ^ k ≤ exp (-(k / 40)) := by
  have e : exp (-((k : ℝ) / 40)) = exp (-(1 / 40)) ^ k := by
    rw [← exp_nat_mul]
    congr 1
    ring
  rw [e]
  exact pow_le_pow_left₀ (by norm_num) (by linarith [add_one_le_exp (-(1 / 40) : ℝ)]) k

end OneBox4
