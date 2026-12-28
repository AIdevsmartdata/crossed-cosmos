/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Walks on the torus, holonomies, sums over walks of fixed length.
Part 3 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.HaarParts
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
/-! ## 3. Marches -/

/-- Un pas : un axe et un signe (`true` = sens positif). -/
abbrev Pas (d : ℕ) := Fin d × Bool

section Marches
variable {N : Fin d → ℕ}

variable (N) in
def dep (a : Pas d) : Site N := if a.2 then unite N a.1 else -unite N a.1

/-- Transport le long d'un pas, équation (1). -/
def transport (U : ChampU N) (x : Site N) (a : Pas d) : SU2 :=
  if a.2 then U (x, a.1) else (U (x - unite N a.1, a.1))⁻¹

def arrivee : Site N → List (Pas d) → Site N
  | x, [] => x
  | x, a :: s => arrivee (x + dep N a) s

/-- Holonomie : produit des transports dans l'ordre de la marche. -/
def hol (U : ChampU N) : Site N → List (Pas d) → SU2
  | _, [] => 1
  | x, a :: s => transport U x a * hol U (x + dep N a) s

/-- Nombre de passages en chaque site, départ et arrivée compris. Somme = `s.length + 1`. -/
def visites : Site N → List (Pas d) → Site N → ℕ
  | x, [] => Pi.single x 1
  | x, a :: s => Pi.single x 1 + visites (x + dep N a) s

/-- `a ↦ g⁻¹ a g`. Avec `g = hol U x s` c'est `a^s` du texte. -/
def tourne (g : SU2) (a : HH) : HH := star (g : HH) * a * (g : HH)

/-- Somme sur toutes les listes de `n` pas. Par récurrence, sans ensemble fini de listes : c'est ce qui rend les récurrences directes. -/
def SL {M : Type*} [AddCommMonoid M] : ℕ → (List (Pas d) → M) → M
  | 0, F => F []
  | n + 1, F => ∑ a : Pas d, SL n fun s => F (a :: s)

/-- Boîte à outils de `SL` : linéarité, monotonie, inégalité triangulaire, `SL n (fun _ => c) = (2d)^n c`, échange avec l'intégrale. -/
theorem SL_norme {E : Type*} [NormedAddCommGroup E] (n : ℕ) (F : List (Pas d) → E) : ‖SL n F‖ ≤ SL n fun s => ‖F s‖ := by
  induction n generalizing F with
  | zero => exact le_rfl
  | succ n ih =>
    calc ‖SL (n + 1) F‖ = ‖∑ a : Pas d, SL n fun s => F (a :: s)‖ := rfl
      _ ≤ ∑ a : Pas d, ‖SL n fun s => F (a :: s)‖ := norm_sum_le _ _
      _ ≤ ∑ a : Pas d, SL n fun s => ‖F (a :: s)‖ := Finset.sum_le_sum fun a _ => ih _

theorem SL_const (n : ℕ) (c : ℝ) : SL (d := d) n (fun _ => c) = (2 * d) ^ n * c := by
  induction n with
  | zero => simp [SL]
  | succ n ih =>
    calc SL (d := d) (n + 1) (fun _ => c) = ∑ _a : Pas d, SL (d := d) n (fun _ => c) := rfl
      _ = ∑ _a : Pas d, (2 * (d : ℝ)) ^ n * c := by rw [ih]
      _ = (2 * d) ^ (n + 1) * c := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, Fintype.card_bool, nsmul_eq_mul]
        push_cast
        ring

end Marches
end Ecran
