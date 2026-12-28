/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Boxes, the three detours, and the insertion of a detour in a walk.
Part 6 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Expansion
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
/-! ## 6. Boîtes, mots, insertion (lemmes 5 et 5 bis) -/

section Geometrie
variable {N : Fin (d + 2) → ℕ}

/-- Blocs de `c` sites, le dernier prend le reste. `c = 4` sur l'axe 0 (blocs de 4 à 7 sites, on y fait deux pas), `c = 2` sur l'axe 1 (blocs de 2 ou 3, un pas). -/
def bloc (c n v : ℕ) : ℕ := min (v / c) (n / c - 1)
/-- `true` si l'on avance dans le sens positif : première moitié d'un bloc normal. -/
def sens (c n v : ℕ) : Bool := decide (v + 1 ≤ c * bloc c n v + c / 2)

/-- La boîte de `x` : blocs pour les axes 0 et 1, coordonnée exacte pour les autres. -/
def boite (x : Site N) : Fin (d + 2) → ℕ := fun i => if i = 0 then bloc 4 (N i) (x i).val else if i = 1 then bloc 2 (N i) (x i).val else (x i).val

def oppose (a : Pas (d + 2)) : Pas (d + 2) := (a.1, !a.2)
def pasA (x : Site N) : Pas (d + 2) := (0, sens 4 (N 0) (x 0).val)
def pasB (x : Site N) : Pas (d + 2) := (1, sens 2 (N 1) (x 1).val)

/-- Les trois mots du site `x`. -/
def mot (x : Site N) : Fin 3 → List (Pas (d + 2)) :=
  let A := pasA x
  let B := pasB x
  let A' := oppose A
  let B' := oppose B
  ![[A, A, A', B, A, A', A', B'], [A, A, B, A', A', A, B', A'], [A, B, B', A, B, A', A', B']]

/-- `s`, partie de `x`, commence par un mot de `x`. -/
def debut (x : Site N) (s : List (Pas (d + 2))) : Prop := ∃ i, mot x i <+: s

def touche (b : Fin (d + 2) → ℕ) : Site N → List (Pas (d + 2)) → Prop
  | x, [] => boite x = b
  | x, a :: s => boite x = b ∨ touche b (x + dep N a) s

/-- `s` commence un mot à sa première entrée dans la boîte `b`. -/
def commence (b : Fin (d + 2) → ℕ) : Site N → List (Pas (d + 2)) → Prop
  | _, [] => False
  | x, a :: s => if boite x = b then debut x (a :: s) else commence b (x + dep N a) s

/-- Point d'entrée dans la boîte `b` (sans intérêt si `s` ne touche pas `b`). -/
def entree (b : Fin (d + 2) → ℕ) : Site N → List (Pas (d + 2)) → Site N
  | x, [] => x
  | x, a :: s => if boite x = b then x else entree b (x + dep N a) s

/-- Insérer le mot `i` à la première entrée dans `b`. -/
def insere (b : Fin (d + 2) → ℕ) (i : Fin 3) : Site N → List (Pas (d + 2)) → List (Pas (d + 2))
  | x, [] => if boite x = b then mot x i else []
  | x, a :: s => if boite x = b then mot x i ++ a :: s else a :: insere b i (x + dep N a) s

/-- `δ^p` : les visites ajoutées par un mot. -/
def ajout (x : Site N) : Site N → ℕ := fun z => visites x (mot x 0) z - (Pi.single x 1 : Site N → ℕ) z

variable [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i)
-- Tous les théorèmes de cette section demandent des côtés au moins 4.
include hN

omit [∀ i, NeZero (N i)] hN in
/-- Coordonnée d'un pas sur son axe. -/
theorem g4_dep_axe (a : Pas (d + 2)) : dep N a a.1 = if a.2 then 1 else -1 := by
  unfold dep unite
  split_ifs <;> simp

omit [∀ i, NeZero (N i)] hN in
/-- Un pas ne change pas les coordonnées des autres axes. -/
theorem g4_dep_hors (a : Pas (d + 2)) (i : Fin (d + 2)) (h : i ≠ a.1) : dep N a i = 0 := by
  unfold dep unite
  split_ifs <;> simp [Pi.single_eq_of_ne h]

omit [∀ i, NeZero (N i)] hN in
/-- Un ou deux pas dans le sens choisi restent dans le bloc et ne franchissent pas la couture. -/
theorem g4_bloc_pas {n : ℕ} [NeZero n] (hn : 4 ≤ n) (z : ZMod n) {c k : ℕ}
    (hc : c = 4 ∧ k ≤ 2 ∨ c = 2 ∧ k ≤ 1) :
    bloc c n (z + k • (if sens c n z.val then (1 : ZMod n) else -1)).val = bloc c n z.val := by
  have hz : z.val < n := ZMod.val_lt z
  have hk : ((k : ZMod n)).val = k := ZMod.val_natCast_of_lt (by omega)
  by_cases hs : sens c n z.val = true
  · have h1 : z.val + 1 ≤ c * bloc c n z.val + c / 2 := of_decide_eq_true hs
    have h2 : z.val + k < n := by
      unfold bloc at h1
      rcases hc with ⟨rfl, hk2⟩ | ⟨rfl, hk2⟩ <;> omega
    rw [ite_eq_left hs, nsmul_one, ZMod.val_add_of_lt (by rw [hk]; exact h2), hk]
    unfold bloc at h1 ⊢
    rcases hc with ⟨rfl, hk2⟩ | ⟨rfl, hk2⟩ <;> omega
  · have h1 : ¬ z.val + 1 ≤ c * bloc c n z.val + c / 2 := fun h => hs (decide_eq_true h)
    have h2 : k ≤ z.val := by
      unfold bloc at h1
      rcases hc with ⟨rfl, hk2⟩ | ⟨rfl, hk2⟩ <;> omega
    have h3 : z + k • (-1 : ZMod n) = z - (k : ZMod n) := by
      rw [smul_neg, nsmul_one, sub_eq_add_neg]
    rw [ite_eq_right hs, h3, ZMod.val_sub (by rw [hk]; exact h2), hk]
    unfold bloc at h1 ⊢
    rcases hc with ⟨rfl, hk2⟩ | ⟨rfl, hk2⟩ <;> omega

/-- `omega` sur `bloc`, puis `ZMod.val_add_of_lt`. -/
theorem boite_pas (x : Site N) (k : ℕ) (hk : k ≤ 2) :
    boite (x + k • dep N (pasA x)) = boite x ∧ boite (x + k • dep N (pasA x) + dep N (pasB x)) = boite x := by
  have hA0 : dep N (pasA x) 0 = if sens 4 (N 0) (x 0).val then 1 else -1 := g4_dep_axe (pasA x)
  have hB1 : dep N (pasB x) 1 = if sens 2 (N 1) (x 1).val then 1 else -1 := g4_dep_axe (pasB x)
  have hA : ∀ i, i ≠ 0 → (k • dep N (pasA x)) i = 0 := fun i hi => by
    rw [Pi.smul_apply, g4_dep_hors (pasA x) i hi, smul_zero]
  have hB : ∀ i, i ≠ 1 → dep N (pasB x) i = 0 := fun i hi => g4_dep_hors (pasB x) i hi
  -- les deux coordonnées qui bougent restent dans leur bloc
  have h0 : bloc 4 (N 0) (x 0 + (k • dep N (pasA x)) 0).val = bloc 4 (N 0) (x 0).val := by
    rw [Pi.smul_apply, hA0]
    exact g4_bloc_pas (hN 0) (x 0) (Or.inl ⟨rfl, hk⟩)
  have h1 : bloc 2 (N 1) (x 1 + dep N (pasB x) 1).val = bloc 2 (N 1) (x 1).val := by
    have h := g4_bloc_pas (hN 1) (x 1) (c := 2) (k := 1) (Or.inr ⟨rfl, le_rfl⟩)
    rw [one_smul] at h
    rw [hB1]
    exact h
  constructor
  · funext i
    unfold boite
    by_cases hi0 : i = 0
    · subst hi0
      rw [ite_eq_left rfl, ite_eq_left rfl, Pi.add_apply]
      exact h0
    · rw [Pi.add_apply, hA i hi0, add_zero]
  · funext i
    unfold boite
    by_cases hi0 : i = 0
    · subst hi0
      rw [ite_eq_left rfl, ite_eq_left rfl, Pi.add_apply, Pi.add_apply, hB 0 (by simp), add_zero]
      exact h0
    · by_cases hi1 : i = 1
      · subst hi1
        rw [ite_eq_right hi0, ite_eq_left rfl, ite_eq_right hi0, ite_eq_left rfl, Pi.add_apply, Pi.add_apply, hA 1 hi0, add_zero]
        exact h1
      · rw [Pi.add_apply, Pi.add_apply, hA i hi0, hB i hi1, add_zero, add_zero]

omit [∀ i, NeZero (N i)] hN in
/-- Le pas opposé a le déplacement opposé. -/
theorem g4_dep_oppose (a : Pas (d + 2)) : dep N (oppose a) = -dep N a := by
  obtain ⟨μ, b⟩ := a
  cases b <;> simp [dep, oppose]

/-- Les sites d'un mot : `x + k A + j B`. Seuls `0 ≤ k ≤ 2` et `0 ≤ j ≤ 1` servent ; les coefficients sont entiers relatifs pour que les
quatre règles de déplacement ci-dessous n'aient pas de condition. -/
def g4_pos (x : Site N) (k j : ℤ) : Site N := x + k • dep N (pasA x) + j • dep N (pasB x)

omit [∀ i, NeZero (N i)] hN in
theorem g4_pos_zero (x : Site N) : g4_pos x 0 0 = x := by
  unfold g4_pos
  rw [zero_smul, zero_smul, add_zero, add_zero]

omit [∀ i, NeZero (N i)] hN in
/-- Le premier pas des trois mots. -/
theorem g4_pos_depart (x : Site N) : x + dep N (pasA x) = g4_pos x 1 0 := by
  unfold g4_pos
  rw [one_smul, zero_smul, add_zero]

omit [∀ i, NeZero (N i)] hN in
/-- Un pas `A`. -/
theorem g4_pos_A (x : Site N) (k j : ℤ) : g4_pos x k j + dep N (pasA x) = g4_pos x (k + 1) j := by
  unfold g4_pos
  rw [add_smul, one_smul]
  abel

omit [∀ i, NeZero (N i)] hN in
/-- Un pas opposé à `A`. -/
theorem g4_pos_A' (x : Site N) (k j : ℤ) : g4_pos x k j + dep N (oppose (pasA x)) = g4_pos x (k - 1) j := by
  unfold g4_pos
  rw [g4_dep_oppose, sub_smul, one_smul]
  abel

omit [∀ i, NeZero (N i)] hN in
/-- Un pas `B`. -/
theorem g4_pos_B (x : Site N) (k j : ℤ) : g4_pos x k j + dep N (pasB x) = g4_pos x k (j + 1) := by
  unfold g4_pos
  rw [add_smul, one_smul]
  abel

omit [∀ i, NeZero (N i)] hN in
/-- Un pas opposé à `B`. -/
theorem g4_pos_B' (x : Site N) (k j : ℤ) : g4_pos x k j + dep N (oppose (pasB x)) = g4_pos x k (j - 1) := by
  unfold g4_pos
  rw [g4_dep_oppose, sub_smul, one_smul]
  abel

/-- Les six sites d'un mot sont dans la boîte de `x`. -/
theorem g4_boite_pos (x : Site N) (k j : ℕ) (hk : k ≤ 2) (hj : j ≤ 1) : boite (g4_pos x k j) = boite x := by
  unfold g4_pos
  rw [natCast_zsmul, natCast_zsmul]
  obtain rfl | rfl : j = 0 ∨ j = 1 := by omega
  · rw [zero_smul, add_zero]
    exact (boite_pas hN x k hk).1
  · rw [one_smul]
    exact (boite_pas hN x k hk).2

omit [∀ i, NeZero (N i)] hN in
/-- Le mot `w₀`. -/
theorem g4_mot_zero (x : Site N) : mot x 0 = [pasA x, pasA x, oppose (pasA x), pasB x, pasA x, oppose (pasA x),
    oppose (pasA x), oppose (pasB x)] := rfl

omit [∀ i, NeZero (N i)] hN in
/-- Le mot `w₁`. -/
theorem g4_mot_un (x : Site N) : mot x 1 = [pasA x, pasA x, pasB x, oppose (pasA x), oppose (pasA x), pasA x,
    oppose (pasB x), oppose (pasA x)] := rfl

omit [∀ i, NeZero (N i)] hN in
/-- Le mot `w₂`. -/
theorem g4_mot_deux (x : Site N) : mot x 2 = [pasA x, pasB x, oppose (pasB x), pasA x, pasB x, oppose (pasA x),
    oppose (pasA x), oppose (pasB x)] := rfl

omit [∀ i, NeZero (N i)] hN in
/-- Les trois mots sont distincts : le deuxième ou le troisième pas change. -/
theorem g4_mot_injective (x : Site N) : Function.Injective (mot x) := by
  have hAB : pasA x ≠ pasB x := fun h => by simpa [pasA, pasB] using congrArg Prod.fst h
  have hAB' : oppose (pasA x) ≠ pasB x := fun h => by simpa [pasA, pasB, oppose] using congrArg Prod.fst h
  intro i j h
  fin_cases i <;> fin_cases j <;> first
    | rfl
    | (exfalso
       simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g4_mot_zero, g4_mot_un, g4_mot_deux, List.cons.injEq] at h
       tauto)

omit [∀ i, NeZero (N i)] hN in
/-- « Tous les sites de la marche sont dans la boîte `b` » se lit pas à pas. -/
theorem g4_dans_cons (b : Fin (d + 2) → ℕ) (x : Site N) (a : Pas (d + 2)) (m : List (Pas (d + 2))) :
    (∀ s, s <+: a :: m → boite (arrivee x s) = b) ↔ boite x = b ∧ ∀ s, s <+: m → boite (arrivee (x + dep N a) s) = b := by
  constructor
  · intro h
    exact ⟨h [] List.nil_prefix, fun s hs => h (a :: s) (List.cons_prefix_cons.2 ⟨rfl, hs⟩)⟩
  · rintro ⟨h0, h⟩ s hs
    cases s with
    | nil => exact h0
    | cons c s =>
      obtain ⟨rfl, hs'⟩ := List.cons_prefix_cons.1 hs
      exact h s hs'

omit [∀ i, NeZero (N i)] hN in
/-- Même chose pour la marche vide. -/
theorem g4_dans_nil (b : Fin (d + 2) → ℕ) (x : Site N) :
    (∀ s : List (Pas (d + 2)), s <+: [] → boite (arrivee x s) = b) ↔ boite x = b := by
  constructor
  · intro h
    exact h [] List.nil_prefix
  · intro h s hs
    rw [List.prefix_nil.1 hs]
    exact h

omit [∀ i, NeZero (N i)] hN in
/-- Les visites d'un mot, arrivée non comprise : une en `x`, `x + 2A`, `x + B`, `x + 2A + B`, deux en `x + A`, `x + A + B`. -/
theorem g4_visites_mot (x : Site N) (i : Fin 3) (s : List (Pas (d + 2))) :
    visites x (mot x i ++ s) = (Pi.single x 1 + 2 • Pi.single (g4_pos x 1 0) 1 + Pi.single (g4_pos x 2 0) 1
      + Pi.single (g4_pos x 0 1) 1 + 2 • Pi.single (g4_pos x 1 1) 1 + Pi.single (g4_pos x 2 1) 1) + visites x s := by
  fin_cases i <;>
  · simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g4_mot_zero, g4_mot_un, g4_mot_deux, List.cons_append,
      List.nil_append, visites, g4_pos_depart, g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_B', g4_pos_zero, Int.reduceAdd,
      Int.reduceSub, zero_add]
    abel

omit [∀ i, NeZero (N i)] hN in
/-- `δ^x` sous forme explicite. -/
theorem g4_ajout (x : Site N) :
    ajout x = Pi.single x 1 + 2 • Pi.single (g4_pos x 1 0) 1 + Pi.single (g4_pos x 2 0) 1
      + Pi.single (g4_pos x 0 1) 1 + 2 • Pi.single (g4_pos x 1 1) 1 + Pi.single (g4_pos x 2 1) 1 := by
  funext z
  have h := congrFun (g4_visites_mot x 0 []) z
  rw [List.append_nil] at h
  unfold ajout
  rw [h, Pi.add_apply]
  exact Nat.add_sub_cancel _ _

/-- Lemme 5 (a), (b). -/
theorem mot_proprietes (x : Site N) :
    Function.Injective (mot x) ∧ ∀ i, (mot x i).length = 8 ∧ arrivee x (mot x i) = x ∧
      (∀ s, visites x (mot x i ++ s) = ajout x + visites x s) ∧ ∀ s, s <+: mot x i → boite (arrivee x s) = boite x := by
  refine ⟨g4_mot_injective x, fun i => ⟨?_, ?_, ?_, ?_⟩⟩
  · -- longueur
    fin_cases i <;> rfl
  · -- le mot est fermé
    fin_cases i <;>
      simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g4_mot_zero, g4_mot_un, g4_mot_deux, arrivee, g4_pos_depart,
        g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_B', g4_pos_zero, Int.reduceAdd, Int.reduceSub, zero_add]
  · -- visites
    intro s
    rw [g4_ajout]
    exact g4_visites_mot x i s
  · -- le mot reste dans la boîte : elle contient les cinq autres sites
    have h10 : boite (g4_pos x 1 0) = boite x := g4_boite_pos hN x 1 0 (by omega) (by omega)
    have h20 : boite (g4_pos x 2 0) = boite x := g4_boite_pos hN x 2 0 (by omega) (by omega)
    have h01 : boite (g4_pos x 0 1) = boite x := g4_boite_pos hN x 0 1 (by omega) (by omega)
    have h11 : boite (g4_pos x 1 1) = boite x := g4_boite_pos hN x 1 1 (by omega) (by omega)
    have h21 : boite (g4_pos x 2 1) = boite x := g4_boite_pos hN x 2 1 (by omega) (by omega)
    fin_cases i <;>
      simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g4_mot_zero, g4_mot_un, g4_mot_deux, g4_dans_cons, g4_dans_nil,
        g4_pos_depart, g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_B', g4_pos_zero, Int.reduceAdd, Int.reduceSub, zero_add,
        h10, h20, h01, h11, h21, and_self]

omit [∀ i, NeZero (N i)] hN in
/-- Équation (1) : le transport du pas opposé est l'inverse. -/
theorem g4_transport_oppose (U : ChampU N) (y : Site N) (a : Pas (d + 2)) :
    transport U (y + dep N a) (oppose a) = (transport U y a)⁻¹ := by
  obtain ⟨μ, b⟩ := a
  cases b
  · simp only [transport, dep, oppose, Bool.not_false, Bool.false_eq_true, ite_false, ite_true, inv_inv, sub_eq_add_neg]
  · simp only [transport, dep, oppose, Bool.not_true, Bool.false_eq_true, ite_false, ite_true, add_sub_cancel_right]

omit [∀ i, NeZero (N i)] hN in
/-- Équation (1) le long d'un mot, axe 0. -/
theorem g4_transport_A' (U : ChampU N) (x : Site N) (k j : ℤ) :
    transport U (g4_pos x k j) (oppose (pasA x)) = (transport U (g4_pos x (k - 1) j) (pasA x))⁻¹ := by
  have h := g4_transport_oppose U (g4_pos x (k - 1) j) (pasA x)
  rwa [g4_pos_A, sub_add_cancel] at h

omit [∀ i, NeZero (N i)] hN in
/-- Équation (1) le long d'un mot, axe 1. -/
theorem g4_transport_B' (U : ChampU N) (x : Site N) (k j : ℤ) :
    transport U (g4_pos x k j) (oppose (pasB x)) = (transport U (g4_pos x k (j - 1)) (pasB x))⁻¹ := by
  have h := g4_transport_oppose U (g4_pos x k (j - 1)) (pasB x)
  rwa [g4_pos_B, sub_add_cancel] at h

omit [∀ i, NeZero (N i)] hN in
/-- `h₀`, allers et retours simplifiés : le tour de la plaquette `x`, `x + A`, `x + A + B`, `x + B`. -/
theorem g4_hol_mot_zero (U : ChampU N) (x : Site N) :
    hol U x (mot x 0) = transport U x (pasA x) * transport U (g4_pos x 1 0) (pasB x)
      * (transport U (g4_pos x 0 1) (pasA x))⁻¹ * (transport U x (pasB x))⁻¹ := by
  simp only [g4_mot_zero, hol, g4_transport_A', g4_transport_B', g4_pos_depart, g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_zero,
    Int.reduceAdd, Int.reduceSub, zero_add]
  group

omit [∀ i, NeZero (N i)] hN in
/-- `h₁`, allers et retours simplifiés : le tour de la plaquette suivante, `x + A`, `x + 2A`, `x + 2A + B`, `x + A + B`, vu de `x`. -/
theorem g4_hol_mot_un (U : ChampU N) (x : Site N) :
    hol U x (mot x 1) = transport U x (pasA x) * transport U (g4_pos x 1 0) (pasA x) * transport U (g4_pos x 2 0) (pasB x)
      * (transport U (g4_pos x 1 1) (pasA x))⁻¹ * (transport U (g4_pos x 1 0) (pasB x))⁻¹ * (transport U x (pasA x))⁻¹ := by
  simp only [g4_mot_un, hol, g4_transport_A', g4_transport_B', g4_pos_depart, g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_B',
    g4_pos_zero, Int.reduceAdd, Int.reduceSub, zero_add]
  group

omit [∀ i, NeZero (N i)] hN in
/-- `h₂`, allers et retours simplifiés : le tour des deux plaquettes réunies. -/
theorem g4_hol_mot_deux (U : ChampU N) (x : Site N) :
    hol U x (mot x 2) = transport U x (pasA x) * transport U (g4_pos x 1 0) (pasA x) * transport U (g4_pos x 2 0) (pasB x)
      * (transport U (g4_pos x 1 1) (pasA x))⁻¹ * (transport U (g4_pos x 0 1) (pasA x))⁻¹ * (transport U x (pasB x))⁻¹ := by
  simp only [g4_mot_deux, hol, g4_transport_A', g4_transport_B', g4_pos_depart, g4_pos_A, g4_pos_A', g4_pos_B, g4_pos_B',
    g4_pos_zero, Int.reduceAdd, Int.reduceSub, zero_add]
  group

/-- Lemme 5 (c). `group`. -/
theorem hol_mot (U : ChampU N) (x : Site N) : hol U x (mot x 2) = hol U x (mot x 1) * hol U x (mot x 0) := by
  rw [g4_hol_mot_zero, g4_hol_mot_un, g4_hol_mot_deux]
  group

/-- Les deux liens libres : entre `x` et `x + B`, entre `x + 2A` et `x + 2A + B`. -/
def lienUn (x : Site N) : Lien N := if (pasB x).2 then (x, 1) else (x + dep N (pasB x), 1)
def lienDeux (x : Site N) : Lien N :=
  let e := x + 2 • dep N (pasA x)
  if (pasB x).2 then (e, 1) else (e + dep N (pasB x), 1)

/-- Le lien que lit le pas `a` depuis `y`. -/
def g4_lien (y : Site N) (a : Pas (d + 2)) : Lien N := if a.2 then (y, a.1) else (y + dep N a, a.1)

omit [∀ i, NeZero (N i)] hN in
/-- Un transport lit un seul lien. -/
theorem g4_transport_lien (U : ChampU N) (y : Site N) (a : Pas (d + 2)) :
    transport U y a = if a.2 then U (g4_lien y a) else (U (g4_lien y a))⁻¹ := by
  obtain ⟨μ, b⟩ := a
  cases b
  · simp only [transport, g4_lien, dep, Bool.false_eq_true, ite_false, sub_eq_add_neg]
  · simp only [transport, g4_lien, ite_true]

omit [∀ i, NeZero (N i)] hN in
/-- L'axe du lien lu est celui du pas. -/
theorem g4_lien_axe (y : Site N) (a : Pas (d + 2)) : (g4_lien y a).2 = a.1 := by
  unfold g4_lien
  split_ifs <;> rfl

omit [∀ i, NeZero (N i)] hN in
/-- Le même pas depuis deux sites différents lit deux liens différents. -/
theorem g4_lien_ne (a : Pas (d + 2)) {y z : Site N} (h : y ≠ z) : g4_lien y a ≠ g4_lien z a := by
  intro h'
  unfold g4_lien at h'
  split_ifs at h'
  · exact h (congrArg Prod.fst h')
  · exact h (add_right_cancel (congrArg Prod.fst h'))

omit [∀ i, NeZero (N i)] hN in
/-- Changer un lien que le pas ne lit pas ne change pas le transport. -/
theorem g4_transport_update (U : ChampU N) (y : Site N) (a : Pas (d + 2)) (l : Lien N) (u : SU2) (h : g4_lien y a ≠ l) :
    transport (Function.update U l u) y a = transport U y a := by
  rw [g4_transport_lien, g4_transport_lien, Function.update_of_ne h]

omit [∀ i, NeZero (N i)] hN in
/-- `lienUn x` est lu par le pas `B` depuis `x`. -/
theorem g4_lienUn (x : Site N) : lienUn x = g4_lien x (pasB x) := rfl

omit [∀ i, NeZero (N i)] hN in
/-- `lienDeux x` est lu par le pas `B` depuis `x + 2A`. -/
theorem g4_lienDeux (x : Site N) : lienDeux x = g4_lien (g4_pos x 2 0) (pasB x) := by
  have h : g4_pos x 2 0 = x + 2 • dep N (pasA x) := by
    unfold g4_pos
    rw [zero_smul, add_zero, two_smul, two_smul]
  rw [h]
  rfl

omit [∀ i, NeZero (N i)] in
/-- `x`, `x + A`, `x + 2A` sont distincts : le côté de l'axe 0 dépasse 2. -/
theorem g4_pos_ne (x : Site N) {k k' : ℤ} (hk : k ≠ k') (h2 : |k - k'| ≤ 2) : g4_pos x k 0 ≠ g4_pos x k' 0 := by
  intro h
  have hA : dep N (pasA x) 0 = if (pasA x).2 then 1 else -1 := g4_dep_axe (pasA x)
  have h0 := congrFun h 0
  unfold g4_pos at h0
  rw [zero_smul, add_zero, add_zero, Pi.add_apply, Pi.add_apply, Pi.smul_apply, Pi.smul_apply, hA] at h0
  have h1 : k • (if (pasA x).2 then (1 : ZMod (N 0)) else -1) = k' • (if (pasA x).2 then (1 : ZMod (N 0)) else -1) :=
    add_left_cancel h0
  have h3 : ((k - k' : ℤ) : ZMod (N 0)) = 0 := by
    rw [Int.cast_sub, sub_eq_zero]
    split_ifs at h1
    · rwa [zsmul_one, zsmul_one] at h1
    · rwa [smul_neg, smul_neg, zsmul_one, zsmul_one, neg_inj] at h1
  have h4 : ((N 0 : ℕ) : ℤ) ∣ k - k' := (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 h3
  have h5 : |k - k'| < ((N 0 : ℕ) : ℤ) := by
    have := hN 0
    omega
  exact hk (sub_eq_zero.1 (Int.eq_zero_of_abs_lt_dvd h4 h5))

/-- Lemme 5 (d) : `u` (ou son inverse) apparaît une fois dans `h₀` et pas dans `h₁` ; `u'` une fois dans `h₁` et pas dans `h₀`. -/
theorem hol_mot_liens (U : ChampU N) (x : Site N) :
    ∃ (K K' K'' : SU2) (inv : Bool), ∀ u u' : SU2,
      let U' := Function.update (Function.update U (lienUn x) u) (lienDeux x) u'
      hol U' x (mot x 0) = K * (if inv then u⁻¹ else u) ∧ hol U' x (mot x 1) = K' * (if inv then u' else u'⁻¹) * K'' := by
  refine ⟨transport U x (pasA x) * transport U (g4_pos x 1 0) (pasB x) * (transport U (g4_pos x 0 1) (pasA x))⁻¹,
    transport U x (pasA x) * transport U (g4_pos x 1 0) (pasA x),
    (transport U (g4_pos x 1 1) (pasA x))⁻¹ * (transport U (g4_pos x 1 0) (pasB x))⁻¹ * (transport U x (pasA x))⁻¹,
    (pasB x).2, fun u u' => ?_⟩
  intro U'
  have hU' : U' = Function.update (Function.update U (g4_lien x (pasB x)) u) (g4_lien (g4_pos x 2 0) (pasB x)) u' := by
    rw [← g4_lienUn, ← g4_lienDeux]
  -- `x`, `x + A`, `x + 2A` sont distincts
  have h10 : g4_pos x 1 0 ≠ x := by
    have h := g4_pos_ne hN x (k := 1) (k' := 0) (by norm_num) (by norm_num)
    rwa [g4_pos_zero] at h
  have h12 : g4_pos x 1 0 ≠ g4_pos x 2 0 := g4_pos_ne hN x (by norm_num) (by norm_num)
  have h02 : x ≠ g4_pos x 2 0 := by
    have h := g4_pos_ne hN x (k := 0) (k' := 2) (by norm_num) (by norm_num)
    rwa [g4_pos_zero] at h
  -- les liens d'axe 0 ne changent pas
  have hA : ∀ y : Site N, transport U' y (pasA x) = transport U y (pasA x) := by
    intro y
    have hne : ∀ z : Site N, g4_lien y (pasA x) ≠ g4_lien z (pasB x) := by
      intro z h
      have h' := congrArg Prod.snd h
      rw [g4_lien_axe, g4_lien_axe] at h'
      exact absurd h' (by simp [pasA, pasB])
    rw [hU', g4_transport_update _ _ _ _ _ (hne _), g4_transport_update _ _ _ _ _ (hne _)]
  -- le lien d'axe 1 du milieu non plus
  have hB1 : transport U' (g4_pos x 1 0) (pasB x) = transport U (g4_pos x 1 0) (pasB x) := by
    rw [hU', g4_transport_update _ _ _ _ _ (g4_lien_ne _ h12), g4_transport_update _ _ _ _ _ (g4_lien_ne _ h10)]
  -- les deux autres sont les liens libres
  have hB0 : transport U' x (pasB x) = if (pasB x).2 then u else u⁻¹ := by
    rw [hU', g4_transport_update _ _ _ _ _ (g4_lien_ne _ h02), g4_transport_lien, Function.update_self]
  have hB2 : transport U' (g4_pos x 2 0) (pasB x) = if (pasB x).2 then u' else u'⁻¹ := by
    rw [hU', g4_transport_lien, Function.update_self]
  constructor
  · rw [g4_hol_mot_zero, hA, hA, hB1, hB0]
    cases (pasB x).2
    · simp only [Bool.false_eq_true, ite_false, inv_inv]
    · simp only [ite_true]
  · rw [g4_hol_mot_un, hA, hA, hA, hB1, hB2]
    simp only [mul_assoc]

omit [∀ i, NeZero (N i)] hN in
/-- Le départ est visité. -/
theorem g4_visites_depart (x : Site N) (s : List (Pas (d + 2))) : visites x s x ≠ 0 := by
  cases s with
  | nil => simp [visites]
  | cons a s => simp [visites]

/-- Une holonomie ne lit que des liens dont l'origine est sur la marche. -/
theorem hol_ailleurs (U : ChampU N) (x : Site N) (s : List (Pas (d + 2))) (l : Lien N) (u : SU2)
    (hl : visites x s l.1 = 0) : hol (Function.update U l u) x s = hol U x s := by
  induction s generalizing x with
  | nil => rfl
  | cons a s ih =>
    have h0 : (Pi.single x 1 : Site N → ℕ) l.1 + visites (x + dep N a) s l.1 = 0 := hl
    have h1 : visites (x + dep N a) s l.1 = 0 := (Nat.add_eq_zero_iff.1 h0).2
    have hx : l.1 ≠ x := by
      intro h
      rw [h, Pi.single_eq_same] at h0
      omega
    have hy : l.1 ≠ x + dep N a := by
      intro h
      rw [h] at h1
      exact g4_visites_depart _ _ h1
    -- le premier pas ne lit pas `l`
    have hla : g4_lien x a ≠ l := by
      intro h
      unfold g4_lien at h
      split_ifs at h
      · exact hx (congrArg Prod.fst h).symm
      · exact hy (congrArg Prod.fst h).symm
    show transport (Function.update U l u) x a * hol (Function.update U l u) (x + dep N a) s
      = transport U x a * hol U (x + dep N a) s
    rw [g4_transport_update U x a l u hla, ih (x + dep N a) h1]

omit [∀ i, NeZero (N i)] hN in
/-- L'arrivée d'une marche mise bout à bout. -/
theorem g4_arrivee_append (x : Site N) (s t : List (Pas (d + 2))) : arrivee x (s ++ t) = arrivee (arrivee x s) t := by
  induction s generalizing x with
  | nil => rfl
  | cons a s ih => exact ih (x + dep N a)

-- Les fonctions `insere`, `entree`, `touche`, `commence`, selon que l'on est déjà dans la boîte `b` (`_ici`) ou pas encore (`_plus_loin`).

omit [∀ i, NeZero (N i)] hN in
theorem g4_insere_ici (b : Fin (d + 2) → ℕ) (i : Fin 3) (x : Site N) (s : List (Pas (d + 2))) (h : boite x = b) :
    insere b i x s = mot x i ++ s := by
  cases s with
  | nil => rw [insere, ite_eq_left h, List.append_nil]
  | cons a s => rw [insere, ite_eq_left h]

omit [∀ i, NeZero (N i)] hN in
theorem g4_insere_plus_loin (b : Fin (d + 2) → ℕ) (i : Fin 3) (x : Site N) (a : Pas (d + 2)) (s : List (Pas (d + 2)))
    (h : boite x ≠ b) : insere b i x (a :: s) = a :: insere b i (x + dep N a) s := by
  rw [insere, ite_eq_right h]

omit [∀ i, NeZero (N i)] hN in
theorem g4_entree_ici (b : Fin (d + 2) → ℕ) (x : Site N) (s : List (Pas (d + 2))) (h : boite x = b) : entree b x s = x := by
  cases s with
  | nil => rfl
  | cons a s => rw [entree, ite_eq_left h]

omit [∀ i, NeZero (N i)] hN in
theorem g4_entree_plus_loin (b : Fin (d + 2) → ℕ) (x : Site N) (a : Pas (d + 2)) (s : List (Pas (d + 2)))
    (h : boite x ≠ b) : entree b x (a :: s) = entree b (x + dep N a) s := by
  rw [entree, ite_eq_right h]

omit [∀ i, NeZero (N i)] hN in
theorem g4_touche_plus_loin (b : Fin (d + 2) → ℕ) (x : Site N) (a : Pas (d + 2)) (s : List (Pas (d + 2)))
    (h : boite x ≠ b) : touche b x (a :: s) ↔ touche b (x + dep N a) s :=
  or_iff_right h

omit [∀ i, NeZero (N i)] hN in
theorem g4_commence_ici (b : Fin (d + 2) → ℕ) (x : Site N) (s : List (Pas (d + 2))) (h : boite x = b) :
    commence b x s ↔ debut x s := by
  cases s with
  | nil =>
    refine ⟨fun h' => h'.elim, ?_⟩
    rintro ⟨i, hi⟩
    have h' := List.prefix_nil.1 hi
    fin_cases i <;> exact absurd h' (List.cons_ne_nil _ _)
  | cons a s => rw [commence, ite_eq_left h]

omit [∀ i, NeZero (N i)] hN in
theorem g4_commence_plus_loin (b : Fin (d + 2) → ℕ) (x : Site N) (a : Pas (d + 2)) (s : List (Pas (d + 2)))
    (h : boite x ≠ b) : commence b x (a :: s) ↔ commence b (x + dep N a) s := by
  rw [commence, ite_eq_right h]

omit [∀ i, NeZero (N i)] hN in
/-- Le point d'entrée est dans la boîte. -/
theorem g4_boite_entree (b : Fin (d + 2) → ℕ) (x : Site N) (s : List (Pas (d + 2))) (h : touche b x s) :
    boite (entree b x s) = b := by
  induction s generalizing x with
  | nil => exact h
  | cons a s ih =>
    by_cases hx : boite x = b
    · rw [g4_entree_ici b x _ hx, hx]
    · rw [g4_entree_plus_loin b x a s hx]
      exact ih _ ((g4_touche_plus_loin b x a s hx).1 h)

/-- Lemme 5 bis, (a), (b) et (c). Pour (c), le pas délicat est `commence` pour une boîte touchée avant `b`. Tous par récurrence sur `s`. -/
theorem insere_proprietes (b : Fin (d + 2) → ℕ) (i : Fin 3) (x : Site N) (s : List (Pas (d + 2))) (h : touche b x s) :
    (insere b i x s).length = s.length + 8 ∧ arrivee x (insere b i x s) = arrivee x s ∧ commence b x (insere b i x s) ∧
      visites x (insere b i x s) = visites x s + ajout (entree b x s) := by
  -- le cas où l'on est déjà dans la boîte
  have ici : ∀ (x : Site N) (s : List (Pas (d + 2))), boite x = b →
      (insere b i x s).length = s.length + 8 ∧ arrivee x (insere b i x s) = arrivee x s ∧ commence b x (insere b i x s) ∧
        visites x (insere b i x s) = visites x s + ajout (entree b x s) := by
    intro x s hx
    obtain ⟨hl, ha, hv, -⟩ := (mot_proprietes hN x).2 i
    rw [g4_insere_ici b i x s hx, g4_entree_ici b x s hx]
    refine ⟨?_, ?_, (g4_commence_ici b x _ hx).2 ⟨i, List.prefix_append _ _⟩, ?_⟩
    · rw [List.length_append, hl, add_comm]
    · rw [g4_arrivee_append, ha]
    · rw [hv]
      exact add_comm _ _
  induction s generalizing x with
  | nil => exact ici x [] h
  | cons a s ih =>
    by_cases hx : boite x = b
    · exact ici x (a :: s) hx
    · obtain ⟨h1, h2, h3, h4⟩ := ih (x + dep N a) ((g4_touche_plus_loin b x a s hx).1 h)
      rw [g4_insere_plus_loin b i x a s hx, g4_entree_plus_loin b x a s hx]
      refine ⟨?_, h2, (g4_commence_plus_loin b x a _ hx).2 h3, ?_⟩
      · rw [List.length_cons, List.length_cons, h1]
      · show Pi.single x 1 + visites (x + dep N a) (insere b i (x + dep N a) s)
          = Pi.single x 1 + visites (x + dep N a) s + ajout (entree b (x + dep N a) s)
        rw [h4, add_assoc]

theorem insere_injective (b : Fin (d + 2) → ℕ) (x : Site N) :
    ∀ (i j : Fin 3) (s t : List (Pas (d + 2))), touche b x s → touche b x t → insere b i x s = insere b j x t → i = j ∧ s = t := by
  intro i j s
  -- le cas où l'on est déjà dans la boîte
  have ici : ∀ (x : Site N) (s t : List (Pas (d + 2))), boite x = b → insere b i x s = insere b j x t → i = j ∧ s = t := by
    intro x s t hx h
    rw [g4_insere_ici b i x s hx, g4_insere_ici b j x t hx] at h
    obtain ⟨hinj, hmot⟩ := mot_proprietes hN x
    obtain ⟨h1, h2⟩ := List.append_inj h ((hmot i).1.trans (hmot j).1.symm)
    exact ⟨hinj h1, h2⟩
  induction s generalizing x with
  | nil => exact fun t hs _ h => ici x [] t hs h
  | cons a s ih =>
    intro t hs ht h
    by_cases hx : boite x = b
    · exact ici x (a :: s) t hx h
    · cases t with
      | nil => exact absurd ht hx
      | cons c t =>
        rw [g4_insere_plus_loin b i x a s hx, g4_insere_plus_loin b j x c t hx, List.cons.injEq] at h
        obtain ⟨rfl, h'⟩ := h
        obtain ⟨hij, hst⟩ := ih (x + dep N a) t ((g4_touche_plus_loin b x a s hx).1 hs) ((g4_touche_plus_loin b x a t hx).1 ht) h'
        exact ⟨hij, by rw [hst]⟩

omit [∀ i, NeZero (N i)] hN in
/-- Toucher `b`, c'est avoir un site dans `b`. -/
theorem g4_touche_iff (b : Fin (d + 2) → ℕ) (x : Site N) (m : List (Pas (d + 2))) :
    touche b x m ↔ ∃ s, s <+: m ∧ boite (arrivee x s) = b := by
  induction m generalizing x with
  | nil =>
    constructor
    · exact fun h => ⟨[], List.nil_prefix, h⟩
    · rintro ⟨s, hs, h⟩
      rw [List.prefix_nil.1 hs] at h
      exact h
  | cons a m ih =>
    constructor
    · rintro (h | h)
      · exact ⟨[], List.nil_prefix, h⟩
      · obtain ⟨s, hs, h'⟩ := (ih (x + dep N a)).1 h
        exact ⟨a :: s, List.cons_prefix_cons.2 ⟨rfl, hs⟩, h'⟩
    · rintro ⟨s, hs, h⟩
      cases s with
      | nil => exact Or.inl h
      | cons c s =>
        obtain ⟨rfl, hs'⟩ := List.cons_prefix_cons.1 hs
        exact Or.inr ((ih _).2 ⟨s, hs', h⟩)

/-- Un mot de `x` ne touche que la boîte de `x`. -/
theorem g4_mot_touche (x : Site N) (i : Fin 3) (b : Fin (d + 2) → ℕ) (h : boite x ≠ b) : ¬ touche b x (mot x i) := by
  rw [g4_touche_iff]
  rintro ⟨s, hs, hb⟩
  exact h ((((mot_proprietes hN x).2 i).2.2.2 s hs).symm.trans hb)

omit [∀ i, NeZero (N i)] hN in
/-- Une marche `m` qui évite `b` ne compte pas : toucher `b` se décide après elle. -/
theorem g4_touche_append (b : Fin (d + 2) → ℕ) (x : Site N) (m t : List (Pas (d + 2))) (h : ¬ touche b x m) :
    touche b x (m ++ t) ↔ touche b (arrivee x m) t := by
  induction m generalizing x with
  | nil => exact Iff.rfl
  | cons a m ih =>
    have hx : boite x ≠ b := fun hx => h (Or.inl hx)
    have h' : ¬ touche b (x + dep N a) m := fun h' => h (Or.inr h')
    exact (g4_touche_plus_loin b x a (m ++ t) hx).trans (ih (x + dep N a) h')

omit [∀ i, NeZero (N i)] hN in
/-- De même, commencer un mot en `b` se décide après une marche `m` qui évite `b`. -/
theorem g4_commence_append (b : Fin (d + 2) → ℕ) (x : Site N) (m t : List (Pas (d + 2))) (h : ¬ touche b x m) :
    commence b x (m ++ t) ↔ commence b (arrivee x m) t := by
  induction m generalizing x with
  | nil => exact Iff.rfl
  | cons a m ih =>
    have hx : boite x ≠ b := fun hx => h (Or.inl hx)
    have h' : ¬ touche b (x + dep N a) m := fun h' => h (Or.inr h')
    exact (g4_commence_plus_loin b x a (m ++ t) hx).trans (ih (x + dep N a) h')

omit [∀ i, NeZero (N i)] hN in
/-- Le pas délicat du lemme 5 bis (c) : une marche `m` qui évite `b` est un début de `s` si et seulement si c'est un début de `s` après
insertion dans `b`, car l'insertion a lieu après elle. -/
theorem g4_prefixe_insere (b : Fin (d + 2) → ℕ) (i : Fin 3) (x : Site N) (m s : List (Pas (d + 2))) (h : ¬ touche b x m) :
    m <+: insere b i x s ↔ m <+: s := by
  induction m generalizing x s with
  | nil => exact ⟨fun _ => List.nil_prefix, fun _ => List.nil_prefix⟩
  | cons c m ih =>
    have hx : boite x ≠ b := fun hx => h (Or.inl hx)
    have h' : ¬ touche b (x + dep N c) m := fun h' => h (Or.inr h')
    cases s with
    | nil => rw [insere, ite_eq_right hx]
    | cons a s =>
      rw [g4_insere_plus_loin b i x a s hx, List.cons_prefix_cons, List.cons_prefix_cons]
      refine and_congr_right fun hca => ?_
      subst hca
      exact ih (x + dep N c) s h'

/-- Un mot n'ajoute de visites que dans la boîte de son départ. -/
theorem g4_ajout_ailleurs (p z : Site N) (h : boite z ≠ boite p) : ajout p z = 0 := by
  have h00 : z ≠ p := fun hz => h (congrArg boite hz)
  have h10 : z ≠ g4_pos p 1 0 := fun hz => h (hz ▸ g4_boite_pos hN p 1 0 (by omega) (by omega))
  have h20 : z ≠ g4_pos p 2 0 := fun hz => h (hz ▸ g4_boite_pos hN p 2 0 (by omega) (by omega))
  have h01 : z ≠ g4_pos p 0 1 := fun hz => h (hz ▸ g4_boite_pos hN p 0 1 (by omega) (by omega))
  have h11 : z ≠ g4_pos p 1 1 := fun hz => h (hz ▸ g4_boite_pos hN p 1 1 (by omega) (by omega))
  have h21 : z ≠ g4_pos p 2 1 := fun hz => h (hz ▸ g4_boite_pos hN p 2 1 (by omega) (by omega))
  rw [g4_ajout]
  simp only [Pi.add_apply, Pi.smul_apply, Pi.single_eq_of_ne h00, Pi.single_eq_of_ne h10, Pi.single_eq_of_ne h20,
    Pi.single_eq_of_ne h01, Pi.single_eq_of_ne h11, Pi.single_eq_of_ne h21, smul_zero, add_zero]

theorem insere_autres (b b' : Fin (d + 2) → ℕ) (hb : b' ≠ b) (i : Fin 3) (x : Site N) (s : List (Pas (d + 2))) (h : touche b x s) :
    (touche b' x (insere b i x s) ↔ touche b' x s) ∧ (commence b' x (insere b i x s) ↔ commence b' x s) ∧
      ∑ z with boite z = b', visites x (insere b i x s) z = ∑ z with boite z = b', visites x s z := by
  refine ⟨?_, ?_, ?_⟩
  · -- toucher `b'`
    have ici : ∀ (x : Site N) (s : List (Pas (d + 2))), boite x = b → (touche b' x (insere b i x s) ↔ touche b' x s) := by
      intro x s hx
      rw [g4_insere_ici b i x s hx, g4_touche_append b' x _ s (g4_mot_touche hN x i b' (fun h' => hb (h'.symm.trans hx))),
        ((mot_proprietes hN x).2 i).2.1]
    induction s generalizing x with
    | nil => exact ici x [] h
    | cons a s ih =>
      by_cases hx : boite x = b
      · exact ici x (a :: s) hx
      · rw [g4_insere_plus_loin b i x a s hx]
        exact or_congr Iff.rfl (ih (x + dep N a) ((g4_touche_plus_loin b x a s hx).1 h))
  · -- commencer un mot en `b'`
    have ici : ∀ (x : Site N) (s : List (Pas (d + 2))), boite x = b → (commence b' x (insere b i x s) ↔ commence b' x s) := by
      intro x s hx
      rw [g4_insere_ici b i x s hx, g4_commence_append b' x _ s (g4_mot_touche hN x i b' (fun h' => hb (h'.symm.trans hx))),
        ((mot_proprietes hN x).2 i).2.1]
    induction s generalizing x with
    | nil => exact ici x [] h
    | cons a s ih =>
      by_cases hx : boite x = b
      · exact ici x (a :: s) hx
      · by_cases hx' : boite x = b'
        · -- `b'` est touchée avant `b` : le mot lu en `x` reste dans `b'`, donc s'achève avant l'insertion
          rw [g4_commence_ici b' x _ hx', g4_commence_ici b' x _ hx']
          exact exists_congr fun j => g4_prefixe_insere b i x (mot x j) (a :: s) (g4_mot_touche hN x j b hx)
        · rw [g4_insere_plus_loin b i x a s hx, g4_commence_plus_loin b' x a _ hx', g4_commence_plus_loin b' x a _ hx']
          exact ih (x + dep N a) ((g4_touche_plus_loin b x a s hx).1 h)
  · -- les visites dans `b'`
    refine Finset.sum_congr rfl fun z hz => ?_
    have hz' : boite z = b' := (Finset.mem_filter.1 hz).2
    rw [(insere_proprietes hN b i x s h).2.2.2, Pi.add_apply, g4_ajout_ailleurs hN (entree b x s) z, add_zero]
    rw [hz', g4_boite_entree b x s h]
    exact hb

omit [∀ i, NeZero (N i)] hN in
/-- Un bloc d'axe 0 a au plus 7 sites, un bloc d'axe 1 au plus 3. -/
theorem g4_bloc_taille {n v : ℕ} (hn : 4 ≤ n) (hv : v < n) :
    (4 * bloc 4 n v ≤ v ∧ v < 4 * bloc 4 n v + 7) ∧ 2 * bloc 2 n v ≤ v ∧ v < 2 * bloc 2 n v + 3 := by
  unfold bloc
  omega

/-- Une boîte a au plus 21 sites : injection dans `Fin 7 × Fin 3`. -/
theorem carte_boite (b : Fin (d + 2) → ℕ) : (Finset.univ.filter fun x : Site N => boite x = b).card ≤ 21 := by
  -- ce que dit `boite x = b`, coordonnée par coordonnée
  have h0 : ∀ x : Site N, boite x = b → 4 * b 0 ≤ (x 0).val ∧ (x 0).val < 4 * b 0 + 7 := by
    intro x hx
    have h : b 0 = bloc 4 (N 0) (x 0).val := by rw [← hx]; rfl
    rw [h]
    exact (g4_bloc_taille (hN 0) (ZMod.val_lt (x 0))).1
  have h1 : ∀ x : Site N, boite x = b → 2 * b 1 ≤ (x 1).val ∧ (x 1).val < 2 * b 1 + 3 := by
    intro x hx
    have h : b 1 = bloc 2 (N 1) (x 1).val := by rw [← hx]; rfl
    rw [h]
    exact (g4_bloc_taille (hN 1) (ZMod.val_lt (x 1))).2
  have h2 : ∀ x : Site N, boite x = b → ∀ i, i ≠ 0 → i ≠ 1 → (x i).val = b i := by
    intro x hx i hi0 hi1
    rw [← hx]
    unfold boite
    rw [ite_eq_right hi0, ite_eq_right hi1]
  have key : (Finset.univ.filter fun x : Site N => boite x = b).card ≤ (Finset.range 7 ×ˢ Finset.range 3).card := by
    refine Finset.card_le_card_of_injOn (fun x => ((x 0).val - 4 * b 0, (x 1).val - 2 * b 1)) ?_ ?_
    · intro x hx
      have hx' : boite x = b := (Finset.mem_filter.1 hx).2
      have h0x := h0 x hx'
      have h1x := h1 x hx'
      refine Finset.mem_product.2 ⟨Finset.mem_range.2 ?_, Finset.mem_range.2 ?_⟩
      · show (x 0).val - 4 * b 0 < 7
        omega
      · show (x 1).val - 2 * b 1 < 3
        omega
    · intro x hx y hy hxy
      have hx' : boite x = b := (Finset.mem_filter.1 hx).2
      have hy' : boite y = b := (Finset.mem_filter.1 hy).2
      have e0 : (x 0).val - 4 * b 0 = (y 0).val - 4 * b 0 := congrArg Prod.fst hxy
      have e1 : (x 1).val - 2 * b 1 = (y 1).val - 2 * b 1 := congrArg Prod.snd hxy
      have h0x := h0 x hx'
      have h1x := h1 x hx'
      have h0y := h0 y hy'
      have h1y := h1 y hy'
      funext i
      apply ZMod.val_injective (N i)
      by_cases hi0 : i = 0
      · subst hi0
        omega
      · by_cases hi1 : i = 1
        · subst hi1
          omega
        · rw [h2 x hx' i hi0 hi1, h2 y hy' i hi0 hi1]
  exact key.trans (le_of_eq (by rw [Finset.card_product, Finset.card_range, Finset.card_range]))

end Geometrie
end Ecran
