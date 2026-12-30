/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

noncomputable section

namespace OneBoxTest4D

/-! ## Partition functions with twists -/

/-- The six coordinate planes `i < j` of the four axes 0, 1, 2, 3. -/
abbrev Plane := {p : Fin 4 × Fin 4 // p.1 < p.2}

/-- A twist: one element of the group `{1,-1}` for each of the six planes. Here `false` stands for `1` and `true` for `-1`. There are 64 twists. -/
abbrev Twist := Plane → Bool

/-- `(-1) ^ (h x)`. -/
def sign (h x : Bool) : ℝ := if h && x then -1 else 1

/-- The twist `κ` after a permutation `σ` of the axes: its value on the plane `{i,j}` is the value of `κ` on the plane `{σ i, σ j}`. (The last case does not occur.) -/
def permute (σ : Equiv.Perm (Fin 4)) (κ : Twist) : Twist := fun p =>
  if h : σ p.1.1 < σ p.1.2 then κ ⟨(σ p.1.1, σ p.1.2), h⟩ else if h' : σ p.1.2 < σ p.1.1 then κ ⟨(σ p.1.2, σ p.1.1), h'⟩ else false

/-- Hypothesis (S): a permutation of the axes, applied to the sides and to the twist together, does not change `Z`. Only positive even sides matter. -/
def AxisSymmetric (Z : Twist → (Fin 4 → ℕ) → ℝ) : Prop :=
  ∀ (σ : Equiv.Perm (Fin 4)) (κ : Twist) (L : Fin 4 → ℕ), (∀ i, Even (L i) ∧ 0 < L i) → Z (permute σ κ) (L ∘ σ) = Z κ L

/-- `Z κ L` is a number for each twist `κ` and each box with the sides `L 0, L 1, L 2, L 3`.

* `symmetry` is hypothesis (S).
* `transfer` is hypothesis (T), with the axis 0 as the time; by (S) this is enough. Fix the section `M 0 × M 1 × M 2` and the twists `m` of the three planes which do not contain the time.
  Then there is a transfer operator `T ≥ 0` with `Tr T² < ∞` and three commuting involutions which commute with it, and `Z` is the trace of the power `a` of `T`, times the involutions of the planes
  (time, i) in which there is a twist. This is written with common eigenvectors, numbered by `J`: `t j` is the eigenvalue of `T`, and `sign (p j i) true = ±1` is the eigenvalue of the involution `i`.
-/
structure TwistedFamily (Z : Twist → (Fin 4 → ℕ) → ℝ) : Prop where
  symmetry : AxisSymmetric Z
  transfer : ∀ (m : Twist) (M : Fin 3 → ℕ), (∀ i, Even (M i) ∧ 0 < M i) →
    ∃ (J : Type) (t : J → ℝ) (p : J → Fin 3 → Bool), (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
      ∀ a, Even a → 0 < a → ∀ κ : Twist, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
        Z κ (Fin.cons a M : Fin 4 → ℕ) = ∑' j, (∏ i : Fin 3, sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a

/-- The hypothesis of Theorem 2 of the text with the constant `A`: `Z(3n/2,2n,2n,2n)⁴ ≤ A · Z(2n,2n,2n,2n)³`, with `Z(2n,2n,2n,2n) > 0`. The text has `A = 1.011`. -/
def OneInequality (Z : (Fin 4 → ℕ) → ℝ) (n : ℕ) (A : ℝ) : Prop :=
  0 < Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧ Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ A * Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3

/-- The numbers `t j ≥ 0` are the eigenvalues, with multiplicity, of an operator `T ≥ 0` with `Tr T² < ∞`, and `f a = Tr T^a` for every positive even `a`. -/
def Traces {J : Type} (t : J → ℝ) (f : ℕ → ℝ) : Prop := (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧ ∀ a, Even a → 0 < a → f a = ∑' j, t j ^ a

/-- One eigenvalue `t i` is positive, and all the others are at most `t i · e^{-g}`. In other words `log (λ₀ / λ₁) ≥ g` for the two largest eigenvalues `λ₀ ≥ λ₁`, counted with multiplicity. -/
def Gap {J : Type} (t : J → ℝ) (g : ℝ) : Prop := ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * Real.exp (-g)

end OneBoxTest4D
