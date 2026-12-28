/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Sanity checks: partition function, marginal law, scalar correlations, value of the action.
Part 10 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Proposition
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
/-! ## 11. Garde-fous à compiler avec les énoncés

Petits théorèmes qui échouent si une définition est fausse. À prouver AVANT les gros lemmes. -/

section GardeFous
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-- La partie réelle est continue sur SU(2). -/
theorem g0_re_continue : Continuous fun u : SU2 => (u : HH).re :=
  Quaternion.continuous_re.comp continuous_subtype_val

theorem g0_actionU_continue : Continuous fun U : ChampU N => actionU U := by
  unfold actionU plaquette
  refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
  split_ifs
  · exact g0_re_continue.comp (by fun_prop)
  · exact continuous_const

theorem g0_actionV_continue : Continuous fun p : ChampU N × ChampV N => actionV p.1 p.2 := by
  unfold actionV
  exact continuous_finsetSum _ fun l _ => g0_re_continue.comp (by fun_prop)

/-- Le poids est continu en `(U, V)`. -/
theorem g0_poids_continue (β : ℝ) : Continuous fun p : ChampU N × ChampV N => poids β p.1 p.2 := by
  unfold poids
  exact Real.continuous_exp.comp (continuous_const.mul ((g0_actionU_continue.comp continuous_fst).add g0_actionV_continue))

theorem g0_probaU : IsProbabilityMeasure (mesU N) := by unfold mesU; infer_instance
theorem g0_probaV : IsProbabilityMeasure (mesV N) := by unfold mesV; infer_instance

/-- La mesure de Haar charge tout ouvert non vide. -/
theorem g0_haar_ouvert : haar.IsOpenPosMeasure := by
  have : haar.IsHaarMeasure := by unfold haar; infer_instance
  infer_instance

theorem g0_ouvertU : (mesU N).IsOpenPosMeasure := by
  have := g0_haar_ouvert
  unfold mesU; infer_instance

theorem g0_ouvertV : (mesV N).IsOpenPosMeasure := by
  have := g0_haar_ouvert
  unfold mesV; infer_instance

/-- Sur un espace compact, une fonction continue est intégrable pour toute mesure finie. -/
theorem g0_integrable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [OpensMeasurableSpace X]
    (μ : Measure X) [IsFiniteMeasure μ] {F : X → ℝ} (hF : Continuous F) : Integrable F μ :=
  hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- Une fonction continue, positive ou nulle, non nulle en un point, a une intégrale strictement positive. -/
theorem g0_integrale_pos {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [OpensMeasurableSpace X]
    (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure] {F : X → ℝ} (hF : Continuous F) (h0 : ∀ x, 0 ≤ F x) (x : X) (hx : F x ≠ 0) :
    0 < ∫ x, F x ∂μ :=
  hF.integral_pos_of_hasCompactSupport_nonneg_nonzero (HasCompactSupport.of_compactSpace _) h0 hx

/-- L'intégrale sur `V` d'une fonction continue de `(U, V)` est continue en `U`. -/
theorem g0_partielle_continue {F : ChampU N × ChampV N → ℝ} (hF : Continuous F) : Continuous fun U => ∫ V, F (U, V) ∂mesV N := by
  have := g0_probaV (N := N)
  have h := continuous_parametric_integral_of_continuous (μ := mesV N) (f := fun U V => F (U, V)) hF isCompact_univ
  simpa only [Measure.restrict_univ] using h

theorem g0_poids_pos (β : ℝ) (U : ChampU N) (V : ChampV N) : 0 < poids β U V := Real.exp_pos _

/-- À `U` fixé le poids est continu en `V`. -/
theorem g0_poidsV_continue (β : ℝ) (U : ChampU N) : Continuous fun V : ChampV N => poids β U V := by
  have h1 : Continuous fun V : ChampV N => (U, V) := Continuous.prodMk_right U
  have h2 := (g0_poids_continue β).comp h1
  exact h2

/-- `∫ e^{β(S+E)} dV > 0` pour tout `U`. -/
theorem g0_poidsV_pos (β : ℝ) (U : ChampU N) : 0 < ∫ V, poids β U V ∂mesV N := by
  have := g0_probaV (N := N)
  have := g0_ouvertV (N := N)
  exact g0_integrale_pos (mesV N) (g0_poidsV_continue β U) (fun V => (g0_poids_pos β U V).le) (fun _ => 1) (g0_poids_pos β U _).ne'

theorem Z_pos (β : ℝ) : 0 < Z N β := by
  have := g0_probaU (N := N)
  have := g0_ouvertU (N := N)
  have hc : Continuous fun U : ChampU N => ∫ V, poids β U V ∂mesV N := g0_partielle_continue (g0_poids_continue β)
  have h := g0_integrale_pos (mesU N) hc (fun U => (g0_poidsV_pos β U).le) (fun _ => 1) (g0_poidsV_pos β _).ne'
  exact h

/-- `margeU` est une probabilité. -/
theorem margeU_proba (β : ℝ) : IsProbabilityMeasure (margeU N β) := by
  have := g0_probaU (N := N)
  have hc : Continuous fun U : ChampU N => (∫ V, poids β U V ∂mesV N) / Z N β :=
    (g0_partielle_continue (g0_poids_continue β)).div_const _
  constructor
  -- La masse totale vaut `(∫∫ e^{β(S+E)}) / Z = Z / Z = 1`.
  rw [margeU, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ, ← ofReal_integral_eq_lintegral_ofReal (g0_integrable _ hc)
    (ae_of_all _ fun U => (div_pos (g0_poidsV_pos β U) (Z_pos β)).le), integral_div]
  change ENNReal.ofReal (Z N β / Z N β) = 1
  rw [div_self (Z_pos β).ne', ENNReal.ofReal_one]

/-- Les coordonnées sont continues sur SU(2) (comme `continue_coord`, Haar3.lean [H], 17914, Apache-2.0). -/
theorem g0_coord_continue (i : Fin 4) : Continuous fun u : SU2 => coord (u : HH) i := by
  have hc : Continuous fun u : SU2 => (u : HH) := continuous_subtype_val
  fin_cases i
  · exact Quaternion.continuous_re.comp hc
  · exact Quaternion.continuous_imI.comp hc
  · exact Quaternion.continuous_imJ.comp hc
  · exact Quaternion.continuous_imK.comp hc

/-- Le quaternion unitaire `i` (comme `qI`, Haar3.lean [H], 17925, Apache-2.0). -/
def g0_qI : SU2 := ⟨⟨0, 1, 0, 0⟩, by
  rw [Unitary.mem_iff]; constructor <;> (ext <;> simp)⟩

/-- La moyenne conditionnelle d'une fonction continue de `V` est continue en `U`. -/
theorem g0_moyV_continue (β : ℝ) {F : ChampV N → ℝ} (hF : Continuous F) : Continuous fun U : ChampU N => moyV β U F := by
  have h1 : Continuous fun p : ChampU N × ChampV N => F p.2 * poids β p.1 p.2 := (hF.comp continuous_snd).mul (g0_poids_continue β)
  have h2 : Continuous fun U : ChampU N => ∫ V, F V * poids β U V ∂mesV N := g0_partielle_continue h1
  have h3 : Continuous fun U : ChampU N => ∫ V, poids β U V ∂mesV N := g0_partielle_continue (g0_poids_continue β)
  exact h2.div h3 fun U => (g0_poidsV_pos β U).ne'

/-- La borne ne porte pas sur zéro : à distance nulle le membre de gauche est strictement positif. -/
theorem temoin (β : ℝ) (x : Site N) : 0 < ∫ U, |moyV β U (fun V => coord (V x) 1 * coord (V x) 1)| ∂margeU N β := by
  have := g0_probaV (N := N)
  have := g0_ouvertV (N := N)
  have := margeU_proba (N := N) β
  have hF : Continuous fun V : ChampV N => coord (V x) 1 * coord (V x) 1 :=
    ((g0_coord_continue 1).comp (continuous_apply x)).mul ((g0_coord_continue 1).comp (continuous_apply x))
  -- À chaque `U` la moyenne du carré est strictement positive : il vaut 1 au champ constant `i`.
  have hpos : ∀ U : ChampU N, 0 < moyV β U (fun V => coord (V x) 1 * coord (V x) 1) := by
    intro U
    refine div_pos ?_ (g0_poidsV_pos β U)
    refine g0_integrale_pos (mesV N) (hF.mul (g0_poidsV_continue β U))
      (fun V => mul_nonneg (mul_self_nonneg _) (g0_poids_pos β U V).le) (fun _ => g0_qI) ?_
    refine mul_ne_zero ?_ (g0_poids_pos β U _).ne'
    change (1 : ℝ) * 1 ≠ 0
    norm_num
  -- Une fonction continue strictement positive partout a une intégrale strictement positive contre une probabilité.
  have hc : Continuous fun U : ChampU N => |moyV β U (fun V => coord (V x) 1 * coord (V x) 1)| := (g0_moyV_continue β hF).abs
  have hs : (Function.support fun U : ChampU N => |moyV β U (fun V => coord (V x) 1 * coord (V x) 1)|) = Set.univ :=
    Set.eq_univ_of_forall fun U => (abs_pos.2 (hpos U).ne').ne'
  rw [integral_pos_iff_support_of_nonneg (fun U => abs_nonneg _) (g0_integrable _ hc), hs, measure_univ]
  exact one_pos

/-! Preuve de `scalaires_positifs`, pour des côtés quelconques (même 1). L'énergie d'un lien est `v₀(x) v₀(y)` plus un terme qui ne lit que les parties vectorielles
(`g0_lien`). Développer `e^{β ∑ v₀ v₀}` donne des monômes en les scalaires, à coefficients positifs. Le changement `V_z ↦ -V_z⁻¹` conserve la mesure de Haar et ne change que
le signe de `v₀(z)` : un monôme où un exposant est impair a une intégrale nulle, les autres sont des carrés (première inégalité de Griffiths). Le long d'un chemin de `x` à `y`
on trouve un vrai carré, d'où la positivité stricte. -/

/-- La mesure de Haar normalisée est invariante par inversion, même sur un groupe non commutatif.
Preuve recopiée de `RelaisHaar.inversion` (Haar3.lean [H], 2410, Apache-2.0). -/
theorem g0_inversion : haar.IsInvInvariant := by
  have : haar.IsHaarMeasure := by unfold haar; infer_instance
  have : haar.IsMulRightInvariant := by
    constructor
    intro g
    have : IsProbabilityMeasure (haar.map (· * g)) :=
      (Measure.isProbabilityMeasure_map_iff (measurable_mul_const g).aemeasurable).2 inferInstance
    exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure (haar.map (· * g)) haar
  have : IsProbabilityMeasure haar.inv := by
    change IsProbabilityMeasure (haar.map Inv.inv)
    exact (Measure.isProbabilityMeasure_map_iff measurable_inv.aemeasurable).2 inferInstance
  have : haar.inv.IsHaarMeasure := { toIsMulLeftInvariant := inferInstance
                                     toIsFiniteMeasureOnCompacts := inferInstance
                                     toIsOpenPosMeasure := inferInstance }
  exact ⟨Measure.isHaarMeasure_eq_of_isProbabilityMeasure haar.inv haar⟩

/-- `u ↦ -u⁻¹` conserve la mesure de Haar. -/
theorem g0_signe_haar : MeasurePreserving (fun u : SU2 => -u⁻¹) haar haar := by
  have : haar.IsHaarMeasure := by unfold haar; infer_instance
  have := g0_inversion
  have h1 : MeasurePreserving (fun u : SU2 => u⁻¹) haar haar := Measure.measurePreserving_inv haar
  have h2 : MeasurePreserving (fun u : SU2 => (-1 : SU2) * u) haar haar := measurePreserving_mul_left haar (-1)
  have h3 := h2.comp h1
  have h4 : (fun u : SU2 => (-1 : SU2) * u) ∘ (fun u : SU2 => u⁻¹) = fun u => -u⁻¹ := by
    funext u
    exact neg_one_mul _
  rwa [h4] at h3

/-- `u ↦ -u⁻¹` change le signe du scalaire. -/
theorem g0_signe_re (u : SU2) : ((-u⁻¹ : SU2) : HH).re = -(u : HH).re := by
  have h : ((-u⁻¹ : SU2) : HH) = -star (u : HH) := rfl
  rw [h, Quaternion.re_neg, Quaternion.re_star]

/-- `u ↦ -u⁻¹` garde la partie vectorielle. -/
theorem g0_signe_im (u : SU2) : ((-u⁻¹ : SU2) : HH).im = (u : HH).im := by
  have h : ((-u⁻¹ : SU2) : HH) = -star (u : HH) := rfl
  rw [h]
  ext <;> simp

/-- Changer le signe de `v₀(z)`, au seul site `z`. -/
def g0_renverse (z : Site N) (V : ChampV N) : ChampV N := fun y => if y = z then -(V y)⁻¹ else V y

theorem g0_renverse_mesV (z : Site N) : MeasurePreserving (g0_renverse z) (mesV N) (mesV N) := by
  have h : ∀ y : Site N, MeasurePreserving (fun u : SU2 => if y = z then -u⁻¹ else u) haar haar := by
    intro y
    split_ifs
    · exact g0_signe_haar
    · exact MeasurePreserving.id _
  exact measurePreserving_pi (fun _ : Site N => haar) (fun _ => haar) h

/-- L'énergie d'un lien : produit des scalaires, plus un terme qui ne lit que les parties vectorielles. -/
theorem g0_lien (a u b : SU2) : ((a * u * b⁻¹ * u⁻¹ : SU2) : HH).re
    = (a : HH).re * (b : HH).re + -((a : HH).im * (u : HH) * (b : HH).im * star (u : HH)).re := by
  have h : ((a * u * b⁻¹ * u⁻¹ : SU2) : HH) = (a : HH) * (u : HH) * star (b : HH) * star (u : HH) := rfl
  have hu : (u : HH).re ^ 2 + (u : HH).imI ^ 2 + (u : HH).imJ ^ 2 + (u : HH).imK ^ 2 = 1 := by
    have h1 : (u : HH) * star (u : HH) = 1 := (Unitary.mem_iff.1 u.2).2
    rw [Quaternion.self_mul_star] at h1
    have h2 : Quaternion.normSq (u : HH) = 1 := Quaternion.coe_injective (by rw [h1, Quaternion.coe_one])
    rwa [Quaternion.normSq_def'] at h2
  rw [h]
  simp only [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul, Quaternion.re_star, QuaternionAlgebra.imI_star,
    QuaternionAlgebra.imJ_star, QuaternionAlgebra.imK_star, Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im]
  linear_combination ((a : HH).re * (b : HH).re) * hu

/-- La partie de `E(U, V)` qui ne lit que les parties vectorielles. -/
def g0_vect (U : ChampU N) (V : ChampV N) : ℝ :=
  ∑ l : Lien N, -((V l.1 : HH).im * (U l : HH) * (V (l.1 + unite N l.2) : HH).im * star (U l : HH)).re

/-- `e^{β E_vect}`, strictement positif. -/
def g0_fond (β : ℝ) (U : ChampU N) (V : ChampV N) : ℝ := Real.exp (β * g0_vect U V)

theorem g0_fond_pos (β : ℝ) (U : ChampU N) (V : ChampV N) : 0 < g0_fond β U V := Real.exp_pos _

theorem g0_actionV (U : ChampU N) (V : ChampV N) :
    actionV U V = ∑ l : Lien N, (V l.1 : HH).re * (V (l.1 + unite N l.2) : HH).re + g0_vect U V := by
  unfold actionV g0_vect
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun l _ => g0_lien _ _ _

omit [∀ i, NeZero (N i)] in
/-- Le scalaire d'un site est continu. -/
theorem g0_site_continue (z : Site N) : Continuous fun V : ChampV N => (V z : HH).re := g0_re_continue.comp (continuous_apply z)

theorem g0_scalaires_continue : Continuous fun V : ChampV N => ∑ l : Lien N, (V l.1 : HH).re * (V (l.1 + unite N l.2) : HH).re :=
  continuous_finsetSum _ fun l _ => (g0_site_continue l.1).mul (g0_site_continue (l.1 + unite N l.2))

theorem g0_fond_continue (β : ℝ) (U : ChampU N) : Continuous fun V : ChampV N => g0_fond β U V := by
  have h1 : Continuous fun V : ChampV N => (U, V) := Continuous.prodMk_right U
  have h2 := g0_actionV_continue.comp h1
  have h3 : (fun V : ChampV N => g0_vect U V) = fun V => actionV U V - ∑ l : Lien N, (V l.1 : HH).re * (V (l.1 + unite N l.2) : HH).re := by
    funext V; rw [g0_actionV]; ring
  have h4 : Continuous fun V : ChampV N => g0_vect U V := by
    rw [h3]
    exact Continuous.sub h2 g0_scalaires_continue
  exact Real.continuous_exp.comp (continuous_const.mul h4)

omit [∀ i, NeZero (N i)] in
theorem g0_renverse_re (z y : Site N) (V : ChampV N) : ((g0_renverse z V y : SU2) : HH).re = (if y = z then -1 else 1) * (V y : HH).re := by
  unfold g0_renverse
  split_ifs
  · rw [g0_signe_re]; ring
  · rw [one_mul]

omit [∀ i, NeZero (N i)] in
theorem g0_renverse_im (z y : Site N) (V : ChampV N) : ((g0_renverse z V y : SU2) : HH).im = (V y : HH).im := by
  unfold g0_renverse
  split_ifs
  · exact g0_signe_im _
  · rfl

theorem g0_fond_renverse (β : ℝ) (U : ChampU N) (z : Site N) (V : ChampV N) : g0_fond β U (g0_renverse z V) = g0_fond β U V := by
  unfold g0_fond g0_vect
  simp only [g0_renverse_im]

/-- Un monôme en les scalaires, contre `e^{β E_vect}`, a une intégrale positive ou nulle : un exposant impair donne 0 par renversement. -/
theorem g0_monome_nonneg (β : ℝ) (U : ChampU N) (k : Site N → ℕ) :
    0 ≤ ∫ V, (∏ z, (V z : HH).re ^ k z) * g0_fond β U V ∂mesV N := by
  by_cases h : ∀ z, Even (k z)
  · exact integral_nonneg fun V => mul_nonneg (Finset.prod_nonneg fun z _ => (h z).pow_nonneg _) (g0_fond_pos β U V).le
  · obtain ⟨z, hz⟩ := not_forall.1 h
    have hz : Odd (k z) := Nat.not_even_iff_odd.1 hz
    set F : ChampV N → ℝ := fun V => (∏ z, (V z : HH).re ^ k z) * g0_fond β U V with hF
    have hc : Continuous F := (continuous_finsetProd _ fun z _ => (g0_site_continue z).pow _).mul (g0_fond_continue β U)
    have hs : ∀ V, F (g0_renverse z V) = -F V := by
      intro V
      have h1 : ∏ y, ((g0_renverse z V y : SU2) : HH).re ^ k y = -∏ y, (V y : HH).re ^ k y := by
        have h2 : ∀ y, ((g0_renverse z V y : SU2) : HH).re ^ k y = (if y = z then (-1 : ℝ) ^ k y else 1) * (V y : HH).re ^ k y := by
          intro y
          rw [g0_renverse_re, mul_pow, ite_pow, one_pow]
        rw [Finset.prod_congr rfl fun y _ => h2 y, Finset.prod_mul_distrib, Finset.prod_ite_eq' Finset.univ z, ite_eq_left (Finset.mem_univ z), hz.neg_one_pow]
        ring
      change (∏ y, ((g0_renverse z V y : SU2) : HH).re ^ k y) * g0_fond β U (g0_renverse z V) = -((∏ y, (V y : HH).re ^ k y) * g0_fond β U V)
      rw [h1, g0_fond_renverse]
      ring
    have hp := g0_renverse_mesV (N := N) z
    have h1 : ∫ V, F V ∂mesV N = ∫ V, F (g0_renverse z V) ∂mesV N := by
      conv_lhs => rw [← hp.map_eq]
      exact integral_map hp.measurable.aemeasurable hc.aestronglyMeasurable
    simp only [hs, integral_neg] at h1
    linarith

/-- Valeur en `V` d'un polynôme à coefficients entiers naturels en les scalaires des sites. -/
def g0_val (V : ChampV N) : MvPolynomial (Site N) ℕ →+* ℝ := MvPolynomial.eval₂Hom (Nat.castRingHom ℝ) fun z => (V z : HH).re

omit [∀ i, NeZero (N i)] in
theorem g0_val_X (V : ChampV N) (z : Site N) : g0_val V (MvPolynomial.X z) = (V z : HH).re := by
  unfold g0_val
  rw [MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_X]

theorem g0_val_somme (V : ChampV N) (p : MvPolynomial (Site N) ℕ) :
    g0_val V p = ∑ k ∈ p.support, (p.coeff k : ℝ) * ∏ z, (V z : HH).re ^ k z := by
  unfold g0_val
  rw [MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_eq']
  rfl

theorem g0_val_continue (p : MvPolynomial (Site N) ℕ) : Continuous fun V : ChampV N => g0_val V p := by
  simp only [g0_val_somme]
  exact continuous_finsetSum _ fun k _ => continuous_const.mul (continuous_finsetProd _ fun z _ => (g0_site_continue z).pow _)

/-- Première inégalité de Griffiths : tout polynôme à coefficients positifs en les scalaires a une intégrale positive ou nulle contre `e^{β E_vect}`. -/
theorem g0_poly_nonneg (β : ℝ) (U : ChampU N) (p : MvPolynomial (Site N) ℕ) : 0 ≤ ∫ V, g0_val V p * g0_fond β U V ∂mesV N := by
  have := g0_probaV (N := N)
  have h : ∀ V : ChampV N, g0_val V p * g0_fond β U V
      = ∑ k ∈ p.support, (p.coeff k : ℝ) * ((∏ z, (V z : HH).re ^ k z) * g0_fond β U V) := by
    intro V
    rw [g0_val_somme, Finset.sum_mul]
    exact Finset.sum_congr rfl fun k _ => mul_assoc _ _ _
  have hc : ∀ k : Site N →₀ ℕ, Continuous fun V : ChampV N => (p.coeff k : ℝ) * ((∏ z, (V z : HH).re ^ k z) * g0_fond β U V) := fun k =>
    continuous_const.mul ((continuous_finsetProd _ fun z _ => (g0_site_continue z).pow _).mul (g0_fond_continue β U))
  simp only [h]
  rw [integral_finsetSum _ fun k _ => g0_integrable _ (hc k)]
  refine Finset.sum_nonneg fun k _ => ?_
  rw [integral_const_mul]
  exact mul_nonneg (Nat.cast_nonneg _) (g0_monome_nonneg β U k)

variable (N) in
/-- `P = ∑_l v₀(l₁) v₀(l₂)`, comme polynôme. -/
def g0_P : MvPolynomial (Site N) ℕ := ∑ l : Lien N, MvPolynomial.X l.1 * MvPolynomial.X (l.1 + unite N l.2)

theorem g0_val_P (V : ChampV N) : g0_val V (g0_P N) = ∑ l : Lien N, (V l.1 : HH).re * (V (l.1 + unite N l.2) : HH).re := by
  unfold g0_P
  rw [map_sum]
  exact Finset.sum_congr rfl fun l _ => by rw [map_mul, g0_val_X, g0_val_X]

/-- `x` et `y` sont joints : pour un `n`, `v₀(x) v₀(y) P^n` est un carré, qui vaut 1 au champ constant, plus un polynôme à coefficients positifs. -/
def g0_joint (x y : Site N) : Prop :=
  ∃ (n : ℕ) (q r : MvPolynomial (Site N) ℕ), MvPolynomial.X x * MvPolynomial.X y * g0_P N ^ n = q ^ 2 + r ∧ g0_val (1 : ChampV N) q = 1

theorem g0_joint_refl (x : Site N) : g0_joint x x := by
  refine ⟨0, MvPolynomial.X x, 0, by ring, ?_⟩
  rw [g0_val_X]
  rfl

/-- Un pas de plus : le facteur `v₀(y) v₀(y + e_μ)` de `P` allonge le chemin. -/
theorem g0_joint_pas {x y : Site N} (h : g0_joint x y) (μ : Fin d) : g0_joint x (y + unite N μ) := by
  obtain ⟨n, q, r, h, hq⟩ := h
  obtain ⟨R, hR⟩ : ∃ R, g0_P N = MvPolynomial.X y * MvPolynomial.X (y + unite N μ) + R :=
    ⟨_, (Finset.add_sum_erase _ (fun l : Lien N => (MvPolynomial.X l.1 * MvPolynomial.X (l.1 + unite N l.2) : MvPolynomial (Site N) ℕ))
      (Finset.mem_univ (y, μ))).symm⟩
  refine ⟨n + 1, MvPolynomial.X (y + unite N μ) * q,
    MvPolynomial.X (y + unite N μ) ^ 2 * r + MvPolynomial.X x * MvPolynomial.X (y + unite N μ) * g0_P N ^ n * R, ?_, ?_⟩
  · calc MvPolynomial.X x * MvPolynomial.X (y + unite N μ) * g0_P N ^ (n + 1)
        = MvPolynomial.X x * MvPolynomial.X (y + unite N μ) * g0_P N ^ n * g0_P N := by ring
      _ = MvPolynomial.X x * MvPolynomial.X (y + unite N μ) * g0_P N ^ n * (MvPolynomial.X y * MvPolynomial.X (y + unite N μ) + R) := by rw [← hR]
      _ = MvPolynomial.X (y + unite N μ) ^ 2 * (MvPolynomial.X x * MvPolynomial.X y * g0_P N ^ n)
          + MvPolynomial.X x * MvPolynomial.X (y + unite N μ) * g0_P N ^ n * R := by ring
      _ = _ := by rw [h]; ring
  · rw [map_mul, hq, g0_val_X, mul_one]
    rfl

/-- Le tore est connexe : deux sites quelconques sont joints. -/
theorem g0_joint_tous (x y : Site N) : g0_joint x y := by
  have h1 : ∀ (k : ℕ) (μ : Fin d) (y : Site N), g0_joint x y → g0_joint x (y + k • unite N μ) := by
    intro k μ
    induction k with
    | zero => intro y h; rwa [zero_nsmul, add_zero]
    | succ k ih => intro y h; rw [succ_nsmul, ← add_assoc]; exact g0_joint_pas (ih y h) μ
  have h2 : ∀ s : Finset (Fin d), g0_joint x (x + ∑ μ ∈ s, ((y - x) μ).val • unite N μ) := by
    intro s
    induction s using Finset.induction_on with
    | empty => rw [Finset.sum_empty, add_zero]; exact g0_joint_refl x
    | insert μ s hμ ih =>
      rw [Finset.sum_insert hμ, add_comm (((y - x) μ).val • unite N μ), ← add_assoc]
      exact h1 _ μ _ ih
  have h3 : ∑ μ, ((y - x) μ).val • unite N μ = y - x := by
    calc ∑ μ, ((y - x) μ).val • unite N μ = ∑ μ, Pi.single μ ((y - x) μ) := by
          refine Finset.sum_congr rfl fun μ _ => ?_
          rw [unite, ← Pi.single_smul, nsmul_eq_mul, mul_one, ZMod.natCast_zmod_val]
      _ = y - x := Finset.univ_sum_single _
  have h4 := h2 Finset.univ
  rwa [h3, add_sub_cancel] at h4

/-- Pour un certain `n`, l'intégrale de `v₀(x) v₀(y) P^n e^{β E_vect}` est strictement positive. -/
theorem g0_ordre_pos (β : ℝ) (U : ChampU N) (x y : Site N) :
    ∃ n : ℕ, 0 < ∫ V, g0_val V (MvPolynomial.X x * MvPolynomial.X y * g0_P N ^ n) * g0_fond β U V ∂mesV N := by
  have := g0_probaV (N := N)
  have := g0_ouvertV (N := N)
  obtain ⟨n, q, r, h, hq⟩ := g0_joint_tous x y
  refine ⟨n, ?_⟩
  have hs : ∀ V : ChampV N, g0_val V (MvPolynomial.X x * MvPolynomial.X y * g0_P N ^ n) * g0_fond β U V
      = g0_val V q ^ 2 * g0_fond β U V + g0_val V r * g0_fond β U V := by
    intro V
    rw [h, map_add, map_pow, add_mul]
  have hc1 : Continuous fun V : ChampV N => g0_val V q ^ 2 * g0_fond β U V := ((g0_val_continue q).pow 2).mul (g0_fond_continue β U)
  have hc2 : Continuous fun V : ChampV N => g0_val V r * g0_fond β U V := (g0_val_continue r).mul (g0_fond_continue β U)
  simp only [hs]
  rw [integral_add (g0_integrable _ hc1) (g0_integrable _ hc2)]
  refine add_pos_of_pos_of_nonneg ?_ (g0_poly_nonneg β U r)
  refine g0_integrale_pos (mesV N) hc1 (fun V => mul_nonneg (sq_nonneg _) (g0_fond_pos β U V).le) (1 : ChampV N) ?_
  rw [hq, one_pow, one_mul]
  exact (g0_fond_pos β U _).ne'

/-- Le terme d'ordre `n` du développement de `v₀(x) v₀(y) e^{β P} e^{β E_vect}` en puissances de `β P`. -/
def g0_terme (β : ℝ) (U : ChampU N) (x y : Site N) (n : ℕ) (V : ChampV N) : ℝ :=
  β ^ n / (n.factorial : ℝ) * (g0_val V (MvPolynomial.X x * MvPolynomial.X y * g0_P N ^ n) * g0_fond β U V)

theorem g0_terme_eq (β : ℝ) (U : ChampU N) (x y : Site N) (n : ℕ) (V : ChampV N) :
    g0_terme β U x y n V = g0_val V (MvPolynomial.X x * MvPolynomial.X y) * g0_fond β U V * ((β * g0_val V (g0_P N)) ^ n / (n.factorial : ℝ)) := by
  unfold g0_terme
  rw [map_mul (g0_val V) (MvPolynomial.X x * MvPolynomial.X y), map_pow, mul_pow]
  ring

/-- Développement terme à terme sous l'intégrale : tout est borné, puisque les champs forment un compact. -/
theorem g0_developpement (β : ℝ) (U : ChampU N) (x y : Site N) :
    HasSum (fun n => ∫ V, g0_terme β U x y n V ∂mesV N)
      (∫ V, g0_val V (MvPolynomial.X x * MvPolynomial.X y) * g0_fond β U V * Real.exp (β * g0_val V (g0_P N)) ∂mesV N) := by
  have := g0_probaV (N := N)
  have h1 : Continuous fun V : ChampV N => g0_val V (MvPolynomial.X x * MvPolynomial.X y) * g0_fond β U V := (g0_val_continue _).mul (g0_fond_continue β U)
  have h2 : Continuous fun V : ChampV N => β * g0_val V (g0_P N) := continuous_const.mul (g0_val_continue _)
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn h1.continuousOn
  obtain ⟨K, hK⟩ := isCompact_univ.exists_bound_of_continuousOn h2.continuousOn
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC (fun _ => 1) (Set.mem_univ _))
  have hS : Summable fun n : ℕ => C * (K ^ n / (n.factorial : ℝ)) := (Real.summable_pow_div_factorial K).mul_left C
  refine hasSum_integral_of_dominated_convergence (fun n _ => C * (K ^ n / (n.factorial : ℝ))) (fun n => ?_) (fun n => ae_of_all _ fun V => ?_)
    (ae_of_all _ fun _ => hS) (integrable_const _) (ae_of_all _ fun V => ?_)
  · have h3 : Continuous fun V : ChampV N => g0_terme β U x y n V := continuous_const.mul ((g0_val_continue _).mul (g0_fond_continue β U))
    exact h3.aestronglyMeasurable
  · rw [g0_terme_eq, norm_mul, norm_div, norm_pow, Real.norm_natCast]
    have h4 : ‖β * g0_val V (g0_P N)‖ ^ n ≤ K ^ n := pow_le_pow_left₀ (norm_nonneg _) (hK V (Set.mem_univ _)) n
    exact mul_le_mul (hC V (Set.mem_univ _)) (div_le_div_of_nonneg_right h4 (Nat.cast_nonneg _))
      (div_nonneg (pow_nonneg (norm_nonneg _) n) (Nat.cast_nonneg _)) hC0
  · simp only [g0_terme_eq]
    refine HasSum.mul_left _ ?_
    rw [Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp _

/-- Sans l'hypothèse de parité l'énoncé serait faux : `⟨v₀ v₀⟩` à `U` trivial et `V` constant n'est pas petit. On vérifie au moins que la moyenne de `v₀(x) v₀(y)` est
strictement positive à tout `x, y` dès que `β > 0` (borne de masse stricte). -/
theorem scalaires_positifs {β : ℝ} (hβ : 0 < β) (U : ChampU N) (x y : Site N) : 0 < moyV β U (fun V => coord (V x) 0 * coord (V y) 0) := by
  refine div_pos ?_ (g0_poidsV_pos β U)
  -- Tous les termes du développement sont positifs ou nuls (Griffiths), et l'un d'eux est strictement positif (chemin de `x` à `y`).
  have hs := g0_developpement β U x y
  have h0 : ∀ n, 0 ≤ ∫ V, g0_terme β U x y n V ∂mesV N := by
    intro n
    unfold g0_terme
    rw [integral_const_mul]
    exact mul_nonneg (div_nonneg (pow_nonneg hβ.le n) (Nat.cast_nonneg _)) (g0_poly_nonneg β U _)
  have hpos : 0 < ∫ V, g0_val V (MvPolynomial.X x * MvPolynomial.X y) * g0_fond β U V * Real.exp (β * g0_val V (g0_P N)) ∂mesV N := by
    obtain ⟨n, hn⟩ := g0_ordre_pos β U x y
    rw [← hs.tsum_eq]
    refine hs.summable.tsum_pos h0 n ?_
    unfold g0_terme
    rw [integral_const_mul]
    exact mul_pos (div_pos (pow_pos hβ n) (Nat.cast_pos.2 n.factorial_pos)) hn
  -- Le poids se factorise : `e^{β S(U)} e^{β P(V)} e^{β E_vect(U, V)}`.
  have he : ∀ V : ChampV N, coord (V x) 0 * coord (V y) 0 * poids β U V
      = Real.exp (β * actionU U) * (g0_val V (MvPolynomial.X x * MvPolynomial.X y) * g0_fond β U V * Real.exp (β * g0_val V (g0_P N))) := by
    intro V
    have h1 : ∀ z, coord (V z) 0 = (V z : HH).re := fun z => rfl
    rw [h1, h1, map_mul, g0_val_X, g0_val_X, g0_val_P]
    unfold poids g0_fond
    rw [g0_actionV, mul_add, mul_add, Real.exp_add, Real.exp_add]
    ring
  simp only [he]
  rw [integral_const_mul]
  exact mul_pos (Real.exp_pos _) hpos

/-- L'énergie de départ : à champs égaux à 1, toutes les plaquettes valent 1. -/
theorem action_un : actionU (1 : ChampU N) = Fintype.card (Site N) * (d * (d - 1) / 2 : ℝ) ∧ actionV (1 : ChampU N) (1 : ChampV N) = Fintype.card (Site N) * d := by
  constructor
  · -- Chaque plaquette vaut 1, et chaque site porte `d (d - 1) / 2` plaquettes, une par couple `μ < ν`.
    have hp : ∀ (x : Site N) (μ ν : Fin d), ((plaquette (1 : ChampU N) x μ ν : SU2) : HH).re = 1 := by
      intro x μ ν
      simp [plaquette]
    have hν : ∀ ν : Fin d, (∑ μ : Fin d, if μ < ν then (1 : ℝ) else 0) = (ν : ℕ) := by
      intro ν
      rw [Finset.sum_boole]
      congr 1
      rw [show (Finset.univ.filter fun μ : Fin d => μ < ν) = Finset.Iio ν by ext; simp, Fin.card_Iio]
    have hs : (∑ μ : Fin d, ∑ ν : Fin d, if μ < ν then (1 : ℝ) else 0) = d * (d - 1) / 2 := by
      rw [Finset.sum_comm, Finset.sum_congr rfl fun ν _ => hν ν, Fin.sum_univ_eq_sum_range (fun k => (k : ℝ)) d]
      have h := Finset.sum_range_id_mul_two d
      rcases Nat.eq_zero_or_pos d with h0 | h0
      · subst h0; simp
      · have h1 : ((∑ i ∈ Finset.range d, i : ℕ) : ℝ) * 2 = d * (d - 1) := by
          rw [← Nat.cast_pred h0]; exact_mod_cast h
        rw [Nat.cast_sum] at h1
        linarith
    unfold actionU
    simp only [hp, hs, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  · -- Une plaquette mixte par lien, et `d` liens par site.
    have hp : ∀ l : Lien N, (((1 : ChampV N) l.1 * (1 : ChampU N) l * ((1 : ChampV N) (l.1 + unite N l.2))⁻¹ * ((1 : ChampU N) l)⁻¹ : SU2) : HH).re = 1 := by
      intro l
      simp
    unfold actionV
    simp only [hp, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one, Fintype.card_prod, Fintype.card_fin, Nat.cast_mul]

/-- `J` renverse les trois coordonnées vectorielles et garde le scalaire. -/
theorem J_coord (V : ChampV N) (x : Site N) (i : Fin 4) : coord ((V x)⁻¹ : SU2) i = if i = 0 then coord (V x) i else -coord (V x) i := by
  have h : (((V x)⁻¹ : SU2) : HH) = star (V x : HH) := rfl
  rw [h]
  fin_cases i <;> simp [coord]

end GardeFous

end Ecran
