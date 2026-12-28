/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# Sums of powers

The traces of the powers of a nonnegative operator whose square is trace class are a function `f k = ∑ z_j ^ k`, `k ≥ 2`, with nonnegative numbers `z_j`, `∑ z_j ^ 2 < ∞`.
This file has the inequalities between the values of such a function at different times which the one-box test needs.
All statements use natural exponents.

* `IsPowerSum.pow_le`     : `f q ^ p ≤ f p ^ q` for `2 ≤ p ≤ q`;
* `family_top`            : a bound for `f p ^ q / f q ^ p` bounds the ratio of the second largest base to the largest one (Lemma 2 (a) of the text);
* `Top.extrapolate`       : then `f b ^ Q ≤ f s ^ P * Λ ^ (b Q - s P)` with `P / Q < 1` small (Lemma 2 (b) of the text, with the last time at infinity);
* `Top.mean_extrapolate`  : the same inequality for the mean of two such functions (Lemma 3 of the text).
-/

open Filter Topology

namespace OneBox

/-- `f k = ∑ z_j ^ k` for every `k ≥ 2`, with nonnegative numbers `z_j`, `∑ z_j ^ 2 < ∞`. -/
def IsPowerSum (f : ℕ → ℝ) : Prop :=
  ∃ (J : Type) (z : J → ℝ), (∀ j, 0 ≤ z j) ∧ Summable (fun j => z j ^ 2) ∧ ∀ k, 2 ≤ k → f k = ∑' j, z j ^ k

/-! ## Families of nonnegative numbers -/

section Family

variable {J : Type*} {z : J → ℝ}

/-- An upper bound of the family by a `p`-th root of the sum of the `p`-th powers. -/
theorem exists_root (h0 : ∀ j, 0 ≤ z j) {p : ℕ} (hp : 1 ≤ p) (hs : Summable fun j => z j ^ p) : ∃ r : ℝ, 0 ≤ r ∧ r ^ p = ∑' j, z j ^ p ∧ ∀ j, z j ≤ r := by
  have hS : 0 ≤ ∑' j, z j ^ p := tsum_nonneg fun j => pow_nonneg (h0 j) _
  have hp0 : p ≠ 0 := by omega
  have hr := Real.rpow_nonneg hS ((p : ℝ)⁻¹)
  have hrp := Real.rpow_inv_natCast_pow hS hp0
  refine ⟨_, hr, hrp, fun j => le_of_pow_le_pow_left₀ hp0 hr ?_⟩
  rw [hrp]
  exact hs.le_tsum j fun i _ => pow_nonneg (h0 i) _

theorem pow_split (h0 : ∀ j, 0 ≤ z j) {p k : ℕ} (hk : p ≤ k) {r : ℝ} (hr : ∀ j, z j ≤ r) (j : J) : z j ^ k ≤ z j ^ p * r ^ (k - p) := by
  have e : z j ^ k = z j ^ p * z j ^ (k - p) := by rw [← pow_add]; congr 1; omega
  rw [e]
  exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (h0 j) (hr j) _) (pow_nonneg (h0 j) _)

theorem summable_powers (h0 : ∀ j, 0 ≤ z j) {p : ℕ} (hp : 1 ≤ p) (hs : Summable fun j => z j ^ p) {k : ℕ} (hk : p ≤ k) : Summable fun j => z j ^ k := by
  obtain ⟨r, -, -, hr⟩ := exists_root h0 hp hs
  exact Summable.of_nonneg_of_le (fun j => pow_nonneg (h0 j) _) (pow_split h0 hk hr) (hs.mul_right _)

theorem tsum_powers_le (h0 : ∀ j, 0 ≤ z j) {p q : ℕ} (hp : 1 ≤ p) (hs : Summable fun j => z j ^ p) (hpq : p ≤ q) :
    (∑' j, z j ^ q) ^ p ≤ (∑' j, z j ^ p) ^ q := by
  obtain ⟨r, hr, hrp, hz⟩ := exists_root h0 hp hs
  have hle : ∑' j, z j ^ q ≤ r ^ q := by
    have e : r ^ q = (∑' j, z j ^ p) * r ^ (q - p) := by rw [← hrp, ← pow_add]; congr 1; omega
    rw [e, ← tsum_mul_right]
    exact (summable_powers h0 hp hs hpq).tsum_le_tsum (pow_split h0 hpq hz) (hs.mul_right _)
  calc (∑' j, z j ^ q) ^ p ≤ (r ^ q) ^ p := pow_le_pow_left₀ (tsum_nonneg fun j => pow_nonneg (h0 j) _) hle p
    _ = (∑' j, z j ^ p) ^ q := by rw [← hrp, ← pow_mul, ← pow_mul, mul_comm]

/-- A family of nonnegative numbers with a summable power and a positive member has a largest member. -/
theorem exists_largest (h0 : ∀ j, 0 ≤ z j) {p : ℕ} (hp : 1 ≤ p) (hs : Summable fun j => z j ^ p) (hne : ∃ j, 0 < z j) : ∃ i, 0 < z i ∧ ∀ j, z j ≤ z i := by
  obtain ⟨j₁, h1⟩ := hne
  have hp0 : p ≠ 0 := by omega
  have hfin : {j | ¬ z j ^ p < z j₁ ^ p}.Finite := by
    have h := hs.tendsto_cofinite_zero.eventually (gt_mem_nhds (pow_pos h1 p))
    rwa [Filter.eventually_cofinite] at h
  obtain ⟨i, hi, hmax⟩ := Set.Finite.exists_maximalFor z _ hfin ⟨j₁, lt_irrefl _⟩
  have hi' : z j₁ ≤ z i := le_of_pow_le_pow_left₀ hp0 (h0 i) (not_lt.1 hi)
  refine ⟨i, h1.trans_le hi', fun j => ?_⟩
  by_cases hj : z j ^ p < z j₁ ^ p
  · exact (lt_of_pow_lt_pow_left₀ p (h0 j₁) hj).le.trans hi'
  · exact (le_total (z j) (z i)).elim id fun h => hmax hj h

end Family

/-! ## Two numbers against the two-level model -/

/-- `(1 + x ^ p) ^ q / (1 + x ^ q) ^ p` increases strictly on `[0, 1]`, for `1 ≤ p < q`. -/
theorem two_level_strict {p q : ℕ} (hp : 1 ≤ p) (hpq : p < q) {x y : ℝ} (hx : 0 ≤ x) (hxy : x < y) (hy : y ≤ 1) :
    (1 + x ^ p) ^ q * (1 + y ^ q) ^ p < (1 + y ^ p) ^ q * (1 + x ^ q) ^ p := by
  have hpos : ∀ (n : ℕ) {t : ℝ}, 0 ≤ t → 0 < 1 + t ^ n := fun n t ht => by positivity
  have hd : ∀ t : ℝ, 0 ≤ t → HasDerivAt (fun t : ℝ => (q : ℝ) * Real.log (1 + t ^ p) - (p : ℝ) * Real.log (1 + t ^ q))
      ((q : ℝ) * (((p : ℝ) * t ^ (p - 1)) / (1 + t ^ p)) - (p : ℝ) * (((q : ℝ) * t ^ (q - 1)) / (1 + t ^ q))) t := fun t ht =>
    ((((hasDerivAt_pow p t).const_add 1).log (hpos p ht).ne').const_mul _).sub
      ((((hasDerivAt_pow q t).const_add 1).log (hpos q ht).ne').const_mul _)
  have hmono : StrictMonoOn (fun t : ℝ => (q : ℝ) * Real.log (1 + t ^ p) - (p : ℝ) * Real.log (1 + t ^ q)) (Set.Icc 0 1) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc 0 1) (fun t ht => (hd t ht.1).continuousAt.continuousWithinAt) fun t ht => ?_
    rw [interior_Icc] at ht
    rw [(hd t ht.1.le).deriv]
    have a1 := hpos p ht.1.le
    have a2 := hpos q ht.1.le
    have hlt : t ^ (q - 1) < t ^ (p - 1) := pow_lt_pow_right_of_lt_one₀ ht.1 ht.2 (by omega)
    have e1 : t ^ p = t ^ (p - 1) * t := by rw [← pow_succ]; congr 1; omega
    have e2 : t ^ q = t ^ (q - 1) * t := by rw [← pow_succ]; congr 1; omega
    have hp' : (0 : ℝ) < p := by exact_mod_cast hp
    have hq' : (0 : ℝ) < q := by exact_mod_cast (by omega : 0 < q)
    have key : (q : ℝ) * (((p : ℝ) * t ^ (p - 1)) / (1 + t ^ p)) - (p : ℝ) * (((q : ℝ) * t ^ (q - 1)) / (1 + t ^ q))
        = (p : ℝ) * q * (t ^ (p - 1) - t ^ (q - 1)) / ((1 + t ^ p) * (1 + t ^ q)) := by
      field_simp
      rw [e1, e2]
      ring
    rw [key]
    have := sub_pos.2 hlt
    positivity
  have h := hmono ⟨hx, hxy.le.trans hy⟩ ⟨hx.trans hxy.le, hy⟩ hxy
  simp only at h
  have hy0 := hx.trans hxy.le
  have h' : (q : ℝ) * Real.log (1 + x ^ p) + (p : ℝ) * Real.log (1 + y ^ q) < (q : ℝ) * Real.log (1 + y ^ p) + (p : ℝ) * Real.log (1 + x ^ q) := by linarith
  rw [← Real.log_pow, ← Real.log_pow, ← Real.log_pow, ← Real.log_pow, ← Real.log_mul (pow_pos (hpos p hx) _).ne' (pow_pos (hpos q hy0) _).ne',
    ← Real.log_mul (pow_pos (hpos p hy0) _).ne' (pow_pos (hpos q hx) _).ne'] at h'
  exact (Real.log_lt_log_iff (mul_pos (pow_pos (hpos p hx) _) (pow_pos (hpos q hy0) _)) (mul_pos (pow_pos (hpos p hy0) _) (pow_pos (hpos q hx) _))).1 h'

/-- **Lemma 2 (a), on numbers.** Here `a`, `b` are the relative weights of the smaller bases at the times `p < q`. -/
theorem radius_num {p q : ℕ} (hp : 1 ≤ p) (hpq : p < q) {a b C x : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hba : b ≤ a) (hpow : b ^ p ≤ a ^ q)
    (hC : (1 + a) ^ q ≤ C * (1 + b) ^ p) (hx0 : 0 ≤ x) (hx1 : x < 1) (hx : C * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) : a ≤ x ^ p := by
  by_contra hcon
  push Not at hcon
  have hp0 : p ≠ 0 := by omega
  obtain ⟨y, hy, hyp⟩ : ∃ y : ℝ, 0 ≤ y ∧ y ^ p = a := ⟨a ^ ((p : ℝ)⁻¹), Real.rpow_nonneg ha _, Real.rpow_inv_natCast_pow ha hp0⟩
  have hxy : x < y := lt_of_pow_lt_pow_left₀ p hy (hyp ▸ hcon)
  have hC0 : 0 ≤ C := by
    by_contra h
    push Not at h
    have h1 : 0 < (1 + a) ^ q := by positivity
    have h2 : C * (1 + b) ^ p ≤ 0 := mul_nonpos_of_nonpos_of_nonneg h.le (by positivity)
    linarith
  rcases le_or_gt y 1 with h1 | h1
  · have hbq : b ≤ y ^ q := by
      refine le_of_pow_le_pow_left₀ hp0 (pow_nonneg hy _) (hpow.trans ?_)
      rw [← hyp, ← pow_mul, ← pow_mul, mul_comm]
    have s := two_level_strict hp hpq hx0 hxy h1
    have t1 : (1 + y ^ p) ^ q ≤ C * (1 + y ^ q) ^ p := by
      rw [hyp]
      exact hC.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) (by linarith) p) hC0)
    have t2 : (1 + y ^ p) ^ q * (1 + x ^ q) ^ p ≤ C * (1 + y ^ q) ^ p * (1 + x ^ q) ^ p := mul_le_mul_of_nonneg_right t1 (by positivity)
    have t3 : C * (1 + x ^ q) ^ p * (1 + y ^ q) ^ p ≤ (1 + x ^ p) ^ q * (1 + y ^ q) ^ p := mul_le_mul_of_nonneg_right hx (by positivity)
    have t4 : C * (1 + y ^ q) ^ p * (1 + x ^ q) ^ p = C * (1 + x ^ q) ^ p * (1 + y ^ q) ^ p := by ring
    linarith
  · have ha1 : 1 < a := by rw [← hyp]; exact one_lt_pow₀ h1 hp0
    have s := two_level_strict hp hpq hx0 hx1 le_rfl
    simp only [one_pow] at s
    have t1 : C * (1 + x ^ q) ^ p * (1 + 1) ^ p < (1 + 1) ^ q * (1 + x ^ q) ^ p :=
      (mul_le_mul_of_nonneg_right hx (by positivity)).trans_lt s
    have hxq : (0 : ℝ) < (1 + x ^ q) ^ p := by positivity
    have t2 : C * (1 + 1) ^ p < (1 + 1) ^ q := by nlinarith
    have t3 : (1 + a) ^ q ≤ C * (1 + a) ^ p := hC.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) (by linarith) p) hC0)
    have e : (1 + a) ^ q = (1 + a) ^ (q - p) * (1 + a) ^ p := by rw [← pow_add]; congr 1; omega
    rw [e] at t3
    have t4 : (1 + a) ^ (q - p) ≤ C := le_of_mul_le_mul_right t3 (by positivity)
    have t5 : ((1 : ℝ) + 1) ^ (q - p) ≤ (1 + a) ^ (q - p) := pow_le_pow_left₀ (by norm_num) (by linarith) _
    have t6 : ((1 : ℝ) + 1) ^ (q - p) * (1 + 1) ^ p = (1 + 1) ^ q := by rw [← pow_add]; congr 1; omega
    have t7 : ((1 : ℝ) + 1) ^ (q - p) * (1 + 1) ^ p ≤ C * (1 + 1) ^ p := mul_le_mul_of_nonneg_right (t5.trans t4) (by positivity)
    linarith

/-- **Lemma 2 (a).** If `f p ^ q ≤ C f q ^ p` and `C` is at most the value of the two-level model with the ratio `x < 1`, then the largest base is simple,
the other bases are at most `x` times the largest one, and their total weight at the time `p` is at most `x ^ p`. -/
theorem family_top {J : Type*} {z : J → ℝ} (h0 : ∀ j, 0 ≤ z j) {p q : ℕ} (hp : 1 ≤ p) (hs : Summable fun j => z j ^ p) (hpq : p < q) {C x : ℝ} (hx0 : 0 ≤ x) (hx1 : x < 1)
    (hpos : 0 < ∑' j, z j ^ q) (hC : (∑' j, z j ^ p) ^ q ≤ C * (∑' j, z j ^ q) ^ p) (hx : C * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) :
    ∃ i, 0 < z i ∧ (∀ j, j ≠ i → z j ≤ x * z i) ∧ ∑' j, z j ^ p ≤ (1 + x ^ p) * z i ^ p ∧
      ∀ k, p ≤ k → ∑' j, z j ^ k - z i ^ k ≤ (x * z i) ^ (k - p) * (∑' j, z j ^ p - z i ^ p) := by
  classical
  have hne : ∃ j, 0 < z j := by
    by_contra h
    push Not at h
    have hz : ∀ j, z j = 0 := fun j => le_antisymm (h j) (h0 j)
    simp only [hz, zero_pow (by omega : q ≠ 0), tsum_zero] at hpos
    exact lt_irrefl _ hpos
  obtain ⟨i, hi, hmax⟩ := exists_largest h0 hp hs hne
  -- the family without its largest member, divided by it
  set w : J → ℝ := fun j => if j = i then 0 else z j with hw
  have w0 : ∀ j, 0 ≤ w j := fun j => by simp only [hw]; split_ifs; exacts [le_rfl, h0 j]
  have wz : ∀ j, w j ≤ z j := fun j => by simp only [hw]; split_ifs; exacts [h0 j, le_rfl]
  have ws : Summable fun j => w j ^ p := Summable.of_nonneg_of_le (fun j => pow_nonneg (w0 j) _) (fun j => pow_le_pow_left₀ (w0 j) (wz j) p) hs
  have split : ∀ k, p ≤ k → ∑' j, z j ^ k = z i ^ k + ∑' j, w j ^ k := fun k hk => by
    rw [(summable_powers h0 hp hs hk).tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    simp only [hw]
    split_ifs
    · rw [zero_pow (by omega)]
    · rfl
  have v0 : ∀ j, 0 ≤ w j / z i := fun j => div_nonneg (w0 j) hi.le
  have vs : Summable fun j => (w j / z i) ^ p := by
    simp only [div_pow]
    exact ws.div_const _
  have v1 : ∀ j, w j / z i ≤ 1 := fun j => (div_le_one hi).2 ((wz j).trans (hmax j))
  have hsum : ∀ k, p ≤ k → ∑' j, z j ^ k = z i ^ k * (1 + ∑' j, (w j / z i) ^ k) := fun k hk => by
    rw [split k hk, mul_add, mul_one, ← tsum_mul_left]
    congr 1
    refine tsum_congr fun j => ?_
    rw [div_pow, mul_div_cancel₀ _ (pow_pos hi k).ne']
  have ha : ∑' j, (w j / z i) ^ p ≤ x ^ p := by
    refine radius_num (b := ∑' j, (w j / z i) ^ q) (C := C) hp hpq (tsum_nonneg fun j => pow_nonneg (v0 j) _) (tsum_nonneg fun j => pow_nonneg (v0 j) _) ?_
      (tsum_powers_le v0 hp vs hpq.le) ?_ hx0 hx1 hx
    · exact (summable_powers v0 hp vs hpq.le).tsum_le_tsum (fun j => pow_le_pow_of_le_one (v0 j) (v1 j) hpq.le) vs
    · rw [hsum p le_rfl, hsum q hpq.le, mul_pow, mul_pow, ← pow_mul, ← pow_mul, mul_comm q p] at hC
      refine le_of_mul_le_mul_left ?_ (pow_pos hi (p * q))
      linarith
  have hratio : ∀ j, w j ≤ x * z i := fun j => by
    have h1 : (w j / z i) ^ p ≤ x ^ p := (vs.le_tsum j fun k _ => pow_nonneg (v0 k) _).trans ha
    exact (div_le_iff₀ hi).1 (le_of_pow_le_pow_left₀ (by omega) hx0 h1)
  refine ⟨i, hi, fun j hj => ?_, ?_, fun k hk => ?_⟩
  · have := hratio j
    simpa only [hw, ite_eq_right hj] using this
  · rw [hsum p le_rfl, mul_comm]
    exact mul_le_mul_of_nonneg_right (by linarith) (pow_pos hi _).le
  · rw [split k hk, split p le_rfl, add_sub_cancel_left, add_sub_cancel_left, ← tsum_mul_left]
    refine (summable_powers w0 hp ws hk).tsum_le_tsum (fun j => ?_) (ws.mul_left _)
    have e : w j ^ k = w j ^ (k - p) * w j ^ p := by rw [← pow_add]; congr 1; omega
    rw [e]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (w0 j) (hratio j) _) (pow_nonneg (w0 j) _)

/-! ## Closure properties -/

namespace IsPowerSum

variable {f g : ℕ → ℝ}

theorem nonneg (hf : IsPowerSum f) {k : ℕ} (hk : 2 ≤ k) : 0 ≤ f k := by
  obtain ⟨J, z, h0, -, h⟩ := hf
  rw [h k hk]
  exact tsum_nonneg fun j => pow_nonneg (h0 j) _

/-- `f (m q) ^ p ≤ f (m p) ^ q` for `1 ≤ p ≤ q` and `m p ≥ 2`: inequality (5) of the text, with the exponents divided by a common factor. -/
theorem pow_le_mul (hf : IsPowerSum f) {m p q : ℕ} (hp : 1 ≤ p) (h2 : 2 ≤ m * p) (hpq : p ≤ q) : f (m * q) ^ p ≤ f (m * p) ^ q := by
  obtain ⟨J, z, h0, hs, h⟩ := hf
  rw [h _ h2, h _ (h2.trans (Nat.mul_le_mul_left m hpq))]
  have hs' : Summable fun j => (z j ^ m) ^ p := by
    simp only [← pow_mul]
    exact summable_powers h0 one_le_two hs h2
  simpa only [← pow_mul] using tsum_powers_le (z := fun j => z j ^ m) (fun j => pow_nonneg (h0 j) m) hp hs' hpq

/-- `f q ^ p ≤ f p ^ q` for `2 ≤ p ≤ q`. -/
theorem pow_le (hf : IsPowerSum f) {p q : ℕ} (hp : 2 ≤ p) (hpq : p ≤ q) : f q ^ p ≤ f p ^ q := by
  simpa only [one_mul] using hf.pow_le_mul (m := 1) (by omega : 1 ≤ p) (by omega) hpq

theorem congr (hf : IsPowerSum f) (h : ∀ k, 2 ≤ k → g k = f k) : IsPowerSum g := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  exact ⟨J, z, h0, hs, fun k hk => (h k hk).trans (hz k hk)⟩

theorem add (hf : IsPowerSum f) (hg : IsPowerSum g) : IsPowerSum fun k => f k + g k := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  obtain ⟨J', z', h0', hs', hz'⟩ := hg
  refine ⟨J ⊕ J', Sum.elim z z', fun j => ?_, ?_, fun k hk => ?_⟩
  · cases j; exacts [h0 _, h0' _]
  · exact (HasSum.sum (f := fun j => Sum.elim z z' j ^ 2) hs.hasSum hs'.hasSum).summable
  · change f k + g k = _
    rw [hz k hk, hz' k hk]
    exact (HasSum.sum (f := fun j => Sum.elim z z' j ^ k) (summable_powers h0 one_le_two hs hk).hasSum (summable_powers h0' one_le_two hs' hk).hasSum).tsum_eq.symm

/-- Multiplication by the power of a constant, i.e. a change of the zero of the energy. -/
theorem scale (hf : IsPowerSum f) {c : ℝ} (hc : 0 ≤ c) : IsPowerSum fun k => c ^ k * f k := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  refine ⟨J, fun j => c * z j, fun j => mul_nonneg hc (h0 j), ?_, fun k hk => ?_⟩
  · simp only [mul_pow]
    exact hs.mul_left _
  · simp only [mul_pow]
    rw [hz k hk, tsum_mul_left]

/-- Change of the unit of time. -/
theorem comp_mul (hf : IsPowerSum f) {m : ℕ} (hm : 1 ≤ m) : IsPowerSum fun k => f (m * k) := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  refine ⟨J, fun j => z j ^ m, fun j => pow_nonneg (h0 j) _, ?_, fun k hk => ?_⟩
  · simp only [← pow_mul]
    exact summable_powers h0 one_le_two hs (by omega)
  · simp only [← pow_mul]
    exact hz (m * k) (hk.trans (Nat.le_mul_of_pos_left k hm))

end IsPowerSum

/-! ## The largest base and the rest -/

/-- `L` is the largest base of `f`; the other bases are at most `x L`; at the time `s` their total weight is at most `x ^ s` times that of `L`. -/
structure Top (f : ℕ → ℝ) (x L : ℝ) (s : ℕ) : Prop where
  pos : 0 < L
  low : ∀ k, 2 ≤ k → L ^ k ≤ f k
  start : f s ≤ (1 + x ^ s) * L ^ s
  decay : ∀ k, s ≤ k → f k - L ^ k ≤ (x * L) ^ (k - s) * (f s - L ^ s)

theorem IsPowerSum.top {f : ℕ → ℝ} (hf : IsPowerSum f) {p q : ℕ} (hp : 2 ≤ p) (hpq : p < q) {C x : ℝ} (hx0 : 0 ≤ x) (hx1 : x < 1) (hpos : 0 < f q)
    (hC : f p ^ q ≤ C * f q ^ p) (hx : C * (1 + x ^ q) ^ p ≤ (1 + x ^ p) ^ q) : ∃ L, Top f x L p := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  rw [hz p hp, hz q (by omega)] at hC
  rw [hz q (by omega)] at hpos
  obtain ⟨i, hi, -, h2, h3⟩ := family_top h0 (by omega) (summable_powers h0 one_le_two hs hp) hpq hx0 hx1 hpos hC hx
  refine ⟨z i, hi, fun k hk => ?_, ?_, fun k hk => ?_⟩
  · rw [hz k hk]
    exact (summable_powers h0 one_le_two hs hk).le_tsum i fun j _ => pow_nonneg (h0 j) _
  · rw [hz p hp]; exact h2
  · rw [hz k (hp.trans hk), hz p hp]; exact h3 k hk

namespace Top

variable {f g : ℕ → ℝ} {x L M : ℝ} {s : ℕ}

theorem upper (h : Top f x L s) (hx : 0 ≤ x) {k : ℕ} (hk : s ≤ k) : f k ≤ (1 + x ^ k) * L ^ k := by
  have h1 := h.decay k hk
  have h2 : (x * L) ^ (k - s) * (f s - L ^ s) ≤ (x * L) ^ (k - s) * (x ^ s * L ^ s) :=
    mul_le_mul_of_nonneg_left (by linarith [h.start]) (pow_nonneg (mul_nonneg hx h.pos.le) _)
  have e : (x * L) ^ (k - s) * (x ^ s * L ^ s) = x ^ k * L ^ k := by
    rw [← mul_pow, ← pow_add, ← mul_pow]; congr 1; omega
  rw [e] at h2
  linarith

/-- **Lemma 2 (b)**, with the last time at infinity. The numbers `P`, `Q` have to satisfy the inequality for the two-level model with the ratio `x`. -/
theorem extrapolate (h : Top f x L s) (hx : 0 ≤ x) (hs : 2 ≤ s) {b P Q : ℕ} (hsb : s < b) (hP : 1 ≤ P) (hPQ : P ≤ Q)
    (hn : (1 + x ^ b) ^ Q ≤ (1 + x ^ s) ^ P) : f b ^ Q ≤ f s ^ P * L ^ (b * Q - s * P) := by
  have hL := h.pos
  have hLs := pow_pos hL s
  have hLb := pow_pos hL b
  obtain ⟨R, hR⟩ : ∃ R, R = f s / L ^ s - 1 := ⟨_, rfl⟩
  have hfs : f s = L ^ s * (1 + R) := by rw [hR]; field_simp; ring
  have hR0 : 0 ≤ R := by rw [hR, sub_nonneg, one_le_div hLs]; exact h.low s hs
  have hR1 : R ≤ x ^ s := by
    have := h.start
    rw [hfs, mul_comm] at this
    linarith [le_of_mul_le_mul_right this hLs]
  have hfb : f b ≤ L ^ b * (1 + x ^ (b - s) * R) := by
    have h1 := h.decay b hsb.le
    have e : (x * L) ^ (b - s) * (f s - L ^ s) = L ^ b * (x ^ (b - s) * R) := by
      have e' : L ^ b = L ^ (b - s) * L ^ s := by rw [← pow_add]; congr 1; omega
      rw [hfs, e', mul_pow]; ring
    rw [e] at h1
    linarith
  -- the concave power `P / Q` lies above its chord
  have key : (1 + x ^ (b - s) * R) ^ Q ≤ (1 + R) ^ P := by
    rcases hx.eq_or_lt with rfl | hx'
    · have : R = 0 := le_antisymm (by simpa [zero_pow (by omega : s ≠ 0)] using hR1) hR0
      simp [this]
    have hT : 0 < x ^ s := pow_pos hx' s
    have hQ0 : (Q : ℝ) ≠ 0 := by exact_mod_cast (by omega : Q ≠ 0)
    have hQ : (0 : ℝ) < Q := by exact_mod_cast (by omega : 0 < Q)
    have a0 : (0 : ℝ) ≤ (P : ℝ) / Q := by positivity
    have a1 : (P : ℝ) / Q ≤ 1 := (div_le_one hQ).2 (by exact_mod_cast hPQ)
    have hroot : ∀ t : ℝ, 0 ≤ t → ((1 + t) ^ ((P : ℝ) / Q)) ^ Q = (1 + t) ^ P := fun t ht => by
      rw [← Real.rpow_natCast, ← Real.rpow_mul (by linarith), div_mul_cancel₀ _ hQ0, Real.rpow_natCast]
    have hend : 1 + x ^ b ≤ (1 + x ^ s) ^ ((P : ℝ) / Q) :=
      le_of_pow_le_pow_left₀ (by omega : Q ≠ 0) (Real.rpow_nonneg (by positivity) _) (by rw [hroot _ hT.le]; exact hn)
    have hconc := (Real.concaveOn_rpow a0 a1).2 (Set.mem_Ici.2 (zero_le_one' ℝ)) (Set.mem_Ici.2 (by positivity : 0 ≤ 1 + x ^ s))
      (by rw [sub_nonneg, div_le_one hT]; exact hR1 : 0 ≤ 1 - R / x ^ s) (by positivity : 0 ≤ R / x ^ s) (by ring)
    simp only [smul_eq_mul, Real.one_rpow, mul_one] at hconc
    have e1 : 1 - R / x ^ s + R / x ^ s * (1 + x ^ s) = 1 + R := by field_simp; ring
    rw [e1] at hconc
    have e2 : x ^ (b - s) * R = R / x ^ s * x ^ b := by
      have e' : x ^ b = x ^ (b - s) * x ^ s := by rw [← pow_add]; congr 1; omega
      rw [e']; field_simp
    have h3 : 1 + x ^ (b - s) * R ≤ (1 + R) ^ ((P : ℝ) / Q) := by
      have := mul_le_mul_of_nonneg_left hend (div_nonneg hR0 hT.le)
      rw [e2]; linarith
    calc (1 + x ^ (b - s) * R) ^ Q ≤ ((1 + R) ^ ((P : ℝ) / Q)) ^ Q := pow_le_pow_left₀ (by positivity) h3 Q
      _ = (1 + R) ^ P := hroot R hR0
  have hfb0 : 0 ≤ f b := hLb.le.trans (h.low b (by omega))
  calc f b ^ Q ≤ (L ^ b * (1 + x ^ (b - s) * R)) ^ Q := pow_le_pow_left₀ hfb0 hfb Q
    _ = L ^ (b * Q) * (1 + x ^ (b - s) * R) ^ Q := by rw [mul_pow, ← pow_mul]
    _ ≤ L ^ (b * Q) * (1 + R) ^ P := mul_le_mul_of_nonneg_left key (pow_pos hL _).le
    _ = f s ^ P * L ^ (b * Q - s * P) := by
      have hle : s * P ≤ b * Q := Nat.mul_le_mul hsb.le hPQ
      have e' : L ^ (b * Q) = L ^ (s * P) * L ^ (b * Q - s * P) := by rw [← pow_add]; congr 1; omega
      rw [hfs, mul_pow, ← pow_mul, e']; ring

end Top

/-- Hölder's inequality for the mean of two numbers, with a third factor `1`. -/
theorem holder_two {a c : ℝ} (ha : 0 ≤ a) (hc : 0 ≤ c) (hac : a + c ≤ 1) {x₁ x₂ y₁ y₂ : ℝ} (hx₁ : 0 < x₁) (hx₂ : 0 < x₂) (hy₁ : 0 < y₁) (hy₂ : 0 < y₂) :
    (x₁ ^ a * y₁ ^ c + x₂ ^ a * y₂ ^ c) / 2 ≤ ((x₁ + x₂) / 2) ^ a * ((y₁ + y₂) / 2) ^ c := by
  have hX : 0 < (x₁ + x₂) / 2 := by positivity
  have hY : 0 < (y₁ + y₂) / 2 := by positivity
  have one : ∀ {x y : ℝ}, 0 < x → 0 < y →
      x ^ a * y ^ c ≤ ((x₁ + x₂) / 2) ^ a * ((y₁ + y₂) / 2) ^ c * (a * (x / ((x₁ + x₂) / 2)) + c * (y / ((y₁ + y₂) / 2)) + (1 - a - c)) := fun {x y} hx hy => by
    have h := Real.geom_mean_le_arith_mean3_weighted ha hc (by linarith : 0 ≤ 1 - a - c) (div_nonneg hx.le hX.le) (div_nonneg hy.le hY.le) zero_le_one (by ring)
    rw [Real.one_rpow, mul_one, mul_one, Real.div_rpow hx.le hX.le, Real.div_rpow hy.le hY.le] at h
    have pX := Real.rpow_pos_of_pos hX a
    have pY := Real.rpow_pos_of_pos hY c
    calc x ^ a * y ^ c = ((x₁ + x₂) / 2) ^ a * ((y₁ + y₂) / 2) ^ c * (x ^ a / ((x₁ + x₂) / 2) ^ a * (y ^ c / ((y₁ + y₂) / 2) ^ c)) := by field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left h (mul_pos pX pY).le
  have h1 := one hx₁ hy₁
  have h2 := one hx₂ hy₂
  have e : (a * (x₁ / ((x₁ + x₂) / 2)) + c * (y₁ / ((y₁ + y₂) / 2)) + (1 - a - c)) + (a * (x₂ / ((x₁ + x₂) / 2)) + c * (y₂ / ((y₁ + y₂) / 2)) + (1 - a - c)) = 2 := by
    have := hX.ne'; have := hY.ne'
    field_simp
    ring
  have h3 := add_le_add h1 h2
  rw [← mul_add, e] at h3
  linarith

/-- **Lemma 3.** The extrapolation for the mean `(f + g) / 2` of two sums of powers; the last time is now a finite time `w`. -/
theorem Top.mean_extrapolate {f g : ℕ → ℝ} {x L M : ℝ} {s : ℕ} (hf : Top f x L s) (hg : Top g x M s) (hx : 0 ≤ x) (hs : 2 ≤ s) {b w P Q : ℕ} (hsb : s < b)
    (hP : 1 ≤ P) (hPQ : P ≤ Q) (hn : (1 + x ^ b) ^ Q ≤ (1 + x ^ s) ^ P) (hw1 : 2 ≤ w) (hw : P * w + (b * Q - s * P) ≤ Q * w) :
    ((f b + g b) / 2) ^ (Q * w) ≤ ((f s + g s) / 2) ^ (P * w) * ((f w + g w) / 2) ^ (b * Q - s * P) := by
  obtain ⟨N, hN⟩ : ∃ N, N = b * Q - s * P := ⟨_, rfl⟩
  rw [← hN] at hw ⊢
  have hQw : 0 < Q * w := Nat.mul_pos (by omega) (by omega)
  have hQw' : (0 : ℝ) < ((Q * w : ℕ) : ℝ) := by exact_mod_cast hQw
  obtain ⟨a, ha⟩ : ∃ a : ℝ, a = ((P * w : ℕ) : ℝ) / ((Q * w : ℕ) : ℝ) := ⟨_, rfl⟩
  obtain ⟨c, hc⟩ : ∃ c : ℝ, c = (N : ℝ) / ((Q * w : ℕ) : ℝ) := ⟨_, rfl⟩
  have ha0 : 0 ≤ a := by rw [ha]; positivity
  have hc0 : 0 ≤ c := by rw [hc]; positivity
  have hac : a + c ≤ 1 := by rw [ha, hc, ← add_div, div_le_one hQw']; exact_mod_cast hw
  have hra : ∀ {t : ℝ}, 0 ≤ t → (t ^ a) ^ (Q * w) = t ^ (P * w) := fun {t} ht => by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht, ha, div_mul_cancel₀ _ hQw'.ne', Real.rpow_natCast]
  have hrc : ∀ {t : ℝ}, 0 ≤ t → (t ^ c) ^ (Q * w) = t ^ N := fun {t} ht => by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht, hc, div_mul_cancel₀ _ hQw'.ne', Real.rpow_natCast]
  have one : ∀ {f : ℕ → ℝ} {L : ℝ}, Top f x L s → f b ≤ f s ^ a * f w ^ c := fun {f L} h => by
    have ps : 0 ≤ f s := (pow_pos h.pos _).le.trans (h.low s hs)
    have pw : 0 ≤ f w := (pow_pos h.pos _).le.trans (h.low w hw1)
    have pb : 0 ≤ f b := (pow_pos h.pos _).le.trans (h.low b (by omega))
    refine le_of_pow_le_pow_left₀ hQw.ne' (mul_nonneg (Real.rpow_nonneg ps _) (Real.rpow_nonneg pw _)) ?_
    rw [mul_pow, hra ps, hrc pw, pow_mul, pow_mul]
    calc (f b ^ Q) ^ w ≤ (f s ^ P * L ^ N) ^ w := pow_le_pow_left₀ (pow_nonneg pb _) (hN ▸ h.extrapolate hx hs hsb hP hPQ hn) w
      _ = (f s ^ P) ^ w * (L ^ w) ^ N := by rw [mul_pow, ← pow_mul L, ← pow_mul L, mul_comm N w]
      _ ≤ (f s ^ P) ^ w * f w ^ N := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (pow_pos h.pos _).le (h.low w hw1) N) (pow_nonneg (pow_nonneg ps _) _)
  have ps : ∀ {f : ℕ → ℝ} {L : ℝ} {k : ℕ}, Top f x L s → 2 ≤ k → 0 < f k := fun h hk => (pow_pos h.pos _).trans_le (h.low _ hk)
  have h := holder_two ha0 hc0 hac (ps hf hs) (ps hg hs) (ps hf hw1) (ps hg hw1)
  have h' : (f b + g b) / 2 ≤ ((f s + g s) / 2) ^ a * ((f w + g w) / 2) ^ c := by linarith [one hf, one hg]
  have b0 : 0 ≤ (f b + g b) / 2 := by have := ps hf (by omega : 2 ≤ b); have := ps hg (by omega : 2 ≤ b); positivity
  have s0 : 0 ≤ (f s + g s) / 2 := by have := ps hf hs; have := ps hg hs; positivity
  have w0 : 0 ≤ (f w + g w) / 2 := by have := ps hf hw1; have := ps hg hw1; positivity
  calc ((f b + g b) / 2) ^ (Q * w) ≤ (((f s + g s) / 2) ^ a * ((f w + g w) / 2) ^ c) ^ (Q * w) := pow_le_pow_left₀ b0 h' _
    _ = ((f s + g s) / 2) ^ (P * w) * ((f w + g w) / 2) ^ N := by rw [mul_pow, hra s0, hrc w0]

/-- The half sum of the powers `3 / 2` of `V + e` and `V - e`, for `0 ≤ e ≤ V / 10`. -/
theorem three_halves {V e v G₁ G₂ : ℝ} (hV : 0 < V) (he : 0 ≤ e) (heV : 10 * e ≤ V) (hv : 0 ≤ v) (hvV : V ^ 3 ≤ v ^ 2) (h1 : G₁ ^ 2 ≤ (V + e) ^ 3) (h2 : G₂ ^ 2 ≤ (V - e) ^ 3) :
    (G₁ + G₂) / 2 ≤ v * (1 + 382 / 1000 * (e / V) ^ 2) := by
  obtain ⟨t, ht⟩ : ∃ t, t = e / V := ⟨_, rfl⟩
  have het : e = V * t := by rw [ht]; field_simp
  have ht0 : 0 ≤ t := by rw [ht]; positivity
  have ht1 : t ≤ 1 / 10 := by rw [ht, div_le_iff₀ hV]; linarith
  rw [← ht]
  have k1 : (1 + t) ^ 3 ≤ (1 + 3 / 2 * t + 382 / 1000 * t ^ 2) ^ 2 := by nlinarith [pow_nonneg ht0 2, pow_nonneg ht0 3, pow_nonneg ht0 4]
  have k2 : (1 - t) ^ 3 ≤ (1 - 3 / 2 * t + 382 / 1000 * t ^ 2) ^ 2 := by
    have : 0 ≤ t ^ 2 * (14 / 1000 - 146 / 1000 * t + (382 / 1000) ^ 2 * t ^ 2) := by
      refine mul_nonneg (sq_nonneg t) ?_
      nlinarith [mul_nonneg ht0 (sub_nonneg.2 ht1)]
    nlinarith [this]
  have g1 : G₁ ≤ v * (1 + 3 / 2 * t + 382 / 1000 * t ^ 2) := by
    refine le_of_pow_le_pow_left₀ two_ne_zero (mul_nonneg hv (by positivity)) ?_
    calc G₁ ^ 2 ≤ V ^ 3 * (1 + t) ^ 3 := by rw [het] at h1; linarith [h1, (by ring : (V + V * t) ^ 3 = V ^ 3 * (1 + t) ^ 3)]
      _ ≤ v ^ 2 * (1 + 3 / 2 * t + 382 / 1000 * t ^ 2) ^ 2 := mul_le_mul hvV k1 (by positivity) (sq_nonneg v)
      _ = _ := by ring
  have g2 : G₂ ≤ v * (1 - 3 / 2 * t + 382 / 1000 * t ^ 2) := by
    refine le_of_pow_le_pow_left₀ two_ne_zero (mul_nonneg hv (by nlinarith [sq_nonneg t])) ?_
    calc G₂ ^ 2 ≤ V ^ 3 * (1 - t) ^ 3 := by rw [het] at h2; linarith [h2, (by ring : (V - V * t) ^ 3 = V ^ 3 * (1 - t) ^ 3)]
      _ ≤ v ^ 2 * (1 - 3 / 2 * t + 382 / 1000 * t ^ 2) ^ 2 := mul_le_mul hvV k2 (pow_nonneg (by linarith) 3) (sq_nonneg v)
      _ = _ := by ring
  linarith

end OneBox
