/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The model: SU(2) as unit quaternions, Haar measure, torus, action, law, distance, constants.
Part 1 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Mathlib
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran

/-! ## 1. Le modèle et les énoncés de volume fini -/

abbrev HH := Quaternion ℝ
/-- SU(2), vu comme groupe des quaternions unitaires. -/
abbrev SU2 := unitary HH

instance : MeasurableSpace SU2 := borel SU2
instance : BorelSpace SU2 := ⟨rfl⟩
/-- SU(2) est compact. -/
instance : CompactSpace SU2 := by
  -- Fermé borné de `HH`, de dimension finie (même preuve que `compactSpace_SU2`, SmallBoxSU2D4.lean [S], 10517).
  have hb : Bornology.IsBounded ((unitary HH : Submonoid HH) : Set HH) := by
    refine (Metric.isBounded_closedBall (x := (0 : HH)) (r := 1)).subset fun q hq => ?_
    rw [Metric.mem_closedBall, dist_zero_right]
    exact (CStarRing.norm_of_mem_unitary hq).le
  exact isCompact_iff_compactSpace.mp (Metric.isCompact_of_isClosed_isBounded isClosed_unitary hb)

/-- Mesure de Haar de masse 1. -/
def haar : Measure SU2 := Measure.haarMeasure ⊤
instance : IsProbabilityMeasure haar := by
  -- Même preuve que `isProbabilityMeasure_haarSU2` (SmallBoxSU2D4.lean [S], 10555).
  constructor
  exact Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2))

variable {d : ℕ}

abbrev Site (N : Fin d → ℕ) := (i : Fin d) → ZMod (N i)
abbrev Lien (N : Fin d → ℕ) := Site N × Fin d
/-- Champ `U` : un élément de SU(2) par lien d'espace `(x, μ)`, orienté de `x` vers `x + e_μ`. -/
abbrev ChampU (N : Fin d → ℕ) := Lien N → SU2
/-- Champ `V` : un élément de SU(2) par site (le lien de temps qui revient en `x`). -/
abbrev ChampV (N : Fin d → ℕ) := Site N → SU2

def unite (N : Fin d → ℕ) (μ : Fin d) : Site N := Pi.single μ 1

section Modele
variable {N : Fin d → ℕ}

def plaquette (U : ChampU N) (x : Site N) (μ ν : Fin d) : SU2 :=
  U (x, μ) * U (x + unite N μ, ν) * (U (x + unite N ν, μ))⁻¹ * (U (x, ν))⁻¹

variable [∀ i, NeZero (N i)]

/-- `S(U)` : chaque plaquette d'espace une fois (`μ < ν`). -/
def actionU (U : ChampU N) : ℝ :=
  ∑ x : Site N, ∑ μ : Fin d, ∑ ν : Fin d, if μ < ν then ((plaquette U x μ ν : SU2) : HH).re else 0

/-- `E(U, V)` : chaque plaquette mixte une fois, `Re (V_x U_e V_y⁻¹ U_e⁻¹)`. -/
def actionV (U : ChampU N) (V : ChampV N) : ℝ :=
  ∑ l : Lien N, ((V l.1 * U l * (V (l.1 + unite N l.2))⁻¹ * (U l)⁻¹ : SU2) : HH).re

variable (N) in
def mesU : Measure (ChampU N) := Measure.pi fun _ => haar
variable (N) in
def mesV : Measure (ChampV N) := Measure.pi fun _ => haar

def poids (β : ℝ) (U : ChampU N) (V : ChampV N) : ℝ := Real.exp (β * (actionU U + actionV U V))
variable (N) in
/-- Fonction de partition. -/
def Z (β : ℝ) : ℝ := ∫ U, ∫ V, poids β U V ∂mesV N ∂mesU N

/-- Moyenne conditionnelle de `F` sachant `U`. -/
def moyV (β : ℝ) (U : ChampU N) (F : ChampV N → ℝ) : ℝ :=
  (∫ V, F V * poids β U V ∂mesV N) / ∫ V, poids β U V ∂mesV N
variable (N) in
/-- Loi marginale de `U`. -/
def margeU (β : ℝ) : Measure (ChampU N) :=
  (mesU N).withDensity fun U => ENNReal.ofReal ((∫ V, poids β U V ∂mesV N) / Z N β)

/-- Distance de graphe du tore : somme des distances sur les cercles. -/
def distance (x y : Site N) : ℕ := ∑ i, (x i - y i).valMinAbs.natAbs

/-- Les quatre coordonnées ; la coordonnée 0 est le scalaire `v₀`. -/
def coord (q : HH) : Fin 4 → ℝ := ![q.re, q.imI, q.imJ, q.imK]

/-- `κ_d`. -/
def kappa (d : ℕ) : ℝ := 2 / (945 * (4 * d + 7) * (88 * d + 9) ^ 8)

end Modele

end Ecran
