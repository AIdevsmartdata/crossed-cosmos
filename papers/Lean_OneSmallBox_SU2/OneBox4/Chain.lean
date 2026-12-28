/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Caps

/-!
# From the two inequalities on one box to the cube of the double side

The unit of length is `n / 2`: the first cube has the side `4` and the short box the sides `3, 4, 4, 4`. `W` is the mean of the 64 partition functions, normalised to `1` on the cube.
`U a b c d` is the weight of one unit of flux in the plane of the sides `a`, `b`; the sides `c`, `d` are outside of this plane.

This is Step 1 of the text with fewer boxes (no side `6`), for one scale only. The sections are `4 4 4`, `8 4 4`, `8 8 4`, `8 8 8`. On each section we have

* upper bounds of `W` and of the fluxes at the times 3 and 4, from the previous section, by doubling one side (`W_double`, `U_double`, `U_transverse`);
* a lower bound of `W` at the time 4, which is the value at the time 8 on the previous section (`W_longer`);
* a cap (`sum_cap` on the first section, `cap` or `sum_cap` on the second one, `cap` on the others).

On the section `8 8 8` the seven traces with electric flux are added. In the end the partition function without twist is at the time 6 at most `1 + r ^ 3` times the power of its largest base.

The proof is the same for all pairs of constants `A`, `φ` in the two hypotheses `W(3,4,4,4) ^ 4 ≤ A` and `U(3,4,4,4) ≤ φ W(3,4,4,4)`: the decimal numbers are the fields of `Numbers`, and the inequalities between
them are the fields of `Valid`. In the file `Pairs.lean` each comparison is checked by `norm_num` in rational arithmetic, for six pairs. The program `numbers.py` chose the decimals.
-/

noncomputable section

namespace OneBox4

open OneBox

/-- Two values of `W` whose sides are the same up to a permutation are equal: `simp` puts the four sides in one fixed order. -/
macro "sides" h:ident : tactic => `(tactic| simp only [Cells4.W01 $h, Cells4.W12 $h, Cells4.W23 $h])

/-- The numbers of the chain. `A`, `φ` are the constants of the hypotheses. The name `U48_34` is a bound of the flux of the plane with the sides 4, 8 on the box with the other sides 3, 4. The names `l…` are lower
bounds of `W`, the names `x…` are caps, and `α…` are the constants of the straight lines `α + 3/4 y`. -/
structure Numbers where
  (A φ : ℝ)
  -- the section 4 4 4
  (W3444 U34_44 U44_44'' α₀ U44_34'' U44_44' α₀' U44_34' U44_44 α₁ U44_34 η₀ c₀ κ₀ x444 : ℝ) (P₀ Q₀ : ℕ) (l4448 : ℝ)
  -- the section 8 4 4
  (W3448 W4448 U48_34 U38_44 U48_44 U44_48 α₂ l3448 U44_38 U34_48 η₁ c₁ κ₁ x844 : ℝ) (P₁ Q₁ : ℕ) (l4488 : ℝ)
  -- the section 8 8 4
  (W3488 U88_34 U38_48 U48_38 U88_44 U48_48 U44_88 x884 : ℝ) (P₂ Q₂ : ℕ) (l4888 : ℝ)
  -- the section 8 8 8
  (W3888 U88_38 U88_48 U48_88 x888 e4 e6 L4 L6 r : ℝ)

/-- The conditions for an exponent `P / Q` and the last time 8 in `W_longer`. -/
structure Exponent (x : ℝ) (P Q : ℕ) : Prop where
  h1 : 1 ≤ P
  h2 : P ≤ Q
  h3 : P * 8 + (4 * Q - 3 * P) ≤ Q * 8
  h4 : (1 + x ^ 4) ^ Q ≤ (1 + x ^ 3) ^ P

/-- The condition of `cap`: the formula (7) of the text. -/
def Seven (W₃ u₁ u₂ u₃ W₄ v₁ v₂ v₃ x : ℝ) : Prop :=
  0 < W₄ - (4 * v₁ + 2 * v₂ + v₃) ∧ (W₃ + (4 * u₁ + 2 * u₂ + u₃)) ^ 4 * (1 + x ^ 4) ^ 3 ≤ (W₄ - (4 * v₁ + 2 * v₂ + v₃)) ^ 3 * (1 + x ^ 3) ^ 4

/-- The condition of `sum_cap`: the formula (8) of the text. -/
def Eight (B W₄ v₁ v₂ v₃ η c κ x : ℝ) : Prop :=
  4 * v₁ + 2 * v₂ + v₃ ≤ η * W₄ ∧ η < 1 ∧ 1 / 2 + η / (1 - η) ≤ c ∧ 0 < κ ∧ κ ≤ 1 - c * (8 * (4 * v₁ ^ 2 + 2 * v₂ ^ 2 + v₃ ^ 2) / W₄ ^ 2) ∧ B * (1 + x ^ 4) ^ 3 ≤ (W₄ ^ 8 * κ) ^ 3 * (1 + x ^ 3) ^ 4

/-- The inequalities between the numbers. Each one is the last hypothesis of a rule of `Rules.lean` or `Caps.lean`, or it combines two bounds. -/
structure Valid (N : Numbers) : Prop where
  -- the section 4 4 4
  a1 : 0 ≤ N.W3444 ∧ N.A ≤ N.W3444 ^ 4
  a2 : N.φ * N.W3444 ≤ N.U34_44 ∧ 0 ≤ N.φ
  a3 : 0 ≤ N.U44_44'' ∧ N.U34_44 ^ 3 * (8 * N.U34_44) ≤ N.U44_44'' ^ 3
  a4 : 0 < 1 - 7 * N.U44_44'' ∧ (N.α₀ + 3 / 4 * (1 - 7 * N.U44_44'')) ^ 4 ≤ (1 - 7 * N.U44_44'') ^ 3 ∧ (N.α₀ + 3 / 4 * (1 + 7 * N.U44_44'')) ^ 4 ≤ (1 + 7 * N.U44_44'') ^ 3
  a5 : N.W3444 - (N.α₀ + 3 / 4 * (1 - N.U44_44'')) ≤ N.U44_34''
  a3' : 0 ≤ N.U44_44' ∧ N.U34_44 ^ 3 * (N.U34_44 + 7 * N.U44_34'') ≤ N.U44_44' ^ 3
  a4' : 0 < 1 - 7 * N.U44_44' ∧ (N.α₀' + 3 / 4 * (1 - 7 * N.U44_44')) ^ 4 ≤ (1 - 7 * N.U44_44') ^ 3 ∧ (N.α₀' + 3 / 4 * (1 + 7 * N.U44_44')) ^ 4 ≤ (1 + 7 * N.U44_44') ^ 3
  a5' : N.W3444 - (N.α₀' + 3 / 4 * (1 - N.U44_44')) ≤ N.U44_34'
  a6 : 0 ≤ N.U44_44 ∧ N.U34_44 ^ 3 * (N.U34_44 + 7 * N.U44_34') ≤ N.U44_44 ^ 3
  a7 : 0 < 1 - 7 * N.U44_44 ∧ (N.α₁ + 3 / 4 * (1 - 7 * N.U44_44)) ^ 4 ≤ (1 - 7 * N.U44_44) ^ 3 ∧ (N.α₁ + 3 / 4 * (1 + 7 * N.U44_44)) ^ 4 ≤ (1 + 7 * N.U44_44) ^ 3
  a8 : N.W3444 - (N.α₁ + 3 / 4 * (1 - N.U44_44)) ≤ N.U44_34
  a9 : Eight (N.A ^ 8) 1 N.U44_44 N.U44_44 N.U44_44 N.η₀ N.c₀ N.κ₀ N.x444
  a10 : 0 ≤ N.x444 ∧ N.x444 < 1
  a11 : Exponent N.x444 N.P₀ N.Q₀
  a12 : N.W3444 ^ (N.P₀ * 8) * N.l4448 ^ (4 * N.Q₀ - 3 * N.P₀) ≤ 1 ^ (N.Q₀ * 8)
  -- the section 8 4 4
  b1 : N.W3444 ^ 2 + (4 * N.U44_34 ^ 2 + 2 * N.U34_44 ^ 2 + N.U34_44 ^ 2) ≤ N.W3448
  b2 : 1 ^ 2 + (4 * N.U44_44 ^ 2 + 2 * N.U44_44 ^ 2 + N.U44_44 ^ 2) ≤ N.W4448
  b3 : N.U44_34 * (N.U44_34 + (4 * N.U44_34 + 2 * N.U34_44 + N.U34_44)) ≤ N.U48_34
  b4 : N.U34_44 * (N.U34_44 + (4 * N.U44_34 + 2 * N.U34_44 + N.U34_44)) ≤ N.U38_44
  b5 : N.U44_44 * (N.U44_44 + (4 * N.U44_44 + 2 * N.U44_44 + N.U44_44)) ≤ N.U48_44
  b6 : (1 + N.U44_44) ^ 2 + (8 * N.U44_44 ^ 2 + 4 * N.U44_44 ^ 2) - N.l4448 ≤ N.U44_48
  b7 : 0 < N.l4448 - (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)
  b8 : (N.α₂ + 3 / 4 * (N.l4448 - (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48))) ^ 4 ≤ (N.l4448 - (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)) ^ 3
  b9 : (N.α₂ + 3 / 4 * (N.W4448 + (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48))) ^ 4 ≤ (N.W4448 + (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)) ^ 3
  b10 : N.l3448 ≤ N.α₂ + 3 / 4 * N.l4448
  b11 : N.W3448 - (N.α₂ + 3 / 4 * (N.l4448 - N.U44_48)) ≤ N.U44_38
  b12 : (N.W3444 + N.U34_44) ^ 2 + (8 * N.U44_34 ^ 2 + 4 * N.U34_44 ^ 2) - N.l3448 ≤ N.U34_48
  b13 : Seven N.W3448 N.U48_34 N.U48_34 N.U44_38 N.l4448 N.U48_44 N.U48_44 N.U44_48 N.x844 ∨ Eight (N.W3448 ^ 32) N.l4448 N.U48_44 N.U48_44 N.U44_48 N.η₁ N.c₁ N.κ₁ N.x844
  b14 : 0 ≤ N.x844 ∧ N.x844 < 1
  b15 : Exponent N.x844 N.P₁ N.Q₁
  b16 : N.W3448 ^ (N.P₁ * 8) * N.l4488 ^ (4 * N.Q₁ - 3 * N.P₁) ≤ N.l4448 ^ (N.Q₁ * 8) ∧ 0 < N.l4448
  -- the section 8 8 4
  c1 : N.W3448 ^ 2 + (4 * N.U48_34 ^ 2 + 2 * N.U38_44 ^ 2 + N.U34_48 ^ 2) ≤ N.W3488
  c2 : N.U48_34 * (N.U48_34 + (4 * N.U48_34 + 2 * N.U38_44 + N.U34_48)) ≤ N.U88_34
  c3 : N.U34_48 * (N.U34_48 + (4 * N.U48_34 + 2 * N.U38_44 + N.U34_48)) ≤ N.U38_48
  c4 : N.U44_38 * (N.U44_38 + (4 * N.U48_34 + 2 * N.U38_44 + N.U34_48)) ≤ N.U48_38
  c5 : N.U48_44 * (N.U48_44 + (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)) ≤ N.U88_44
  c6 : N.U44_48 * (N.U44_48 + (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)) ≤ N.U48_48
  c7 : (N.W4448 + N.U44_48) ^ 2 + (8 * N.U48_44 ^ 2 + 4 * N.U48_44 ^ 2) - N.l4488 ≤ N.U44_88
  c8 : Seven N.W3488 N.U88_34 N.U48_38 N.U48_38 N.l4488 N.U88_44 N.U48_48 N.U48_48 N.x884
  c9 : 0 ≤ N.x884 ∧ N.x884 < 1
  c10 : Exponent N.x884 N.P₂ N.Q₂
  c11 : N.W3488 ^ (N.P₂ * 8) * N.l4888 ^ (4 * N.Q₂ - 3 * N.P₂) ≤ N.l4488 ^ (N.Q₂ * 8) ∧ 0 < N.l4488
  -- the section 8 8 8
  d1 : N.W3488 ^ 2 + (4 * N.U88_34 ^ 2 + 2 * N.U38_48 ^ 2 + N.U38_48 ^ 2) ≤ N.W3888
  d2 : N.U48_38 * (N.U48_38 + (4 * N.U88_34 + 2 * N.U38_48 + N.U38_48)) ≤ N.U88_38
  d3 : N.U48_48 * (N.U48_48 + (4 * N.U88_44 + 2 * N.U48_48 + N.U48_48)) ≤ N.U88_48
  d4 : N.U44_88 * (N.U44_88 + (4 * N.U88_44 + 2 * N.U48_48 + N.U48_48)) ≤ N.U48_88
  d5 : Seven N.W3888 N.U88_38 N.U88_38 N.U88_38 N.l4888 N.U88_48 N.U88_48 N.U88_48 N.x888
  d6 : 0 ≤ N.x888 ∧ N.x888 < 1
  -- the trace without twist
  e1 : N.U48_88 + (4 * N.U88_48 + 2 * N.U88_48 + N.U88_48) ≤ N.e4
  e2 : 0 ≤ N.e6 ∧ N.e4 ^ 3 ≤ N.e6 ^ 2
  e3 : N.L4 * (1 + N.x888 ^ 4) ≤ N.l4888 - (4 * N.U88_48 + 2 * N.U88_48 + N.U88_48) ∧ 0 ≤ N.L4
  e4 : N.L6 ^ 2 ≤ N.L4 ^ 3 ∧ 0 < N.L6
  e5 : N.x888 ^ 6 + 7 * N.e6 / N.L6 ≤ N.r ^ 3 ∧ 0 ≤ N.r

section Chain

variable {w : Fluxes} {N : Numbers}

/-! ### The section `4 4 4` -/

/-- What is proved on the first cube. -/
structure Stage444 (w : Fluxes) (N : Numbers) : Prop where
  W3444 : W w 3 4 4 4 ≤ N.W3444
  U34_44 : U w 3 4 4 4 ≤ N.U34_44
  U44_44 : U w 4 4 4 4 ≤ N.U44_44
  U44_34 : U w 4 4 3 4 ≤ N.U44_34
  l4448 : N.l4448 ≤ W w 8 4 4 4

theorem stage444 (h : Cells4 w) (V : Valid N) (h1 : W w 4 4 4 4 = 1) (h2 : W w 3 4 4 4 ^ 4 ≤ N.A) (h3 : U w 3 4 4 4 ≤ N.φ * W w 3 4 4 4) : Stage444 w N := by
  have W3 : W w 3 4 4 4 ≤ N.W3444 := le_of_pow_le_pow_left₀ four_ne_zero V.a1.1 (h2.trans V.a1.2)
  have q : U w 3 4 4 4 ≤ N.U34_44 := (h3.trans (mul_le_mul_of_nonneg_left W3 V.a2.2)).trans V.a2.1
  -- from a bound `Q'` of the fluxes on the cube to a bound `t'` of the fluxes at the time 3 in the planes of the section
  have back : ∀ {Q' a' t' : ℝ}, U w 4 4 4 4 ≤ Q' → 0 < 1 - 7 * Q' ∧ (a' + 3 / 4 * (1 - 7 * Q')) ^ 4 ≤ (1 - 7 * Q') ^ 3 ∧ (a' + 3 / 4 * (1 + 7 * Q')) ^ 4 ≤ (1 + 7 * Q') ^ 3 →
      N.W3444 - (a' + 3 / 4 * (1 - Q')) ≤ t' → U w 4 4 3 4 ≤ t' := fun {Q' a' t'} hQ c ht => by
    have T := h.tower_chord (b := 4) (c := 4) (d := 4) (lo := 1 - 7 * Q') (hi := 1 + 7 * Q') (α := a') (β := 3 / 4) hQ hQ hQ c.1 (by rw [h1]; linarith) (by rw [h1]; linarith)
      c.2.1 c.2.2 (by norm_num) (by norm_num) (by norm_num)
    have := h.U_chord T
    rw [h1] at this
    linarith
  -- and back to a better bound on the cube
  have forth : ∀ {Q' t' : ℝ}, U w 4 4 3 4 ≤ t' → 0 ≤ Q' ∧ N.U34_44 ^ 3 * (N.U34_44 + 7 * t') ≤ Q' ^ 3 → U w 4 4 4 4 ≤ Q' := fun {Q' t'} ht c =>
    h.U_lengthen q (B := N.U34_44 + 7 * t') (fun m => (h.tower_le true false false (by norm_num) (by norm_num) (by norm_num) m).trans (by unfold U at *; linarith)) c.1 c.2
  -- three passages
  have Q₀ : U w 4 4 4 4 ≤ N.U44_44'' := h.U_lengthen q (B := 8 * N.U34_44) (fun m => (h.tower_le_eight true false false (by norm_num) m).trans (by unfold U at q; linarith)) V.a3.1 V.a3.2
  have t₀ := back Q₀ V.a4 V.a5
  have Q₁ := forth t₀ V.a3'
  have t₁ := back Q₁ V.a4' V.a5'
  have Q := forth t₁ V.a6
  have t := back Q V.a7 V.a8
  obtain ⟨k1, k2, k3, k4, k5, k6⟩ := V.a9
  have B : W w 3 4 4 4 ^ 32 ≤ N.A ^ 8 := by
    have W0 : 0 ≤ W w 3 4 4 4 := h.W_nonneg (by norm_num)
    calc W w 3 4 4 4 ^ 32 = (W w 3 4 4 4 ^ 4) ^ 8 := by ring
      _ ≤ N.A ^ 8 := pow_le_pow_left₀ (by positivity) h2 8
  have K : Caps w 4 4 4 N.x444 := h.sum_cap B h1.ge one_pos Q Q Q k1 k2 k3 k4 k5 V.a10.1 V.a10.2 k6
  exact ⟨W3, q, Q, t, h.W_longer K V.a10.1 W3 h1.ge one_pos N.P₀ N.Q₀ (k := 8) V.a11.h4 V.a12 V.a11.h1 V.a11.h2 (by norm_num) V.a11.h3⟩

/-! ### The section `8 4 4` -/

/-- What is proved on the section `8 4 4`. -/
structure Stage844 (w : Fluxes) (N : Numbers) : Prop where
  W3448 : W w 3 4 4 8 ≤ N.W3448
  W4448 : W w 4 4 4 8 ≤ N.W4448
  U48_34 : U w 4 8 3 4 ≤ N.U48_34
  U38_44 : U w 3 8 4 4 ≤ N.U38_44
  U34_48 : U w 3 4 4 8 ≤ N.U34_48
  U44_38 : U w 4 4 3 8 ≤ N.U44_38
  U48_44 : U w 4 8 4 4 ≤ N.U48_44
  U44_48 : U w 4 4 4 8 ≤ N.U44_48
  l4488 : N.l4488 ≤ W w 8 8 4 4

theorem stage844 (h : Cells4 w) (V : Valid N) (h1 : W w 4 4 4 4 = 1) (s : Stage444 w N) : Stage844 w N := by
  obtain ⟨W3444, q, Q, t, l4⟩ := s
  have W3444' : W w 4 4 3 4 ≤ N.W3444 := (by sides h : W w 4 4 3 4 = W w 3 4 4 4) ▸ W3444
  have l4' : N.l4448 ≤ W w 4 4 4 8 := (by sides h : W w 4 4 4 8 = W w 8 4 4 4) ▸ l4
  have W3448 : W w 4 4 3 8 ≤ N.W3448 := h.W_double (a := 4) (b := 4) (c := 4) (d := 3) W3444' (h.u01 t) (h.u10 q) (h.u10 q) V.b1
  have W4448 : W w 4 4 4 8 ≤ N.W4448 := h.W_double (a := 4) h1.le Q Q Q V.b2
  have U48_34 : U w 4 8 4 3 ≤ N.U48_34 := h.U_double (a := 4) (b := 4) (c := 4) (d := 3) (h.u01 t) (h.u01 t) (h.u10 q) (h.u10 q) V.b3
  have U38_44 : U w 3 8 4 4 ≤ N.U38_44 := h.U_double'' (a := 4) (b := 4) (c := 4) (d := 3) q (h.u01 t) (h.u10 q) (h.u10 q) V.b4
  have U48_44 : U w 4 8 4 4 ≤ N.U48_44 := h.U_double (a := 4) Q Q Q Q V.b5
  have U44_48 : U w 4 4 4 8 ≤ N.U44_48 := h.U_transverse (a := 4) h1.le l4' Q Q Q V.b6
  -- from the time 4 back to the time 3
  have e3 : W w 3 8 4 4 = W w 4 4 3 8 := by sides h
  have e4 : W w 4 8 4 4 = W w 4 4 4 8 := by sides h
  have T := h.tower_chord (b := 8) (c := 4) (d := 4) (α := N.α₂) (β := 3 / 4) (lo := N.l4448 - (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48)) (hi := N.W4448 + (4 * N.U48_44 + 2 * N.U48_44 + N.U44_48))
    (h.u10 U48_44) (h.u10 U48_44) U44_48 V.b7 (by rw [e4]; linarith) (by rw [e4]; linarith) V.b8 V.b9 (by norm_num) (by norm_num) (by norm_num)
  have l3 : N.l3448 ≤ W w 4 4 3 8 := by
    have := Cells4.W_chord T
    rw [e3, e4] at this
    linarith [V.b10]
  have U44_38 : U w 4 4 3 8 ≤ N.U44_38 := by
    have := h.U_chord T
    rw [e3, e4] at this
    linarith [V.b11]
  have U34_48 : U w 4 3 4 8 ≤ N.U34_48 := h.U_transverse (a := 4) (b := 4) (c := 4) (d := 3) W3444' l3 (h.u10 q) (h.u01 t) (h.u10 q) V.b12
  have l0 : 0 < N.l4448 := V.b16.2
  have K : Caps w 8 4 4 N.x844 := by
    rcases V.b13 with ⟨k1, k2⟩ | ⟨k1, k2, k3, k4, k5, k6⟩
    · exact h.cap (e3 ▸ W3448) (h.u11 U48_34) (h.u11 U48_34) U44_38 (e4 ▸ l4') (h.u10 U48_44) (h.u10 U48_44) U44_48 k1 V.b14.1 V.b14.2 k2
    · exact h.sum_cap (pow_le_pow_left₀ (h.W_nonneg (by norm_num)) (e3 ▸ W3448) 32) (e4 ▸ l4') l0 (h.u10 U48_44) (h.u10 U48_44) U44_48 k1 k2 k3 k4 k5 V.b14.1 V.b14.2 k6
  exact ⟨(by sides h : W w 4 4 3 8 = W w 3 4 4 8) ▸ W3448, W4448, h.u01 U48_34, U38_44, h.u10 U34_48, U44_38, U48_44, U44_48,
    h.W_longer K V.b14.1 (e3 ▸ W3448) (e4 ▸ l4') l0 N.P₁ N.Q₁ (k := 8) V.b15.h4 V.b16.1 V.b15.h1 V.b15.h2 (by norm_num) V.b15.h3⟩

/-! ### The section `8 8 4` -/

/-- What is proved on the section `8 8 4`. -/
structure Stage884 (w : Fluxes) (N : Numbers) : Prop where
  W3488 : W w 3 4 8 8 ≤ N.W3488
  U88_34 : U w 8 8 3 4 ≤ N.U88_34
  U38_48 : U w 3 8 4 8 ≤ N.U38_48
  U48_38 : U w 4 8 3 8 ≤ N.U48_38
  U88_44 : U w 8 8 4 4 ≤ N.U88_44
  U48_48 : U w 4 8 4 8 ≤ N.U48_48
  U44_88 : U w 4 4 8 8 ≤ N.U44_88
  l4888 : N.l4888 ≤ W w 8 8 8 4

theorem stage884 (h : Cells4 w) (V : Valid N) (s : Stage844 w N) : Stage884 w N := by
  obtain ⟨W3448, W4448, U48_34, U38_44, U34_48, U44_38, U48_44, U44_48, l4⟩ := s
  have W3448' : W w 8 4 3 4 ≤ N.W3448 := (by sides h : W w 8 4 3 4 = W w 3 4 4 8) ▸ W3448
  have W4448' : W w 8 4 4 4 ≤ N.W4448 := (by sides h : W w 8 4 4 4 = W w 4 4 4 8) ▸ W4448
  have l4' : N.l4488 ≤ W w 8 4 4 8 := (by sides h : W w 8 4 4 8 = W w 8 8 4 4) ▸ l4
  have W3488 : W w 8 4 3 8 ≤ N.W3488 := h.W_double (a := 4) (b := 8) (c := 4) (d := 3) W3448' (h.u11 U48_34) (h.u11 U38_44) (h.u10 U34_48) V.c1
  have U88_34 : U w 8 8 4 3 ≤ N.U88_34 := h.U_double (a := 4) (b := 8) (c := 4) (d := 3) (h.u11 U48_34) (h.u11 U48_34) (h.u11 U38_44) (h.u10 U34_48) V.c2
  have U38_48 : U w 3 8 8 4 ≤ N.U38_48 := h.U_double'' (a := 4) (b := 8) (c := 4) (d := 3) (h.u01 U34_48) (h.u11 U48_34) (h.u11 U38_44) (h.u10 U34_48) V.c3
  have U48_38 : U w 4 8 8 3 ≤ N.U48_38 := h.U_double' (a := 4) (b := 8) (c := 4) (d := 3) (h.u01 U44_38) (h.u11 U48_34) (h.u11 U38_44) (h.u10 U34_48) V.c4
  have U88_44 : U w 8 8 4 4 ≤ N.U88_44 := h.U_double (a := 4) (b := 8) (c := 4) (d := 4) (h.u10 U48_44) (h.u10 U48_44) (h.u10 U48_44) U44_48 V.c5
  have U48_48 : U w 4 8 8 4 ≤ N.U48_48 := h.U_double' (a := 4) (b := 8) (c := 4) (d := 4) (h.u01 U44_48) (h.u10 U48_44) (h.u10 U48_44) U44_48 V.c6
  have U44_88 : U w 4 4 8 8 ≤ N.U44_88 := h.U_transverse (a := 4) (b := 8) (c := 4) (d := 4) W4448' l4' (h.u01 U44_48) (h.u10 U48_44) (h.u10 U48_44) V.c7
  have e3 : W w 3 8 8 4 = W w 8 4 3 8 := by sides h
  have e4 : W w 4 8 8 4 = W w 8 4 4 8 := by sides h
  have K : Caps w 8 8 4 N.x884 := h.cap (e3 ▸ W3488) (h.u01 U88_34) (h.u11 U48_38) (h.u11 U48_38) (e4 ▸ l4') U88_44 (h.u11 U48_48) (h.u11 U48_48) V.c8.1 V.c9.1 V.c9.2 V.c8.2
  exact ⟨(by sides h : W w 8 4 3 8 = W w 3 4 8 8) ▸ W3488, h.u01 U88_34, h.u01 U38_48, h.u01 U48_38, U88_44, h.u01 U48_48, U44_88,
    h.W_longer K V.c9.1 (e3 ▸ W3488) (e4 ▸ l4') V.c11.2 N.P₂ N.Q₂ (k := 8) V.c10.h4 V.c11.1 V.c10.h1 V.c10.h2 (by norm_num) V.c10.h3⟩

/-! ### The section `8 8 8` -/

/-- What is proved on the section `8 8 8`. -/
structure Stage888 (w : Fluxes) (N : Numbers) : Prop where
  l4888 : N.l4888 ≤ W w 4 8 8 8
  U88_48 : U w 8 8 4 8 ≤ N.U88_48
  U48_88 : U w 4 8 8 8 ≤ N.U48_88
  K : Caps w 8 8 8 N.x888

theorem stage888 (h : Cells4 w) (V : Valid N) (s : Stage884 w N) : Stage888 w N := by
  obtain ⟨W3488, U88_34, U38_48, U48_38, U88_44, U48_48, U44_88, l4⟩ := s
  have W3488' : W w 8 8 3 4 ≤ N.W3488 := (by sides h : W w 8 8 3 4 = W w 3 4 8 8) ▸ W3488
  have l4' : N.l4888 ≤ W w 4 8 8 8 := (by sides h : W w 4 8 8 8 = W w 8 8 8 4) ▸ l4
  have W3888 : W w 8 8 3 8 ≤ N.W3888 := h.W_double (a := 4) (b := 8) (c := 8) (d := 3) W3488' (h.u01 U88_34) (h.u10 U38_48) (h.u10 U38_48) V.d1
  have U88_38 : U w 8 8 8 3 ≤ N.U88_38 := h.U_double (a := 4) (b := 8) (c := 8) (d := 3) (h.u11 U48_38) (h.u01 U88_34) (h.u10 U38_48) (h.u10 U38_48) V.d2
  have U88_48 : U w 8 8 8 4 ≤ N.U88_48 := h.U_double (a := 4) (b := 8) (c := 8) (d := 4) (h.u11 U48_48) U88_44 (h.u10 U48_48) (h.u10 U48_48) V.d3
  have U48_88 : U w 4 8 8 8 ≤ N.U48_88 := h.U_double'' (a := 4) (b := 8) (c := 8) (d := 4) U44_88 U88_44 (h.u10 U48_48) (h.u10 U48_48) V.d4
  have e3 : W w 3 8 8 8 = W w 8 8 3 8 := by sides h
  exact ⟨l4', h.u01 U88_48, U48_88, h.cap (e3 ▸ W3888) (h.u01 U88_38) (h.u01 U88_38) (h.u01 U88_38) l4' (h.u01 U88_48) (h.u01 U88_48) (h.u01 U88_48) V.d5.1 V.d6.1 V.d6.2 V.d5.2⟩

/-! ### The partition function without twist -/

/-- The partition function without twist: the sum over the eight electric fluxes, in the magnetic sector without twist. -/
def total (w : Fluxes) (a b c d : ℕ) : ℝ := ∑ e₁ : Bool, ∑ e₂ : Bool, ∑ e₃ : Bool, tower w e₁ e₂ e₃ b c d (false, false, false) a

/-- **One scale of the proof.** On the section `8 × 8 × 8` the partition function without twist is close to the power of its largest base at the time `6`. -/
theorem chain (h : Cells4 w) (V : Valid N) (h1 : W w 4 4 4 4 = 1) (h2 : W w 3 4 4 4 ^ 4 ≤ N.A) (h3 : U w 3 4 4 4 ≤ N.φ * W w 3 4 4 4) :
    ∃ L : ℝ, 0 < L ∧ (∀ k, 2 ≤ k → L ^ k ≤ total w k 8 8 8) ∧ total w 6 8 8 8 ≤ (1 + N.r ^ 3) * L ^ 6 := by
  have s4 := stage444 h V h1 h2 h3
  obtain ⟨l4, U88_48, U48_88, K⟩ := stage888 h V (stage884 h V (stage844 h V h1 s4))
  obtain ⟨L, T⟩ := K (false, false, false)
  have hL := T.pos
  have x0 := V.d6.1
  -- the largest base
  have a4 := T.upper x0 (k := 4) (by norm_num)
  have a6 := T.upper x0 (k := 6) (by norm_num)
  have b4 := h.le_tower false false false (a := 4) (b := 8) (c := 8) (d := 8) (by norm_num) (by norm_num) (by norm_num) (false, false, false)
  have L4 : N.L4 ≤ L ^ 4 := by
    unfold W at l4
    have : N.L4 * (1 + N.x888 ^ 4) ≤ L ^ 4 * (1 + N.x888 ^ 4) := by linarith [V.e3.1]
    exact le_of_mul_le_mul_right this (by positivity)
  have L6 : N.L6 ≤ L ^ 6 := by
    refine le_of_pow_le_pow_left₀ two_ne_zero (pow_pos hL 6).le ?_
    calc N.L6 ^ 2 ≤ N.L4 ^ 3 := V.e4.1
      _ ≤ (L ^ 4) ^ 3 := pow_le_pow_left₀ V.e3.2 L4 3
      _ = (L ^ 6) ^ 2 := by ring
  -- the seven traces with electric flux
  have E : ∀ e₁ e₂ e₃ : Bool, w e₁ e₂ e₃ false false false 4 8 8 8 ≤ U w 4 8 8 8 → tower w e₁ e₂ e₃ 8 8 8 (false, false, false) 6 ≤ N.e6 := fun e₁ e₂ e₃ he => by
    have c1 := h.tower_le e₁ e₂ e₃ (a := 4) (b := 8) (c := 8) (d := 8) (by norm_num) (by norm_num) (by norm_num) (false, false, false)
    have c2 : tower w e₁ e₂ e₃ 8 8 8 (false, false, false) 4 ≤ N.e4 := by linarith [V.e1]
    have c3 := (h.power e₁ e₂ e₃ 8 8 8 (false, false, false)).pow_le_mul (m := 2) (p := 2) (q := 3) (by norm_num) (by norm_num) (by norm_num)
    norm_num at c3
    exact le_of_pow_le_pow_left₀ two_ne_zero V.e2.1 (c3.trans ((pow_le_pow_left₀ (h.tower_nonneg e₁ e₂ e₃ 8 8 8 _ (by norm_num)) c2 3).trans V.e2.2))
  have E1 : ∀ e₂ e₃ : Bool, tower w true e₂ e₃ 8 8 8 (false, false, false) 6 ≤ N.e6 := fun e₂ e₃ => E _ _ _ ((le_abs_self _).trans (h.abs_le_01 _ _ _ _ _ (by norm_num) (by norm_num)))
  have E2 : ∀ e₁ e₃ : Bool, tower w e₁ true e₃ 8 8 8 (false, false, false) 6 ≤ N.e6 := fun e₁ e₃ => E _ _ _ ((le_abs_self _).trans (h.abs_le_02 _ _ _ _ _ (by norm_num) (by norm_num)))
  have E3 : ∀ e₁ e₂ : Bool, tower w e₁ e₂ true 8 8 8 (false, false, false) 6 ≤ N.e6 := fun e₁ e₂ => E _ _ _ ((le_abs_self _).trans (h.abs_le_03 _ _ _ _ _ (by norm_num) (by norm_num)))
  refine ⟨L, hL, fun k hk => ?_, ?_⟩
  · have n : ∀ e₁ e₂ e₃ : Bool, 0 ≤ tower w e₁ e₂ e₃ 8 8 8 (false, false, false) k := fun e₁ e₂ e₃ => h.tower_nonneg _ _ _ _ _ _ _ hk
    have := T.low k hk
    simp only [total, Fintype.sum_bool]
    linarith [n true true true, n true true false, n true false true, n true false false, n false true true, n false true false, n false false true]
  · simp only [total, Fintype.sum_bool]
    have n2 := mul_le_mul_of_nonneg_right V.e5.1 (pow_pos hL 6).le
    have n3 : 7 * N.e6 ≤ 7 * N.e6 / N.L6 * L ^ 6 := by
      rw [div_mul_eq_mul_div, le_div_iff₀ V.e4.2]
      exact mul_le_mul_of_nonneg_left L6 (by linarith [V.e2.1])
    linarith [E1 true true, E1 true false, E1 false true, E1 false false, E2 false true, E2 false false, E3 false false]

end Chain

end OneBox4
