/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.PowerSums

/-!
# From one box to all widths, for a symmetric function of two lengths

`P a b` is a partition function of the box `a × b`. It is symmetric, and at fixed width `b` it is a sum of `a`-th powers of nonnegative numbers, the eigenvalues of a transfer operator.
If the largest of these numbers dominates at one width, it dominates at every larger width, and by the same factor per unit of length. The step from the width `q t` to all widths between `q t` and `2 q t`
reads `P` in the two directions; the time is `p t` and `q t`, with `(p, q) = (1, 2)` or `(3, 4)`. Everything here is elementary: no lattice, no integral.

The exponents start at `κ`: `κ = 1` when the unit of length is two lattice steps (squares of the eigenvalues), `κ = 2` when it is one lattice step (nonnegative eigenvalues).
-/

open OneBox

noncomputable section

namespace TwoPhase

/-! ## Families of nonnegative numbers and their power sums -/

/-- The nonnegative numbers `z j` have the power sums `f k`, for the exponents `k ≥ κ`. -/
structure Family (κ : ℕ) (f : ℕ → ℝ) {J : Type} (z : J → ℝ) : Prop where
  nonneg : ∀ j, 0 ≤ z j
  summable : Summable fun j => z j ^ κ
  sum : ∀ {k}, κ ≤ k → f k = ∑' j, z j ^ k

namespace Family

variable {κ : ℕ} {f g : ℕ → ℝ} {J J' : Type} {z : J → ℝ} {w : J' → ℝ}

theorem powers (F : Family κ f z) (hκ : 1 ≤ κ) {k : ℕ} (hk : κ ≤ k) : Summable fun j => z j ^ k := summable_powers F.nonneg hκ F.summable hk

theorem term_le (F : Family κ f z) (hκ : 1 ≤ κ) {k : ℕ} (hk : κ ≤ k) (i : J) : z i ^ k ≤ f k := by
  rw [F.sum hk]
  exact (F.powers hκ hk).le_tsum i fun j _ => pow_nonneg (F.nonneg j) _

theorem value_nonneg (F : Family κ f z) {k : ℕ} (hk : κ ≤ k) : 0 ≤ f k := by
  rw [F.sum hk]
  exact tsum_nonneg fun j => pow_nonneg (F.nonneg j) _

/-- `f q ^ p ≤ f p ^ q` for `p ≤ q`: the norms of `ℓ^k` decrease with `k`. -/
theorem pow_le (F : Family κ f z) (hκ : 1 ≤ κ) {p q : ℕ} (hp : κ ≤ p) (hpq : p ≤ q) : f q ^ p ≤ f p ^ q := by
  rw [F.sum hp, F.sum (hp.trans hpq)]
  exact tsum_powers_le F.nonneg (hκ.trans hp) (F.powers hκ hp) hpq

/-- If at one time the sum is at most `z i ^ τ + Λ ^ τ`, then the numbers other than `z i` are at most `Λ`, and the same bound holds at all later times. -/
theorem rest (F : Family κ f z) (hκ : 1 ≤ κ) {i : J} {τ : ℕ} (hτ : κ ≤ τ) {Λ : ℝ} (hΛ : 0 ≤ Λ) (h : f τ ≤ z i ^ τ + Λ ^ τ) :
    (∀ j, j ≠ i → z j ≤ Λ) ∧ ∀ u, τ ≤ u → f u ≤ z i ^ u + Λ ^ u := by
  classical
  have τ0 : τ ≠ 0 := by omega
  obtain ⟨w, hw⟩ : ∃ w : J → ℝ, w = fun j => if j = i then 0 else z j := ⟨_, rfl⟩
  have w0 : ∀ j, 0 ≤ w j := fun j => by rw [hw]; dsimp only; split_ifs; exacts [le_rfl, F.nonneg j]
  have wz : ∀ j, w j ≤ z j := fun j => by rw [hw]; dsimp only; split_ifs; exacts [F.nonneg j, le_rfl]
  have split : ∀ {k}, τ ≤ k → f k = z i ^ k + ∑' j, w j ^ k := fun {k} hk => by
    rw [F.sum (hτ.trans hk), (F.powers hκ (hτ.trans hk)).tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    rw [hw]
    dsimp only
    split_ifs
    · rw [zero_pow (by omega)]
    · rfl
  have ws : Summable fun j => w j ^ τ := Summable.of_nonneg_of_le (fun j => pow_nonneg (w0 j) _) (fun j => pow_le_pow_left₀ (w0 j) (wz j) _) (F.powers hκ hτ)
  have a : ∑' j, w j ^ τ ≤ Λ ^ τ := by rw [split le_rfl] at h; linarith
  refine ⟨fun j hj => ?_, fun u hu => ?_⟩
  · have h1 : w j ^ τ ≤ Λ ^ τ := (ws.le_tsum j fun k _ => pow_nonneg (w0 k) _).trans a
    have h2 : w j = z j := by rw [hw]; exact ite_eq_right hj
    rw [h2] at h1
    exact le_of_pow_le_pow_left₀ τ0 hΛ h1
  · have b : ∑' j, w j ^ u ≤ Λ ^ u := by
      refine le_of_pow_le_pow_left₀ τ0 (pow_nonneg hΛ _) ?_
      calc (∑' j, w j ^ u) ^ τ ≤ (∑' j, w j ^ τ) ^ u := tsum_powers_le w0 (hκ.trans hτ) ws hu
        _ ≤ (Λ ^ τ) ^ u := pow_le_pow_left₀ (tsum_nonneg fun j => pow_nonneg (w0 j) _) a u
        _ = _ := by rw [← pow_mul, ← pow_mul, mul_comm]
    rw [split hu]
    linarith

theorem union (F : Family κ f z) (G : Family κ g w) (hκ : 1 ≤ κ) : Family κ (fun k => f k + g k) (Sum.elim z w) where
  nonneg j := by cases j; exacts [F.nonneg _, G.nonneg _]
  summable := (HasSum.sum (f := fun j => Sum.elim z w j ^ κ) F.summable.hasSum G.summable.hasSum).summable
  sum {k} hk := by
    rw [F.sum hk, G.sum hk]
    exact (HasSum.sum (f := fun j => Sum.elim z w j ^ k) (F.powers hκ hk).hasSum (G.powers hκ hk).hasSum).tsum_eq.symm

theorem congr (F : Family κ f z) (h : ∀ k, κ ≤ k → g k = f k) : Family κ g z := ⟨F.nonneg, F.summable, fun hk => (h _ hk).trans (F.sum hk)⟩

end Family

/-- `z i` is the largest of the numbers; to the power `t` the others are at most `x` times it; and at the times `k t`, `k ≥ p`, the weight of all the others together is at most `x ^ k`. -/
structure Dominant (t p : ℕ) (x : ℝ) {J : Type} (z : J → ℝ) (i : J) : Prop where
  pos : 0 < z i
  others : ∀ j, j ≠ i → z j ^ t ≤ x * z i ^ t
  total : ∀ {k}, p ≤ k → ∑' j, z j ^ (k * t) ≤ (1 + x ^ k) * z i ^ (k * t)

/-- An inequality between two values of `f` makes the largest number dominant. The number `x` is that of a two-level system with the same ratio. -/
theorem exists_dominant {κ p q t : ℕ} (hκ : 1 ≤ κ) (hp : 1 ≤ p) (hpq : p < q) (ht : κ ≤ t) {f : ℕ → ℝ} {J : Type} {z : J → ℝ} (F : Family κ f z) {C x : ℝ} (hx0 : 0 ≤ x) (hx1 : x < 1)
    (hpos : 0 < f (q * t)) (hC : f (p * t) ^ q ≤ C * f (q * t) ^ p) (num : C * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) : ∃ i, Dominant t p x z i := by
  have ht0 : t ≠ 0 := by omega
  have e : ∀ j k, (z j ^ t) ^ k = z j ^ (k * t) := fun j k => by rw [← pow_mul, mul_comm]
  have hk : ∀ {k}, 1 ≤ k → κ ≤ k * t := fun h => ht.trans (Nat.le_mul_of_pos_left t h)
  have s : ∀ {k}, 1 ≤ k → ∑' j, (z j ^ t) ^ k = f (k * t) := fun h => by simp only [e]; exact (F.sum (hk h)).symm
  obtain ⟨i, hi, a1, a2, a3⟩ := family_top (z := fun j => z j ^ t) (fun j => pow_nonneg (F.nonneg j) _) hp (by simp only [e]; exact F.powers hκ (hk hp)) hpq hx0 hx1
    (by rw [s (by omega)]; exact hpos) (by rw [s hp, s (by omega)]; exact hC) num
  refine ⟨i, lt_of_pow_lt_pow_left₀ t (F.nonneg i) (by rw [zero_pow ht0]; exact hi), a1, fun {k} hpk => ?_⟩
  have b := a3 k hpk
  have c : (x * z i ^ t) ^ (k - p) * (∑' j, (z j ^ t) ^ p - (z i ^ t) ^ p) ≤ (x * z i ^ t) ^ (k - p) * (x ^ p * (z i ^ t) ^ p) :=
    mul_le_mul_of_nonneg_left (by linarith) (pow_nonneg (mul_nonneg hx0 hi.le) _)
  have d : (x * z i ^ t) ^ (k - p) * (x ^ p * (z i ^ t) ^ p) = x ^ k * (z i ^ t) ^ k := by
    rw [← mul_pow x, ← pow_add, ← mul_pow]; congr 1; omega
  simp only [e] at b c d ⊢
  linarith

namespace Dominant

variable {κ t p : ℕ} {x : ℝ} {J : Type} {z : J → ℝ} {i : J} {f : ℕ → ℝ}

theorem le_top (D : Dominant t p x z i) (ht : 0 < t) (hx1 : x < 1) (j : J) : z j ≤ z i := by
  by_cases hj : j = i
  · rw [hj]
  · refine le_of_pow_le_pow_left₀ ht.ne' D.pos.le ((D.others j hj).trans ?_)
    exact mul_le_of_le_one_left (pow_nonneg D.pos.le _) hx1.le

/-- At every time `a ≥ k t`, `k ≥ p`, the weight of the others is at most `x ^ k`. -/
theorem total_le (D : Dominant t p x z i) (F : Family κ f z) (hκ : 1 ≤ κ) (ht : κ ≤ t) (hx1 : x < 1) {k a : ℕ} (hk : p ≤ k) (hk1 : 1 ≤ k) (ha : k * t ≤ a) :
    f a ≤ (1 + x ^ k) * z i ^ a := by
  have hkt : κ ≤ k * t := ht.trans (Nat.le_mul_of_pos_left t hk1)
  have top := D.le_top (by omega) hx1
  rw [F.sum (hkt.trans ha)]
  calc ∑' j, z j ^ a ≤ ∑' j, z j ^ (k * t) * z i ^ (a - k * t) :=
        (F.powers hκ (hkt.trans ha)).tsum_le_tsum (pow_split F.nonneg ha top) ((F.powers hκ hkt).mul_right _)
    _ = (∑' j, z j ^ (k * t)) * z i ^ (a - k * t) := tsum_mul_right
    _ ≤ (1 + x ^ k) * z i ^ (k * t) * z i ^ (a - k * t) := mul_le_mul_of_nonneg_right (D.total hk) (pow_nonneg D.pos.le _)
    _ = (1 + x ^ k) * z i ^ a := by rw [mul_assoc, ← pow_add]; congr 2; omega

/-- If `x ≤ Q ^ t`, then at every time `u ≥ p t` the weight of the others is at most `Q ^ u`. -/
theorem trace_le (D : Dominant t p x z i) (F : Family κ f z) (hκ : 1 ≤ κ) (ht : κ ≤ t) (hp : 1 ≤ p) (hx0 : 0 ≤ x) {Q : ℝ} (hQ : 0 ≤ Q) (hxQ : x ≤ Q ^ t) {u : ℕ} (hu : p * t ≤ u) :
    f u ≤ (1 + Q ^ u) * z i ^ u := by
  have hpt : κ ≤ p * t := ht.trans (Nat.le_mul_of_pos_left t hp)
  have a : f (p * t) ≤ z i ^ (p * t) + (Q * z i) ^ (p * t) := by
    have h1 := D.total (k := p) le_rfl
    rw [← F.sum hpt] at h1
    have h2 : x ^ p * z i ^ (p * t) ≤ (Q ^ t) ^ p * z i ^ (p * t) := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hx0 hxQ p) (pow_nonneg D.pos.le _)
    rw [mul_pow, mul_comm p t, pow_mul Q, mul_comm t p]
    linarith
  have b := (F.rest hκ hpt (mul_nonneg hQ D.pos.le) a).2 u hu
  rw [mul_pow] at b
  linarith

end Dominant

/-! ## The step from one width to the larger ones -/

/-- `P a b` is symmetric, and at each width `b ≥ κ` a sum of `a`-th powers of nonnegative numbers. -/
structure Plane (κ : ℕ) (P : ℕ → ℕ → ℝ) : Prop where
  pos : 1 ≤ κ
  symm : ∀ {a b}, κ ≤ a → κ ≤ b → P a b = P b a
  family : ∀ {b}, κ ≤ b → ∃ (J : Type) (z : J → ℝ), Family κ (fun a => P a b) z

/-- At the width `q t` the largest number is `lam`, and at the time `p t` the weight of the others is at most `r ^ p`. -/
def State (κ p q : ℕ) (P : ℕ → ℕ → ℝ) (t : ℕ) (r : ℝ) : Prop :=
  ∃ lam : ℝ, 0 < lam ∧ (∀ k, κ ≤ k → lam ^ k ≤ P k (q * t)) ∧ P (p * t) (q * t) ≤ (1 + r ^ p) * lam ^ (p * t)

section Step

variable {κ p q t : ℕ} {P : ℕ → ℕ → ℝ}

/-- **The step.** From the width `q t` to every width `L`, `q t ≤ L ≤ 2 q t`. -/
theorem Plane.step (h : Plane κ P) (hp : 1 ≤ p) (hpq : p < q) (ht : κ ≤ t) {L : ℕ} (h1 : q * t ≤ L) (h2 : L ≤ 2 * (q * t)) {r x : ℝ} (hr : 0 ≤ r) (st : State κ p q P t r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ p) ^ (2 * q) * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) {J : Type} {z : J → ℝ} (F : Family κ (fun a => P a L) z) : ∃ i, Dominant t p x z i := by
  obtain ⟨lam, hl, low, start⟩ := st
  have hκ := h.pos
  have ht0 : t ≠ 0 := by omega
  have kp : κ ≤ p * t := ht.trans (Nat.le_mul_of_pos_left t hp)
  have kq : κ ≤ q * t := ht.trans (Nat.le_mul_of_pos_left t (by omega))
  have kL : κ ≤ L := kq.trans h1
  have LM : lam ^ L ≤ P (q * t) L := h.symm kq kL ▸ low L kL
  have hL := pow_pos hl L
  obtain ⟨J', z', F'⟩ := h.family kp
  have a1 : P (p * t) L ^ (q * t) ≤ P (p * t) (q * t) ^ L := by
    rw [h.symm kp kL, h.symm kp kq]; exact F'.pow_le hκ kq h1
  have a0 : 0 ≤ P (p * t) (q * t) := by rw [h.symm kp kq]; exact F'.value_nonneg kq
  have hrr : 1 ≤ 1 + r ^ p := by linarith [pow_nonneg hr p]
  refine exists_dominant hκ hp hpq ht F hx0 hx1 (hL.trans_le LM) (C := (1 + r ^ p) ^ (2 * q)) ?_ num
  refine le_of_pow_le_pow_left₀ ht0 (mul_nonneg (by positivity) (pow_nonneg (hL.le.trans LM) _)) ?_
  calc (P (p * t) L ^ q) ^ t = P (p * t) L ^ (q * t) := by rw [← pow_mul]
    _ ≤ P (p * t) (q * t) ^ L := a1
    _ ≤ ((1 + r ^ p) * lam ^ (p * t)) ^ L := pow_le_pow_left₀ a0 start L
    _ = (1 + r ^ p) ^ L * (lam ^ L) ^ (p * t) := by rw [mul_pow, ← pow_mul, ← pow_mul, mul_comm L]
    _ ≤ (1 + r ^ p) ^ (2 * (q * t)) * P (q * t) L ^ (p * t) :=
      mul_le_mul (pow_le_pow_right₀ hrr h2) (pow_le_pow_left₀ hL.le LM _) (by positivity) (by positivity)
    _ = ((1 + r ^ p) ^ (2 * q) * P (q * t) L ^ p) ^ t := by rw [mul_pow, ← pow_mul, ← pow_mul, mul_assoc]

/-- The largest number at the double width: the state again, with `2 t` in place of `t` and `x ^ 2` in place of `r`. -/
theorem Plane.double (h : Plane κ P) (hp : 1 ≤ p) (hpq : p < q) (ht : κ ≤ t) {r x : ℝ} (hr : 0 ≤ r) (st : State κ p q P t r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ p) ^ (2 * q) * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) : State κ p q P (2 * t) (x ^ 2) := by
  have kq : κ ≤ q * (2 * t) := by nlinarith
  obtain ⟨J, z, F⟩ := h.family kq
  have e : q * (2 * t) = 2 * (q * t) := by ring
  obtain ⟨i, D⟩ := h.step hp hpq ht (L := q * (2 * t)) (by omega) (by omega) hr st hx0 hx1 num F
  refine ⟨z i, D.pos, fun k hk => F.term_le h.pos hk i, ?_⟩
  have a := D.total (k := 2 * p) (by omega)
  rw [show 2 * p * t = p * (2 * t) by ring, pow_mul] at a
  exact (F.sum (by nlinarith)).trans_le a

/-- **The start.** The inequality on two boxes of one width gives the state. -/
theorem Plane.start (h : Plane κ P) (hp : 1 ≤ p) (hpq : p < q) (ht : κ ≤ t) (hpos : 0 < P (q * t) (q * t)) {C r : ℝ} (test : P (p * t) (q * t) ^ q ≤ C * P (q * t) (q * t) ^ p)
    (hr : 0 ≤ r) (hr1 : r < 1) (num : C * (1 + r ^ q) ^ p ≤ (1 + r ^ p) ^ q) : State κ p q P t r := by
  have kq : κ ≤ q * t := ht.trans (Nat.le_mul_of_pos_left t (by omega))
  obtain ⟨J, z, F⟩ := h.family kq
  obtain ⟨i, D⟩ := exists_dominant h.pos hp hpq ht F hr hr1 hpos test num
  exact ⟨z i, D.pos, fun k hk => F.term_le h.pos hk i, (F.sum (ht.trans (Nat.le_mul_of_pos_left t hp))).trans_le (D.total le_rfl)⟩

/-- Every width `L ≥ q m` lies between two successive doublings. -/
theorem exists_scale {q m L : ℕ} (hq : 0 < q) (hm : 0 < m) (h : q * m ≤ L) : ∃ k : ℕ, q * (2 ^ k * m) ≤ L ∧ L ≤ 2 * (q * (2 ^ k * m)) := by
  have hqm : 0 < q * m := Nat.mul_pos hq hm
  have q0 : L / (q * m) ≠ 0 := (Nat.div_pos h hqm).ne'
  refine ⟨Nat.log 2 (L / (q * m)), ?_, ?_⟩
  · have := (Nat.le_div_iff_mul_le hqm).1 (Nat.pow_log_le_self 2 q0)
    calc q * (2 ^ Nat.log 2 (L / (q * m)) * m) = 2 ^ Nat.log 2 (L / (q * m)) * (q * m) := by ring
      _ ≤ L := this
  · have := (Nat.div_lt_iff_lt_mul hqm).1 (Nat.lt_pow_succ_log_self (b := 2) (by norm_num) (L / (q * m)))
    calc L ≤ 2 ^ (Nat.log 2 (L / (q * m)) + 1) * (q * m) := this.le
      _ = 2 * (q * (2 ^ Nat.log 2 (L / (q * m)) * m)) := by ring

end Step

end TwoPhase
