/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The weight W_r(U) of a visit count and the visit identity.
Part 4 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Walks
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
section Marches
variable {N : Fin d → ℕ}
/-! ## 4. Le poids `W_r(U)` et l'identité d'une visite (lemme 3) -/

variable [∀ i, NeZero (N i)]

/-- `H_U(φ)`, champs quaternioniques quelconques. -/
def energie (β : ℝ) (U : ChampU N) (φ : Site N → HH) : ℝ :=
  β * ∑ l : Lien N, inner ℝ (φ l.1) ((U l : HH) * φ (l.1 + unite N l.2) * star (U l : HH))

/-- `W_r(U)`. -/
def W (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) : ℝ :=
  ∫ φ : Site N → Boule, Real.exp (energie β U fun x => (φ x : HH)) ∂Measure.pi fun x => m (r x)

/-- `b_x(φ)`. -/
def champLocal (β : ℝ) (U : ChampU N) (φ : Site N → HH) (x : Site N) : HH :=
  β • ∑ a : Pas d, (transport U x a : HH) * φ (x + dep N a) * star (transport U x a : HH)

/-- L'inverse dans SU(2) est le conjugué quaternionique. -/
theorem g2_coe_inv (u : SU2) : ((u⁻¹ : SU2) : HH) = star (u : HH) := by
  rw [← Unitary.star_eq_inv, Unitary.coe_star]

/-- Le lien avec le modèle : `Re (V U V'⁻¹ U⁻¹) = ⟨V, U V' U⁻¹⟩`. -/
theorem energie_spins (β : ℝ) (U : ChampU N) (V : ChampV N) : energie β U (fun x => (V x : HH)) = β * actionV U V := by
  unfold energie actionV
  congr 1
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [Quaternion.inner_def]
  simp only [Submonoid.coe_mul, g2_coe_inv, star_mul, star_star, mul_assoc]

/-- La partie réelle est une trace. -/
theorem g2_re_comm (a b : HH) : (a * b).re = (b * a).re := by
  rw [Quaternion.re_mul, Quaternion.re_mul]
  ring

/-- `⟨a, u b u⁻¹⟩ = ⟨b, u⁻¹ a u⟩`. -/
theorem g2_transpose (u : SU2) (a b : HH) :
    inner ℝ a ((u : HH) * b * star (u : HH)) = inner ℝ b (star (u : HH) * a * (u : HH)) := by
  rw [real_inner_comm _ b, Quaternion.inner_def, Quaternion.inner_def]
  simp only [star_mul, star_star]
  rw [g2_re_comm (star (u : HH) * a * (u : HH)) (star b), g2_re_comm a]
  have h : (u : HH) * (star b * star (u : HH)) * a = (u : HH) * (star b * star (u : HH) * a) := by
    simp only [mul_assoc]
  rw [h, g2_re_comm (u : HH)]
  simp only [mul_assoc]

/-- Forme bilinéaire de l'énergie, sans le facteur `β`. -/
def g2_forme (U : ChampU N) (φ ψ : Site N → HH) : ℝ :=
  ∑ l : Lien N, inner ℝ (φ l.1) ((U l : HH) * ψ (l.1 + unite N l.2) * star (U l : HH))

/-- L'énergie est `β` fois la forme prise deux fois au même champ. -/
theorem g2_energie_forme (β : ℝ) (U : ChampU N) (φ : Site N → HH) : energie β U φ = β * g2_forme U φ φ := rfl

/-- Développement de la forme quadratique le long d'une droite. -/
theorem g2_forme_droite (U : ChampU N) (φ h : Site N → HH) (s : ℝ) :
    g2_forme U (φ + s • h) (φ + s • h)
      = g2_forme U φ φ + s * (g2_forme U h φ + g2_forme U φ h) + s ^ 2 * g2_forme U h h := by
  unfold g2_forme
  rw [← Finset.sum_add_distrib, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun l _ => ?_
  simp only [Pi.add_apply, Pi.smul_apply, mul_add, add_mul, mul_smul_comm, smul_mul_assoc, inner_add_left,
    inner_add_right, real_inner_smul_left, real_inner_smul_right]
  ring

/-- Les termes de la forme où le site `x` apparaît : les `d` liens qui sortent de `x` et les `d` liens qui y entrent. -/
theorem g2_forme_single (U : ChampU N) (φ : Site N → HH) (x : Site N) (e : HH) :
    g2_forme U (Pi.single x e) φ + g2_forme U φ (Pi.single x e)
      = inner ℝ e (∑ a : Pas d, (transport U x a : HH) * φ (x + dep N a) * star (transport U x a : HH)) := by
  have h1 : g2_forme U (Pi.single x e) φ
      = ∑ μ : Fin d, inner ℝ e ((U (x, μ) : HH) * φ (x + unite N μ) * star (U (x, μ) : HH)) := by
    unfold g2_forme
    rw [Fintype.sum_prod_type, Finset.sum_eq_single x]
    · simp only [Pi.single_eq_same]
    · intro y _ hy
      simp only [Pi.single_eq_of_ne hy, inner_zero_left, Finset.sum_const_zero]
    · intro h
      exact absurd (Finset.mem_univ x) h
  have h2 : g2_forme U φ (Pi.single x e)
      = ∑ μ : Fin d, inner ℝ e (star (U (x - unite N μ, μ) : HH) * φ (x - unite N μ) * (U (x - unite N μ, μ) : HH)) := by
    unfold g2_forme
    rw [Fintype.sum_prod_type_right]
    refine Finset.sum_congr rfl fun μ _ => ?_
    rw [Finset.sum_eq_single (x - unite N μ)]
    · simp only [sub_add_cancel, Pi.single_eq_same]
      exact g2_transpose _ _ _
    · intro y _ hy
      have hy' : y + unite N μ ≠ x := fun h => hy (eq_sub_of_add_eq h)
      simp only [Pi.single_eq_of_ne hy', mul_zero, zero_mul, inner_zero_right]
    · intro h
      exact absurd (Finset.mem_univ _) h
  rw [h1, h2, ← Finset.sum_add_distrib, inner_sum, Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun μ _ => ?_
  rw [Fintype.sum_bool]
  simp only [transport, dep, g2_coe_inv, star_star, sub_eq_add_neg, ite_true, Bool.false_eq_true, ite_false]

/-- `H_U` est un polynôme : de classe `C^n` pour tout `n`. -/
theorem g2_energie_contDiff (β : ℝ) (U : ChampU N) {n : WithTop ℕ∞} : ContDiff ℝ n (energie β U) := by
  unfold energie
  refine contDiff_const.mul (ContDiff.sum fun l _ => ContDiff.inner ℝ (contDiff_apply ℝ HH l.1) ?_)
  exact (contDiff_const.mul (contDiff_apply ℝ HH (l.1 + unite N l.2))).mul contDiff_const

/-- La forme est bilinéaire ; les liens négatifs viennent de `⟨φ_y, U e U⁻¹⟩ = ⟨U⁻¹ φ_y U, e⟩`. -/
theorem energie_derivee (β : ℝ) (U : ChampU N) (φ : Site N → HH) (x : Site N) (e : HH) :
    fderiv ℝ (energie β U) φ (Pi.single x e) = inner ℝ e (champLocal β U φ x) := by
  have hd : DifferentiableAt ℝ (energie β U) φ := (g2_energie_contDiff β U (n := 1)).differentiable one_ne_zero φ
  have hdroite : (fun s : ℝ => energie β U (φ + s • (Pi.single x e : Site N → HH))) = fun s : ℝ =>
      β * (g2_forme U φ φ + s * (g2_forme U (Pi.single x e) φ + g2_forme U φ (Pi.single x e))
        + s ^ 2 * g2_forme U (Pi.single x e) (Pi.single x e)) := by
    funext s
    rw [g2_energie_forme, g2_forme_droite]
  have hder : HasDerivAt (fun s : ℝ => energie β U (φ + s • (Pi.single x e : Site N → HH)))
      (β * (g2_forme U (Pi.single x e) φ + g2_forme U φ (Pi.single x e))) 0 := by
    rw [hdroite]
    have h := ((((hasDerivAt_id (0 : ℝ)).mul_const (g2_forme U (Pi.single x e) φ + g2_forme U φ (Pi.single x e))).const_add
      (g2_forme U φ φ)).add (((hasDerivAt_id (0 : ℝ)).pow 2).mul_const (g2_forme U (Pi.single x e) (Pi.single x e)))).const_mul β
    simpa using h
  rw [← hd.lineDeriv_eq_fderiv, lineDeriv, hder.deriv, g2_forme_single, champLocal, real_inner_smul_right]

/-- Sur les champs à valeurs dans la boule (compacte), toute fonction continue est intégrable. -/
theorem g2_integrable {m : Site N → Measure Boule} [∀ y, IsFiniteMeasure (m y)] {F : (Site N → Boule) → ℝ} (hF : Continuous F) :
    Integrable F (Measure.pi m) :=
  hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace F)

/-- `Measure.pi m` se lit en tirant d'abord les autres sites, puis le site `x` : le site `x` est mis en attente sur une masse ponctuelle. -/
theorem g2_pi_site (m : Site N → Measure Boule) [∀ y, IsFiniteMeasure (m y)] (x : Site N) (c : Boule) :
    Measure.pi m = ((Measure.pi (Function.update m x (Measure.dirac c))).prod (m x)).map
      (fun p : (Site N → Boule) × Boule => Function.update p.1 x p.2) := by
  have hfin : ∀ y, IsFiniteMeasure (Function.update m x (Measure.dirac c) y) := by
    intro y
    by_cases hy : y = x
    · subst hy
      rw [Function.update_self]
      infer_instance
    · rw [Function.update_of_ne hy]
      infer_instance
  have hcont : Continuous (fun p : (Site N → Boule) × Boule => Function.update p.1 x p.2) :=
    continuous_fst.update x continuous_snd
  refine Measure.pi_eq fun s hs => ?_
  rw [Measure.map_apply hcont.measurable (MeasurableSet.univ_pi hs)]
  have hpre : (fun p : (Site N → Boule) × Boule => Function.update p.1 x p.2) ⁻¹' (Set.univ.pi s)
      = (Set.univ.pi (Function.update s x Set.univ)) ×ˢ (s x) := by
    ext ⟨ψ, t⟩
    simp only [Set.mem_preimage, Set.mem_univ_pi, Set.mem_prod]
    constructor
    · intro h
      refine ⟨fun y => ?_, by simpa only [Function.update_self] using h x⟩
      by_cases hy : y = x
      · subst hy
        rw [Function.update_self]
        exact Set.mem_univ _
      · simpa only [Function.update_of_ne hy] using h y
    · rintro ⟨h1, h2⟩ y
      by_cases hy : y = x
      · subst hy
        rwa [Function.update_self]
      · simpa only [Function.update_of_ne hy] using h1 y
  have hreste : ∏ y ∈ Finset.univ.erase x, (Function.update m x (Measure.dirac c) y) (Function.update s x Set.univ y)
      = ∏ y ∈ Finset.univ.erase x, m y (s y) := by
    refine Finset.prod_congr rfl fun y hy => ?_
    have hy' := Finset.ne_of_mem_erase hy
    rw [Function.update_of_ne hy', Function.update_of_ne hy']
  rw [hpre, Measure.prod_prod, Measure.pi_pi, ← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ x),
    ← Finset.mul_prod_erase Finset.univ (fun y => m y (s y)) (Finset.mem_univ x), hreste,
    Function.update_self, Function.update_self, measure_univ, one_mul, mul_comm]

/-- Fubini sur un seul site. -/
theorem g2_fubini_site (m : Site N → Measure Boule) [∀ y, IsFiniteMeasure (m y)] (x : Site N) (c : Boule)
    {F : (Site N → Boule) → ℝ} (hF : Continuous F) :
    ∫ φ, F φ ∂Measure.pi m
      = ∫ ψ, ∫ t, F (Function.update ψ x t) ∂m x ∂Measure.pi (Function.update m x (Measure.dirac c)) := by
  have hfin : ∀ y, IsFiniteMeasure (Function.update m x (Measure.dirac c) y) := by
    intro y
    by_cases hy : y = x
    · subst hy
      rw [Function.update_self]
      infer_instance
    · rw [Function.update_of_ne hy]
      infer_instance
  have hcont : Continuous (fun p : (Site N → Boule) × Boule => Function.update p.1 x p.2) :=
    continuous_fst.update x continuous_snd
  have hFc : Continuous (fun p : (Site N → Boule) × Boule => F (Function.update p.1 x p.2)) := hF.comp hcont
  calc ∫ φ, F φ ∂Measure.pi m
      = ∫ φ, F φ ∂((Measure.pi (Function.update m x (Measure.dirac c))).prod (m x)).map
          (fun p : (Site N → Boule) × Boule => Function.update p.1 x p.2) := by rw [← g2_pi_site m x c]
    _ = ∫ p, F (Function.update p.1 x p.2) ∂(Measure.pi (Function.update m x (Measure.dirac c))).prod (m x) :=
        integral_map hcont.measurable.aemeasurable hF.aestronglyMeasurable
    _ = _ := integral_prod _ (hFc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))

/-- Fubini sur un seul site, quand seule la mesure de ce site change. Manque dans Mathlib sous cette forme. Preuve : les deux intégrales se lisent contre
`Measure.pi (Function.update m x (dirac _))`, par `Measure.pi_eq` sur les pavés. -/
theorem geler {m m' : Site N → Measure Boule} [∀ y, IsFiniteMeasure (m y)] [∀ y, IsFiniteMeasure (m' y)] (x : Site N)
    (hm : ∀ y, y ≠ x → m y = m' y) {F F' : (Site N → Boule) → ℝ} (hF : Continuous F) (hF' : Continuous F')
    (h : ∀ φ, ∫ t, F (Function.update φ x t) ∂m x = ∫ t, F' (Function.update φ x t) ∂m' x) :
    ∫ φ, F φ ∂Measure.pi m = ∫ φ, F' φ ∂Measure.pi m' := by
  have hc : (0 : HH) ∈ Metric.closedBall (0 : HH) 1 := Metric.mem_closedBall_self zero_le_one
  have hupd : Function.update m x (Measure.dirac (⟨0, hc⟩ : Boule)) = Function.update m' x (Measure.dirac (⟨0, hc⟩ : Boule)) := by
    funext y
    by_cases hy : y = x
    · subst hy
      rw [Function.update_self, Function.update_self]
    · rw [Function.update_of_ne hy, Function.update_of_ne hy, hm y hy]
  rw [g2_fubini_site m x ⟨0, hc⟩ hF, g2_fubini_site m' x ⟨0, hc⟩ hF', hupd]
  exact integral_congr_ae (ae_of_all _ fun ψ => h ψ)

omit [∀ i, NeZero (N i)] in
/-- Oublier que les spins sont dans la boule est continu. -/
theorem g2_coe_continue : Continuous (fun φ : Site N → Boule => fun y => (φ y : HH)) :=
  continuous_pi fun y => continuous_subtype_val.comp (continuous_apply y)

omit [∀ i, NeZero (N i)] in
/-- Changer le spin `x`, dans la boule ou dans les quaternions. -/
theorem g2_coe_update (φ : Site N → Boule) (x : Site N) (t : Boule) :
    (fun y => ((Function.update φ x t y : Boule) : HH)) = Function.update (fun y => (φ y : HH)) x (t : HH) := by
  funext y
  by_cases hy : y = x
  · subst hy
    rw [Function.update_self, Function.update_self]
  · rw [Function.update_of_ne hy, Function.update_of_ne hy]

/-- Dérivée partielle au site `x`. -/
theorem g2_fderiv_site {F : (Site N → HH) → ℝ} (hF : ContDiff ℝ 1 F) (φ : Site N → HH) (x : Site N) (q e : HH) :
    fderiv ℝ (fun q : HH => F (Function.update φ x q)) q e = fderiv ℝ F (Function.update φ x q) (Pi.single x e) := by
  have h1 : HasFDerivAt F (fderiv ℝ F (Function.update φ x q)) (Function.update φ x q) :=
    (hF.differentiable one_ne_zero _).hasFDerivAt
  have h2 := h1.comp q (hasFDerivAt_update (𝕜 := ℝ) φ (i := x) q)
  have h3 : fderiv ℝ (fun q : HH => F (Function.update φ x q)) q = _ := h2.fderiv
  rw [h3, ContinuousLinearMap.comp_apply]
  congr 1
  funext y
  by_cases hy : y = x
  · subst hy
    simp
  · simp [hy]

/-- Équation (5), poids `e^H` compris dans `F`. `geler` et `Famille.ipp`. -/
theorem ipp_site {m : ℕ → Measure Boule} (hm : Famille m) (r : Site N → ℕ) (x : Site N) (e : HH)
    {F : (Site N → HH) → ℝ} (hF : ContDiff ℝ 1 F) :
    ∫ φ : Site N → Boule, inner ℝ e (φ x : HH) * F (fun y => (φ y : HH)) ∂(Measure.pi fun y => m (r y))
      = ∫ φ : Site N → Boule, fderiv ℝ F (fun y => (φ y : HH)) (Pi.single x e) ∂(Measure.pi fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  refine geler (m := fun y => m (r y)) (m' := fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) x ?_ ?_ ?_ ?_
  · intro y hy
    simp only [Pi.add_apply, Pi.single_eq_of_ne hy, add_zero]
  · exact (continuous_const.inner (continuous_subtype_val.comp (continuous_apply x))).mul (hF.continuous.comp g2_coe_continue)
  · exact ((hF.continuous_fderiv one_ne_zero).comp g2_coe_continue).clm_apply continuous_const
  · intro φ
    have hG : ContDiff ℝ 1 (fun q : HH => F (Function.update (fun y => (φ y : HH)) x q)) :=
      hF.comp (contDiff_update 1 (fun y => (φ y : HH)) x)
    have h := hm.ipp (r x) e _ hG
    simp only [g2_coe_update, Function.update_self, Pi.add_apply, Pi.single_eq_same]
    rw [h]
    exact integral_congr_ae (ae_of_all _ fun t => g2_fderiv_site hF _ x _ e)

/-- Le repère orthonormé `1, i, j, k`. -/
def g2_base : Fin 4 → HH := ![⟨1, 0, 0, 0⟩, ⟨0, 1, 0, 0⟩, ⟨0, 0, 1, 0⟩, ⟨0, 0, 0, 1⟩]

/-- Égalité de Parseval dans le repère. -/
theorem g2_base_parseval (a b : HH) : ∑ i, inner ℝ (g2_base i) a * inner ℝ (g2_base i) b = inner ℝ a b := by
  simp only [Fin.sum_univ_four, g2_base, Quaternion.inner_def, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star, Matrix.cons_val]
  ring

/-- Les quatre vecteurs du repère sont de norme 1. -/
theorem g2_base_norme (i : Fin 4) : inner ℝ (g2_base i) (g2_base i) = (1 : ℝ) := by
  rw [Quaternion.inner_self, Quaternion.normSq_def']
  fin_cases i <;> simp [g2_base]

/-- L'énergie d'un champ de spins dans la boule est continue. -/
theorem g2_energie_continue (β : ℝ) (U : ChampU N) : Continuous (fun φ : Site N → Boule => energie β U fun y => (φ y : HH)) :=
  (g2_energie_contDiff β U (n := 0)).continuous.comp g2_coe_continue

omit [∀ i, NeZero (N i)] in
/-- Le champ local d'un champ de spins dans la boule est continu. -/
theorem g2_champLocal_continue (β : ℝ) (U : ChampU N) (x : Site N) :
    Continuous (fun φ : Site N → Boule => champLocal β U (fun y => (φ y : HH)) x) := by
  unfold champLocal
  refine (continuous_finsetSum Finset.univ fun a _ => ?_).const_smul β
  exact (continuous_const.mul (continuous_subtype_val.comp (continuous_apply (x + dep N a)))).mul continuous_const

/-- Équation (3) au site `x`. -/
theorem g2_poids_site {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (x : Site N) :
    ∫ φ : Site N → Boule, (1 - ‖(φ x : HH)‖ ^ 2) * Real.exp (energie β U fun y => (φ y : HH)) ∂(Measure.pi fun y => m (r y))
      = ∫ φ : Site N → Boule, 2 * r x * Real.exp (energie β U fun y => (φ y : HH))
          ∂(Measure.pi fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have hexp : Continuous (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) :=
    (g2_energie_continue β U).rexp
  refine geler (m := fun y => m (r y)) (m' := fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) x ?_ ?_ ?_ ?_
  · intro y hy
    simp only [Pi.add_apply, Pi.single_eq_of_ne hy, add_zero]
  · exact (continuous_const.sub ((continuous_subtype_val.comp (continuous_apply x)).norm.pow 2)).mul hexp
  · exact continuous_const.mul hexp
  · intro φ
    have hG : Continuous (fun t : Boule => Real.exp (energie β U fun y => ((Function.update φ x t y : Boule) : HH))) :=
      hexp.comp (continuous_const.update x continuous_id)
    have h := hm.poids_rec (r x) _ hG
    simp only [Function.update_self, Pi.add_apply, Pi.single_eq_same]
    rw [h, integral_const_mul]

/-- Équation (5) pour `F = ⟨e, φ_x⟩ e^H`. -/
theorem g2_ipp_exp {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (x : Site N) (e : HH) :
    ∫ φ : Site N → Boule, inner ℝ e (φ x : HH) * (inner ℝ e (φ x : HH) * Real.exp (energie β U fun y => (φ y : HH)))
        ∂(Measure.pi fun y => m (r y))
      = ∫ φ : Site N → Boule, (inner ℝ e e + inner ℝ e (φ x : HH) * inner ℝ e (champLocal β U (fun y => (φ y : HH)) x))
          * Real.exp (energie β U fun y => (φ y : HH)) ∂(Measure.pi fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) := by
  have hF : ContDiff ℝ 1 (fun φ : Site N → HH => inner ℝ e (φ x) * Real.exp (energie β U φ)) :=
    (contDiff_const.inner ℝ (contDiff_apply ℝ HH x)).mul (g2_energie_contDiff β U).exp
  rw [ipp_site hm r x e hF]
  refine integral_congr_ae (ae_of_all _ fun φ => ?_)
  have h1 : HasFDerivAt (fun φ : Site N → HH => inner ℝ e (φ x))
      ((innerSL ℝ e).comp (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Site N => HH) x)) (fun y => (φ y : HH)) :=
    ((innerSL ℝ e).comp (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Site N => HH) x)).hasFDerivAt
  have h2 : HasFDerivAt (fun φ : Site N → HH => Real.exp (energie β U φ))
      (Real.exp (energie β U fun y => (φ y : HH)) • fderiv ℝ (energie β U) (fun y => (φ y : HH))) (fun y => (φ y : HH)) :=
    ((g2_energie_contDiff β U (n := 1)).differentiable one_ne_zero _).hasFDerivAt.exp
  have h3 := (h1.mul h2).fderiv
  simp only [Pi.mul_def] at h3
  beta_reduce
  rw [h3]
  simp only [add_apply, smul_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.proj_apply, innerSL_apply_apply, Pi.single_eq_same, energie_derivee, smul_eq_mul]
  ring

/-- **Identité d'une visite**, équation (6) à gauche. -/
theorem visite {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (x : Site N) :
    W m β U r = ∫ φ : Site N → Boule, (2 * r x + 4 + inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x))
      * Real.exp (energie β U fun y => (φ y : HH)) ∂(Measure.pi fun y => m ((r + (Pi.single x 1 : Site N → ℕ)) y)) := by
  -- L'identité vaut pour tous les côtés : `hN` ne sert qu'à partir de `encadrement`.
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have hexp : Continuous (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) :=
    (g2_energie_continue β U).rexp
  have hspin : Continuous (fun φ : Site N → Boule => (φ x : HH)) := continuous_subtype_val.comp (continuous_apply x)
  have hloc := g2_champLocal_continue β U x
  -- `1 = (1 - |φ_x|²) + ∑_e ⟨e, φ_x⟩²`
  have hdec : ∀ φ : Site N → Boule, Real.exp (energie β U fun y => (φ y : HH))
      = (1 - ‖(φ x : HH)‖ ^ 2) * Real.exp (energie β U fun y => (φ y : HH))
        + ∑ i, inner ℝ (g2_base i) (φ x : HH) * (inner ℝ (g2_base i) (φ x : HH) * Real.exp (energie β U fun y => (φ y : HH))) := by
    intro φ
    have h := g2_base_parseval (φ x : HH) (φ x : HH)
    rw [real_inner_self_eq_norm_sq] at h
    simp only [← mul_assoc, ← Finset.sum_mul, h]
    ring
  -- la somme sur `e` dans le membre de droite
  have hrec : ∀ φ : Site N → Boule,
      (2 * r x + 4 + inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)) * Real.exp (energie β U fun y => (φ y : HH))
        = 2 * r x * Real.exp (energie β U fun y => (φ y : HH))
          + ∑ i, (inner ℝ (g2_base i) (g2_base i)
            + inner ℝ (g2_base i) (φ x : HH) * inner ℝ (g2_base i) (champLocal β U (fun y => (φ y : HH)) x))
              * Real.exp (energie β U fun y => (φ y : HH)) := by
    intro φ
    rw [← Finset.sum_mul, Finset.sum_add_distrib, g2_base_parseval]
    simp only [g2_base_norme, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    ring
  unfold W
  rw [integral_congr_ae (ae_of_all _ hdec), integral_congr_ae (ae_of_all _ hrec), integral_add, integral_add,
    integral_finsetSum, integral_finsetSum, g2_poids_site hm]
  · congr 1
    exact Finset.sum_congr rfl fun i _ => g2_ipp_exp hm β U r x (g2_base i)
  · intro i _
    exact g2_integrable (((continuous_const.add ((continuous_const.inner hspin).mul (continuous_const.inner hloc)))).mul hexp)
  · intro i _
    exact g2_integrable ((continuous_const.inner hspin).mul ((continuous_const.inner hspin).mul hexp))
  · exact g2_integrable (continuous_const.mul hexp)
  · exact g2_integrable (continuous_finsetSum _ fun i _ =>
      ((continuous_const.add ((continuous_const.inner hspin).mul (continuous_const.inner hloc)))).mul hexp)
  · exact g2_integrable ((continuous_const.sub (hspin.norm.pow 2)).mul hexp)
  · exact g2_integrable (continuous_finsetSum _ fun i _ =>
      (continuous_const.inner hspin).mul ((continuous_const.inner hspin).mul hexp))

omit [∀ i, NeZero (N i)] in
/-- Un pas change de site, dès que tous les côtés valent au moins 2. -/
theorem g2_pas_ne (hN : ∀ i, 2 ≤ N i) (x : Site N) (a : Pas d) : x + dep N a ≠ x := by
  have hu : unite N a.1 ≠ 0 := by
    intro h
    have h1 : (1 : ZMod (N a.1)) = 0 := by simpa [unite] using congrFun h a.1
    have : Fact (1 < N a.1) := ⟨hN a.1⟩
    exact one_ne_zero h1
  intro h
  have h0 : dep N a = 0 := by simpa using h
  unfold dep at h0
  split_ifs at h0
  · exact hu h0
  · exact hu (neg_eq_zero.mp h0)

omit [∀ i, NeZero (N i)] in
/-- `b_x` ne lit pas le spin `x`. -/
theorem g2_champLocal_update (hN : ∀ i, 2 ≤ N i) (β : ℝ) (U : ChampU N) (φ : Site N → HH) (x : Site N) (q : HH) :
    champLocal β U (Function.update φ x q) x = champLocal β U φ x := by
  unfold champLocal
  congr 1
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [Function.update_of_ne (g2_pas_ne hN x a)]

/-- `H` est affine en le spin `x`, de pente `b_x`. -/
theorem g2_energie_update (hN : ∀ i, 2 ≤ N i) (β : ℝ) (U : ChampU N) (φ : Site N → HH) (x : Site N) (q : HH) :
    energie β U (Function.update φ x q) = energie β U φ + inner ℝ (q - φ x) (champLocal β U φ x) := by
  have hu : Function.update φ x q = φ + (1 : ℝ) • (Pi.single x (q - φ x) : Site N → HH) := by
    funext y
    by_cases hy : y = x
    · subst hy
      simp
    · simp [hy]
  have h0 : g2_forme U (Pi.single x (q - φ x)) (Pi.single x (q - φ x)) = 0 := by
    have h := g2_forme_single U (Pi.single x (q - φ x)) x (q - φ x)
    have hz : ∑ a : Pas d, (transport U x a : HH) * (Pi.single x (q - φ x) : Site N → HH) (x + dep N a) * star (transport U x a : HH) = 0 := by
      refine Finset.sum_eq_zero fun a _ => ?_
      rw [Pi.single_eq_of_ne (g2_pas_ne hN x a), mul_zero, zero_mul]
    rw [hz, inner_zero_right] at h
    linarith
  rw [hu, g2_energie_forme, g2_forme_droite, h0, g2_forme_single, g2_energie_forme, champLocal, real_inner_smul_right]
  ring

/-- Conjuguer par un quaternion unitaire garde la norme. -/
theorem g2_norme_conj (u : SU2) (q : HH) : ‖(u : HH) * q * star (u : HH)‖ = ‖q‖ := by
  have hu : ‖(u : HH)‖ = 1 := CStarRing.norm_of_mem_unitary u.2
  rw [norm_mul, norm_mul, norm_star, hu, one_mul, mul_one]

omit [∀ i, NeZero (N i)] in
/-- `|b_x| ≤ 2dβ` sur la boule. -/
theorem g2_champLocal_norme {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (φ : Site N → HH) (hφ : ∀ y, ‖φ y‖ ≤ 1) (x : Site N) :
    ‖champLocal β U φ x‖ ≤ 2 * d * β := by
  have hs : ‖∑ a : Pas d, (transport U x a : HH) * φ (x + dep N a) * star (transport U x a : HH)‖ ≤ 2 * d := by
    calc ‖∑ a : Pas d, (transport U x a : HH) * φ (x + dep N a) * star (transport U x a : HH)‖
        ≤ ∑ _a : Pas d, (1 : ℝ) := norm_sum_le_of_le _ fun a _ => by
          rw [g2_norme_conj]
          exact hφ _
      _ = 2 * d := by
          rw [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, Fintype.card_bool, nsmul_eq_mul]
          push_cast
          ring
  unfold champLocal
  rw [norm_smul, Real.norm_of_nonneg hβ, mul_comm]
  exact mul_le_mul_of_nonneg_right hs hβ

/-- Changer `φ_x` en `-φ_x` conserve la mesure produit. -/
theorem g2_reflexion {m : ℕ → Measure Boule} (hm : Famille m) (r : Site N → ℕ) (x : Site N) {F : (Site N → Boule) → ℝ}
    (hF : Continuous F) :
    ∫ φ, F φ ∂(Measure.pi fun y => m (r y)) = ∫ φ, F (Function.update φ x (-φ x)) ∂(Measure.pi fun y => m (r y)) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  refine geler (m := fun y => m (r y)) (m' := fun y => m (r y)) x (fun _ _ => rfl) hF
    (hF.comp (continuous_id.update x (continuous_apply x).neg)) fun φ => ?_
  have hG : Continuous (fun t : Boule => F (Function.update φ x t)) := hF.comp (continuous_const.update x continuous_id)
  simp only [Function.update_self, Function.update_idem]
  calc ∫ t, F (Function.update φ x t) ∂m (r x)
      = ∫ t, F (Function.update φ x t) ∂(m (r x)).map (fun t : Boule => -t) := by rw [(hm.paire (r x)).map_eq]
    _ = ∫ t, F (Function.update φ x (-t)) ∂m (r x) :=
        integral_map (hm.paire (r x)).measurable.aemeasurable hG.aestronglyMeasurable

/-- Le terme de champ local est d'intégrale positive : `2 ∫ τ e^H = ∫ τ (1 - e^{-2τ}) e^H ≥ 0`. -/
theorem g2_champ_positif {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (x : Site N) :
    0 ≤ ∫ φ : Site N → Boule, inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)
      * Real.exp (energie β U fun y => (φ y : HH)) ∂(Measure.pi fun y => m (r y)) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have hexp : Continuous (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) :=
    (g2_energie_continue β U).rexp
  have hspin : Continuous (fun φ : Site N → Boule => (φ x : HH)) := continuous_subtype_val.comp (continuous_apply x)
  have hF : Continuous (fun φ : Site N → Boule => inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)
      * Real.exp (energie β U fun y => (φ y : HH))) := (hspin.inner (g2_champLocal_continue β U x)).mul hexp
  have hrefl := g2_reflexion hm r x hF
  have hF' : Continuous (fun φ : Site N → Boule =>
      inner ℝ ((Function.update φ x (-φ x) x : Boule) : HH) (champLocal β U (fun y => ((Function.update φ x (-φ x) y : Boule) : HH)) x)
        * Real.exp (energie β U fun y => ((Function.update φ x (-φ x) y : Boule) : HH))) :=
    hF.comp (continuous_id.update x (continuous_apply x).neg)
  have hsomme : 0 ≤ ∫ φ : Site N → Boule, (inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)
        * Real.exp (energie β U fun y => (φ y : HH))
      + inner ℝ ((Function.update φ x (-φ x) x : Boule) : HH) (champLocal β U (fun y => ((Function.update φ x (-φ x) y : Boule) : HH)) x)
        * Real.exp (energie β U fun y => ((Function.update φ x (-φ x) y : Boule) : HH))) ∂(Measure.pi fun y => m (r y)) := by
    refine integral_nonneg fun φ => ?_
    simp only [Pi.zero_apply, g2_coe_update, g2_champLocal_update hN, g2_energie_update hN, Function.update_self, coe_neg_closedBall]
    set τ : ℝ := inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x) with hτ
    set H : ℝ := energie β U fun y => (φ y : HH) with hH
    have h1 : inner ℝ (-(φ x : HH)) (champLocal β U (fun y => (φ y : HH)) x) = -τ := by rw [inner_neg_left]
    have h2 : inner ℝ (-(φ x : HH) - (φ x : HH)) (champLocal β U (fun y => (φ y : HH)) x) = -(2 * τ) := by
      rw [inner_sub_left, inner_neg_left]
      ring
    rw [h1, h2, Real.exp_add]
    have hpos := Real.exp_pos H
    have hmono : 0 ≤ τ * (1 - Real.exp (-(2 * τ))) := by
      rcases le_total 0 τ with h | h
      · refine mul_nonneg h (sub_nonneg.mpr (Real.exp_le_one_iff.mpr ?_))
        linarith
      · refine mul_nonneg_of_nonpos_of_nonpos h (sub_nonpos.mpr (Real.one_le_exp_iff.mpr ?_))
        linarith
    have hfin : τ * Real.exp H + -τ * (Real.exp H * Real.exp (-(2 * τ))) = τ * (1 - Real.exp (-(2 * τ))) * Real.exp H := by ring
    rw [hfin]
    exact mul_nonneg hmono hpos.le
  rw [integral_add (g2_integrable hF) (g2_integrable hF'), ← hrefl] at hsomme
  linarith

/-- Équation (6) à droite, pour TOUT champ `U`. Première inégalité : changer `φ x` en `-φ x` (`Famille.paire`), `τ (1 - e^{-2τ}) ≥ 0`. -/
theorem encadrement {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (r : Site N → ℕ) (x : Site N) :
    (2 * r x + 4) * W m β U (r + Pi.single x 1) ≤ W m β U r ∧
      W m β U r ≤ (2 * r x + 4 + 2 * d * β) * W m β U (r + Pi.single x 1) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have hexp : Continuous (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) :=
    (g2_energie_continue β U).rexp
  have hspin : Continuous (fun φ : Site N → Boule => (φ x : HH)) := continuous_subtype_val.comp (continuous_apply x)
  have hloc := g2_champLocal_continue β U x
  rw [visite hm hN β U r x]
  constructor
  · -- minoration : le terme en `⟨φ_x, b_x⟩` est positif
    have hpos := g2_champ_positif hm hN β U (r + (Pi.single x 1 : Site N → ℕ)) x
    have hdec : ∀ φ : Site N → Boule,
        (2 * r x + 4 + inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)) * Real.exp (energie β U fun y => (φ y : HH))
          = (2 * r x + 4) * Real.exp (energie β U fun y => (φ y : HH))
            + inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x) * Real.exp (energie β U fun y => (φ y : HH)) :=
      fun φ => by ring
    have hc1 : Continuous (fun φ : Site N → Boule => (2 * (r x : ℝ) + 4) * Real.exp (energie β U fun y => (φ y : HH))) :=
      continuous_const.mul hexp
    have hc2 : Continuous (fun φ : Site N → Boule =>
        inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x) * Real.exp (energie β U fun y => (φ y : HH))) :=
      (hspin.inner hloc).mul hexp
    rw [integral_congr_ae (ae_of_all _ hdec), integral_add (g2_integrable hc1) (g2_integrable hc2), integral_const_mul]
    exact le_add_of_nonneg_right hpos
  · -- majoration : `⟨φ_x, b_x⟩ ≤ 2dβ`
    unfold W
    rw [← integral_const_mul]
    refine integral_mono (g2_integrable ((continuous_const.add (hspin.inner hloc)).mul hexp))
      (g2_integrable (continuous_const.mul hexp)) fun φ => ?_
    have hφ : ∀ y, ‖(φ y : HH)‖ ≤ 1 := fun y => mem_closedBall_zero_iff.mp (φ y).2
    have hτ : inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x) ≤ 2 * d * β :=
      calc inner ℝ (φ x : HH) (champLocal β U (fun y => (φ y : HH)) x)
          ≤ ‖(φ x : HH)‖ * ‖champLocal β U (fun y => (φ y : HH)) x‖ := real_inner_le_norm _ _
        _ ≤ 1 * ‖champLocal β U (fun y => (φ y : HH)) x‖ := mul_le_mul_of_nonneg_right (hφ x) (norm_nonneg _)
        _ ≤ 2 * d * β := by
            rw [one_mul]
            exact g2_champLocal_norme hβ U _ hφ x
    exact mul_le_mul_of_nonneg_right (by linarith) (Real.exp_pos _).le

/-- `W_r ≥ 0` : intégrale d'une exponentielle. -/
theorem g2_W_nonneg (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) : 0 ≤ W m β U r :=
  integral_nonneg fun _ => (Real.exp_pos _).le

/-- La minoration de `encadrement`, itérée `k` fois au même site. -/
theorem g2_visites_site {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N)
    (r : Site N → ℕ) (x : Site N) (k : ℕ) :
    2 ^ k * ((k + 1).factorial : ℝ) * W m β U (r + Pi.single x k) ≤ W m β U r := by
  induction k with
  | zero => simp
  | succ k ih =>
    have h := (encadrement hm hN hβ U (r + Pi.single x k) x).1
    have hs : r + Pi.single x k + Pi.single x 1 = r + Pi.single x (k + 1) := by rw [add_assoc, ← Pi.single_add]
    rw [hs, Pi.add_apply, Pi.single_eq_same] at h
    have hW := g2_W_nonneg m β U (r + Pi.single x (k + 1))
    have h1 : 2 * ((k : ℝ) + 2) * W m β U (r + Pi.single x (k + 1)) ≤ W m β U (r + Pi.single x k) := by
      refine le_trans (mul_le_mul_of_nonneg_right ?_ hW) h
      push_cast
      have hr : (0 : ℝ) ≤ (r x : ℝ) := Nat.cast_nonneg _
      linarith
    have hc : (0 : ℝ) ≤ 2 ^ k * ((k + 1).factorial : ℝ) := by positivity
    calc 2 ^ (k + 1) * ((k + 1 + 1).factorial : ℝ) * W m β U (r + Pi.single x (k + 1))
        = 2 ^ k * ((k + 1).factorial : ℝ) * (2 * ((k : ℝ) + 2) * W m β U (r + Pi.single x (k + 1))) := by
          rw [Nat.factorial_succ (k + 1)]
          push_cast
          ring
      _ ≤ 2 ^ k * ((k + 1).factorial : ℝ) * W m β U (r + Pi.single x k) := mul_le_mul_of_nonneg_left h1 hc
      _ ≤ W m β U r := ih

/-- `(2t)^k ≤ 2^k (k+1)! e^t` si `k > 0` ; pour `k = 0` les deux membres valent 1, sans l'exponentielle. -/
theorem g2_facteur {t : ℝ} (ht : 0 < t) (k : ℕ) :
    (2 * t) ^ k ≤ 2 ^ k * ((k + 1).factorial : ℝ) * Real.exp (t * if 0 < k then 1 else 0) := by
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · simp
  · have hi : (if 0 < k then (1 : ℝ) else 0) = 1 := by simp [hk]
    rw [hi, mul_one, mul_pow, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ (by positivity)
    have h1 : t ^ k ≤ (k.factorial : ℝ) * Real.exp t := by
      have h := Real.pow_div_factorial_le_exp t ht.le k
      rw [div_le_iff₀ (by positivity)] at h
      linarith
    have h2 : (k.factorial : ℝ) ≤ ((k + 1).factorial : ℝ) := by exact_mod_cast Nat.factorial_le (Nat.le_succ k)
    exact h1.trans (mul_le_mul_of_nonneg_right h2 (Real.exp_pos t).le)

/-- Équation (7) pour les visites d'un ensemble `S` de sites. -/
theorem g2_visites_ensemble {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N)
    (r v : Site N → ℕ) {t : ℝ} (ht : 0 < t) (S : Finset (Site N)) :
    W m β U (r + ∑ z ∈ S, Pi.single z (v z))
      ≤ W m β U r * ∏ z ∈ S, (((2 * t) ^ v z)⁻¹ * Real.exp (t * if 0 < v z then 1 else 0)) := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | insert x S hx ih =>
    have hs : r + ∑ z ∈ insert x S, (Pi.single z (v z) : Site N → ℕ) = r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x) := by
      rw [Finset.sum_insert hx]
      abel
    have h1 := g2_visites_site hm hN hβ U (r + ∑ z ∈ S, Pi.single z (v z)) x (v x)
    have hW := g2_W_nonneg m β U (r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x))
    have hp : 0 < (2 * t) ^ v x := by positivity
    have he := Real.exp_pos (t * if 0 < v x then 1 else 0)
    have h2 : W m β U (r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x))
        ≤ W m β U (r + ∑ z ∈ S, Pi.single z (v z)) * (((2 * t) ^ v x)⁻¹ * Real.exp (t * if 0 < v x then 1 else 0)) := by
      rw [← mul_assoc, mul_comm _ ((2 * t) ^ v x)⁻¹, mul_assoc, ← div_eq_inv_mul, le_div_iff₀ hp]
      calc W m β U (r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x)) * (2 * t) ^ v x
          ≤ W m β U (r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x))
              * (2 ^ v x * ((v x + 1).factorial : ℝ) * Real.exp (t * if 0 < v x then 1 else 0)) :=
            mul_le_mul_of_nonneg_left (g2_facteur ht (v x)) hW
        _ = 2 ^ v x * ((v x + 1).factorial : ℝ) * W m β U (r + ∑ z ∈ S, Pi.single z (v z) + Pi.single x (v x))
              * Real.exp (t * if 0 < v x then 1 else 0) := by ring
        _ ≤ W m β U (r + ∑ z ∈ S, Pi.single z (v z)) * Real.exp (t * if 0 < v x then 1 else 0) :=
            mul_le_mul_of_nonneg_right h1 he.le
    rw [hs, Finset.prod_insert hx]
    refine h2.trans ?_
    calc W m β U (r + ∑ z ∈ S, Pi.single z (v z)) * (((2 * t) ^ v x)⁻¹ * Real.exp (t * if 0 < v x then 1 else 0))
        ≤ (W m β U r * ∏ z ∈ S, (((2 * t) ^ v z)⁻¹ * Real.exp (t * if 0 < v z then 1 else 0)))
            * (((2 * t) ^ v x)⁻¹ * Real.exp (t * if 0 < v x then 1 else 0)) :=
          mul_le_mul_of_nonneg_right ih (by positivity)
      _ = _ := by ring

/-- Équation (7). `t^v/v! ≤ e^t` : `Real.pow_div_factorial_le_exp`. -/
theorem poids_visites {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (r v : Site N → ℕ) {t : ℝ} (ht : 0 < t) :
    W m β U (r + v) ≤ W m β U r * ((2 * t) ^ (∑ z, v z))⁻¹ * Real.exp (t * (Finset.univ.filter fun z => 0 < v z).card) := by
  have h := g2_visites_ensemble hm hN hβ U r v ht Finset.univ
  have hv : ∑ z, (Pi.single z (v z) : Site N → ℕ) = v := Finset.univ_sum_single v
  have hcarte : ∑ z, (t * if 0 < v z then 1 else 0) = t * (Finset.univ.filter fun z => 0 < v z).card := by
    rw [← Finset.mul_sum, Finset.sum_boole]
  rw [hv, Finset.prod_mul_distrib, ← Real.exp_sum, hcarte, Finset.prod_inv_distrib, Finset.prod_pow_eq_pow_sum, ← mul_assoc] at h
  exact h

end Marches
end Ecran
