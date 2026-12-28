/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

States invariant under translations and absolutely continuous with respect to a periodic limit.
Part 25 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesLimits
/-! # États absolument continus et invariants par translation (théorème 1.1 du texte, § 4, « Changing the state »)

Soit `ν` une probabilité absolument continue par rapport à une limite périodique `μ`, invariante par translation, et `h` la racine de sa densité.
1. Une fonction de `L²(μ)` invariante par les translations de l'axe `j` est, presque partout, mesurable pour chaque demi-espace : l'approcher par des polynômes,
   puis les translater dans le demi-espace ne change pas l'erreur. Si elle est impaire, la borne de (D) appliquée à elle-même la rend nulle.
2. `h` est invariante, donc paire, et `ν` est invariante par `J`.
3. `∫ F G dν = ∫ (F h)(G h) dμ`, où `F h` et `G h` se lisent encore sur leurs demi-espaces : la borne de `μ` donne celle de `ν`. Aucune troncature.

Ici les fonctions sont réelles ; le cas complexe est dans `StatesTheorem`. -/
open MeasureTheory Filter Topology
open scoped BigOperators ComplexConjugate ENNReal
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Fonctions invariantes -/

/-- Un polynôme ne lit qu'un nombre fini de hauteurs. -/
theorem polyZ_bande (j : Fin d) {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ (Set.univ : Set (SiteZ d))) : ∃ R : ℕ, F ∈ polyZ {x : SiteZ d | (x j).natAbs ≤ R} := by
  have hm : ∀ {R R' : ℕ}, R ≤ R' → polyZ {x : SiteZ d | (x j).natAbs ≤ R} ≤ polyZ {x | (x j).natAbs ≤ R'} := fun h => polyZ_mono fun x hx => le_trans hx h
  induction hF using Algebra.adjoin_induction with
  | mem F hF =>
    rcases hF with ⟨l, -, i, rfl⟩ | ⟨x, -, i, rfl⟩
    · have h : l ∈ liensDe {x : SiteZ d | (x j).natAbs ≤ max (l.1 j).natAbs ((l.1 + uniteZ l.2 : SiteZ d) j).natAbs} :=
        ⟨le_max_left (l.1 j).natAbs ((l.1 + uniteZ l.2 : SiteZ d) j).natAbs, le_max_right (l.1 j).natAbs ((l.1 + uniteZ l.2 : SiteZ d) j).natAbs⟩
      exact ⟨_, ep_gen_lien h i⟩
    · have h : x ∈ {y : SiteZ d | (y j).natAbs ≤ (x j).natAbs} := le_refl (x j).natAbs
      exact ⟨_, ep_gen_site h i⟩
  | algebraMap r => exact ⟨0, (polyZ _).algebraMap_mem r⟩
  | add F G _ _ hF hG =>
    obtain ⟨R, hF⟩ := hF
    obtain ⟨R', hG⟩ := hG
    exact ⟨max R R', add_mem (hm (le_max_left _ _) hF) (hm (le_max_right _ _) hG)⟩
  | mul F G _ _ hF hG =>
    obtain ⟨R, hF⟩ := hF
    obtain ⟨R', hG⟩ := hG
    exact ⟨max R R', mul_mem (hm (le_max_left _ _) hF) (hm (le_max_right _ _) hG)⟩

/-- Un polynôme de `P` est mesurable pour `tribu P`. -/
theorem polyZ_mesurable {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) : Measurable[tribu P] F := by
  have hc : ∀ i : Fin 4, Measurable fun u : SU2 => coord (u : HH) i := fun i => ((coord_continue i).comp continuous_subtype_val).measurable
  induction hF using Algebra.adjoin_induction with
  | mem F hF =>
    rcases hF with ⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩
    · have h : Measurable[tribu P] fun ω : ChampZ d => ω.1 l := Measurable.of_comap_le (le_sup_of_le_left (le_iSup₂_of_le l hl le_rfl))
      exact (hc i).comp h
    · have h : Measurable[tribu P] fun ω : ChampZ d => ω.2 x := Measurable.of_comap_le (le_sup_of_le_right (le_iSup₂_of_le x hx le_rfl))
      exact (hc i).comp h
  | algebraMap r => exact measurable_const
  | add F G _ _ hF hG => exact Measurable.add hF hG
  | mul F G _ _ hF hG => exact Measurable.mul hF hG

/-- Toute fonction borélienne est mesurable pour la tribu de `ℤ^d` entier. -/
theorem ep_tribu_univ : (inferInstance : MeasurableSpace (ChampZ d)) ≤ tribu Set.univ := by
  refine sup_le ?_ ?_
  · change (⨆ l, MeasurableSpace.comap (fun u : LienZ d → SU2 => u l) inferInstance).comap Prod.fst ≤ _
    rw [MeasurableSpace.comap_iSup]
    refine iSup_le fun l => ?_
    rw [MeasurableSpace.comap_comp]
    exact le_sup_of_le_left (le_iSup₂_of_le l ⟨Set.mem_univ _, Set.mem_univ _⟩ le_rfl)
  · change (⨆ x, MeasurableSpace.comap (fun v : SiteZ d → SU2 => v x) inferInstance).comap Prod.snd ≤ _
    rw [MeasurableSpace.comap_iSup]
    refine iSup_le fun x => ?_
    rw [MeasurableSpace.comap_comp]
    exact le_sup_of_le_right (le_iSup₂_of_le x (Set.mem_univ _) le_rfl)

section Invariantes
variable {β : ℝ} {μ : Measure (ChampZ d)}

/-- **Une fonction invariante se lit sur chaque demi-espace.** `P` est une région où toute bande de hauteur finie peut être translatée. -/
theorem ep_invariante_region (hμ : LimitePeriodique β μ) (j : Fin d) {u : ChampZ d → ℝ} (hu : MemLp u 2 μ) (hinv : ∀ s : ℤ, u ∘ monte j s =ᵐ[μ] u)
    {P : Set (SiteZ d)} (hP : ∀ R : ℕ, ∃ s : ℤ, ∀ x : SiteZ d, (x j).natAbs ≤ R → x + Pi.single j s ∈ P) : AEStronglyMeasurable[tribu P] u μ := by
  have := hμ.proba
  obtain ⟨u', hu'm, huu'⟩ := hu.aestronglyMeasurable
  have hu2 : MemLp u' 2 μ := hu.ae_eq huu'
  have hx : hu.toLp u = hu2.toLp u' := MemLp.toLp_congr hu hu2 huu'
  have h1 : hu.toLp u ∈ closure (classe μ '' (polyZ P : Set C(ChampZ d, ℝ))) := by
    refine Metric.mem_closure_iff.2 fun ε hε => ?_
    have h2 := ep_dense Set.univ hu2 (hu'm.measurable.mono ep_tribu_univ le_rfl)
    rw [← hx] at h2
    obtain ⟨_, ⟨p, hp, rfl⟩, hdist⟩ := Metric.mem_closure_iff.1 h2 ε hε
    obtain ⟨R, hR⟩ := polyZ_bande j hp
    obtain ⟨s, hs⟩ := hP R
    refine ⟨_, ⟨p.comp (decalec (Pi.single j s)), polyZ_decale _ (fun x hx => hs x hx) hR, rfl⟩, ?_⟩
    have hT := hμ.mp_decale (Pi.single j s)
    have e1 : Lp.compMeasurePreserving (monte j s) hT (hu.toLp u) = hu.toLp u := by
      refine Lp.ext ?_
      filter_upwards [Lp.coeFn_compMeasurePreserving (hu.toLp u) hT, hT.quasiMeasurePreserving.ae_eq_comp hu.coeFn_toLp, hinv s, hu.coeFn_toLp] with ω h1 h2 h3 h4
      rw [h1, h4, ← h3]
      exact h2
    have e2 : Lp.compMeasurePreserving (monte j s) hT (classe μ p) = classe μ (p.comp (decalec (Pi.single j s))) := by
      refine Lp.ext ?_
      have h1 := Lp.coeFn_compMeasurePreserving (classe μ p) hT
      have h2 := hT.quasiMeasurePreserving.ae_eq_comp (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ p)
      have h3 := ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ (p.comp (decalec (Pi.single j s)))
      exact h1.trans (h2.trans h3.symm)
    rw [← e1, ← e2, (Lp.isometry_compMeasurePreserving hT).dist_eq]
    exact hdist
  have h2 : hu.toLp u ∈ {f : Lp ℝ 2 μ | AEStronglyMeasurable[tribu P] f μ} := by
    refine (isClosed_aestronglyMeasurable (F := ℝ) (p := 2) (μ := μ) (tribu_le P)).closure_subset_iff.2 ?_ h1
    rintro _ ⟨p, hp, rfl⟩
    have h3 : AEStronglyMeasurable[tribu P] p μ := (polyZ_mesurable hp).stronglyMeasurable.aestronglyMeasurable
    exact h3.congr (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ p).symm
  exact AEStronglyMeasurable.congr h2 hu.coeFn_toLp

theorem ep_region_bas (j : Fin d) (R : ℕ) : ∃ s : ℤ, ∀ x : SiteZ d, (x j).natAbs ≤ R → x + Pi.single j s ∈ {x : SiteZ d | x j ≤ 0} := by
  refine ⟨-(R : ℤ), fun x hx => ?_⟩
  change x j + (Pi.single j (-(R : ℤ)) : SiteZ d) j ≤ 0
  rw [Pi.single_eq_same]
  omega

theorem ep_region_haut (j : Fin d) (t : ℕ) (R : ℕ) : ∃ s : ℤ, ∀ x : SiteZ d, (x j).natAbs ≤ R → x + Pi.single j s ∈ {x : SiteZ d | (t : ℤ) ≤ x j} := by
  refine ⟨(R : ℤ) + t, fun x hx => ?_⟩
  change (t : ℤ) ≤ x j + (Pi.single j ((R : ℤ) + t) : SiteZ d) j
  rw [Pi.single_eq_same]
  omega

theorem kappa_pos (d : ℕ) : 0 < kappa d := by unfold kappa; positivity

/-- **Une fonction impaire et invariante est nulle** : elle se lit aux hauteurs `≤ 0` et aux hauteurs `≥ 1`, donc `‖u‖² ≤ e^{-κ/β} ‖u‖²`. -/
theorem ep_invariante_impaire (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {u : ChampZ d → ℝ} (hu : MemLp u 2 μ)
    (hinv : ∀ s : ℤ, u ∘ monte j s =ᵐ[μ] u) (hodd : ∀ᵐ ω ∂μ, u (JZ ω) = -u ω) : u =ᵐ[μ] 0 := by
  have h := ecrantage_reel hd hβ hμ j 1 hu hu (ep_invariante_region hμ j hu hinv (ep_region_bas j)) (ep_invariante_region hμ j hu hinv (ep_region_haut j 1)) (Or.inl hodd)
  have h0 : 0 ≤ ∫ ω, u ω ^ 2 ∂μ := integral_nonneg fun ω => sq_nonneg _
  have e : ∫ ω, u ω * u ω ∂μ = ∫ ω, u ω ^ 2 ∂μ := integral_congr_ae (ae_of_all _ fun ω => (sq (u ω)).symm)
  rw [e, abs_of_nonneg h0, mul_assoc, Real.mul_self_sqrt h0] at h
  have hc : Real.exp (-(kappa d * (1 : ℕ) / β)) < 1 := by
    rw [Real.exp_lt_one_iff, Nat.cast_one, mul_one]
    exact neg_neg_of_pos (div_pos (kappa_pos d) (by linarith))
  have h1 : ∫ ω, u ω ^ 2 ∂μ = 0 := by nlinarith
  rw [integral_eq_zero_iff_of_nonneg (fun ω => sq_nonneg _) hu.integrable_sq] at h1
  filter_upwards [h1] with ω hω
  exact pow_eq_zero_iff two_ne_zero |>.1 hω

end Invariantes

/-! ## 2. La racine de la densité -/

section Densite
variable {β : ℝ} {μ ν : Measure (ChampZ d)}

/-- Translation, comme équivalence mesurable. -/
def decaleE (z : SiteZ d) : ChampZ d ≃ᵐ ChampZ d where
  toFun := decale z
  invFun := decale (-z)
  left_inv ω := by rw [decale_decale, neg_add_cancel, decale_zero]
  right_inv ω := by rw [decale_decale, add_neg_cancel, decale_zero]
  measurable_toFun := (decale_continue z).measurable
  measurable_invFun := (decale_continue (-z)).measurable

variable (μ ν) in
/-- La racine de la densité de `ν` par rapport à `μ`. -/
def racine (ω : ChampZ d) : ℝ := √(ν.rnDeriv μ ω).toReal

theorem racine_mesurable : Measurable (racine μ ν) := (Measure.measurable_rnDeriv ν μ).ennreal_toReal.sqrt

theorem racine_sq (ω : ChampZ d) : racine μ ν ω ^ 2 = (ν.rnDeriv μ ω).toReal := Real.sq_sqrt ENNReal.toReal_nonneg

theorem racine_memLp [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] : MemLp (racine μ ν) 2 μ := by
  refine (memLp_two_iff_integrable_sq racine_mesurable.aestronglyMeasurable).2 ?_
  simp_rw [racine_sq]
  exact Measure.integrable_toReal_rnDeriv

/-- La racine de la densité est invariante par translation. -/
theorem racine_invariante [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {z : SiteZ d} (hμz : μ.map (decale z) = μ) (hνz : ν.map (decale z) = ν) :
    racine μ ν ∘ decale z =ᵐ[μ] racine μ ν := by
  have h := (decaleE z).measurableEmbedding.rnDeriv_map ν μ
  change (fun ω => (ν.map (decale z)).rnDeriv (μ.map (decale z)) (decale z ω)) =ᵐ[μ] ν.rnDeriv μ at h
  rw [hμz, hνz] at h
  filter_upwards [h] with ω hω
  change √(ν.rnDeriv μ (decale z ω)).toReal = √(ν.rnDeriv μ ω).toReal
  rw [hω]

/-- **La racine de la densité est paire** : sa partie impaire est invariante, donc nulle. -/
theorem racine_paire (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) [IsProbabilityMeasure ν] (j : Fin d) (hν : ∀ s : ℤ, ν.map (monte j s) = ν) :
    racine μ ν ∘ JZ =ᵐ[μ] racine μ ν := by
  have := hμ.proba
  have hJ := hμ.mp_JZ
  have hh := racine_memLp (μ := μ) (ν := ν)
  have hhJ : MemLp (racine μ ν ∘ JZ) 2 μ := hh.comp_measurePreserving hJ
  have hinv : ∀ s : ℤ, racine μ ν ∘ monte j s =ᵐ[μ] racine μ ν := fun s => racine_invariante (hμ.mp_decale _).map_eq (hν s)
  have h := ep_invariante_impaire hd hβ hμ j (hh.sub hhJ) (fun s => ?_) (ae_of_all _ fun ω => ?_)
  · filter_upwards [h] with ω hω
    have h1 : racine μ ν ω - racine μ ν (JZ ω) = 0 := hω
    change racine μ ν (JZ ω) = racine μ ν ω
    linarith
  · have h1 := hJ.quasiMeasurePreserving.ae_eq_comp (hinv s)
    filter_upwards [hinv s, h1] with ω h2 h3
    change racine μ ν (monte j s ω) - racine μ ν (JZ (monte j s ω)) = racine μ ν ω - racine μ ν (JZ ω)
    have h2' : racine μ ν (monte j s ω) = racine μ ν ω := h2
    have h3' : racine μ ν (monte j s (JZ ω)) = racine μ ν (JZ ω) := h3
    rw [h2', JZ_decale, h3']
  · change racine μ ν (JZ ω) - racine μ ν (JZ (JZ ω)) = -(racine μ ν ω - racine μ ν (JZ ω))
    rw [JZ_JZ]
    ring

/-- Un tel état est invariant par le renversement du temps. -/
theorem ep_etat_JZ (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) [IsProbabilityMeasure ν] (hνμ : ν ≪ μ) (j : Fin d) (hν : ∀ s : ℤ, ν.map (monte j s) = ν) :
    MeasurePreserving JZ ν ν := by
  have := hμ.proba
  have : ν.HaveLebesgueDecomposition μ := Measure.haveLebesgueDecomposition_of_sigmaFinite ν μ
  have hJ := hμ.mp_JZ
  refine ⟨JZ_continue.measurable, Measure.ext fun s hs => ?_⟩
  have h1 : (fun ω => ν.rnDeriv μ (JZ ω)) =ᵐ[μ] ν.rnDeriv μ := by
    have h2 := Measure.rnDeriv_lt_top ν μ
    filter_upwards [racine_paire hd hβ hμ j hν, h2, hJ.quasiMeasurePreserving.ae h2] with ω h3 h4 h5
    have h6 : (ν.rnDeriv μ (JZ ω)).toReal = (ν.rnDeriv μ ω).toReal := by
      rw [← racine_sq, ← racine_sq]
      exact congrArg (· ^ 2) h3
    exact (ENNReal.toReal_eq_toReal_iff' h5.ne h4.ne).1 h6
  rw [Measure.map_apply JZ_continue.measurable hs]
  have h2 : ∀ s : Set (ChampZ d), MeasurableSet s → ν s = ∫⁻ ω in s, ν.rnDeriv μ ω ∂μ := fun s hs => (Measure.setLIntegral_rnDeriv hνμ s).symm
  rw [h2 _ (JZ_continue.measurable hs), h2 s hs, ← hJ.setLIntegral_comp_preimage hs (Measure.measurable_rnDeriv ν μ)]
  exact lintegral_congr_ae (ae_restrict_of_ae (h1.mono fun ω hω => hω.symm))

end Densite

/-! ## 3. La borne pour l'état `ν` -/

section Etat
variable {β : ℝ} {μ ν : Measure (ChampZ d)}

/-- **(D), fonctions réelles**, dans un état `ν` absolument continu par rapport à `μ` et invariant par les translations de l'axe `j`. -/
theorem ecrantage_etat_reel (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) [IsProbabilityMeasure ν] (hνμ : ν ≪ μ) (j : Fin d)
    (hν : ∀ s : ℤ, ν.map (monte j s) = ν) (t : ℕ) {F G : ChampZ d → ℝ} (hF : MemLp F 2 ν) (hG : MemLp G 2 ν)
    (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F ν) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G ν)
    (hodd : (∀ᵐ ω ∂ν, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂ν, G (JZ ω) = -G ω) :
    |∫ ω, F ω * G ω ∂ν| ≤ Real.exp (-(kappa d * t / β)) * √(∫ ω, F ω ^ 2 ∂ν) * √(∫ ω, G ω ^ 2 ∂ν) := by
  have := hμ.proba
  have : ν.HaveLebesgueDecomposition μ := Measure.haveLebesgueDecomposition_of_sigmaFinite ν μ
  have hJν := ep_etat_JZ hd hβ hμ hνμ j hν
  have hpaire := racine_paire hd hβ hμ j hν
  have hh := racine_memLp (μ := μ) (ν := ν)
  have hinv : ∀ s : ℤ, racine μ ν ∘ monte j s =ᵐ[μ] racine μ ν := fun s => racine_invariante (hμ.mp_decale _).map_eq (hν s)
  -- une fonction de `L²(ν)`, multipliée par la racine de la densité
  have key : ∀ {P : Set (SiteZ d)} {F' : ChampZ d → ℝ}, (∀ R : ℕ, ∃ s : ℤ, ∀ x : SiteZ d, (x j).natAbs ≤ R → x + Pi.single j s ∈ P) →
      StronglyMeasurable[tribu P] F' → MemLp F' 2 ν → AEStronglyMeasurable[tribu P] (fun ω => F' ω * racine μ ν ω) μ ∧ MemLp (fun ω => F' ω * racine μ ν ω) 2 μ := by
    intro P F' hP hF' hF'2
    have h1 : AEStronglyMeasurable[tribu P] (fun ω => F' ω * racine μ ν ω) μ := hF'.aestronglyMeasurable.mul (ep_invariante_region hμ j hh hinv hP)
    refine ⟨h1, (memLp_two_iff_integrable_sq (h1.mono (tribu_le P))).2 ?_⟩
    have h2 := (integrable_toReal_rnDeriv_mul_iff hνμ (f := fun ω => F' ω ^ 2)).2 hF'2.integrable_sq
    refine h2.congr (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [mul_pow, racine_sq, mul_comm]
  have hcarre : ∀ F' : ChampZ d → ℝ, ∫ ω, (F' ω * racine μ ν ω) ^ 2 ∂μ = ∫ ω, F' ω ^ 2 ∂ν := by
    intro F'
    rw [← integral_toReal_rnDeriv_mul hνμ]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [mul_pow, racine_sq, mul_comm]
  have himp : ∀ {F' : ChampZ d → ℝ}, (∀ᵐ ω ∂ν, F' (JZ ω) = -F' ω) → ∀ᵐ ω ∂μ, F' (JZ ω) * racine μ ν (JZ ω) = -(F' ω * racine μ ν ω) := by
    intro F' h
    filter_upwards [Measure.ae_rnDeriv_ne_zero_imp_of_ae μ h, hpaire] with ω h1 h2
    have h3 : racine μ ν (JZ ω) = racine μ ν ω := h2
    rw [h3]
    by_cases h4 : ν.rnDeriv μ ω = 0
    · have h5 : racine μ ν ω = 0 := by rw [racine, h4, ENNReal.toReal_zero, Real.sqrt_zero]
      rw [h5, mul_zero, mul_zero, neg_zero]
    · rw [h1 h4, neg_mul]
  obtain ⟨F', hF'm, hFF'⟩ := hFm
  obtain ⟨G', hG'm, hGG'⟩ := hGm
  obtain ⟨hf1, hf2⟩ := key (ep_region_bas j) hF'm (hF.ae_eq hFF')
  obtain ⟨hg1, hg2⟩ := key (ep_region_haut j t) hG'm (hG.ae_eq hGG')
  have h := ecrantage_reel hd hβ hμ j t hf2 hg2 hf1 hg1
    (hodd.imp (fun h => himp (ep_impaire_congr hJν hFF' h)) fun h => himp (ep_impaire_congr hJν hGG' h))
  rw [hcarre, hcarre] at h
  have e1 : ∫ ω, F ω * G ω ∂ν = ∫ ω, F' ω * racine μ ν ω * (G' ω * racine μ ν ω) ∂μ := by
    have h1 : ∫ ω, F ω * G ω ∂ν = ∫ ω, F' ω * G' ω ∂ν := integral_congr_ae (by filter_upwards [hFF', hGG'] with ω h1 h2; rw [h1, h2])
    rw [h1, ← integral_toReal_rnDeriv_mul hνμ]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [← racine_sq]
    ring
  have e2 : ∫ ω, F ω ^ 2 ∂ν = ∫ ω, F' ω ^ 2 ∂ν := integral_congr_ae (by filter_upwards [hFF'] with ω h1; rw [h1])
  have e3 : ∫ ω, G ω ^ 2 ∂ν = ∫ ω, G' ω ^ 2 ∂ν := integral_congr_ae (by filter_upwards [hGG'] with ω h1; rw [h1])
  rw [e1, e2, e3]
  exact h

end Etat

end Ecran
