/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Two-point bound, monomials, and Proposition 2.1 of the text with its published constant.
Part 9 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Counting
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
/-! ## 8 bis. Les deux énoncés principaux de volume fini

La constante `kappa d` est plus grande que celle du texte publié (doi 10.5281/zenodo.25694870) : `kappa 2 ≈ 1,03·10⁻²²` contre `c_2 ≈ 8,3·10⁻²⁵`. La proposition 2.1 publiée, avec son préfacteur et sa constante, est donc le corollaire `proposition_2_1`. -/

section Principal
variable {d : ℕ} {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-! ### Des spins `φ` de la boule aux champs `V` du modèle -/

theorem g8a_versBoule_continue : Continuous versBoule := Continuous.subtype_mk continuous_subtype_val _

/-- À `r = 0` les spins sont des éléments de SU(2) de loi de Haar : `∏ m₀` est l'image de `∏ haar`. -/
theorem g8a_spins {m : ℕ → Measure Boule} (hm : Famille m) {F : (Site N → Boule) → ℝ} (hF : Continuous F) :
    ∫ φ, F φ ∂(Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) = ∫ V : ChampV N, F (fun x => versBoule (V x)) ∂mesV N := by
  have h1 : Measurable versBoule := g8a_versBoule_continue.measurable
  have e : (Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) = (mesV N).map fun (V : ChampV N) x => versBoule (V x) := by
    unfold mesV
    rw [Measure.pi_map_pi fun _ => h1.aemeasurable]
    exact congrArg Measure.pi (funext fun _ => hm.sphere)
  rw [e]
  exact integral_map (Measurable.of_eval fun x => h1.comp (measurable_pi_apply x)).aemeasurable hF.aestronglyMeasurable

theorem g8a_energie_spins_continue (β : ℝ) (U : ChampU N) : Continuous fun φ : Site N → Boule => energie β U fun x => (φ x : HH) := by
  have hφ : ∀ x : Site N, Continuous fun φ : Site N → Boule => (φ x : HH) := fun x => continuous_subtype_val.comp (continuous_apply x)
  unfold energie
  exact continuous_const.mul (continuous_finsetSum _ fun l _ => (hφ _).inner ((continuous_const.mul (hφ _)).mul continuous_const))

/-- `W_r(U) > 0`, pour tout champ `U`. -/
theorem g8a_W_pos {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) : 0 < W m β U r := by
  have := fun x => hm.finie (r x)
  have : NeZero (Measure.pi fun x => m (r x)) := ⟨fun h => by
    have h1 : (Measure.pi fun x => m (r x)) Set.univ = 0 := by rw [h]; rfl
    rw [Measure.pi_univ, Finset.prod_eq_zero_iff] at h1
    obtain ⟨x, -, hx⟩ := h1
    exact hm.non_nulle (r x) (Measure.measure_univ_eq_zero.1 hx)⟩
  exact integral_exp_pos ((Real.continuous_exp.comp (g8a_energie_spins_continue β U)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))

/-- Une moyenne à `U` fixé, lue sur les spins de la boule : le facteur `e^{βS}` se simplifie. -/
theorem g8a_moyV {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) {F : (Site N → HH) → ℝ} (hF : Continuous F) :
    ∫ V, F (fun x => (V x : HH)) * poids β U V ∂mesV N = Real.exp (β * actionU U) *
      ∫ φ, F (fun x => (φ x : HH)) * Real.exp (energie β U fun x => (φ x : HH)) ∂(Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) := by
  have hc : Continuous fun φ : Site N → Boule => F (fun x => (φ x : HH)) * Real.exp (energie β U fun x => (φ x : HH)) :=
    (hF.comp (continuous_pi fun x => continuous_subtype_val.comp (continuous_apply x))).mul (Real.continuous_exp.comp (g8a_energie_spins_continue β U))
  rw [g8a_spins hm hc, ← integral_const_mul]
  refine integral_congr_ae (ae_of_all _ fun V => ?_)
  show F (fun x => (V x : HH)) * poids β U V = Real.exp (β * actionU U) * (F (fun x => (V x : HH)) * Real.exp (energie β U fun x => (V x : HH)))
  rw [energie_spins, poids, mul_add, Real.exp_add]
  ring

/-- **(A)** Deux sources vectorielles, avec un maximum sur les directions `a`, `b` pris à `U` fixé (donc la norme d'opérateur de `⟨v_x ⊗ v_y⟩`).
Preuve : `d = d' + 2` ; `energie_spins`, `developpement` avec une seule source dans `Q`, `borne_ponctuelle`, `noyauMarches_moyenne`. -/
theorem deux_points (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) :
    ∃ K : ChampU N → ℝ, Integrable K (margeU N β) ∧
      (∀ U (a b : HH), a.re = 0 → b.re = 0 → ‖a‖ ≤ 1 → ‖b‖ ≤ 1 →
        |moyV β U (fun V => inner ℝ a (V x : HH) * inner ℝ b (V y : HH))| ≤ K U) ∧
      ∫ U, K U ∂margeU N β ≤ 2 * Real.exp (-(kappa d * distance x y / β)) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le' hd
  obtain ⟨m, hm⟩ := famille_existe
  have hβ0 : 0 ≤ β := by linarith
  have hN2 : ∀ i, 2 ≤ N i := fun i => le_trans (by norm_num) (hN i)
  have hZ : 0 < Z N β := by
    obtain ⟨h0, h1, -⟩ := poidsMoyen_encadrement hN hm hβ0 (0 : Site N → ℕ) 0
    exact h1 ▸ h0
  -- la normalisation à `U` fixé
  have hnorm : ∀ U : ChampU N, ∫ V, poids β U V ∂mesV N = Real.exp (β * actionU U) * W m β U 0 := fun U => by
    have h := g8a_moyV hm β U (F := fun _ => 1) continuous_const
    simp only [one_mul] at h
    exact h
  obtain ⟨hi, hK⟩ := noyauMarches_moyenne hN hm hβ x y
  let K : ChampU N → ℝ := fun U => noyauMarches m β x y U / W m β U 0
  -- la densité de `margeU`, puis `K` contre cette densité
  let ρ : ChampU N → ℝ := fun U => (∫ V, poids β U V ∂mesV N) / Z N β
  have hρ0 : ∀ U, 0 ≤ ρ U := fun U => by
    simp only [ρ, hnorm]
    exact div_nonneg (mul_nonneg (Real.exp_pos _).le (g8a_W_pos hm β U 0).le) hZ.le
  have hρm : Measurable ρ := by
    simp only [ρ, hnorm]
    exact ((Real.continuous_exp.comp (continuous_const.mul g8a_action_continue)).measurable.mul (g8a_W_mesurable hm β 0)).div_const _
  have hfini : ∀ᵐ U ∂mesU N, ENNReal.ofReal (ρ U) < ⊤ := ae_of_all _ fun U => ENNReal.ofReal_lt_top
  have hρK : (fun U => (ENNReal.ofReal (ρ U)).toReal • K U) = fun U => (Z N β)⁻¹ * (Real.exp (β * actionU U) * noyauMarches m β x y U) := by
    funext U
    have hW := (g8a_W_pos hm β U 0).ne'
    rw [ENNReal.toReal_ofReal (hρ0 U), smul_eq_mul]
    simp only [ρ, K, hnorm]
    field_simp
  refine ⟨K, ?_, fun U a b ha _ ha1 hb1 => ?_, ?_⟩
  · refine (integrable_withDensity_iff_integrable_smul' hρm.ennreal_ofReal hfini).2 ?_
    rw [hρK]
    exact hi.const_mul _
  · -- développement avec la seule source `(y, b)`
    have hdev := developpement hm hN2 hβ0 U (fun _ : Unit => y) (fun _ => b) (fun _ => hb1) 0 x a ha1 {()}
    simp only [Finset.sum_singleton, Finset.erase_singleton, zero_add] at hdev
    have hI : ∀ r : Site N → ℕ, I m β U r (fun _ : Unit => y) (fun _ => b) ∅ = W m β U r := fun r => by
      unfold I W
      simp only [Finset.prod_empty, one_mul]
    simp only [hI] at hdev
    have hborne := borne_ponctuelle hN hm hβ U x y (W m β U) (fun r => (abs_of_pos (g8a_W_pos hm β U r)).le) a b ha ha1 hb1
    rw [hdev.tsum_eq] at hborne
    have hF : Continuous fun φ : Site N → HH => (inner ℝ a (φ x) : ℝ) * inner ℝ b (φ y) :=
      (continuous_const.inner (continuous_apply x)).mul (continuous_const.inner (continuous_apply y))
    have hnum : ∫ V : ChampV N, (inner ℝ a (V x : HH) : ℝ) * inner ℝ b (V y : HH) * poids β U V ∂mesV N
        = Real.exp (β * actionU U) * I1 m β U 0 x a (fun _ : Unit => y) (fun _ => b) {()} := by
      rw [g8a_moyV hm β U hF]
      unfold I1
      simp only [Finset.prod_singleton]
    unfold moyV
    rw [hnum, hnorm, mul_div_mul_left _ _ (Real.exp_pos _).ne', abs_div, abs_of_pos (g8a_W_pos hm β U 0)]
    exact div_le_div_of_nonneg_right hborne (g8a_W_pos hm β U 0).le
  · have h : ∫ U, K U ∂margeU N β = ∫ U, (ENNReal.ofReal (ρ U)).toReal • K U ∂mesU N :=
      integral_withDensity_eq_integral_toReal_smul hρm.ennreal_ofReal hfini K
    rw [h, hρK, integral_const_mul, inv_mul_le_iff₀ hZ]
    exact hK.trans (le_of_eq (by ring))

/-! ### Outils de `monomes` : des spins de la boule aux champs `V`, puis à la loi marginale de `U`

Les cinq premiers lemmes reprennent, sous d'autres noms, des lemmes déjà prouvés plus haut. -/

omit [∀ i, NeZero (N i)] in
theorem g8b_versBoule_continue : Continuous versBoule :=
  continuous_induced_rng.2 (show Continuous fun u : SU2 => (u : HH) from continuous_subtype_val)

/-- À `r = 0` les spins sont des éléments de SU(2) de loi de Haar : `∏ m₀` est l'image de `∏ haar`. -/
theorem g8b_spins {m : ℕ → Measure Boule} (hm : Famille m) {F : (Site N → Boule) → ℝ} (hF : Continuous F) :
    ∫ φ, F φ ∂(Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) = ∫ V : ChampV N, F (fun x => versBoule (V x)) ∂mesV N := by
  have h1 : Measurable versBoule := g8b_versBoule_continue.measurable
  have e : (Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) = (mesV N).map fun (V : ChampV N) x => versBoule (V x) := by
    unfold mesV
    rw [Measure.pi_map_pi fun _ => h1.aemeasurable]
    exact congrArg Measure.pi (funext fun _ => hm.sphere)
  rw [e]
  exact integral_map (Measurable.of_eval fun x => h1.comp (measurable_pi_apply x)).aemeasurable hF.aestronglyMeasurable

theorem g8b_energie_continue (β : ℝ) (U : ChampU N) : Continuous fun φ : Site N → Boule => energie β U fun x => (φ x : HH) := by
  have hφ : ∀ x : Site N, Continuous fun φ : Site N → Boule => (φ x : HH) := fun x => continuous_subtype_val.comp (continuous_apply x)
  unfold energie
  exact continuous_const.mul (continuous_finsetSum _ fun l _ => (hφ _).inner ((continuous_const.mul (hφ _)).mul continuous_const))

/-- Une intégrale sur `V` à `U` fixé, lue sur les spins de la boule : le facteur `e^{βS}` sort. -/
theorem g8b_numerateur {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) {F : (Site N → HH) → ℝ} (hF : Continuous F) :
    ∫ V, F (fun x => (V x : HH)) * poids β U V ∂mesV N = Real.exp (β * actionU U) *
      ∫ φ, F (fun x => (φ x : HH)) * Real.exp (energie β U fun x => (φ x : HH)) ∂(Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) := by
  have hc : Continuous fun φ : Site N → Boule => F (fun x => (φ x : HH)) * Real.exp (energie β U fun x => (φ x : HH)) :=
    (hF.comp (continuous_pi fun x => continuous_subtype_val.comp (continuous_apply x))).mul (Real.continuous_exp.comp (g8b_energie_continue β U))
  rw [g8b_spins hm hc, ← integral_const_mul]
  refine integral_congr_ae (ae_of_all _ fun V => ?_)
  show F (fun x => (V x : HH)) * poids β U V = Real.exp (β * actionU U) * (F (fun x => (V x : HH)) * Real.exp (energie β U fun x => (V x : HH)))
  rw [energie_spins, poids, mul_add, Real.exp_add]
  ring

/-- `|I_r(Q)| ≤ W_r` si les sources sont bornées par 1. -/
theorem g8b_I_le_W {ι : Type*} {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (p : ι → Site N) {a : ι → HH}
    (ha : ∀ α, ‖a α‖ ≤ 1) (Q : Finset ι) : |I m β U r p a Q| ≤ W m β U r := by
  have := fun x => hm.finie (r x)
  have hi : Integrable (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) (Measure.pi fun y => m (r y)) :=
    (Real.continuous_exp.comp (g8b_energie_continue β U)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h1 : ∀ (α : ι) (φ : Site N → Boule), |inner ℝ (a α) (φ (p α) : HH)| ≤ 1 := fun α φ =>
    (abs_real_inner_le_norm _ _).trans ((mul_le_of_le_one_left (norm_nonneg _) (ha α)).trans (mem_closedBall_zero_iff.1 (φ (p α)).2))
  unfold I W
  rw [← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le hi (ae_of_all _ fun φ => ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _), Finset.abs_prod]
  exact mul_le_of_le_one_left (Real.exp_pos _).le (Finset.prod_le_one₀ (fun _ _ => abs_nonneg _) fun α _ => h1 α φ)

/-- Le poids est continu en les deux champs à la fois. -/
theorem g8b_poids_continue (β : ℝ) : Continuous fun q : ChampU N × ChampV N => poids β q.1 q.2 := by
  have hU : ∀ l : Lien N, Continuous fun q : ChampU N × ChampV N => q.1 l := fun l => (continuous_apply l).comp continuous_fst
  have hV : ∀ x : Site N, Continuous fun q : ChampU N × ChampV N => q.2 x := fun x => (continuous_apply x).comp continuous_snd
  have hre : Continuous fun u : SU2 => (u : HH).re := Quaternion.continuous_re.comp continuous_subtype_val
  have h1 : Continuous fun q : ChampU N × ChampV N => actionU q.1 := by
    unfold actionU
    refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
    by_cases h : μ < ν
    · simp only [h, ite_true]
      exact hre.comp ((((hU _).mul (hU _)).mul (hU _).inv).mul (hU _).inv)
    · simp only [h, ite_false]
      exact continuous_const
  have h2 : Continuous fun q : ChampU N × ChampV N => actionV q.1 q.2 := by
    unfold actionV
    exact continuous_finsetSum _ fun l _ => hre.comp ((((hV _).mul (hU _)).mul (hV _).inv).mul (hU _).inv)
  exact Real.continuous_exp.comp (continuous_const.mul (h1.add h2))

theorem g8b_probaU : IsProbabilityMeasure (mesU N) := by unfold mesU; infer_instance

theorem g8b_probaV : IsProbabilityMeasure (mesV N) := by unfold mesV; infer_instance

/-- Donnée à la main : la recherche d'instance se perd d'abord dans `Countable (ChampV N)`. -/
theorem g8b_sfiniV : SFinite (mesV N) := by
  have := g8b_probaV (N := N)
  exact @instSFiniteOfSigmaFinite _ _ _ inferInstance

theorem g8b_poids_integrable (β : ℝ) (U : ChampU N) : Integrable (fun V : ChampV N => poids β U V) (mesV N) := by
  have := g8b_probaV (N := N)
  have h0 : Continuous fun V : ChampV N => ((U, V) : ChampU N × ChampV N) := Continuous.prodMk_right U
  have h1 := (g8b_poids_continue (N := N) β).comp h0
  exact h1.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

theorem g8b_poids_pos (β : ℝ) (U : ChampU N) : 0 < ∫ V, poids β U V ∂mesV N := by
  have := g8b_probaV (N := N)
  have h := g8b_poids_integrable β U
  unfold poids at h ⊢
  exact integral_exp_pos h

theorem g8b_poids_integrable_deux (β : ℝ) : Integrable (fun q : ChampU N × ChampV N => poids β q.1 q.2) ((mesU N).prod (mesV N)) := by
  have := g8b_probaU (N := N)
  have := g8b_probaV (N := N)
  exact (g8b_poids_continue β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

theorem g8b_Z_pos (β : ℝ) : 0 < Z N β := by
  have := g8b_probaU (N := N)
  have := g8b_probaV (N := N)
  have := g8b_sfiniV (N := N)
  have h := g8b_poids_integrable_deux (N := N) β
  have e : Z N β = ∫ q : ChampU N × ChampV N, poids β q.1 q.2 ∂(mesU N).prod (mesV N) := (integral_prod _ h).symm
  rw [e]
  unfold poids at h ⊢
  exact integral_exp_pos h

/-- **Loi marginale.** Le dénominateur de `moyV` et la densité de `margeU` se compensent : `∫ |⟨F⟩_{V|U}| dμ_U = Z⁻¹ ∫ |∫ F e^{β(S+E)} dV| dU`. -/
theorem g8b_marge {β : ℝ} (hZ : 0 < Z N β) (F : ChampV N → ℝ) :
    ∫ U, |moyV β U F| ∂margeU N β = (Z N β)⁻¹ * ∫ U, |∫ V, F V * poids β U V ∂mesV N| ∂mesU N := by
  have := g8b_sfiniV (N := N)
  have hpos := g8b_poids_pos (N := N) β
  have hsm : StronglyMeasurable (Function.uncurry fun (U : ChampU N) (V : ChampV N) => poids β U V) := (g8b_poids_continue β).stronglyMeasurable
  have hmes : Measurable fun U : ChampU N => (∫ V, poids β U V ∂mesV N) / Z N β := (hsm.integral_prod_right (ν := mesV N)).measurable.div_const _
  unfold margeU
  rw [integral_withDensity_eq_integral_toReal_smul hmes.ennreal_ofReal (ae_of_all _ fun _ => ENNReal.ofReal_lt_top), ← integral_const_mul]
  refine integral_congr_ae (ae_of_all _ fun U => ?_)
  have h := (hpos U).ne'
  show (ENNReal.ofReal ((∫ V, poids β U V ∂mesV N) / Z N β)).toReal • |moyV β U F| = (Z N β)⁻¹ * |∫ V, F V * poids β U V ∂mesV N|
  rw [ENNReal.toReal_ofReal (div_nonneg (hpos U).le hZ.le), smul_eq_mul, moyV, abs_div, abs_of_pos (hpos U)]
  field_simp

/-- Base `1, i, j, k`. -/
def g8b_base : Fin 4 → HH := ![⟨1, 0, 0, 0⟩, ⟨0, 1, 0, 0⟩, ⟨0, 0, 1, 0⟩, ⟨0, 0, 0, 1⟩]

omit [∀ i, NeZero (N i)] in
/-- Les coordonnées sont les produits scalaires avec la base ; seul le premier vecteur est scalaire. -/
theorem g8b_base_proprietes (j : Fin 4) :
    (∀ v : HH, coord v j = inner ℝ (g8b_base j) v) ∧ ‖g8b_base j‖ = 1 ∧ (j ≠ 0 → (g8b_base j).re = 0) ∧ (j = 0 → g8b_base j = 1) := by
  have hn : ∀ v : HH, v.re ^ 2 + v.imI ^ 2 + v.imJ ^ 2 + v.imK ^ 2 = 1 → ‖v‖ = 1 := fun v hv => by
    have h : ‖v‖ * ‖v‖ = 1 := by rw [← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def', hv]
    nlinarith [norm_nonneg v]
  refine ⟨fun v => ?_, hn _ ?_, fun h => ?_, fun h => ?_⟩
  · rw [Quaternion.inner_def, Quaternion.re_mul]
    fin_cases j <;> simp [coord, g8b_base]
  · fin_cases j <;> simp [g8b_base]
  · fin_cases j <;> simp [g8b_base] at h ⊢
  · subst h
    ext <;> simp [g8b_base]

/-- **(B)** `q` facteurs ; nombre impair de coordonnées vectorielles dans `A` et dans `B` (`1 ≤ D` rend `A` et `B` disjoints).
Preuve : `appariement` avec `Q = univ`, puis `borne_ponctuelle` et `noyauMarches_moyenne` pour chaque paire. -/
theorem monomes (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β)
    {A B : Set (Site N)} {D : ℕ} (hD1 : 1 ≤ D) (hD : ∀ x ∈ A, ∀ y ∈ B, D ≤ distance x y)
    {q : ℕ} (x : Fin q → Site N) (i : Fin q → Fin 4) (hx : ∀ α, x α ∈ A ∪ B)
    (hA : Odd {α | x α ∈ A ∧ i α ≠ 0}.ncard) (hB : Odd {α | x α ∈ B ∧ i α ≠ 0}.ncard) :
    ∫ U, |moyV β U (fun V => ∏ α, coord (V (x α)) (i α))| ∂margeU N β
      ≤ (q : ℝ) ^ 2 / 2 * Real.exp (-(kappa d * D / β)) := by
  classical
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le' hd
  obtain ⟨m, hm⟩ := famille_existe
  have hβ0 : 0 < β := by linarith
  have hZ : 0 < Z N β := g8b_Z_pos β
  -- les sources : `a α` est le vecteur de base de la coordonnée `i α`
  let a : Fin q → HH := fun α => g8b_base (i α)
  let vA : Finset (Fin q) := Finset.univ.filter fun α => x α ∈ A ∧ i α ≠ 0
  let vB : Finset (Fin q) := Finset.univ.filter fun α => x α ∈ B ∧ i α ≠ 0
  have hA' : Odd vA.card := by
    rw [← Set.ncard_coe_finset, Finset.coe_filter]
    simpa only [Finset.mem_univ, true_and] using hA
  have hB' : Odd vB.card := by
    rw [← Set.ncard_coe_finset, Finset.coe_filter]
    simpa only [Finset.mem_univ, true_and] using hB
  have hAB : Disjoint vA vB := by
    refine Finset.disjoint_left.2 fun α h h' => ?_
    have h1 := hD _ (Finset.mem_filter.1 h).2.1 _ (Finset.mem_filter.1 h').2.1
    have h2 : distance (x α) (x α) = 0 := by simp only [distance, sub_self, ZMod.valMinAbs_zero, Int.natAbs_zero, Finset.sum_const_zero]
    omega
  have hvec : ∀ α ∈ vA ∪ vB, (a α).re = 0 ∧ ‖a α‖ = 1 := by
    intro α h
    have h1 : i α ≠ 0 := (Finset.mem_union.1 h).elim (fun h => (Finset.mem_filter.1 h).2.2) fun h => (Finset.mem_filter.1 h).2.2
    exact ⟨(g8b_base_proprietes (i α)).2.2.1 h1, (g8b_base_proprietes (i α)).2.1⟩
  have hsca : ∀ α ∈ Finset.univ \ (vA ∪ vB), a α = 1 := by
    intro α h
    refine (g8b_base_proprietes (i α)).2.2.2 ?_
    by_contra h1
    refine (Finset.mem_sdiff.1 h).2 (Finset.mem_union.2 ?_)
    exact (hx α).imp (fun h2 => Finset.mem_filter.2 ⟨Finset.mem_univ _, h2, h1⟩) fun h2 => Finset.mem_filter.2 ⟨Finset.mem_univ _, h2, h1⟩
  -- à `U` fixé : `appariement`, puis `borne_ponctuelle` pour chaque paire
  have hI : ∀ U : ChampU N, |I m β U 0 x a Finset.univ| ≤ ∑ α ∈ vA, ∑ α' ∈ vB, noyauMarches m β (x α) (x α') U := by
    intro U
    obtain ⟨w, hw1, hw2⟩ := appariement hN hm hβ0.le U x a Finset.univ vA vB hAB (Finset.subset_univ _) hvec hsca hA' hB'
    rw [hw2 0]
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun α hα => ?_)
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun α' hα' => ?_)
    simp only [zero_add]
    have h1 := hvec α (Finset.mem_union_left _ hα)
    have h2 := hvec α' (Finset.mem_union_right _ hα')
    exact borne_ponctuelle hN hm hβ U (x α) (x α') (w α α')
      (fun r => (hw1 α hα α' hα' r).trans ((le_abs_self _).trans (g8b_I_le_W hm β U r x (fun _ => norm_one.le) _))) (a α) (a α') h1.1 h1.2.le h2.2.le
  have hnum : ∀ U : ChampU N, |∫ V, (∏ α, coord (V (x α)) (i α)) * poids β U V ∂mesV N|
      ≤ ∑ α ∈ vA, ∑ α' ∈ vB, Real.exp (β * actionU U) * noyauMarches m β (x α) (x α') U := by
    intro U
    have hF : Continuous fun φ : Site N → HH => ∏ α, (inner ℝ (a α) (φ (x α)) : ℝ) :=
      continuous_finsetProd _ fun α _ => continuous_const.inner (continuous_apply _)
    have e : ∫ V, (∏ α, coord (V (x α)) (i α)) * poids β U V ∂mesV N = Real.exp (β * actionU U) * I m β U 0 x a Finset.univ := by
      simp only [fun α (v : HH) => (g8b_base_proprietes (i α)).1 v]
      exact g8b_numerateur hm β U hF
    rw [e, abs_mul, abs_of_pos (Real.exp_pos _)]
    simp only [← Finset.mul_sum]
    exact mul_le_mul_of_nonneg_left (hI U) (Real.exp_pos _).le
  -- on intègre contre la loi marginale de `U`
  have hK := fun α α' : Fin q => noyauMarches_moyenne hN hm hβ (x α) (x α')
  have hκ : 0 ≤ kappa (d + 2) := by unfold kappa; positivity
  let E : ℝ := Real.exp (-(kappa (d + 2) * D / β))
  have hE : ∀ α ∈ vA, ∀ α' ∈ vB, 2 * Real.exp (-(kappa (d + 2) * distance (x α) (x α') / β)) * Z N β ≤ 2 * E * Z N β := by
    intro α hα α' hα'
    have h1 : (D : ℝ) ≤ distance (x α) (x α') := by exact_mod_cast hD _ (Finset.mem_filter.1 hα).2.1 _ (Finset.mem_filter.1 hα').2.1
    have h2 : Real.exp (-(kappa (d + 2) * distance (x α) (x α') / β)) ≤ E :=
      Real.exp_le_exp.2 (neg_le_neg (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h1 hκ) hβ0.le))
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left h2 zero_le_two) hZ.le
  have hint : ∫ U, |∫ V, (∏ α, coord (V (x α)) (i α)) * poids β U V ∂mesV N| ∂mesU N ≤ vA.card * (vB.card * (2 * E * Z N β)) := by
    calc ∫ U, |∫ V, (∏ α, coord (V (x α)) (i α)) * poids β U V ∂mesV N| ∂mesU N
        ≤ ∫ U, ∑ α ∈ vA, ∑ α' ∈ vB, Real.exp (β * actionU U) * noyauMarches m β (x α) (x α') U ∂mesU N :=
          integral_mono_of_nonneg (ae_of_all _ fun _ => abs_nonneg _)
            (integrable_finsetSum _ fun α _ => integrable_finsetSum _ fun α' _ => (hK α α').1) (ae_of_all _ hnum)
      _ = ∑ α ∈ vA, ∑ α' ∈ vB, ∫ U, Real.exp (β * actionU U) * noyauMarches m β (x α) (x α') U ∂mesU N := by
          rw [integral_finsetSum _ fun α _ => integrable_finsetSum _ fun α' _ => (hK α α').1]
          exact Finset.sum_congr rfl fun α _ => integral_finsetSum _ fun α' _ => (hK α α').1
      _ ≤ ∑ _α ∈ vA, ∑ _α' ∈ vB, 2 * E * Z N β :=
          Finset.sum_le_sum fun α hα => Finset.sum_le_sum fun α' hα' => (hK α α').2.trans (hE α hα α' hα')
      _ = vA.card * (vB.card * (2 * E * Z N β)) := by simp only [Finset.sum_const, nsmul_eq_mul]
  -- au plus `q² / 4` paires
  have hcard : (vA.card : ℝ) + vB.card ≤ q := by
    have h : vA.card + vB.card ≤ q := by
      rw [← Finset.card_union_of_disjoint hAB]
      exact (Finset.card_le_univ _).trans_eq (Fintype.card_fin q)
    exact_mod_cast h
  have hpaires : (vA.card : ℝ) * vB.card * 2 ≤ (q : ℝ) ^ 2 / 2 := by
    have h1 : (0 : ℝ) ≤ vA.card := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ vB.card := Nat.cast_nonneg _
    nlinarith [sq_nonneg ((vA.card : ℝ) - vB.card), mul_self_le_mul_self (add_nonneg h1 h2) hcard]
  rw [g8b_marge hZ, inv_mul_le_iff₀ hZ]
  refine hint.trans ?_
  calc (vA.card : ℝ) * (vB.card * (2 * E * Z N β)) = vA.card * vB.card * 2 * (E * Z N β) := by ring
    _ ≤ (q : ℝ) ^ 2 / 2 * (E * Z N β) := mul_le_mul_of_nonneg_right hpaires (mul_nonneg (Real.exp_pos _).le hZ.le)
    _ = Z N β * ((q : ℝ) ^ 2 / 2 * E) := by ring

/-- La constante `c_d` du texte publié, équation (3.1) (`L_* = 8d + 8`), écrite sans racine : `a_*² = 2⁻²⁸ · 3/(d+1)`. -/
def cPublie (d : ℕ) : ℝ :=
  let ρ : ℝ := ((2 * (8 * (d : ℝ) + 8 + 9 / 4))⁻¹) ^ 8
  ρ / (1 + 3 * ρ) * (3 / ((d + 1) * 2 ^ 28)) / 78

/-- `κ_d ≥ c_d` : rationnel. `88d+9 ≤ (11/2)(16d+41/2)` et `4d+7 ≤ 5(d+1)`. -/
theorem cPublie_le_kappa (hd : 2 ≤ d) : cPublie d ≤ kappa d := by
  have h2 : (2 : ℝ) ≤ d := by exact_mod_cast hd
  obtain ⟨P, hPd⟩ : ∃ P : ℝ, P = 2 * (8 * (d : ℝ) + 8 + 9 / 4) := ⟨_, rfl⟩
  have hP : 0 < P := by rw [hPd]; positivity
  have hρ : 0 < P⁻¹ ^ 8 := by positivity
  have h1 : P⁻¹ ^ 8 / (1 + 3 * P⁻¹ ^ 8) ≤ P⁻¹ ^ 8 := div_le_self hρ.le (by linarith)
  have h3 : (0 : ℝ) < 3 / ((d + 1) * 2 ^ 28) := by positivity
  -- `88 d + 9 ≤ (11/2) P` et `4 d + 7 ≤ 5 (d + 1)`
  have h4 : (88 * (d : ℝ) + 9) ^ 8 ≤ (11 / 2 * P) ^ 8 := pow_le_pow_left₀ (by positivity) (by linarith) 8
  have h5 : 945 * (4 * (d : ℝ) + 7) * (88 * d + 9) ^ 8 ≤ 945 * (5 * (d + 1)) * (11 / 2 * P) ^ 8 :=
    mul_le_mul (by linarith) h4 (by positivity) (by positivity)
  calc cPublie d = P⁻¹ ^ 8 / (1 + 3 * P⁻¹ ^ 8) * (3 / ((d + 1) * 2 ^ 28)) / 78 := by rw [hPd]; rfl
    _ ≤ P⁻¹ ^ 8 * (3 / ((d + 1) * 2 ^ 28)) / 78 := div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right h1 h3.le) (by norm_num)
    _ = 3 / (78 * 2 ^ 28) * (1 / ((d + 1) * P ^ 8)) := by field_simp
    _ ≤ 2 / (945 * 5 * (11 / 2) ^ 8) * (1 / ((d + 1) * P ^ 8)) := mul_le_mul_of_nonneg_right (by norm_num) (by positivity)
    _ = 2 / (945 * (5 * (d + 1)) * (11 / 2 * P) ^ 8) := by rw [mul_pow]; field_simp
    _ ≤ 2 / (945 * (4 * d + 7) * (88 * d + 9) ^ 8) := div_le_div_of_nonneg_left zero_le_two (by positivity) h5
    _ = kappa d := rfl

/-- Une fonction de `V` bornée par 1 a une moyenne bornée par 1, à `U` fixé puis en moyenne sur `U`. -/
theorem g8b_moyenne_le_un (β : ℝ) {F : ChampV N → ℝ} (hF : ∀ V, |F V| ≤ 1) : ∫ U, |moyV β U F| ∂margeU N β ≤ 1 := by
  have := g8b_sfiniV (N := N)
  have hZ : 0 < Z N β := g8b_Z_pos β
  rw [g8b_marge hZ, inv_mul_le_iff₀ hZ, mul_one]
  refine integral_mono_of_nonneg (ae_of_all _ fun _ => abs_nonneg _) (g8b_poids_integrable_deux β).integral_prod_left (ae_of_all _ fun U => ?_)
  show |∫ V, F V * poids β U V ∂mesV N| ≤ ∫ V, poids β U V ∂mesV N
  rw [← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le (g8b_poids_integrable β U) (ae_of_all _ fun V => ?_)
  have h : 0 < poids β U V := Real.exp_pos _
  rw [Real.norm_eq_abs, abs_mul, abs_of_pos h]
  exact mul_le_of_le_one_left h.le (hF V)

omit [∀ i, NeZero (N i)] in
/-- Les coordonnées d'un élément de SU(2) sont dans `[-1, 1]`. -/
theorem g8b_coord_borne (v : SU2) (j : Fin 4) : |coord (v : HH) j| ≤ 1 := by
  have hv : ‖(v : HH)‖ = 1 := CStarRing.norm_of_mem_unitary v.2
  rw [(g8b_base_proprietes j).1]
  refine (abs_real_inner_le_norm _ _).trans ?_
  rw [(g8b_base_proprietes j).2.1, hv, one_mul]

/-- **Proposition 2.1 du texte publié**, préfacteur et constante compris. `monomes` et `cPublie_le_kappa` ; `D = 0` à part (membre de gauche `≤ 1`). -/
theorem proposition_2_1 (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β)
    {A B : Set (Site N)} (hAB : Disjoint A B) {D : ℕ} (hD : ∀ x ∈ A, ∀ y ∈ B, D ≤ distance x y)
    {q : ℕ} (x : Fin q → Site N) (i : Fin q → Fin 4) (hx : ∀ α, x α ∈ A ∪ B)
    (hA : Odd {α | x α ∈ A ∧ i α ≠ 0}.ncard) (hB : Odd {α | x α ∈ B ∧ i α ≠ 0}.ncard) :
    ∫ U, |moyV β U (fun V => ∏ α, coord (V (x α)) (i α))| ∂margeU N β
      ≤ 2 * (1 + q) * Real.exp (q / 2) * Real.exp (-(cPublie d * D / β)) := by
  have _ := hAB -- ne sert pas : à `D = 0` la borne est triviale, et `1 ≤ D` rend `A` et `B` disjoints
  have hβ0 : 0 < β := by linarith
  have hq : (0 : ℝ) ≤ q := Nat.cast_nonneg q
  have hexp : 1 + (q : ℝ) / 2 ≤ Real.exp (q / 2) := by linarith [Real.add_one_le_exp ((q : ℝ) / 2)]
  rcases Nat.eq_zero_or_pos D with rfl | hD1
  · -- `D = 0` : membre de gauche `≤ 1`, membre de droite `≥ 2`
    refine (g8b_moyenne_le_un β fun V => ?_).trans ?_
    · rw [Finset.abs_prod]
      exact Finset.prod_le_one₀ (fun _ _ => abs_nonneg _) fun α _ => g8b_coord_borne (V (x α)) (i α)
    · rw [Nat.cast_zero, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one]
      nlinarith [mul_nonneg hq hq]
  · refine (monomes hd hN hβ hD1 hD x i hx hA hB).trans ?_
    have h1 : Real.exp (-(kappa d * D / β)) ≤ Real.exp (-(cPublie d * D / β)) :=
      Real.exp_le_exp.2 (neg_le_neg (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (cPublie_le_kappa hd) (Nat.cast_nonneg D)) hβ0.le))
    have h2 : (q : ℝ) ^ 2 / 2 ≤ 2 * (1 + q) * Real.exp (q / 2) := by
      nlinarith [mul_le_mul_of_nonneg_left hexp (by linarith : (0 : ℝ) ≤ 2 * (1 + q)), mul_nonneg hq hq]
    exact mul_le_mul h2 h1 (Real.exp_pos _).le (by positivity)

end Principal

end Ecran
