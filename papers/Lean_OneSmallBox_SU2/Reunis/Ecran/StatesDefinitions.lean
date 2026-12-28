/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Fields on the infinite lattice, periodic limits, translations, reflections, regions. Definitions.
Part 18 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Fidelity
import Ecran.OddGap
/-! # États périodiques (théorème 1.1 du texte, première moitié) : définitions

Un champ de `ℤ^d × (un pas de temps)` est un élément de l'espace produit compact `ChampZ d` : un élément de SU(2) par lien d'espace, un par site (le lien de temps
qui revient au même site). Une *limite périodique* est une limite faible des lois (1.1) des tores, lues périodiquement sur `ℤ^d`, quand tous les côtés tendent vers
l'infini. Ici : définitions, continuités, et le passage à la limite d'une inégalité vraie sur tous les grands tores.

Ordre des modules : `StatesDefinitions`, `StatesOnTorus` (invariances et décroissance sur chaque tore), `StatesReflection` et `StatesFolding` (réflexion), `StatesPolynomials` et `StatesDensity`
(polynômes, densité, borne pour les polynômes), `StatesLimits` (existence, borne réelle), `StatesAbsolute` (états absolument continus), `StatesTheorem` (théorème 1.1),
`StatesFidelity` (lecture des énoncés). Le préfixe `ep_` (« états périodiques ») marque les lemmes auxiliaires. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Champs de `ℤ^d`, périodisation, limites périodiques -/

/-- Sites de `ℤ^d`. -/
abbrev SiteZ (d : ℕ) := Fin d → ℤ
/-- Liens d'espace de `ℤ^d` : `(x, μ)` va de `x` à `x + e_μ`. -/
abbrev LienZ (d : ℕ) := SiteZ d × Fin d
/-- Champs `(U, V)` sur `ℤ^d` : `U` sur les liens d'espace, `V` sur les sites. Espace produit, compact. -/
abbrev ChampZ (d : ℕ) := (LienZ d → SU2) × (SiteZ d → SU2)

/-- Vecteur unitaire de l'axe `μ`. -/
def uniteZ (μ : Fin d) : SiteZ d := Pi.single μ 1

/-- Réduction d'un site de `ℤ^d` modulo les côtés du tore. -/
def reduire (N : Fin d → ℕ) (x : SiteZ d) : Site N := fun i => (x i : ZMod (N i))

/-- Un champ du tore de côtés `N`, lu périodiquement sur `ℤ^d`. -/
def periodise (N : Fin d → ℕ) (p : ChampU N × ChampV N) : ChampZ d := (fun l => p.1 (reduire N l.1, l.2), fun x => p.2 (reduire N x))

/-- La loi (1.1) du tore de côtés `N`, vue comme loi d'un champ (périodique) de `ℤ^d`. -/
def loiZ (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β : ℝ) : Measure (ChampZ d) := (Fidelite.loi N β).map (periodise N)

/-- **Limite périodique** : `μ` est une probabilité, limite faible des lois (1.1) le long d'une suite de tores dont TOUS les côtés tendent vers l'infini
(« any weak subsequential limit of (1.1) as all spatial periods diverge »). Aucune condition de parité ni de proportion sur les côtés. -/
structure LimitePeriodique (β : ℝ) (μ : Measure (ChampZ d)) : Prop where
  proba : IsProbabilityMeasure μ
  suite : ∃ (N : ℕ → Fin d → ℕ) (_ : ∀ k i, NeZero (N k i)), (∀ i, Tendsto (fun k => N k i) atTop atTop) ∧
    ∀ F : C(ChampZ d, ℝ), Tendsto (fun k => ∫ ω, F ω ∂loiZ (N k) β) atTop (𝓝 (∫ ω, F ω ∂μ))

/-! ## 2. Renversement du temps, translations, réflexion, régions -/

/-- Renversement du temps : `V ↦ V⁻¹`, `U` inchangé. -/
def JZ (ω : ChampZ d) : ChampZ d := (ω.1, fun x => (ω.2 x)⁻¹)

/-- Translation : le champ `decale z ω` se lit en `x` comme `ω` en `x + z`. -/
def decale (z : SiteZ d) (ω : ChampZ d) : ChampZ d := (fun l => ω.1 (l.1 + z, l.2), fun x => ω.2 (x + z))

/-- Réflexion `x_j ↦ -x_j`, à travers le plan de sites de hauteur 0. Les liens de direction `j` changent de sens : ils sont inversés. -/
def theta (j : Fin d) (ω : ChampZ d) : ChampZ d :=
  (fun l => if l.2 = j then (ω.1 (Function.update l.1 j (-l.1 j - 1), j))⁻¹ else ω.1 (Function.update l.1 j (-l.1 j), l.2),
    fun x => ω.2 (Function.update x j (-x j)))

/-- Les liens de la région `P` : les DEUX bouts sont dans `P`. -/
def liensDe (P : Set (SiteZ d)) : Set (LienZ d) := {l | l.1 ∈ P ∧ l.1 + uniteZ l.2 ∈ P}

/-- Tribu de la région `P`, engendrée par les sites de `P` et par les liens dont les deux bouts sont dans `P`. -/
@[reducible] def tribu (P : Set (SiteZ d)) : MeasurableSpace (ChampZ d) :=
  (⨆ l ∈ liensDe P, MeasurableSpace.comap (fun ω : ChampZ d => ω.1 l) inferInstance) ⊔
    ⨆ x ∈ P, MeasurableSpace.comap (fun ω : ChampZ d => ω.2 x) inferInstance

/-- `F` ne lit que la région `P` : sa valeur ne change pas quand on change le champ hors de `P`. -/
def Lit (P : Set (SiteZ d)) {E : Type*} (F : ChampZ d → E) : Prop :=
  ∀ ω ω' : ChampZ d, (∀ l ∈ liensDe P, ω.1 l = ω'.1 l) → (∀ x ∈ P, ω.2 x = ω'.2 x) → F ω = F ω'

/-! ## 3. Continuités et relations -/

theorem periodise_continue (N : Fin d → ℕ) : Continuous (periodise N) := by
  unfold periodise
  fun_prop

theorem JZ_continue : Continuous (JZ : ChampZ d → ChampZ d) := by
  unfold JZ
  fun_prop

theorem decale_continue (z : SiteZ d) : Continuous (decale z) := by
  unfold decale
  fun_prop

theorem theta_continue (j : Fin d) : Continuous (theta j) := by
  unfold theta
  refine Continuous.prodMk (continuous_pi fun l => ?_) (by fun_prop)
  split_ifs <;> fun_prop

theorem JZ_JZ (ω : ChampZ d) : JZ (JZ ω) = ω := by
  unfold JZ
  simp only [inv_inv]

theorem JZ_decale (z : SiteZ d) (ω : ChampZ d) : JZ (decale z ω) = decale z (JZ ω) := rfl

theorem JZ_theta (j : Fin d) (ω : ChampZ d) : JZ (theta j ω) = theta j (JZ ω) := rfl

theorem decale_decale (y z : SiteZ d) (ω : ChampZ d) : decale y (decale z ω) = decale (y + z) ω := by
  unfold decale
  simp only [add_assoc]

theorem decale_zero (ω : ChampZ d) : decale 0 ω = ω := by
  unfold decale
  simp only [add_zero]

theorem theta_theta (j : Fin d) (ω : ChampZ d) : theta j (theta j ω) = ω := by
  refine Prod.ext (funext fun l => ?_) (funext fun x => ?_)
  · rcases l with ⟨x, μ⟩
    unfold theta
    by_cases h : μ = j
    · subst h
      simp only [ite_true, Function.update_self, Function.update_idem, inv_inv]
      rw [show -(-x μ - 1) - 1 = x μ by ring, Function.update_eq_self]
    · simp only [h, ite_false, Function.update_self, Function.update_idem, neg_neg, Function.update_eq_self]
  · unfold theta
    simp only [Function.update_self, Function.update_idem, neg_neg, Function.update_eq_self]

/-- Monter de `s` : translation de `s` pas le long de l'axe `j`. -/
abbrev monte (j : Fin d) (s : ℤ) : ChampZ d → ChampZ d := decale (Pi.single j s)

theorem monte_monte (j : Fin d) (s t : ℤ) (ω : ChampZ d) : monte j s (monte j t ω) = monte j (s + t) ω := by
  unfold monte
  rw [decale_decale, Pi.single_add]

theorem monte_zero (j : Fin d) (ω : ChampZ d) : monte j 0 ω = ω := by
  unfold monte
  rw [Pi.single_zero, decale_zero]

/-- La réflexion échange monter et descendre. -/
theorem theta_monte (j : Fin d) (s : ℤ) (ω : ChampZ d) : theta j (monte j s ω) = monte j (-s) (theta j ω) := by
  have h1 : ∀ (x : SiteZ d) (a : ℤ), Function.update x j a + Pi.single j s = Function.update x j (a + s) := by
    intro x a
    funext i
    rcases eq_or_ne i j with rfl | h
    · simp
    · simp [h]
  have h2 : ∀ (x : SiteZ d) (a : ℤ), Function.update (x + Pi.single j (-s)) j a = Function.update x j a := by
    intro x a
    funext i
    rcases eq_or_ne i j with rfl | h
    · simp
    · simp [h]
  have h3 : ∀ x : SiteZ d, (x + Pi.single j (-s) : SiteZ d) j = x j + -s := fun x => by rw [Pi.add_apply, Pi.single_eq_same]
  refine Prod.ext (funext fun l => ?_) (funext fun x => ?_)
  · rcases l with ⟨x, μ⟩
    simp only [theta, monte, decale]
    split_ifs with h
    · rw [h1, h2, h3, show -(x j + -s) - 1 = -x j - 1 + s by ring]
    · rw [h1, h2, h3, show -(x j + -s) = -x j + s by ring]
  · simp only [theta, monte, decale]
    rw [h1, h2, h3, show -(x j + -s) = -x j + s by ring]

/-! ## 4. La loi du tore sur les fonctions continues, et le passage à la limite -/

section Tore
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

theorem loiZ_proba (β : ℝ) : IsProbabilityMeasure (loiZ N β) := by
  have := Fidelite.loi_proba (N := N) β
  unfold loiZ
  exact (Measure.isProbabilityMeasure_map_iff (periodise_continue N).measurable.aemeasurable).2 inferInstance

theorem loiZ_integrale (β : ℝ) {F : ChampZ d → ℝ} (hF : Continuous F) : ∫ ω, F ω ∂loiZ N β = ∫ p, F (periodise N p) ∂Fidelite.loi N β := by
  unfold loiZ
  exact integral_map (periodise_continue N).measurable.aemeasurable hF.aestronglyMeasurable

/-- Une intégrale contre la loi (1.1), écrite avec le poids. -/
theorem loi_poids_integrale (β : ℝ) {G : ChampU N × ChampV N → ℝ} (hG : Continuous G) :
    ∫ p, G p ∂Fidelite.loi N β = (Z N β)⁻¹ * ∫ p, G p * poids β p.1 p.2 ∂(mesU N).prod (mesV N) := by
  have := g8b_sfiniV (N := N); have := g0_probaU (N := N); have := g0_probaV (N := N)
  have h := Fidelite.loi_integrale (N := N) β hG MeasurableSet.univ
  rw [Set.preimage_univ, Measure.restrict_univ, Measure.restrict_univ] at h
  have hc : Continuous fun p : ChampU N × ChampV N => G p * poids β p.1 p.2 := hG.mul (g0_poids_continue β)
  rw [h, integral_const_mul, integral_prod _ (g0_integrable _ hc)]

/-- **Invariance de la loi** par un changement de variables qui conserve la mesure de Haar et le poids. -/
theorem loi_invariante (β : ℝ) {T : ChampU N × ChampV N → ChampU N × ChampV N} (hT : MeasurePreserving T ((mesU N).prod (mesV N)) ((mesU N).prod (mesV N)))
    (hTc : Continuous T) (hw : ∀ p, poids β (T p).1 (T p).2 = poids β p.1 p.2) {G : ChampU N × ChampV N → ℝ} (hG : Continuous G) :
    ∫ p, G (T p) ∂Fidelite.loi N β = ∫ p, G p ∂Fidelite.loi N β := by
  have hc : Continuous fun p : ChampU N × ChampV N => G p * poids β p.1 p.2 := hG.mul (g0_poids_continue β)
  rw [loi_poids_integrale β (G := fun p => G (T p)) (hG.comp hTc), loi_poids_integrale β hG]
  congr 1
  conv_rhs => rw [← hT.map_eq]
  rw [integral_map hT.measurable.aemeasurable hc.aestronglyMeasurable]
  simp only [hw]

end Tore

section Limite
variable {β : ℝ} {μ : Measure (ChampZ d)}

/-- Une inégalité vraie sur tous les tores assez grands passe à la limite périodique. -/
theorem LimitePeriodique.le (hμ : LimitePeriodique β μ) {F : ChampZ d → ℝ} (hF : Continuous F) {c : ℝ} (L : ℕ)
    (h : ∀ (N : Fin d → ℕ) [∀ i, NeZero (N i)], (∀ i, L ≤ N i) → ∫ ω, F ω ∂loiZ N β ≤ c) : ∫ ω, F ω ∂μ ≤ c := by
  obtain ⟨N, hN, hlim, hconv⟩ := hμ.suite
  refine le_of_tendsto (hconv ⟨F, hF⟩) ?_
  have h1 : ∀ᶠ k in atTop, ∀ i, L ≤ N k i := eventually_all.2 fun i => (hlim i).eventually_ge_atTop L
  filter_upwards [h1] with k hk
  exact h (N k) hk

theorem LimitePeriodique.ge (hμ : LimitePeriodique β μ) {F : ChampZ d → ℝ} (hF : Continuous F) {c : ℝ} (L : ℕ)
    (h : ∀ (N : Fin d → ℕ) [∀ i, NeZero (N i)], (∀ i, L ≤ N i) → c ≤ ∫ ω, F ω ∂loiZ N β) : c ≤ ∫ ω, F ω ∂μ := by
  have h1 := hμ.le (F := fun ω => -F ω) hF.neg (c := -c) L fun N _ hN => by
    rw [integral_neg]
    exact neg_le_neg (h N hN)
  rw [integral_neg] at h1
  exact neg_le_neg_iff.1 h1

/-- Une transformation continue qui conserve la loi de tous les tores conserve toute limite périodique. -/
theorem LimitePeriodique.invariante (hμ : LimitePeriodique β μ) {T : ChampZ d → ChampZ d} (hT : Continuous T)
    (h : ∀ (N : Fin d → ℕ) [∀ i, NeZero (N i)] (F : ChampZ d → ℝ), Continuous F → ∫ ω, F (T ω) ∂loiZ N β = ∫ ω, F ω ∂loiZ N β) :
    MeasurePreserving T μ μ := by
  have := hμ.proba
  refine ⟨hT.measurable, ?_⟩
  have : IsProbabilityMeasure (μ.map T) := (Measure.isProbabilityMeasure_map_iff hT.measurable.aemeasurable).2 inferInstance
  refine ext_of_forall_integral_eq_of_IsFiniteMeasure fun F => ?_
  rw [integral_map hT.measurable.aemeasurable F.continuous.aestronglyMeasurable]
  obtain ⟨N, hN, hlim, hconv⟩ := hμ.suite
  refine tendsto_nhds_unique (hconv ⟨fun ω => F (T ω), F.continuous.comp hT⟩) ?_
  have h1 := hconv ⟨fun ω => F ω, F.continuous⟩
  refine h1.congr fun k => ?_
  exact (h (N k) (fun ω => F ω) F.continuous).symm

end Limite

end Ecran
