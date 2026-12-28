/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Reflection positivity on each torus, by folding the pile; it passes to the periodic limits.
Part 21 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesReflection
/-! # États périodiques : positivité par réflexion sur chaque tore

Suite du module `StatesReflection`, dont l'en-tête donne le plan : noyaux exponentiels (2), pliage d'une pile (3), positivité (4). -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 2. Les noyaux `exp (β ∑ b_i(x) b_i(y))` sont de type positif -/

/-- Développer l'exponentielle : le terme d'ordre `n` est `β^n/n!` fois une somme de carrés `(∫ φ b_{s 1} ⋯ b_{s n})²`. -/
theorem ep_noyau_exp {B ι : Type*} [TopologicalSpace B] [CompactSpace B] [SecondCountableTopology B] [MeasurableSpace B] [BorelSpace B] (ν : Measure B)
    [IsFiniteMeasure ν] [Fintype ι] {φ : B → ℝ} (hφ : Continuous φ) {b : ι → B → ℝ} (hb : ∀ i, Continuous (b i)) {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ ∫ p : B × B, φ p.2 * φ p.1 * Real.exp (β * ∑ i, b i p.1 * b i p.2) ∂ν.prod ν := by
  let K : B × B → ℝ := fun p => β * ∑ i, b i p.1 * b i p.2
  have hK : Continuous K := continuous_const.mul (continuous_finsetSum _ fun i _ => ((hb i).comp continuous_fst).mul ((hb i).comp continuous_snd))
  have hφ2 : Continuous fun p : B × B => φ p.2 * φ p.1 := (hφ.comp continuous_snd).mul (hφ.comp continuous_fst)
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hφ2.continuousOn
  obtain ⟨D, hD⟩ := isCompact_univ.exists_bound_of_continuousOn hK.continuousOn
  have hs : HasSum (fun n : ℕ => ∫ p : B × B, φ p.2 * φ p.1 * (K p ^ n / (n.factorial : ℝ)) ∂ν.prod ν) (∫ p : B × B, φ p.2 * φ p.1 * Real.exp (K p) ∂ν.prod ν) := by
    refine hasSum_integral_of_dominated_convergence (fun n _ => |C| * (|D| ^ n / (n.factorial : ℝ))) (fun n => ?_) (fun n => ae_of_all _ fun p => ?_)
      (ae_of_all _ fun _ => (Real.summable_pow_div_factorial |D|).mul_left |C|) (integrable_const _) (ae_of_all _ fun p => ?_)
    · exact (hφ2.mul ((hK.pow n).div_const _)).aestronglyMeasurable
    · rw [norm_mul, norm_div, norm_pow, Real.norm_natCast]
      exact mul_le_mul ((hC p (Set.mem_univ _)).trans (le_abs_self _))
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) ((hD p (Set.mem_univ _)).trans (le_abs_self _)) n) (Nat.cast_nonneg _))
        (by positivity) (abs_nonneg _)
    · refine HasSum.mul_left _ ?_
      rw [Real.exp_eq_exp_ℝ]
      exact NormedSpace.expSeries_div_hasSum_exp _
  change 0 ≤ ∫ p : B × B, φ p.2 * φ p.1 * Real.exp (K p) ∂ν.prod ν
  rw [← hs.tsum_eq]
  refine tsum_nonneg fun n => ?_
  have e : ∀ p : B × B, φ p.2 * φ p.1 * (K p ^ n / (n.factorial : ℝ))
      = β ^ n / (n.factorial : ℝ) * ∑ s : Fin n → ι, (φ p.1 * ∏ k, b (s k) p.1) * (φ p.2 * ∏ k, b (s k) p.2) := by
    intro p
    simp only [K]
    rw [mul_pow, Fintype.sum_pow]
    simp_rw [Finset.prod_mul_distrib]
    rw [Finset.mul_sum, Finset.sum_div, Finset.mul_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun s _ => by ring
  have hc : ∀ s : Fin n → ι, Continuous fun x => φ x * ∏ k, b (s k) x := fun s => hφ.mul (continuous_finsetProd _ fun k _ => hb (s k))
  have hi : ∀ s : Fin n → ι, Integrable (fun p : B × B => (φ p.1 * ∏ k, b (s k) p.1) * (φ p.2 * ∏ k, b (s k) p.2)) (ν.prod ν) := fun s =>
    lec_integrable (((hc s).comp continuous_fst).mul ((hc s).comp continuous_snd))
  simp_rw [e]
  rw [integral_const_mul, integral_finsetSum _ fun s _ => hi s]
  refine mul_nonneg (by positivity) (Finset.sum_nonneg fun s _ => ?_)
  rw [integral_prod_mul (fun x => φ x * ∏ k, b (s k) x) fun x => φ x * ∏ k, b (s k) x]
  exact mul_self_nonneg _

/-! ## 3. Pliage d'une pile -/

/-- Quatre facteurs d'une mesure produit, rangés autrement. -/
theorem ep_echange {A B C D : Type*} [MeasurableSpace A] [MeasurableSpace B] [MeasurableSpace C] [MeasurableSpace D] (μa : Measure A) (μb : Measure B)
    (μc : Measure C) (μd : Measure D) [SFinite μa] [SFinite μb] [SFinite μc] [SFinite μd] :
    MeasurePreserving (fun p : (A × B) × (C × D) => ((p.1.1, p.2.1), (p.1.2, p.2.2))) ((μa.prod μb).prod (μc.prod μd)) ((μa.prod μc).prod (μb.prod μd)) := by
  have h1 := measurePreserving_prodAssoc μa μb (μc.prod μd)
  have h2 := (measurePreserving_prodAssoc μb μc μd).symm
  have h3 := (Measure.measurePreserving_swap (μ := μb) (ν := μc)).prod (MeasurePreserving.id μd)
  have h4 := measurePreserving_prodAssoc μc μb μd
  have h5 := (measurePreserving_prodAssoc μa μc (μb.prod μd)).symm
  exact h5.comp (((MeasurePreserving.id μa).prod (h4.comp (h3.comp h2))).comp h1)

section Hauteurs
variable {n : ℕ} [NeZero n]

theorem ep_val_oppose (t : ZMod n) : (-t).val = if t.val = 0 then 0 else n - t.val := by
  rw [ZMod.neg_val]
  simp only [ZMod.val_eq_zero]

theorem ep_val_retour (t : ZMod n) : (-t - 1).val = n - 1 - t.val := by
  have h := ZMod.val_lt t
  have e : (-t - 1 : ZMod n) = ((n - 1 - t.val : ℕ) : ZMod n) := by
    have h1 : ((n - 1 - t.val : ℕ) : ZMod n) + (t.val : ZMod n) + 1 = ((n : ℕ) : ZMod n) := by
      rw [← Nat.cast_add, ← Nat.cast_add_one]
      congr 1
      omega
    rw [ZMod.natCast_zmod_val, ZMod.natCast_self] at h1
    linear_combination -h1
  rw [e, ZMod.val_cast_of_lt (by omega)]

theorem ep_val_suivant (t : ZMod n) (h : t.val + 1 < n) : (t + 1).val = t.val + 1 := by
  have e : t + 1 = ((t.val + 1 : ℕ) : ZMod n) := by rw [Nat.cast_add_one, ZMod.natCast_zmod_val]
  rw [e, ZMod.val_cast_of_lt h]

variable {Y H : Type*} [Group H]

omit [NeZero n] in
/-- **Pliage.** De `q = (a, c, c')` on tire une pile : les tranches fixes par la réflexion viennent de `a`, la moitié haute de `c`, la moitié basse est la réfléchie de
`c'` ; les liens d'une hauteur médiane (`n` impair) sont le produit d'un lien de `c` et de l'inverse d'un lien de `c'`. -/
def plier (q : (ZMod n → Y) × ((ZMod n → Y) × (ZMod n → H)) × ((ZMod n → Y) × (ZMod n → H))) : (ZMod n → Y) × (ZMod n → H) :=
  (fun t => if 2 * t.val = 0 ∨ 2 * t.val = n then q.1 t else if 2 * t.val < n then q.2.1.1 t else q.2.2.1 (-t),
    fun t => if 2 * t.val + 1 < n then q.2.1.2 t else if 2 * t.val + 1 = n then q.2.1.2 t * (q.2.2.2 (-t - 1))⁻¹ else (q.2.2.2 (-t - 1))⁻¹)

/-- Réfléchir une pile pliée, c'est échanger les deux moitiés. -/
theorem ep_plier_retour (a : ZMod n → Y) (c c' : (ZMod n → Y) × (ZMod n → H)) :
    ((fun t => (plier (a, c, c')).1 (-t), fun t => ((plier (a, c, c')).2 (-t - 1))⁻¹) : (ZMod n → Y) × (ZMod n → H)) = plier (a, c', c) := by
  refine Prod.ext (funext fun t => ?_) (funext fun t => ?_)
  · have h := ZMod.val_lt t
    have hv := ep_val_oppose t
    simp only [plier]
    by_cases h0 : 2 * t.val = 0 ∨ 2 * t.val = n
    · have ht : -t = t := by
        refine ZMod.val_injective n ?_
        rw [hv]
        split_ifs <;> omega
      rw [ht, ite_eq_left h0, ite_eq_left h0]
    · have h1 : t.val ≠ 0 := fun h => h0 (Or.inl (by omega))
      rw [ite_eq_right h1] at hv
      rw [ite_eq_right h0, ite_eq_right (by omega : ¬(2 * (-t).val = 0 ∨ 2 * (-t).val = n)), neg_neg]
      by_cases h2 : 2 * t.val < n
      · rw [ite_eq_left h2, ite_eq_right (by omega)]
      · rw [ite_eq_right h2, ite_eq_left (by omega)]
  · have h := ZMod.val_lt t
    have hv := ep_val_retour t
    simp only [plier]
    rw [show -(-t - 1) - 1 = t by ring]
    rcases lt_trichotomy (2 * t.val + 1) n with h1 | h1 | h1
    · rw [ite_eq_left h1, ite_eq_right (by omega), ite_eq_right (by omega), inv_inv]
    · have ht : -t - 1 = t := by
        refine ZMod.val_injective n ?_
        rw [hv]
        omega
      rw [ht, ite_eq_right (by omega), ite_eq_left h1, ite_eq_right (by omega), ite_eq_left h1, mul_inv_rev, inv_inv]
    · rw [ite_eq_left (by omega : 2 * (-t - 1).val + 1 < n), ite_eq_right (by omega), ite_eq_right (by omega)]

omit [NeZero n] in
/-- La moitié haute d'une pile pliée ne dépend pas de `c'`. -/
theorem ep_plier_haut (a : ZMod n → Y) (c c' c'' : (ZMod n → Y) × (ZMod n → H)) :
    (∀ t : ZMod n, 2 * t.val ≤ n → (plier (a, c, c')).1 t = (plier (a, c, c'')).1 t) ∧
      ∀ t : ZMod n, 2 * t.val + 1 < n → (plier (a, c, c')).2 t = (plier (a, c, c'')).2 t := by
  constructor
  · intro t ht
    simp only [plier]
    split_ifs with h1 h2
    · rfl
    · rfl
    · omega
  · intro t ht
    simp only [plier]
    rw [ite_eq_left ht, ite_eq_left ht]

omit [NeZero n] in
theorem ep_plier_continue [TopologicalSpace Y] [TopologicalSpace H] [IsTopologicalGroup H] :
    Continuous (plier : (ZMod n → Y) × ((ZMod n → Y) × (ZMod n → H)) × ((ZMod n → Y) × (ZMod n → H)) → (ZMod n → Y) × (ZMod n → H)) := by
  unfold plier
  refine Continuous.prodMk (continuous_pi fun t => ?_) (continuous_pi fun t => ?_)
  · split_ifs
    · exact (continuous_apply t).comp continuous_fst
    · exact (continuous_apply t).comp (continuous_fst.comp (continuous_fst.comp continuous_snd))
    · exact (continuous_apply (-t)).comp (continuous_fst.comp (continuous_snd.comp continuous_snd))
  · have h1 : Continuous fun q : (ZMod n → Y) × ((ZMod n → Y) × (ZMod n → H)) × ((ZMod n → Y) × (ZMod n → H)) => q.2.1.2 t :=
      (continuous_apply t).comp (continuous_snd.comp (continuous_fst.comp continuous_snd))
    have h2 : Continuous fun q : (ZMod n → Y) × ((ZMod n → Y) × (ZMod n → H)) × ((ZMod n → Y) × (ZMod n → H)) => (q.2.2.2 (-t - 1))⁻¹ :=
      ((continuous_apply (-t - 1)).comp (continuous_snd.comp (continuous_snd.comp continuous_snd))).inv
    split_ifs
    · exact h1
    · exact h1.mul h2
    · exact h2

/-- **Le pliage conserve la mesure** : `a`, `c` et `c'` indépendants donnent une pile de loi produit. -/
theorem ep_plier_mes [MeasurableSpace Y] [MeasurableSpace H] [MeasurableMul₂ H] [MeasurableInv H] (μ : Measure Y) [IsProbabilityMeasure μ] (ν : Measure H)
    [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant] [ν.IsInvInvariant] :
    MeasurePreserving (plier : (ZMod n → Y) × ((ZMod n → Y) × (ZMod n → H)) × ((ZMod n → Y) × (ZMod n → H)) → (ZMod n → Y) × (ZMod n → H))
      ((Measure.pi fun _ => μ).prod (((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν)).prod ((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν))))
      ((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν)) := by
  -- les tranches
  have hφ : ∀ t : ZMod n, MeasurePreserving (fun p : Y × (Y × Y) => if 2 * t.val = 0 ∨ 2 * t.val = n then p.1 else if 2 * t.val < n then p.2.1 else p.2.2)
      (μ.prod (μ.prod μ)) μ := by
    intro t
    split_ifs
    · exact measurePreserving_fst
    · exact measurePreserving_fst.comp measurePreserving_snd
    · exact measurePreserving_snd.comp measurePreserving_snd
  have hX := (measurePreserving_pi _ _ hφ).comp ((measurePreserving_arrowProdEquivProdArrow Y (Y × Y) (ZMod n) (fun _ => μ) (fun _ => μ.prod μ)).symm.comp
    ((MeasurePreserving.id (Measure.pi fun _ : ZMod n => μ)).prod ((measurePreserving_arrowProdEquivProdArrow Y Y (ZMod n) (fun _ => μ) (fun _ => μ)).symm.comp
      ((MeasurePreserving.id (Measure.pi fun _ : ZMod n => μ)).prod (ep_reindexe μ (Equiv.neg (ZMod n)))))))
  -- les liens montants
  have hψ : ∀ t : ZMod n, MeasurePreserving (fun p : H × H => if 2 * t.val + 1 < n then p.1 else if 2 * t.val + 1 = n then p.1 * p.2 else p.2) (ν.prod ν) ν := by
    intro t
    split_ifs
    · exact measurePreserving_fst
    · exact measurePreserving_snd.comp (measurePreserving_prod_mul ν ν)
    · exact measurePreserving_snd
  have hi : MeasurePreserving (fun (h : ZMod n → H) t => (h t)⁻¹) (Measure.pi fun _ => ν) (Measure.pi fun _ => ν) :=
    measurePreserving_pi _ _ fun _ => Measure.measurePreserving_inv ν
  have hH := (measurePreserving_pi _ _ hψ).comp ((measurePreserving_arrowProdEquivProdArrow H H (ZMod n) (fun _ => ν) (fun _ => ν)).symm.comp
    ((MeasurePreserving.id (Measure.pi fun _ : ZMod n => ν)).prod (hi.comp (ep_reindexe ν ((Equiv.neg (ZMod n)).trans (Equiv.subRight 1))))))
  -- assemblage
  have h1 := (MeasurePreserving.id (Measure.pi fun _ : ZMod n => μ)).prod
    (ep_echange (Measure.pi fun _ : ZMod n => μ) (Measure.pi fun _ : ZMod n => ν) (Measure.pi fun _ : ZMod n => μ) (Measure.pi fun _ : ZMod n => ν))
  have h2 := (measurePreserving_prodAssoc (Measure.pi fun _ : ZMod n => μ) ((Measure.pi fun _ : ZMod n => μ).prod (Measure.pi fun _ : ZMod n => μ))
    ((Measure.pi fun _ : ZMod n => ν).prod (Measure.pi fun _ : ZMod n => ν))).symm
  exact (hX.prod hH).comp (h2.comp h1)

/-- Le cœur du pliage, sans modèle : si, sur la pile pliée, `g` est un produit d'un facteur lu dans chaque moitié et d'un noyau exponentiel, son intégrale est `≥ 0`. -/
theorem ep_pliage_abstrait [TopologicalSpace Y] [CompactSpace Y] [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y] [TopologicalSpace H]
    [CompactSpace H] [SecondCountableTopology H] [MeasurableSpace H] [BorelSpace H] [IsTopologicalGroup H] (μ : Measure Y) [IsProbabilityMeasure μ] (ν : Measure H)
    [IsProbabilityMeasure ν] [ν.IsMulLeftInvariant] [ν.IsInvInvariant] {g Φ : (ZMod n → Y) × (ZMod n → H) → ℝ} (hg : Continuous g) (hΦ : Continuous Φ)
    {κ : Type*} [Fintype κ] {b : κ → (ZMod n → Y) × (ZMod n → H) → ℝ} (hb : ∀ k, Continuous (b k)) {β : ℝ} (hβ : 0 ≤ β)
    (key : ∀ (a : ZMod n → Y) (c c' : (ZMod n → Y) × (ZMod n → H)),
      g (plier (a, c, c')) = Φ (plier (a, c', c')) * Φ (plier (a, c, c)) * Real.exp (β * ∑ k, b k c * b k c')) :
    0 ≤ ∫ c, g c ∂(Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν) := by
  have hp := ep_plier_mes (n := n) μ ν
  rw [← hp.map_eq, integral_map hp.measurable.aemeasurable hg.aestronglyMeasurable]
  have hi : Integrable (fun q => g (plier q)) ((Measure.pi fun _ : ZMod n => μ).prod
      (((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν)).prod ((Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν)))) :=
    hp.integrable_comp_of_integrable (lec_integrable hg)
  rw [integral_prod _ hi]
  refine integral_nonneg fun a => ?_
  have hd : Continuous fun c : (ZMod n → Y) × (ZMod n → H) => plier (a, c, c) :=
    ep_plier_continue.comp (continuous_const.prodMk (continuous_id.prodMk continuous_id))
  have h := ep_noyau_exp ((Measure.pi fun _ : ZMod n => μ).prod (Measure.pi fun _ : ZMod n => ν)) (φ := fun c => Φ (plier (a, c, c))) (hΦ.comp hd) hb hβ
  exact h.trans_eq (integral_congr_ae (ae_of_all _ fun r => (key a r.1 r.2).symm))

end Hauteurs

/-! ### Le poids d'une pile pliée -/

section Poids
variable {M : Fin d → ℕ} [∀ i, NeZero (M i)]

/-- Une tranche, transformée de jauge par `g`. -/
def jauge (X : Tranche M) (g : ChampV M) : Tranche M := (fun l => (g l.1)⁻¹ * X.1 l * g (l.1 + unite M l.2), fun y => (g y)⁻¹ * X.2 y * g y)

/-- Les coordonnées d'une tranche, liens et sites. -/
def coordTranche (X : Tranche M) : (Lien M ⊕ Site M) × Fin 4 → ℝ
  | (.inl l, i) => coord (X.1 l : HH) i
  | (.inr y, i) => coord (X.2 y : HH) i

omit [∀ i, NeZero (M i)] in
theorem ep_coordTranche_continue (κ : (Lien M ⊕ Site M) × Fin 4) :
    Continuous fun p : Tranche M × ChampV M => coordTranche (jauge p.1 p.2) κ := by
  rcases κ with ⟨l | y, i⟩
  · change Continuous fun p : Tranche M × ChampV M => coord (((p.2 l.1)⁻¹ * p.1.1 l * p.2 (l.1 + unite M l.2) : SU2) : HH) i
    exact (coord_continue i).comp (continuous_subtype_val.comp (by fun_prop))
  · change Continuous fun p : Tranche M × ChampV M => coord (((p.2 y)⁻¹ * p.1.2 y * p.2 y : SU2) : HH) i
    exact (coord_continue i).comp (continuous_subtype_val.comp (by fun_prop))

/-- `Re (a b⁻¹) = ∑ a_i b_i`. -/
theorem ep_re_produit (a b : SU2) : ((a * b⁻¹ : SU2) : HH).re = ∑ i, coord (a : HH) i * coord (b : HH) i := by
  have h : ((a * b⁻¹ : SU2) : HH) = (a : HH) * star (b : HH) := rfl
  rw [h, Quaternion.re_mul, Fin.sum_univ_four]
  simp [coord]

theorem ep_re_partage (X X' g g' h h' : SU2) :
    ((X * (h * h'⁻¹) * X'⁻¹ * (g * g'⁻¹)⁻¹ : SU2) : HH).re = ∑ i, coord ((g⁻¹ * X * h : SU2) : HH) i * coord ((g'⁻¹ * X' * h' : SU2) : HH) i := by
  rw [← ep_re_produit]
  have e : X * (h * h'⁻¹) * X'⁻¹ * (g * g'⁻¹)⁻¹ = (X * h * h'⁻¹ * X'⁻¹ * g') * g⁻¹ := by
    simp only [mul_inv_rev, inv_inv, mul_assoc]
  rw [e, ti_re_cyclique]
  simp only [mul_inv_rev, inv_inv, mul_assoc]

/-- Le terme entre deux tranches, quand les liens montants s'écrivent `g g'⁻¹` : produit scalaire de deux tranches transformées de jauge. -/
theorem ep_entre_partage (X X' : Tranche M) (g g' : ChampV M) :
    lec_entre X (g * g'⁻¹) X' = ∑ κ, coordTranche (jauge X g) κ * coordTranche (jauge X' g') κ := by
  rw [Fintype.sum_prod_type, Fintype.sum_sum_type]
  unfold lec_entre
  congr 1
  · refine Finset.sum_congr rfl fun l _ => ?_
    exact ep_re_partage (X.1 l) (X'.1 l) (g l.1) (g' l.1) (g (l.1 + unite M l.2)) (g' (l.1 + unite M l.2))
  · refine Finset.sum_congr rfl fun y _ => ?_
    exact ep_re_partage (X.2 y) (X'.2 y) (g y) (g' y) (g y) (g' y)

end Poids

section Pliage
variable {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)]

/-- Part de la tranche `t` dans la moitié haute : la moitié si elle est fixe par la réflexion. -/
def partT {n : ℕ} (t : ZMod n) : ℝ := if 2 * t.val = 0 ∨ 2 * t.val = n then 1 / 2 else if 2 * t.val < n then 1 else 0
/-- Part des liens montants de hauteur `t` dans la moitié haute. -/
def partH {n : ℕ} (t : ZMod n) : ℝ := if 2 * t.val + 1 < n then 1 else 0
/-- Hauteur médiane des liens montants (`n` impair). -/
def mediane {n : ℕ} (t : ZMod n) : ℝ := if 2 * t.val + 1 = n then 1 else 0

theorem ep_partT {n : ℕ} [NeZero n] (t : ZMod n) : partT t + partT (-t) = 1 := by
  have h := ZMod.val_lt t
  have hv := ep_val_oppose t
  unfold partT
  by_cases h1 : t.val = 0
  · rw [ite_eq_left h1] at hv
    rw [ite_eq_left (by omega), ite_eq_left (by omega)]
    norm_num
  · rw [ite_eq_right h1] at hv
    rcases lt_trichotomy (2 * t.val) n with h2 | h2 | h2
    · rw [ite_eq_right (by omega), ite_eq_left h2, ite_eq_right (by omega), ite_eq_right (by omega)]
      norm_num
    · rw [ite_eq_left (by omega), ite_eq_left (by omega)]
      norm_num
    · rw [ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by omega)]
      norm_num

theorem ep_partH {n : ℕ} [NeZero n] (t : ZMod n) : partH t + partH (-t - 1) + mediane t = 1 := by
  have h := ZMod.val_lt t
  have hv := ep_val_retour t
  unfold partH mediane
  rcases lt_trichotomy (2 * t.val + 1) n with h2 | h2 | h2
  · rw [ite_eq_left h2, ite_eq_right (by omega), ite_eq_right (by omega)]
    norm_num
  · rw [ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left h2]
    norm_num
  · rw [ite_eq_right (by omega), ite_eq_left (by omega), ite_eq_right (by omega)]
    norm_num

/-- Énergie de la moitié haute. -/
def demiEnergie (j : Fin (d + 1)) (c : Pile N j) : ℝ :=
  ∑ t, partT t * actionT (c.1 t) + ∑ t, partH t * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1))

/-- L'énergie : celle de la moitié haute, celle de sa réfléchie, et celle des liens médians. -/
theorem ep_energie_demi (j : Fin (d + 1)) (c : Pile N j) :
    energiePile j c = demiEnergie j c + demiEnergie j (retourner j c) + ∑ t, mediane t * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) := by
  have h := ep_somme_retour j partT partH c
  unfold demiEnergie
  rw [h]
  have h1 : ∑ t, actionT (c.1 t) = ∑ t, partT t * actionT (c.1 t) + ∑ t, partT (-t) * actionT (c.1 t) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun t _ => by rw [← add_mul, ep_partT, one_mul]
  have h2 : ∑ t, lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) = ∑ t, partH t * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1))
      + ∑ t, partH (-t - 1) * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) + ∑ t, mediane t * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun t _ => by rw [← add_mul, ← add_mul, ep_partH, one_mul]
  unfold energiePile
  rw [h1, h2]
  ring

/-- La moitié haute ne lit que les hauteurs hautes. -/
theorem ep_demi_lit (j : Fin (d + 1)) (hn : 2 ≤ N j) {c c' : Pile N j} (h1 : ∀ t : ZMod (N j), 2 * t.val ≤ N j → c.1 t = c'.1 t)
    (h2 : ∀ t : ZMod (N j), 2 * t.val + 1 < N j → c.2 t = c'.2 t) : demiEnergie j c = demiEnergie j c' := by
  unfold demiEnergie
  congr 1
  · refine Finset.sum_congr rfl fun t _ => ?_
    by_cases ht : 2 * t.val ≤ N j
    · rw [h1 t ht]
    · unfold partT
      rw [ite_eq_right (by omega), ite_eq_right (by omega), zero_mul, zero_mul]
  · refine Finset.sum_congr rfl fun t _ => ?_
    by_cases ht : 2 * t.val + 1 < N j
    · have hs := ep_val_suivant t (by omega)
      rw [h1 t (by omega), h2 t ht, h1 (t + 1) (by omega)]
    · unfold partH
      rw [ite_eq_right ht, zero_mul, zero_mul]

/-- Les liens médians d'une pile pliée : une somme de produits, un facteur lu dans chaque moitié. -/
theorem ep_medians (j : Fin (d + 1)) (hn : 2 ≤ N j) (a : ZMod (N j) → Tranche fun i => N (j.succAbove i)) (c c' : Pile N j) :
    ∑ t, mediane t * lec_entre ((plier (a, c, c')).1 t) ((plier (a, c, c')).2 t) ((plier (a, c, c')).1 (t + 1))
      = ∑ κ : ZMod (N j) × ((Lien fun i => N (j.succAbove i)) ⊕ Site fun i => N (j.succAbove i)) × Fin 4,
        (mediane κ.1 * coordTranche (jauge (c.1 κ.1) (c.2 κ.1)) κ.2) * (mediane κ.1 * coordTranche (jauge (c'.1 κ.1) (c'.2 κ.1)) κ.2) := by
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun t _ => ?_
  by_cases ht : 2 * t.val + 1 = N j
  · have hv := ep_val_retour t
    have hs := ep_val_suivant t (by omega)
    have ht' : -t - 1 = t := by
      refine ZMod.val_injective (N j) ?_
      rw [hv]
      omega
    have ht'' : -(t + 1) = t := by linear_combination ht'
    have h1 : (plier (a, c, c')).1 t = c.1 t := by
      simp only [plier]
      rw [ite_eq_right (by omega), ite_eq_left (by omega)]
    have h2 : (plier (a, c, c')).1 (t + 1) = c'.1 t := by
      simp only [plier]
      rw [ite_eq_right (by omega), ite_eq_right (by omega), ht'']
    have h3 : (plier (a, c, c')).2 t = c.2 t * (c'.2 t)⁻¹ := by
      simp only [plier]
      rw [ite_eq_right (by omega), ite_eq_left ht, ht']
    have hm : mediane t = 1 := ite_eq_left ht
    rw [h1, h2, h3, ep_entre_partage]
    simp only [hm, one_mul]
  · have hm : mediane t = 0 := ite_eq_right ht
    simp only [hm, zero_mul, Finset.sum_const_zero]

theorem ep_gaucheV {M : Fin d → ℕ} [∀ i, NeZero (M i)] : (mesV M).IsMulLeftInvariant := by
  have := g1_haar_gauche
  unfold mesV
  exact Measure.pi.isMulLeftInvariant _

/-- Une énergie de voisins le long d'un cycle est continue. -/
theorem ep_voisins_continue {n : ℕ} [NeZero n] {Y H : Type*} [TopologicalSpace Y] [TopologicalSpace H] {A : Y → ℝ} {E : Y → H → Y → ℝ} (hA : Continuous A)
    (hE : Continuous fun q : (Y × Y) × H => E q.1.1 q.2 q.1.2) (p q : ZMod n → ℝ) :
    Continuous fun c : (ZMod n → Y) × (ZMod n → H) => ∑ t, p t * A (c.1 t) + ∑ t, q t * E (c.1 t) (c.2 t) (c.1 (t + 1)) := by
  have h1 : ∀ t : ZMod n, Continuous fun c : (ZMod n → Y) × (ZMod n → H) => c.1 t := fun t => (continuous_apply t).comp continuous_fst
  have h2 : ∀ t : ZMod n, Continuous fun c : (ZMod n → Y) × (ZMod n → H) => c.2 t := fun t => (continuous_apply t).comp continuous_snd
  exact (continuous_finsetSum _ fun t _ => continuous_const.mul (hA.comp (h1 t))).add
    (continuous_finsetSum _ fun t _ => continuous_const.mul (hE.comp (((h1 t).prodMk (h1 (t + 1))).prodMk (h2 t))))

theorem ep_lu_a_hauteur {n : ℕ} {Y H : Type*} [TopologicalSpace Y] [TopologicalSpace H] {A : Y × H → ℝ} (hA : Continuous A) (r : ℝ) (t : ZMod n) :
    Continuous fun c : (ZMod n → Y) × (ZMod n → H) => r * A (c.1 t, c.2 t) :=
  continuous_const.mul (hA.comp (((continuous_apply t).comp continuous_fst).prodMk ((continuous_apply t).comp continuous_snd)))

theorem ep_demi_continue (j : Fin (d + 1)) : Continuous (demiEnergie (N := N) j) :=
  ep_voisins_continue lec_actionT_continue lec_entre_continu partT partH

/-- **Positivité par réflexion, lue sur les piles.** `f` ne lit que les tranches de hauteur `t ≤ N j / 2` et les liens montants entre elles. -/
theorem ep_pliage (j : Fin (d + 1)) {β : ℝ} (hβ : 0 ≤ β) (hn : 2 ≤ N j) {f : Pile N j → ℝ} (hf : Continuous f)
    (hlu : ∀ c c' : Pile N j, (∀ t : ZMod (N j), 2 * t.val ≤ N j → c.1 t = c'.1 t) → (∀ t : ZMod (N j), 2 * t.val + 1 < N j → c.2 t = c'.2 t) → f c = f c') :
    0 ≤ ∫ c, f (retourner j c) * f c * poidsPile j β c ∂mesPile N j := by
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  have := ep_gaucheV (M := fun i => N (j.succAbove i))
  have : (mesV fun i => N (j.succAbove i)).IsInvInvariant := ⟨(ti_inverse_mesV (N := fun i => N (j.succAbove i))).map_eq⟩
  have hΦ : Continuous fun c : Pile N j => f c * Real.exp (β * demiEnergie j c) := hf.mul (Real.continuous_exp.comp (continuous_const.mul (ep_demi_continue j)))
  have hg : Continuous fun c => f (retourner j c) * f c * poidsPile j β c := ((hf.comp (retourner_continue j)).mul hf).mul (ep_poidsPile_continue j β)
  refine ep_pliage_abstrait (n := N j) (mesT fun i => N (j.succAbove i)) (mesV fun i => N (j.succAbove i)) hg hΦ
    (b := fun (κ : ZMod (N j) × ((Lien fun i => N (j.succAbove i)) ⊕ Site fun i => N (j.succAbove i)) × Fin 4) c =>
      mediane κ.1 * coordTranche (jauge (c.1 κ.1) (c.2 κ.1)) κ.2)
    (fun κ => ep_lu_a_hauteur (ep_coordTranche_continue (M := fun i => N (j.succAbove i)) κ.2) (mediane κ.1) κ.1) hβ fun a c c' => ?_
  have e1 : retourner j (plier (a, c, c')) = plier (a, c', c) := ep_plier_retour a c c'
  have h1 := ep_plier_haut a c c' c
  have h2 := ep_plier_haut a c' c c'
  have e2 : f (plier (a, c, c')) = f (plier (a, c, c)) := hlu _ _ h1.1 h1.2
  have e3 : f (plier (a, c', c)) = f (plier (a, c', c')) := hlu _ _ h2.1 h2.2
  have e4 : demiEnergie j (plier (a, c, c')) = demiEnergie j (plier (a, c, c)) := ep_demi_lit j hn h1.1 h1.2
  have e5 : demiEnergie j (plier (a, c', c)) = demiEnergie j (plier (a, c', c')) := ep_demi_lit j hn h2.1 h2.2
  have e6 := ep_medians j hn a c c'
  rw [ep_poidsPile, ep_energie_demi, e1, e2, e3, e4, e5, e6, mul_add, mul_add, Real.exp_add, Real.exp_add]
  ring

/-! ## 4. Positivité sur le tore, lue sur `ℤ^d` -/

/-- **Positivité par réflexion sur un tore** de côté `N j ≥ 2 R + 2`, pair ou impair : `F` ne lit que les hauteurs `0` à `R`. -/
theorem loiZ_positive (j : Fin (d + 1)) {β : ℝ} (hβ : 0 ≤ β) {F : ChampZ (d + 1) → ℝ} (hF : Continuous F) {R : ℕ} (hR : 2 * R + 2 ≤ N j)
    (hlu : Lit {x | 0 ≤ x j ∧ x j ≤ R} F) : 0 ≤ ∫ ω, F (theta j ω) * F ω ∂loiZ N β := by
  have hc : Continuous fun ω : ChampZ (d + 1) => F (theta j ω) * F ω := (hF.comp (theta_continue j)).mul hF
  rw [ep_pile_integrale j β hc]
  refine mul_nonneg (inv_pos.2 (g8b_Z_pos β)).le ?_
  simp only [theta_monter]
  refine ep_pliage j hβ (by omega) (hF.comp (monter_continue j)) fun c c' h1 h2 => ?_
  have hv : ∀ m : ℤ, 0 ≤ m → m ≤ R → ((m : ZMod (N j)).val : ℤ) = m := by
    intro m h0 hm
    obtain ⟨m', rfl⟩ := Int.eq_ofNat_of_zero_le h0
    rw [Int.cast_natCast, ZMod.val_cast_of_lt (by omega)]
  refine hlu _ _ ?_ ?_
  · rintro ⟨x, μ⟩ ⟨⟨h3, h4⟩, h5, h6⟩
    change 0 ≤ x j at h3
    change x j ≤ R at h4
    have h7 := hv (x j) h3 h4
    rcases Fin.eq_self_or_eq_succAbove j μ with rfl | ⟨m, rfl⟩
    · have h8 : (x + uniteZ μ : SiteZ (d + 1)) μ = x μ + 1 := by rw [Pi.add_apply, uniteZ, Pi.single_eq_same]
      change (x + uniteZ μ : SiteZ (d + 1)) μ ≤ R at h6
      rw [monter_montant, monter_montant, h2 _ (by omega)]
    · rw [monter_transverse, monter_transverse, h1 _ (by omega)]
  · rintro x ⟨h3, h4⟩
    have h7 := hv (x j) h3 h4
    change (c.1 (x j : ZMod (N j))).2 (transverse N j x) = (c'.1 (x j : ZMod (N j))).2 (transverse N j x)
    rw [h1 _ (by omega)]

end Pliage

/-- **Positivité par réflexion pour une limite périodique**, sur les fonctions continues qui ne lisent que les hauteurs `0` à `R`. -/
theorem LimitePeriodique.positive {β : ℝ} (hβ : 0 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) {F : ChampZ d → ℝ} (hF : Continuous F)
    {R : ℕ} (hlu : Lit {x | 0 ≤ x j ∧ x j ≤ R} F) : 0 ≤ ∫ ω, F (theta j ω) * F ω ∂μ := by
  obtain ⟨d, rfl⟩ : ∃ d', d = d' + 1 := ⟨d - 1, by have := j.pos; omega⟩
  exact hμ.ge ((hF.comp (theta_continue j)).mul hF) (2 * R + 2) fun N _ hN => loiZ_positive j hβ hF (hN j) hlu

end Ecran
