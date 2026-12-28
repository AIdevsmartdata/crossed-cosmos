/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.PowerSums

/-!
# Partition functions with twists: sectors and fluxes

`V x y z a b c` are partition functions on the periodic box `a × b × c` with three binary twists. The twist `x` is normal to the axis 0, `y` to the axis 1, `z` to the axis 2.
`flux V h₀ h₁ h₂` is the signed mean `w_h` of the eight numbers, formula (2) of the text; `sector V x h₁ h₂` is the signed mean over the twists `y`, `z` only.
With the axis 0 as the time, `sector V x h₁ h₂ a b c` is the trace of the power `a` of the transfer operator over the states of the section `b × c` with the electric fluxes `h₁`, `h₂`.

`Cells V` is what the proof uses of the hypotheses (S) and (T) of the text, for all integer sides at least 2 in the chosen unit of length: symmetry under permutations of the axes, and the sector traces
are sums of powers. If (S) and (T) hold only for even sides, the unit is two lattice steps.
-/

noncomputable section

namespace OneBox

/-- Sign of the twist `x` read by the charge `h`. -/
def sg (h x : Bool) : ℝ := if h && x then -1 else 1

/-- `w_h`, `h = (h₀, h₁, h₂)`: the signed mean of the eight partition functions, formula (2) of the text. -/
def flux (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (h₀ h₁ h₂ : Bool) (a b c : ℕ) : ℝ :=
  (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, sg h₀ x * sg h₁ y * sg h₂ z * V x y z a b c) / 8

/-- The signed mean over the two twists `y`, `z`. -/
def sector (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (x h₁ h₂ : Bool) (a b c : ℕ) : ℝ :=
  (∑ y : Bool, ∑ z : Bool, sg h₁ y * sg h₂ z * V x y z a b c) / 4

/-- The hypotheses (S) and (T), in the form used by the proof: `V` is symmetric under permutations of the axes, and in every sector the partition function is a sum of
powers, the exponent being the length of the axis 0. -/
structure Cells (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop where
  symm01 : ∀ (x y z : Bool) {a b c : ℕ}, 2 ≤ a → 2 ≤ b → 2 ≤ c → V x y z a b c = V y x z b a c
  symm12 : ∀ (x y z : Bool) {a b c : ℕ}, 2 ≤ a → 2 ≤ b → 2 ≤ c → V x y z a b c = V x z y a c b
  power : ∀ (x h₁ h₂ : Bool) {b c : ℕ}, 2 ≤ b → 2 ≤ c → IsPowerSum fun a => sector V x h₁ h₂ a b c

section Algebra

variable (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ)

theorem sector_false (h₁ h₂ : Bool) (a b c : ℕ) : sector V false h₁ h₂ a b c = flux V false h₁ h₂ a b c + flux V true h₁ h₂ a b c := by
  unfold sector flux
  simp only [Fintype.sum_bool, sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false]
  ring

theorem sector_true (h₁ h₂ : Bool) (a b c : ℕ) : sector V true h₁ h₂ a b c = flux V false h₁ h₂ a b c - flux V true h₁ h₂ a b c := by
  unfold sector flux
  simp only [Fintype.sum_bool, sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false]
  ring

/-- The partition function without twist is the sum of the four sectors. -/
theorem sum_sectors (x : Bool) (a b c : ℕ) :
    V x false false a b c = sector V x false false a b c + sector V x true false a b c + sector V x false true a b c + sector V x true true a b c := by
  unfold sector
  simp only [Fintype.sum_bool, sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false]
  ring

end Algebra

namespace Cells

variable {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V)
include h

theorem swap01 (h₀ h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : flux V h₀ h₁ h₂ a b c = flux V h₁ h₀ h₂ b a c := by
  unfold flux
  simp only [h.symm01 _ _ _ ha hb hc, Fintype.sum_bool]
  ring

theorem swap12 (h₀ h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : flux V h₀ h₁ h₂ a b c = flux V h₀ h₂ h₁ a c b := by
  unfold flux
  simp only [h.symm12 _ _ _ ha hb hc, Fintype.sum_bool]
  ring

theorem swap02 (h₀ h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : flux V h₀ h₁ h₂ a b c = flux V h₂ h₁ h₀ c b a := by
  rw [h.swap01 _ _ _ ha hb hc, h.swap12 _ _ _ hb ha hc, h.swap01 _ _ _ hb hc ha]

theorem plus (h₁ h₂ : Bool) {b c : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) : IsPowerSum fun a => flux V false h₁ h₂ a b c + flux V true h₁ h₂ a b c :=
  (h.power false h₁ h₂ hb hc).congr fun a _ => (sector_false V h₁ h₂ a b c).symm

theorem minus (h₁ h₂ : Bool) {b c : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) : IsPowerSum fun a => flux V false h₁ h₂ a b c - flux V true h₁ h₂ a b c :=
  (h.power true h₁ h₂ hb hc).congr fun a _ => (sector_true V h₁ h₂ a b c).symm

theorem twice (h₁ h₂ : Bool) {b c : ℕ} (hb : 2 ≤ b) (hc : 2 ≤ c) : IsPowerSum fun a => 2 * flux V false h₁ h₂ a b c :=
  ((h.plus h₁ h₂ hb hc).add (h.minus h₁ h₂ hb hc)).congr fun a _ => by ring

theorem nonneg (h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : 0 ≤ flux V false h₁ h₂ a b c := by
  have := (h.twice h₁ h₂ hb hc).nonneg ha
  linarith

/-- Inequality (6) of the text, with the axis 0 as the time. -/
theorem abs_le (h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : |flux V true h₁ h₂ a b c| ≤ flux V false h₁ h₂ a b c := by
  have h1 := (h.plus h₁ h₂ hb hc).nonneg ha
  have h2 := (h.minus h₁ h₂ hb hc).nonneg ha
  exact _root_.abs_le.2 ⟨by linarith, by linarith⟩

/-- One unit of flux along the axis 0 has nonnegative weight. -/
theorem nonneg_first {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) : 0 ≤ flux V true false false a b c := by
  rw [h.swap01 _ _ _ ha hb hc]
  exact h.nonneg true false hb ha hc

/-- Inequalities (7) and (8) of the text for the factor 2. -/
theorem double (h₁ h₂ : Bool) {a b c : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) :
    flux V false h₁ h₂ (2 * a) b c ≤ flux V false h₁ h₂ a b c ^ 2 + flux V true h₁ h₂ a b c ^ 2 := by
  have h1 := (h.plus h₁ h₂ hb hc).pow_le_mul (m := a) le_rfl (by omega) one_le_two
  have h2 := (h.minus h₁ h₂ hb hc).pow_le_mul (m := a) le_rfl (by omega) one_le_two
  simp only [mul_one, pow_one, mul_comm a 2] at h1 h2
  nlinarith

/-- Inequality (8) of the text for the factor `q / p`: `2 w(m q) ≤ (2 w(m p)) ^ (q / p)`. -/
theorem lengthen (h₁ h₂ : Bool) {m p q b c : ℕ} (hp : 1 ≤ p) (h2 : 2 ≤ m * p) (hpq : p ≤ q) (hb : 2 ≤ b) (hc : 2 ≤ c) :
    (2 * flux V false h₁ h₂ (m * q) b c) ^ p ≤ (2 * flux V false h₁ h₂ (m * p) b c) ^ q :=
  (h.twice h₁ h₂ hb hc).pow_le_mul hp h2 hpq

end Cells

/-! ## Change of the unit of length and of the normalisation -/

theorem Cells.unit {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) {l : ℕ} (hl : 0 < l) : Cells fun x y z a b c => V x y z (l * a) (l * b) (l * c) :=
  have two : ∀ {a : ℕ}, 2 ≤ a → 2 ≤ l * a := fun ha => ha.trans (Nat.le_mul_of_pos_left _ hl)
  { symm01 := fun x y z _ _ _ ha hb hc => h.symm01 x y z (two ha) (two hb) (two hc)
    symm12 := fun x y z _ _ _ ha hb hc => h.symm12 x y z (two ha) (two hb) (two hc)
    power := fun x h₁ h₂ _ _ hb hc => (h.power x h₁ h₂ (two hb) (two hc)).comp_mul hl }

theorem Cells.normalise {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) {s : ℝ} (hs : 0 ≤ s) : Cells fun x y z a b c => s ^ (a * b * c) * V x y z a b c where
  symm01 x y z a b c ha hb hc := by
    rw [h.symm01 x y z ha hb hc, mul_comm a b]
  symm12 x y z a b c ha hb hc := by
    rw [h.symm12 x y z ha hb hc, mul_right_comm]
  power x h₁ h₂ b c hb hc := ((h.power x h₁ h₂ hb hc).scale (pow_nonneg hs (b * c))).congr fun a _ => by
    simp only [sector, Fintype.sum_bool, ← pow_mul, show b * c * a = a * b * c by ring]
    ring

theorem flux_unit (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (l : ℕ) (h₀ h₁ h₂ : Bool) (a b c : ℕ) :
    flux (fun x y z a b c => V x y z (l * a) (l * b) (l * c)) h₀ h₁ h₂ a b c = flux V h₀ h₁ h₂ (l * a) (l * b) (l * c) := rfl

theorem flux_normalise (V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (s : ℝ) (h₀ h₁ h₂ : Bool) (a b c : ℕ) :
    flux (fun x y z a b c => s ^ (a * b * c) * V x y z a b c) h₀ h₁ h₂ a b c = s ^ (a * b * c) * flux V h₀ h₁ h₂ a b c := by
  simp only [flux, Fintype.sum_bool]
  ring

end OneBox
