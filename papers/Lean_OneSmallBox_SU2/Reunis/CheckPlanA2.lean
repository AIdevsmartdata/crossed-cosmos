/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import CheckStatement4D

/-!
# Internal check: the target statements, copied word for word from the plan

The section below is copied from `pont/inventaire/PLAN_LEAN_2.md`, appendix A2 (28 December 2026), without any change. The two last theorems prove `Test4D` and `Test4DSansTorsion`.
This file is only for the project; a reader of the theorem needs `Statement4D.lean` alone.
-/

noncomputable section
namespace PlanLean2

def sgn (h x : Bool) : ℝ := if h && x then -1 else 1

/-! ## A2 · Tests abstraits. `Ecart t m` : une valeur domine, les autres sont plus petites d'un facteur `e^{-m}` -/
def Ecart {J : Type} (t : J → ℝ) (m : ℝ) : Prop := ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * Real.exp (-m)
/-- `t` donne les traces des puissances paires. -/
def Traces {J : Type} (t : J → ℝ) (f : ℕ → ℝ) : Prop := (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧ ∀ a, Even a → 0 < a → f a = ∑' j, t j ^ a

section D4
abbrev Plan4 := {p : Fin 4 × Fin 4 // p.1 < p.2}
abbrev Torsion4 := Plan4 → Bool
def W4 (Z : Torsion4 → (Fin 4 → ℕ) → ℝ) (L : Fin 4 → ℕ) : ℝ := (∑ κ : Torsion4, Z κ L) / 64
/-- Poids d'une unité de flux dans le plan (0,1). -/
def u4 (Z : Torsion4 → (Fin 4 → ℕ) → ℝ) (L : Fin 4 → ℕ) : ℝ := (∑ κ : Torsion4, sgn true (κ ⟨(0, 1), by decide⟩) * Z κ L) / 64
def permT (σ : Equiv.Perm (Fin 4)) (κ : Torsion4) : Torsion4 := fun p =>
  if h : σ p.1.1 < σ p.1.2 then κ ⟨(σ p.1.1, σ p.1.2), h⟩ else if h' : σ p.1.2 < σ p.1.1 then κ ⟨(σ p.1.2, σ p.1.1), h'⟩ else false
/-- (S) et (T) du texte 4D pour le centre {1,-1} ; `m` donne les torsions des plans sans l'axe 0. -/
structure Famille4 (Z : Torsion4 → (Fin 4 → ℕ) → ℝ) : Prop where
  symetrie : ∀ (σ : Equiv.Perm (Fin 4)) (κ : Torsion4) (L : Fin 4 → ℕ), (∀ i, Even (L i) ∧ 0 < L i) → Z (permT σ κ) (L ∘ σ) = Z κ L
  transfert : ∀ (m : Torsion4) (M : Fin 3 → ℕ), (∀ i, Even (M i) ∧ 0 < M i) → ∃ (J : Type) (t : J → ℝ) (p : J → Fin 3 → Bool), (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
    ∀ a, Even a → 0 < a → ∀ κ : Torsion4, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
      Z κ (Fin.cons a M : Fin 4 → ℕ) = ∑' j, (∏ i : Fin 3, sgn (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a
/-- Texte 4D, théorème 1 pour `N = 2`. -/
def Test4D : Prop :=
  ∀ Z, Famille4 Z → ∀ n : ℕ, 0 < n → 4 ∣ n → 0 < W4 Z ![2 * n, 2 * n, 2 * n, 2 * n] →
    W4 Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ (1 + 1 / 200) * W4 Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3 →
    u4 Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ≤ 1 / 64 * W4 Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] →
    ∀ M : ℕ, Even M → 8 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) → Ecart t (1 / (4 * n))
/-- Texte 4D, théorème 2 : aucune torsion, donc tout groupe compact. -/
def Test4DSansTorsion : Prop :=
  ∀ Z : (Fin 4 → ℕ) → ℝ, Famille4 (fun _ => Z) → ∀ n : ℕ, 0 < n → 4 ∣ n → 0 < Z ![2 * n, 2 * n, 2 * n, 2 * n] →
    Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ 1.011 * Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3 →
    ∀ M : ℕ, Even M → 2 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z ![a, M, M, M]) → Ecart t (1 / (7 * n))
end D4

theorem Famille4.family {Z : Torsion4 → (Fin 4 → ℕ) → ℝ} (h : Famille4 Z) : OneBoxTest4D.TwistedFamily Z := ⟨h.symetrie, h.transfert⟩

/-- The target C3 of the plan, first statement. -/
theorem test4DSansTorsion : Test4DSansTorsion := fun Z hZ n hn h4 h0 h1 => CheckStatement4D.testWithoutTwist Z hZ.family n hn h4 ⟨h0, h1⟩

/-- The target C3 of the plan, second statement. -/
theorem test4D : Test4D := fun Z hZ n hn h4 h0 h1 h2 => CheckStatement4D.test Z hZ.family n hn h4 ⟨h0, h1, h2⟩

end PlanLean2

#print axioms PlanLean2.test4DSansTorsion
#print axioms PlanLean2.test4D
