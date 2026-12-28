/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Transfer operator: slices of the torus, its kernel, time reflection, polynomials. Definitions.
Part 11 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Proposition
/-! # Transfert (théorème 1.1 du texte, seconde moitié) : définitions

Rien n'est démontré ici, sauf des continuités. Le tore est lu tranche par tranche le long d'un axe `j` quelconque : les côtés transverses sont `N ∘ j.succAbove`. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

section Tranches
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-- Une tranche : le tore transverse de côtés `N`, liens et sites. La dimension d'espace est `d + 1`. -/
abbrev Tranche (N : Fin d → ℕ) := ChampU N × ChampV N

variable (N) in
/-- Mesure de Haar d'une tranche. -/
def mesT : Measure (Tranche N) := (mesU N).prod (mesV N)

/-- Action portée par une tranche seule. -/
def actionT (X : Tranche N) : ℝ := actionU X.1 + actionV X.1 X.2

omit [∀ i, NeZero (N i)] in
/-- Renversement du temps : `V ↦ V⁻¹`. -/
def J (X : Tranche N) : Tranche N := (X.1, fun y => (X.2 y)⁻¹)

/-- Noyau (4.1) du texte. `h` : liens vers la tranche suivante. -/
def noyauT (β : ℝ) (X X' : Tranche N) : ℝ :=
  Real.exp (β * (actionT X + actionT X') / 2) *
    ∫ h : ChampV N, Real.exp (β * (∑ l : Lien N, ((X.1 l * h (l.1 + unite N l.2) * (X'.1 l)⁻¹ * (h l.1)⁻¹ : SU2) : HH).re
      + ∑ y : Site N, ((X.2 y * h y * (X'.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re)) ∂mesV N

omit [∀ i, NeZero (N i)] in
/-- `K^{n+1}`, puissances d'un noyau. -/
def itere {X : Type*} [MeasurableSpace X] (μ : Measure X) (K : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => K
  | n + 1 => fun x z => ∫ y, K x y * itere μ K n y z ∂μ

/-- `coord` est continue. -/
theorem coord_continue (i : Fin 4) : Continuous fun q : HH => coord q i := by
  fin_cases i
  · change Continuous fun q : HH => q.re; exact Quaternion.continuous_re
  · change Continuous fun q : HH => q.imI; exact Quaternion.continuous_imI
  · change Continuous fun q : HH => q.imJ; exact Quaternion.continuous_imJ
  · change Continuous fun q : HH => q.imK; exact Quaternion.continuous_imK

variable (N) in
/-- Coordonnée d'un lien d'une tranche. -/
def coordLien (p : Lien N × Fin 4) : C(Tranche N, ℝ) :=
  ⟨fun X => coord (X.1 p.1 : HH) p.2, (coord_continue p.2).comp (continuous_subtype_val.comp ((continuous_apply p.1).comp continuous_fst))⟩

variable (N) in
/-- Coordonnée d'un site d'une tranche. -/
def coordSite (p : Site N × Fin 4) : C(Tranche N, ℝ) :=
  ⟨fun X => coord (X.2 p.1 : HH) p.2, (coord_continue p.2).comp (continuous_subtype_val.comp ((continuous_apply p.1).comp continuous_snd))⟩

variable (N) in
/-- Polynômes en les coordonnées des liens et des sites d'une tranche. -/
def polynomes : Subalgebra ℝ C(Tranche N, ℝ) := Algebra.adjoin ℝ (Set.range (coordLien N) ∪ Set.range (coordSite N))

end Tranches

section Coupe
variable {N : Fin (d + 1) → ℕ}

/-- La tranche de hauteur `t` d'un champ du tore `N`, le long de l'axe `j`. -/
def couper (j : Fin (d + 1)) (U : ChampU N) (V : ChampV N) (t : ZMod (N j)) : Tranche fun i => N (j.succAbove i) :=
  (fun l => U (Fin.insertNth (α := fun i => ZMod (N i)) j t l.1, j.succAbove l.2), fun y => V (Fin.insertNth (α := fun i => ZMod (N i)) j t y))

end Coupe
end Ecran
