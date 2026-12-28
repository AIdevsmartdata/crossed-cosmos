/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

What the statements on the infinite states mean; witnesses; the gauge invariant example of the text.
Part 27 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesTheorem
/-! # Ce que disent les énoncés sur les états infinis, pour un lecteur extérieur

Rien ici ne sert à démontrer `theoreme_1_1` ; tout sert à le lire.
1. « `F` est portée par la région `P` » : la mesurabilité pour `tribu P` équivaut à être borélienne et à ne lire que `P` (`mesurable_tribu_iff`).
2. La limite périodique est une limite dans l'espace `ProbabilityMeasure` de Mathlib (`limite_faible`).
3. L'énoncé sans tribu, pour des fonctions boréliennes qui ne lisent que leur demi-espace (`ecrantage_lu`).
4. L'énoncé n'est ni vide ni trivial : les coordonnées vectorielles des liens de temps remplissent les hypothèses, leur norme est strictement positive dans toute limite
   périodique (`temoin_limite`), et à `t = 0` l'inégalité est alors une égalité entre nombres strictement positifs (`egalite_zero`).
5. L'exemple du texte, `v_x · Im U_p`, est invariant de jauge, impair, continu et local (`exempleJauge_admissible`) ; ce que le théorème en dit : `exemple_ecrante`. -/
open MeasureTheory Filter Topology
open scoped BigOperators ComplexConjugate ENNReal
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Lire une région -/

theorem ep_vers_champ {Ω : Type*} [MeasurableSpace Ω] {a : Ω → LienZ d → SU2} {b : Ω → SiteZ d → SU2} (ha : ∀ l, Measurable fun ω => a ω l)
    (hb : ∀ x, Measurable fun ω => b ω x) : Measurable fun ω => ((a ω, b ω) : ChampZ d) :=
  (Measurable.of_eval ha).prodMk (Measurable.of_eval hb)

open Classical in
/-- Oublier le champ hors de `P` : y mettre 1. -/
def masque (P : Set (SiteZ d)) (ω : ChampZ d) : ChampZ d := (fun l => if l ∈ liensDe P then ω.1 l else 1, fun x => if x ∈ P then ω.2 x else 1)

theorem masque_mesurable (P : Set (SiteZ d)) : Measurable[tribu P] (masque P) := by
  classical
  refine @ep_vers_champ d (ChampZ d) (tribu P) _ _ (fun l => ?_) fun x => ?_
  · by_cases h : l ∈ liensDe P
    · simp only [h, ite_true]
      exact Measurable.of_comap_le (le_sup_of_le_left (le_iSup₂_of_le l h le_rfl))
    · simp only [h, ite_false]
      exact measurable_const
  · by_cases h : x ∈ P
    · simp only [h, ite_true]
      exact Measurable.of_comap_le (le_sup_of_le_right (le_iSup₂_of_le x h le_rfl))
    · simp only [h, ite_false]
      exact measurable_const

/-- **Mesurable pour `tribu P` = borélienne, et ne lit que les sites de `P` et les liens dont les deux bouts sont dans `P`.** -/
theorem mesurable_tribu_iff {E : Type*} [MeasurableSpace E] [MeasurableSingletonClass E] (P : Set (SiteZ d)) (F : ChampZ d → E) :
    Measurable[tribu P] F ↔ Measurable F ∧ Lit P F := by
  constructor
  · intro h
    refine ⟨h.mono (tribu_le P) le_rfl, fun ω ω' h1 h2 => ?_⟩
    refine (h.mono (ep_tribu_le P) le_rfl).factorsThrough ?_
    exact Prod.ext (funext fun l => h1 l.1 l.2) (funext fun x => h2 x.1 x.2)
  · rintro ⟨h1, h2⟩
    have e : F = F ∘ masque P := by
      classical
      funext ω
      refine h2 _ _ (fun l hl => ?_) fun x hx => ?_
      · simp only [masque, hl, ite_true]
      · simp only [masque, hx, ite_true]
    rw [e]
    exact h1.comp (masque_mesurable P)

/-! ## 2. La limite faible de Mathlib -/

/-- La loi du tore, comme élément de l'espace des probabilités de Mathlib. -/
def probaZ (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β : ℝ) : ProbabilityMeasure (ChampZ d) := ⟨loiZ N β, loiZ_proba β⟩

/-- `LimitePeriodique` est une convergence dans `ProbabilityMeasure (ChampZ d)`, dont la topologie est celle de la convergence faible. -/
theorem limite_faible {β : ℝ} {m : ProbabilityMeasure (ChampZ d)} : LimitePeriodique β (m : Measure (ChampZ d)) ↔
    ∃ (N : ℕ → Fin d → ℕ) (_ : ∀ k i, NeZero (N k i)), (∀ i, Tendsto (fun k => N k i) atTop atTop) ∧ Tendsto (fun k => probaZ (N k) β) atTop (𝓝 m) := by
  constructor
  · rintro ⟨-, N, hN, h1, h2⟩
    exact ⟨N, hN, h1, ProbabilityMeasure.tendsto_iff_forall_integral_tendsto.2 fun F => h2 ⟨F, F.continuous⟩⟩
  · rintro ⟨N, hN, h1, h2⟩
    exact ⟨m.2, N, hN, h1, fun F => ProbabilityMeasure.tendsto_iff_forall_integral_tendsto.1 h2 (BoundedContinuousFunction.mkOfCompact F)⟩

/-- Périodiser ne perd rien : deux champs du tore qui ont la même lecture périodique sont égaux. -/
theorem periodise_injective (N : Fin d → ℕ) [∀ i, NeZero (N i)] : Function.Injective (periodise N) := by
  have h : ∀ x : Site N, reduire N (fun i => ((x i).val : ℤ)) = x := fun x => by
    funext i
    simp only [reduire, Int.cast_natCast, ZMod.natCast_zmod_val]
  intro p q hpq
  refine Prod.ext (funext fun l => ?_) (funext fun x => ?_)
  · have h1 := congrFun (congrArg Prod.fst hpq) (fun i => ((l.1 i).val : ℤ), l.2)
    simp only [periodise, h] at h1
    exact h1
  · have h1 := congrFun (congrArg Prod.snd hpq) (fun i => ((x i).val : ℤ))
    simp only [periodise, h] at h1
    exact h1

/-- Le renversement du temps, la translation et la réflexion de `ℤ^d` sont ceux du tore. -/
theorem JZ_periodise (N : Fin d → ℕ) (p : ChampU N × ChampV N) : JZ (periodise N p) = periodise N (J p) := rfl

/-! ## 3. L'énoncé sans tribu -/

/-- **L'inégalité (1.2) du texte**, dans une limite périodique, pour deux fonctions boréliennes de carré intégrable, `F` ne lisant que `x_j ≤ 0` et `G` que `x_j ≥ t`
(les deux bouts d'un lien comptent). -/
theorem ecrantage_lu (hd : 2 ≤ d) {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {F G : ChampZ d → ℂ}
    (hF : MemLp F 2 μ) (hG : MemLp G 2 μ) (hFb : Measurable F) (hGb : Measurable G) (hFl : Lit {x | x j ≤ 0} F) (hGl : Lit {x | (t : ℤ) ≤ x j} G)
    (hodd : (∀ ω, F (JZ ω) = -F ω) ∨ ∀ ω, G (JZ ω) = -G ω) :
    ‖∫ ω, conj (F ω) * G ω ∂μ - conj (∫ ω, F ω ∂μ) * ∫ ω, G ω ∂μ‖
      ≤ Real.exp (-(cPublie d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) * √(∫ ω, ‖G ω‖ ^ 2 ∂μ) :=
  ecrantage_periodique_publie hd hβ hμ j t hF hG ((mesurable_tribu_iff _ F).2 ⟨hFb, hFl⟩).stronglyMeasurable.aestronglyMeasurable
    ((mesurable_tribu_iff _ G).2 ⟨hGb, hGl⟩).stronglyMeasurable.aestronglyMeasurable (hodd.imp (fun h => ae_of_all _ h) fun h => ae_of_all _ h)

/-! ## 4. Témoin : les coordonnées vectorielles ne sont pas nulles dans la limite -/

section Temoin
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-- Retirer au sort le spin d'un site : échanger la valeur en `x` avec une variable indépendante de même loi conserve la mesure produit. -/
theorem ep_relance {ι Y : Type*} [Fintype ι] [DecidableEq ι] [MeasurableSpace Y] (ν : Measure Y) [IsProbabilityMeasure ν] (x : ι) :
    MeasurePreserving (fun p : (ι → Y) × (Unit → Y) => (Function.update p.1 x (p.2 ()), fun _ : Unit => p.1 x))
      ((Measure.pi fun _ => ν).prod (Measure.pi fun _ => ν)) ((Measure.pi fun _ => ν).prod (Measure.pi fun _ => ν)) := by
  have h1 := measurePreserving_sumPiEquivProdPi_symm (X := fun _ : ι ⊕ Unit => Y) (fun _ => ν)
  have h2 := ep_reindexe ν (Equiv.swap (Sum.inl x) (Sum.inr ()) : ι ⊕ Unit ≃ ι ⊕ Unit)
  have h3 := measurePreserving_sumPiEquivProdPi (X := fun _ : ι ⊕ Unit => Y) (fun _ => ν)
  have h := h3.comp (h2.comp h1)
  refine (congrArg (fun f => MeasurePreserving f ((Measure.pi fun _ => ν).prod (Measure.pi fun _ => ν)) ((Measure.pi fun _ => ν).prod (Measure.pi fun _ => ν))) ?_).mp h
  funext p
  refine Prod.ext (funext fun y => ?_) (funext fun u => ?_)
  · change (MeasurableEquiv.sumPiEquivProdPi (fun _ : ι ⊕ Unit => Y)).symm p (Equiv.swap (Sum.inl x) (Sum.inr ()) (Sum.inl y)) = Function.update p.1 x (p.2 ()) y
    by_cases hy : y = x
    · subst hy
      rw [Equiv.swap_apply_left, Function.update_self]
      rfl
    · rw [Equiv.swap_apply_of_ne_of_ne (fun h => hy (Sum.inl.inj h)) (by simp), Function.update_of_ne hy]
      rfl
  · change (MeasurableEquiv.sumPiEquivProdPi (fun _ : ι ⊕ Unit => Y)).symm p (Equiv.swap (Sum.inl x) (Sum.inr ()) (Sum.inr u)) = p.1 x
    rw [Equiv.swap_apply_right]
    rfl

/-- Changer un spin change l'énergie d'au plus `4 d` : `2 d` liens touchent le site, et chacun change d'au plus 2. -/
theorem ep_changer_spin (U : ChampU N) (V : ChampV N) (x : Site N) (v : SU2) : actionV U (Function.update V x v) - 4 * d ≤ actionV U V := by
  classical
  let T : ChampV N → Lien N → ℝ := fun V l => ((V l.1 * U l * (V (l.1 + unite N l.2))⁻¹ * (U l)⁻¹ : SU2) : HH).re
  have hT : ∀ V l, |T V l| ≤ 1 := fun V l => g8b_coord_borne (V l.1 * U l * (V (l.1 + unite N l.2))⁻¹ * (U l)⁻¹) 0
  have h1 : ∀ l : Lien N, T (Function.update V x v) l - T V l ≤ 2 * ((if l.1 = x then 1 else 0) + if l.1 = x - unite N l.2 then 1 else 0) := by
    intro l
    have h2 := abs_le.1 (hT (Function.update V x v) l)
    have h3 := abs_le.1 (hT V l)
    by_cases ha : l.1 = x
    · rw [ite_eq_left ha]
      split_ifs
      all_goals linarith [h2.2, h3.1]
    · by_cases hb : l.1 = x - unite N l.2
      · rw [ite_eq_right ha, ite_eq_left hb]
        linarith [h2.2, h3.1]
      · have hb' : l.1 + unite N l.2 ≠ x := fun h => hb (eq_sub_of_add_eq h)
        have e : T (Function.update V x v) l = T V l := by
          simp only [T, Function.update_of_ne ha, Function.update_of_ne hb']
        rw [e, ite_eq_right ha, ite_eq_right hb]
        norm_num
  have h2 : ∑ l : Lien N, 2 * ((if l.1 = x then (1 : ℝ) else 0) + if l.1 = x - unite N l.2 then 1 else 0) = 4 * d := by
    rw [← Finset.mul_sum, Finset.sum_add_distrib, Fintype.sum_prod_type_right, Fintype.sum_prod_type_right]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, ite_true, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    ring
  have h3 := Finset.sum_le_sum fun l (_ : l ∈ Finset.univ) => h1 l
  rw [h2, Finset.sum_sub_distrib] at h3
  change actionV U (Function.update V x v) - actionV U V ≤ 4 * d at h3
  linarith

/-- **Borne inférieure uniforme en le volume** : la loi d'un spin a une densité au moins `e^{-4dβ}` par rapport à la mesure de Haar. -/
theorem ep_spin_minore {β : ℝ} (hβ : 0 ≤ β) (x : Site N) {f : SU2 → ℝ} (hf : Continuous f) (hf0 : ∀ u, 0 ≤ f u) :
    Real.exp (-(4 * d * β)) * ∫ u, f u ∂haar ≤ ∫ p, f (p.2 x) ∂Fidelite.loi N β := by
  have := g8b_sfiniV (N := N); have := g0_probaU (N := N); have := g0_probaV (N := N)
  have hFc : Continuous fun p : ChampU N × ChampV N => f (p.2 x) := hf.comp ((continuous_apply x).comp continuous_snd)
  -- à `U` fixé
  have key : ∀ U : ChampU N, Real.exp (-(4 * d * β)) * (∫ u, f u ∂haar) * ∫ V, poids β U V ∂mesV N ≤ ∫ V, f (V x) * poids β U V ∂mesV N := by
    intro U
    let ρ : Measure (Unit → SU2) := Measure.pi fun _ => haar
    have hw := g0_poidsV_continue β U
    have hR := ep_relance (ι := Site N) haar x
    have hfx : Continuous fun V : ChampV N => f (V x) := hf.comp (continuous_apply x)
    have c1 : Continuous fun p : ChampV N × (Unit → SU2) => f (p.2 ()) * poids β U p.1 := (hf.comp ((continuous_apply ()).comp continuous_snd)).mul (hw.comp continuous_fst)
    have c2 : Continuous fun p : ChampV N × (Unit → SU2) => f (p.1 x) * poids β U p.1 := (hfx.comp continuous_fst).mul (hw.comp continuous_fst)
    have c3 : Continuous fun p : ChampV N × (Unit → SU2) => (Function.update p.1 x (p.2 ()), fun _ : Unit => p.1 x) :=
      (continuous_fst.update x ((continuous_apply ()).comp continuous_snd)).prodMk (continuous_pi fun _ => (continuous_apply x).comp continuous_fst)
    have e1 : ∫ p, f (p.2 ()) * poids β U p.1 ∂(mesV N).prod ρ = (∫ u, f u ∂haar) * ∫ V, poids β U V ∂mesV N := by
      have h1 : ∫ v : Unit → SU2, f (v ()) ∂ρ = ∫ u, f u ∂haar := by
        have h := measurePreserving_eval (fun _ : Unit => haar) ()
        conv_rhs => rw [← h.map_eq]
        rw [integral_map h.measurable.aemeasurable hf.aestronglyMeasurable]
      have h2 := integral_prod_mul (μ := mesV N) (ν := ρ) (fun V => poids β U V) fun v => f (v ())
      rw [h1] at h2
      rw [mul_comm, ← h2]
      exact integral_congr_ae (ae_of_all _ fun p => mul_comm _ _)
    have e2 : ∫ p, f (p.1 x) * poids β U p.1 ∂(mesV N).prod ρ = ∫ V, f (V x) * poids β U V ∂mesV N := by
      have h2 := integral_prod_mul (μ := mesV N) (ν := ρ) (fun V => f (V x) * poids β U V) fun _ => (1 : ℝ)
      simp only [mul_one, integral_const, probReal_univ, one_smul] at h2
      exact h2
    have e3 : ∫ p, f (p.1 x) * poids β U (Function.update p.1 x (p.2 ())) ∂(mesV N).prod ρ = ∫ p, f (p.2 ()) * poids β U p.1 ∂(mesV N).prod ρ := by
      have h : MeasurePreserving (fun p : ChampV N × (Unit → SU2) => (Function.update p.1 x (p.2 ()), fun _ : Unit => p.1 x)) ((mesV N).prod ρ) ((mesV N).prod ρ) := hR
      conv_rhs => rw [← h.map_eq]
      rw [integral_map h.measurable.aemeasurable c1.aestronglyMeasurable]
    rw [mul_assoc, ← e1, ← e2, ← e3, ← integral_const_mul]
    have c4 : Continuous fun p : ChampV N × (Unit → SU2) => f (p.1 x) * poids β U (Function.update p.1 x (p.2 ())) := c1.comp c3
    refine integral_mono ((lec_integrable c4).const_mul _) (lec_integrable c2) fun p => ?_
    beta_reduce
    have h1 : Real.exp (-(4 * d * β)) * poids β U (Function.update p.1 x (p.2 ())) ≤ poids β U p.1 := by
      unfold poids
      rw [← Real.exp_add]
      refine Real.exp_le_exp.2 ?_
      nlinarith [mul_le_mul_of_nonneg_left (ep_changer_spin U p.1 x (p.2 ())) hβ]
    calc Real.exp (-(4 * d * β)) * (f (p.1 x) * poids β U (Function.update p.1 x (p.2 ())))
        = f (p.1 x) * (Real.exp (-(4 * d * β)) * poids β U (Function.update p.1 x (p.2 ()))) := by ring
      _ ≤ f (p.1 x) * poids β U p.1 := mul_le_mul_of_nonneg_left h1 (hf0 _)
  have hZ : 0 < Z N β := g8b_Z_pos β
  have h1 := Fidelite.loi_integrale (N := N) β hFc MeasurableSet.univ
  rw [Set.preimage_univ, Measure.restrict_univ, Measure.restrict_univ, integral_const_mul] at h1
  rw [h1, ← div_eq_inv_mul, le_div_iff₀ hZ]
  unfold Z
  rw [← integral_const_mul]
  exact integral_mono ((lec_integrable (g0_partielle_continue (g0_poids_continue β))).const_mul _)
    (lec_integrable (g0_partielle_continue (F := fun p : ChampU N × ChampV N => f (p.2 x) * poids β p.1 p.2) (hFc.mul (g0_poids_continue β)))) key

end Temoin

/-- **Témoin.** Dans toute limite périodique, la première coordonnée vectorielle d'un lien de temps a une norme strictement positive. -/
theorem temoin_limite {β : ℝ} (hβ : 0 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (x : SiteZ d) : 0 < ∫ ω, coord (ω.2 x : HH) 1 ^ 2 ∂μ := by
  have := g0_haar_ouvert
  have hc : Continuous fun u : SU2 => coord (u : HH) 1 ^ 2 := (g0_coord_continue 1).pow 2
  have h0 : 0 < ∫ u : SU2, coord (u : HH) 1 ^ 2 ∂haar := by
    refine g0_integrale_pos haar hc (fun u => sq_nonneg _) g0_qI ?_
    change (1 : ℝ) ^ 2 ≠ 0
    norm_num
  refine lt_of_lt_of_le (mul_pos (Real.exp_pos (-(4 * d * β))) h0) ?_
  have hF : Continuous fun ω : ChampZ d => coord (ω.2 x : HH) 1 ^ 2 := hc.comp ((continuous_apply x).comp continuous_snd)
  refine hμ.ge hF 0 fun N _ _ => ?_
  rw [loiZ_integrale β hF]
  exact ep_spin_minore hβ (reduire N x) hc fun u => sq_nonneg _

/-- Une coordonnée vectorielle d'un site de la région `P` remplit les hypothèses de `theoreme_1_1` : carré intégrable, portée par `P`, impaire. -/
theorem coordonnee_admissible {μ : Measure (ChampZ d)} [IsProbabilityMeasure μ] {P : Set (SiteZ d)} {x : SiteZ d} (hx : x ∈ P) :
    MemLp (fun ω : ChampZ d => ((coord (ω.2 x : HH) 1 : ℝ) : ℂ)) 2 μ ∧ AEStronglyMeasurable[tribu P] (fun ω : ChampZ d => ((coord (ω.2 x : HH) 1 : ℝ) : ℂ)) μ ∧
      ∀ ω : ChampZ d, ((coord ((JZ ω).2 x : HH) 1 : ℝ) : ℂ) = -((coord (ω.2 x : HH) 1 : ℝ) : ℂ) := by
  have h1 : Measurable[tribu P] fun ω : ChampZ d => coord (ω.2 x : HH) 1 := polyZ_mesurable (ep_gen_site hx 1)
  have h2 : Measurable[tribu P] fun ω : ChampZ d => ((coord (ω.2 x : HH) 1 : ℝ) : ℂ) := Complex.measurable_ofReal.comp h1
  refine ⟨?_, h2.stronglyMeasurable.aestronglyMeasurable, fun ω => ?_⟩
  · refine MemLp.of_bound (h2.mono (tribu_le P) le_rfl).aestronglyMeasurable 1 (ae_of_all _ fun ω => ?_)
    rw [Complex.norm_real, Real.norm_eq_abs]
    exact g8b_coord_borne (ω.2 x) 1
  · have h3 : coord ((JZ ω).2 x : HH) 1 = -coord (ω.2 x : HH) 1 := by
      have h := ti_coord_inv (ω.2 x) 1
      rw [ite_eq_right (by decide), neg_one_mul] at h
      exact h
    rw [h3, Complex.ofReal_neg]

/-- **À `t = 0`, pour `F = G = v₁(x)` avec `x_j = 0`, l'inégalité est une égalité entre nombres strictement positifs.** Cette fonction remplit toutes les hypothèses des
deux côtés. Donc le membre de gauche n'est pas identiquement nul, et la constante 1 devant l'exponentielle ne peut pas être remplacée par une constante plus petite. -/
theorem egalite_zero {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) {x : SiteZ d} (hx : x j = 0) :
    let F : ChampZ d → ℂ := fun ω => ((coord (ω.2 x : HH) 1 : ℝ) : ℂ)
    MemLp F 2 μ ∧ AEStronglyMeasurable[tribu {x | x j ≤ 0}] F μ ∧ AEStronglyMeasurable[tribu {x | ((0 : ℕ) : ℤ) ≤ x j}] F μ ∧ (∀ ω, F (JZ ω) = -F ω) ∧
      ‖∫ ω, conj (F ω) * F ω ∂μ - conj (∫ ω, F ω ∂μ) * ∫ ω, F ω ∂μ‖ = Real.exp (-(cPublie d * (0 : ℕ) / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) ∧
      0 < ∫ ω, ‖F ω‖ ^ 2 ∂μ := by
  intro F
  have := hμ.proba
  have hβ0 : 0 ≤ β := zero_le_one.trans hβ
  have hx1 : x ∈ {x : SiteZ d | x j ≤ 0} := le_of_eq hx
  have hx2 : x ∈ {x : SiteZ d | ((0 : ℕ) : ℤ) ≤ x j} := by
    change ((0 : ℕ) : ℤ) ≤ x j
    rw [hx, Nat.cast_zero]
  obtain ⟨h1, h2, h3⟩ := coordonnee_admissible (μ := μ) hx1
  have h0 : ∫ ω, F ω ∂μ = 0 := ep_moyenne_nulle hμ.mp_JZ h1.aestronglyMeasurable (ae_of_all _ h3)
  have hn : ∀ ω, ‖F ω‖ ^ 2 = coord (ω.2 x : HH) 1 ^ 2 := fun ω => by
    simp only [F]
    rw [Complex.norm_real, Real.norm_eq_abs, sq_abs]
  have hpos : 0 < ∫ ω, ‖F ω‖ ^ 2 ∂μ := by
    simp_rw [hn]
    exact temoin_limite hβ0 hμ x
  refine ⟨h1, h2, (coordonnee_admissible hx2).2.1, h3, ?_, hpos⟩
  have e : ∫ ω, conj (F ω) * F ω ∂μ = ((∫ ω, ‖F ω‖ ^ 2 ∂μ : ℝ) : ℂ) := by
    rw [← integral_complex_ofReal]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  rw [h0, mul_zero, sub_zero, e, Complex.norm_real, Real.norm_of_nonneg hpos.le, Nat.cast_zero, mul_zero, zero_div, neg_zero, Real.exp_zero, one_mul,
    Real.mul_self_sqrt hpos.le]

/-! ## 5. L'exemple du texte : `v_x · Im U_p` -/

/-- Une plaquette de `ℤ^d`, de site de base `x`. -/
def plaquetteZ (U : LienZ d → SU2) (x : SiteZ d) (μ ν : Fin d) : SU2 :=
  U (x, μ) * U (x + uniteZ μ, ν) * (U (x + uniteZ ν, μ))⁻¹ * (U (x, ν))⁻¹

/-- « A local gauge-invariant example is `v_x · Im U_p` for a spatial plaquette based at `x`. » -/
def exempleJauge (x : SiteZ d) (μ ν : Fin d) (ω : ChampZ d) : ℝ := ∑ i : Fin 3, coord (ω.2 x : HH) i.succ * coord (plaquetteZ ω.1 x μ ν : HH) i.succ

/-- Transformation de jauge d'un champ de `ℤ^d`. -/
def jaugeZ (g : SiteZ d → SU2) (ω : ChampZ d) : ChampZ d := (fun l => g l.1 * ω.1 l * (g (l.1 + uniteZ l.2))⁻¹, fun x => g x * ω.2 x * (g x)⁻¹)

/-- Le produit scalaire des parties vectorielles ne change pas par conjugaison simultanée. -/
theorem ep_conjuguer (g a b : SU2) : ∑ i : Fin 3, coord ((g * a * g⁻¹ : SU2) : HH) i.succ * coord ((g * b * g⁻¹ : SU2) : HH) i.succ
    = ∑ i : Fin 3, coord (a : HH) i.succ * coord (b : HH) i.succ := by
  have h : ∀ a b : SU2, ∑ i : Fin 3, coord (a : HH) i.succ * coord (b : HH) i.succ = ((a * b⁻¹ : SU2) : HH).re - (a : HH).re * (b : HH).re := by
    intro a b
    rw [ep_re_produit, Fin.sum_univ_succ (n := 3)]
    change _ = (a : HH).re * (b : HH).re + _ - _
    ring
  have h1 : g * a * g⁻¹ * (g * b * g⁻¹)⁻¹ = g * (a * b⁻¹) * g⁻¹ := by group
  rw [h, h, h1, Fidelite.re_conjugue, Fidelite.re_conjugue, Fidelite.re_conjugue]

/-- **L'exemple du texte remplit les hypothèses** : invariant de jauge, impair, continu, et ne lit que les quatre coins et les quatre côtés de la plaquette. -/
theorem exempleJauge_admissible (x : SiteZ d) (μ ν : Fin d) :
    (∀ g ω, exempleJauge x μ ν (jaugeZ g ω) = exempleJauge x μ ν ω) ∧ (∀ ω, exempleJauge x μ ν (JZ ω) = -exempleJauge x μ ν ω) ∧
      Continuous (exempleJauge x μ ν) ∧ ∀ P : Set (SiteZ d), x ∈ P → x + uniteZ μ ∈ P → x + uniteZ ν ∈ P → x + uniteZ μ + uniteZ ν ∈ P → Lit P (exempleJauge x μ ν) := by
  refine ⟨fun g ω => ?_, fun ω => ?_, ?_, fun P h1 h2 h3 h4 ω ω' hl hs => ?_⟩
  · have e : plaquetteZ (jaugeZ g ω).1 x μ ν = g x * plaquetteZ ω.1 x μ ν * (g x)⁻¹ := by
      simp only [plaquetteZ, jaugeZ, add_right_comm x (uniteZ ν) (uniteZ μ)]
      group
    unfold exempleJauge
    rw [e]
    exact ep_conjuguer (g x) (ω.2 x) _
  · unfold exempleJauge
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    have h : coord ((JZ ω).2 x : HH) i.succ = -coord (ω.2 x : HH) i.succ := by
      have h := ti_coord_inv (ω.2 x) i.succ
      rw [ite_eq_right (Fin.succ_ne_zero i), neg_one_mul] at h
      exact h
    rw [h, neg_mul]
    rfl
  · unfold exempleJauge plaquetteZ
    refine continuous_finsetSum _ fun i _ => ((coord_continue _).comp (continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd))).mul ?_
    exact (coord_continue _).comp (continuous_subtype_val.comp (by fun_prop))
  · have h5 : x + uniteZ ν + uniteZ μ ∈ P := by rwa [add_right_comm]
    unfold exempleJauge plaquetteZ
    rw [hs x h1, hl (x, μ) ⟨h1, h2⟩, hl (x + uniteZ μ, ν) ⟨h2, h4⟩, hl (x + uniteZ ν, μ) ⟨h3, h5⟩, hl (x, ν) ⟨h1, h3⟩]

theorem exempleJauge_borne (x : SiteZ d) (μ ν : Fin d) (ω : ChampZ d) : |exempleJauge x μ ν ω| ≤ 1 := by
  have h : ∀ u : SU2, ∑ i : Fin 3, coord (u : HH) i.succ ^ 2 ≤ 1 := fun u => by
    have h1 := (Fidelite.mem_SU2 (u : HH)).1 u.2
    rw [Fin.sum_univ_three]
    change (u : HH).imI ^ 2 + (u : HH).imJ ^ 2 + (u : HH).imK ^ 2 ≤ 1
    nlinarith [sq_nonneg (u : HH).re]
  refine abs_le_of_sq_le_sq ?_ zero_le_one
  rw [one_pow]
  refine (Finset.sum_mul_sq_le_sq_mul_sq _ _ _).trans ?_
  exact (mul_le_mul (h _) (h _) (Finset.sum_nonneg fun i _ => sq_nonneg _) zero_le_one).trans_eq (one_mul 1)

/-- **Ce que le théorème dit de l'exemple** : deux observables `v · Im U_p`, l'une dont la plaquette est aux hauteurs `x_j ≤ 0`, l'autre aux hauteurs `x_j ≥ t`, ont une
corrélation au plus `e^{-c_d t/β}` dans toute limite périodique. « Theorem 1.1 gives an upper bound `β/c₃` on such lengths. » -/
theorem exemple_ecrante (hd : 2 ≤ d) {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {x y : SiteZ d} {a b a' b' : Fin d}
    (hx : ∀ z ∈ ({x, x + uniteZ a, x + uniteZ b, x + uniteZ a + uniteZ b} : Set (SiteZ d)), z j ≤ 0)
    (hy : ∀ z ∈ ({y, y + uniteZ a', y + uniteZ b', y + uniteZ a' + uniteZ b'} : Set (SiteZ d)), (t : ℤ) ≤ z j) :
    |∫ ω, exempleJauge x a b ω * exempleJauge y a' b' ω ∂μ| ≤ Real.exp (-(cPublie d * t / β)) := by
  have := hμ.proba
  obtain ⟨-, ho, hc, hl⟩ := exempleJauge_admissible x a b
  obtain ⟨-, -, hc', hl'⟩ := exempleJauge_admissible y a' b'
  have hl := hl {x | x j ≤ 0} (hx _ (by simp)) (hx _ (by simp)) (hx _ (by simp)) (hx _ (by simp))
  have hl' := hl' {x | (t : ℤ) ≤ x j} (hy _ (by simp)) (hy _ (by simp)) (hy _ (by simp)) (hy _ (by simp))
  have m1 : MemLp (exempleJauge x a b) 2 μ := MemLp.of_bound hc.aestronglyMeasurable 1 (ae_of_all _ (exempleJauge_borne x a b))
  have m2 : MemLp (exempleJauge y a' b') 2 μ := MemLp.of_bound hc'.aestronglyMeasurable 1 (ae_of_all _ (exempleJauge_borne y a' b'))
  have h := ecrantage_reel_strict hd hβ hμ j t m1 m2 ((mesurable_tribu_iff _ _).2 ⟨hc.measurable, hl⟩) ((mesurable_tribu_iff _ _).2 ⟨hc'.measurable, hl'⟩)
    (Or.inl (ae_of_all _ ho))
  have hn : ∀ {f : ChampZ d → ℝ}, Continuous f → (∀ ω, |f ω| ≤ 1) → √(∫ ω, f ω ^ 2 ∂μ) ≤ 1 := by
    intro f hf hb
    refine Real.sqrt_le_one.2 ?_
    calc ∫ ω, f ω ^ 2 ∂μ ≤ ∫ _, (1 : ℝ) ∂μ := integral_mono (lec_integrable (hf.pow 2)) (integrable_const _) fun ω => by
          beta_reduce
          rw [← sq_abs]
          exact pow_le_one₀ (abs_nonneg _) (hb ω)
      _ = 1 := by rw [integral_const, probReal_univ, one_smul]
  refine h.trans ((ep_constante hd hβ t (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)).trans ?_)
  have h1 := hn hc (exempleJauge_borne x a b)
  have h2 := hn hc' (exempleJauge_borne y a' b')
  have h3 := (Real.exp_pos (-(cPublie d * t / β))).le
  calc _ ≤ Real.exp (-(cPublie d * t / β)) * 1 * 1 := mul_le_mul (mul_le_mul_of_nonneg_left h1 h3) h2 (Real.sqrt_nonneg _) (by linarith)
    _ = _ := by ring

end Ecran
