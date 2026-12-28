/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.PowerSums

/-!
# Fluxes in the six planes (Lemma 3 of the text, for the group `{1,-1}`)

`w e₁ e₂ e₃ h₁ h₂ h₃ a b c d` is the weight `w_h` of the text on the box `a × b × c × d`: one binary flux for each plane, in the order (01), (02), (03), (12), (13), (23).
With the axis 0 as the time, `e₁ e₂ e₃` are the electric fluxes and `h₁ h₂ h₃` are the fluxes of the three planes of the section.
`tower w e₁ e₂ e₃ b c d m a` is the number `X_e^m` of the text at the time `a`: the trace over the states with the electric flux `e` in the magnetic sector `m`. It is the signed sum over `h₁ h₂ h₃`.

`Cells4 w` is all that the proof uses of the hypotheses (S) and (T): the weights are symmetric under permutations of the axes, and every tower is a sum of powers.
The two functions which occur in the proof are `W a b c d`, the weight without flux, and `U a b c d`, the weight of one unit of flux in the plane of the sides `a`, `b`; the sides `c`, `d` are outside of the plane.
-/

noncomputable section

namespace OneBox4

open OneBox

/-- Sign of the twist `x` read by the charge `h`. -/
def sg (h x : Bool) : ℝ := if h && x then -1 else 1

theorem sg_false_left (x : Bool) : sg false x = 1 := by simp [sg]
theorem sg_true_false : sg true false = 1 := by simp [sg]
theorem sg_true_true : sg true true = -1 := by simp [sg]

/-! ## Eight numbers and their signed sums -/

/-- The signed sum of eight numbers. -/
def had (y : Bool → Bool → Bool → ℝ) (m : Bool × Bool × Bool) : ℝ :=
  ∑ h₁ : Bool, ∑ h₂ : Bool, ∑ h₃ : Bool, sg h₁ m.1 * sg h₂ m.2.1 * sg h₃ m.2.2 * y h₁ h₂ h₃

section Had

variable (y : Bool → Bool → Bool → ℝ)

theorem had_sum : ∑ m, had y m = 8 * y false false false := by
  simp only [had, Fintype.sum_prod_type, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

/-- Parseval's identity. -/
theorem had_sq : ∑ m, had y m ^ 2 = 8 * ∑ h₁ : Bool, ∑ h₂ : Bool, ∑ h₃ : Bool, y h₁ h₂ h₃ ^ 2 := by
  simp only [had, Fintype.sum_prod_type, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

/-- The sum over the four sectors without twist in the last plane. -/
theorem had_half_false : ∑ m₁ : Bool, ∑ m₂ : Bool, had y (m₁, m₂, false) = 4 * (y false false false + y false false true) := by
  simp only [had, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

/-- The sum over the four sectors with a twist in the last plane. -/
theorem had_half_true : ∑ m₁ : Bool, ∑ m₂ : Bool, had y (m₁, m₂, true) = 4 * (y false false false - y false false true) := by
  simp only [had, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

theorem had_half_sq : ∑ m₁ : Bool, ∑ m₂ : Bool, had y (m₁, m₂, false) ^ 2 = 4 * ∑ h₁ : Bool, ∑ h₂ : Bool, (y h₁ h₂ false + y h₁ h₂ true) ^ 2 := by
  simp only [had, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

variable {y}

/-- If the eight signed sums are nonnegative, the first of the eight numbers is the largest one in absolute value (Lemma 3 (b)). -/
theorem abs_le_of_had_nonneg (H : ∀ m, 0 ≤ had y m) (h₁ h₂ h₃ : Bool) : |y h₁ h₂ h₃| ≤ y false false false := by
  have a1 := H (false, false, false)
  have a2 := H (false, false, true)
  have a3 := H (false, true, false)
  have a4 := H (false, true, true)
  have a5 := H (true, false, false)
  have a6 := H (true, false, true)
  have a7 := H (true, true, false)
  have a8 := H (true, true, true)
  simp only [had, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true] at a1 a2 a3 a4 a5 a6 a7 a8
  rw [abs_le]
  cases h₁ <;> cases h₂ <;> cases h₃ <;> constructor <;> linarith

/-- The seven numbers with a nontrivial index are bounded by the flux of the first plane in which they are nontrivial. -/
structure Small (y : Bool → Bool → Bool → ℝ) (u₁ u₂ u₃ : ℝ) : Prop where
  b1 : ∀ h₂ h₃, |y true h₂ h₃| ≤ u₁
  b2 : ∀ h₃, |y false true h₃| ≤ u₂
  b3 : |y false false true| ≤ u₃

/-- Lemma 4 (a): each signed sum differs from the first number by at most `V = 4 u₁ + 2 u₂ + u₃`. -/
theorem Small.dev {u₁ u₂ u₃ : ℝ} (h : Small y u₁ u₂ u₃) (m : Bool × Bool × Bool) : |had y m - y false false false| ≤ 4 * u₁ + 2 * u₂ + u₃ := by
  have a1 := abs_le.1 (h.b1 false false)
  have a2 := abs_le.1 (h.b1 false true)
  have a3 := abs_le.1 (h.b1 true false)
  have a4 := abs_le.1 (h.b1 true true)
  have a5 := abs_le.1 (h.b2 false)
  have a6 := abs_le.1 (h.b2 true)
  have a7 := abs_le.1 h.b3
  obtain ⟨m₁, m₂, m₃⟩ := m
  rw [abs_le]
  cases m₁ <;> cases m₂ <;> cases m₃ <;> simp only [had, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true] <;> constructor <;> linarith

theorem sq_le_of_abs {a u : ℝ} (h : |a| ≤ u) : a ^ 2 ≤ u ^ 2 := by
  rw [← sq_abs]
  exact pow_le_pow_left₀ (abs_nonneg a) h 2

/-- The sum of the squares, `W² + S` in the text. -/
theorem Small.sq {u₁ u₂ u₃ : ℝ} (h : Small y u₁ u₂ u₃) :
    ∑ h₁ : Bool, ∑ h₂ : Bool, ∑ h₃ : Bool, y h₁ h₂ h₃ ^ 2 ≤ y false false false ^ 2 + (4 * u₁ ^ 2 + 2 * u₂ ^ 2 + u₃ ^ 2) := by
  simp only [Fintype.sum_bool]
  linarith [sq_le_of_abs (h.b1 false false), sq_le_of_abs (h.b1 false true), sq_le_of_abs (h.b1 true false), sq_le_of_abs (h.b1 true true),
    sq_le_of_abs (h.b2 false), sq_le_of_abs (h.b2 true), sq_le_of_abs h.b3]

/-- The sum of the squares in the proof of Lemma 4 (d). -/
theorem Small.half_sq {u₁ u₂ u₃ : ℝ} (h : Small y u₁ u₂ u₃) :
    ∑ h₁ : Bool, ∑ h₂ : Bool, (y h₁ h₂ false + y h₁ h₂ true) ^ 2 ≤ (y false false false + y false false true) ^ 2 + (8 * u₁ ^ 2 + 4 * u₂ ^ 2) := by
  have two : ∀ {a b u : ℝ}, |a| ≤ u → |b| ≤ u → (a + b) ^ 2 ≤ 4 * u ^ 2 := fun {a b u} ha hb => by
    have := sq_le_of_abs ((abs_add_le a b).trans (add_le_add ha hb))
    linarith [this, (by ring : (u + u) ^ 2 = 4 * u ^ 2)]
  simp only [Fintype.sum_bool]
  linarith [two (h.b1 false false) (h.b1 false true), two (h.b1 true false) (h.b1 true true), two (h.b2 false) (h.b2 true)]

end Had

/-! ## Weights on boxes -/

/-- One binary flux for each of the planes (01), (02), (03), (12), (13), (23), and the four sides. -/
abbrev Fluxes := Bool → Bool → Bool → Bool → Bool → Bool → ℕ → ℕ → ℕ → ℕ → ℝ

/-- `X_e^m` of the text: the trace at the time `a` on the section `b × c × d` over the states with the electric flux `e` in the magnetic sector `m`. -/
def tower (w : Fluxes) (e₁ e₂ e₃ : Bool) (b c d : ℕ) (m : Bool × Bool × Bool) (a : ℕ) : ℝ := had (fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d) m

/-- The hypotheses (S) and (T), in the form used by the proof. -/
structure Cells4 (w : Fluxes) : Prop where
  swap01 : ∀ e₁ e₂ e₃ h₁ h₂ h₃ a b c d, w e₁ e₂ e₃ h₁ h₂ h₃ a b c d = w e₁ h₁ h₂ e₂ e₃ h₃ b a c d
  swap12 : ∀ e₁ e₂ e₃ h₁ h₂ h₃ a b c d, w e₁ e₂ e₃ h₁ h₂ h₃ a b c d = w e₂ e₁ e₃ h₁ h₃ h₂ a c b d
  swap23 : ∀ e₁ e₂ e₃ h₁ h₂ h₃ a b c d, w e₁ e₂ e₃ h₁ h₂ h₃ a b c d = w e₁ e₃ e₂ h₂ h₁ h₃ a b d c
  power : ∀ e₁ e₂ e₃ b c d m, IsPowerSum (tower w e₁ e₂ e₃ b c d m)

/-- The weight without flux. -/
def W (w : Fluxes) (a b c d : ℕ) : ℝ := w false false false false false false a b c d

/-- The weight of one unit of flux in the plane of the sides `a`, `b`. -/
def U (w : Fluxes) (a b c d : ℕ) : ℝ := w true false false false false false a b c d

namespace Cells4

variable {w : Fluxes} (h : Cells4 w)
include h

theorem W01 (a b c d : ℕ) : W w a b c d = W w b a c d := h.swap01 _ _ _ _ _ _ _ _ _ _
theorem W12 (a b c d : ℕ) : W w a b c d = W w a c b d := h.swap12 _ _ _ _ _ _ _ _ _ _
theorem W23 (a b c d : ℕ) : W w a b c d = W w a b d c := h.swap23 _ _ _ _ _ _ _ _ _ _
theorem U01 (a b c d : ℕ) : U w a b c d = U w b a c d := h.swap01 _ _ _ _ _ _ _ _ _ _
theorem U23 (a b c d : ℕ) : U w a b c d = U w a b d c := h.swap23 _ _ _ _ _ _ _ _ _ _

/-- Lemma 3 (b). -/
theorem abs_le_electric (e₁ e₂ e₃ h₁ h₂ h₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) : |w e₁ e₂ e₃ h₁ h₂ h₃ a b c d| ≤ w e₁ e₂ e₃ false false false a b c d :=
  abs_le_of_had_nonneg (y := fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d) (fun m => (h.power e₁ e₂ e₃ b c d m).nonneg ha) h₁ h₂ h₃

theorem electric_nonneg (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) : 0 ≤ w e₁ e₂ e₃ false false false a b c d :=
  (abs_nonneg _).trans (h.abs_le_electric e₁ e₂ e₃ false false false ha)

theorem W_nonneg {a b c d : ℕ} (ha : 2 ≤ a) : 0 ≤ W w a b c d := h.electric_nonneg _ _ _ ha
theorem U_nonneg {a b c d : ℕ} (ha : 2 ≤ a) : 0 ≤ U w a b c d := h.electric_nonneg _ _ _ ha

/-- Lemma 3 (c) for the plane (01). -/
theorem abs_le_01 (e₂ e₃ h₁ h₂ h₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) : |w true e₂ e₃ h₁ h₂ h₃ a b c d| ≤ U w a b c d := by
  refine (h.abs_le_electric true e₂ e₃ h₁ h₂ h₃ ha).trans ?_
  rw [h.swap01, h.U01]
  exact (le_abs_self _).trans (h.abs_le_electric true false false e₂ e₃ false hb)

/-- Lemma 3 (c) for the plane (02). -/
theorem abs_le_02 (e₁ e₃ h₁ h₂ h₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) (hc : 2 ≤ c) : |w e₁ true e₃ h₁ h₂ h₃ a b c d| ≤ U w a c b d := by
  rw [h.swap12]
  exact h.abs_le_01 _ _ _ _ _ ha hc

/-- Lemma 3 (c) for the plane (03). -/
theorem abs_le_03 (e₁ e₂ h₁ h₂ h₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) (hd : 2 ≤ d) : |w e₁ e₂ true h₁ h₂ h₃ a b c d| ≤ U w a d b c := by
  rw [h.swap23]
  exact h.abs_le_02 _ _ _ _ _ ha hd

/-- Lemma 3 (c) for the plane (12). -/
theorem abs_le_12 (e₁ e₂ e₃ h₂ h₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) : |w e₁ e₂ e₃ true h₂ h₃ a b c d| ≤ U w b c a d := by
  rw [h.swap01]
  exact h.abs_le_02 _ _ _ _ _ hb hc

/-- Lemma 3 (c) for the plane (13). -/
theorem abs_le_13 (e₁ e₂ e₃ h₁ h₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hd : 2 ≤ d) : |w e₁ e₂ e₃ h₁ true h₃ a b c d| ≤ U w b d a c := by
  rw [h.swap01]
  exact h.abs_le_03 _ _ _ _ _ hb hd

/-- Lemma 3 (c) for the plane (23). -/
theorem abs_le_23 (e₁ e₂ e₃ h₁ h₂ : Bool) {a b c d : ℕ} (hc : 2 ≤ c) (hd : 2 ≤ d) : |w e₁ e₂ e₃ h₁ h₂ true a b c d| ≤ U w c d a b := by
  rw [h.swap12]
  exact h.abs_le_13 _ _ _ _ _ hc hd

/-- The weights with a nontrivial flux in the section, for every electric flux. -/
theorem small (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) :
    Small (fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d) (U w b c a d) (U w b d a c) (U w c d a b) where
  b1 _ _ := h.abs_le_12 _ _ _ _ _ hb hc
  b2 _ := h.abs_le_13 _ _ _ _ _ hb hd
  b3 := h.abs_le_23 _ _ _ _ _ hc hd

/-- Lemma 4 (a), and its version for a nontrivial electric flux. -/
theorem tower_dev (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) (m : Bool × Bool × Bool) :
    |tower w e₁ e₂ e₃ b c d m a - w e₁ e₂ e₃ false false false a b c d| ≤ 4 * U w b c a d + 2 * U w b d a c + U w c d a b :=
  (h.small e₁ e₂ e₃ hb hc hd).dev m

theorem tower_le (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) (m : Bool × Bool × Bool) :
    tower w e₁ e₂ e₃ b c d m a ≤ w e₁ e₂ e₃ false false false a b c d + (4 * U w b c a d + 2 * U w b d a c + U w c d a b) := by
  linarith [(abs_le.1 (h.tower_dev e₁ e₂ e₃ (a := a) hb hc hd m)).2]

theorem le_tower (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) (m : Bool × Bool × Bool) :
    w e₁ e₂ e₃ false false false a b c d - (4 * U w b c a d + 2 * U w b d a c + U w c d a b) ≤ tower w e₁ e₂ e₃ b c d m a := by
  linarith [(abs_le.1 (h.tower_dev e₁ e₂ e₃ (a := a) hb hc hd m)).1]

/-- The other bound in Lemma 4 (c): at most eight times the electric weight. -/
theorem tower_le_eight (e₁ e₂ e₃ : Bool) {a b c d : ℕ} (ha : 2 ≤ a) (m : Bool × Bool × Bool) : tower w e₁ e₂ e₃ b c d m a ≤ 8 * w e₁ e₂ e₃ false false false a b c d := by
  have H := had_sum (fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d)
  rw [← H]
  exact Finset.single_le_sum (f := fun m => had (fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d) m) (fun m _ => (h.power e₁ e₂ e₃ b c d m).nonneg ha) (Finset.mem_univ m)

end Cells4

end OneBox4
