/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Decay of the correlations of odd polynomials between two slices.
Part 15 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.SliceKernel
/-! # Trou du secteur impair : décroissance des polynômes impairs (PROOF.md, § 12, étape 4)

1. Un polynôme impair sous `J` est combinaison de monômes à nombre impair de coordonnées vectorielles, à coefficients continus en les liens.
2. Pour deux tels monômes, placés aux hauteurs `0` et `s` d'un tore, `monomes` (Proposition.lean) borne l'intégrale en `U` de la valeur absolue de la moyenne en `V` :
   les coefficients, bornés, passent. La lecture du tore par tranches (`lecture_tore`, `lecture_Z`) donne l'énoncé sur les noyaux.
3. La corrélation est bilinéaire : la constante ne dépend que des deux polynômes, ni de `k` ni de `M`. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Un polynôme impair est combinaison de monômes à nombre impair de coordonnées vectorielles -/

section Monomes
variable {N : Fin d → ℕ}

/-- `F` est un monôme : un coefficient continu, borné par 1, en les liens, et les coordonnées `i α` aux sites `x α`. -/
def ti_Monome (F : Tranche N → ℝ) {q : ℕ} (x : Fin q → Site N) (i : Fin q → Fin 4) : Prop :=
  ∃ g : ChampU N → ℝ, Continuous g ∧ (∀ U, |g U| ≤ 1) ∧ ∀ X : Tranche N, F X = g X.1 * ∏ α, coord (X.2 (x α) : HH) (i α)

/-- Nombre de coordonnées vectorielles. -/
def ti_vecteurs {q : ℕ} (i : Fin q → Fin 4) : ℕ := (Finset.univ.filter fun α => i α ≠ 0).card

theorem ti_monome_produit {F G : Tranche N → ℝ} {q r : ℕ} {x : Fin q → Site N} {i : Fin q → Fin 4} {y : Fin r → Site N} {k : Fin r → Fin 4}
    (hF : ti_Monome F x i) (hG : ti_Monome G y k) : ti_Monome (fun X => F X * G X) (Fin.append x y) (Fin.append i k) := by
  obtain ⟨g, hg, hb, hF⟩ := hF
  obtain ⟨g', hg', hb', hG⟩ := hG
  refine ⟨fun U => g U * g' U, hg.mul hg', fun U => ?_, fun X => ?_⟩
  · rw [abs_mul]
    exact (mul_le_mul (hb U) (hb' U) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
  · change F X * G X = _
    rw [hF, hG, Fin.prod_univ_add]
    simp only [Fin.append_left, Fin.append_right]
    ring

/-- Un produit de coordonnées est un monôme. -/
theorem ti_monome_cloture {F : C(Tranche N, ℝ)} (hF : F ∈ Submonoid.closure (Set.range (coordLien N) ∪ Set.range (coordSite N))) :
    ∃ (q : ℕ) (x : Fin q → Site N) (i : Fin q → Fin 4), ti_Monome F x i := by
  induction hF using Submonoid.closure_induction with
  | mem F hF =>
    rcases hF with ⟨p, rfl⟩ | ⟨p, rfl⟩
    · refine ⟨0, Fin.elim0, Fin.elim0, fun U => coord (U p.1 : HH) p.2, ?_, fun U => g8b_coord_borne (U p.1) p.2, fun X => ?_⟩
      · exact (coord_continue p.2).comp (continuous_subtype_val.comp (continuous_apply p.1))
      · rw [Fin.prod_univ_zero, mul_one]
        rfl
    · refine ⟨1, fun _ => p.1, fun _ => p.2, fun _ => 1, continuous_const, fun _ => by rw [abs_one], fun X => ?_⟩
      rw [Fin.prod_univ_one, one_mul]
      rfl
  | one => exact ⟨0, Fin.elim0, Fin.elim0, fun _ => 1, continuous_const, fun _ => by rw [abs_one], fun X => by rw [Fin.prod_univ_zero, mul_one]; rfl⟩
  | mul F G _ _ hF hG =>
    obtain ⟨q, x, i, hF⟩ := hF
    obtain ⟨r, y, k, hG⟩ := hG
    exact ⟨q + r, Fin.append x y, Fin.append i k, ti_monome_produit hF hG⟩

/-- Parité d'un monôme sous `J`. -/
theorem ti_monome_J {F : Tranche N → ℝ} {q : ℕ} {x : Fin q → Site N} {i : Fin q → Fin 4} (hF : ti_Monome F x i) (X : Tranche N) :
    F (J X) = (-1) ^ ti_vecteurs i * F X := by
  obtain ⟨g, -, -, hF⟩ := hF
  rw [hF, hF]
  have e : ∏ α, coord ((J X).2 (x α) : HH) (i α) = (-1) ^ ti_vecteurs i * ∏ α, coord (X.2 (x α) : HH) (i α) := by
    have h : ∀ α, coord ((J X).2 (x α) : HH) (i α) = (if i α = 0 then 1 else -1) * coord (X.2 (x α) : HH) (i α) := fun α => ti_coord_inv (X.2 (x α)) (i α)
    simp_rw [h]
    rw [Finset.prod_mul_distrib, Finset.prod_ite, Finset.prod_const_one, one_mul, Finset.prod_const]
    rfl
  rw [e]
  change g X.1 * _ = _
  ring

variable (N) in
/-- Les monômes impairs. -/
def ti_impairs : Set C(Tranche N, ℝ) := {F | ∃ (q : ℕ) (x : Fin q → Site N) (i : Fin q → Fin 4), ti_Monome F x i ∧ Odd (ti_vecteurs i)}

/-- La partie impaire d'un polynôme est combinaison de monômes impairs. -/
theorem ti_partie_impaire {F : C(Tranche N, ℝ)} (hF : F ∈ polynomes N) : F - F.comp (ti_Jc N) ∈ Submodule.span ℝ (ti_impairs N) := by
  have h : F ∈ Submodule.span ℝ (Submonoid.closure (Set.range (coordLien N) ∪ Set.range (coordSite N)) : Set C(Tranche N, ℝ)) := by
    rw [← Algebra.adjoin_eq_span]
    exact hF
  clear hF
  induction h using Submodule.span_induction with
  | mem F h =>
    obtain ⟨q, x, i, hm⟩ := ti_monome_cloture h
    rcases Nat.even_or_odd (ti_vecteurs i) with he | ho
    · have e : F - F.comp (ti_Jc N) = 0 := by
        ext X
        have h1 := ti_monome_J hm X
        rw [he.neg_one_pow, one_mul] at h1
        change F X - F (J X) = 0
        rw [h1, sub_self]
      rw [e]
      exact zero_mem _
    · have e : F - F.comp (ti_Jc N) = (2 : ℝ) • F := by
        ext X
        have h1 := ti_monome_J hm X
        rw [ho.neg_one_pow] at h1
        change F X - F (J X) = 2 * F X
        rw [h1]
        ring
      rw [e]
      exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨q, x, i, hm, ho⟩)
  | zero =>
    have e : (0 : C(Tranche N, ℝ)) - (0 : C(Tranche N, ℝ)).comp (ti_Jc N) = 0 := by ext X; exact sub_self _
    rw [e]
    exact zero_mem _
  | add F G _ _ hF hG =>
    have e : F + G - (F + G).comp (ti_Jc N) = (F - F.comp (ti_Jc N)) + (G - G.comp (ti_Jc N)) := by
      ext X
      change F X + G X - (F (J X) + G (J X)) = F X - F (J X) + (G X - G (J X))
      ring
    rw [e]
    exact add_mem hF hG
  | smul c F _ hF =>
    have e : c • F - (c • F).comp (ti_Jc N) = c • (F - F.comp (ti_Jc N)) := by
      ext X
      change c * F X - c * F (J X) = c * (F X - F (J X))
      ring
    rw [e]
    exact Submodule.smul_mem _ _ hF

end Monomes

/-! ## 2. Deux monômes impairs, à hauteurs `0` et `s` d'un tore -/

section Tore

/-- `monomes` (Proposition.lean) entre les hauteurs `0` et `s` de l'axe `j`, lu sur les tranches. -/
theorem ti_monomes_tore {N : Fin (d + 2) → ℕ} [∀ i, NeZero (N i)] (j : Fin (d + 2)) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β)
    {F G : Tranche (fun i => N (j.succAbove i)) → ℝ} (hFc : Continuous F) (hGc : Continuous G) {q r : ℕ}
    {x : Fin q → Site fun i => N (j.succAbove i)} {i : Fin q → Fin 4} {y : Fin r → Site fun i => N (j.succAbove i)} {k : Fin r → Fin 4}
    (hF : ti_Monome F x i) (hG : ti_Monome G y k) (hi : Odd (ti_vecteurs i)) (hk : Odd (ti_vecteurs k)) {s : ℕ} (hs : 1 ≤ s) (hs2 : 2 * s ≤ N j) :
    |∫ X, ∫ Y, F X * itere (mesT _) (noyauT β) (s - 1) X Y * G Y * itere (mesT _) (noyauT β) (N j - s - 1) Y X ∂mesT _ ∂mesT _|
      ≤ ((q + r : ℕ) : ℝ) ^ 2 / 2 * Real.exp (-(kappa (d + 2) * s / β)) * ∫ X, itere (mesT _) (noyauT β) (N j - 1) X X ∂mesT fun i => N (j.succAbove i) := by
  have hN2 : ∀ i, 2 ≤ N i := fun i => le_trans (by norm_num) (hN i)
  have hsN : s < N j := by have := hN j; omega
  obtain ⟨g, hg, hgb, hF⟩ := hF
  obtain ⟨g', hg', hgb', hG⟩ := hG
  rw [← lecture_tore j hN2 β hFc hGc hs hsN, ← lecture_Z j hN2 β]
  -- les `q + r` facteurs, aux hauteurs `0` et `s`
  let z : Fin (q + r) → Site N := Fin.append (fun α => lec_site j 0 (x α)) (fun α => lec_site j (s : ZMod (N j)) (y α))
  let c : Fin (q + r) → Fin 4 := Fin.append i k
  let P : ChampV N → ℝ := fun V => ∏ α, coord (V (z α) : HH) (c α)
  have hPc : Continuous P := continuous_finsetProd _ fun α _ => (coord_continue (c α)).comp (continuous_subtype_val.comp (continuous_apply (z α)))
  have e : ∀ U V, F (couper j U V 0) * G (couper j U V (s : ZMod (N j))) * poids β U V
      = g (couper j U V 0).1 * g' (couper j U V (s : ZMod (N j))).1 * (P V * poids β U V) := by
    intro U V
    have h : P V = (∏ α, coord ((couper j U V 0).2 (x α) : HH) (i α)) * ∏ α, coord ((couper j U V (s : ZMod (N j))).2 (y α) : HH) (k α) := by
      simp only [P, z, c]
      rw [Fin.prod_univ_add]
      simp only [Fin.append_left, Fin.append_right]
      rfl
    rw [hF, hG, h]
    ring
  -- les coefficients, bornés par 1, sortent de l'intégrale en `V`
  have h1 : |∫ U, ∫ V, F (couper j U V 0) * G (couper j U V (s : ZMod (N j))) * poids β U V ∂mesV N ∂mesU N|
      ≤ ∫ U, |∫ V, P V * poids β U V ∂mesV N| ∂mesU N := by
    have := g8b_probaU (N := N)
    have hc : Continuous fun U : ChampU N => ∫ V, P V * poids β U V ∂mesV N :=
      g0_partielle_continue (F := fun p : ChampU N × ChampV N => P p.2 * poids β p.1 p.2) ((hPc.comp continuous_snd).mul (g0_poids_continue β))
    rw [← Real.norm_eq_abs]
    refine norm_integral_le_of_norm_le (lec_integrable hc.abs) (ae_of_all _ fun U => ?_)
    simp_rw [e U]
    have e' : ∀ V, g (couper j U V 0).1 * g' (couper j U V (s : ZMod (N j))).1 * (P V * poids β U V)
        = g (couper j U 1 0).1 * g' (couper j U 1 (s : ZMod (N j))).1 * (P V * poids β U V) := fun V => rfl
    simp_rw [e']
    rw [integral_const_mul, Real.norm_eq_abs, abs_mul]
    refine mul_le_of_le_one_left (abs_nonneg _) ?_
    rw [abs_mul]
    exact (mul_le_mul (hgb _) (hgb' _) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
  have hZ : 0 < Z N β := g8b_Z_pos β
  have h2 : ∫ U, |∫ V, P V * poids β U V ∂mesV N| ∂mesU N = Z N β * ∫ U, |moyV β U P| ∂margeU N β := by
    rw [g8b_marge hZ, mul_inv_cancel_left₀ hZ.ne']
  -- hypothèses de `monomes`
  have hs0 : (s : ZMod (N j)) ≠ 0 := by
    intro h
    rw [ZMod.natCast_eq_zero_iff] at h
    exact absurd (Nat.le_of_dvd hs h) (not_le.2 hsN)
  have hz1 : ∀ α, z (Fin.castAdd r α) j = 0 := fun α => by simp only [z, Fin.append_left, lec_site_j]
  have hz2 : ∀ α, z (Fin.natAdd q α) j = (s : ZMod (N j)) := fun α => by simp only [z, Fin.append_right, lec_site_j]
  have hD : ∀ a ∈ {a : Site N | a j = 0}, ∀ b ∈ {b : Site N | b j = (s : ZMod (N j))}, s ≤ distance a b := by
    intro a ha b hb
    have h3 : (a j - b j).valMinAbs.natAbs = s := by
      rw [show a j = 0 from ha, show b j = (s : ZMod (N j)) from hb, zero_sub, ZMod.natAbs_valMinAbs_neg, ZMod.valMinAbs_natCast_of_le_half (by omega)]
      rfl
    calc s = (a j - b j).valMinAbs.natAbs := h3.symm
      _ ≤ distance a b := Finset.single_le_sum (f := fun i => (a i - b i).valMinAbs.natAbs) (fun _ _ => Nat.zero_le _) (Finset.mem_univ j)
  have hx : ∀ α, z α ∈ {a : Site N | a j = 0} ∪ {b : Site N | b j = (s : ZMod (N j))} := by
    intro α
    refine Fin.addCases (fun α => Or.inl (hz1 α)) (fun α => Or.inr (hz2 α)) α
  have hA : Odd {α | z α ∈ {a : Site N | a j = 0} ∧ c α ≠ 0}.ncard := by
    have h : {α | z α ∈ {a : Site N | a j = 0} ∧ c α ≠ 0} = Fin.castAdd r '' {α | i α ≠ 0} := by
      ext α
      refine Fin.addCases (fun α => ?_) (fun α => ?_) α
      · simp only [Set.mem_ofPred_eq, hz1, true_and, c, Fin.append_left, Set.mem_image, Fin.castAdd_inj, exists_eq_right]
      · simp only [Set.mem_ofPred_eq, hz2, hs0, false_and, Set.mem_image, false_iff, not_exists, not_and]
        intro γ _ h
        have := congrArg Fin.val h
        simp only [Fin.val_castAdd, Fin.val_natAdd] at this
        omega
    rw [h, Set.ncard_image_of_injective _ (Fin.castAdd_injective q r)]
    have h4 : {α | i α ≠ 0} = ((Finset.univ.filter fun α => i α ≠ 0 : Finset (Fin q)) : Set (Fin q)) := by ext α; simp
    rw [h4, Set.ncard_coe_finset]
    exact hi
  have hB : Odd {α | z α ∈ {b : Site N | b j = (s : ZMod (N j))} ∧ c α ≠ 0}.ncard := by
    have h : {α | z α ∈ {b : Site N | b j = (s : ZMod (N j))} ∧ c α ≠ 0} = Fin.natAdd q '' {α | k α ≠ 0} := by
      ext α
      refine Fin.addCases (fun α => ?_) (fun α => ?_) α
      · simp only [Set.mem_ofPred_eq, hz1, hs0.symm, false_and, Set.mem_image, false_iff, not_exists, not_and]
        intro γ _ h
        have := congrArg Fin.val h
        simp only [Fin.val_castAdd, Fin.val_natAdd] at this
        omega
      · simp only [Set.mem_ofPred_eq, hz2, true_and, c, Fin.append_right, Set.mem_image, Fin.natAdd_inj, exists_eq_right]
    rw [h, Set.ncard_image_of_injective _ (Fin.natAdd_injective r q)]
    have h4 : {α | k α ≠ 0} = ((Finset.univ.filter fun α => k α ≠ 0 : Finset (Fin r)) : Set (Fin r)) := by ext α; simp
    rw [h4, Set.ncard_coe_finset]
    exact hk
  have h3 := monomes (by omega : 2 ≤ d + 2) hN hβ hs hD z c hx hA hB
  calc _ ≤ Z N β * ∫ U, |moyV β U P| ∂margeU N β := h1.trans_eq h2
    _ ≤ Z N β * (((q + r : ℕ) : ℝ) ^ 2 / 2 * Real.exp (-(kappa (d + 2) * s / β))) := mul_le_mul_of_nonneg_left h3 hZ.le
    _ = _ := by ring

/-- Le même énoncé quand la section transverse porte un autre nom. -/
theorem ti_monomes_section {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] {N' : Fin (d + 2) → ℕ} [∀ i, NeZero (N' i)] (j : Fin (d + 2))
    (e : (fun i => N' (j.succAbove i)) = N) (hN : ∀ i, 4 ≤ N' i) {β : ℝ} (hβ : 1 ≤ β)
    {F G : Tranche N → ℝ} (hFc : Continuous F) (hGc : Continuous G) {q r : ℕ}
    {x : Fin q → Site N} {i : Fin q → Fin 4} {y : Fin r → Site N} {k : Fin r → Fin 4}
    (hF : ti_Monome F x i) (hG : ti_Monome G y k) (hi : Odd (ti_vecteurs i)) (hk : Odd (ti_vecteurs k)) {s : ℕ} (hs : 1 ≤ s) (hs2 : 2 * s ≤ N' j) :
    |∫ X, ∫ Y, F X * itere (mesT N) (noyauT β) (s - 1) X Y * G Y * itere (mesT N) (noyauT β) (N' j - s - 1) Y X ∂mesT N ∂mesT N|
      ≤ ((q + r : ℕ) : ℝ) ^ 2 / 2 * Real.exp (-(kappa (d + 2) * s / β)) * ∫ X, itere (mesT N) (noyauT β) (N' j - 1) X X ∂mesT N := by
  subst e
  exact ti_monomes_tore j hN hβ hFc hGc hF hG hi hk hs hs2

/-- Corrélation de `F` et `G` à distance `2k` sur le tore de hauteur `2M`, par rapport à la trace : décroissance uniforme en `k` et `M`. -/
def ti_Dec {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (β : ℝ) (F G : C(Tranche N, ℝ)) : Prop :=
  ∃ C : ℝ, ∀ k M : ℕ, 1 ≤ k → 2 * k ≤ M →
    |∫ X, ∫ Y, F X * itere (mesT N) (noyauT β) (2 * k - 1) X Y * G Y * itere (mesT N) (noyauT β) (2 * (M - k) - 1) Y X ∂mesT N ∂mesT N|
      ≤ C * Real.exp (-(2 * k * kappa (d + 2) / β)) * ∫ X, itere (mesT N) (noyauT β) (2 * M - 1) X X ∂mesT N

variable {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)]

/-- Deux monômes impairs, sur le tore `2M × N`. -/
theorem ti_dec_monomes (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {F G : C(Tranche N, ℝ)} (hF : F ∈ ti_impairs N) (hG : G ∈ ti_impairs N) : ti_Dec β F G := by
  obtain ⟨q, x, i, hF, hi⟩ := hF
  obtain ⟨r, y, l, hG, hl⟩ := hG
  refine ⟨((q + r : ℕ) : ℝ) ^ 2 / 2, fun k M hk hM => ?_⟩
  have hN' : ∀ i, 4 ≤ (Fin.cons (2 * M) N : Fin (d + 2) → ℕ) i := by
    intro i
    refine Fin.cases ?_ (fun i => ?_) i
    · rw [Fin.cons_zero]; omega
    · rw [Fin.cons_succ]; exact hN i
  have : ∀ i, NeZero ((Fin.cons (2 * M) N : Fin (d + 2) → ℕ) i) := fun i => ⟨by have := hN' i; omega⟩
  have e : (fun i => (Fin.cons (2 * M) N : Fin (d + 2) → ℕ) (Fin.succAbove 0 i)) = N := by
    funext i
    rw [Fin.succAbove_zero, Fin.cons_succ]
  have h := ti_monomes_section (N' := Fin.cons (2 * M) N) 0 e hN' hβ F.continuous G.continuous hF hG hi hl (s := 2 * k) (by omega) (by rw [Fin.cons_zero]; omega)
  rw [Fin.cons_zero, show 2 * M - 2 * k - 1 = 2 * (M - k) - 1 by omega] at h
  have e2 : kappa (d + 2) * ((2 * k : ℕ) : ℝ) / β = 2 * k * kappa (d + 2) / β := by push_cast; ring
  rwa [e2] at h

/-! ### Combinaisons linéaires : la corrélation est bilinéaire -/

/-- La corrélation, écrite d'un seul tenant. -/
theorem ti_correlation (β : ℝ) (s b : ℕ) (F G : C(Tranche N, ℝ)) :
    Integrable (fun p : Tranche N × Tranche N => F p.1 * itere (mesT N) (noyauT β) s p.1 p.2 * G p.2 * itere (mesT N) (noyauT β) b p.2 p.1) ((mesT N).prod (mesT N))
      ∧ ∫ X, ∫ Y, F X * itere (mesT N) (noyauT β) s X Y * G Y * itere (mesT N) (noyauT β) b Y X ∂mesT N ∂mesT N
        = ∫ p : Tranche N × Tranche N, F p.1 * itere (mesT N) (noyauT β) s p.1 p.2 * G p.2 * itere (mesT N) (noyauT β) b p.2 p.1 ∂(mesT N).prod (mesT N) := by
  have := lec_probaT (M := N)
  have : SecondCountableTopology (Tranche N) := inferInstance
  have : BorelSpace (Tranche N) := inferInstance
  have : OpensMeasurableSpace (Tranche N × Tranche N) := Prod.opensMeasurableSpace
  have h1 := lec_itere_continue (μ := mesT N) (lec_noyauT_continu (M := N) β) s
  have h2 := lec_itere_continue (μ := mesT N) (lec_noyauT_continu (M := N) β) b
  have hi : Integrable (fun p : Tranche N × Tranche N => F p.1 * itere (mesT N) (noyauT β) s p.1 p.2 * G p.2 * itere (mesT N) (noyauT β) b p.2 p.1)
      ((mesT N).prod (mesT N)) :=
    lec_integrable ((((F.continuous.comp continuous_fst).mul h1).mul (G.continuous.comp continuous_snd)).mul (h2.comp continuous_swap))
  exact ⟨hi, (integral_prod _ hi).symm⟩

/-- La décroissance passe aux combinaisons linéaires, dans chacune des deux places. -/
theorem ti_dec_combinaison {β : ℝ} {F G F' G' H H' : C(Tranche N, ℝ)} {a b : ℝ}
    (h : ∀ X Y : Tranche N, H X * H' Y = a * (F X * G Y) + b * (F' X * G' Y)) (h1 : ti_Dec β F G) (h2 : ti_Dec β F' G') : ti_Dec β H H' := by
  obtain ⟨C, h1⟩ := h1
  obtain ⟨C', h2⟩ := h2
  refine ⟨|a| * C + |b| * C', fun k M hk hM => ?_⟩
  have h1 := h1 k M hk hM
  have h2 := h2 k M hk hM
  obtain ⟨i1, e1⟩ := ti_correlation β (2 * k - 1) (2 * (M - k) - 1) F G
  obtain ⟨i2, e2⟩ := ti_correlation β (2 * k - 1) (2 * (M - k) - 1) F' G'
  obtain ⟨-, e⟩ := ti_correlation β (2 * k - 1) (2 * (M - k) - 1) H H'
  rw [e1] at h1
  rw [e2] at h2
  have e3 : ∀ p : Tranche N × Tranche N, H p.1 * itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * H' p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1
      = a * (F p.1 * itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * G p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1)
        + b * (F' p.1 * itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * G' p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1) := by
    intro p
    linear_combination itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1 * h p.1 p.2
  rw [e]
  simp_rw [e3]
  rw [integral_add (i1.const_mul a) (i2.const_mul b), integral_const_mul, integral_const_mul]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul]
  have h3 := mul_le_mul_of_nonneg_left h1 (abs_nonneg a)
  have h4 := mul_le_mul_of_nonneg_left h2 (abs_nonneg b)
  linarith

theorem ti_dec_zero {β : ℝ} {F G : C(Tranche N, ℝ)} (h : ∀ X Y : Tranche N, F X * G Y = 0) : ti_Dec β F G := by
  refine ⟨0, fun k M _ _ => ?_⟩
  obtain ⟨-, e⟩ := ti_correlation β (2 * k - 1) (2 * (M - k) - 1) F G
  have e3 : ∀ p : Tranche N × Tranche N, F p.1 * itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * G p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1 = 0 := by
    intro p
    linear_combination itere (mesT N) (noyauT β) (2 * k - 1) p.1 p.2 * itere (mesT N) (noyauT β) (2 * (M - k) - 1) p.2 p.1 * h p.1 p.2
  rw [e]
  simp_rw [e3]
  rw [integral_zero, abs_zero, zero_mul, zero_mul]

/-- Deux combinaisons de monômes impairs. -/
theorem ti_dec_span (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {F G : C(Tranche N, ℝ)}
    (hF : F ∈ Submodule.span ℝ (ti_impairs N)) (hG : G ∈ Submodule.span ℝ (ti_impairs N)) : ti_Dec β F G := by
  -- d'abord `F` monôme et `G` quelconque
  have h1 : ∀ F ∈ ti_impairs N, ti_Dec β F G := by
    intro F hF
    induction hG using Submodule.span_induction with
    | mem G hG => exact ti_dec_monomes hN hβ hF hG
    | zero => exact ti_dec_zero fun X Y => mul_zero _
    | add G G' _ _ h h' =>
      exact ti_dec_combinaison (a := 1) (b := 1) (fun X Y => by change F X * (G Y + G' Y) = _; ring) h h'
    | smul c G _ h =>
      exact ti_dec_combinaison (a := c) (b := 0) (fun X Y => by change F X * (c * G Y) = _; ring) h h
  induction hF using Submodule.span_induction with
  | mem F hF => exact h1 F hF
  | zero => exact ti_dec_zero fun X Y => zero_mul _
  | add F F' _ _ h h' =>
    exact ti_dec_combinaison (a := 1) (b := 1) (fun X Y => by change (F X + F' X) * G Y = _; ring) h h'
  | smul c F _ h =>
    exact ti_dec_combinaison (a := c) (b := 0) (fun X Y => by change c * F X * G Y = _; ring) h h

/-- **Étape 4 du § 12**, énoncé `decroissance_polynomes`. -/
theorem ti_decroissance (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {F : C(Tranche N, ℝ)} (hF : F ∈ polynomes N) (hodd : ∀ X, F (J X) = -F X) :
    ∃ C : ℝ, ∀ k M : ℕ, 1 ≤ k → 2 * k ≤ M →
      ∫ X, ∫ Y, F X * itere (mesT N) (noyauT β) (2 * k - 1) X Y * F Y * itere (mesT N) (noyauT β) (2 * (M - k) - 1) Y X ∂mesT N ∂mesT N
        ≤ C * Real.exp (-(2 * k * kappa (d + 2) / β)) * ∫ X, itere (mesT N) (noyauT β) (2 * M - 1) X X ∂mesT N := by
  have h : F ∈ Submodule.span ℝ (ti_impairs N) := by
    have e : F = (1 / 2 : ℝ) • (F - F.comp (ti_Jc N)) := by
      ext X
      change F X = 1 / 2 * (F X - F (J X))
      rw [hodd]
      ring
    rw [e]
    exact Submodule.smul_mem _ _ (ti_partie_impaire hF)
  obtain ⟨C, hC⟩ := ti_dec_span hN hβ h h
  exact ⟨C, fun k M hk hM => (le_abs_self _).trans (hC k M hk hM)⟩

end Tore

end Ecran
