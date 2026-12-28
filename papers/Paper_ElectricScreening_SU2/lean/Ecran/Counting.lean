/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

From boxes to distance; pairings of several sources.
Part 8 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Averages
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
section Geometrie
variable {N : Fin (d + 2) → ℕ}
variable [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i)
include hN
/-! ## 8. Fin du volume fini -/

omit [∀ i, NeZero (N i)] hN in
/-- Le départ est visité. -/
theorem g8a_visites_depart (x : Site N) (s : List (Pas (d + 2))) : 0 < visites x s x := by
  cases s with
  | nil => simp [visites]
  | cons a s => simp [visites]

omit [∀ i, NeZero (N i)] hN in
/-- **Valeurs intermédiaires.** Une fonction entière qui croît d'au plus 1 par pas prend, sur les sites visités, toutes les valeurs entre celle du départ et celle de l'arrivée. -/
theorem g8a_valeurs {f : Site N → ℕ} (hf : ∀ z a, f (z + dep N a) ≤ f z + 1) (s : List (Pas (d + 2))) :
    ∀ (x : Site N) (k : ℕ), f x ≤ k → k ≤ f (arrivee x s) → ∃ z, 0 < visites x s z ∧ f z = k := by
  induction s with
  | nil => exact fun x k h1 h2 => ⟨x, g8a_visites_depart x [], le_antisymm h1 h2⟩
  | cons a s ih =>
    intro x k h1 h2
    rcases h1.eq_or_lt with h | h
    · exact ⟨x, g8a_visites_depart x _, h⟩
    · obtain ⟨z, hz, e⟩ := ih (x + dep N a) k ((hf x a).trans h) h2
      exact ⟨z, Nat.add_pos_right _ hz, e⟩

omit [∀ i, NeZero (N i)] hN in
/-- Un pas ne change pas les coordonnées des autres axes. -/
theorem g8a_dep_hors (a : Pas (d + 2)) (i : Fin (d + 2)) (h : i ≠ a.1) : dep N a i = 0 := by
  unfold dep unite
  split_ifs
  · exact Pi.single_eq_of_ne h 1
  · rw [Pi.neg_apply, Pi.single_eq_of_ne h, neg_zero]

omit hN in
/-- Un pas avance d'au plus 1 sur chaque cercle. -/
theorem g8a_dep_axe (a : Pas (d + 2)) (i : Fin (d + 2)) : (-dep N a i).valMinAbs.natAbs ≤ 1 := by
  have un : (1 : ZMod (N i)).valMinAbs.natAbs ≤ 1 := by
    rw [ZMod.valMinAbs_natAbs_eq_min, ZMod.val_one_eq_one_mod]
    exact (min_le_left _ _).trans (Nat.mod_le _ _)
  rw [ZMod.natAbs_valMinAbs_neg]
  by_cases h : i = a.1
  · subst h
    unfold dep unite
    split_ifs
    · rwa [Pi.single_eq_same]
    · rwa [Pi.neg_apply, Pi.single_eq_same, ZMod.natAbs_valMinAbs_neg]
  · rw [g8a_dep_hors a i h, ZMod.valMinAbs_zero]
    exact Nat.zero_le _

omit hN in
/-- La distance au départ croît d'au plus 1 par pas. -/
theorem g8a_distance_pas (x z : Site N) (a : Pas (d + 2)) : distance x (z + dep N a) ≤ distance x z + 1 := by
  have h : ∀ i, (x i - (z + dep N a) i).valMinAbs.natAbs ≤ (x i - z i).valMinAbs.natAbs + if i = a.1 then 1 else 0 := by
    intro i
    have e : x i - (z + dep N a) i = (x i - z i) + -dep N a i := by rw [Pi.add_apply]; ring
    rw [e]
    by_cases hi : i = a.1
    · rw [ite_eq_left hi]
      exact (ZMod.natAbs_valMinAbs_add_le _ _).trans ((Int.natAbs_add_le _ _).trans (Nat.add_le_add_left (g8a_dep_axe a i) _))
    · rw [ite_eq_right hi, g8a_dep_hors a i hi, neg_zero, add_zero, add_zero]
  calc distance x (z + dep N a) ≤ ∑ i, ((x i - z i).valMinAbs.natAbs + if i = a.1 then 1 else 0) := Finset.sum_le_sum fun i _ => h i
    _ = distance x z + 1 := by
        rw [Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ a.1 (fun _ => 1), ite_eq_left (Finset.mem_univ _)]
        rfl

/-- Une fonction qui varie d'au plus 1 par pas prend toutes les valeurs intermédiaires. Avec `ZMod.natAbs_valMinAbs_add_le`. -/
theorem distance_le_sites (x : Site N) (s : List (Pas (d + 2))) :
    distance x (arrivee x s) + 1 ≤ (Finset.univ.filter fun z => 0 < visites x s z).card := by
  have h0 : distance x x = 0 := by simp [distance]
  have hsub : Finset.range (distance x (arrivee x s) + 1) ⊆ (Finset.univ.filter fun z => 0 < visites x s z).image (distance x) := by
    intro k hk
    obtain ⟨z, hz, e⟩ := g8a_valeurs (f := distance x) (fun z a => g8a_distance_pas x z a) s x k (by rw [h0]; exact Nat.zero_le k)
      (Nat.lt_succ_iff.1 (Finset.mem_range.1 hk))
    exact Finset.mem_image.2 ⟨z, Finset.mem_filter.2 ⟨Finset.mem_univ z, hz⟩, e⟩
  calc distance x (arrivee x s) + 1 = (Finset.range (distance x (arrivee x s) + 1)).card := (Finset.card_range _).symm
    _ ≤ ((Finset.univ.filter fun z => 0 < visites x s z).image (distance x)).card := Finset.card_le_card hsub
    _ ≤ _ := Finset.card_image_le

omit [∀ i, NeZero (N i)] hN in
/-- La boîte d'un site visité est touchée. -/
theorem g8a_touche_visite (s : List (Pas (d + 2))) : ∀ x z : Site N, 0 < visites x s z → touche (boite z) x s := by
  have ici : ∀ (x z : Site N), z ≠ x → (Pi.single x 1 : Site N → ℕ) z = 0 := fun x z h => Pi.single_eq_of_ne h 1
  induction s with
  | nil =>
    intro x z h
    by_cases hz : z = x
    · exact congrArg boite hz.symm
    · exact absurd (ici x z hz) h.ne'
  | cons a s ih =>
    intro x z h
    by_cases hz : z = x
    · exact Or.inl (congrArg boite hz.symm)
    · have h' : 0 < (Pi.single x 1 : Site N → ℕ) z + visites (x + dep N a) s z := h
      rw [ici x z hz, zero_add] at h'
      exact Or.inr (ih _ z h')

open Classical in
/-- `carte_boite` et `Finset.card_le_mul_card_image`. -/
theorem sites_le_boites (x : Site N) (s : List (Pas (d + 2))) :
    (Finset.univ.filter fun z => 0 < visites x s z).card ≤ 21 * ((boites N).filter fun b => touche b x s).card := by
  refine Finset.card_le_mul_card_image_of_maps_to (f := boite) (fun z hz => ?_) 21 fun b _ => ?_
  · exact Finset.mem_filter.2 ⟨Finset.mem_image_of_mem _ (Finset.mem_univ z), g8a_touche_visite s x z (Finset.mem_filter.1 hz).2⟩
  · refine (Finset.card_le_card fun z hz => ?_).trans (carte_boite hN b)
    exact Finset.mem_filter.2 ⟨Finset.mem_univ z, (Finset.mem_filter.1 hz).2⟩

/-! ### Outils communs à `somme_finale` et `noyauMarches_moyenne`

Sommes `SL`, continuité en les deux champs, Fubini entre le champ `U` et les spins `φ`, puis échange de la somme sur les marches et de l'intégrale sur `U`.
(Quelques lemmes de cette partie existent aussi ailleurs, sous les noms `g5_SL_...` et `g6b_..._continue`.) -/

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` est croissante, et ne lit que les listes de longueur `n`. -/
theorem g8a_SL_mono {D : ℕ} (n : ℕ) {F G : List (Pas D) → ℝ} (h : ∀ s, s.length = n → F s ≤ G s) : SL n F ≤ SL n G := by
  induction n generalizing F G with
  | zero => exact h [] rfl
  | succ n ih => exact Finset.sum_le_sum fun ℓ _ => ih fun s hs => h (ℓ :: s) (by rw [List.length_cons, hs])

omit [∀ i, NeZero (N i)] hN in
theorem g8a_SL_congr {D : ℕ} (n : ℕ) {F G : List (Pas D) → ℝ} (h : ∀ s, s.length = n → F s = G s) : SL n F = SL n G :=
  le_antisymm (g8a_SL_mono n fun s hs => (h s hs).le) (g8a_SL_mono n fun s hs => (h s hs).ge)

omit [∀ i, NeZero (N i)] hN in
theorem g8a_SL_add {D : ℕ} (n : ℕ) (F G : List (Pas D) → ℝ) : SL n (fun s => F s + G s) = SL n F + SL n G := by
  induction n generalizing F G with
  | zero => rfl
  | succ n ih => exact (Finset.sum_congr rfl fun ℓ _ => ih (fun s => F (ℓ :: s)) fun s => G (ℓ :: s)).trans Finset.sum_add_distrib

omit [∀ i, NeZero (N i)] hN in
theorem g8a_SL_mul {D : ℕ} (n : ℕ) (k : ℝ) (F : List (Pas D) → ℝ) : SL n (fun s => k * F s) = k * SL n F := by
  induction n generalizing F with
  | zero => rfl
  | succ n ih => exact (Finset.sum_congr rfl fun ℓ _ => ih fun s => F (ℓ :: s)).trans (Finset.mul_sum _ _ _).symm

omit [∀ i, NeZero (N i)] hN in
theorem g8a_SL_nonneg {D : ℕ} (n : ℕ) {F : List (Pas D) → ℝ} (h : ∀ s, 0 ≤ F s) : 0 ≤ SL n F := by
  induction n generalizing F with
  | zero => exact h []
  | succ n ih => exact Finset.sum_nonneg fun ℓ _ => ih fun s => h (ℓ :: s)

omit [∀ i, NeZero (N i)] hN in
/-- L'intégrale passe sous `SL n`. -/
theorem g8a_SL_integrale {D : ℕ} {X : Type*} [MeasurableSpace X] {μ : Measure X} (n : ℕ) {F : List (Pas D) → X → ℝ} (h : ∀ s, Integrable (F s) μ) :
    Integrable (fun u => SL n fun s => F s u) μ ∧ ∫ u, SL n (fun s => F s u) ∂μ = SL n fun s => ∫ u, F s u ∂μ := by
  induction n generalizing F with
  | zero => exact ⟨h [], rfl⟩
  | succ n ih =>
    refine ⟨integrable_finsetSum _ fun ℓ _ => (ih fun s => h (ℓ :: s)).1, ?_⟩
    exact (integral_finsetSum _ fun ℓ _ => (ih fun s => h (ℓ :: s)).1).trans (Finset.sum_congr rfl fun ℓ _ => (ih fun s => h (ℓ :: s)).2)

omit hN in
theorem g8a_proba : IsProbabilityMeasure (mesU N) := by unfold mesU; infer_instance

omit [∀ i, NeZero (N i)] hN in
theorem g8a_transport_continue (x : Site N) (a : Pas (d + 2)) : Continuous fun U : ChampU N => transport U x a := by
  unfold transport
  split_ifs
  · exact continuous_apply _
  · exact (continuous_apply _).inv

omit [∀ i, NeZero (N i)] hN in
theorem g8a_hol_continue (s : List (Pas (d + 2))) : ∀ x : Site N, Continuous fun U : ChampU N => hol U x s := by
  induction s with
  | nil => intro x; exact continuous_const
  | cons a s ih => intro x; exact (g8a_transport_continue x a).mul (ih _)

omit hN in
theorem g8a_action_continue : Continuous fun U : ChampU N => actionU U := by
  have hc : ∀ l : Lien N, Continuous fun U : ChampU N => U l := fun l => continuous_apply l
  unfold actionU
  refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
  by_cases h : μ < ν
  · simp only [h, ite_true]
    unfold plaquette
    exact Quaternion.continuous_re.comp (continuous_subtype_val.comp ((((hc _).mul (hc _)).mul (hc _).inv).mul (hc _).inv))
  · simp only [h, ite_false]
    exact continuous_const

omit hN in
/-- L'énergie est continue en les deux champs à la fois. -/
theorem g8a_energie_continue (β : ℝ) : Continuous fun p : ChampU N × (Site N → Boule) => energie β p.1 fun x => (p.2 x : HH) := by
  have hU : ∀ l : Lien N, Continuous fun p : ChampU N × (Site N → Boule) => (p.1 l : HH) := fun l =>
    continuous_subtype_val.comp ((continuous_apply l).comp continuous_fst)
  have hφ : ∀ x : Site N, Continuous fun p : ChampU N × (Site N → Boule) => (p.2 x : HH) := fun x =>
    continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd)
  unfold energie
  exact continuous_const.mul (continuous_finsetSum _ fun l _ => (hφ _).inner (((hU l).mul (hφ _)).mul (continuous_star.comp (hU l))))

omit hN in
/-- Le poids `e^{βS + H}` fois une fonction de `U` entre 0 et 1 est intégrable sur les deux champs. -/
theorem g8a_deux_champs {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) {g : ChampU N → ℝ} (hg : Measurable g)
    (hg0 : ∀ U, 0 ≤ g U) (hg1 : ∀ U, g U ≤ 1) :
    Integrable (Function.uncurry fun (U : ChampU N) (φ : Site N → Boule) => g U * Real.exp (β * actionU U + energie β U fun x => (φ x : HH)))
      ((mesU N).prod (Measure.pi fun x => m (r x))) := by
  have := fun x => hm.finie (r x)
  have := g8a_proba (N := N)
  have hc : Continuous fun p : ChampU N × (Site N → Boule) => Real.exp (β * actionU p.1 + energie β p.1 fun x => (p.2 x : HH)) :=
    Real.continuous_exp.comp ((continuous_const.mul (g8a_action_continue.comp continuous_fst)).add (g8a_energie_continue β))
  obtain ⟨B, hB⟩ := (isCompact_range hc).bddAbove
  refine Integrable.of_bound ((hg.comp measurable_fst).mul hc.measurable).aestronglyMeasurable B (ae_of_all _ fun p => ?_)
  have h1 : Real.exp (β * actionU p.1 + energie β p.1 fun x => (p.2 x : HH)) ≤ B := hB ⟨p, rfl⟩
  have h0 := Real.exp_pos (β * actionU p.1 + energie β p.1 fun x => (p.2 x : HH))
  show ‖g p.1 * Real.exp (β * actionU p.1 + energie β p.1 fun x => (p.2 x : HH))‖ ≤ B
  rw [Real.norm_of_nonneg (mul_nonneg (hg0 _) h0.le)]
  exact (mul_le_of_le_one_left h0.le (hg1 _)).trans h1

omit hN in
/-- **Fubini** entre `U` et les spins : `∫ e^{βS} W_r g dU = ∫ (∫ g e^{βS + H} dU) dφ`. -/
theorem g8a_fubini {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) {g : ChampU N → ℝ} (hg : Measurable g)
    (hg0 : ∀ U, 0 ≤ g U) (hg1 : ∀ U, g U ≤ 1) :
    Integrable (fun U => Real.exp (β * actionU U) * (W m β U r * g U)) (mesU N) ∧
    Integrable (fun φ : Site N → Boule => ∫ U, g U * Real.exp (β * actionU U + energie β U fun x => (φ x : HH)) ∂mesU N) (Measure.pi fun x => m (r x)) ∧
      ∫ U, Real.exp (β * actionU U) * (W m β U r * g U) ∂mesU N
        = ∫ φ : Site N → Boule, ∫ U, g U * Real.exp (β * actionU U + energie β U fun x => (φ x : HH)) ∂mesU N ∂Measure.pi fun x => m (r x) := by
  have := fun x => hm.finie (r x)
  have := g8a_proba (N := N)
  have hi := g8a_deux_champs hm β r hg hg0 hg1
  have e : (fun U => Real.exp (β * actionU U) * (W m β U r * g U))
      = fun U => ∫ φ : Site N → Boule, g U * Real.exp (β * actionU U + energie β U fun x => (φ x : HH)) ∂Measure.pi fun x => m (r x) := by
    funext U
    simp only [Real.exp_add]
    rw [integral_const_mul, integral_const_mul, W]
    ring
  exact ⟨e ▸ hi.integral_prod_left, hi.integral_prod_right, e ▸ integral_integral_swap hi⟩

omit hN in
theorem g8a_poids_integrable {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) :
    Integrable (fun U => Real.exp (β * actionU U) * W m β U r) (mesU N) := by
  simpa only [mul_one] using (g8a_fubini hm β r (g := fun _ => 1) measurable_const (fun _ => zero_le_one) fun _ => le_rfl).1

omit hN in
theorem g8a_W_nonneg (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) : 0 ≤ W m β U r :=
  integral_nonneg fun _ => (Real.exp_pos _).le

omit hN in
/-- `W_r(U)` est mesurable en `U`. -/
theorem g8a_W_mesurable {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) : Measurable fun U : ChampU N => W m β U r := by
  have := fun x => hm.finie (r x)
  have hc : Continuous (Function.uncurry fun (U : ChampU N) (φ : Site N → Boule) => Real.exp (energie β U fun x => (φ x : HH))) :=
    Real.continuous_exp.comp (g8a_energie_continue β)
  exact (StronglyMeasurable.integral_prod_right hc.stronglyMeasurable).measurable

/-- Borne de masse à `U` fixé, avec un facteur entre 0 et 1 sur chaque marche. -/
theorem g8a_masse_facteur {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (x y : Site N) {g : List (Pas (d + 2)) → ℝ}
    (hg0 : ∀ s, 0 ≤ g s) (hg1 : ∀ s, g s ≤ 1) :
    (∀ n, 0 ≤ SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s else 0) ∧
    Summable (fun n => SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s else 0) ∧
      ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s else 0) ≤ W m β U 0 := by
  obtain ⟨hs, ht⟩ := masse hm (fun i => le_trans (by norm_num) (hN i)) hβ U 0 x y
  simp only [zero_add] at hs ht
  have h0 : ∀ n, 0 ≤ SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s else 0 := fun n => g8a_SL_nonneg n fun s => by
    split_ifs
    · exact mul_nonneg (mul_nonneg (pow_nonneg hβ n) (g8a_W_nonneg m β U _)) (hg0 s)
    · exact le_rfl
  have h1 : ∀ n, SL n (fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s else 0)
      ≤ SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) else 0 := fun n => g8a_SL_mono n fun s _ => by
    split_ifs
    · exact mul_le_of_le_one_right (mul_nonneg (pow_nonneg hβ n) (g8a_W_nonneg m β U _)) (hg1 s)
    · exact le_rfl
  have h2 := Summable.of_nonneg_of_le h0 h1 hs
  exact ⟨h0, h2, (h2.tsum_le_tsum h1 hs).trans ht⟩

/-- **Échange** de la somme sur les marches et de l'intégrale sur `U` (termes positifs, domination par `e^{βS} W_0`). -/
theorem g8a_echange {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (x y : Site N) {g : List (Pas (d + 2)) → ChampU N → ℝ}
    (hg : ∀ s, Measurable (g s)) (hg0 : ∀ s U, 0 ≤ g s U) (hg1 : ∀ s U, g s U ≤ 1) :
    Integrable (fun U => Real.exp (β * actionU U) *
      ∑' n, SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0) (mesU N) ∧
    HasSum (fun n => SL n fun s => if arrivee x s = y then β ^ n * ∫ U, Real.exp (β * actionU U) * (W m β U (visites x s) * g s U) ∂mesU N else 0)
      (∫ U, Real.exp (β * actionU U) * ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0) ∂mesU N) := by
  -- terme de rang `n`, comme fonction de `U`
  let T : ℕ → ChampU N → ℝ := fun n U => SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0
  have hT := fun U : ChampU N => g8a_masse_facteur hN hm hβ U x y (g := fun s => g s U) (fun s => hg0 s U) fun s => hg1 s U
  have hterme : ∀ n (s : List (Pas (d + 2))), Integrable (fun U => Real.exp (β * actionU U) *
      if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0) (mesU N) ∧
      ∫ U, Real.exp (β * actionU U) * (if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0) ∂mesU N
        = if arrivee x s = y then β ^ n * ∫ U, Real.exp (β * actionU U) * (W m β U (visites x s) * g s U) ∂mesU N else 0 := by
    intro n s
    by_cases h : arrivee x s = y
    · simp only [ite_eq_left h]
      have e : (fun U => Real.exp (β * actionU U) * (β ^ n * W m β U (visites x s) * g s U))
          = fun U => β ^ n * (Real.exp (β * actionU U) * (W m β U (visites x s) * g s U)) := by funext U; ring
      rw [e]
      exact ⟨(g8a_fubini hm β _ (hg s) (hg0 s) (hg1 s)).1.const_mul _, integral_const_mul _ _⟩
    · simp only [ite_eq_right h, mul_zero]
      exact ⟨integrable_zero _ _ _, integral_zero _ _⟩
  have hrang : ∀ n, Integrable (fun U => Real.exp (β * actionU U) * T n U) (mesU N) ∧ ∫ U, Real.exp (β * actionU U) * T n U ∂mesU N
      = SL n fun s => if arrivee x s = y then β ^ n * ∫ U, Real.exp (β * actionU U) * (W m β U (visites x s) * g s U) ∂mesU N else 0 := by
    intro n
    have e : (fun U => Real.exp (β * actionU U) * T n U)
        = fun U => SL n fun s => Real.exp (β * actionU U) * if arrivee x s = y then β ^ n * W m β U (visites x s) * g s U else 0 := by
      funext U; exact (g8a_SL_mul n _ _).symm
    obtain ⟨h1, h2⟩ := g8a_SL_integrale (μ := mesU N) n fun s => (hterme n s).1
    rw [e]
    exact ⟨h1, h2.trans (g8a_SL_congr n fun s _ => (hterme n s).2)⟩
  have hsum : ∀ U, HasSum (fun n => Real.exp (β * actionU U) * T n U) (Real.exp (β * actionU U) * ∑' n, T n U) := fun U =>
    (hT U).2.1.hasSum.mul_left _
  have hpos : ∀ n U, 0 ≤ Real.exp (β * actionU U) * T n U := fun n U => mul_nonneg (Real.exp_pos _).le ((hT U).1 n)
  have hint : Integrable (fun U => Real.exp (β * actionU U) * ∑' n, T n U) (mesU N) := by
    refine (g8a_poids_integrable hm β 0).mono' ?_ (ae_of_all _ fun U => ?_)
    · refine aestronglyMeasurable_of_tendsto_ae atTop (f := fun M U => ∑ n ∈ Finset.range M, Real.exp (β * actionU U) * T n U)
        (fun M => (integrable_finsetSum _ fun n _ => (hrang n).1).aestronglyMeasurable) (ae_of_all _ fun U => (hsum U).tendsto_sum_nat)
    · rw [Real.norm_of_nonneg (mul_nonneg (Real.exp_pos _).le (tsum_nonneg (hT U).1))]
      exact mul_le_mul_of_nonneg_left (hT U).2.2 (Real.exp_pos _).le
  refine ⟨hint, ?_⟩
  have h := hasSum_integral_of_dominated_convergence (μ := mesU N) (fun n U => Real.exp (β * actionU U) * T n U)
    (fun n => (hrang n).1.aestronglyMeasurable) (fun n => ae_of_all _ fun U => (Real.norm_of_nonneg (hpos n U)).le)
    (ae_of_all _ fun U => (hsum U).summable) (by simpa only [(hsum _).tsum_eq] using hint) (ae_of_all _ hsum)
  exact (funext fun n => (hrang n).2) ▸ h

/-- **Borne de masse intégrée** : `∑ β^{|s|} f(v(s)) ≤ Z`, équation (12) à droite. -/
theorem g8a_masse {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (x y : Site N) :
    Summable (fun n => SL n fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) else 0) ∧
      ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) else 0) ≤ Z N β := by
  obtain ⟨hi, hs⟩ := g8a_echange hN hm hβ x y (g := fun _ _ => 1) (fun _ => measurable_const) (fun _ _ => zero_le_one) fun _ _ => le_rfl
  simp only [mul_one] at hi hs
  refine ⟨hs.summable, hs.tsum_eq.le.trans ?_⟩
  rw [← (poidsMoyen_encadrement hN hm hβ 0 x).2.1]
  refine integral_mono hi (g8a_poids_integrable hm β 0) fun U => mul_le_mul_of_nonneg_left ?_ (Real.exp_pos _).le
  simpa only [mul_one] using (g8a_masse_facteur hN hm hβ U x y (g := fun _ => 1) (fun _ => zero_le_one) fun _ => le_rfl).2.2

omit [∀ i, NeZero (N i)] hN in
/-- Le taux par boîte : `η / 21 = κ / β`. -/
theorem g8a_eta (D : ℕ) {β : ℝ} (hβ : 0 < β) : eta D β = 21 * (kappa D / β) := by
  have h : sB D β ^ 2 = (960 * (4 * D + 7) * β)⁻¹ := by
    unfold sB
    rw [inv_pow, Real.sq_sqrt (by positivity)]
  unfold eta rhoEtoile kappa
  rw [h]
  field_simp
  norm_num

omit [∀ i, NeZero (N i)] hN in
theorem g8a_kappa (D : ℕ) : 0 < kappa D ∧ kappa D ≤ 1 := by
  have h1 : (1 : ℝ) ≤ (88 * (D : ℝ) + 9) ^ 8 := one_le_pow₀ (by linarith [Nat.cast_nonneg (α := ℝ) D])
  have h2 : (2 : ℝ) ≤ 945 * (4 * D + 7) := by linarith [Nat.cast_nonneg (α := ℝ) D]
  unfold kappa
  exact ⟨by positivity, (div_le_one (by positivity)).2 (h2.trans (le_mul_of_one_le_right (by positivity) h1))⟩

omit hN in
/-- `∑_z v(z) = |s| + 1`. -/
theorem g8a_somme_visites (s : List (Pas (d + 2))) : ∀ x : Site N, ∑ z, visites x s z = s.length + 1 := by
  have un : ∀ x : Site N, ∑ z, (Pi.single x 1 : Site N → ℕ) z = 1 := fun x => by
    rw [Finset.sum_eq_single x (fun z _ hz => Pi.single_eq_of_ne hz 1) fun h => absurd (Finset.mem_univ x) h, Pi.single_eq_same]
  induction s with
  | nil => exact un
  | cons a s ih =>
    intro x
    show ∑ z, ((Pi.single x 1 : Site N → ℕ) z + visites (x + dep N a) s z) = _
    rw [Finset.sum_add_distrib, un, ih, List.length_cons, add_comm]

open Classical in
/-- **Marches courtes** : si `|s| + 1 ≤ 4 (d+2) β n` pour `n` sites visités, l'exposant du lemme 10 vaut au moins `κ (D + 1) / β`.
Les boîtes touchées, au nombre de `m ≥ n / 21`, se partagent `|s| + 1 ≤ 84 (d+2) β m` visites : la somme des `1 - 8 y_B` vaut au moins `m`. -/
theorem g8a_courte {β : ℝ} (hβ : 1 ≤ β) (x : Site N) (s : List (Pas (d + 2)))
    (hc : (s.length : ℝ) + 1 ≤ 4 * (d + 2) * β * (Finset.univ.filter fun z => 0 < visites x s z).card) :
    kappa (d + 2) * (distance x (arrivee x s) + 1) / β ≤ eta (d + 2) β * ∑ b ∈ (boites N).filter (fun b => touche b x s),
      max 0 (1 - 8 * (((∑ z with boite z = b, visites x s z : ℕ) : ℝ) - 84 * (d + 2) * β) / ((88 * (d + 2) + 9) * β)) := by
  have hβ0 : 0 < β := by linarith
  have h1 := distance_le_sites hN x s
  have h2 := sites_le_boites hN x s
  set n := (Finset.univ.filter fun z => 0 < visites x s z).card
  set P := (boites N).filter fun b => touche b x s
  set D := distance x (arrivee x s)
  let v : (Fin (d + 2) → ℕ) → ℝ := fun b => ((∑ z with boite z = b, visites x s z : ℕ) : ℝ)
  let c : ℝ := (88 * (d + 2) + 9) * β
  have hc0 : 0 < c := by positivity
  -- les boîtes touchées se partagent au plus `|s| + 1` visites
  have h3 : ∑ b ∈ P, v b ≤ s.length + 1 := by
    have h : ∑ b ∈ P, ∑ z with boite z = b, visites x s z ≤ s.length + 1 :=
      calc ∑ b ∈ P, ∑ z with boite z = b, visites x s z
          ≤ ∑ b ∈ boites N, ∑ z with boite z = b, visites x s z := Finset.sum_le_sum_of_subset (Finset.filter_subset _ _)
        _ = ∑ z, visites x s z := Finset.sum_fiberwise_of_maps_to (fun z _ => Finset.mem_image_of_mem _ (Finset.mem_univ z)) _
        _ = s.length + 1 := g8a_somme_visites s x
    simp only [v]
    exact_mod_cast h
  -- la somme des parties positives vaut au moins le nombre de boîtes touchées
  have h4 : (P.card : ℝ) ≤ ∑ b ∈ P, max 0 (1 - 8 * (v b - 84 * (d + 2) * β) / c) := by
    have h5 : ∑ b ∈ P, (1 - 8 * (v b - 84 * (d + 2) * β) / c) = P.card - 8 * (∑ b ∈ P, v b - P.card * (84 * (d + 2) * β)) / c := by
      rw [Finset.sum_sub_distrib, ← Finset.sum_div, ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const, Finset.sum_const,
        nsmul_eq_mul, nsmul_eq_mul, mul_one]
    have h6 : ∑ b ∈ P, v b - P.card * (84 * (d + 2) * β) ≤ 0 := by
      have h : (n : ℝ) ≤ 21 * P.card := by exact_mod_cast h2
      have h' : 4 * (d + 2) * β * n ≤ 4 * (d + 2) * β * (21 * P.card) := mul_le_mul_of_nonneg_left h (by positivity)
      linarith
    have h7 : 8 * (∑ b ∈ P, v b - P.card * (84 * (d + 2) * β)) / c ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by linarith) hc0.le
    calc (P.card : ℝ) ≤ ∑ b ∈ P, (1 - 8 * (v b - 84 * (d + 2) * β) / c) := by rw [h5]; linarith
      _ ≤ _ := Finset.sum_le_sum fun b _ => le_max_right _ _
  have h8 : (D : ℝ) + 1 ≤ 21 * P.card := by exact_mod_cast h1.trans h2
  have hκ : 0 ≤ kappa (d + 2) / β := div_nonneg (g8a_kappa _).1.le hβ0.le
  calc kappa (d + 2) * (D + 1) / β = kappa (d + 2) / β * (D + 1) := by ring
    _ ≤ kappa (d + 2) / β * (21 * P.card) := mul_le_mul_of_nonneg_left h8 hκ
    _ = eta (d + 2) β * P.card := by rw [g8a_eta (d + 2) hβ0]; ring
    _ ≤ _ := mul_le_mul_of_nonneg_left h4 (by rw [g8a_eta (d + 2) hβ0]; linarith)

/-- Équation (7) intégrée contre `e^{βS}`. -/
theorem g8a_poids_visites {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (v : Site N → ℕ) {t : ℝ} (ht : 0 < t) :
    poidsMoyen m β v ≤ Z N β * (((2 * t) ^ (∑ z, v z))⁻¹ * Real.exp (t * (Finset.univ.filter fun z => 0 < v z).card)) := by
  rw [← (poidsMoyen_encadrement hN hm hβ 0 0).2.1]
  unfold poidsMoyen
  rw [← integral_mul_const]
  refine integral_mono (g8a_poids_integrable hm β v) ((g8a_poids_integrable hm β 0).mul_const _) fun U => ?_
  have h := poids_visites hm (fun i => le_trans (by norm_num) (hN i)) hβ U 0 v ht
  rw [zero_add] at h
  exact (mul_le_mul_of_nonneg_left h (Real.exp_pos (β * actionU U)).le).trans (le_of_eq (by ring))

/-- **Marches longues** : si `|s| + 1 > 4 (d+2) β n`, le poids est petit, `t = 4 (d+2) β`. Le facteur `e^{(|s|+1)/8 - (D+1)} ≥ 1` donne la distance. -/
theorem g8a_longue {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x : Site N) (s : List (Pas (d + 2)))
    (hl : 4 * (d + 2) * β * (Finset.univ.filter fun z => 0 < visites x s z).card < s.length + 1) :
    β ^ s.length * poidsMoyen m β (visites x s)
      ≤ Z N β * Real.exp (-(distance x (arrivee x s) + 1)) * β⁻¹ * (Real.exp (9 / 8) / (8 * (d + 2))) ^ (s.length + 1) := by
  have hβ0 : 0 < β := by linarith
  have hd : (0 : ℝ) ≤ d := Nat.cast_nonneg d
  have hZ : 0 ≤ Z N β := by
    obtain ⟨h0, h1, -⟩ := poidsMoyen_encadrement hN hm hβ0.le (0 : Site N → ℕ) 0
    exact (h1 ▸ h0).le
  have h1 : (distance x (arrivee x s) : ℝ) + 1 ≤ (Finset.univ.filter fun z => 0 < visites x s z).card := by exact_mod_cast distance_le_sites hN x s
  have h2 := g8a_poids_visites hN hm hβ0.le (visites x s) (t := 4 * (d + 2) * β) (by positivity)
  rw [g8a_somme_visites] at h2
  set n : ℝ := ((Finset.univ.filter fun z => 0 < visites x s z).card : ℝ)
  set D : ℝ := (distance x (arrivee x s) : ℝ)
  set l : ℕ := s.length
  have hn : 0 ≤ n := Nat.cast_nonneg _
  have h3 : Real.exp (4 * (d + 2) * β * n) ≤ Real.exp (-(D + 1)) * Real.exp (9 / 8) ^ (l + 1) := by
    rw [← Real.exp_nat_mul, ← Real.exp_add]
    refine Real.exp_le_exp.2 ?_
    have h4 : 8 * n ≤ 4 * (d + 2) * β * n := mul_le_mul_of_nonneg_right (by nlinarith) hn
    push_cast
    linarith
  have h5 : β ^ l * ((2 * (4 * (d + 2) * β)) ^ (l + 1))⁻¹ = β⁻¹ * ((8 * ((d : ℝ) + 2)) ^ (l + 1))⁻¹ := by
    rw [show 2 * (4 * ((d : ℝ) + 2) * β) = 8 * (d + 2) * β by ring, mul_pow, pow_succ β l]
    field_simp
  calc β ^ l * poidsMoyen m β (visites x s)
      ≤ β ^ l * (Z N β * (((2 * (4 * (d + 2) * β)) ^ (l + 1))⁻¹ * (Real.exp (-(D + 1)) * Real.exp (9 / 8) ^ (l + 1)))) :=
        mul_le_mul_of_nonneg_left (h2.trans (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left h3 (by positivity)) hZ)) (by positivity)
    _ = Z N β * Real.exp (-(D + 1)) * (β ^ l * ((2 * (4 * (d + 2) * β)) ^ (l + 1))⁻¹) * Real.exp (9 / 8) ^ (l + 1) := by ring
    _ = Z N β * Real.exp (-(D + 1)) * β⁻¹ * (Real.exp (9 / 8) / (8 * (d + 2))) ^ (l + 1) := by rw [h5, div_pow]; ring

omit [∀ i, NeZero (N i)] hN in
/-- `e^{9/8} ≤ 16/5`. -/
theorem g8a_exp : Real.exp (9 / 8) ≤ 16 / 5 := by
  have h1 : Real.exp 1 < 2.7182818286 := Real.exp_one_lt_d9
  have h2 : Real.exp (1 / 8) ≤ 8 / 7 := by
    have h := Real.add_one_le_exp (-(1 / 8 : ℝ))
    rw [Real.exp_neg] at h
    have h0 := Real.exp_pos (1 / 8)
    have h' : (7 / 8 : ℝ) ≤ (Real.exp (1 / 8))⁻¹ := by linarith
    rw [le_inv_comm₀ (by norm_num) h0] at h'
    linarith
  calc Real.exp (9 / 8) = Real.exp 1 * Real.exp (1 / 8) := by rw [← Real.exp_add]; norm_num
    _ ≤ 2.7182818286 * (8 / 7) := mul_le_mul h1.le h2 (Real.exp_pos _).le (by norm_num)
    _ ≤ 16 / 5 := by norm_num

/-- Équation (14) sous forme de sommes : marches courtes par `masse`, marches longues par `poids_visites` avec `t = 4 (d+2) β`, `SL_const` et une série géométrique.
`hm`, `insertion`, `distance_le_sites`, `sites_le_boites`. -/
theorem somme_finale {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) :
    ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) * (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s else 0)
      ≤ 2 * Real.exp (-(kappa (d + 2) * distance x y / β)) * Z N β := by
  classical
  have hβ0 : 0 < β := by linarith
  have hd : (0 : ℝ) ≤ d := Nat.cast_nonneg d
  have hf : ∀ r : Site N → ℕ, 0 < poidsMoyen m β r := fun r => (poidsMoyen_encadrement hN hm hβ0.le r 0).1
  have hZ : 0 ≤ Z N β := ((poidsMoyen_encadrement hN hm hβ0.le 0 0).2.1 ▸ hf 0).le
  obtain ⟨hκ0, hκ1⟩ := g8a_kappa (d + 2)
  obtain ⟨hsT, hT⟩ := g8a_masse hN hm hβ0.le x y
  refine (insertion hN hm hβ x y).trans ?_
  set D : ℝ := (distance x y : ℝ)
  have hD : 0 ≤ D := Nat.cast_nonneg _
  set κ := kappa (d + 2)
  -- le poids d'une marche, l'exposant du lemme 10, et les deux majorants
  let w : ℕ → List (Pas (d + 2)) → ℝ := fun n s => β ^ n * poidsMoyen m β (visites x s)
  let e : List (Pas (d + 2)) → ℝ := fun s => eta (d + 2) β * ∑ b ∈ (boites N).filter (fun b => touche b x s),
    max 0 (1 - 8 * (((∑ z with boite z = b, visites x s z : ℕ) : ℝ) - 84 * (d + 2) * β) / ((88 * (d + 2) + 9) * β))
  let C : ℝ := Z N β * Real.exp (-(D + 1)) * β⁻¹
  let c : ℝ := Real.exp (9 / 8) / (8 * (d + 2))
  let r : ℝ := Real.exp (9 / 8) / 4
  have hw : ∀ n s, 0 ≤ w n s := fun n s => mul_nonneg (pow_nonneg hβ0.le n) (hf _).le
  have he : ∀ s, 0 ≤ e s := fun s => mul_nonneg (by rw [g8a_eta (d + 2) hβ0]; positivity) (Finset.sum_nonneg fun b _ => le_max_left _ _)
  have hC : 0 ≤ C := by positivity
  have hc : 0 < c := by positivity
  have hr0 : 0 < r := by positivity
  have hr1 : r ≤ 4 / 5 := by have := g8a_exp; simp only [r]; linarith
  -- terme à terme
  have hterme : ∀ n s, s.length = n → (if arrivee x s = y then w n s * Real.exp (-e s) else 0)
      ≤ Real.exp (-(κ * (D + 1) / β)) * (if arrivee x s = y then w n s else 0) + C * c ^ (n + 1) := by
    intro n s hs
    subst hs
    have hCc : 0 ≤ C * c ^ (s.length + 1) := by positivity
    by_cases h : arrivee x s = y
    · rw [ite_eq_left h, ite_eq_left h]
      have hD' : (distance x (arrivee x s) : ℝ) = D := by rw [h]
      rcases le_or_gt ((s.length : ℝ) + 1) (4 * (d + 2) * β * (Finset.univ.filter fun z => 0 < visites x s z).card) with hcourt | hlong
      · have h1 := g8a_courte hN hβ x s hcourt
        rw [hD'] at h1
        have h2 : w s.length s * Real.exp (-e s) ≤ w s.length s * Real.exp (-(κ * (D + 1) / β)) :=
          mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (neg_le_neg h1)) (hw _ s)
        linarith
      · have h1 := g8a_longue hN hm hβ x s hlong
        rw [hD'] at h1
        have h2 : w s.length s * Real.exp (-e s) ≤ w s.length s :=
          mul_le_of_le_one_right (hw _ s) (Real.exp_le_one_iff.2 (neg_nonpos.2 (he s)))
        have h3 : 0 ≤ Real.exp (-(κ * (D + 1) / β)) * w s.length s := mul_nonneg (Real.exp_pos _).le (hw _ s)
        exact h2.trans (h1.trans (le_add_of_nonneg_left h3))
    · rw [ite_eq_right h, ite_eq_right h, mul_zero, zero_add]
      exact hCc
  -- somme sur les marches de `n` pas : la queue est géométrique
  have hrang : ∀ n, SL n (fun s => if arrivee x s = y then w n s * Real.exp (-e s) else 0)
      ≤ Real.exp (-(κ * (D + 1) / β)) * SL n (fun s => if arrivee x s = y then w n s else 0) + C * (2 * ((d : ℝ) + 2))⁻¹ * r * r ^ n := by
    intro n
    refine (g8a_SL_mono n (hterme n)).trans (le_of_eq ?_)
    rw [g8a_SL_add n _ fun _ => C * c ^ (n + 1), g8a_SL_mul, SL_const]
    congr 1
    have h : c * (2 * (d + 2)) = r := by simp only [c, r]; field_simp; norm_num
    have alg : ∀ k : ℝ, k ≠ 0 → k ^ n * (C * c ^ (n + 1)) = C * k⁻¹ * (c * k) * (c * k) ^ n := fun k hk => by
      rw [mul_pow, pow_succ]
      field_simp
    rw [← h]
    push_cast
    exact alg _ (by positivity)
  have hgeo : HasSum (fun n => C * (2 * ((d : ℝ) + 2))⁻¹ * r * r ^ n) (C * (2 * ((d : ℝ) + 2))⁻¹ * r * (1 - r)⁻¹) :=
    (hasSum_geometric_of_lt_one hr0.le (by linarith)).mul_left _
  have hdroite := (hsT.hasSum.mul_left (Real.exp (-(κ * (D + 1) / β)))).add hgeo
  have hgauche : Summable fun n => SL n fun s => if arrivee x s = y then w n s * Real.exp (-e s) else 0 :=
    Summable.of_nonneg_of_le (fun n => g8a_SL_nonneg n fun s => by
      split_ifs
      · exact mul_nonneg (hw n s) (Real.exp_pos _).le
      · exact le_rfl) hrang hdroite.summable
  refine (hgauche.tsum_le_tsum hrang hdroite.summable).trans ?_
  rw [hdroite.tsum_eq]
  -- constantes
  have hqueue : C * (2 * ((d : ℝ) + 2))⁻¹ * r * (1 - r)⁻¹ ≤ Z N β * Real.exp (-(D + 1)) := by
    have h0 : 0 ≤ r * (1 - r)⁻¹ := mul_nonneg hr0.le (inv_nonneg.2 (by linarith))
    have h1 : r * (1 - r)⁻¹ ≤ 4 := by rw [← div_eq_mul_inv, div_le_iff₀ (by linarith)]; linarith
    have h2 : (2 * ((d : ℝ) + 2))⁻¹ ≤ 1 / 4 := by rw [one_div]; exact inv_anti₀ (by norm_num) (by linarith)
    have h3 : β⁻¹ ≤ 1 := inv_le_one_of_one_le₀ hβ
    have h4 : 0 ≤ Z N β * Real.exp (-(D + 1)) := mul_nonneg hZ (Real.exp_pos _).le
    calc C * (2 * ((d : ℝ) + 2))⁻¹ * r * (1 - r)⁻¹ = Z N β * Real.exp (-(D + 1)) * (β⁻¹ * ((2 * ((d : ℝ) + 2))⁻¹ * (r * (1 - r)⁻¹))) := by ring
      _ ≤ Z N β * Real.exp (-(D + 1)) * (1 * (1 / 4 * 4)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul h3 (mul_le_mul h2 h1 h0 (by norm_num)) (mul_nonneg (by positivity) h0) zero_le_one) h4
      _ = Z N β * Real.exp (-(D + 1)) := by ring
  have h5 : κ * D / β ≤ D := by
    rw [div_le_iff₀ hβ0]
    nlinarith [mul_le_mul_of_nonneg_right hκ1 hD, mul_le_mul_of_nonneg_left hβ hD]
  have h6 : Real.exp (-(D + 1)) ≤ Real.exp (-(κ * D / β)) := Real.exp_le_exp.2 (by linarith)
  have h7 : Real.exp (-(κ * (D + 1) / β)) ≤ Real.exp (-(κ * D / β)) := by
    refine Real.exp_le_exp.2 (neg_le_neg ?_)
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left (by linarith) hκ0.le) hβ0.le
  calc _ ≤ Real.exp (-(κ * D / β)) * Z N β + Z N β * Real.exp (-(κ * D / β)) :=
        add_le_add (mul_le_mul h7 hT (tsum_nonneg fun n => g8a_SL_nonneg n fun s => by
          split_ifs
          · exact hw n s
          · exact le_rfl) (Real.exp_pos _).le) (hqueue.trans (mul_le_mul_of_nonneg_left h6 hZ))
    _ = 2 * Real.exp (-(κ * D / β)) * Z N β := by ring

/-- `𝒦_{xy}(U)`, équation (13). -/
def noyauMarches (m : ℕ → Measure Boule) (β : ℝ) (x y : Site N) (U : ChampU N) : ℝ :=
  ∑' n, SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * perte (perteBoite β U) x s else 0

/-! ### Perte moyenne d'une marche à `r` fixé -/

omit [∀ i, NeZero (N i)] hN in
theorem g8a_sB {β : ℝ} (hβ : 1 ≤ β) (D : ℕ) : 0 < sB D β ∧ sB D β ≤ 1 := by
  have h1 : (1 : ℝ) ≤ 960 * (4 * D + 7) * β := by
    have hD : (0 : ℝ) ≤ D := Nat.cast_nonneg D
    nlinarith [mul_nonneg hD (by linarith : (0 : ℝ) ≤ β)]
  have h2 : 1 ≤ Real.sqrt (960 * (4 * D + 7) * β) := by
    rw [← Real.sqrt_one]; exact Real.sqrt_le_sqrt h1
  exact ⟨inv_pos.2 (by linarith), inv_le_one_of_one_le₀ h2⟩

omit [∀ i, NeZero (N i)] hN in
theorem g8a_perte_bornes {β : ℝ} (hβ : 1 ≤ β) (U : ChampU N) (p : Site N) : 0 ≤ perteBoite β U p ∧ perteBoite β U p ≤ 1 := by
  obtain ⟨h0, h1⟩ := g8a_sB hβ (d + 2)
  have h2 : sB (d + 2) β ^ 2 ≤ 1 := pow_le_one₀ h0.le h1
  have h3 := sq_nonneg (sB (d + 2) β)
  unfold perteBoite
  split_ifs
  · constructor <;> linarith
  · constructor <;> norm_num

omit hN in
/-- `Bon` est une condition fermée sur `U`. -/
theorem g8a_perte_mesurable (β : ℝ) (p : Site N) : Measurable fun U : ChampU N => perteBoite β U p := by
  have hc : ∀ (s s' : List (Pas (d + 2))) (t : ℝ), Continuous fun U : ChampU N => ‖(hol U p s : HH).im - t • (hol U p s' : HH).im‖ := by
    intro s s' t
    have h : ∀ r : List (Pas (d + 2)), Continuous fun U : ChampU N => (hol U p r : HH).im := fun r =>
      Quaternion.continuous_im.comp (continuous_subtype_val.comp (g8a_hol_continue r p))
    exact ((h s).sub ((h s').const_smul t)).norm
  unfold perteBoite
  refine Measurable.ite ?_ measurable_const measurable_const
  have e : {U : ChampU N | Bon (sB (d + 2) β) (hol U p (mot p 0) : HH) (hol U p (mot p 1) : HH)}
      = ⋂ t : ℝ, {U | sB (d + 2) β ≤ ‖(hol U p (mot p 0) : HH).im - t • (hol U p (mot p 1) : HH).im‖} ∩
          {U | sB (d + 2) β ≤ ‖(hol U p (mot p 1) : HH).im - t • (hol U p (mot p 0) : HH).im‖} := by
    ext U; simp only [Bon, Set.mem_iInter, Set.mem_inter_iff, Set.mem_ofPred_eq]
  rw [e]
  exact (isClosed_iInter fun t => (isClosed_le continuous_const (hc _ _ t)).inter (isClosed_le continuous_const (hc _ _ t))).measurableSet

/-- Lemme 9 intégré sur les spins : `∫ e^{βS} W_r ∏_P c(p) dU ≤ q^{|P|} f(r)`. -/
theorem g8a_perte_moyenne {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (r : Site N → ℕ) (P : Finset (Site N))
    (hP : Set.InjOn (fun p : Site N => boite p) P) :
    ∫ U, Real.exp (β * actionU U) * (W m β U r * ∏ p ∈ P, perteBoite β U p) ∂mesU N
      ≤ (1 - sB (d + 2) β ^ 2 / 18) ^ P.card * poidsMoyen m β r := by
  obtain ⟨-, i1, e1⟩ := g8a_fubini hm β r (g := fun U => ∏ p ∈ P, perteBoite β U p) (Finset.measurable_prod _ fun p _ => g8a_perte_mesurable β p)
    (fun U => Finset.prod_nonneg fun p _ => (g8a_perte_bornes hβ U p).1)
    fun U => Finset.prod_le_one₀ (fun p _ => (g8a_perte_bornes hβ U p).1) fun p _ => (g8a_perte_bornes hβ U p).2
  obtain ⟨-, i2, e2⟩ := g8a_fubini hm β r (g := fun _ => 1) measurable_const (fun _ => zero_le_one) fun _ => le_rfl
  simp only [mul_one, one_mul] at i2 e2
  rw [e1, poidsMoyen, e2, ← integral_const_mul]
  exact integral_mono i1 (i2.const_mul _) fun φ => toutes_boites hN hβ (fun x => (φ x : HH)) (fun x => mem_closedBall_zero_iff.1 (φ x).2) P hP

omit [∀ i, NeZero (N i)] hN in
/-- Le point d'entrée d'un mot est dans sa boîte. -/
theorem g8a_boite_entree (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) : ∀ x : Site N, commence b x s → boite (entree b x s) = b := by
  induction s with
  | nil => exact fun x h => h.elim
  | cons a s ih =>
    intro x h
    unfold commence at h
    unfold entree
    split_ifs at h ⊢ with hx
    · exact hx
    · exact ih _ h

omit hN in
/-- `perte` est un produit sur les points d'entrée des mots, un par boîte. -/
theorem g8a_entrees (x : Site N) (s : List (Pas (d + 2))) : ∃ P : Finset (Site N), Set.InjOn (fun p : Site N => boite p) P ∧ P.card = nbMots x s ∧
    ∀ c : Site N → ℝ, perte c x s = ∏ p ∈ P, c p := by
  classical
  let Q := (boites N).filter fun b => commence b x s
  have hb : ∀ b ∈ Q, boite (entree b x s) = b := fun b hb => g8a_boite_entree b s x (Finset.mem_filter.1 hb).2
  have hinj : Set.InjOn (fun b => entree b x s) (Q : Set (Fin (d + 2) → ℕ)) := fun b h1 b' h2 h =>
    (hb b (Finset.mem_coe.1 h1)).symm.trans ((congrArg boite h).trans (hb b' (Finset.mem_coe.1 h2)))
  refine ⟨Q.image fun b => entree b x s, ?_, ?_, fun c => ?_⟩
  · intro p hp q hq h
    obtain ⟨b, h1, rfl⟩ := Finset.mem_image.1 (Finset.mem_coe.1 hp)
    obtain ⟨b', h2, rfl⟩ := Finset.mem_image.1 (Finset.mem_coe.1 hq)
    have h3 : b = b' := (hb b h1).symm.trans (h.trans (hb b' h2))
    rw [h3]
  · rw [Finset.card_image_of_injOn hinj]
    unfold nbMots
    congr!
  · rw [Finset.prod_image hinj, Finset.prod_filter]
    unfold perte
    congr!

omit hN in
theorem g8a_perte_marche {β : ℝ} (hβ : 1 ≤ β) (x : Site N) (s : List (Pas (d + 2))) :
    Measurable (fun U : ChampU N => perte (perteBoite β U) x s) ∧ ∀ U : ChampU N, 0 ≤ perte (perteBoite β U) x s ∧ perte (perteBoite β U) x s ≤ 1 := by
  obtain ⟨P, -, -, h⟩ := g8a_entrees x s
  simp only [h]
  exact ⟨Finset.measurable_prod _ fun p _ => g8a_perte_mesurable β p, fun U => ⟨Finset.prod_nonneg fun p _ => (g8a_perte_bornes hβ U p).1,
    Finset.prod_le_one₀ (fun p _ => (g8a_perte_bornes hβ U p).1) fun p _ => (g8a_perte_bornes hβ U p).2⟩⟩

/-- Équation (14). Tonelli (termes positifs), `toutes_boites` pour chaque marche avec `P` = les points d'entrée des mots, puis `somme_finale`.
Mesurabilité : `W` est continue en `U`, `Bon` est une condition fermée. -/
theorem noyauMarches_moyenne {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) :
    Integrable (fun U => Real.exp (β * actionU U) * noyauMarches m β x y U) (mesU N) ∧
      ∫ U, Real.exp (β * actionU U) * noyauMarches m β x y U ∂mesU N ≤ 2 * Real.exp (-(kappa (d + 2) * distance x y / β)) * Z N β := by
  have hβ0 : 0 ≤ β := by linarith
  obtain ⟨hs0, hs1⟩ := g8a_sB hβ (d + 2)
  have hq0 : 0 ≤ 1 - sB (d + 2) β ^ 2 / 18 := by
    have : sB (d + 2) β ^ 2 ≤ 1 := pow_le_one₀ hs0.le hs1
    linarith
  have hq1 : 1 - sB (d + 2) β ^ 2 / 18 ≤ 1 := by linarith [sq_nonneg (sB (d + 2) β)]
  have hf : ∀ r : Site N → ℕ, 0 ≤ poidsMoyen m β r := fun r => (poidsMoyen_encadrement hN hm hβ0 r 0).1.le
  obtain ⟨hi, hs⟩ := g8a_echange hN hm hβ0 x y (g := fun s U => perte (perteBoite β U) x s) (fun s => (g8a_perte_marche hβ x s).1)
    (fun s U => ((g8a_perte_marche hβ x s).2 U).1) fun s U => ((g8a_perte_marche hβ x s).2 U).2
  refine ⟨hi, ?_⟩
  -- lemme 9, marche par marche
  have hterme : ∀ n, SL n (fun s => if arrivee x s = y then β ^ n * ∫ U, Real.exp (β * actionU U) * (W m β U (visites x s) * perte (perteBoite β U) x s) ∂mesU N else 0)
      ≤ SL n fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) * (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s else 0 := by
    refine fun n => g8a_SL_mono n fun s _ => ?_
    split_ifs
    · obtain ⟨P, hP, hcard, h⟩ := g8a_entrees x s
      simp only [h]
      rw [← hcard, mul_assoc, mul_comm (poidsMoyen m β _)]
      exact mul_le_mul_of_nonneg_left (g8a_perte_moyenne hN hm hβ _ P hP) (pow_nonneg hβ0 n)
    · exact le_rfl
  have hsomme : Summable fun n => SL n fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) * (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s else 0 := by
    refine Summable.of_nonneg_of_le (fun n => g8a_SL_nonneg n fun s => ?_) (fun n => g8a_SL_mono n fun s _ => ?_) (g8a_masse hN hm hβ0 x y).1
    · split_ifs
      · exact mul_nonneg (mul_nonneg (pow_nonneg hβ0 n) (hf _)) (pow_nonneg hq0 _)
      · exact le_rfl
    · split_ifs
      · exact mul_le_of_le_one_right (mul_nonneg (pow_nonneg hβ0 n) (hf _)) (pow_le_one₀ hq0 hq1)
      · exact le_rfl
  exact hs.tsum_eq.symm.le.trans ((hs.summable.tsum_le_tsum hterme hsomme).trans (somme_finale hN hm hβ x y))

omit [∀ i, NeZero (N i)] hN in
theorem g8a_SL_inner {D : ℕ} (n : ℕ) (F : List (Pas D) → HH) (b : HH) : inner ℝ (SL n F) b = SL n fun s => inner ℝ (F s) b := by
  induction n generalizing F with
  | zero => rfl
  | succ n ih => exact (sum_inner _ _ _).trans (Finset.sum_congr rfl fun ℓ _ => ih fun s => F (ℓ :: s))

/-- L'inégalité (10) avec `c = c(·, U)` : `trois_mots` si le couple est bon, l'inégalité triangulaire sinon. -/
theorem g8a_trois_mots {β : ℝ} (hβ : 1 ≤ β) (U : ChampU N) (p : Site N) (a : HH) (ha : a.re = 0) :
    ‖∑ i, tourne (hol U p (mot p i)) a‖ ≤ 3 * perteBoite β U p * ‖a‖ := by
  obtain ⟨h0, h1⟩ := g8a_sB hβ (d + 2)
  by_cases hb : Bon (sB (d + 2) β) (hol U p (mot p 0) : HH) (hol U p (mot p 1) : HH)
  · have e : perteBoite β U p = 1 - sB (d + 2) β ^ 2 / 9 := by unfold perteBoite; exact ite_eq_left hb
    rw [Fin.sum_univ_three, hol_mot hN U p, e]
    exact trois_mots hN h0 h1 hb a ha
  · have e : perteBoite β U p = 1 := by unfold perteBoite; exact ite_eq_right hb
    have hn : ∀ g : SU2, ‖tourne g a‖ = ‖a‖ := fun g => by
      have hg : ‖(g : HH)‖ = 1 := CStarRing.norm_coe_unitary g
      rw [tourne, norm_mul, norm_mul, norm_star, hg, one_mul, mul_one]
    rw [e, mul_one]
    refine (norm_sum_le _ _).trans (le_of_eq ?_)
    rw [Fin.sum_univ_three, hn, hn, hn]
    ring

/-- Lemmes 6 et 8 bis réunis : toute somme sur les marches de `x` à `y`, de poids `β^{|s|} ŵ(v(s))` avec `|ŵ| ≤ W`, est majorée par `𝒦_{xy}(U)`. -/
theorem borne_ponctuelle {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (U : ChampU N) (x y : Site N)
    (w : (Site N → ℕ) → ℝ) (hw : ∀ r, |w r| ≤ W m β U r) (a b : HH) (ha : a.re = 0) (ha1 : ‖a‖ ≤ 1) (hb1 : ‖b‖ ≤ 1) :
    |∑' n, SL n fun s => if arrivee x s = y then β ^ n * inner ℝ (tourne (hol U x s) a) b * w (visites x s) else 0| ≤ noyauMarches m β x y U := by
  have hβ0 : 0 ≤ β := by linarith
  have hp := fun s : List (Pas (d + 2)) => (g8a_perte_marche hβ x s).2 U
  obtain ⟨-, hsomme, -⟩ := g8a_masse_facteur hN hm hβ0 U x y (g := fun s => perte (perteBoite β U) x s) (fun s => (hp s).1) fun s => (hp s).2
  have hterme : ∀ n, ‖SL n fun s => if arrivee x s = y then β ^ n * inner ℝ (tourne (hol U x s) a) b * w (visites x s) else 0‖
      ≤ SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * perte (perteBoite β U) x s else 0 := by
    intro n
    -- poids réel de la marche : il ne lit que l'arrivée et les visites
    let ω : List (Pas (d + 2)) → ℝ := fun s => if arrivee x s = y then β ^ n * w (visites x s) else 0
    have e : (SL n fun s => if arrivee x s = y then β ^ n * inner ℝ (tourne (hol U x s) a) b * w (visites x s) else 0)
        = inner ℝ (SL n fun s => ω s • tourne (hol U x s) a) b := by
      rw [g8a_SL_inner]
      refine g8a_SL_congr n fun s _ => ?_
      rw [real_inner_smul_left]
      simp only [ω]
      split_ifs
      · ring
      · rw [zero_mul]
    have h1 := moyenne_mots hN U (perteBoite β U) (fun p => (g8a_perte_bornes hβ U p).1) (g8a_trois_mots hN hβ U) x ω
      (fun s t _ h2 h3 => by simp only [ω, h2, h3]) n a ha
    rw [e]
    calc ‖(inner ℝ (SL n fun s => ω s • tourne (hol U x s) a) b : ℝ)‖
        ≤ ‖SL n fun s => ω s • tourne (hol U x s) a‖ * ‖b‖ := norm_inner_le_norm _ _
      _ ≤ ‖SL n fun s => ω s • tourne (hol U x s) a‖ := mul_le_of_le_one_right (norm_nonneg _) hb1
      _ ≤ ‖a‖ * SL n fun s => |ω s| * perte (perteBoite β U) x s := h1
      _ ≤ SL n fun s => |ω s| * perte (perteBoite β U) x s :=
          mul_le_of_le_one_left (g8a_SL_nonneg n fun s => mul_nonneg (abs_nonneg _) (hp s).1) ha1
      _ ≤ SL n fun s => if arrivee x s = y then β ^ n * W m β U (visites x s) * perte (perteBoite β U) x s else 0 := by
          refine g8a_SL_mono n fun s _ => ?_
          simp only [ω]
          split_ifs
          · rw [abs_mul, abs_of_nonneg (pow_nonneg hβ0 n)]
            exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hw _) (pow_nonneg hβ0 n)) (hp s).1
          · rw [abs_zero, zero_mul]
  exact tsum_of_norm_bounded hsomme.hasSum hterme

/-! ### Outils du lemme 11 : sommes sur toutes les marches, développement d'une source

Les sommes `∑' n, SL n F` sont lues comme des sommes sur le type de toutes les listes de pas : échanger deux telles sommes est alors `Summable.tsum_comm`.
`Î_r(Q)` désigne `I m β U r p (fun _ => 1) Q`, toutes les sources étant égales au quaternion 1. -/

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` est une somme finie sur les listes de longueur `n`. -/
theorem g8b_SL_somme {D : ℕ} (n : ℕ) (F : List (Pas D) → ℝ) : SL n F = ∑ v : Fin n → Pas D, F (List.ofFn v) := by
  induction n generalizing F with
  | zero => simp only [SL, List.ofFn_zero, Finset.univ_unique, Finset.sum_const, Finset.card_singleton, one_smul]
  | succ n ih =>
    calc SL (n + 1) F = ∑ ℓ : Pas D, ∑ v : Fin n → Pas D, F (ℓ :: List.ofFn v) := Finset.sum_congr rfl fun ℓ _ => ih fun s => F (ℓ :: s)
      _ = ∑ q : Pas D × (Fin n → Pas D), F (q.1 :: List.ofFn q.2) :=
          (Fintype.sum_prod_type (f := fun q : Pas D × (Fin n → Pas D) => F (q.1 :: List.ofFn q.2))).symm
      _ = ∑ v : Fin (n + 1) → Pas D, F (List.ofFn v) := Fintype.sum_equiv (Fin.consEquiv fun _ => Pas D) _ _ fun q => by
          rw [List.ofFn_succ]; rfl

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` ne lit que les listes de longueur `n`. -/
theorem g8b_SL_congr {D : ℕ} (n : ℕ) {F G : List (Pas D) → ℝ} (h : ∀ s, s.length = n → F s = G s) : SL n F = SL n G := by
  rw [g8b_SL_somme, g8b_SL_somme]
  exact Finset.sum_congr rfl fun v _ => h _ (List.length_ofFn)

omit [∀ i, NeZero (N i)] hN in
theorem g8b_SL_nonneg {D : ℕ} (n : ℕ) {F : List (Pas D) → ℝ} (h : ∀ s, 0 ≤ F s) : 0 ≤ SL n F := by
  rw [g8b_SL_somme]
  exact Finset.sum_nonneg fun v _ => h _

omit [∀ i, NeZero (N i)] hN in
/-- Une somme sur toutes les listes se range par longueur. -/
theorem g8b_somme_listes {D : ℕ} {F : List (Pas D) → ℝ} {S : ℝ} (h : HasSum F S) : HasSum (fun n => SL n F) S := by
  have h1 : HasSum (fun q : Σ n, Fin n → Pas D => F (List.ofFn q.2)) S := List.equivSigmaTuple.symm.hasSum_iff.2 h
  simp only [g8b_SL_somme]
  exact h1.sigma fun n => hasSum_fintype _

omit [∀ i, NeZero (N i)] hN in
/-- Pour des termes positifs, sommable par longueur suffit. -/
theorem g8b_sommable_listes {D : ℕ} {F : List (Pas D) → ℝ} (h0 : ∀ s, 0 ≤ F s) (h : Summable fun n => SL n F) : Summable F := by
  have h1 : Summable (fun q : Σ n, Fin n → Pas D => F (List.ofFn q.2)) := by
    refine (summable_sigma_of_nonneg fun q => h0 _).2 ⟨fun n => (hasSum_fintype _).summable, ?_⟩
    simpa only [g8b_SL_somme, tsum_fintype] using h
  exact List.equivSigmaTuple.symm.summable_iff.1 h1

omit [∀ i, NeZero (N i)] hN in
theorem g8b_tourne_norme (g : SU2) (b : HH) : ‖tourne g b‖ = ‖b‖ := by
  have hg : ‖(g : HH)‖ = 1 := CStarRing.norm_of_mem_unitary g.2
  rw [tourne, norm_mul, norm_mul, norm_star, hg, one_mul, mul_one]

omit [∀ i, NeZero (N i)] hN in
/-- Tous les transports fixent le scalaire 1. -/
theorem g8b_tourne_un (g : SU2) : tourne g 1 = 1 := by
  rw [tourne, mul_one, Unitary.coe_star_mul_self]

omit [∀ i, NeZero (N i)] hN in
/-- Un transport garde la partie réelle. -/
theorem g8b_tourne_re (g : SU2) (b : HH) : inner ℝ (tourne g b) (1 : HH) = b.re := by
  have h : (g : HH) * star (g : HH) = 1 := Unitary.coe_mul_star_self g
  have hre : ∀ p q : HH, (p * q).re = (q * p).re := fun p q => by rw [Quaternion.re_mul, Quaternion.re_mul]; ring
  rw [Quaternion.inner_def, star_one, mul_one, tourne, mul_assoc, hre, mul_assoc, h, mul_one]

/-- Coefficient de la marche `s` dans (8) : `1_{x·s = y} β^{|s|} ⟨b^s, c⟩`. -/
def g8b_coef (β : ℝ) (U : ChampU N) (x y : Site N) (b c : HH) (s : List (Pas (d + 2))) : ℝ :=
  if arrivee x s = y then β ^ s.length * inner ℝ (tourne (hol U x s) b) c else 0

omit [∀ i, NeZero (N i)] hN in
theorem g8b_coef_un (β : ℝ) (U : ChampU N) (x y : Site N) (s : List (Pas (d + 2))) :
    g8b_coef β U x y 1 1 s = if arrivee x s = y then β ^ s.length else 0 := by
  unfold g8b_coef
  rw [g8b_tourne_un, real_inner_self_eq_norm_sq, norm_one, one_pow, mul_one]

omit [∀ i, NeZero (N i)] hN in
theorem g8b_coef_nonneg {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (x y : Site N) (s : List (Pas (d + 2))) : 0 ≤ g8b_coef β U x y 1 1 s := by
  rw [g8b_coef_un]
  split_ifs
  · exact pow_nonneg hβ _
  · exact le_rfl

omit [∀ i, NeZero (N i)] hN in
theorem g8b_coef_borne {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (x y : Site N) {b c : HH} (hb : ‖b‖ ≤ 1) (hc : ‖c‖ ≤ 1) (s : List (Pas (d + 2))) :
    |g8b_coef β U x y b c s| ≤ g8b_coef β U x y 1 1 s := by
  rw [g8b_coef_un]
  unfold g8b_coef
  split_ifs
  · rw [abs_mul, abs_of_nonneg (pow_nonneg hβ _)]
    refine mul_le_of_le_one_right (pow_nonneg hβ _) ((abs_real_inner_le_norm _ _).trans ?_)
    rw [g8b_tourne_norme]
    exact (mul_le_of_le_one_left (norm_nonneg _) hb).trans hc
  · rw [abs_zero]

omit [∀ i, NeZero (N i)] hN in
/-- Une source vectorielle ne s'apparie pas à une source scalaire. -/
theorem g8b_coef_scalaire (β : ℝ) (U : ChampU N) (x y : Site N) {b : HH} (hb : b.re = 0) (s : List (Pas (d + 2))) : g8b_coef β U x y b 1 s = 0 := by
  unfold g8b_coef
  rw [g8b_tourne_re, hb, mul_zero, ite_self]

omit [∀ i, NeZero (N i)] hN in
/-- Passage entre les énoncés (`β ^ n` sous `SL n`) et les sommes sur les listes. -/
theorem g8b_SL_coef (β : ℝ) (U : ChampU N) (x y : Site N) (b c : HH) (n : ℕ) (f : List (Pas (d + 2)) → ℝ) :
    (SL n fun s => if arrivee x s = y then β ^ n * inner ℝ (tourne (hol U x s) b) c * f s else 0) = SL n fun s => g8b_coef β U x y b c s * f s :=
  g8b_SL_congr n fun s hs => by
    unfold g8b_coef
    rw [hs, ite_mul, zero_mul]

omit hN in
theorem g8b_I_vide {ι : Type*} (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (p : ι → Site N) (a : ι → HH) :
    I m β U r p a ∅ = W m β U r := by
  simp only [I, W, Finset.prod_empty, one_mul]

omit hN in
/-- Isoler une source. -/
theorem g8b_extraire {ι : Type*} [DecidableEq ι] (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (p : ι → Site N) (a : ι → HH)
    {Q : Finset ι} {o : ι} (ho : o ∈ Q) : I m β U r p a Q = I1 m β U r (p o) (a o) p a (Q.erase o) := by
  unfold I I1
  refine integral_congr_ae (ae_of_all _ fun φ => ?_)
  show (∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)) * _ = inner ℝ (a o) (φ (p o) : HH) * (∏ α ∈ Q.erase o, inner ℝ (a α) (φ (p α) : HH)) * _
  rw [Finset.mul_prod_erase Q (fun α => (inner ℝ (a α) (φ (p α) : HH) : ℝ)) ho]

/-- `developpement` pour une source de `Q`, avec les coefficients `g8b_coef`. -/
theorem g8b_hasSum {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {a : ι → HH} (ha : ∀ α, ‖a α‖ ≤ 1) {Q : Finset ι} {o : ι} (ho : o ∈ Q) (r : Site N → ℕ) :
    HasSum (fun n => ∑ α ∈ Q.erase o, SL n fun s => g8b_coef β U (p o) (p α) (a o) (a α) s * I m β U (r + visites (p o) s) p a ((Q.erase o).erase α))
      (I m β U r p a Q) := by
  have h := developpement hm (fun i => le_trans (by norm_num) (hN i)) hβ U p a ha r (p o) (a o) (ha o) (Q.erase o)
  rw [← g8b_extraire m β U r p a ho] at h
  simpa only [g8b_SL_coef] using h

/-- `Î_r(Q) ≥ 0`. -/
theorem g8b_chap_nonneg {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    (Q : Finset ι) : ∀ r : Site N → ℕ, 0 ≤ I m β U r p (fun _ => 1) Q := by
  induction Q using Finset.strongInductionOn with
  | _ Q ih =>
    intro r
    rcases Q.eq_empty_or_nonempty with rfl | ⟨o, ho⟩
    · rw [g8b_I_vide]
      exact integral_nonneg fun _ => (Real.exp_pos _).le
    · refine HasSum.nonneg (fun n => Finset.sum_nonneg fun α _ => g8b_SL_nonneg n fun s => ?_) (g8b_hasSum hN hm hβ U p (fun _ => norm_one.le) ho r)
      exact mul_nonneg (g8b_coef_nonneg hβ U _ _ s) (ih _ ((Finset.erase_subset _ _).trans_ssubset (Finset.erase_ssubset ho)) _)

/-- (8) pour les sources scalaires : termes positifs, chaque somme sur les marches converge. -/
theorem g8b_chap_dev {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {Q : Finset ι} {o : ι} (ho : o ∈ Q) (r : Site N → ℕ) :
    (∀ α ∈ Q.erase o, Summable fun s => g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α)) ∧
      ∑ α ∈ Q.erase o, ∑' s, g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α)
        = I m β U r p (fun _ => 1) Q := by
  have h := g8b_hasSum hN hm hβ U p (a := fun _ => 1) (fun _ => norm_one.le) ho r
  have h0 : ∀ α s, 0 ≤ g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) := fun α s =>
    mul_nonneg (g8b_coef_nonneg hβ U _ _ s) (g8b_chap_nonneg hN hm hβ U p _ _)
  have hs : ∀ α ∈ Q.erase o, Summable fun s => g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) :=
    fun α hα => g8b_sommable_listes (h0 α) (Summable.of_nonneg_of_le (fun n => g8b_SL_nonneg n (h0 α))
      (fun n => Finset.single_le_sum (f := fun α => SL n fun s => g8b_coef β U (p o) (p α) 1 1 s
        * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α)) (fun α _ => g8b_SL_nonneg n (h0 α)) hα) h.summable)
  exact ⟨hs, (hasSum_sum fun α hα => g8b_somme_listes (hs α hα).hasSum).unique h⟩

/-- Un seul terme de `g8b_chap_dev`. -/
theorem g8b_chap_terme {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {Q : Finset ι} {o α : ι} (ho : o ∈ Q) (hα : α ∈ Q.erase o) (r : Site N → ℕ) :
    ∑' s, g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) ≤ I m β U r p (fun _ => 1) Q := by
  rw [← (g8b_chap_dev hN hm hβ U p ho r).2]
  exact Finset.single_le_sum (f := fun α => ∑' s, g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α))
    (fun α _ => tsum_nonneg fun s => mul_nonneg (g8b_coef_nonneg hβ U _ _ s) (g8b_chap_nonneg hN hm hβ U p _ _)) hα

/-- `|I_r(Q)| ≤ Î_r(Q)`. -/
theorem g8b_I_borne {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {a : ι → HH} (ha : ∀ α, ‖a α‖ ≤ 1) (Q : Finset ι) : ∀ r : Site N → ℕ, |I m β U r p a Q| ≤ I m β U r p (fun _ => 1) Q := by
  induction Q using Finset.strongInductionOn with
  | _ Q ih =>
    intro r
    rcases Q.eq_empty_or_nonempty with rfl | ⟨o, ho⟩
    · rw [g8b_I_vide, g8b_I_vide]
      exact (abs_of_nonneg (integral_nonneg fun _ => (Real.exp_pos _).le)).le
    · refine (g8b_hasSum hN hm hβ U p ha ho r).norm_le_of_bounded (g8b_hasSum hN hm hβ U p (a := fun _ => 1) (fun _ => norm_one.le) ho r) fun n => ?_
      refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun α _ => ?_)
      rw [g8b_SL_somme, g8b_SL_somme]
      refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun v _ => ?_)
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (g8b_coef_borne hβ U _ _ (ha o) (ha α) _) (ih _ ((Finset.erase_subset _ _).trans_ssubset (Finset.erase_ssubset ho)) _)
        (abs_nonneg _) (g8b_coef_nonneg hβ U _ _ _)

/-- Un poids `f` dominé par `Î_r(Q ∖ {o, α})` donne une somme absolument convergente sur les marches de `p o` à `p α`. -/
theorem g8b_sommable {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {Q : Finset ι} {o α : ι} (ho : o ∈ Q) (hα : α ∈ Q.erase o) {b c : HH} (hb : ‖b‖ ≤ 1) (hc : ‖c‖ ≤ 1) {f : (Site N → ℕ) → ℝ}
    (hf : ∀ r, |f r| ≤ I m β U r p (fun _ => 1) ((Q.erase o).erase α)) (r : Site N → ℕ) :
    (Summable fun s => g8b_coef β U (p o) (p α) b c s * f (r + visites (p o) s)) ∧
      |∑' s, g8b_coef β U (p o) (p α) b c s * f (r + visites (p o) s)|
        ≤ ∑' s, g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) := by
  have h1 := (g8b_chap_dev hN hm hβ U p ho r).1 α hα
  have h2 : ∀ s, ‖g8b_coef β U (p o) (p α) b c s * f (r + visites (p o) s)‖
      ≤ g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) := fun s => by
    rw [Real.norm_eq_abs, abs_mul]
    exact mul_le_mul (g8b_coef_borne hβ U _ _ hb hc s) (hf _) (abs_nonneg _) (g8b_coef_nonneg hβ U _ _ s)
  exact ⟨Summable.of_norm_bounded h1 h2, tsum_of_norm_bounded h1.hasSum h2⟩

/-- **Développement (8) d'une source `o` de `Q`**, sommes lues sur les listes. -/
theorem g8b_dev {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {a : ι → HH} (ha : ∀ α, ‖a α‖ ≤ 1) {Q : Finset ι} {o : ι} (ho : o ∈ Q) (r : Site N → ℕ) :
    I m β U r p a Q = ∑ α ∈ Q.erase o, ∑' s, g8b_coef β U (p o) (p α) (a o) (a α) s * I m β U (r + visites (p o) s) p a ((Q.erase o).erase α) :=
  (g8b_hasSum hN hm hβ U p ha ho r).unique (hasSum_sum fun α hα => g8b_somme_listes
    (g8b_sommable hN hm hβ U p ho hα (ha o) (ha α) (fun r => g8b_I_borne hN hm hβ U p ha _ r) r).1.hasSum)

/-- Convergence absolue de la somme double : marches de `p o` à `p α`, puis de `p γ` à `p γ'`. C'est `g8b_chap_dev` deux fois. -/
theorem g8b_double {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {Q : Finset ι} {o α γ γ' : ι} (ho : o ∈ Q) (hα : α ∈ Q.erase o) (hγ : γ ∈ (Q.erase o).erase α) (hγ' : γ' ∈ ((Q.erase o).erase α).erase γ)
    {b c b' c' : HH} (hb : ‖b‖ ≤ 1) (hc : ‖c‖ ≤ 1) (hb' : ‖b'‖ ≤ 1) (hc' : ‖c'‖ ≤ 1) {f : (Site N → ℕ) → ℝ}
    (hf : ∀ r, |f r| ≤ I m β U r p (fun _ => 1) ((((Q.erase o).erase α).erase γ).erase γ')) (r : Site N → ℕ) :
    Summable (Function.uncurry fun s t : List (Pas (d + 2)) => g8b_coef β U (p o) (p α) b c s *
      (g8b_coef β U (p γ) (p γ') b' c' t * f (r + visites (p o) s + visites (p γ) t))) := by
  have h1 : ∀ s, 0 ≤ g8b_coef β U (p o) (p α) 1 1 s := g8b_coef_nonneg hβ U _ _
  have h2 : ∀ t, 0 ≤ g8b_coef β U (p γ) (p γ') 1 1 t := g8b_coef_nonneg hβ U _ _
  -- majorant : mêmes marches, sources scalaires
  let J : (Site N → ℕ) → ℝ := fun r => I m β U r p (fun _ => 1) ((((Q.erase o).erase α).erase γ).erase γ')
  have hJ0 : ∀ r, 0 ≤ J r := fun r => g8b_chap_nonneg hN hm hβ U p _ r
  let H : List (Pas (d + 2)) → List (Pas (d + 2)) → ℝ := fun s t =>
    g8b_coef β U (p o) (p α) 1 1 s * (g8b_coef β U (p γ) (p γ') 1 1 t * J (r + visites (p o) s + visites (p γ) t))
  have hH0 : ∀ s t, 0 ≤ H s t := fun s t => mul_nonneg (h1 s) (mul_nonneg (h2 t) (hJ0 _))
  have hH1 : ∀ s, Summable (H s) := fun s => ((g8b_chap_dev hN hm hβ U p hγ (r + visites (p o) s)).1 γ' hγ').mul_left _
  have hH2 : ∀ s, ∑' t, H s t ≤ g8b_coef β U (p o) (p α) 1 1 s * I m β U (r + visites (p o) s) p (fun _ => 1) ((Q.erase o).erase α) := fun s =>
    tsum_mul_left.trans_le (mul_le_mul_of_nonneg_left (g8b_chap_terme hN hm hβ U p hγ hγ' (r + visites (p o) s)) (h1 s))
  have hH : Summable (Function.uncurry H) :=
    (summable_prod_of_nonneg fun q => hH0 q.1 q.2).2 ⟨hH1,
      Summable.of_nonneg_of_le (fun s => tsum_nonneg (hH0 s)) hH2 ((g8b_chap_dev hN hm hβ U p ho r).1 α hα)⟩
  refine Summable.of_norm_bounded hH fun q => ?_
  obtain ⟨s, t⟩ := q
  show ‖g8b_coef β U (p o) (p α) b c s * (g8b_coef β U (p γ) (p γ') b' c' t * f (r + visites (p o) s + visites (p γ) t))‖ ≤ H s t
  rw [Real.norm_eq_abs, abs_mul, abs_mul]
  exact mul_le_mul (g8b_coef_borne hβ U _ _ hb hc _) (mul_le_mul (g8b_coef_borne hβ U _ _ hb' hc' _) (hf _) (abs_nonneg _) (h2 _))
    (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (h1 _)

/-- **Lemme 11**, sommes lues sur les listes et sources bornées partout par 1. Récurrence forte sur `|vA|` : on développe une source `o ∈ vA`.
Appariée à `γ' ∈ vB`, elle donne directement le terme `(o, γ')` ; appariée à `α ∈ vA`, il reste `|vA| - 2` sources vectorielles de ce côté, encore un nombre impair,
et l'hypothèse de récurrence s'applique à `Q ∖ {o, α}`. La parité côté `vB` ne sert pas. -/
theorem g8b_recurrence {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N) (p : ι → Site N)
    {a : ι → HH} (ha : ∀ α, ‖a α‖ ≤ 1) (vB : Finset ι) (k : ℕ) :
    ∀ Q vA : Finset ι, vA.card = k → Odd k → Disjoint vA vB → vA ⊆ Q → vB ⊆ Q → (∀ α ∈ vA, (a α).re = 0) →
      (∀ α ∈ Q, α ∉ vA → α ∉ vB → a α = 1) →
      ∃ w : ι → ι → (Site N → ℕ) → ℝ,
        (∀ γ ∈ vA, ∀ γ' ∈ vB, ∀ r, |w γ γ' r| ≤ I m β U r p (fun _ => 1) ((Q.erase γ).erase γ')) ∧
        ∀ r, I m β U r p a Q = ∑ γ ∈ vA, ∑ γ' ∈ vB, ∑' s, g8b_coef β U (p γ) (p γ') (a γ) (a γ') s * w γ γ' (r + visites (p γ) s) := by
  induction k using Nat.strong_induction_on with
  | _ k ih =>
  intro Q vA hk hodd hAB hAQ hBQ hvec hsca
  obtain ⟨o, ho⟩ : vA.Nonempty := Finset.card_pos.1 (by rw [hk]; exact hodd.pos)
  have hoQ : o ∈ Q := hAQ ho
  have hoB : o ∉ vB := Finset.disjoint_left.1 hAB ho
  have hBne : ∀ γ ∈ vA, ∀ γ' ∈ vB, γ' ≠ γ := fun γ h γ' h' e => Finset.disjoint_left.1 hAB h (e ▸ h')
  -- hypothèse de récurrence, pour chaque partenaire `α` de `o` dans `vA`
  have hrec : ∀ α, ∃ w : ι → ι → (Site N → ℕ) → ℝ, α ∈ vA.erase o →
      (∀ γ ∈ (vA.erase o).erase α, ∀ γ' ∈ vB, ∀ r, |w γ γ' r| ≤ I m β U r p (fun _ => 1) ((((Q.erase o).erase α).erase γ).erase γ')) ∧
      ∀ r, I m β U r p a ((Q.erase o).erase α)
        = ∑ γ ∈ (vA.erase o).erase α, ∑ γ' ∈ vB, ∑' s, g8b_coef β U (p γ) (p γ') (a γ) (a γ') s * w γ γ' (r + visites (p γ) s) := by
    intro α
    by_cases hα : α ∈ vA.erase o
    · have hαA : α ∈ vA := Finset.mem_of_mem_erase hα
      have hc1 : (vA.erase o).card = k - 1 := by rw [Finset.card_erase_of_mem ho, hk]
      have hc2 : ((vA.erase o).erase α).card = k - 1 - 1 := by rw [Finset.card_erase_of_mem hα, hc1]
      have hc3 : 0 < k - 1 := hc1 ▸ Finset.card_pos.2 ⟨α, hα⟩
      obtain ⟨w, hw⟩ := ih (k - 1 - 1) (by omega) ((Q.erase o).erase α) ((vA.erase o).erase α) hc2
        (by obtain ⟨j, hj⟩ := hodd; exact ⟨j - 1, by omega⟩)
        (hAB.mono_left ((Finset.erase_subset _ _).trans (Finset.erase_subset _ _)))
        (Finset.erase_subset_erase _ (Finset.erase_subset_erase _ hAQ))
        (Finset.subset_erase.2 ⟨Finset.subset_erase.2 ⟨hBQ, hoB⟩, Finset.disjoint_left.1 hAB hαA⟩)
        (fun γ hγ => hvec γ (Finset.mem_of_mem_erase (Finset.mem_of_mem_erase hγ)))
        (fun γ hγ hγA hγB => by
          obtain ⟨h1, h2⟩ := Finset.mem_erase.1 hγ
          obtain ⟨h3, h4⟩ := Finset.mem_erase.1 h2
          exact hsca γ h4 (fun h => hγA (Finset.mem_erase.2 ⟨h1, Finset.mem_erase.2 ⟨h3, h⟩⟩)) hγB)
      exact ⟨w, fun _ => hw⟩
    · exact ⟨fun _ _ _ => 0, fun h => absurd h hα⟩
  choose w hw using hrec
  -- le terme d'un couple de marches : de `o` à `α`, puis de `γ` à `γ'`
  let c : ι → ι → List (Pas (d + 2)) → ℝ := fun α α' => g8b_coef β U (p α) (p α') (a α) (a α')
  let w' : ι → ι → (Site N → ℕ) → ℝ := fun γ γ' r => if γ = o then I m β U r p a ((Q.erase o).erase γ') else
    ∑ α ∈ (vA.erase o).erase γ, ∑' s, c o α s * w α γ γ' (r + visites (p o) s)
  have hmem : ∀ γ ∈ vA.erase o, ∀ α ∈ (vA.erase o).erase γ, ∀ γ' ∈ vB, α ∈ Q.erase o ∧ γ ∈ (Q.erase o).erase α ∧ γ' ∈ ((Q.erase o).erase α).erase γ ∧
      α ∈ vA.erase o ∧ γ ∈ (vA.erase o).erase α := by
    intro γ hγ α hα γ' hγ'
    obtain ⟨h1, h2⟩ := Finset.mem_erase.1 hα
    obtain ⟨h3, h4⟩ := Finset.mem_erase.1 h2
    obtain ⟨h5, h6⟩ := Finset.mem_erase.1 hγ
    exact ⟨Finset.mem_erase.2 ⟨h3, hAQ h4⟩, Finset.mem_erase.2 ⟨h1.symm, Finset.mem_erase.2 ⟨h5, hAQ h6⟩⟩,
      Finset.mem_erase.2 ⟨hBne γ h6 γ' hγ', Finset.mem_erase.2 ⟨hBne α h4 γ' hγ', Finset.mem_erase.2 ⟨hBne o ho γ' hγ', hBQ hγ'⟩⟩⟩,
      h2, Finset.mem_erase.2 ⟨h1.symm, hγ⟩⟩
  refine ⟨w', fun γ hγ γ' hγ' r => ?_, fun r => ?_⟩
  · -- la borne par `Î`
    by_cases hγo : γ = o
    · subst hγo
      simp only [w', ite_true]
      exact g8b_I_borne hN hm hβ U p ha _ r
    · have hγ1 : γ ∈ vA.erase o := Finset.mem_erase.2 ⟨hγo, hγ⟩
      have hoR : o ∈ (Q.erase γ).erase γ' := Finset.mem_erase.2 ⟨(hBne o ho γ' hγ').symm, Finset.mem_erase.2 ⟨Ne.symm hγo, hoQ⟩⟩
      have hR : ∀ α, (((Q.erase o).erase α).erase γ).erase γ' = (((Q.erase γ).erase γ').erase o).erase α := fun α => by
        ext z; simp only [Finset.mem_erase]; tauto
      simp only [w', hγo, ite_false]
      rw [← (g8b_chap_dev hN hm hβ U p hoR r).2]
      calc |∑ α ∈ (vA.erase o).erase γ, ∑' s, c o α s * w α γ γ' (r + visites (p o) s)|
          ≤ ∑ α ∈ (vA.erase o).erase γ, |∑' s, c o α s * w α γ γ' (r + visites (p o) s)| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ α ∈ (vA.erase o).erase γ, ∑' s, g8b_coef β U (p o) (p α) 1 1 s
              * I m β U (r + visites (p o) s) p (fun _ => 1) ((((Q.erase γ).erase γ').erase o).erase α) := by
            refine Finset.sum_le_sum fun α hα => ?_
            obtain ⟨-, -, -, h4, h5⟩ := hmem γ hγ1 α hα γ' hγ'
            have hαR : α ∈ ((Q.erase γ).erase γ').erase o := by
              obtain ⟨h6, h7⟩ := Finset.mem_erase.1 hα
              obtain ⟨h8, h9⟩ := Finset.mem_erase.1 h7
              exact Finset.mem_erase.2 ⟨h8, Finset.mem_erase.2 ⟨(hBne α h9 γ' hγ').symm, Finset.mem_erase.2 ⟨h6, hAQ h9⟩⟩⟩
            exact (g8b_sommable hN hm hβ U p hoR hαR (ha o) (ha α) (fun r => hR α ▸ (hw α h4).1 γ h5 γ' hγ' r) r).2
        _ ≤ _ := by
            refine Finset.sum_le_sum_of_subset_of_nonneg (fun α hα => ?_) fun α _ _ => tsum_nonneg fun s =>
              mul_nonneg (g8b_coef_nonneg hβ U _ _ s) (g8b_chap_nonneg hN hm hβ U p _ _)
            obtain ⟨h6, h7⟩ := Finset.mem_erase.1 hα
            obtain ⟨h8, h9⟩ := Finset.mem_erase.1 h7
            exact Finset.mem_erase.2 ⟨h8, Finset.mem_erase.2 ⟨(hBne α h9 γ' hγ').symm, Finset.mem_erase.2 ⟨h6, hAQ h9⟩⟩⟩
  · -- l'identité
    let F : ι → ℝ := fun α => ∑' s, c o α s * I m β U (r + visites (p o) s) p a ((Q.erase o).erase α)
    let G : ι → ι → ι → List (Pas (d + 2)) → List (Pas (d + 2)) → ℝ := fun α γ γ' s t =>
      c o α s * (c γ γ' t * w α γ γ' (r + visites (p o) s + visites (p γ) t))
    have hG : ∀ γ ∈ vA.erase o, ∀ α ∈ (vA.erase o).erase γ, ∀ γ' ∈ vB, Summable (Function.uncurry (G α γ γ')) := by
      intro γ hγ α hα γ' hγ'
      obtain ⟨h1, h2, h3, h4, h5⟩ := hmem γ hγ α hα γ' hγ'
      exact g8b_double hN hm hβ U p hoQ h1 h2 h3 (ha o) (ha α) (ha γ) (ha γ') ((hw α h4).1 γ h5 γ' hγ') r
    -- (8), sans les partenaires scalaires
    have hdev : I m β U r p a Q = ∑ α ∈ vA.erase o, F α + ∑ α ∈ vB, F α := by
      have hdisj : Disjoint (vA.erase o) vB := hAB.mono_left (Finset.erase_subset _ _)
      rw [← Finset.sum_union hdisj, g8b_dev hN hm hβ U p ha hoQ r]
      refine (Finset.sum_subset (Finset.union_subset (Finset.erase_subset_erase _ hAQ) (Finset.subset_erase.2 ⟨hBQ, hoB⟩)) fun α hα hα' => ?_).symm
      obtain ⟨h1, h2⟩ := Finset.mem_erase.1 hα
      have h3 : a α = 1 := hsca α h2 (fun h => hα' (Finset.mem_union_left _ (Finset.mem_erase.2 ⟨h1, h⟩))) fun h => hα' (Finset.mem_union_right _ h)
      simp only [h3, g8b_coef_scalaire β U _ _ (hvec o ho), zero_mul, tsum_zero]
    -- partenaires dans `vA` : hypothèse de récurrence, puis échange des deux marches
    have hF : ∀ α ∈ vA.erase o, F α = ∑ γ ∈ (vA.erase o).erase α, ∑ γ' ∈ vB, ∑' s, ∑' t, G α γ γ' s t := by
      intro α hα
      have hsw : ∀ γ ∈ (vA.erase o).erase α, α ∈ (vA.erase o).erase γ ∧ γ ∈ vA.erase o := fun γ hγ =>
        ⟨Finset.mem_erase.2 ⟨(Finset.ne_of_mem_erase hγ).symm, hα⟩, Finset.mem_of_mem_erase hγ⟩
      have hs : ∀ γ ∈ (vA.erase o).erase α, ∀ γ' ∈ vB, Summable fun s => ∑' t, G α γ γ' s t := fun γ hγ γ' hγ' =>
        (hG γ (hsw γ hγ).2 α (hsw γ hγ).1 γ' hγ').prod
      calc F α = ∑' s, ∑ γ ∈ (vA.erase o).erase α, ∑ γ' ∈ vB, ∑' t, G α γ γ' s t := by
            refine tsum_congr fun s => ?_
            rw [(hw α hα).2, Finset.mul_sum]
            refine Finset.sum_congr rfl fun γ _ => ?_
            rw [Finset.mul_sum]
            exact Finset.sum_congr rfl fun γ' _ => tsum_mul_left.symm
        _ = ∑ γ ∈ (vA.erase o).erase α, ∑' s, ∑ γ' ∈ vB, ∑' t, G α γ γ' s t :=
            Summable.tsum_finsetSum fun γ hγ => summable_sum fun γ' hγ' => hs γ hγ γ' hγ'
        _ = _ := Finset.sum_congr rfl fun γ hγ => Summable.tsum_finsetSum fun γ' hγ' => hs γ hγ γ' hγ'
    have hw1 : ∀ γ ∈ vA.erase o, ∀ γ' ∈ vB, ∑' t, c γ γ' t * w' γ γ' (r + visites (p γ) t)
        = ∑ α ∈ (vA.erase o).erase γ, ∑' s, ∑' t, G α γ γ' s t := by
      intro γ hγ γ' hγ'
      have hγo : γ ≠ o := Finset.ne_of_mem_erase hγ
      have hG' : ∀ α ∈ (vA.erase o).erase γ, Summable (Function.uncurry fun t s => G α γ γ' s t) := fun α hα => (hG γ hγ α hα γ' hγ').prod_symm
      calc ∑' t, c γ γ' t * w' γ γ' (r + visites (p γ) t) = ∑' t, ∑ α ∈ (vA.erase o).erase γ, ∑' s, G α γ γ' s t := by
            refine tsum_congr fun t => ?_
            simp only [w', hγo, ite_false]
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun α _ => ?_
            rw [← tsum_mul_left]
            refine tsum_congr fun s => ?_
            show c γ γ' t * (c o α s * w α γ γ' (r + visites (p γ) t + visites (p o) s)) = c o α s * (c γ γ' t * w α γ γ' (r + visites (p o) s + visites (p γ) t))
            rw [add_right_comm, mul_left_comm]
        _ = ∑ α ∈ (vA.erase o).erase γ, ∑' t, ∑' s, G α γ γ' s t := Summable.tsum_finsetSum fun α hα => (hG' α hα).prod
        _ = _ := Finset.sum_congr rfl fun α hα => (hG γ hγ α hα γ' hγ').tsum_comm
    have hw2 : ∀ γ' ∈ vB, ∑' t, c o γ' t * w' o γ' (r + visites (p o) t) = F γ' := fun γ' _ => by
      simp only [w', ite_true, F]
    show I m β U r p a Q = ∑ γ ∈ vA, ∑ γ' ∈ vB, ∑' t, c γ γ' t * w' γ γ' (r + visites (p γ) t)
    rw [hdev, ← Finset.add_sum_erase vA _ ho, Finset.sum_congr rfl hw2, add_comm, Finset.sum_congr rfl hF]
    congr 1
    calc ∑ α ∈ vA.erase o, ∑ γ ∈ (vA.erase o).erase α, ∑ γ' ∈ vB, ∑' s, ∑' t, G α γ γ' s t
        = ∑ γ ∈ vA.erase o, ∑ α ∈ (vA.erase o).erase γ, ∑ γ' ∈ vB, ∑' s, ∑' t, G α γ γ' s t :=
          Finset.sum_comm' fun α γ => ⟨fun h => ⟨Finset.mem_erase.2 ⟨(Finset.ne_of_mem_erase h.2).symm, h.1⟩, Finset.mem_of_mem_erase h.2⟩,
            fun h => ⟨Finset.mem_of_mem_erase h.1, Finset.mem_erase.2 ⟨(Finset.ne_of_mem_erase h.1).symm, h.2⟩⟩⟩
      _ = ∑ γ ∈ vA.erase o, ∑ γ' ∈ vB, ∑ α ∈ (vA.erase o).erase γ, ∑' s, ∑' t, G α γ γ' s t :=
          Finset.sum_congr rfl fun γ _ => Finset.sum_comm
      _ = _ := Finset.sum_congr rfl fun γ hγ => Finset.sum_congr rfl fun γ' hγ' => (hw1 γ hγ γ' hγ').symm

/-- **Lemme 11**, équation (15). `vA`, `vB` : sources vectorielles côté `A`, côté `B`. Récurrence sur `Q.card` ; garder dans l'énoncé la borne par `Î`
(`I` avec tous les vecteurs égaux à 1), sinon le préfacteur devient `(q-1)!!`. -/
theorem appariement {ι : Type*} [DecidableEq ι] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N)
    (p : ι → Site N) (a : ι → HH) (Q vA vB : Finset ι) (hAB : Disjoint vA vB) (hv : vA ∪ vB ⊆ Q)
    (hvec : ∀ α ∈ vA ∪ vB, (a α).re = 0 ∧ ‖a α‖ = 1) (hsca : ∀ α ∈ Q \ (vA ∪ vB), a α = 1) (hA : Odd vA.card) (hB : Odd vB.card) :
    ∃ w : ι → ι → (Site N → ℕ) → ℝ,
      (∀ α ∈ vA, ∀ α' ∈ vB, ∀ r, |w α α' r| ≤ I m β U r p (fun _ => 1) ((Q.erase α).erase α')) ∧
      ∀ r, I m β U r p a Q = ∑ α ∈ vA, ∑ α' ∈ vB, ∑' n, SL n fun s =>
        if arrivee (p α) s = p α' then β ^ n * inner ℝ (tourne (hol U (p α) s) (a α)) (a α') * w α α' (r + visites (p α) s) else 0 := by
  -- la parité côté `B` ne sert pas à l'identité (si `|vB|` est pair, les deux membres sont nuls)
  have _ := hB
  -- hors de `Q` les vecteurs ne comptent pas : on les remplace par 1, pour avoir `‖a' α‖ ≤ 1` partout
  let a' : ι → HH := fun α => if α ∈ Q then a α else 1
  have haQ : ∀ α ∈ Q, a' α = a α := fun α h => ite_eq_left h
  have hAQ : vA ⊆ Q := Finset.subset_union_left.trans hv
  have hBQ : vB ⊆ Q := Finset.subset_union_right.trans hv
  have ha' : ∀ α, ‖a' α‖ ≤ 1 := by
    intro α
    by_cases h : α ∈ Q
    · rw [haQ α h]
      by_cases h' : α ∈ vA ∪ vB
      · exact (hvec α h').2.le
      · rw [hsca α (Finset.mem_sdiff.2 ⟨h, h'⟩)]
        exact norm_one.le
    · rw [show a' α = 1 from ite_eq_right h]
      exact norm_one.le
  obtain ⟨w, hw1, hw2⟩ := g8b_recurrence hN hm hβ U p ha' vB vA.card Q vA rfl hA hAB hAQ hBQ
    (fun α h => by rw [haQ α (hAQ h)]; exact (hvec α (Finset.mem_union_left _ h)).1)
    (fun α h h1 h2 => by rw [haQ α h]; exact hsca α (Finset.mem_sdiff.2 ⟨h, fun h' => (Finset.mem_union.1 h').elim h1 h2⟩))
  refine ⟨w, hw1, fun r => ?_⟩
  have hI : I m β U r p a Q = I m β U r p a' Q := by
    unfold I
    refine integral_congr_ae (ae_of_all _ fun φ => ?_)
    have e : ∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH) = ∏ α ∈ Q, inner ℝ (a' α) (φ (p α) : HH) := Finset.prod_congr rfl fun α h => by rw [haQ α h]
    show (∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)) * _ = (∏ α ∈ Q, inner ℝ (a' α) (φ (p α) : HH)) * _
    rw [e]
  rw [hI, hw2 r]
  refine Finset.sum_congr rfl fun α hα => Finset.sum_congr rfl fun α' hα' => ?_
  have hα'' : α' ∈ Q.erase α := Finset.mem_erase.2 ⟨fun e => Finset.disjoint_left.1 hAB hα (e ▸ hα'), hBQ hα'⟩
  rw [haQ α (hAQ hα), haQ α' (hBQ hα')]
  have hs := (g8b_sommable hN hm hβ U p (hAQ hα) hα'' (hvec α (Finset.mem_union_left _ hα)).2.le (hvec α' (Finset.mem_union_right _ hα')).2.le
    (hw1 α hα α' hα') r).1
  simp only [g8b_SL_coef]
  exact (g8b_somme_listes hs.hasSum).tsum_eq.symm

end Geometrie

end Ecran
