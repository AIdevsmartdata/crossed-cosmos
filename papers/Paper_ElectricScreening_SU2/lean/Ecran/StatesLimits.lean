/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Existence of periodic limits; the bound for real functions; reflection positivity in L2.
Part 24 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesDensity
/-! # Écrantage dans les états périodiques (théorème 1.1 du texte, première moitié)

1. Existence : de toute suite de tores dont les côtés tendent vers l'infini on extrait une sous-suite qui a une limite périodique.
2. La borne pour les fonctions réelles, dans une limite périodique `μ` : les polynômes (module `StatesDensity`), puis la densité.
3. La positivité par réflexion passe de même aux fonctions de carré intégrable du demi-espace.

Suite : `StatesAbsolute` (états absolument continus et invariants), `StatesTheorem` (cas complexe, théorème 1.1), `StatesFidelity` (ce que disent les énoncés). -/
open MeasureTheory Filter Topology
open scoped BigOperators ComplexConjugate ENNReal
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Existence -/

/-- De toute suite de tores on extrait une sous-suite dont les lois ont une limite faible. -/
theorem existe_sous_suite (β : ℝ) (N : ℕ → Fin d → ℕ) [∀ k i, NeZero (N k i)] :
    ∃ (μ : Measure (ChampZ d)) (φ : ℕ → ℕ), IsProbabilityMeasure μ ∧ StrictMono φ ∧
      ∀ F : C(ChampZ d, ℝ), Tendsto (fun k => ∫ ω, F ω ∂loiZ (N (φ k)) β) atTop (𝓝 (∫ ω, F ω ∂μ)) := by
  let P : ℕ → ProbabilityMeasure (ChampZ d) := fun k => ⟨loiZ (N k) β, loiZ_proba β⟩
  obtain ⟨μ, φ, hφ, hlim⟩ := CompactSpace.tendsto_subseq P
  refine ⟨μ, φ, inferInstance, hφ, fun F => ?_⟩
  exact ProbabilityMeasure.tendsto_iff_forall_integral_tendsto.1 hlim (BoundedContinuousFunction.mkOfCompact F)

/-- De toute suite de tores dont tous les côtés tendent vers l'infini on extrait une sous-suite qui a une limite périodique. -/
theorem existe_limite_periodique_le_long (β : ℝ) (N : ℕ → Fin d → ℕ) [∀ k i, NeZero (N k i)] (hN : ∀ i, Tendsto (fun k => N k i) atTop atTop) :
    ∃ (μ : Measure (ChampZ d)) (φ : ℕ → ℕ), StrictMono φ ∧ LimitePeriodique β μ ∧
      ∀ F : C(ChampZ d, ℝ), Tendsto (fun k => ∫ ω, F ω ∂loiZ (N (φ k)) β) atTop (𝓝 (∫ ω, F ω ∂μ)) := by
  obtain ⟨μ, φ, hμ, hφ, hlim⟩ := existe_sous_suite β N
  exact ⟨μ, φ, hφ, ⟨hμ, fun k => N (φ k), fun k i => inferInstance, fun i => (hN i).comp hφ.tendsto_atTop, hlim⟩, hlim⟩

/-- **La notion n'est pas vide** : pour tout `β`, il existe une limite périodique. -/
theorem existe_limite_periodique (β : ℝ) : ∃ μ : Measure (ChampZ d), LimitePeriodique β μ := by
  obtain ⟨μ, -, -, hμ, -⟩ := existe_limite_periodique_le_long (d := d) β (fun k _ => k + 1) fun _ => tendsto_add_atTop_nat 1
  exact ⟨μ, hμ⟩

/-! ## 2. La borne pour les fonctions réelles -/

theorem tribu_le (P : Set (SiteZ d)) : tribu P ≤ (inferInstance : MeasurableSpace (ChampZ d)) :=
  sup_le (iSup₂_le fun l _ => ((measurable_pi_apply l).comp measurable_fst).comap_le) (iSup₂_le fun x _ => ((measurable_pi_apply x).comp measurable_snd).comap_le)

section Reel
variable {β : ℝ} {μ : Measure (ChampZ d)}

theorem ep_toLp_inner {F G : ChampZ d → ℝ} (hF : MemLp F 2 μ) (hG : MemLp G 2 μ) : inner ℝ (hF.toLp F) (hG.toLp G) = ∫ ω, F ω * G ω ∂μ := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [hF.coeFn_toLp, hG.coeFn_toLp] with ω h1 h2
  rw [h1, h2]
  exact mul_comm _ _

theorem ep_toLp_norm {F : ChampZ d → ℝ} (hF : MemLp F 2 μ) : ‖hF.toLp F‖ = √(∫ ω, F ω ^ 2 ∂μ) := by
  rw [← Real.sqrt_sq (norm_nonneg (hF.toLp F)), ← real_inner_self_eq_norm_sq, ep_toLp_inner]
  simp_rw [← sq]

theorem ecrantage_reel_strict (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {F G : ChampZ d → ℝ} (hF : MemLp F 2 μ) (hG : MemLp G 2 μ)
    (hFm : Measurable[tribu {x | x j ≤ 0}] F) (hGm : Measurable[tribu {x | (t : ℤ) ≤ x j}] G)
    (hodd : (∀ᵐ ω ∂μ, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂μ, G (JZ ω) = -G ω) :
    |∫ ω, F ω * G ω ∂μ| ≤ Real.exp (-(kappa d * t / β)) * √(∫ ω, F ω ^ 2 ∂μ) * √(∫ ω, G ω ^ 2 ∂μ) := by
  have := hμ.proba
  rw [← ep_toLp_inner hF hG, ← ep_toLp_norm hF, ← ep_toLp_norm hG]
  rcases hodd with ho | ho
  · refine ep_prolonge ?_ (ep_dense_impaire hμ.mp_JZ _ hF hFm ho) (ep_dense _ hG hGm)
    rintro _ ⟨p, ⟨hp, hpo⟩, rfl⟩ _ ⟨q, hq, rfl⟩
    exact ep_poly_borne hd hβ hμ j t hp hq (Or.inl hpo)
  · refine ep_prolonge ?_ (ep_dense _ hF hFm) (ep_dense_impaire hμ.mp_JZ _ hG hGm ho)
    rintro _ ⟨p, hp, rfl⟩ _ ⟨q, ⟨hq, hqo⟩, rfl⟩
    exact ep_poly_borne hd hβ hμ j t hp hq (Or.inr hqo)

/-- Changer une fonction sur un ensemble de mesure nulle garde l'imparité presque partout. -/
theorem ep_impaire_congr {E : Type*} [Neg E] (hJ : MeasurePreserving JZ μ μ) {F F' : ChampZ d → E} (h : F =ᵐ[μ] F') (ho : ∀ᵐ ω ∂μ, F (JZ ω) = -F ω) :
    ∀ᵐ ω ∂μ, F' (JZ ω) = -F' ω := by
  filter_upwards [h, hJ.quasiMeasurePreserving.ae_eq_comp h, ho] with ω h1 h2 h3
  rw [← h1, ← h3]
  exact h2.symm

/-- **(D), fonctions réelles**, dans une limite périodique. -/
theorem ecrantage_reel (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {F G : ChampZ d → ℝ} (hF : MemLp F 2 μ) (hG : MemLp G 2 μ)
    (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F μ) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G μ)
    (hodd : (∀ᵐ ω ∂μ, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂μ, G (JZ ω) = -G ω) :
    |∫ ω, F ω * G ω ∂μ| ≤ Real.exp (-(kappa d * t / β)) * √(∫ ω, F ω ^ 2 ∂μ) * √(∫ ω, G ω ^ 2 ∂μ) := by
  obtain ⟨F', hF'm, hFF'⟩ := hFm
  obtain ⟨G', hG'm, hGG'⟩ := hGm
  have h := ecrantage_reel_strict hd hβ hμ j t (hF.ae_eq hFF') (hG.ae_eq hGG') hF'm.measurable hG'm.measurable
    (hodd.imp (ep_impaire_congr hμ.mp_JZ hFF') (ep_impaire_congr hμ.mp_JZ hGG'))
  have e1 : ∫ ω, F ω * G ω ∂μ = ∫ ω, F' ω * G' ω ∂μ := integral_congr_ae (by filter_upwards [hFF', hGG'] with ω h1 h2; rw [h1, h2])
  have e2 : ∫ ω, F ω ^ 2 ∂μ = ∫ ω, F' ω ^ 2 ∂μ := integral_congr_ae (by filter_upwards [hFF'] with ω h1; rw [h1])
  have e3 : ∫ ω, G ω ^ 2 ∂μ = ∫ ω, G' ω ^ 2 ∂μ := integral_congr_ae (by filter_upwards [hGG'] with ω h1; rw [h1])
  rw [e1, e2, e3]
  exact h

/-- **Positivité par réflexion d'une limite périodique**, pour toute fonction de carré intégrable portée par le demi-espace `x_j ≥ 0`. -/
theorem LimitePeriodique.reflexion_positive (hβ : 0 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {F : ChampZ d → ℝ} (hF : MemLp F 2 μ)
    (hFm : AEStronglyMeasurable[tribu {x | 0 ≤ x j}] F μ) : 0 ≤ ∫ ω, F (theta j ω) * F ω ∂μ := by
  have := hμ.proba
  have hθ := hμ.mp_theta j
  obtain ⟨F', hF'm, hFF'⟩ := hFm
  have hF' : MemLp F' 2 μ := hF.ae_eq hFF'
  let U : Lp ℝ 2 μ →+ Lp ℝ 2 μ := Lp.compMeasurePreserving (theta j) hθ
  have hU : Continuous U := (Lp.isometry_compMeasurePreserving hθ).continuous
  have hc : IsClosed {y : Lp ℝ 2 μ | 0 ≤ inner ℝ (U y) y} := isClosed_le continuous_const (hU.inner continuous_id)
  have h1 : hF'.toLp F' ∈ {y : Lp ℝ 2 μ | 0 ≤ inner ℝ (U y) y} := by
    refine hc.closure_subset_iff.2 ?_ (ep_dense _ hF' hF'm.measurable)
    rintro _ ⟨p, hp, rfl⟩
    have e : U (classe μ p) = classe μ (p.comp (thetac j)) := by
      refine Lp.ext ?_
      have h1 := Lp.coeFn_compMeasurePreserving (classe μ p) hθ
      have h2 := hθ.quasiMeasurePreserving.ae_eq_comp (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ p)
      have h3 := ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ (p.comp (thetac j))
      exact h1.trans (h2.trans h3.symm)
    change 0 ≤ inner ℝ (U (classe μ p)) (classe μ p)
    rw [e, ep_classe_inner]
    exact hμ.formeR_nonneg hβ j hp
  have h2 : (0 : ℝ) ≤ inner ℝ ((hF'.comp_measurePreserving hθ).toLp (F' ∘ theta j)) (hF'.toLp F') := h1
  rw [ep_toLp_inner] at h2
  refine h2.trans_eq (integral_congr_ae ?_)
  filter_upwards [hFF', hθ.quasiMeasurePreserving.ae_eq_comp hFF'] with ω h3 h4
  rw [h3]
  exact congrArg (· * F' ω) h4.symm

end Reel

end Ecran
