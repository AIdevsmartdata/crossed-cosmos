/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The torus as a pile of slices along any axis; invariance under the reflection through a plane of sites.
Part 20 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesOnTorus
/-! # États périodiques : la réflexion à travers un plan de sites

Le long d'un axe `j` quelconque le tore est une pile de `N j` tranches, `X t`, et de liens montants, `h t`, de la tranche `t` à la tranche `t + 1` (modules
`Slices` et `TorusTrace`). La réflexion `x_j ↦ -x_j` envoie `X t` sur `X (-t)` et `h t` sur l'inverse de `h (-t-1)`.
1. Lecture du tore par piles (`monter`, `ep_pile_integrale`), et invariance de la loi par la réflexion (`loiZ_theta`). C'est l'objet de ce module ; la suite est dans
   `StatesFolding`.
2. Un noyau `exp (β ∑ b_i(x) b_i(y))` est de type positif : série de l'exponentielle, chaque terme est une somme de carrés (`ep_noyau_exp`).
3. Pliage : la pile est faite des tranches fixes (hauteur 0, et la moitié de `N j` si ce nombre est pair), d'une moitié haute et d'une moitié basse. Si `N j` est impair,
   les liens de la hauteur médiane joignent une tranche à sa réfléchie ; on les écrit `g g'⁻¹`, avec `g` et `g'` de Haar indépendants, ce qui les partage entre les
   deux moitiés. L'intégrale devient celle d'un noyau du 2.
4. Positivité par réflexion sur chaque tore (`loiZ_positive`), pour les deux parités de `N j`, sans chaîne de noyaux ni opérateur de transfert. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Le tore comme pile de tranches -/

theorem ep_denombrable_gen {n : ℕ} {Y H : Type*} [TopologicalSpace Y] [SecondCountableTopology Y] [TopologicalSpace H] [SecondCountableTopology H] [NeZero n] :
    SecondCountableTopology ((ZMod n → Y) × (ZMod n → H)) := inferInstance

theorem ep_borel_gen {n : ℕ} {Y H : Type*} [TopologicalSpace Y] [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y]
    [TopologicalSpace H] [SecondCountableTopology H] [MeasurableSpace H] [BorelSpace H] [NeZero n] : BorelSpace ((ZMod n → Y) × (ZMod n → H)) := inferInstance

section Pile
variable {N : Fin (d + 1) → ℕ}

variable (N) in
/-- Une pile : les tranches `X t` et les liens montants `h t`, pour chaque hauteur `t`. -/
abbrev Pile (j : Fin (d + 1)) :=
  (ZMod (N j) → Tranche fun i => N (j.succAbove i)) × (ZMod (N j) → ChampV fun i => N (j.succAbove i))

variable (N) in
/-- Coordonnées transverses d'un site de `ℤ^d`, modulo les côtés du tore. -/
def transverse (j : Fin (d + 1)) (x : SiteZ (d + 1)) : Site fun i => N (j.succAbove i) := fun i => (x (j.succAbove i) : ZMod (N (j.succAbove i)))

/-- La pile d'un champ du tore. -/
def lire (j : Fin (d + 1)) (p : ChampU N × ChampV N) : Pile N j := (fun t => couper j p.1 p.2 t, fun t => lec_montants j p.1 t)

/-- Le champ périodique de `ℤ^d` d'une pile. -/
def monter (j : Fin (d + 1)) (c : Pile N j) : ChampZ (d + 1) :=
  (fun l => Fin.insertNth (α := fun _ => SU2) j (c.2 (l.1 j : ZMod (N j)) (transverse N j l.1)) (fun m => (c.1 (l.1 j : ZMod (N j))).1 (transverse N j l.1, m)) l.2,
    fun x => (c.1 (x j : ZMod (N j))).2 (transverse N j x))

/-- Réflexion d'une pile. -/
def retourner (j : Fin (d + 1)) (c : Pile N j) : Pile N j := (fun t => c.1 (-t), fun t => (c.2 (-t - 1))⁻¹)

theorem monter_montant (j : Fin (d + 1)) (c : Pile N j) (x : SiteZ (d + 1)) : (monter j c).1 (x, j) = c.2 (x j : ZMod (N j)) (transverse N j x) := by
  simp only [monter, Fin.insertNth_apply_same]

theorem monter_transverse (j : Fin (d + 1)) (c : Pile N j) (x : SiteZ (d + 1)) (m : Fin d) :
    (monter j c).1 (x, j.succAbove m) = (c.1 (x j : ZMod (N j))).1 (transverse N j x, m) := by
  simp only [monter, Fin.insertNth_apply_succAbove]

theorem ep_site (j : Fin (d + 1)) (x : SiteZ (d + 1)) : lec_site j (x j : ZMod (N j)) (transverse N j x) = reduire N x :=
  lec_site_surj j (reduire N x)

/-- Lire la pile d'un champ du tore, puis la remonter sur `ℤ^d`, c'est le périodiser. -/
theorem monter_lire (j : Fin (d + 1)) (p : ChampU N × ChampV N) : monter j (lire j p) = periodise N p := by
  refine Prod.ext (funext fun l => ?_) (funext fun x => ?_)
  · rcases l with ⟨x, μ⟩
    rcases Fin.eq_self_or_eq_succAbove j μ with rfl | ⟨m, rfl⟩
    · rw [monter_montant]
      change p.1 (lec_site μ (x μ : ZMod (N μ)) (transverse N μ x), μ) = p.1 (reduire N x, μ)
      rw [ep_site]
    · rw [monter_transverse]
      change p.1 (lec_site j (x j : ZMod (N j)) (transverse N j x), j.succAbove m) = p.1 (reduire N x, j.succAbove m)
      rw [ep_site]
  · change p.2 (lec_site j (x j : ZMod (N j)) (transverse N j x)) = p.2 (reduire N x)
    rw [ep_site]

theorem monter_continue (j : Fin (d + 1)) : Continuous (monter (N := N) j) := by
  refine Continuous.prodMk (continuous_pi fun l => ?_) (continuous_pi fun x => ?_)
  · rcases l with ⟨x, μ⟩
    rcases Fin.eq_self_or_eq_succAbove j μ with h | ⟨m, h⟩
    · have e : (fun c : Pile N j => (monter j c).1 (x, μ)) = fun c => c.2 (x j : ZMod (N j)) (transverse N j x) := by
        subst h
        funext c
        exact monter_montant μ c x
      change Continuous fun c : Pile N j => (monter j c).1 (x, μ)
      rw [e]
      exact (continuous_apply _).comp ((continuous_apply _).comp continuous_snd)
    · subst h
      change Continuous fun c : Pile N j => (monter j c).1 (x, j.succAbove m)
      simp only [monter_transverse]
      exact (continuous_apply _).comp (continuous_fst.comp ((continuous_apply _).comp continuous_fst))
  · exact (continuous_apply _).comp (continuous_snd.comp ((continuous_apply _).comp continuous_fst))

theorem retourner_continue (j : Fin (d + 1)) : Continuous (retourner (N := N) j) :=
  (continuous_pi fun t => (continuous_apply (-t)).comp continuous_fst).prodMk (continuous_pi fun t => ((continuous_apply (-t - 1)).comp continuous_snd).inv)

theorem transverse_update (j : Fin (d + 1)) (x : SiteZ (d + 1)) (a : ℤ) : transverse N j (Function.update x j a) = transverse N j x := by
  funext i
  simp only [transverse, ne_eq, Fin.succAbove_ne, not_false_eq_true, Function.update_of_ne]

/-- La réflexion de `ℤ^d` est celle des piles. -/
theorem theta_monter (j : Fin (d + 1)) (c : Pile N j) : theta j (monter j c) = monter j (retourner j c) := by
  refine Prod.ext (funext fun l => ?_) (funext fun x => ?_)
  · rcases l with ⟨x, μ⟩
    rcases Fin.eq_self_or_eq_succAbove j μ with rfl | ⟨m, rfl⟩
    · rw [monter_montant]
      change (if μ = μ then ((monter μ c).1 (Function.update x μ (-x μ - 1), μ))⁻¹ else (monter μ c).1 (Function.update x μ (-x μ), μ)) = _
      rw [ite_eq_left rfl, monter_montant, transverse_update, Function.update_self]
      change (c.2 ((-x μ - 1 : ℤ) : ZMod (N μ)) (transverse N μ x))⁻¹ = (c.2 (-(x μ : ZMod (N μ)) - 1) (transverse N μ x))⁻¹
      push_cast
      rfl
    · rw [monter_transverse]
      change (if j.succAbove m = j then ((monter j c).1 (Function.update x j (-x j - 1), j))⁻¹ else (monter j c).1 (Function.update x j (-x j), j.succAbove m)) = _
      rw [ite_eq_right (Fin.succAbove_ne j m), monter_transverse, transverse_update, Function.update_self]
      change (c.1 ((-x j : ℤ) : ZMod (N j))).1 (transverse N j x, m) = (c.1 (-(x j : ZMod (N j)))).1 (transverse N j x, m)
      push_cast
      rfl
  · change (c.1 ((Function.update x j (-x j) j : ℤ) : ZMod (N j))).2 (transverse N j (Function.update x j (-x j))) = (c.1 (-(x j : ZMod (N j)))).2 (transverse N j x)
    rw [transverse_update, Function.update_self]
    push_cast
    rfl

variable [∀ i, NeZero (N i)]

variable (N) in
/-- Mesure de Haar sur les piles. -/
def mesPile (j : Fin (d + 1)) : Measure (Pile N j) :=
  (Measure.pi fun _ => mesT fun i => N (j.succAbove i)).prod (Measure.pi fun _ => mesV fun i => N (j.succAbove i))

/-- Poids d'une pile. -/
def poidsPile (j : Fin (d + 1)) (β : ℝ) (c : Pile N j) : ℝ := ∏ t, lec_pas β (c.1 t) (c.2 t) (c.1 (t + 1))

theorem ep_probaPile (j : Fin (d + 1)) : IsProbabilityMeasure (mesPile N j) := by
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  unfold mesPile
  infer_instance

theorem ep_lire_mes (j : Fin (d + 1)) : MeasurePreserving (lire (N := N) j) ((mesU N).prod (mesV N)) (mesPile N j) := by
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  exact (measurePreserving_arrowProdEquivProdArrow (Tranche fun i => N (j.succAbove i)) (ChampV fun i => N (j.succAbove i)) (ZMod (N j))
    (fun _ => mesT _) (fun _ => mesV _)).comp (lec_lire_mesure (N := N) j)

theorem ep_poidsPile_continue (j : Fin (d + 1)) (β : ℝ) : Continuous (poidsPile (N := N) j β) := by
  have h := lec_cycle_continu (N j) (lec_pas_continu (M := fun i => N (j.succAbove i)) β) (F := fun _ => 1) (G := fun _ => 1) continuous_const continuous_const 0
  simp only [one_mul] at h
  exact h

omit [∀ i, NeZero (N i)] in
theorem ep_denombrable (j : Fin (d + 1)) [NeZero (N j)] [∀ i, NeZero (N (j.succAbove i))] : SecondCountableTopology (Pile N j) := by
  have h1 : SecondCountableTopology (Tranche fun i => N (j.succAbove i)) := inferInstance
  have h2 : SecondCountableTopology (ChampV fun i => N (j.succAbove i)) := inferInstance
  exact ep_denombrable_gen

omit [∀ i, NeZero (N i)] in
theorem ep_borel (j : Fin (d + 1)) [NeZero (N j)] [∀ i, NeZero (N (j.succAbove i))] : BorelSpace (Pile N j) := by
  have h1 : SecondCountableTopology (Tranche fun i => N (j.succAbove i)) := inferInstance
  have h2 : SecondCountableTopology (ChampV fun i => N (j.succAbove i)) := inferInstance
  have h3 : BorelSpace (Tranche fun i => N (j.succAbove i)) := inferInstance
  have h4 : BorelSpace (ChampV fun i => N (j.succAbove i)) := inferInstance
  exact ep_borel_gen

/-- **La loi du tore, lue sur les piles.** -/
theorem ep_pile_integrale (j : Fin (d + 1)) (β : ℝ) {F : ChampZ (d + 1) → ℝ} (hF : Continuous F) :
    ∫ ω, F ω ∂loiZ N β = (Z N β)⁻¹ * ∫ c, F (monter j c) * poidsPile j β c ∂mesPile N j := by
  have := ep_borel (N := N) j
  rw [loiZ_integrale β hF, loi_poids_integrale β (G := fun p => F (periodise N p)) (hF.comp (periodise_continue N))]
  have hc : Continuous fun c : Pile N j => F (monter j c) * poidsPile j β c := (hF.comp (monter_continue j)).mul (ep_poidsPile_continue j β)
  rw [← (ep_lire_mes (N := N) j).map_eq, integral_map (ep_lire_mes j).measurable.aemeasurable hc.aestronglyMeasurable]
  congr 1
  refine integral_congr_ae (ae_of_all _ fun p => ?_)
  beta_reduce
  rw [monter_lire, lec_poids j β p.1 p.2]
  rfl

theorem ep_retourner_mes (j : Fin (d + 1)) : MeasurePreserving (retourner (N := N) j) (mesPile N j) (mesPile N j) := by
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  have h1 := ep_reindexe (mesT fun i => N (j.succAbove i)) (Equiv.neg (ZMod (N j)))
  have h2 := ep_reindexe (mesV fun i => N (j.succAbove i)) ((Equiv.neg (ZMod (N j))).trans (Equiv.subRight 1))
  have h3 : MeasurePreserving (fun (h : ZMod (N j) → ChampV fun i => N (j.succAbove i)) t => (h t)⁻¹) (Measure.pi fun _ => mesV _) (Measure.pi fun _ => mesV _) :=
    measurePreserving_pi _ _ fun _ => ti_inverse_mesV (N := fun i => N (j.succAbove i))
  exact h1.prod (h3.comp h2)

/-- Le terme entre deux tranches, lu en descendant. -/
theorem ep_entre_retour {M : Fin d → ℕ} [∀ i, NeZero (M i)] (X X' : Tranche M) (h : ChampV M) : lec_entre X h⁻¹ X' = lec_entre X' h X := by
  unfold lec_entre
  have e1 : ∀ l : Lien M, ((X'.1 l * h (l.1 + unite M l.2) * (X.1 l)⁻¹ * (h l.1)⁻¹ : SU2) : HH).re
      = ((X.1 l * h⁻¹ (l.1 + unite M l.2) * (X'.1 l)⁻¹ * (h⁻¹ l.1)⁻¹ : SU2) : HH).re := fun l => by rw [Pi.inv_apply, Pi.inv_apply, inv_inv, ti_re_retour]
  have e2 : ∀ y : Site M, ((X'.2 y * h y * (X.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re
      = ((X.2 y * h⁻¹ y * (X'.2 y)⁻¹ * (h⁻¹ y)⁻¹ : SU2) : HH).re := fun y => by rw [Pi.inv_apply, inv_inv, ti_re_retour]
  rw [Finset.sum_congr rfl fun l _ => e1 l, Finset.sum_congr rfl fun y _ => e2 y]

/-- Énergie totale d'une pile. -/
def energiePile (j : Fin (d + 1)) (c : Pile N j) : ℝ := ∑ t, actionT (c.1 t) + ∑ t, lec_entre (c.1 t) (c.2 t) (c.1 (t + 1))

theorem ep_poidsPile (j : Fin (d + 1)) (β : ℝ) (c : Pile N j) : poidsPile j β c = Real.exp (β * energiePile j c) := by
  unfold poidsPile lec_pas energiePile
  simp_rw [← Real.exp_add]
  rw [← Real.exp_sum]
  congr 1
  have h : ∑ t : ZMod (N j), actionT (c.1 (t + 1)) = ∑ t : ZMod (N j), actionT (c.1 t) :=
    Equiv.sum_comp (Equiv.addRight (1 : ZMod (N j))) fun t => actionT (c.1 t)
  have e : ∀ t : ZMod (N j), β * (actionT (c.1 t) + actionT (c.1 (t + 1))) / 2 + β * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1))
      = β / 2 * actionT (c.1 t) + β / 2 * actionT (c.1 (t + 1)) + β * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) := fun t => by ring
  simp_rw [e]
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.mul_sum, h]
  ring

/-- Une somme sur les hauteurs, avec des poids, lue sur la pile réfléchie. -/
theorem ep_somme_retour (j : Fin (d + 1)) (a b : ZMod (N j) → ℝ) (c : Pile N j) :
    ∑ t, a t * actionT ((retourner j c).1 t) + ∑ t, b t * lec_entre ((retourner j c).1 t) ((retourner j c).2 t) ((retourner j c).1 (t + 1))
      = ∑ t, a (-t) * actionT (c.1 t) + ∑ t, b (-t - 1) * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)) := by
  congr 1
  · refine Eq.trans ?_ (Equiv.sum_comp (Equiv.neg (ZMod (N j))) fun t => a (-t) * actionT (c.1 t))
    refine Finset.sum_congr rfl fun t _ => ?_
    simp only [Equiv.neg_apply, neg_neg]
    rfl
  · refine Eq.trans ?_ (Equiv.sum_comp ((Equiv.neg (ZMod (N j))).trans (Equiv.subRight 1)) fun t => b (-t - 1) * lec_entre (c.1 t) (c.2 t) (c.1 (t + 1)))
    refine Finset.sum_congr rfl fun t _ => ?_
    simp only [Equiv.trans_apply, Equiv.neg_apply, Equiv.subRight_apply]
    change b t * lec_entre (c.1 (-t)) (c.2 (-t - 1))⁻¹ (c.1 (-(t + 1))) = _
    rw [ep_entre_retour, show -(-t - 1) - 1 = t by ring, show -t - 1 + 1 = -t by ring, show -(t + 1) = -t - 1 by ring]

theorem ep_energie_retour (j : Fin (d + 1)) (c : Pile N j) : energiePile j (retourner j c) = energiePile j c := by
  have h := ep_somme_retour j (fun _ => 1) (fun _ => 1) c
  simp only [one_mul] at h
  exact h

/-- **Invariance de la loi du tore par la réflexion**, sur les fonctions continues. -/
theorem loiZ_theta (j : Fin (d + 1)) (β : ℝ) {F : ChampZ (d + 1) → ℝ} (hF : Continuous F) : ∫ ω, F (theta j ω) ∂loiZ N β = ∫ ω, F ω ∂loiZ N β := by
  have := ep_borel (N := N) j
  rw [ep_pile_integrale j β (F := fun ω => F (theta j ω)) (hF.comp (theta_continue j)), ep_pile_integrale j β hF]
  congr 1
  have hc : Continuous fun c : Pile N j => F (monter j c) * poidsPile j β c := (hF.comp (monter_continue j)).mul (ep_poidsPile_continue j β)
  conv_rhs => rw [← (ep_retourner_mes (N := N) j).map_eq]
  rw [integral_map (ep_retourner_mes j).measurable.aemeasurable hc.aestronglyMeasurable]
  refine integral_congr_ae (ae_of_all _ fun c => ?_)
  beta_reduce
  rw [theta_monter, ep_poidsPile, ep_poidsPile, ep_energie_retour]

end Pile

theorem LimitePeriodique.mp_theta {β : ℝ} {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) : MeasurePreserving (theta j) μ μ := by
  obtain ⟨d, rfl⟩ : ∃ d', d = d' + 1 := ⟨d - 1, by have := j.pos; omega⟩
  exact hμ.invariante (theta_continue j) fun _ _ _ hF => loiZ_theta j β hF

end Ecran
