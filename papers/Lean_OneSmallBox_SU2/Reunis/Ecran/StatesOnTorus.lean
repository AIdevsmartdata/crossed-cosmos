/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

On each torus: invariance under time reflection and translations; decay for two odd monomials; the limit.
Part 19 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesDefinitions
/-! # États périodiques : ce qui se démontre sur chaque tore

1. La loi du tore, lue sur `ℤ^d`, est invariante par le renversement du temps et par les translations.
2. Deux monômes à nombre impair de coordonnées vectorielles, l'un aux hauteurs `≤ 0`, l'autre aux hauteurs `≥ s`, ont une corrélation au plus
   `C e^{-κ s/β}` sur tout tore assez grand (`monomes`, module `Proposition`). Puis le même énoncé pour les limites périodiques. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

theorem LimitePeriodique.abs_le {β : ℝ} {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) {F : ChampZ d → ℝ} (hF : Continuous F) {c : ℝ} (L : ℕ)
    (h : ∀ (N : Fin d → ℕ) [∀ i, NeZero (N i)], (∀ i, L ≤ N i) → |∫ ω, F ω ∂loiZ N β| ≤ c) : |∫ ω, F ω ∂μ| ≤ c :=
  _root_.abs_le.2 ⟨hμ.ge hF L fun N _ hN => (_root_.abs_le.1 (h N hN)).1, hμ.le hF L fun N _ hN => (_root_.abs_le.1 (h N hN)).2⟩

/-! ## 1. Renversement du temps et translations -/

/-- Changer l'ordre des coordonnées conserve une mesure produit de facteurs égaux. -/
theorem ep_reindexe {ι Y : Type*} [Fintype ι] [MeasurableSpace Y] (ν : Measure Y) [SigmaFinite ν] (e : ι ≃ ι) :
    MeasurePreserving (fun (f : ι → Y) i => f (e i)) (Measure.pi fun _ => ν) (Measure.pi fun _ => ν) :=
  (measurePreserving_piCongrLeft (α := fun _ => Y) (fun _ => ν) e).symm

section Invariances
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

theorem loiZ_JZ (β : ℝ) {F : ChampZ d → ℝ} (hF : Continuous F) : ∫ ω, F (JZ ω) ∂loiZ N β = ∫ ω, F ω ∂loiZ N β := by
  rw [loiZ_integrale β (F := fun ω => F (JZ ω)) (hF.comp JZ_continue), loiZ_integrale β hF]
  have h1 : MeasurePreserving (J : ChampU N × ChampV N → ChampU N × ChampV N) ((mesU N).prod (mesV N)) ((mesU N).prod (mesV N)) := ti_J_mes (N := N)
  have h2 : ∀ p : ChampU N × ChampV N, poids β (J p).1 (J p).2 = poids β p.1 p.2 := fun p => by
    have h : actionU (J p).1 + actionV (J p).1 (J p).2 = actionU p.1 + actionV p.1 p.2 := ti_actionT_J (N := N) p
    unfold poids
    rw [h]
  exact loi_invariante β h1 ti_J_continue h2 (G := fun p => F (periodise N p)) (hF.comp (periodise_continue N))

/-- Translation sur le tore. -/
def decaleT (a : Site N) (p : ChampU N × ChampV N) : ChampU N × ChampV N := (fun l => p.1 (l.1 + a, l.2), fun x => p.2 (x + a))

theorem ep_decaleT_mes (a : Site N) : MeasurePreserving (decaleT a) ((mesU N).prod (mesV N)) ((mesU N).prod (mesV N)) := by
  have := g8b_sfiniV (N := N); have := g0_probaU (N := N)
  exact (ep_reindexe haar ((Equiv.addRight a).prodCongr (Equiv.refl (Fin d)))).prod (ep_reindexe haar (Equiv.addRight a))

theorem ep_decaleT_poids (β : ℝ) (a : Site N) (p : ChampU N × ChampV N) : poids β (decaleT a p).1 (decaleT a p).2 = poids β p.1 p.2 := by
  have h1 : actionU (decaleT a p).1 = actionU p.1 := by
    unfold actionU
    refine (Finset.sum_congr rfl fun x _ => ?_).trans (Equiv.sum_comp (Equiv.addRight a) fun x => ∑ μ : Fin d, ∑ ν : Fin d,
      if μ < ν then ((plaquette p.1 x μ ν : SU2) : HH).re else 0)
    refine Finset.sum_congr rfl fun μ _ => Finset.sum_congr rfl fun ν _ => ?_
    simp only [plaquette, decaleT, Equiv.coe_addRight, add_right_comm x _ a]
  have h2 : actionV (decaleT a p).1 (decaleT a p).2 = actionV p.1 p.2 := by
    unfold actionV
    refine (Finset.sum_congr rfl fun l _ => ?_).trans (Equiv.sum_comp ((Equiv.addRight a).prodCongr (Equiv.refl (Fin d))) fun l : Lien N =>
      ((p.2 l.1 * p.1 l * (p.2 (l.1 + unite N l.2))⁻¹ * (p.1 l)⁻¹ : SU2) : HH).re)
    simp only [decaleT, Equiv.prodCongr_apply, Prod.map, Equiv.coe_addRight, Equiv.refl_apply, add_right_comm l.1 _ a]
  unfold poids
  rw [h1, h2]

theorem loiZ_decale (β : ℝ) (z : SiteZ d) {F : ChampZ d → ℝ} (hF : Continuous F) : ∫ ω, F (decale z ω) ∂loiZ N β = ∫ ω, F ω ∂loiZ N β := by
  rw [loiZ_integrale β (F := fun ω => F (decale z ω)) (hF.comp (decale_continue z)), loiZ_integrale β hF]
  have h1 : ∀ x : SiteZ d, reduire N (x + z) = reduire N x + reduire N z := fun x => by
    funext i
    simp only [reduire, Pi.add_apply, Int.cast_add]
  have h2 : ∀ p : ChampU N × ChampV N, decale z (periodise N p) = periodise N (decaleT (reduire N z) p) := fun p => by
    simp only [decale, periodise, decaleT, h1]
  have h3 : Continuous (decaleT (reduire N z) : ChampU N × ChampV N → ChampU N × ChampV N) := by
    unfold decaleT
    fun_prop
  simp only [h2]
  exact loi_invariante β (ep_decaleT_mes _) h3 (ep_decaleT_poids β _) (G := fun p => F (periodise N p)) (hF.comp (periodise_continue N))

end Invariances

theorem LimitePeriodique.mp_JZ {β : ℝ} {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) : MeasurePreserving JZ μ μ :=
  hμ.invariante JZ_continue fun _ _ _ hF => loiZ_JZ β hF

theorem LimitePeriodique.mp_decale {β : ℝ} {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (z : SiteZ d) : MeasurePreserving (decale z) μ μ :=
  hμ.invariante (decale_continue z) fun _ _ _ hF => loiZ_decale β z hF

/-! ## 2. Décroissance des monômes impairs -/

/-- Sur un cercle de `n` points, un entier `m` compris entre `s` et `n - s` est à distance au moins `s` de 0. -/
theorem ep_arc {n : ℕ} [NeZero n] {m : ℤ} {s : ℕ} (h1 : (s : ℤ) ≤ m) (h2 : m + s ≤ n) : s ≤ ((m : ZMod n)).valMinAbs.natAbs := by
  rcases Nat.eq_zero_or_pos s with rfl | hs
  · exact Nat.zero_le _
  obtain ⟨m', rfl⟩ := Int.eq_ofNat_of_zero_le (le_trans (Int.natCast_nonneg s) h1)
  have h3 : m' < n := by omega
  rw [Int.cast_natCast, ZMod.valMinAbs_natAbs_eq_min, ZMod.val_cast_of_lt h3]
  exact le_min (by omega) (by omega)

/-- La distance du tore est au moins celle lue sur un axe. -/
theorem ep_distance_axe {N : Fin d → ℕ} (j : Fin d) (a b : Site N) : (a j - b j).valMinAbs.natAbs ≤ distance a b :=
  Finset.single_le_sum (f := fun i => (a i - b i).valMinAbs.natAbs) (fun _ _ => Nat.zero_le _) (Finset.mem_univ j)

/-- Un monôme en les spins, avec un coefficient borné par 1 qui ne lit que les liens d'espace : `monomes` (Proposition.lean) sur le tore, lu sur `ℤ^d`. -/
theorem ep_tore_monome {N : Fin d → ℕ} [∀ i, NeZero (N i)] (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {A B : Set (Site N)} {s : ℕ} (hs : 1 ≤ s)
    (hAB : ∀ a ∈ A, ∀ b ∈ B, s ≤ distance a b) {g : (LienZ d → SU2) → ℝ} (hg : Continuous g) (hgb : ∀ u, |g u| ≤ 1) {q : ℕ} (z : Fin q → SiteZ d)
    (c : Fin q → Fin 4) (hz : ∀ α, reduire N (z α) ∈ A ∪ B) (hA : Odd {α | reduire N (z α) ∈ A ∧ c α ≠ 0}.ncard)
    (hB : Odd {α | reduire N (z α) ∈ B ∧ c α ≠ 0}.ncard) :
    |∫ ω, g ω.1 * ∏ α, coord (ω.2 (z α) : HH) (c α) ∂loiZ N β| ≤ (q : ℝ) ^ 2 / 2 * Real.exp (-(kappa d * s / β)) := by
  have := g8b_probaU (N := N)
  have hF : Continuous fun ω : ChampZ d => g ω.1 * ∏ α, coord (ω.2 (z α) : HH) (c α) :=
    (hg.comp continuous_fst).mul (continuous_finsetProd _ fun α _ => (coord_continue (c α)).comp
      (continuous_subtype_val.comp ((continuous_apply (z α)).comp continuous_snd)))
  let P : ChampV N → ℝ := fun V => ∏ α, coord (V (reduire N (z α)) : HH) (c α)
  let g' : ChampU N → ℝ := fun U => g fun l => U (reduire N l.1, l.2)
  have hPc : Continuous P := continuous_finsetProd _ fun α _ => (coord_continue (c α)).comp (continuous_subtype_val.comp (continuous_apply _))
  have hg'c : Continuous g' := hg.comp (continuous_pi fun l => continuous_apply _)
  have hG : Continuous fun p : ChampU N × ChampV N => g' p.1 * P p.2 := (hg'c.comp continuous_fst).mul (hPc.comp continuous_snd)
  have h1 := Fidelite.loi_integrale (N := N) β hG MeasurableSet.univ
  rw [Set.preimage_univ, Measure.restrict_univ, Measure.restrict_univ, integral_const_mul] at h1
  have h2 : ∫ ω, g ω.1 * ∏ α, coord (ω.2 (z α) : HH) (c α) ∂loiZ N β = (Z N β)⁻¹ * ∫ U, ∫ V, g' U * P V * poids β U V ∂mesV N ∂mesU N := by
    rw [loiZ_integrale β hF, ← h1]
    rfl
  have hc : Continuous fun U : ChampU N => ∫ V, P V * poids β U V ∂mesV N :=
    g0_partielle_continue (F := fun p : ChampU N × ChampV N => P p.2 * poids β p.1 p.2) ((hPc.comp continuous_snd).mul (g0_poids_continue β))
  have h3 : |∫ U, ∫ V, g' U * P V * poids β U V ∂mesV N ∂mesU N| ≤ ∫ U, |∫ V, P V * poids β U V ∂mesV N| ∂mesU N := by
    rw [← Real.norm_eq_abs]
    refine norm_integral_le_of_norm_le (lec_integrable hc.abs) (ae_of_all _ fun U => ?_)
    simp_rw [mul_assoc]
    rw [integral_const_mul, Real.norm_eq_abs, abs_mul]
    exact mul_le_of_le_one_left (abs_nonneg _) (hgb _)
  have hZ : 0 < Z N β := g8b_Z_pos β
  rw [h2, abs_mul, abs_of_pos (inv_pos.2 hZ)]
  refine (mul_le_mul_of_nonneg_left h3 (inv_pos.2 hZ).le).trans ?_
  rw [← g8b_marge hZ]
  exact monomes hd hN hβ hs hAB (fun α => reduire N (z α)) c hz hA hB

/-- Deux blocs de coordonnées, le premier dans `A`, le second dans `B`, disjoints : le nombre de coordonnées vectorielles se lit bloc par bloc. -/
theorem ep_parite {S : Type*} {A B : Set S} (hAB : ∀ a ∈ A, a ∉ B) {q r : ℕ} {x : Fin q → S} {y : Fin r → S} {i : Fin q → Fin 4} {k : Fin r → Fin 4}
    (hx : ∀ α, x α ∈ A) (hy : ∀ α, y α ∈ B) :
    {α | Fin.append x y α ∈ A ∧ Fin.append i k α ≠ 0}.ncard = ti_vecteurs i ∧ {α | Fin.append x y α ∈ B ∧ Fin.append i k α ≠ 0}.ncard = ti_vecteurs k := by
  constructor
  · have h : {α | Fin.append x y α ∈ A ∧ Fin.append i k α ≠ 0} = Fin.castAdd r '' {α | i α ≠ 0} := by
      ext α
      refine Fin.addCases (fun α => ?_) (fun α => ?_) α
      · simp only [Set.mem_ofPred_eq, Fin.append_left, hx, true_and, Set.mem_image, Fin.castAdd_inj, exists_eq_right]
      · simp only [Set.mem_ofPred_eq, Fin.append_right, Set.mem_image]
        refine ⟨fun h => absurd (hy α) (hAB _ h.1), ?_⟩
        rintro ⟨γ, -, h⟩
        have := congrArg Fin.val h
        simp only [Fin.val_castAdd, Fin.val_natAdd] at this
        omega
    rw [h, Set.ncard_image_of_injective _ (Fin.castAdd_injective q r)]
    have h4 : {α | i α ≠ 0} = ((Finset.univ.filter fun α => i α ≠ 0 : Finset (Fin q)) : Set (Fin q)) := by ext α; simp
    rw [h4, Set.ncard_coe_finset]
    rfl
  · have h : {α | Fin.append x y α ∈ B ∧ Fin.append i k α ≠ 0} = Fin.natAdd q '' {α | k α ≠ 0} := by
      ext α
      refine Fin.addCases (fun α => ?_) (fun α => ?_) α
      · simp only [Set.mem_ofPred_eq, Fin.append_left, Set.mem_image]
        refine ⟨fun h => absurd h.1 (hAB _ (hx α)), ?_⟩
        rintro ⟨γ, -, h⟩
        have := congrArg Fin.val h
        simp only [Fin.val_castAdd, Fin.val_natAdd] at this
        omega
      · simp only [Set.mem_ofPred_eq, Fin.append_right, hy, true_and, Set.mem_image, Fin.natAdd_inj, exists_eq_right]
    rw [h, Set.ncard_image_of_injective _ (Fin.natAdd_injective r q)]
    have h4 : {α | k α ≠ 0} = ((Finset.univ.filter fun α => k α ≠ 0 : Finset (Fin r)) : Set (Fin r)) := by ext α; simp
    rw [h4, Set.ncard_coe_finset]
    rfl

/-- **Décroissance, pour deux monômes impairs**, le premier aux hauteurs `≤ 0`, le second aux hauteurs `≥ s`. Un tore de côtés `≥ 4 + 2 s + 2 R` suffit,
où `R` borne les hauteurs lues. -/
theorem ep_limite_monomes (hd : 2 ≤ d) {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ChampZ d)} (hμ : LimitePeriodique β μ) (j : Fin d) {q r : ℕ}
    {x : Fin q → SiteZ d} {y : Fin r → SiteZ d} (hx : ∀ α, x α j ≤ 0) (hy : ∀ α, 0 ≤ y α j) {i : Fin q → Fin 4} {k : Fin r → Fin 4}
    (hi : Odd (ti_vecteurs i)) (hk : Odd (ti_vecteurs k)) {s : ℕ} (hs : 1 ≤ s) {g : (LienZ d → SU2) → ℝ} (hg : Continuous g) (hgb : ∀ u, |g u| ≤ 1) :
    |∫ ω, g ω.1 * ((∏ α, coord (ω.2 (x α) : HH) (i α)) * ∏ α, coord (ω.2 (y α + Pi.single j (s : ℤ)) : HH) (k α)) ∂μ|
      ≤ ((q + r : ℕ) : ℝ) ^ 2 / 2 * Real.exp (-(kappa d * s / β)) := by
  let z : Fin (q + r) → SiteZ d := Fin.append x fun α => y α + Pi.single j (s : ℤ)
  let c : Fin (q + r) → Fin 4 := Fin.append i k
  have e : ∀ ω : ChampZ d, (∏ α, coord (ω.2 (x α) : HH) (i α)) * ∏ α, coord (ω.2 (y α + Pi.single j (s : ℤ)) : HH) (k α)
      = ∏ α, coord (ω.2 (z α) : HH) (c α) := fun ω => by
    simp only [z, c]
    rw [Fin.prod_univ_add]
    simp only [Fin.append_left, Fin.append_right]
  simp_rw [e]
  obtain ⟨R, hR1, hR2⟩ : ∃ R : ℕ, (∀ α, (x α j).natAbs ≤ R) ∧ ∀ α, (y α j).natAbs ≤ R :=
    ⟨(Finset.univ.sup fun α => (x α j).natAbs) ⊔ Finset.univ.sup fun α => (y α j).natAbs,
      fun α => le_sup_of_le_left (Finset.le_sup (f := fun α => (x α j).natAbs) (Finset.mem_univ α)),
      fun α => le_sup_of_le_right (Finset.le_sup (f := fun α => (y α j).natAbs) (Finset.mem_univ α))⟩
  have hF : Continuous fun ω : ChampZ d => g ω.1 * ∏ α, coord (ω.2 (z α) : HH) (c α) :=
    (hg.comp continuous_fst).mul (continuous_finsetProd _ fun α _ => (coord_continue (c α)).comp
      (continuous_subtype_val.comp ((continuous_apply (z α)).comp continuous_snd)))
  refine hμ.abs_le hF (4 + 2 * s + 2 * R) fun N _ hN => ?_
  -- les deux blocs de sites, sur le tore
  let A : Set (Site N) := Set.range fun α => reduire N (x α)
  let B : Set (Site N) := Set.range fun α => reduire N (y α + Pi.single j (s : ℤ))
  have hAB : ∀ a ∈ A, ∀ b ∈ B, s ≤ distance a b := by
    rintro _ ⟨α, rfl⟩ _ ⟨γ, rfl⟩
    refine le_trans ?_ (ep_distance_axe j _ _)
    have h1 : reduire N (x α) j - reduire N (y γ + Pi.single j (s : ℤ)) j = -((y γ j + s - x α j : ℤ) : ZMod (N j)) := by
      simp only [reduire, Pi.add_apply, Pi.single_eq_same]
      push_cast
      ring
    have h2 := hx α; have h3 := hy γ; have h4 := hR1 α; have h5 := hR2 γ; have h6 := hN j
    rw [h1, ZMod.natAbs_valMinAbs_neg]
    exact ep_arc (by omega) (by omega)
  have hdisj : ∀ a ∈ A, a ∉ B := fun a ha hb => by
    have h := hAB a ha a hb
    have h0 : distance a a = 0 := by simp only [distance, sub_self, ZMod.valMinAbs_zero, Int.natAbs_zero, Finset.sum_const_zero]
    omega
  have hz : (fun α => reduire N (z α)) = Fin.append (fun α => reduire N (x α)) fun α => reduire N (y α + Pi.single j (s : ℤ)) := by
    funext α
    refine Fin.addCases (fun α => ?_) (fun α => ?_) α
    · simp only [z, Fin.append_left]
    · simp only [z, Fin.append_right]
  have hp := ep_parite (i := i) (k := k) hdisj (x := fun α => reduire N (x α)) (y := fun α => reduire N (y α + Pi.single j (s : ℤ)))
    (fun α => ⟨α, rfl⟩) fun α => ⟨α, rfl⟩
  have hz' : ∀ α, reduire N (z α) = Fin.append (fun α => reduire N (x α)) (fun α => reduire N (y α + Pi.single j (s : ℤ))) α := fun α => congrFun hz α
  refine ep_tore_monome hd (fun i => le_trans (by omega) (hN i)) hβ hs hAB hg hgb z c (fun α => ?_) ?_ ?_
  · refine Fin.addCases (fun α => Or.inl ⟨α, ?_⟩) (fun α => Or.inr ⟨α, ?_⟩) α
    · simp only [z, Fin.append_left]
    · simp only [z, Fin.append_right]
  · simp only [hz']
    rw [hp.1]
    exact hi
  · simp only [hz']
    rw [hp.2]
    exact hk

end Ecran
