/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Polynomials of a region, their parity, and their decay with an arbitrary constant.
Part 22 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesFolding
/-! # États périodiques : polynômes d'une région

1. `polyZ P` : les polynômes en les coordonnées des sites de `P` et des liens dont les deux bouts sont dans `P`. Stables par `J`, par les translations et par la
   réflexion (qui déplacent la région).
2. Un polynôme impair est combinaison de monômes à nombre impair de coordonnées vectorielles, à coefficients bornés en les liens d'espace.
3. Deux polynômes impairs, l'un aux hauteurs `≤ 0`, l'autre aux hauteurs `≥ s` : décroissance `C e^{-κ s/β}` (constante quelconque).

La densité dans `L²` est dans le module `StatesDensity`. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Polynômes d'une région -/

/-- Coordonnée d'un lien. -/
def coordLienZ (p : LienZ d × Fin 4) : C(ChampZ d, ℝ) :=
  ⟨fun ω => coord (ω.1 p.1 : HH) p.2, (coord_continue p.2).comp (continuous_subtype_val.comp ((continuous_apply p.1).comp continuous_fst))⟩

/-- Coordonnée d'un site. -/
def coordSiteZ (p : SiteZ d × Fin 4) : C(ChampZ d, ℝ) :=
  ⟨fun ω => coord (ω.2 p.1 : HH) p.2, (coord_continue p.2).comp (continuous_subtype_val.comp ((continuous_apply p.1).comp continuous_snd))⟩

/-- Les coordonnées que lit la région `P`. -/
def generateurs (P : Set (SiteZ d)) : Set C(ChampZ d, ℝ) :=
  {F | (∃ l ∈ liensDe P, ∃ i, F = coordLienZ (l, i)) ∨ ∃ x ∈ P, ∃ i, F = coordSiteZ (x, i)}

/-- Polynômes de la région `P`. -/
def polyZ (P : Set (SiteZ d)) : Subalgebra ℝ C(ChampZ d, ℝ) := Algebra.adjoin ℝ (generateurs P)

theorem ep_gen_lien {P : Set (SiteZ d)} {l : LienZ d} (h : l ∈ liensDe P) (i : Fin 4) : coordLienZ (l, i) ∈ polyZ P :=
  Algebra.subset_adjoin (Or.inl ⟨l, h, i, rfl⟩)

theorem ep_gen_site {P : Set (SiteZ d)} {x : SiteZ d} (h : x ∈ P) (i : Fin 4) : coordSiteZ (x, i) ∈ polyZ P :=
  Algebra.subset_adjoin (Or.inr ⟨x, h, i, rfl⟩)

theorem liensDe_mono {P P' : Set (SiteZ d)} (h : P ⊆ P') : liensDe P ⊆ liensDe P' := fun _ hl => ⟨h hl.1, h hl.2⟩

theorem polyZ_mono {P P' : Set (SiteZ d)} (h : P ⊆ P') : polyZ P ≤ polyZ P' := by
  refine Algebra.adjoin_mono ?_
  rintro F (⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩)
  · exact Or.inl ⟨l, liensDe_mono h hl, i, rfl⟩
  · exact Or.inr ⟨x, h hx, i, rfl⟩

/-- Une transformation qui envoie les coordonnées de `P` sur des polynômes de `P'` envoie les polynômes de `P` sur des polynômes de `P'`. -/
theorem polyZ_comp (T : C(ChampZ d, ChampZ d)) {P P' : Set (SiteZ d)} (h1 : ∀ l ∈ liensDe P, ∀ i, (coordLienZ (l, i)).comp T ∈ polyZ P')
    (h2 : ∀ x ∈ P, ∀ i, (coordSiteZ (x, i)).comp T ∈ polyZ P') {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) : F.comp T ∈ polyZ P' := by
  have h : polyZ P ≤ (polyZ P').comap (ContinuousMap.compRightAlgHom ℝ ℝ T) := by
    refine Algebra.adjoin_le ?_
    rintro F (⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩)
    · exact h1 l hl i
    · exact h2 x hx i
  exact h hF

/-- `J`, comme application continue. -/
def JZc : C(ChampZ d, ChampZ d) := ⟨JZ, JZ_continue⟩
/-- Translation, comme application continue. -/
def decalec (z : SiteZ d) : C(ChampZ d, ChampZ d) := ⟨decale z, decale_continue z⟩
/-- Réflexion, comme application continue. -/
def thetac (j : Fin d) : C(ChampZ d, ChampZ d) := ⟨theta j, theta_continue j⟩

theorem polyZ_JZ {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) : F.comp JZc ∈ polyZ P := by
  refine polyZ_comp JZc (fun l hl i => ep_gen_lien hl i) (fun x hx i => ?_) hF
  have e : (coordSiteZ (x, i)).comp JZc = (if i = 0 then (1 : ℝ) else -1) • coordSiteZ (d := d) (x, i) := by
    ext ω
    exact ti_coord_inv (ω.2 x) i
  rw [e]
  exact (polyZ P).smul_mem (ep_gen_site hx i) _

theorem polyZ_decale (z : SiteZ d) {P P' : Set (SiteZ d)} (h : ∀ x ∈ P, x + z ∈ P') {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) :
    F.comp (decalec z) ∈ polyZ P' := by
  refine polyZ_comp (decalec z) (fun l hl i => ?_) (fun x hx i => ?_) hF
  · have h1 : ((l.1 + z, l.2) : LienZ d) ∈ liensDe P' := by
      refine ⟨h _ hl.1, ?_⟩
      have h2 := h _ hl.2
      rwa [add_right_comm] at h2
    exact ep_gen_lien h1 i
  · exact ep_gen_site (h x hx) i

theorem polyZ_theta (j : Fin d) {P P' : Set (SiteZ d)} (h : ∀ x ∈ P, Function.update x j (-x j) ∈ P') {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) :
    F.comp (thetac j) ∈ polyZ P' := by
  refine polyZ_comp (thetac j) (fun l hl i => ?_) (fun x hx i => ?_) hF
  · rcases l with ⟨x, μ⟩
    have h1 := h _ hl.1
    have h2 := h _ hl.2
    dsimp only at h1 h2
    by_cases hμ : μ = j
    · subst hμ
      have e1 : Function.update (x + uniteZ μ) μ (-(x + uniteZ μ : SiteZ d) μ) = Function.update x μ (-x μ - 1) := by
        funext k
        rcases eq_or_ne k μ with rfl | hk
        · simp [uniteZ]; ring
        · simp [uniteZ, hk]
      have e2 : Function.update x μ (-x μ) = Function.update x μ (-x μ - 1) + uniteZ μ := by
        funext k
        rcases eq_or_ne k μ with rfl | hk
        · simp [uniteZ]
        · simp [uniteZ, hk]
      rw [e1] at h2
      rw [e2] at h1
      have h3 : ((Function.update x μ (-x μ - 1), μ) : LienZ d) ∈ liensDe P' := ⟨h2, h1⟩
      have e : (coordLienZ ((x, μ), i)).comp (thetac μ) = (if i = 0 then (1 : ℝ) else -1) • coordLienZ ((Function.update x μ (-x μ - 1), μ), i) := by
        ext ω
        change coord ((if μ = μ then (ω.1 (Function.update x μ (-x μ - 1), μ))⁻¹ else ω.1 (Function.update x μ (-x μ), μ) : SU2) : HH) i = _
        rw [ite_eq_left rfl]
        exact ti_coord_inv (ω.1 (Function.update x μ (-x μ - 1), μ)) i
      rw [e]
      exact (polyZ P').smul_mem (ep_gen_lien h3 i) _
    · have e1 : Function.update (x + uniteZ μ) j (-(x + uniteZ μ : SiteZ d) j) = Function.update x j (-x j) + uniteZ μ := by
        funext k
        rcases eq_or_ne k j with rfl | hk
        · simp [uniteZ, Ne.symm hμ]
        · simp [hk]
      rw [e1] at h2
      have h3 : ((Function.update x j (-x j), μ) : LienZ d) ∈ liensDe P' := ⟨h1, h2⟩
      have e : (coordLienZ ((x, μ), i)).comp (thetac j) = coordLienZ ((Function.update x j (-x j), μ), i) := by
        ext ω
        change coord ((if μ = j then (ω.1 (Function.update x j (-x j - 1), j))⁻¹ else ω.1 (Function.update x j (-x j), μ) : SU2) : HH) i = _
        rw [ite_eq_right hμ]
        rfl
      rw [e]
      exact ep_gen_lien h3 i
  · exact ep_gen_site (h x hx) i

/-- Un polynôme de `P` ne lit que `P`. -/
theorem polyZ_lit {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) : Lit P F := by
  intro ω ω' h1 h2
  induction hF using Algebra.adjoin_induction with
  | mem F hF =>
    rcases hF with ⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩
    · change coord (ω.1 l : HH) i = coord (ω'.1 l : HH) i
      rw [h1 l hl]
    · change coord (ω.2 x : HH) i = coord (ω'.2 x : HH) i
      rw [h2 x hx]
  | algebraMap r => rfl
  | add F G _ _ hF hG => rw [ContinuousMap.add_apply, ContinuousMap.add_apply, hF, hG]
  | mul F G _ _ hF hG => rw [ContinuousMap.mul_apply, ContinuousMap.mul_apply, hF, hG]

/-- Un polynôme des hauteurs `≥ 0` ne lit qu'un nombre fini de hauteurs. -/
theorem polyZ_hauteur (j : Fin d) {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ {x | 0 ≤ x j}) : ∃ R : ℕ, F ∈ polyZ {x | 0 ≤ x j ∧ x j ≤ R} := by
  have hm : ∀ {R R' : ℕ}, R ≤ R' → polyZ {x : SiteZ d | 0 ≤ x j ∧ x j ≤ R} ≤ polyZ {x | 0 ≤ x j ∧ x j ≤ R'} := fun h =>
    polyZ_mono fun x hx => ⟨hx.1, hx.2.trans (by exact_mod_cast h)⟩
  induction hF using Algebra.adjoin_induction with
  | mem F hF =>
    rcases hF with ⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩
    · have h : l ∈ liensDe {x : SiteZ d | 0 ≤ x j ∧ x j ≤ ((max (l.1 j) ((l.1 + uniteZ l.2 : SiteZ d) j)).toNat : ℤ)} :=
        ⟨⟨hl.1, (le_max_left _ _).trans (Int.self_le_toNat _)⟩, ⟨hl.2, (le_max_right _ _).trans (Int.self_le_toNat _)⟩⟩
      exact ⟨_, ep_gen_lien h i⟩
    · have h' : x ∈ {y : SiteZ d | 0 ≤ y j ∧ y j ≤ ((x j).toNat : ℤ)} := ⟨hx, Int.self_le_toNat _⟩
      exact ⟨_, ep_gen_site h' i⟩
  | algebraMap r => exact ⟨0, (polyZ _).algebraMap_mem r⟩
  | add F G _ _ hF hG =>
    obtain ⟨R, hF⟩ := hF
    obtain ⟨R', hG⟩ := hG
    exact ⟨max R R', add_mem (hm (le_max_left _ _) hF) (hm (le_max_right _ _) hG)⟩
  | mul F G _ _ hF hG =>
    obtain ⟨R, hF⟩ := hF
    obtain ⟨R', hG⟩ := hG
    exact ⟨max R R', mul_mem (hm (le_max_left _ _) hF) (hm (le_max_right _ _) hG)⟩

/-! ## 2. Monômes impairs -/

/-- `F` est un monôme de spins de sites `x α`, avec un coefficient continu, borné par 1, en les liens d'espace. -/
def MonomeZ (F : ChampZ d → ℝ) {q : ℕ} (x : Fin q → SiteZ d) (i : Fin q → Fin 4) : Prop :=
  ∃ g : (LienZ d → SU2) → ℝ, Continuous g ∧ (∀ u, |g u| ≤ 1) ∧ ∀ ω, F ω = g ω.1 * ∏ α, coord (ω.2 (x α) : HH) (i α)

/-- Un produit de coordonnées de `P` est un monôme à sites dans `P`. -/
theorem ep_monome_cloture {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ Submonoid.closure (generateurs P)) :
    ∃ (q : ℕ) (x : Fin q → SiteZ d) (i : Fin q → Fin 4), (∀ α, x α ∈ P) ∧ MonomeZ F x i := by
  induction hF using Submonoid.closure_induction with
  | mem F hF =>
    rcases hF with ⟨l, hl, i, rfl⟩ | ⟨x, hx, i, rfl⟩
    · refine ⟨0, Fin.elim0, Fin.elim0, fun α => α.elim0, fun u => coord (u l : HH) i, ?_, fun u => g8b_coord_borne (u l) i, fun ω => ?_⟩
      · exact (coord_continue i).comp (continuous_subtype_val.comp (continuous_apply l))
      · rw [Fin.prod_univ_zero, mul_one]
        rfl
    · refine ⟨1, fun _ => x, fun _ => i, fun _ => hx, fun _ => 1, continuous_const, fun _ => by rw [abs_one], fun ω => ?_⟩
      rw [Fin.prod_univ_one, one_mul]
      rfl
  | one => exact ⟨0, Fin.elim0, Fin.elim0, fun α => α.elim0, fun _ => 1, continuous_const, fun _ => by rw [abs_one], fun ω => by rw [Fin.prod_univ_zero, mul_one]; rfl⟩
  | mul F G _ _ hF hG =>
    obtain ⟨q, x, i, hx, g, hg, hb, hF⟩ := hF
    obtain ⟨r, y, k, hy, g', hg', hb', hG⟩ := hG
    refine ⟨q + r, Fin.append x y, Fin.append i k, fun α => ?_, fun u => g u * g' u, hg.mul hg', fun u => ?_, fun ω => ?_⟩
    · refine Fin.addCases (fun α => ?_) (fun α => ?_) α
      · rw [Fin.append_left]; exact hx α
      · rw [Fin.append_right]; exact hy α
    · rw [abs_mul]
      exact (mul_le_mul (hb u) (hb' u) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
    · rw [ContinuousMap.mul_apply, hF, hG, Fin.prod_univ_add]
      simp only [Fin.append_left, Fin.append_right]
      ring

/-- Parité d'un monôme sous `J`. -/
theorem ep_monome_JZ {F : ChampZ d → ℝ} {q : ℕ} {x : Fin q → SiteZ d} {i : Fin q → Fin 4} (hF : MonomeZ F x i) (ω : ChampZ d) :
    F (JZ ω) = (-1) ^ ti_vecteurs i * F ω := by
  obtain ⟨g, -, -, hF⟩ := hF
  rw [hF, hF]
  have e : ∏ α, coord ((JZ ω).2 (x α) : HH) (i α) = (-1) ^ ti_vecteurs i * ∏ α, coord (ω.2 (x α) : HH) (i α) := by
    have h : ∀ α, coord ((JZ ω).2 (x α) : HH) (i α) = (if i α = 0 then 1 else -1) * coord (ω.2 (x α) : HH) (i α) := fun α => ti_coord_inv (ω.2 (x α)) (i α)
    simp_rw [h]
    rw [Finset.prod_mul_distrib, Finset.prod_ite, Finset.prod_const_one, one_mul, Finset.prod_const]
    rfl
  rw [e]
  change g ω.1 * _ = _
  ring

/-- Les monômes impairs à sites dans `P`. -/
def impairsZ (P : Set (SiteZ d)) : Set C(ChampZ d, ℝ) :=
  {F | ∃ (q : ℕ) (x : Fin q → SiteZ d) (i : Fin q → Fin 4), (∀ α, x α ∈ P) ∧ MonomeZ F x i ∧ Odd (ti_vecteurs i)}

/-- La partie impaire d'un polynôme est combinaison de monômes impairs. -/
theorem ep_partie_impaire {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) : F - F.comp JZc ∈ Submodule.span ℝ (impairsZ P) := by
  have h : F ∈ Submodule.span ℝ (Submonoid.closure (generateurs P) : Set C(ChampZ d, ℝ)) := by
    rw [← Algebra.adjoin_eq_span]
    exact hF
  clear hF
  induction h using Submodule.span_induction with
  | mem F h =>
    obtain ⟨q, x, i, hx, hm⟩ := ep_monome_cloture h
    rcases Nat.even_or_odd (ti_vecteurs i) with he | ho
    · have e : F - F.comp JZc = 0 := by
        ext ω
        have h1 := ep_monome_JZ hm ω
        rw [he.neg_one_pow, one_mul] at h1
        change F ω - F (JZ ω) = 0
        rw [h1, sub_self]
      rw [e]
      exact zero_mem _
    · have e : F - F.comp JZc = (2 : ℝ) • F := by
        ext ω
        have h1 := ep_monome_JZ hm ω
        rw [ho.neg_one_pow] at h1
        change F ω - F (JZ ω) = 2 * F ω
        rw [h1]
        ring
      rw [e]
      exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨q, x, i, hx, hm, ho⟩)
  | zero =>
    have e : (0 : C(ChampZ d, ℝ)) - (0 : C(ChampZ d, ℝ)).comp JZc = 0 := by ext ω; exact sub_self _
    rw [e]
    exact zero_mem _
  | add F G _ _ hF hG =>
    have e : F + G - (F + G).comp JZc = (F - F.comp JZc) + (G - G.comp JZc) := by
      ext ω
      change F ω + G ω - (F (JZ ω) + G (JZ ω)) = F ω - F (JZ ω) + (G ω - G (JZ ω))
      ring
    rw [e]
    exact add_mem hF hG
  | smul c F _ hF =>
    have e : c • F - (c • F).comp JZc = c • (F - F.comp JZc) := by
      ext ω
      change c * F ω - c * F (JZ ω) = c * (F ω - F (JZ ω))
      ring
    rw [e]
    exact Submodule.smul_mem _ _ hF

theorem ep_impair_span {P : Set (SiteZ d)} {F : C(ChampZ d, ℝ)} (hF : F ∈ polyZ P) (hodd : ∀ ω, F (JZ ω) = -F ω) : F ∈ Submodule.span ℝ (impairsZ P) := by
  have e : F = (1 / 2 : ℝ) • (F - F.comp JZc) := by
    ext ω
    change F ω = 1 / 2 * (F ω - F (JZ ω))
    rw [hodd]
    ring
  rw [e]
  exact Submodule.smul_mem _ _ (ep_partie_impaire hF)

/-! ## 3. Décroissance, pour des polynômes impairs -/

section Decroissance
variable {β : ℝ} {μ : Measure (ChampZ d)}

/-- Corrélation de `F` et de `G` remontée de `s` : décroissance en `s`, avec une constante quelconque. -/
def DecZ (β : ℝ) (μ : Measure (ChampZ d)) (j : Fin d) (F G : C(ChampZ d, ℝ)) : Prop :=
  ∃ C : ℝ, ∀ s : ℕ, 1 ≤ s → |∫ ω, F ω * G (monte j (s : ℤ) ω) ∂μ| ≤ C * Real.exp (-(kappa d * s / β))

theorem ep_dec_monomes (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {F G : C(ChampZ d, ℝ)} (hF : F ∈ impairsZ {x : SiteZ d | x j ≤ 0})
    (hG : G ∈ impairsZ {x : SiteZ d | 0 ≤ x j}) : DecZ β μ j F G := by
  obtain ⟨q, x, i, hx, ⟨g, hg, hgb, hF⟩, hi⟩ := hF
  obtain ⟨r, y, k, hy, ⟨g', hg', hgb', hG⟩, hk⟩ := hG
  refine ⟨((q + r : ℕ) : ℝ) ^ 2 / 2, fun s hs => ?_⟩
  have h := ep_limite_monomes hd hβ hμ j hx hy hi hk hs (g := fun u => g u * g' fun l => u (l.1 + Pi.single j (s : ℤ), l.2))
    (hg.mul (hg'.comp (continuous_pi fun l => continuous_apply _))) fun u => by
      rw [abs_mul]
      exact (mul_le_mul (hgb _) (hgb' _) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
  refine le_trans (le_of_eq ?_) h
  congr 1
  refine integral_congr_ae (ae_of_all _ fun ω => ?_)
  beta_reduce
  rw [hF, hG]
  change g ω.1 * _ * (g' (fun l => ω.1 (l.1 + Pi.single j (s : ℤ), l.2)) * ∏ α, coord (ω.2 (y α + Pi.single j (s : ℤ)) : HH) (k α)) = _
  ring

theorem ep_dec_combinaison [IsFiniteMeasure μ] {j : Fin d} {F G F' G' K K' : C(ChampZ d, ℝ)} {a b : ℝ}
    (h : ∀ ω ω', K ω * K' ω' = a * (F ω * G ω') + b * (F' ω * G' ω')) (h1 : DecZ β μ j F G) (h2 : DecZ β μ j F' G') : DecZ β μ j K K' := by
  obtain ⟨C, h1⟩ := h1
  obtain ⟨C', h2⟩ := h2
  refine ⟨|a| * C + |b| * C', fun s hs => ?_⟩
  have h1 := h1 s hs
  have h2 := h2 s hs
  have i1 : Integrable (fun ω => F ω * G (monte j (s : ℤ) ω)) μ := lec_integrable (F.continuous.mul (G.continuous.comp (decale_continue _)))
  have i2 : Integrable (fun ω => F' ω * G' (monte j (s : ℤ) ω)) μ := lec_integrable (F'.continuous.mul (G'.continuous.comp (decale_continue _)))
  simp_rw [h]
  rw [integral_add (i1.const_mul a) (i2.const_mul b), integral_const_mul, integral_const_mul]
  refine (_root_.abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul]
  have h3 := mul_le_mul_of_nonneg_left h1 (abs_nonneg a)
  have h4 := mul_le_mul_of_nonneg_left h2 (abs_nonneg b)
  linarith

theorem ep_dec_zero {j : Fin d} {F G : C(ChampZ d, ℝ)} (h : ∀ ω ω', F ω * G ω' = 0) : DecZ β μ j F G := by
  refine ⟨0, fun s _ => ?_⟩
  simp_rw [h]
  rw [integral_zero, abs_zero, zero_mul]

/-- **Décroissance pour deux polynômes impairs**, le premier aux hauteurs `≤ 0`, le second aux hauteurs `≥ 0` puis remonté de `s`. -/
theorem ep_dec_poly (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {F G : C(ChampZ d, ℝ)} (hF : F ∈ polyZ {x : SiteZ d | x j ≤ 0})
    (hG : G ∈ polyZ {x : SiteZ d | 0 ≤ x j}) (hFo : ∀ ω, F (JZ ω) = -F ω) (hGo : ∀ ω, G (JZ ω) = -G ω) : DecZ β μ j F G := by
  have := hμ.proba
  have hF' := ep_impair_span hF hFo
  have hG' := ep_impair_span hG hGo
  have h1 : ∀ F ∈ impairsZ {x : SiteZ d | x j ≤ 0}, DecZ β μ j F G := by
    intro F hF
    clear hG hGo
    induction hG' using Submodule.span_induction with
    | mem G hG => exact ep_dec_monomes hd hβ hμ j hF hG
    | zero => exact ep_dec_zero fun ω ω' => mul_zero _
    | add G G' _ _ h h' => exact ep_dec_combinaison (a := 1) (b := 1) (fun ω ω' => by rw [ContinuousMap.add_apply]; ring) h h'
    | smul c G _ h => exact ep_dec_combinaison (a := c) (b := 0) (fun ω ω' => by rw [ContinuousMap.smul_apply, smul_eq_mul]; ring) h h
  clear hF hFo
  induction hF' using Submodule.span_induction with
  | mem F hF => exact h1 F hF
  | zero => exact ep_dec_zero fun ω ω' => zero_mul _
  | add F F' _ _ h h' => exact ep_dec_combinaison (a := 1) (b := 1) (fun ω ω' => by rw [ContinuousMap.add_apply]; ring) h h'
  | smul c F _ h => exact ep_dec_combinaison (a := c) (b := 0) (fun ω ω' => by rw [ContinuousMap.smul_apply, smul_eq_mul]; ring) h h

end Decroissance

end Ecran
