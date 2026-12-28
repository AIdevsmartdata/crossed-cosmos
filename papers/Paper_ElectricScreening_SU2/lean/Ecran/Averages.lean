/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Average over the three detours, loss per box, and the insertion lemma.
Part 7 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Geometry
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
section Geometrie
variable {N : Fin (d + 2) → ℕ}
variable [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i)
include hN
/-! ## 7. Moyenne des mots, perte par boîte, insertion (lemmes 6 à 10) -/

variable (N) in
/-- Toutes les boîtes du tore. -/
def boites : Finset (Fin (d + 2) → ℕ) := Finset.univ.image fun x : Site N => boite x

open Classical in
/-- `∏_B c(p_B(s))^{1_B(s)}`. -/
def perte (c : Site N → ℝ) (x : Site N) (s : List (Pas (d + 2))) : ℝ :=
  ∏ b ∈ boites N, if commence b x s then c (entree b x s) else 1

open Classical in
/-- `J(s)` : nombre de boîtes où `s` commence un mot. -/
def nbMots (x : Site N) (s : List (Pas (d + 2))) : ℕ := ((boites N).filter fun b => commence b x s).card

/-! ### Lemme 6 : version générale (PROOF.md, § 6)

`g5_moyenne_generale` est l'inégalité (11) avec un ensemble `𝒱` de boîtes déjà vues, retirées du produit, et la seule condition (I) sur le poids (`g5_inv`).
Ordre : sommes `SL` ; marches mises bout à bout ; rotations `tourne` ; premières entrées ; facteurs de perte ; les deux cas de la récurrence. -/

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` ne lit que les listes de longueur `n`. -/
theorem g5_SL_congr {D : ℕ} {M : Type*} [AddCommMonoid M] (n : ℕ) {F G : List (Pas D) → M}
    (h : ∀ s, s.length = n → F s = G s) : SL n F = SL n G := by
  induction n generalizing F G with
  | zero => exact h [] rfl
  | succ n ih =>
    exact Finset.sum_congr rfl fun ℓ _ => ih fun s hs => h (ℓ :: s) (by rw [List.length_cons, hs])

omit [∀ i, NeZero (N i)] hN in
/-- Une somme de zéros est nulle. -/
theorem g5_SL_zero {D : ℕ} {M : Type*} [AddCommMonoid M] (n : ℕ) : SL n (fun _ : List (Pas D) => (0 : M)) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => exact Finset.sum_eq_zero fun _ _ => ih

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` est additive. -/
theorem g5_SL_add {D : ℕ} {M : Type*} [AddCommMonoid M] (n : ℕ) (F G : List (Pas D) → M) :
    SL n (fun s => F s + G s) = SL n F + SL n G := by
  induction n generalizing F G with
  | zero => rfl
  | succ n ih =>
    exact (Finset.sum_congr rfl fun ℓ _ => ih (fun s => F (ℓ :: s)) fun s => G (ℓ :: s)).trans Finset.sum_add_distrib

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` commute avec une somme finie. -/
theorem g5_SL_sum {D : ℕ} {M ι : Type*} [AddCommMonoid M] (T : Finset ι) (n : ℕ) (F : ι → List (Pas D) → M) :
    SL n (fun s => ∑ i ∈ T, F i s) = ∑ i ∈ T, SL n (F i) := by
  induction n generalizing F with
  | zero => rfl
  | succ n ih =>
    exact (Finset.sum_congr rfl fun ℓ _ => ih fun i s => F i (ℓ :: s)).trans Finset.sum_comm

omit [∀ i, NeZero (N i)] hN in
/-- On sort une constante de `SL n`. -/
theorem g5_SL_mul {D : ℕ} (n : ℕ) (k : ℝ) (F : List (Pas D) → ℝ) : SL n (fun s => k * F s) = k * SL n F := by
  induction n generalizing F with
  | zero => rfl
  | succ n ih =>
    exact (Finset.sum_congr rfl fun ℓ _ => ih fun s => F (ℓ :: s)).trans (Finset.mul_sum _ _ _).symm

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` d'une fonction positive est positive. -/
theorem g5_SL_nonneg {D : ℕ} (n : ℕ) {F : List (Pas D) → ℝ} (h : ∀ s, 0 ≤ F s) : 0 ≤ SL n F := by
  induction n generalizing F with
  | zero => exact h []
  | succ n ih => exact Finset.sum_nonneg fun ℓ _ => ih fun s => h (ℓ :: s)

omit [∀ i, NeZero (N i)] hN in
/-- Sommer sur les listes qui commencent par `v`, c'est sommer sur leur suite. -/
theorem g5_SL_prefixe {D : ℕ} {M : Type*} [AddCommMonoid M] (v : List (Pas D)) (m : ℕ) (F : List (Pas D) → M) :
    SL (v.length + m) (fun s => if v <+: s then F s else 0) = SL m fun t => F (v ++ t) := by
  induction v generalizing F with
  | nil =>
    rw [List.length_nil, Nat.zero_add]
    exact g5_SL_congr m fun s _ => ite_eq_left List.nil_prefix
  | cons b v ih =>
    rw [List.length_cons, Nat.add_right_comm]
    change ∑ ℓ, SL (v.length + m) (fun s => if b :: v <+: ℓ :: s then F (ℓ :: s) else 0) = _
    rw [Finset.sum_eq_single b]
    · refine Eq.trans (g5_SL_congr _ fun s _ => ?_) (ih fun s => F (b :: s))
      exact if_congr (by simp only [List.cons_prefix_cons, true_and]) rfl rfl
    · intro ℓ _ hℓ
      refine Eq.trans (g5_SL_congr _ fun s _ => ite_eq_right fun h => hℓ ?_) (g5_SL_zero _)
      exact (List.cons_prefix_cons.1 h).1.symm
    · exact fun h => absurd (Finset.mem_univ b) h

omit [∀ i, NeZero (N i)] hN in
/-- Arrivée de deux marches mises bout à bout. -/
theorem g5_arrivee_append (x : Site N) (α s : List (Pas (d + 2))) : arrivee x (α ++ s) = arrivee (arrivee x α) s := by
  induction α generalizing x with
  | nil => rfl
  | cons ℓ α ih => exact ih _

omit [∀ i, NeZero (N i)] hN in
/-- Holonomie de deux marches mises bout à bout. -/
theorem g5_hol_append (U : ChampU N) (x : Site N) (α s : List (Pas (d + 2))) :
    hol U x (α ++ s) = hol U x α * hol U (arrivee x α) s := by
  induction α generalizing x with
  | nil => exact (one_mul _).symm
  | cons ℓ α ih => exact (congrArg (transport U x ℓ * ·) (ih _)).trans (mul_assoc _ _ _).symm

omit [∀ i, NeZero (N i)] hN in
/-- Changer la fin d'une marche sans changer les visites de cette fin ne change pas les visites de la marche. -/
theorem g5_visites_append (x : Site N) (α : List (Pas (d + 2))) {s t : List (Pas (d + 2))}
    (h : visites (arrivee x α) s = visites (arrivee x α) t) : visites x (α ++ s) = visites x (α ++ t) := by
  induction α generalizing x with
  | nil => exact h
  | cons ℓ α ih => exact congrArg (Pi.single x 1 + ·) (ih _ h)

omit [∀ i, NeZero (N i)] hN in
/-- La rotation par `1` ne fait rien. -/
theorem g5_tourne_one (a : HH) : tourne 1 a = a := by
  simp only [tourne, OneMemClass.coe_one, star_one, one_mul, mul_one]

omit [∀ i, NeZero (N i)] hN in
/-- `a^{st} = (a^s)^t`. -/
theorem g5_tourne_mul (g h : SU2) (a : HH) : tourne (g * h) a = tourne h (tourne g a) := by
  simp only [tourne, Submonoid.coe_mul, star_mul, mul_assoc]

omit [∀ i, NeZero (N i)] hN in
/-- Une rotation conserve la norme. -/
theorem g5_tourne_norme (g : SU2) (a : HH) : ‖tourne g a‖ = ‖a‖ := by
  have hg : ‖(g : HH)‖ = 1 := CStarRing.norm_coe_unitary g
  rw [tourne, norm_mul, norm_mul, norm_star, hg, one_mul, mul_one]

omit [∀ i, NeZero (N i)] hN in
/-- Une rotation envoie un quaternion imaginaire sur un quaternion imaginaire. -/
theorem g5_tourne_re (g : SU2) {a : HH} (ha : a.re = 0) : (tourne g a).re = 0 := by
  have hg : (g : HH) * star (g : HH) = 1 := Unitary.coe_mul_star_self g
  have h1 : (star (g : HH) * a * (g : HH)).re = (a * ((g : HH) * star (g : HH))).re := by
    simp only [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul, Quaternion.re_star,
      Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star]
    ring
  rw [tourne, h1, hg, mul_one, ha]

omit [∀ i, NeZero (N i)] hN in
/-- Une rotation est additive : c'est ce qui permet de la sortir de la somme sur les trois mots. -/
theorem g5_tourne_sum {ι : Type*} (T : Finset ι) (g : SU2) (f : ι → HH) :
    tourne g (∑ i ∈ T, f i) = ∑ i ∈ T, tourne g (f i) := by
  simp only [tourne, Finset.mul_sum, Finset.sum_mul]

/-- `α`, partie de `x`, entre dans la boîte `b` pour la première fois à son arrivée. -/
def g5_entre (b : Fin (d + 2) → ℕ) : Site N → List (Pas (d + 2)) → Prop
  | x, [] => boite x = b
  | x, ℓ :: α => boite x ≠ b ∧ g5_entre b (x + dep N ℓ) α

/-- **Condition (I)** : on peut échanger les mots lus à une première entrée, dans une boîte qui n'est pas dans `𝒱`. Rien n'est demandé ailleurs. -/
def g5_inv (𝒱 : Finset (Fin (d + 2) → ℕ)) (x : Site N) (w : List (Pas (d + 2)) → ℝ) : Prop :=
  ∀ b, b ∉ 𝒱 → ∀ α γ : List (Pas (d + 2)), g5_entre b x α → ∀ i j,
    w (α ++ (mot (arrivee x α) i ++ γ)) = w (α ++ (mot (arrivee x α) j ++ γ))

open Classical in
/-- Le produit `perte`, limité aux boîtes qui ne sont pas dans `𝒱`. -/
def g5_perte (𝒱 : Finset (Fin (d + 2) → ℕ)) (c : Site N → ℝ) (x : Site N) (s : List (Pas (d + 2))) : ℝ :=
  ∏ b ∈ boites N \ 𝒱, if commence b x s then c (entree b x s) else 1

/-- L'inégalité (11) pour les marches de `n` pas, les boîtes de `𝒱` étant retirées du produit. -/
def g5_borne (U : ChampU N) (c : Site N → ℝ) (𝒱 : Finset (Fin (d + 2) → ℕ)) (n : ℕ) : Prop :=
  ∀ (x : Site N) (w : List (Pas (d + 2)) → ℝ) (a : HH), a.re = 0 → g5_inv 𝒱 x w →
    ‖SL n fun s => w s • tourne (hol U x s) a‖ ≤ ‖a‖ * SL n fun s => |w s| * g5_perte 𝒱 c x s

omit [∀ i, NeZero (N i)] hN in
/-- Une première entrée dans `b` arrive dans `b`. -/
theorem g5_entre_arrivee {b : Fin (d + 2) → ℕ} {x : Site N} {α : List (Pas (d + 2))} (h : g5_entre b x α) :
    boite (arrivee x α) = b := by
  induction α generalizing x with
  | nil => exact h
  | cons ℓ α ih => exact ih h.2

omit [∀ i, NeZero (N i)] hN in
/-- Un début `u` de marche qui ne rencontre pas `b` ne compte pas pour `b` : ni pour `commence`, ni pour l'entrée. -/
theorem g5_hors_boite {b : Fin (d + 2) → ℕ} {y : Site N} {u : List (Pas (d + 2))}
    (hu : ∀ v, v <+: u → boite (arrivee y v) ≠ b) (t : List (Pas (d + 2))) :
    commence b y (u ++ t) = commence b (arrivee y u) t ∧ entree b y (u ++ t) = entree b (arrivee y u) t ∧
      (g5_entre b (arrivee y u) t → g5_entre b y (u ++ t)) := by
  induction u generalizing y with
  | nil => exact ⟨rfl, rfl, id⟩
  | cons ℓ u ih =>
    have hy : boite y ≠ b := hu [] List.nil_prefix
    obtain ⟨h1, h2, h3⟩ := ih (y := y + dep N ℓ) fun v hv => hu (ℓ :: v) (List.cons_prefix_cons.2 ⟨rfl, hv⟩)
    exact ⟨(ite_eq_right hy).trans h1, (ite_eq_right hy).trans h2, fun h => ⟨hy, h3 h⟩⟩

/-- Un mot de `x` est fermé et reste dans la boîte de `x` : lu au départ, il est invisible pour toute autre boîte `b`. -/
theorem g5_mot_invisible {b : Fin (d + 2) → ℕ} {x : Site N} (hb : boite x ≠ b) (i : Fin 3) (t : List (Pas (d + 2))) :
    commence b x (mot x i ++ t) = commence b x t ∧ entree b x (mot x i ++ t) = entree b x t ∧
      (g5_entre b x t → g5_entre b x (mot x i ++ t)) := by
  obtain ⟨-, hferme, -, hreste⟩ := (mot_proprietes hN x).2 i
  have h := g5_hors_boite (b := b) (y := x) (u := mot x i) (fun v hv => by rw [hreste v hv]; exact hb) t
  rwa [hferme] at h

/-- Après un début `α` qui finit hors de la boîte de `x`, « commencer par un mot de `x` » se lit dans `α` : un mot ne quitte pas sa boîte. -/
theorem g5_debut_append {x : Site N} {α : List (Pas (d + 2))} (h : boite (arrivee x α) ≠ boite x) (s : List (Pas (d + 2))) :
    debut x (α ++ s) ↔ debut x α := by
  constructor
  · rintro ⟨i, hi⟩
    refine ⟨i, ?_⟩
    rcases List.prefix_or_prefix_of_prefix hi (List.prefix_append α s) with h1 | h1
    · exact h1
    · exact absurd (((mot_proprietes hN x).2 i).2.2.2 α h1) h
  · rintro ⟨i, hi⟩
    exact ⟨i, hi.trans (List.prefix_append α s)⟩

/-- Dans la boîte du départ, « commencer un mot » se lit au départ. -/
theorem g5_commence_depart (x : Site N) (s : List (Pas (d + 2))) :
    (commence (boite x) x s ↔ debut x s) ∧ entree (boite x) x s = x := by
  cases s with
  | nil =>
    refine ⟨⟨False.elim, ?_⟩, rfl⟩
    rintro ⟨i, hi⟩
    have h8 := ((mot_proprietes hN x).2 i).1
    rw [List.prefix_nil.1 hi, List.length_nil] at h8
    omega
  | cons ℓ s => exact ⟨by rw [commence, ite_eq_left rfl], by rw [entree, ite_eq_left rfl]⟩

omit hN in
/-- Le produit limité est positif. -/
theorem g5_perte_nonneg (𝒱 : Finset (Fin (d + 2) → ℕ)) {c : Site N → ℝ} (hc0 : ∀ p, 0 ≤ c p) (x : Site N) (s : List (Pas (d + 2))) :
    0 ≤ g5_perte 𝒱 c x s := by
  refine Finset.prod_nonneg fun b _ => ?_
  split_ifs
  exacts [hc0 _, zero_le_one]

omit hN in
/-- Si la boîte du départ est déjà vue, le premier pas ne compte pas. -/
theorem g5_perte_cons {𝒱 : Finset (Fin (d + 2) → ℕ)} (c : Site N → ℝ) {x : Site N} (hx : boite x ∈ 𝒱) (ℓ : Pas (d + 2)) (s : List (Pas (d + 2))) :
    g5_perte 𝒱 c x (ℓ :: s) = g5_perte 𝒱 c (x + dep N ℓ) s := by
  refine Finset.prod_congr rfl fun b hb => ?_
  have hxb : boite x ≠ b := fun h => (Finset.mem_sdiff.1 hb).2 (h ▸ hx)
  rw [commence, entree, ite_eq_right hxb, ite_eq_right hxb]

open Classical in
/-- On sort du produit le facteur de la boîte du départ. -/
theorem g5_perte_depart {𝒱 : Finset (Fin (d + 2) → ℕ)} (c : Site N → ℝ) {x : Site N} (hx : boite x ∉ 𝒱) (s : List (Pas (d + 2))) :
    g5_perte 𝒱 c x s = (if debut x s then c x else 1) * g5_perte (insert (boite x) 𝒱) c x s := by
  have hB : boite x ∈ boites N := Finset.mem_image_of_mem _ (Finset.mem_univ x)
  have he : boites N \ 𝒱 = insert (boite x) (boites N \ insert (boite x) 𝒱) := by
    ext b
    simp only [Finset.mem_sdiff, Finset.mem_insert, not_or]
    constructor
    · rintro ⟨h1, h2⟩
      by_cases h : b = boite x
      · exact Or.inl h
      · exact Or.inr ⟨h1, h, h2⟩
    · rintro (h | ⟨h1, -, h2⟩)
      · exact h ▸ ⟨hB, hx⟩
      · exact ⟨h1, h2⟩
  have hn : boite x ∉ boites N \ insert (boite x) 𝒱 := fun h => (Finset.mem_sdiff.1 h).2 (Finset.mem_insert_self _ _)
  obtain ⟨h1, h2⟩ := g5_commence_depart hN x s
  rw [g5_perte, he, Finset.prod_insert hn, h2]
  exact congrArg (· * _) (if_congr h1 rfl rfl)

/-- Facteurs de perte d'une marche qui commence par un mot de `x`. -/
theorem g5_perte_mot {𝒱 : Finset (Fin (d + 2) → ℕ)} (c : Site N → ℝ) {x : Site N} (hx : boite x ∉ 𝒱) (i : Fin 3) (t : List (Pas (d + 2))) :
    g5_perte 𝒱 c x (mot x i ++ t) = c x * g5_perte (insert (boite x) 𝒱) c x t := by
  classical
  rw [g5_perte_depart hN c hx, ite_eq_left ⟨i, List.prefix_append _ _⟩]
  refine congrArg (c x * ·) (Finset.prod_congr rfl fun b hb => ?_)
  have hxb : boite x ≠ b := fun h => (Finset.mem_sdiff.1 hb).2 (h ▸ Finset.mem_insert_self _ _)
  obtain ⟨h1, h2, -⟩ := g5_mot_invisible hN hxb i t
  rw [h1, h2]

open Classical in
/-- Les marches qui commencent par un mot de `x` : trois paquets disjoints, un par mot. -/
theorem g5_SL_debut {M : Type*} [AddCommMonoid M] (x : Site N) (m : ℕ) (F : List (Pas (d + 2)) → M) :
    SL (8 + m) (fun s => if debut x s then F s else 0) = ∑ i, SL m fun t => F (mot x i ++ t) := by
  obtain ⟨hinj, hmot⟩ := mot_proprietes hN x
  have h1 : ∀ s, (if debut x s then F s else 0) = ∑ i, if mot x i <+: s then F s else 0 := by
    intro s
    by_cases hs : debut x s
    · obtain ⟨i, hi⟩ := hs
      rw [ite_eq_left ⟨i, hi⟩, Finset.sum_eq_single i, ite_eq_left hi]
      · intro j _ hji
        refine ite_eq_right fun hj => hji (hinj ?_)
        have hlen : (mot x j).length = (mot x i).length := (hmot j).1.trans (hmot i).1.symm
        exact (List.prefix_of_prefix_length_le hj hi hlen.le).eq_of_length hlen
      · exact fun h => absurd (Finset.mem_univ i) h
    · rw [ite_eq_right hs]
      exact (Finset.sum_eq_zero fun i _ => ite_eq_right fun hi => hs ⟨i, hi⟩).symm
  rw [g5_SL_congr _ fun s _ => h1 s, g5_SL_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← g5_SL_prefixe (mot x i) m F, (hmot i).1]

omit hN in
/-- **Cas 1** : la boîte du départ est déjà vue. On fait un pas, on applique l'hypothèse à la suite, on somme. -/
theorem g5_cas_vu {U : ChampU N} {c : Site N → ℝ} {𝒱 : Finset (Fin (d + 2) → ℕ)} {n : ℕ} (ih : g5_borne U c 𝒱 n)
    {x : Site N} (hx : boite x ∈ 𝒱) {w : List (Pas (d + 2)) → ℝ} {a : HH} (ha : a.re = 0) (hw : g5_inv 𝒱 x w) :
    ‖SL (n + 1) fun s => w s • tourne (hol U x s) a‖ ≤ ‖a‖ * SL (n + 1) fun s => |w s| * g5_perte 𝒱 c x s := by
  change ‖∑ ℓ, SL n fun t => w (ℓ :: t) • tourne (hol U x (ℓ :: t)) a‖
    ≤ ‖a‖ * ∑ ℓ, SL n fun t => |w (ℓ :: t)| * g5_perte 𝒱 c x (ℓ :: t)
  rw [Finset.mul_sum]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun ℓ _ => ?_)
  have h := ih (x + dep N ℓ) (fun t => w (ℓ :: t)) (tourne (transport U x ℓ) a) (g5_tourne_re _ ha) ?_
  · simpa only [hol, g5_tourne_mul, g5_tourne_norme, g5_perte_cons c hx] using h
  · intro b hb α γ hα i j
    exact hw b hb (ℓ :: α) γ ⟨fun h => hb (h ▸ hx), hα⟩ i j

open Classical in
/-- **Cas 2, les marches qui commencent par un mot de `x`** : c'est ici que l'on moyenne les trois rotations, AVANT de prendre les valeurs absolues. -/
theorem g5_cas_mot {U : ChampU N} {c : Site N → ℝ} (hc0 : ∀ p, 0 ≤ c p)
    (hc : ∀ p (a : HH), a.re = 0 → ‖∑ i, tourne (hol U p (mot p i)) a‖ ≤ 3 * c p * ‖a‖)
    {𝒱 : Finset (Fin (d + 2) → ℕ)} {x : Site N} (hx : boite x ∉ 𝒱) {n : ℕ} (ih : ∀ m < n, g5_borne U c (insert (boite x) 𝒱) m)
    {w : List (Pas (d + 2)) → ℝ} {a : HH} (ha : a.re = 0) (hw : g5_inv 𝒱 x w) :
    ‖SL n fun s => if debut x s then w s • tourne (hol U x s) a else 0‖
      ≤ ‖a‖ * SL n fun s => if debut x s then |w s| * g5_perte 𝒱 c x s else 0 := by
  obtain ⟨-, hmot⟩ := mot_proprietes hN x
  rcases lt_or_ge n 8 with hn | hn
  · -- moins de huit pas : aucune marche ne commence par un mot
    have h0 : ∀ s : List (Pas (d + 2)), s.length = n → ¬ debut x s := by
      rintro s hs ⟨i, hi⟩
      have h8 := hi.length_le
      rw [(hmot i).1, hs] at h8
      omega
    rw [g5_SL_congr n fun s hs => ite_eq_right (h0 s hs), g5_SL_congr n fun s hs => ite_eq_right (h0 s hs), g5_SL_zero, g5_SL_zero,
      norm_zero, mul_zero]
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
  -- le poids lu après le mot ne dépend pas du mot : condition (I) avec `α` vide
  have hw0 : ∀ i t, w (mot x i ++ t) = w (mot x 0 ++ t) := fun i t => hw (boite x) hx [] t rfl i 0
  -- ce poids vérifie encore (I), pour les boîtes autres que celle de `x`
  have hw1 : g5_inv (insert (boite x) 𝒱) x fun t => w (mot x 0 ++ t) := by
    intro b hb α γ hα i j
    have hb1 : boite x ≠ b := fun h => hb (h ▸ Finset.mem_insert_self _ _)
    have h := hw b (fun h => hb (Finset.mem_insert_of_mem h)) (mot x 0 ++ α) γ ((g5_mot_invisible hN hb1 0 α).2.2 hα) i j
    rwa [g5_arrivee_append, (hmot 0).2.1, List.append_assoc, List.append_assoc] at h
  -- la somme des trois rotations
  have hre : (∑ i, tourne (hol U x (mot x i)) a).re = 0 := by
    rw [Fin.sum_univ_three, Quaternion.re_add, Quaternion.re_add, g5_tourne_re _ ha, g5_tourne_re _ ha, g5_tourne_re _ ha,
      add_zero, add_zero]
  have hgauche : (SL (8 + m) fun s => if debut x s then w s • tourne (hol U x s) a else 0)
      = SL m fun t => w (mot x 0 ++ t) • tourne (hol U x t) (∑ i, tourne (hol U x (mot x i)) a) := by
    rw [g5_SL_debut hN x m fun s => w s • tourne (hol U x s) a, ← g5_SL_sum]
    refine g5_SL_congr m fun t _ => ?_
    rw [g5_tourne_sum, Finset.smul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [hw0 i t, g5_hol_append, (hmot i).2.1, g5_tourne_mul]
  have hdroite : (SL (8 + m) fun s => if debut x s then |w s| * g5_perte 𝒱 c x s else 0)
      = 3 * (c x * SL m fun t => |w (mot x 0 ++ t)| * g5_perte (insert (boite x) 𝒱) c x t) := by
    rw [g5_SL_debut hN x m fun s => |w s| * g5_perte 𝒱 c x s]
    have h1 : ∀ i, (SL m fun t => |w (mot x i ++ t)| * g5_perte 𝒱 c x (mot x i ++ t))
        = c x * SL m fun t => |w (mot x 0 ++ t)| * g5_perte (insert (boite x) 𝒱) c x t := by
      intro i
      rw [← g5_SL_mul]
      refine g5_SL_congr m fun t _ => ?_
      rw [hw0 i t, g5_perte_mot hN c hx i t]
      ring
    rw [Finset.sum_congr rfl fun i _ => h1 i, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
  have hS : 0 ≤ SL m fun t => |w (mot x 0 ++ t)| * g5_perte (insert (boite x) 𝒱) c x t :=
    g5_SL_nonneg m fun t => mul_nonneg (abs_nonneg _) (g5_perte_nonneg _ hc0 x t)
  rw [hgauche, hdroite]
  refine (ih m (by omega) x _ _ hre hw1).trans ((mul_le_mul_of_nonneg_right (hc x a ha) hS).trans_eq ?_)
  ring

/-- **Lemme 6, version générale** (PROOF.md, § 6) : récurrence forte sur le nombre de pas, pour tout ensemble `𝒱` de boîtes déjà vues, tout départ et tout poids qui
vérifie seulement (I). -/
theorem g5_moyenne_generale {U : ChampU N} {c : Site N → ℝ} (hc0 : ∀ p, 0 ≤ c p)
    (hc : ∀ p (a : HH), a.re = 0 → ‖∑ i, tourne (hol U p (mot p i)) a‖ ≤ 3 * c p * ‖a‖)
    (n : ℕ) : ∀ 𝒱 : Finset (Fin (d + 2) → ℕ), g5_borne U c 𝒱 n := by
  classical
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro 𝒱 x w a ha hw
  rcases n with _ | n
  · -- marche vide : égalité
    have h1 : g5_perte 𝒱 c x [] = 1 := Finset.prod_eq_one fun b _ => ite_eq_right id
    change ‖w [] • tourne 1 a‖ ≤ ‖a‖ * (|w []| * g5_perte 𝒱 c x [])
    rw [h1, g5_tourne_one, norm_smul, Real.norm_eq_abs, mul_one, mul_comm]
  by_cases hx : boite x ∈ 𝒱
  · exact g5_cas_vu (ih n (Nat.lt_succ_self n) 𝒱) hx ha hw
  -- Cas 2. Le poids des marches qui ne commencent pas par un mot de `x` vérifie (I) hors de la boîte de `x`
  have hw' : g5_inv (insert (boite x) 𝒱) x fun s => if debut x s then 0 else w s := by
    intro b hb α γ hα i j
    have hb1 : boite (arrivee x α) ≠ boite x := fun h => hb (g5_entre_arrivee hα ▸ h ▸ Finset.mem_insert_self _ _)
    simp only [g5_debut_append hN hb1]
    rw [hw b (fun h => hb (Finset.mem_insert_of_mem h)) α γ hα i j]
  have h1 := g5_cas_mot hN hc0 hc hx (fun m hm => ih m hm _) ha hw
  have h2 := g5_cas_vu (ih n (Nat.lt_succ_self n) _) (Finset.mem_insert_self (boite x) 𝒱) ha hw'
  have hgauche : (SL (n + 1) fun s => w s • tourne (hol U x s) a)
      = (SL (n + 1) fun s => if debut x s then w s • tourne (hol U x s) a else 0)
        + SL (n + 1) fun s => (if debut x s then 0 else w s) • tourne (hol U x s) a := by
    rw [← g5_SL_add]
    refine g5_SL_congr _ fun s _ => ?_
    split_ifs
    · rw [zero_smul, add_zero]
    · rw [zero_add]
  have hdroite : (SL (n + 1) fun s => |w s| * g5_perte 𝒱 c x s)
      = (SL (n + 1) fun s => if debut x s then |w s| * g5_perte 𝒱 c x s else 0)
        + SL (n + 1) fun s => |if debut x s then 0 else w s| * g5_perte (insert (boite x) 𝒱) c x s := by
    rw [← g5_SL_add]
    refine g5_SL_congr _ fun s _ => ?_
    by_cases hs : debut x s
    · rw [ite_eq_left hs, ite_eq_left hs, abs_zero, zero_mul, add_zero]
    · rw [ite_eq_right hs, ite_eq_right hs, zero_add, g5_perte_depart hN c hx s, ite_eq_right hs, one_mul]
  rw [hgauche, hdroite, mul_add]
  exact (norm_add_le _ _).trans (add_le_add h1 h2)

/-- **Lemme 6.** Récurrence forte sur `n`, énoncé renforcé par un ensemble `𝒱` de boîtes déjà vues et par l'invariance (I) aux premières entrées seulement.
Attention : l'invariance complète est fausse pour le poids « `s` ne commence pas par un mot », qui apparaît dans la récurrence. -/
theorem moyenne_mots (U : ChampU N) (c : Site N → ℝ) (hc0 : ∀ p, 0 ≤ c p)
    (hc : ∀ p (a : HH), a.re = 0 → ‖∑ i, tourne (hol U p (mot p i)) a‖ ≤ 3 * c p * ‖a‖)
    (x : Site N) (w : List (Pas (d + 2)) → ℝ)
    (hw : ∀ s t, s.length = t.length → arrivee x s = arrivee x t → visites x s = visites x t → w s = w t)
    (n : ℕ) (a : HH) (ha : a.re = 0) :
    ‖SL n fun s => w s • tourne (hol U x s) a‖ ≤ ‖a‖ * SL n fun s => |w s| * perte c x s := by
  have h := g5_moyenne_generale hN hc0 hc n ∅ x w a ha ?_
  · simpa only [g5_perte, perte, Finset.sdiff_empty] using h
  · -- longueur, arrivée et visites ne dépendent pas du mot lu : lemme 5 (a), (b)
    intro b _ α γ _ i j
    obtain ⟨hi8, hi0, hiv, -⟩ := (mot_proprietes hN (arrivee x α)).2 i
    obtain ⟨hj8, hj0, hjv, -⟩ := (mot_proprietes hN (arrivee x α)).2 j
    refine hw _ _ ?_ ?_ (g5_visites_append x α ((hiv γ).trans (hjv γ).symm))
    · simp only [List.length_append, hi8, hj8]
    · simp only [g5_arrivee_append, hi0, hj0]

/-- `s_β`, en dimension d'espace `D`. -/
def sB (D : ℕ) (β : ℝ) : ℝ := (Real.sqrt (960 * (4 * D + 7) * β))⁻¹

section AuxLemme7
-- Les lemmes `g6a_` ne parlent pas du tore : `omit hN` leur évite l'hypothèse sur les côtés, imposée par `include hN` à toute la section.
omit hN

/-- Norme au carré en coordonnées. -/
theorem g6a_norme_carre (q : HH) : ‖q‖ ^ 2 = q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 := by
  rw [pow_two, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def']

/-- `i`, `j`, `k` sont imaginaires. -/
theorem g6a_im_re (k : Fin 3) : (im k).re = 0 := by
  fin_cases k <;> rfl

/-- `n² = -1` pour `n = i, j, k`. -/
theorem g6a_im_carre (k : Fin 3) (q : HH) : im k * (im k * q) = -q := by
  have h : im k * im k = -1 := by
    fin_cases k <;> ext <;> simp [im]
  rw [← mul_assoc, h, neg_one_mul]

/-- La conjugaison est linéaire réelle. -/
theorem g6a_starModule : StarModule ℝ HH := ⟨fun s a => by rw [Quaternion.star_smul, star_trivial s]⟩

/-- La conjugaison est de classe `C¹`. -/
theorem g6a_contDiff_star : ContDiff ℝ 1 (fun q : HH => star q) :=
  have := g6a_starModule
  (starL' ℝ : HH ≃L[ℝ] HH).contDiff

/-- Une fonction continue sur SU(2) est intégrable (comme `DamierSU2.UnSpin.int`, SmallBoxSU2D4.lean [S], Apache-2.0). -/
theorem g6a_integrable {f : SU2 → ℝ} (hf : Continuous f) : Integrable f haar :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- Dérivée du segment `θ ↦ q + θ v`. -/
theorem g6a_ligne (q v : HH) : HasDerivAt (fun θ : ℝ => q + θ • v) v 0 := by
  simpa using ((hasDerivAt_id (0 : ℝ)).smul_const v).const_add q

/-- **Lemme 1 avec poids** : `∫ (X f + β f X F) e^{βF} = 0`, où `X` est la dérivée le long de `q ↦ n q`, lue sur le segment `θ ↦ q + θ n q`.
`f'` et `F'` sont les dérivées `X f` et `X F`, données explicitement. -/
theorem g6a_ipp {n : HH} (hn : n.re = 0) (β : ℝ) {f F f' F' : HH → ℝ} (hf : ContDiff ℝ 1 f) (hF : ContDiff ℝ 1 F)
    (hf' : ∀ q, HasDerivAt (fun θ : ℝ => f (q + θ • (n * q))) (f' q) 0)
    (hF' : ∀ q, HasDerivAt (fun θ : ℝ => F (q + θ • (n * q))) (F' q) 0) :
    ∫ u : SU2, (f' u + β * (f u * F' u)) * Real.exp (β * F u) ∂haar = 0 := by
  have hG : ContDiff ℝ 1 fun q => f q * Real.exp (β * F q) := hf.mul (contDiff_const.mul hF).exp
  refine Eq.trans (integral_congr_ae (ae_of_all _ fun u => ?_)) (haar_ipp n hn _ hG)
  have h1 := (hf' (u : HH)).mul ((hF' (u : HH)).const_mul β).exp
  have h2 := (hG.differentiable one_ne_zero (u : HH)).hasFDerivAt.comp_hasDerivAt_of_eq (0 : ℝ) (g6a_ligne (u : HH) (n * u)) (by simp)
  have h3 := h2.unique h1
  change _ = fderiv ℝ (fun q => f q * Real.exp (β * F q)) (u : HH) (n * u)
  rw [h3]
  simp only [zero_smul, add_zero]
  ring

/-- L'énergie d'un lien, prolongée à tous les quaternions. -/
def g6a_F (A ξ ψ q : HH) : ℝ := inner ℝ A q + inner ℝ ξ (q * ψ * star q)

/-- Sa dérivée le long de `q ↦ n q`. -/
def g6a_F1 (A ξ ψ n q : HH) : ℝ := inner ℝ A (n * q) + inner ℝ ξ (n * q * ψ * star q + q * ψ * star (n * q))

/-- Sa dérivée seconde le long de `q ↦ n q`. -/
def g6a_F2 (A ξ ψ n q : HH) : ℝ :=
  inner ℝ A (n * (n * q)) + inner ℝ ξ (n * (n * q) * ψ * star q + n * q * ψ * star (n * q)
    + (n * q * ψ * star (n * q) + q * ψ * star (n * (n * q))))

theorem g6a_F_contDiff (A ξ ψ : HH) : ContDiff ℝ 1 (g6a_F A ξ ψ) :=
  (contDiff_const.inner ℝ contDiff_id).add
    (contDiff_const.inner ℝ ((contDiff_id.mul contDiff_const).mul g6a_contDiff_star))

theorem g6a_F1_contDiff (A ξ ψ n : HH) : ContDiff ℝ 1 (g6a_F1 A ξ ψ n) := by
  have hn : ContDiff ℝ 1 fun q : HH => n * q := contDiff_const.mul contDiff_id
  exact (contDiff_const.inner ℝ hn).add (contDiff_const.inner ℝ
    (((hn.mul contDiff_const).mul g6a_contDiff_star).add ((contDiff_id.mul contDiff_const).mul (g6a_contDiff_star.comp hn))))

theorem g6a_F2_continue (A ξ ψ n : HH) : Continuous (g6a_F2 A ξ ψ n) := by
  have hn : Continuous fun q : HH => n * q := continuous_const.mul continuous_id
  have hnn : Continuous fun q : HH => n * (n * q) := continuous_const.mul hn
  have hm : Continuous fun q : HH => n * q * ψ * star (n * q) := (hn.mul continuous_const).mul hn.star
  exact (continuous_const.inner hnn).add (continuous_const.inner
    ((((hnn.mul continuous_const).mul continuous_star).add hm).add (hm.add ((continuous_id.mul continuous_const).mul hnn.star))))

theorem g6a_F_derive (A ξ ψ n q : HH) : HasDerivAt (fun θ : ℝ => g6a_F A ξ ψ (q + θ • (n * q))) (g6a_F1 A ξ ψ n q) 0 := by
  have := g6a_starModule
  have h := g6a_ligne q (n * q)
  have h1 := (hasDerivAt_const (0 : ℝ) A).inner ℝ h
  have h2 := (hasDerivAt_const (0 : ℝ) ξ).inner ℝ ((h.mul_const ψ).mul h.star)
  refine (h1.add h2).congr_deriv ?_
  simp only [g6a_F1, zero_smul, add_zero, inner_zero_left]

theorem g6a_F1_derive (A ξ ψ n q : HH) : HasDerivAt (fun θ : ℝ => g6a_F1 A ξ ψ n (q + θ • (n * q))) (g6a_F2 A ξ ψ n q) 0 := by
  have := g6a_starModule
  have h := g6a_ligne q (n * q)
  have hn := h.const_mul n
  have h1 := (hasDerivAt_const (0 : ℝ) A).inner ℝ hn
  have h2 := (hasDerivAt_const (0 : ℝ) ξ).inner ℝ (((hn.mul_const ψ).mul h.star).add ((h.mul_const ψ).mul hn.star))
  refine (h1.add h2).congr_deriv ?_
  simp only [g6a_F2, zero_smul, add_zero, inner_zero_left]

/-- `∑ (n ζ n⁻¹ - ζ) = -4 Im ζ`. -/
theorem g6a_somme_conj (ζ : HH) : ∑ k, (im k * ζ * star (im k) - ζ) = (-4 : ℝ) • ζ.im := by
  rw [Fin.sum_univ_three]
  ext <;>
    simp only [im, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons,
      Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul,
      Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star, Quaternion.re_add, Quaternion.imI_add,
      Quaternion.imJ_add, Quaternion.imK_add, Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub,
      Quaternion.re_smul, Quaternion.imI_smul, Quaternion.imJ_smul, Quaternion.imK_smul, smul_eq_mul,
      Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im] <;>
    ring

/-- `∑ X_n X_n F = -3 ⟨A, q⟩ - 8 ⟨ξ, Im (q ψ q⁻¹)⟩`. -/
theorem g6a_F2_somme (A ξ ψ q : HH) :
    ∑ k, g6a_F2 A ξ ψ (im k) q = -3 * inner ℝ A q - 8 * inner ℝ ξ (q * ψ * star q).im := by
  have h1 : ∀ k, g6a_F2 A ξ ψ (im k) q = -inner ℝ A q + 2 * inner ℝ ξ (im k * (q * ψ * star q) * star (im k) - q * ψ * star q) := fun k => by
    have h2 : im k * (im k * q) * ψ * star q + im k * q * ψ * star (im k * q)
        + (im k * q * ψ * star (im k * q) + q * ψ * star (im k * (im k * q)))
        = (2 : ℝ) • (im k * (q * ψ * star q) * star (im k) - q * ψ * star q) := by
      rw [g6a_im_carre, star_mul, star_neg, two_smul]
      noncomm_ring
    rw [g6a_F2, h2, g6a_im_carre, inner_neg_right, inner_smul_right]
  simp only [h1]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← inner_sum, g6a_somme_conj, inner_smul_right]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  push_cast
  ring

/-- `|Im q| ≤ |q|`. -/
theorem g6a_norme_im (q : HH) : ‖q.im‖ ≤ ‖q‖ := by
  refine (pow_le_pow_iff_left₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).1 ?_
  rw [g6a_norme_carre, g6a_norme_carre q, Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im]
  nlinarith [sq_nonneg q.re]

/-- `∑ X_n X_n F ≥ -C`, avec `C = 12 D + 8`. -/
theorem g6a_F2_minore {D : ℕ} {A ξ ψ q : HH} (hA : ‖A‖ ≤ 4 * D) (hξ : ‖ξ‖ ≤ 1) (hψ : ‖ψ‖ ≤ 1) (hq : ‖q‖ = 1) :
    -(12 * D + 8 : ℝ) ≤ ∑ k, g6a_F2 A ξ ψ (im k) q := by
  have h1 : inner ℝ A q ≤ 4 * D := by
    have h := real_inner_le_norm A q
    rw [hq, mul_one] at h
    exact h.trans hA
  have h2 : inner ℝ ξ (q * ψ * star q).im ≤ 1 := by
    have h3 : ‖(q * ψ * star q).im‖ ≤ 1 := by
      refine (g6a_norme_im _).trans ?_
      rw [norm_mul, norm_mul, norm_star, hq, one_mul, mul_one]
      exact hψ
    have h4 : ‖ξ‖ * ‖(q * ψ * star q).im‖ ≤ 1 * 1 := mul_le_mul hξ h3 (norm_nonneg _) zero_le_one
    exact (real_inner_le_norm _ _).trans (h4.trans (mul_one (1 : ℝ)).le)
  rw [g6a_F2_somme]
  linarith

/-- `∑ (X_n λ)² = |q|² |w|² - λ²`, avec `λ = ⟨w, q⟩`. -/
theorem g6a_gradient_lambda (w q : HH) : ∑ k, inner ℝ w (im k * q) ^ 2 = ‖q‖ ^ 2 * ‖w‖ ^ 2 - inner ℝ w q ^ 2 := by
  have h := congrArg (fun z => inner ℝ w z) (repere q w)
  simp only [inner_sum, inner_smul_right, inner_sub_right, real_inner_self_eq_norm_sq] at h
  simp only [pow_two] at h ⊢
  exact h

/-- La deuxième fonction d'essai, `arctan (λ/s) X_n λ`. -/
def g6a_G (s : ℝ) (w n q : HH) : ℝ := Real.arctan (inner ℝ w q / s) * inner ℝ w (n * q)

/-- Sa dérivée le long de `q ↦ n q`. -/
def g6a_G1 (s : ℝ) (w n q : HH) : ℝ :=
  1 / (1 + (inner ℝ w q / s) ^ 2) * (inner ℝ w (n * q) / s) * inner ℝ w (n * q) + Real.arctan (inner ℝ w q / s) * inner ℝ w (n * (n * q))

theorem g6a_G_contDiff (s : ℝ) (w n : HH) : ContDiff ℝ 1 (g6a_G s w n) :=
  ((contDiff_const.inner ℝ contDiff_id).div_const s).arctan.mul (contDiff_const.inner ℝ (contDiff_const.mul contDiff_id))

theorem g6a_G1_continue (s : ℝ) (w n : HH) : Continuous (g6a_G1 s w n) := by
  have hl : Continuous fun q : HH => inner ℝ w q / s := (continuous_const.inner continuous_id).div_const s
  have hn : Continuous fun q : HH => n * q := continuous_const.mul continuous_id
  have hl1 : Continuous fun q : HH => inner ℝ w (n * q) := continuous_const.inner hn
  have hl2 : Continuous fun q : HH => inner ℝ w (n * (n * q)) := continuous_const.inner (continuous_const.mul hn)
  have hd : Continuous fun q : HH => 1 / (1 + (inner ℝ w q / s) ^ 2) :=
    continuous_const.div (continuous_const.add (hl.pow 2)) fun q => by positivity
  exact ((hd.mul (hl1.div_const s)).mul hl1).add ((Real.continuous_arctan.comp hl).mul hl2)

theorem g6a_G_derive (s : ℝ) (w n q : HH) : HasDerivAt (fun θ : ℝ => g6a_G s w n (q + θ • (n * q))) (g6a_G1 s w n q) 0 := by
  have h := g6a_ligne q (n * q)
  have h1 := (((hasDerivAt_const (0 : ℝ) w).inner ℝ h).div_const s).arctan
  have h2 := (hasDerivAt_const (0 : ℝ) w).inner ℝ (h.const_mul n)
  refine (h1.mul h2).congr_deriv ?_
  simp only [g6a_G1, zero_smul, add_zero, inner_zero_left]

/-- L'inégalité ponctuelle du lemme 7. `x` est `X_n λ`, `y` est `X_n F`, `l` est `λ`, `t` est `arctan (λ/s)`, `G` est `∑ X_n X_n F`, `T = √(C/β)`.
La première parenthèse et `G + β ∑ y²` sont de moyenne nulle sous `e^{βF}`. L'inégalité de Cauchy–Schwarz du texte est remplacée par
`|x y| ≤ y²/(2T) + T x²/2`, qui évite de majorer une intégrale par une racine d'intégrale. -/
theorem g6a_ponctuel {s T β l t G : ℝ} {x y : Fin 3 → ℝ} (hs : 0 < s) (hT : 0 < T) (hβ : 0 ≤ β)
    (ht : |t| ≤ Real.pi / 2) (hx : ∑ k, x k ^ 2 = 1 - l ^ 2) (hG : -(β * T ^ 2) ≤ G) :
    (1 + s ^ 2) * (s / (s ^ 2 + l ^ 2)) ≤
      (s / (s ^ 2 + l ^ 2) * ∑ k, x k ^ 2 - 3 * (t * l) + β * (t * ∑ k, x k * y k))
        + Real.pi / (4 * T) * (G + β * ∑ k, y k ^ 2) + (s + Real.pi / 2 * (3 + β * T)) := by
  have hπ : 0 < Real.pi := Real.pi_pos
  have hx0 : 0 ≤ ∑ k, x k ^ 2 := Finset.sum_nonneg fun k _ => sq_nonneg _
  have hl2 : l ^ 2 ≤ 1 := by linarith
  have hl1 : |l| ≤ 1 := abs_le_one_iff_mul_self_le_one.2 (by nlinarith)
  -- le terme en `λ arctan`
  have h1 : t * l ≤ Real.pi / 2 := by
    calc t * l ≤ |t * l| := le_abs_self _
      _ = |t| * |l| := abs_mul t l
      _ ≤ Real.pi / 2 * 1 := mul_le_mul ht hl1 (abs_nonneg l) (by positivity)
      _ = Real.pi / 2 := mul_one _
  -- le produit scalaire des gradients
  have h2 : |∑ k, x k * y k| ≤ (∑ k, y k ^ 2) / (2 * T) + T / 2 := by
    have h3 : ∀ k, |x k * y k| ≤ y k ^ 2 / (2 * T) + T / 2 * x k ^ 2 := fun k => by
      have h4 : y k ^ 2 / (2 * T) + T / 2 * x k ^ 2 - |x k| * |y k| = (|y k| - T * |x k|) ^ 2 / (2 * T) := by
        field_simp
        rw [← sq_abs (x k), ← sq_abs (y k)]
        ring
      have h5 : 0 ≤ (|y k| - T * |x k|) ^ 2 / (2 * T) := by positivity
      rw [abs_mul]
      linarith
    calc |∑ k, x k * y k| ≤ ∑ k, |x k * y k| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ k, (y k ^ 2 / (2 * T) + T / 2 * x k ^ 2) := Finset.sum_le_sum fun k _ => h3 k
      _ = (∑ k, y k ^ 2) / (2 * T) + T / 2 * ∑ k, x k ^ 2 := by rw [Finset.sum_add_distrib, Finset.sum_div, Finset.mul_sum]
      _ ≤ (∑ k, y k ^ 2) / (2 * T) + T / 2 := by
        have h6 : T / 2 * ∑ k, x k ^ 2 ≤ T / 2 * 1 := mul_le_mul_of_nonneg_left (by nlinarith [sq_nonneg l]) (by positivity)
        linarith
  generalize (∑ k, x k * y k) = P at h2 ⊢
  generalize (∑ k, y k ^ 2) = Y at h2 ⊢
  have h7 : -(t * P) ≤ Real.pi / 2 * (Y / (2 * T) + T / 2) := by
    calc -(t * P) ≤ |t * P| := neg_le_abs _
      _ = |t| * |P| := abs_mul t P
      _ ≤ Real.pi / 2 * (Y / (2 * T) + T / 2) := mul_le_mul ht h2 (abs_nonneg P) (by positivity)
  have h8 : -(β * (t * P)) ≤ β * (Real.pi / 2 * (Y / (2 * T) + T / 2)) := by
    have h := mul_le_mul_of_nonneg_left h7 hβ
    linarith
  have h9 : Real.pi / (4 * T) * (-(β * T ^ 2) + β * Y) ≤ Real.pi / (4 * T) * (G + β * Y) :=
    mul_le_mul_of_nonneg_left (by linarith) (by positivity)
  have h10 : Real.pi / (4 * T) * (-(β * T ^ 2) + β * Y) = β * (Real.pi / 2 * (Y / (2 * T) + T / 2)) - Real.pi / 2 * (β * T) := by
    field_simp
    ring
  have h11 : s / (s ^ 2 + l ^ 2) * (∑ k, x k ^ 2) = (1 + s ^ 2) * (s / (s ^ 2 + l ^ 2)) - s := by
    rw [hx]
    field_simp
    ring
  rw [h11]
  linarith

/-- Les constantes du lemme 7 : `2 s (s + (π/2) (3 + √(β C))) ≤ 1/4`, avec `C = 12 D + 8` et `√(β C) = β √(C/β)`. -/
theorem g6a_constantes {D : ℕ} {β : ℝ} (hβ : 1 ≤ β) :
    2 * sB D β * (sB D β + Real.pi / 2 * (3 + β * Real.sqrt ((12 * D + 8) / β))) ≤ 1 / 4 := by
  have hβ0 : 0 < β := by linarith
  have hD : (0 : ℝ) ≤ D := Nat.cast_nonneg D
  set s := sB D β with hs
  set T := Real.sqrt ((12 * D + 8) / β) with hT
  have hT2 : T ^ 2 = (12 * D + 8) / β := Real.sq_sqrt (by positivity)
  have hT0 : 0 ≤ T := Real.sqrt_nonneg _
  have hs0 : 0 < s := by
    rw [hs, sB]
    positivity
  have hs2 : s ^ 2 * (960 * (4 * D + 7) * β) = 1 := by
    rw [hs, sB, inv_pow, Real.sq_sqrt (by positivity)]
    exact inv_mul_cancel₀ (by positivity)
  have hβT : β * T ^ 2 = 12 * D + 8 := by
    rw [hT2]
    field_simp
  -- `(s (3 + β T))² ≤ 1/160`
  have h1 : (3 + β * T) ^ 2 ≤ β * (6 * (4 * D + 7)) := by
    have h2 : (3 + β * T) ^ 2 ≤ 2 * 9 + 2 * (β * T) ^ 2 := by nlinarith [sq_nonneg (3 - β * T)]
    have h3 : (β * T) ^ 2 = β * (12 * D + 8) := by rw [← hβT]; ring
    rw [h3] at h2
    nlinarith
  have h4 : (s * (3 + β * T)) ^ 2 ≤ (0.07906 : ℝ) ^ 2 := by
    have h5 : (s * (3 + β * T)) ^ 2 ≤ s ^ 2 * (β * (6 * (4 * D + 7))) := by
      rw [mul_pow]
      exact mul_le_mul_of_nonneg_left h1 (sq_nonneg s)
    have h6 : s ^ 2 * (β * (6 * (4 * D + 7))) = 1 / 160 := by linear_combination (1 / 160) * hs2
    rw [h6] at h5
    exact h5.trans (by norm_num)
  have h7 : s * (3 + β * T) ≤ 0.07906 := (pow_le_pow_iff_left₀ (by positivity) (by norm_num) two_ne_zero).1 h4
  have h8 : s ^ 2 ≤ 1 / 6720 := by
    have h9 : (6720 : ℝ) ≤ 960 * (4 * D + 7) * β := by nlinarith
    have h10 : s ^ 2 * 6720 ≤ s ^ 2 * (960 * (4 * D + 7) * β) := mul_le_mul_of_nonneg_left h9 (sq_nonneg s)
    linarith
  have h11 : Real.pi * (s * (3 + β * T)) ≤ 3.1416 * 0.07906 :=
    mul_le_mul Real.pi_lt_d4.le h7 (by positivity) (by norm_num)
  have h12 : 2 * s * (s + Real.pi / 2 * (3 + β * T)) = 2 * s ^ 2 + Real.pi * (s * (3 + β * T)) := by ring
  rw [h12]
  norm_num at h11 ⊢
  linarith

/-- La somme sur `n = i, j, k` de `X_n G + β G X_n F`, pour `G = arctan (λ/s) X_n λ`. -/
theorem g6a_G1_somme {s : ℝ} (hs : 0 < s) (β : ℝ) (A ξ ψ w q : HH) :
    ∑ k, (g6a_G1 s w (im k) q + β * (g6a_G s w (im k) q * g6a_F1 A ξ ψ (im k) q))
      = s / (s ^ 2 + inner ℝ w q ^ 2) * ∑ k, inner ℝ w (im k * q) ^ 2 - 3 * (Real.arctan (inner ℝ w q / s) * inner ℝ w q)
        + β * (Real.arctan (inner ℝ w q / s) * ∑ k, inner ℝ w (im k * q) * g6a_F1 A ξ ψ (im k) q) := by
  have h1 : 1 / (1 + (inner ℝ w q / s) ^ 2) / s = s / (s ^ 2 + inner ℝ w q ^ 2) := by
    field_simp
  have h2 : ∀ k, g6a_G1 s w (im k) q + β * (g6a_G s w (im k) q * g6a_F1 A ξ ψ (im k) q)
      = s / (s ^ 2 + inner ℝ w q ^ 2) * inner ℝ w (im k * q) ^ 2 - Real.arctan (inner ℝ w q / s) * inner ℝ w q
        + β * (Real.arctan (inner ℝ w q / s) * (inner ℝ w (im k * q) * g6a_F1 A ξ ψ (im k) q)) := fun k => by
    rw [g6a_G1, g6a_G, g6a_im_carre, inner_neg_right, ← h1]
    ring
  simp only [h2, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul]
  push_cast
  ring

end AuxLemme7

/-- **Lemme 7.** Deux fois le lemme 1 : avec `X_n F e^{βF}`, puis avec `arctan(λ/s) X_n λ e^{βF}`. -/
theorem petite_boule {D : ℕ} {β : ℝ} (hβ : 1 ≤ β) {A ξ ψ w : HH} (hA : ‖A‖ ≤ 4 * D) (hξ : ‖ξ‖ ≤ 1) (hψ : ‖ψ‖ ≤ 1) (hw : ‖w‖ = 1) :
    ∫ u in {u : SU2 | |inner ℝ w (u : HH)| < sB D β},
        Real.exp (β * (inner ℝ A (u : HH) + inner ℝ ξ ((u : HH) * ψ * star (u : HH)))) ∂haar
      ≤ 1 / 4 * ∫ u : SU2, Real.exp (β * (inner ℝ A (u : HH) + inner ℝ ξ ((u : HH) * ψ * star (u : HH)))) ∂haar := by
  have hβ0 : 0 < β := by linarith
  have hs : 0 < sB D β := by
    unfold sB
    positivity
  have hT : 0 < Real.sqrt ((12 * D + 8) / β) := Real.sqrt_pos.2 (by positivity)
  have hT2 : β * Real.sqrt ((12 * D + 8) / β) ^ 2 = 12 * D + 8 := by
    rw [Real.sq_sqrt (by positivity)]
    field_simp
  have hcst := g6a_constantes (D := D) hβ
  generalize sB D β = s at hs hcst ⊢
  generalize Real.sqrt ((12 * D + 8) / β) = T at hT hT2 hcst
  -- le poids `e^{βF}` et les deux intégrandes de moyenne nulle
  let E : SU2 → ℝ := fun u => Real.exp (β * g6a_F A ξ ψ u)
  let a : Fin 3 → SU2 → ℝ := fun k u =>
    (g6a_G1 s w (im k) u + β * (g6a_G s w (im k) u * g6a_F1 A ξ ψ (im k) u)) * E u
  let b : Fin 3 → SU2 → ℝ := fun k u =>
    (g6a_F2 A ξ ψ (im k) u + β * (g6a_F1 A ξ ψ (im k) u * g6a_F1 A ξ ψ (im k) u)) * E u
  let M : ℝ := s + Real.pi / 2 * (3 + β * T)
  let g : SU2 → ℝ := fun u => 2 * s * (∑ k, a k u + Real.pi / (4 * T) * ∑ k, b k u + M * E u)
  have hE0 : ∀ u, 0 < E u := fun u => Real.exp_pos _
  -- continuité, donc intégrabilité
  have hcu : Continuous fun u : SU2 => (u : HH) := continuous_subtype_val
  have hcE : Continuous E := Real.continuous_exp.comp (continuous_const.mul ((g6a_F_contDiff A ξ ψ).continuous.comp hcu))
  have hcF1 : ∀ k, Continuous fun u : SU2 => g6a_F1 A ξ ψ (im k) u := fun k => (g6a_F1_contDiff A ξ ψ (im k)).continuous.comp hcu
  have hca : ∀ k, Continuous (a k) := fun k =>
    (((g6a_G1_continue s w (im k)).comp hcu).add
      (continuous_const.mul (((g6a_G_contDiff s w (im k)).continuous.comp hcu).mul (hcF1 k)))).mul hcE
  have hcb : ∀ k, Continuous (b k) := fun k =>
    (((g6a_F2_continue A ξ ψ (im k)).comp hcu).add (continuous_const.mul ((hcF1 k).mul (hcF1 k)))).mul hcE
  have hcA : Continuous fun u => ∑ k, a k u := continuous_finsetSum _ fun k _ => hca k
  have hcB : Continuous fun u => ∑ k, b k u := continuous_finsetSum _ fun k _ => hcb k
  have hcg : Continuous g :=
    continuous_const.mul ((hcA.add (continuous_const.mul hcB)).add (continuous_const.mul hcE))
  -- les deux intégrations par parties
  have ha0 : ∫ u, ∑ k, a k u ∂haar = 0 := by
    rw [integral_finsetSum _ fun k _ => g6a_integrable (hca k)]
    exact Finset.sum_eq_zero fun k _ => g6a_ipp (g6a_im_re k) β (g6a_G_contDiff s w (im k)) (g6a_F_contDiff A ξ ψ)
      (g6a_G_derive s w (im k)) (g6a_F_derive A ξ ψ (im k))
  have hb0 : ∫ u, ∑ k, b k u ∂haar = 0 := by
    rw [integral_finsetSum _ fun k _ => g6a_integrable (hcb k)]
    exact Finset.sum_eq_zero fun k _ => g6a_ipp (g6a_im_re k) β (g6a_F1_contDiff A ξ ψ (im k)) (g6a_F_contDiff A ξ ψ)
      (g6a_F1_derive A ξ ψ (im k)) (g6a_F_derive A ξ ψ (im k))
  have hgint : ∫ u, g u ∂haar = 2 * s * M * ∫ u, E u ∂haar := by
    have h1 : Integrable (fun u => ∑ k, a k u) haar := g6a_integrable hcA
    have h2 : Integrable (fun u => Real.pi / (4 * T) * ∑ k, b k u) haar := (g6a_integrable hcB).const_mul _
    have h12 : Integrable (fun u => ∑ k, a k u + Real.pi / (4 * T) * ∑ k, b k u) haar := h1.add h2
    have h3 : Integrable (fun u => M * E u) haar := (g6a_integrable hcE).const_mul _
    change ∫ u, 2 * s * (∑ k, a k u + Real.pi / (4 * T) * ∑ k, b k u + M * E u) ∂haar = _
    rw [integral_const_mul, integral_add h12 h3, integral_add h1 h2, integral_const_mul, integral_const_mul, ha0, hb0]
    ring
  -- l'inégalité ponctuelle
  have hpt : ∀ u : SU2, 2 * s * ((1 + s ^ 2) * (s / (s ^ 2 + inner ℝ w (u : HH) ^ 2))) * E u ≤ g u := fun u => by
    have hu : ‖(u : HH)‖ = 1 := CStarRing.norm_coe_unitary u
    have hx : ∑ k, inner ℝ w (im k * (u : HH)) ^ 2 = 1 - inner ℝ w (u : HH) ^ 2 := by
      rw [g6a_gradient_lambda, hu, hw]
      ring
    have ht : |Real.arctan (inner ℝ w (u : HH) / s)| ≤ Real.pi / 2 :=
      abs_le.2 ⟨(Real.neg_pi_div_two_lt_arctan _).le, (Real.arctan_lt_pi_div_two _).le⟩
    have hG : -(β * T ^ 2) ≤ ∑ k, g6a_F2 A ξ ψ (im k) (u : HH) := by
      rw [hT2]
      exact g6a_F2_minore hA hξ hψ hu
    have h1 := g6a_ponctuel hs hT hβ0.le ht hx (y := fun k => g6a_F1 A ξ ψ (im k) (u : HH)) hG
    have h2 : g u = 2 * s * ((s / (s ^ 2 + inner ℝ w (u : HH) ^ 2) * ∑ k, inner ℝ w (im k * (u : HH)) ^ 2
        - 3 * (Real.arctan (inner ℝ w (u : HH) / s) * inner ℝ w (u : HH))
        + β * (Real.arctan (inner ℝ w (u : HH) / s) * ∑ k, inner ℝ w (im k * (u : HH)) * g6a_F1 A ξ ψ (im k) (u : HH)))
        + Real.pi / (4 * T) * (∑ k, g6a_F2 A ξ ψ (im k) (u : HH) + β * ∑ k, g6a_F1 A ξ ψ (im k) (u : HH) ^ 2)
        + (s + Real.pi / 2 * (3 + β * T))) * E u := by
      rw [← g6a_G1_somme hs β A ξ ψ w (u : HH)]
      have h3 : ∑ k, g6a_F2 A ξ ψ (im k) (u : HH) + β * ∑ k, g6a_F1 A ξ ψ (im k) (u : HH) ^ 2
          = ∑ k, (g6a_F2 A ξ ψ (im k) (u : HH) + β * (g6a_F1 A ξ ψ (im k) (u : HH) * g6a_F1 A ξ ψ (im k) (u : HH))) := by
        rw [Finset.sum_add_distrib, Finset.mul_sum]
        simp only [pow_two]
      rw [h3]
      simp only [g, a, b, M, ← Finset.sum_mul]
      ring
    rw [h2]
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left h1 (by positivity)) (hE0 u).le
  have hg0 : ∀ u, 0 ≤ g u := fun u => le_trans (mul_nonneg (by positivity) (hE0 u).le) (hpt u)
  have hgS : ∀ u ∈ {u : SU2 | |inner ℝ w (u : HH)| < s}, E u ≤ g u := fun u hu => by
    have h1 : inner ℝ w (u : HH) ^ 2 ≤ s ^ 2 := by
      rw [← sq_abs (inner ℝ w (u : HH))]
      exact pow_le_pow_left₀ (abs_nonneg _) (le_of_lt hu) 2
    have h2 : 1 ≤ 2 * s * ((1 + s ^ 2) * (s / (s ^ 2 + inner ℝ w (u : HH) ^ 2))) := by
      have h3 : 2 * s * ((1 + s ^ 2) * (s / (s ^ 2 + inner ℝ w (u : HH) ^ 2)))
          = 2 * s ^ 2 * (1 + s ^ 2) / (s ^ 2 + inner ℝ w (u : HH) ^ 2) := by
        field_simp
      rw [h3, le_div_iff₀ (by positivity)]
      nlinarith [sq_nonneg (s ^ 2)]
    calc E u = 1 * E u := (one_mul _).symm
      _ ≤ _ := mul_le_mul_of_nonneg_right h2 (hE0 u).le
      _ ≤ g u := hpt u
  have hmS : MeasurableSet {u : SU2 | |inner ℝ w (u : HH)| < s} :=
    (isOpen_lt (continuous_const.inner hcu).abs continuous_const).measurableSet
  calc ∫ u in {u : SU2 | |inner ℝ w (u : HH)| < s}, E u ∂haar
      ≤ ∫ u in {u : SU2 | |inner ℝ w (u : HH)| < s}, g u ∂haar :=
        setIntegral_mono_on (g6a_integrable hcE).integrableOn (g6a_integrable hcg).integrableOn hmS hgS
    _ ≤ ∫ u, g u ∂haar := setIntegral_le_integral (g6a_integrable hcg) (ae_of_all _ hg0)
    _ = 2 * s * M * ∫ u, E u ∂haar := hgint
    _ ≤ 1 / 4 * ∫ u, E u ∂haar := mul_le_mul_of_nonneg_right hcst (integral_nonneg fun u => (hE0 u).le)

/-- Couple « bon » à l'échelle `s`. -/
def Bon (s : ℝ) (g h : HH) : Prop := ∀ t : ℝ, s ≤ ‖g.im - t • h.im‖ ∧ s ≤ ‖h.im - t • g.im‖

section AuxLemme8
omit hN

/-- `‖g a - a g‖² = 4 |Im g × Im a|²`. -/
theorem g6a_commutateur (g a : HH) : ‖g * a - a * g‖ ^ 2 = 4 * ((g.imJ * a.imK - g.imK * a.imJ) ^ 2
    + (g.imK * a.imI - g.imI * a.imK) ^ 2 + (g.imI * a.imJ - g.imJ * a.imI) ^ 2) := by
  rw [g6a_norme_carre]
  simp only [Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub,
    Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  ring

/-- Le cœur du lemme 8, en coordonnées : `p - t r` est orthogonal à `a`, `t² ≤ 1`. -/
theorem g6a_axes_reel {s t p₁ p₂ p₃ r₁ r₂ r₃ a₁ a₂ a₃ : ℝ}
    (hs : s ^ 2 ≤ (p₁ - t * r₁) ^ 2 + (p₂ - t * r₂) ^ 2 + (p₃ - t * r₃) ^ 2) (ht : t ^ 2 ≤ 1)
    (ho : (p₁ - t * r₁) * a₁ + (p₂ - t * r₂) * a₂ + (p₃ - t * r₃) * a₃ = 0) :
    s ^ 2 * (a₁ ^ 2 + a₂ ^ 2 + a₃ ^ 2)
      ≤ 2 * ((p₂ * a₃ - p₃ * a₂) ^ 2 + (p₃ * a₁ - p₁ * a₃) ^ 2 + (p₁ * a₂ - p₂ * a₁) ^ 2)
        + 2 * ((r₂ * a₃ - r₃ * a₂) ^ 2 + (r₃ * a₁ - r₁ * a₃) ^ 2 + (r₁ * a₂ - r₂ * a₁) ^ 2) := by
  have h1 := mul_le_mul_of_nonneg_right hs (show 0 ≤ a₁ ^ 2 + a₂ ^ 2 + a₃ ^ 2 by positivity)
  -- identité de Lagrange pour `p - t r` et `a`
  have h2 : ((p₁ - t * r₁) ^ 2 + (p₂ - t * r₂) ^ 2 + (p₃ - t * r₃) ^ 2) * (a₁ ^ 2 + a₂ ^ 2 + a₃ ^ 2)
      = ((p₂ * a₃ - p₃ * a₂) - t * (r₂ * a₃ - r₃ * a₂)) ^ 2 + ((p₃ * a₁ - p₁ * a₃) - t * (r₃ * a₁ - r₁ * a₃)) ^ 2
        + ((p₁ * a₂ - p₂ * a₁) - t * (r₁ * a₂ - r₂ * a₁)) ^ 2
        + ((p₁ - t * r₁) * a₁ + (p₂ - t * r₂) * a₂ + (p₃ - t * r₃) * a₃) ^ 2 := by ring
  have h3 : ∀ x y : ℝ, (x - t * y) ^ 2 ≤ 2 * x ^ 2 + 2 * y ^ 2 := fun x y => by
    nlinarith [sq_nonneg (x + t * y), mul_nonneg (sub_nonneg.2 ht) (sq_nonneg y)]
  rw [h2, ho] at h1
  linarith [h3 (p₂ * a₃ - p₃ * a₂) (r₂ * a₃ - r₃ * a₂), h3 (p₃ * a₁ - p₁ * a₃) (r₃ * a₁ - r₁ * a₃),
    h3 (p₁ * a₂ - p₂ * a₁) (r₁ * a₂ - r₂ * a₁)]

/-- Le lemme 8 quand la composante de `Im g` sur `a` est la plus petite des deux. -/
theorem g6a_axes_ordonnes {s : ℝ} (hs : 0 < s) {g h : HH} (hb : ∀ t : ℝ, s ≤ ‖g.im - t • h.im‖) (a : HH) (ha : a.re = 0)
    (hle : |g.imI * a.imI + g.imJ * a.imJ + g.imK * a.imK| ≤ |h.imI * a.imI + h.imJ * a.imJ + h.imK * a.imK|) :
    2 * s ^ 2 * ‖a‖ ^ 2 ≤ ‖g * a - a * g‖ ^ 2 + ‖h * a - a * h‖ ^ 2 := by
  have hb2 : ∀ t : ℝ, s ^ 2 ≤ (g.imI - t * h.imI) ^ 2 + (g.imJ - t * h.imJ) ^ 2 + (g.imK - t * h.imK) ^ 2 := fun t => by
    have h1 := pow_le_pow_left₀ hs.le (hb t) 2
    rw [g6a_norme_carre] at h1
    simpa only [Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub, Quaternion.re_smul, Quaternion.imI_smul,
      Quaternion.imJ_smul, Quaternion.imK_smul, Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im, smul_eq_mul,
      mul_zero, sub_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, zero_add] using h1
  -- le coefficient `t` qui rend `Im g - t Im h` orthogonal à `a`
  obtain ⟨t, ht, ho⟩ : ∃ t : ℝ, t ^ 2 ≤ 1 ∧ (g.imI - t * h.imI) * a.imI + (g.imJ - t * h.imJ) * a.imJ + (g.imK - t * h.imK) * a.imK = 0 := by
    generalize hp : g.imI * a.imI + g.imJ * a.imJ + g.imK * a.imK = p at hle
    generalize hq : h.imI * a.imI + h.imJ * a.imJ + h.imK * a.imK = q at hle
    rcases eq_or_ne q 0 with h0 | h0
    · have hp0 : p = 0 := abs_eq_zero.1 (le_antisymm (by simpa [h0] using hle) (abs_nonneg p))
      exact ⟨0, by norm_num, by linear_combination hp + hp0⟩
    · refine ⟨p / q, ?_, ?_⟩
      · rw [div_pow, div_le_one (by positivity)]
        exact sq_le_sq.2 hle
      · have h1 : p / q * q = p := div_mul_cancel₀ p h0
        linear_combination hp - p / q * hq - h1
  have h1 := g6a_axes_reel (hb2 t) ht ho
  rw [g6a_commutateur, g6a_commutateur, g6a_norme_carre a, ha]
  linarith

end AuxLemme8

/-- **Lemme 8.** Cinq lignes sur le papier. -/
theorem deux_axes {s : ℝ} (hs : 0 < s) {g h : HH} (hb : Bon s g h) (a : HH) (ha : a.re = 0) :
    2 * s ^ 2 * ‖a‖ ^ 2 ≤ ‖g * a - a * g‖ ^ 2 + ‖h * a - a * h‖ ^ 2 := by
  rcases le_total |g.imI * a.imI + g.imJ * a.imJ + g.imK * a.imK| |h.imI * a.imI + h.imJ * a.imJ + h.imK * a.imK| with hle | hle
  · exact g6a_axes_ordonnes hs (fun t => (hb t).1) a ha hle
  · rw [add_comm]
    exact g6a_axes_ordonnes hs (fun t => (hb t).2) a ha hle

section AuxLemme8bis
omit hN

/-- Tourner conserve la norme. -/
theorem g6a_norme_tourne (g : SU2) (a : HH) : ‖tourne g a‖ = ‖a‖ := by
  have h1 : star (g : HH) = ((star g : SU2) : HH) := rfl
  rw [tourne, h1, CStarRing.norm_mul_coe_unitary, CStarRing.norm_coe_unitary_mul]

/-- Identité du parallélogramme à trois termes. -/
theorem g6a_trois_termes (x y z : HH) :
    ‖x + y + z‖ ^ 2 = 3 * (‖x‖ ^ 2 + ‖y‖ ^ 2 + ‖z‖ ^ 2) - ‖x - y‖ ^ 2 - ‖x - z‖ ^ 2 - ‖y - z‖ ^ 2 := by
  simp only [g6a_norme_carre, Quaternion.re_add, Quaternion.imI_add, Quaternion.imJ_add, Quaternion.imK_add,
    Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub]
  ring

/-- `‖b - g⁻¹ b g‖ = ‖g b - b g‖`. -/
theorem g6a_ecart_tourne (g : SU2) (b : HH) : ‖b - tourne g b‖ = ‖(g : HH) * b - b * (g : HH)‖ := by
  have hg : (g : HH) * star (g : HH) = 1 := Unitary.coe_mul_star_self g
  have h1 : (g : HH) * (b - tourne g b) = (g : HH) * b - b * (g : HH) := by
    rw [tourne, mul_sub, ← mul_assoc, ← mul_assoc, hg, one_mul]
  rw [← h1, CStarRing.norm_coe_unitary_mul]

end AuxLemme8bis

/-- **Lemme 8 bis.** Identité du parallélogramme à trois termes. -/
theorem trois_mots {s : ℝ} (hs : 0 < s) (hs1 : s ≤ 1) {g h : SU2} (hb : Bon s (g : HH) (h : HH)) (a : HH) (ha : a.re = 0) :
    ‖tourne g a + tourne h a + tourne (h * g) a‖ ≤ 3 * (1 - s ^ 2 / 9) * ‖a‖ := by
  have hh : (h : HH) * star (h : HH) = 1 := Unitary.coe_mul_star_self h
  -- `b = h⁻¹ a h` est imaginaire, de même norme que `a`
  have hbre : (tourne h a).re = 0 := by
    have h1 : (tourne h a).re = a.re * ((h : HH) * star (h : HH)).re := by
      simp only [tourne, Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul,
        Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star]
      ring
    rw [h1, ha, zero_mul]
  have hbn : ‖tourne h a‖ = ‖a‖ := g6a_norme_tourne h a
  -- le troisième mot
  have h2 : tourne (h * g) a = tourne g (tourne h a) := by
    simp only [tourne, Submonoid.coe_mul, star_mul, mul_assoc]
  -- les deux écarts
  have e1 : ‖tourne h a - tourne g (tourne h a)‖ = ‖(g : HH) * tourne h a - tourne h a * (g : HH)‖ := g6a_ecart_tourne g _
  have e2 : ‖tourne g a - tourne g (tourne h a)‖ = ‖(h : HH) * tourne h a - tourne h a * (h : HH)‖ := by
    have h3 : tourne g a - tourne g (tourne h a) = tourne g (a - tourne h a) := by
      simp only [tourne, mul_sub, sub_mul]
    have h4 : (h : HH) * tourne h a = a * (h : HH) := by
      rw [tourne, ← mul_assoc, ← mul_assoc, hh, one_mul]
    rw [h3, g6a_norme_tourne, h4, ← sub_mul, CStarRing.norm_mul_coe_unitary]
  have h5 := deux_axes hN hs hb (tourne h a) hbre
  rw [← e1, ← e2, hbn] at h5
  have h6 := g6a_trois_termes (tourne g a) (tourne h a) (tourne g (tourne h a))
  rw [g6a_norme_tourne g, g6a_norme_tourne g, hbn] at h6
  rw [h2]
  have hs2 : s ^ 2 ≤ 1 := pow_le_one₀ hs.le hs1
  have h7 : 0 ≤ 3 * (1 - s ^ 2 / 9) * ‖a‖ := mul_nonneg (by linarith) (norm_nonneg a)
  refine (pow_le_pow_iff_left₀ (norm_nonneg _) h7 two_ne_zero).1 ?_
  have h8 : 0 ≤ (s ^ 2 * ‖a‖) ^ 2 := sq_nonneg _
  have h9 : 0 ≤ ‖tourne g a - tourne h a‖ ^ 2 := sq_nonneg _
  rw [h6]
  have h10 : (3 * (1 - s ^ 2 / 9) * ‖a‖) ^ 2 = 9 * ‖a‖ ^ 2 - 2 * s ^ 2 * ‖a‖ ^ 2 + (s ^ 2 * ‖a‖) ^ 2 / 9 := by ring
  rw [h10]
  linarith

open Classical in
/-- `c(p, U)`. -/
def perteBoite (β : ℝ) (U : ChampU N) (p : Site N) : ℝ :=
  if Bon (sB (d + 2) β) (hol U p (mot p 0) : HH) (hol U p (mot p 1) : HH) then 1 - sB (d + 2) β ^ 2 / 9 else 1

omit [∀ i, NeZero (N i)] hN in
/-- `Re (a u b) = ⟨(b a)*, u⟩`. -/
theorem g6b_re_direct (a b u : SU2) : ((a * u * b : SU2) : HH).re = inner ℝ (star ((b * a : SU2) : HH)) (u : HH) := by
  rw [Quaternion.inner_def]
  simp only [Submonoid.coe_mul, Quaternion.re_mul, star_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star,
    Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  ring

omit [∀ i, NeZero (N i)] hN in
/-- `Re (a u⁻¹ b) = ⟨b a, u⟩`. -/
theorem g6b_re_inverse (a b u : SU2) : ((a * u⁻¹ * b : SU2) : HH).re = inner ℝ ((b * a : SU2) : HH) (u : HH) := by
  rw [Quaternion.inner_def, ← Unitary.star_eq_inv]
  simp only [Submonoid.coe_mul, Unitary.coe_star, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star,
    Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  ring

omit [∀ i, NeZero (N i)] in
/-- Un pas unité n'est pas nul : les côtés valent au moins 4. -/
theorem g6b_unite_ne (ν : Fin (d + 2)) : unite N ν ≠ 0 := by
  intro h
  have h1 : (1 : ZMod (N ν)) = 0 := by
    have := congrFun h ν
    simpa [unite] using this
  have : Fact (1 < N ν) := ⟨by have := hN ν; omega⟩
  exact one_ne_zero h1

omit [∀ i, NeZero (N i)] in
/-- Une plaquette contient un lien donné au plus une fois : sa trace est affine en ce lien, de pente au plus le nombre de côtés égaux au lien. -/
theorem g6b_plaquette (U : ChampU N) (l : Lien N) (x : Site N) {μ ν : Fin (d + 2)} (hμν : μ ≠ ν) :
    ∃ (c : ℝ) (a : HH), ‖a‖ ≤ (if (x, μ) = l then (1 : ℝ) else 0) + (if (x + unite N μ, ν) = l then 1 else 0)
        + (if (x + unite N ν, μ) = l then 1 else 0) + (if (x, ν) = l then 1 else 0) ∧
      ∀ u : SU2, ((plaquette (Function.update U l u) x μ ν : SU2) : HH).re = c + inner ℝ a (u : HH) := by
  have hν : unite N ν ≠ 0 := g6b_unite_ne hN ν
  have hμ : unite N μ ≠ 0 := g6b_unite_ne hN μ
  have p0 : ∀ c : Prop, ∀ [Decidable c], (0 : ℝ) ≤ if c then 1 else 0 := by intro c _; split_ifs <;> norm_num
  have h24 : (x + unite N μ, ν) ≠ (x, ν) := by simpa using hμ
  have h31 : (x + unite N ν, μ) ≠ (x, μ) := by simpa using hν
  have h12 : ∀ y z : Site N, (y, μ) ≠ (z, ν) := by intro y z h; exact hμν (Prod.ext_iff.1 h).2
  by_cases e1 : (x, μ) = l
  · -- premier côté
    subst e1
    refine ⟨0, star (((U (x + unite N μ, ν) * (U (x + unite N ν, μ))⁻¹ * (U (x, ν))⁻¹) * 1 : SU2) : HH), ?_, fun u => ?_⟩
    · have := p0 ((x + unite N μ, ν) = (x, μ)); have := p0 ((x + unite N ν, μ) = (x, μ)); have := p0 ((x, ν) = (x, μ))
      rw [norm_star, CStarRing.norm_coe_unitary, ite_eq_left rfl]; linarith
    · rw [zero_add, ← g6b_re_direct]
      simp only [plaquette, Function.update_self, Function.update_of_ne h31, Function.update_of_ne (h12 _ _).symm, one_mul, mul_assoc]
  by_cases e2 : (x + unite N μ, ν) = l
  · -- deuxième côté
    subst e2
    refine ⟨0, star ((((U (x + unite N ν, μ))⁻¹ * (U (x, ν))⁻¹) * U (x, μ) : SU2) : HH), ?_, fun u => ?_⟩
    · have := p0 ((x, μ) = (x + unite N μ, ν)); have := p0 ((x + unite N ν, μ) = (x + unite N μ, ν)); have := p0 ((x, ν) = (x + unite N μ, ν))
      rw [norm_star, CStarRing.norm_coe_unitary, ite_eq_left (rfl : (x + unite N μ, ν) = (x + unite N μ, ν))]; linarith
    · rw [zero_add, ← g6b_re_direct]
      simp only [plaquette, Function.update_self, Function.update_of_ne (h12 _ _), Function.update_of_ne h24.symm, mul_assoc]
  by_cases e3 : (x + unite N ν, μ) = l
  · -- troisième côté, parcouru à l'envers
    subst e3
    refine ⟨0, (((U (x, ν))⁻¹ * (U (x, μ) * U (x + unite N μ, ν)) : SU2) : HH), ?_, fun u => ?_⟩
    · have := p0 ((x, μ) = (x + unite N ν, μ)); have := p0 ((x + unite N μ, ν) = (x + unite N ν, μ)); have := p0 ((x, ν) = (x + unite N ν, μ))
      rw [CStarRing.norm_coe_unitary, ite_eq_left (rfl : (x + unite N ν, μ) = (x + unite N ν, μ))]; linarith
    · rw [zero_add, ← g6b_re_inverse]
      simp only [plaquette, Function.update_self, Function.update_of_ne h31.symm, Function.update_of_ne (h12 _ _).symm]
  by_cases e4 : (x, ν) = l
  · -- quatrième côté, parcouru à l'envers
    subst e4
    refine ⟨0, ((1 * (U (x, μ) * U (x + unite N μ, ν) * (U (x + unite N ν, μ))⁻¹) : SU2) : HH), ?_, fun u => ?_⟩
    · have := p0 ((x, μ) = (x, ν)); have := p0 ((x + unite N μ, ν) = (x, ν)); have := p0 ((x + unite N ν, μ) = (x, ν))
      rw [CStarRing.norm_coe_unitary, ite_eq_left (rfl : (x, ν) = (x, ν))]; linarith
    · rw [zero_add, ← g6b_re_inverse]
      simp only [plaquette, Function.update_self, Function.update_of_ne h24, Function.update_of_ne (h12 _ _), mul_one]
  · -- la plaquette ne contient pas le lien
    refine ⟨((plaquette U x μ ν : SU2) : HH).re, 0, by simp [e1, e2, e3, e4], fun u => ?_⟩
    simp only [plaquette, Function.update_of_ne e1, Function.update_of_ne e2, Function.update_of_ne e3, Function.update_of_ne e4, inner_zero_left, add_zero]

omit hN in
/-- Une famille de liens parallèles translatée contient le lien `l` exactement une fois. -/
theorem g6b_compte (l : Lien N) (w : Site N) : ∑ x : Site N, ∑ ρ : Fin (d + 2), (if (x + w, ρ) = l then (1 : ℝ) else 0) = 1 := by
  rw [Finset.sum_eq_single (l.1 - w), Finset.sum_eq_single l.2]
  · simp
  · intro ρ _ hρ
    exact ite_eq_right fun h => hρ (Prod.ext_iff.1 h).2
  · simp
  · intro x _ hx
    refine Finset.sum_eq_zero fun ρ _ => ite_eq_right fun h => hx ?_
    exact eq_sub_of_add_eq (Prod.ext_iff.1 h).1
  · simp

/-- L'énergie comme fonction d'un seul lien : `C + ⟨A, u⟩ + ⟨φ_z, u φ_{z+μ} u⁻¹⟩`, `‖A‖ ≤ 4 (d + 2)`. Compter les plaquettes qui contiennent le lien :
quatre injections, une par côté, chacune avec un axe libre ; la borne grossière `4 (d + 2)` suffit. -/
theorem energie_un_lien (U : ChampU N) (φ : Site N → HH) (l : Lien N) :
    ∃ (C : ℝ) (A : HH), ‖A‖ ≤ 4 * (d + 2) ∧ ∀ u : SU2,
      actionU (Function.update U l u) + energie 1 (Function.update U l u) φ
        = C + inner ℝ A (u : HH) + inner ℝ (φ l.1) ((u : HH) * φ (l.1 + unite N l.2) * star (u : HH)) := by
  classical
  -- chaque terme de l'action, plaquette par plaquette
  have hP : ∀ (x : Site N) (μ ν : Fin (d + 2)), ∃ (c : ℝ) (a : HH),
      ‖a‖ ≤ (if (x, μ) = l then (1 : ℝ) else 0) + (if (x + unite N μ, ν) = l then 1 else 0)
        + (if (x + unite N ν, μ) = l then 1 else 0) + (if (x, ν) = l then 1 else 0) ∧
      ∀ u : SU2, (if μ < ν then ((plaquette (Function.update U l u) x μ ν : SU2) : HH).re else 0) = c + inner ℝ a (u : HH) := by
    intro x μ ν
    by_cases h : μ < ν
    · obtain ⟨c, a, ha, hu⟩ := g6b_plaquette hN U l x h.ne
      exact ⟨c, a, ha, fun u => by rw [ite_eq_left h, hu u]⟩
    · refine ⟨0, 0, ?_, fun u => by rw [ite_eq_right h, inner_zero_left, add_zero]⟩
      rw [norm_zero]; positivity
  choose c a ha hu using hP
  -- l'énergie des spins : seul le terme du lien `l` dépend de `u`
  let e : Lien N → ℝ := fun k => inner ℝ (φ k.1) ((U k : HH) * φ (k.1 + unite N k.2) * star (U k : HH))
  have hE : ∀ u : SU2, energie 1 (Function.update U l u) φ
      = ∑ k ∈ Finset.univ.erase l, e k + inner ℝ (φ l.1) ((u : HH) * φ (l.1 + unite N l.2) * star (u : HH)) := by
    intro u
    rw [energie, one_mul, ← Finset.sum_erase_add _ _ (Finset.mem_univ l), Function.update_self]
    congr 1
    refine Finset.sum_congr rfl fun k hk => ?_
    rw [Function.update_of_ne (Finset.ne_of_mem_erase hk)]
  refine ⟨∑ x, ∑ μ, ∑ ν, c x μ ν + ∑ k ∈ Finset.univ.erase l, e k, ∑ x, ∑ μ, ∑ ν, a x μ ν, ?_, fun u => ?_⟩
  · -- la borne : quatre côtés possibles, un axe libre pour chacun
    have h1 : ‖∑ x, ∑ μ, ∑ ν, a x μ ν‖ ≤ ∑ x, ∑ μ, ∑ ν, ((if (x, μ) = l then (1 : ℝ) else 0) + (if (x + unite N μ, ν) = l then 1 else 0)
        + (if (x + unite N ν, μ) = l then 1 else 0) + (if (x, ν) = l then 1 else 0)) := by
      refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun x _ => ?_)
      refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun μ _ => ?_)
      exact (norm_sum_le _ _).trans (Finset.sum_le_sum fun ν _ => ha x μ ν)
    have s0 : ∑ x : Site N, ∑ ρ : Fin (d + 2), (if (x, ρ) = l then (1 : ℝ) else 0) = 1 := by simpa using g6b_compte l 0
    have s1 : ∑ x : Site N, ∑ μ : Fin (d + 2), ∑ _ν : Fin (d + 2), (if (x, μ) = l then (1 : ℝ) else 0) = d + 2 := by
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, ← Finset.mul_sum, s0]; push_cast; ring
    have s2 : ∑ x : Site N, ∑ μ : Fin (d + 2), ∑ ν : Fin (d + 2), (if (x + unite N μ, ν) = l then (1 : ℝ) else 0) = d + 2 := by
      rw [Finset.sum_comm]
      simp only [g6b_compte l, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; push_cast; ring
    have s3 : ∑ x : Site N, ∑ μ : Fin (d + 2), ∑ ν : Fin (d + 2), (if (x + unite N ν, μ) = l then (1 : ℝ) else 0) = d + 2 := by
      rw [← s2]; exact Finset.sum_congr rfl fun x _ => Finset.sum_comm
    have s4 : ∑ x : Site N, ∑ _μ : Fin (d + 2), ∑ ν : Fin (d + 2), (if (x, ν) = l then (1 : ℝ) else 0) = d + 2 := by
      rw [← s1]; exact Finset.sum_congr rfl fun x _ => Finset.sum_comm
    refine h1.trans (le_of_eq ?_)
    simp only [Finset.sum_add_distrib, s1, s2, s3, s4]; ring
  · -- la formule
    have hS : actionU (Function.update U l u) = ∑ x, ∑ μ, ∑ ν, c x μ ν + inner ℝ (∑ x, ∑ μ, ∑ ν, a x μ ν) (u : HH) := by
      simp only [actionU, hu, Finset.sum_add_distrib, sum_inner]
    rw [hS, hE u]; ring

omit [∀ i, NeZero (N i)] hN in
/-- Un vecteur imaginaire de norme 1 orthogonal à l'axe de `h`. -/
theorem g6b_orthogonal (h : HH) : ∃ w : HH, ‖w‖ = 1 ∧ w.re = 0 ∧ inner ℝ w h.im = 0 := by
  -- un vecteur non nul qui convient, puis on le normalise
  have hv : ∃ v : HH, v ≠ 0 ∧ v.re = 0 ∧ inner ℝ v h.im = 0 := by
    by_cases h0 : h.imI = 0 ∧ h.imJ = 0
    · refine ⟨⟨0, 1, 0, 0⟩, fun e => one_ne_zero (congrArg QuaternionAlgebra.imI e), rfl, ?_⟩
      simp only [Quaternion.inner_def, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star,
        Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im, h0.1]
      ring
    · refine ⟨⟨0, h.imJ, -h.imI, 0⟩, fun e => h0 ⟨neg_eq_zero.1 (congrArg QuaternionAlgebra.imJ e), congrArg QuaternionAlgebra.imI e⟩, rfl, ?_⟩
      simp only [Quaternion.inner_def, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star,
        Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im]
      ring
  obtain ⟨v, hv0, hvr, hvh⟩ := hv
  refine ⟨‖v‖⁻¹ • v, norm_smul_inv_norm hv0, ?_, ?_⟩
  · rw [Quaternion.re_smul, hvr, smul_zero]
  · rw [real_inner_smul_left, hvh, mul_zero]

omit [∀ i, NeZero (N i)] hN in
/-- Si l'axe de `g` est à distance `< s` de la droite portée par l'axe de `h`, une composante de `g`, choisie d'après `h` seul, est `< s`. -/
theorem g6b_proche (s : ℝ) (h : HH) : ∃ w : HH, ‖w‖ = 1 ∧ ∀ (g : HH) (t : ℝ), ‖g.im - t • h.im‖ < s → |inner ℝ w g| < s := by
  obtain ⟨w, hw, hw0, hwh⟩ := g6b_orthogonal h
  refine ⟨w, hw, fun g t hg => ?_⟩
  have e : inner ℝ w g = inner ℝ w (g.im - t • h.im) := by
    rw [inner_sub_right, inner_smul_right, hwh, mul_zero, sub_zero, Quaternion.inner_def, Quaternion.inner_def, Quaternion.re_mul, Quaternion.re_mul]
    simp [hw0]
  calc |inner ℝ w g| = |inner ℝ w (g.im - t • h.im)| := by rw [e]
    _ ≤ ‖w‖ * ‖g.im - t • h.im‖ := abs_real_inner_le_norm _ _
    _ < s := by rw [hw, one_mul]; exact hg

omit [∀ i, NeZero (N i)] hN in
/-- `⟨w, K u^{±1} K'⟩ = ⟨w', u⟩` avec `‖w'‖ = ‖w‖ = 1`. -/
theorem g6b_deplace (K K' : SU2) (inv : Bool) {w : HH} (hw : ‖w‖ = 1) :
    ∃ w' : HH, ‖w'‖ = 1 ∧ ∀ u : SU2, inner ℝ w ((K * (if inv then u⁻¹ else u) * K' : SU2) : HH) = inner ℝ w' (u : HH) := by
  cases inv with
  | false =>
    refine ⟨star (K : HH) * w * star (K' : HH), ?_, fun u => ?_⟩
    · rw [norm_mul, norm_mul, norm_star, norm_star, CStarRing.norm_coe_unitary, CStarRing.norm_coe_unitary, hw]; norm_num
    · simp only [Bool.false_eq_true, ite_false, Quaternion.inner_def, Submonoid.coe_mul, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
        Quaternion.imJ_star, Quaternion.imK_star, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
      ring
  | true =>
    refine ⟨(K' : HH) * star w * (K : HH), ?_, fun u => ?_⟩
    · rw [norm_mul, norm_mul, norm_star, CStarRing.norm_coe_unitary, CStarRing.norm_coe_unitary, hw]; norm_num
    · rw [← Unitary.star_eq_inv]
      simp only [ite_true, Quaternion.inner_def, Submonoid.coe_mul, Unitary.coe_star, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
        Quaternion.imJ_star, Quaternion.imK_star, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
      ring

/-- Les deux liens libres d'une boîte partent de cette boîte. -/
theorem g6b_liens_boite (p : Site N) : boite (lienUn p).1 = boite p ∧ boite (lienDeux p).1 = boite p := by
  have h0 := boite_pas hN p 0 (by norm_num)
  have h2 := boite_pas hN p 2 le_rfl
  rw [zero_smul, add_zero] at h0
  constructor
  · unfold lienUn; split_ifs
    · rfl
    · exact h0.2
  · unfold lienDeux; dsimp only; split_ifs
    · exact h2.1
    · exact h2.2

omit [∀ i, NeZero (N i)] in
/-- Les deux liens libres sont distincts : deux pas sur l'axe 0 ne reviennent pas au départ, car le côté vaut au moins 4. -/
theorem g6b_liens_distincts (p : Site N) : lienDeux p ≠ lienUn p := by
  have h2 : (1 : ZMod (N 0)) + 1 ≠ 0 := by
    intro h
    have h' : ((2 : ℕ) : ZMod (N 0)) = 0 := (Nat.cast_two (R := ZMod (N 0))).trans (one_add_one_eq_two.symm.trans h)
    have := Nat.le_of_dvd (by norm_num) ((ZMod.natCast_eq_zero_iff 2 (N 0)).1 h')
    have := hN 0
    omega
  have hA : 2 • dep N (pasA p) ≠ 0 := by
    intro h
    have h0 := congrFun h 0
    rw [Pi.smul_apply, two_nsmul, Pi.zero_apply] at h0
    have hd : dep N (pasA p) 0 = 1 ∨ dep N (pasA p) 0 = -1 := by
      unfold dep pasA; dsimp only; split_ifs
      · left; simp [unite]
      · right; simp [unite]
    rcases hd with hd | hd <;> rw [hd] at h0
    · exact h2 h0
    · exact h2 (by rw [← neg_eq_zero, neg_add]; exact h0)
  intro h
  apply hA
  unfold lienUn lienDeux at h
  dsimp only at h
  split_ifs at h
  · exact add_eq_left.1 (Prod.ext_iff.1 h).1
  · exact add_eq_left.1 (add_right_cancel (Prod.ext_iff.1 h).1)

/-- Lien `ℓ₁` : les autres étant fixés, « l'axe de `h₀` est près de la droite de `h₁` » force `|⟨w, u⟩| < s` pour un `w` unitaire. -/
theorem g6b_evenement_un (U : ChampU N) (p : Site N) (s : ℝ) : ∃ w : HH, ‖w‖ = 1 ∧ ∀ (u : SU2) (t : ℝ),
    ‖(hol (Function.update U (lienUn p) u) p (mot p 0) : HH).im - t • (hol (Function.update U (lienUn p) u) p (mot p 1) : HH).im‖ < s →
      |inner ℝ w (u : HH)| < s := by
  obtain ⟨K, K', K'', inv, hK⟩ := hol_mot_liens hN U p
  have hU : ∀ u : SU2, Function.update (Function.update U (lienUn p) u) (lienDeux p) (U (lienDeux p)) = Function.update U (lienUn p) u := by
    intro u
    rw [Function.update_eq_iff]
    exact ⟨(Function.update_of_ne (g6b_liens_distincts hN p) u U).symm, fun _ _ => rfl⟩
  obtain ⟨w, hw, hwg⟩ := g6b_proche s ((K' * (if inv then U (lienDeux p) else (U (lienDeux p))⁻¹) * K'' : SU2) : HH)
  obtain ⟨w', hw', hww⟩ := g6b_deplace K 1 inv hw
  refine ⟨w', hw', fun u t ht => ?_⟩
  obtain ⟨h0, h1⟩ := hK u (U (lienDeux p))
  rw [hU u] at h0 h1
  rw [h0, h1] at ht
  rw [← hww u, mul_one]
  exact hwg _ t ht

/-- Lien `ℓ₂` : la même chose en échangeant `h₀` et `h₁`. -/
theorem g6b_evenement_deux (U : ChampU N) (p : Site N) (s : ℝ) : ∃ w : HH, ‖w‖ = 1 ∧ ∀ (u : SU2) (t : ℝ),
    ‖(hol (Function.update U (lienDeux p) u) p (mot p 1) : HH).im - t • (hol (Function.update U (lienDeux p) u) p (mot p 0) : HH).im‖ < s →
      |inner ℝ w (u : HH)| < s := by
  obtain ⟨K, K', K'', inv, hK⟩ := hol_mot_liens hN U p
  obtain ⟨w, hw, hwg⟩ := g6b_proche s ((K * (if inv then (U (lienUn p))⁻¹ else U (lienUn p)) : SU2) : HH)
  obtain ⟨w', hw', hww⟩ := g6b_deplace K' K'' (!inv) hw
  refine ⟨w', hw', fun u t ht => ?_⟩
  obtain ⟨h0, h1⟩ := hK (U (lienUn p)) u
  rw [Function.update_eq_self] at h0 h1
  rw [h0, h1] at ht
  rw [← hww u]
  have := hwg _ t ht
  cases inv <;> simpa using this

omit [∀ i, NeZero (N i)] hN in
/-- Un site visité est l'arrivée d'un début de la marche. -/
theorem g6b_visites (s : List (Pas (d + 2))) : ∀ (x z : Site N), visites x s z ≠ 0 → ∃ t, t <+: s ∧ arrivee x t = z := by
  induction s with
  | nil =>
    intro x z h
    refine ⟨[], List.nil_prefix, ?_⟩
    by_contra hz
    exact h (by simp only [visites]; exact Pi.single_eq_of_ne (fun e => hz e.symm) 1)
  | cons a s ih =>
    intro x z h
    by_cases hz : x = z
    · exact ⟨[], List.nil_prefix, hz⟩
    · have h1 : visites (x + dep N a) s z ≠ 0 := by
        intro h0
        apply h
        simp only [visites, Pi.add_apply, h0, add_zero]
        exact Pi.single_eq_of_ne (fun e => hz e.symm) 1
      obtain ⟨t, ht, e⟩ := ih _ _ h1
      exact ⟨a :: t, List.cons_prefix_cons.2 ⟨rfl, ht⟩, e⟩

/-- La perte d'une boîte ne lit que des liens issus de cette boîte. -/
theorem g6b_perte_ailleurs (β : ℝ) (U : ChampU N) (p : Site N) (l : Lien N) (u : SU2) (h : boite l.1 ≠ boite p) :
    perteBoite β (Function.update U l u) p = perteBoite β U p := by
  have e : ∀ i, hol (Function.update U l u) p (mot p i) = hol U p (mot p i) := by
    intro i
    refine hol_ailleurs hN U p (mot p i) l u ?_
    by_contra hv
    obtain ⟨t, ht, hz⟩ := g6b_visites (mot p i) p l.1 hv
    exact h (hz ▸ ((mot_proprietes hN p).2 i).2.2.2 t ht)
  unfold perteBoite
  rw [e 0, e 1]

omit [∀ i, NeZero (N i)] hN in
theorem g6b_transport_continue (x : Site N) (a : Pas (d + 2)) : Continuous fun U : ChampU N => transport U x a := by
  unfold transport
  split_ifs
  · exact continuous_apply _
  · exact (continuous_apply _).inv

omit [∀ i, NeZero (N i)] hN in
theorem g6b_hol_continue (s : List (Pas (d + 2))) : ∀ x : Site N, Continuous fun U : ChampU N => hol U x s := by
  induction s with
  | nil => intro x; exact continuous_const
  | cons a s ih => intro x; exact (g6b_transport_continue x a).mul (ih _)

omit [∀ i, NeZero (N i)] hN in
theorem g6b_plaquette_continue (x : Site N) (μ ν : Fin (d + 2)) : Continuous fun U : ChampU N => plaquette U x μ ν := by
  have hc : ∀ l : Lien N, Continuous fun U : ChampU N => U l := fun l => continuous_apply l
  unfold plaquette
  exact (((hc _).mul (hc _)).mul (hc _).inv).mul (hc _).inv

omit hN in
theorem g6b_action_continue : Continuous fun U : ChampU N => actionU U := by
  unfold actionU
  refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
  by_cases h : μ < ν
  · simp only [h, ite_true]
    exact Quaternion.continuous_re.comp (continuous_subtype_val.comp (g6b_plaquette_continue x μ ν))
  · simp only [h, ite_false]
    exact continuous_const

omit hN in
theorem g6b_energie_continue (β : ℝ) (φ : Site N → HH) : Continuous fun U : ChampU N => energie β U φ := by
  unfold energie
  refine continuous_const.mul (continuous_finsetSum _ fun l _ => continuous_const.inner ?_)
  have h : Continuous fun U : ChampU N => (U l : HH) := continuous_subtype_val.comp (continuous_apply l)
  exact (h.mul continuous_const).mul (continuous_star.comp h)

omit hN in
theorem g6b_proba : IsProbabilityMeasure (mesU N) := by unfold mesU; infer_instance

omit hN in
/-- Une fonction mesurable bornée est intégrable. -/
theorem g6b_integrable {F : ChampU N → ℝ} (hF : Measurable F) {B : ℝ} (h0 : ∀ U, 0 ≤ F U) (hB : ∀ U, F U ≤ B) : Integrable F (mesU N) :=
  haveI := g6b_proba (N := N)
  Integrable.of_bound hF.aestronglyMeasurable B (ae_of_all _ fun U => by rw [Real.norm_of_nonneg (h0 U)]; exact hB U)

omit hN in
/-- **Fubini sur un seul lien.** Pour comparer deux intégrales sur tous les liens il suffit de les comparer lien `l` libre, les autres fixés. -/
theorem g6b_un_lien (l : Lien N) {F G : ChampU N → ℝ} (hF : Measurable F) (hG : Measurable G) (hF0 : ∀ U, 0 ≤ F U) (hG0 : ∀ U, 0 ≤ G U)
    {B : ℝ} (hFB : ∀ U, F U ≤ B) (hGB : ∀ U, G U ≤ B)
    (h : ∀ U, ∫ u, F (Function.update U l u) ∂haar ≤ ∫ u, G (Function.update U l u) ∂haar) :
    ∫ U, F U ∂mesU N ≤ ∫ U, G U ∂mesU N := by
  have coupe : ∀ {K : ChampU N → ℝ}, Measurable K → (∀ U, 0 ≤ K U) → (∀ U, K U ≤ B) → ∀ U : ChampU N,
      Integrable (fun u : SU2 => K (Function.update U l u)) haar := by
    intro K hK h0 h1 U
    exact Integrable.of_bound (hK.comp (measurable_update U)).aestronglyMeasurable B
      (ae_of_all _ fun u => by rw [Real.norm_of_nonneg (h0 _)]; exact h1 _)
  rw [← ENNReal.ofReal_le_ofReal_iff (integral_nonneg hG0), ofReal_integral_eq_lintegral_ofReal (g6b_integrable hF hF0 hFB) (ae_of_all _ hF0),
    ofReal_integral_eq_lintegral_ofReal (g6b_integrable hG hG0 hGB) (ae_of_all _ hG0)]
  unfold mesU
  refine lintegral_le_of_lmarginal_le {l} hF.ennreal_ofReal hG.ennreal_ofReal ?_
  rw [lmarginal_singleton, lmarginal_singleton]
  intro U
  dsimp only
  rw [← ofReal_integral_eq_lintegral_ofReal (coupe hF hF0 hFB U) (ae_of_all _ fun _ => hF0 _),
    ← ofReal_integral_eq_lintegral_ofReal (coupe hG hG0 hGB U) (ae_of_all _ fun _ => hG0 _)]
  exact ENNReal.ofReal_le_ofReal (h U)

omit hN in
/-- Le poids de Boltzmann est continu et borné (l'espace des champs est compact). -/
theorem g6b_poids (β : ℝ) (φ : Site N → HH) : Continuous (fun U : ChampU N => Real.exp (β * actionU U + energie β U φ)) ∧
    ∃ B : ℝ, 0 ≤ B ∧ ∀ U : ChampU N, Real.exp (β * actionU U + energie β U φ) ≤ B := by
  have hc : Continuous fun U : ChampU N => Real.exp (β * actionU U + energie β U φ) :=
    Real.continuous_exp.comp ((continuous_const.mul g6b_action_continue).add (g6b_energie_continue β φ))
  obtain ⟨B, hB⟩ := (isCompact_range hc).bddAbove
  exact ⟨hc, B, (Real.exp_pos _).le.trans (hB ⟨1, rfl⟩), fun U => hB ⟨U, rfl⟩⟩

omit [∀ i, NeZero (N i)] hN in
theorem g6b_sB {β : ℝ} (hβ : 1 ≤ β) (D : ℕ) : 0 < sB D β ∧ sB D β ≤ 1 := by
  have h1 : (1 : ℝ) ≤ 960 * (4 * D + 7) * β := by
    have hD : (0 : ℝ) ≤ D := Nat.cast_nonneg D
    nlinarith [mul_nonneg hD (by linarith : (0 : ℝ) ≤ β)]
  have h2 : 1 ≤ Real.sqrt (960 * (4 * D + 7) * β) := by
    rw [← Real.sqrt_one]; exact Real.sqrt_le_sqrt h1
  exact ⟨inv_pos.2 (by linarith), inv_le_one_of_one_le₀ h2⟩

/-- **Un lien, un événement.** Si, les autres liens étant fixés, l'événement `S` force `|⟨w, u⟩| < s_β` pour un vecteur unitaire `w`, alors `S` porte au plus le
quart de la masse. `g` est un facteur entre 0 et 1 qui ne lit pas le lien. -/
theorem g6b_quart {β : ℝ} (hβ : 1 ≤ β) (φ : Site N → HH) (hφ : ∀ x, ‖φ x‖ ≤ 1) (l : Lien N) {g : ChampU N → ℝ} (hg : Measurable g)
    (hg0 : ∀ U, 0 ≤ g U) (hg1 : ∀ U, g U ≤ 1) (hgl : ∀ U u, g (Function.update U l u) = g U) {S : Set (ChampU N)} (hS : MeasurableSet S)
    (h : ∀ U, ∃ w : HH, ‖w‖ = 1 ∧ ∀ u : SU2, Function.update U l u ∈ S → |inner ℝ w (u : HH)| < sB (d + 2) β) :
    ∫ U, S.indicator (fun U => g U * Real.exp (β * actionU U + energie β U φ)) U ∂mesU N
      ≤ 1 / 4 * ∫ U, g U * Real.exp (β * actionU U + energie β U φ) ∂mesU N := by
  obtain ⟨hc, B, hB0, hB⟩ := g6b_poids (N := N) β φ
  have hm : Measurable fun U : ChampU N => g U * Real.exp (β * actionU U + energie β U φ) := hg.mul hc.measurable
  have h0 : ∀ U : ChampU N, 0 ≤ g U * Real.exp (β * actionU U + energie β U φ) := fun U => mul_nonneg (hg0 U) (Real.exp_pos _).le
  have h1 : ∀ U : ChampU N, g U * Real.exp (β * actionU U + energie β U φ) ≤ B := fun U =>
    (mul_le_of_le_one_left (Real.exp_pos _).le (hg1 U)).trans (hB U)
  rw [← integral_const_mul]
  refine g6b_un_lien l (B := B) (hm.indicator hS) (hm.const_mul _) (fun U => Set.indicator_nonneg (fun U _ => h0 U) U)
    (fun U => mul_nonneg (by norm_num) (h0 U)) (fun U => (Set.indicator_le_self' (fun U _ => h0 U) U).trans (h1 U))
    (fun U => by have := h0 U; have := h1 U; linarith) fun U => ?_
  obtain ⟨w, hw, hwS⟩ := h U
  obtain ⟨C, A, hA, hu⟩ := energie_un_lien hN U φ l
  -- le poids vu comme fonction du seul lien `l`
  let E : SU2 → ℝ := fun u => Real.exp (β * (inner ℝ A (u : HH) + inner ℝ (φ l.1) ((u : HH) * φ (l.1 + unite N l.2) * star (u : HH))))
  let T : Set SU2 := {u : SU2 | |inner ℝ w (u : HH)| < sB (d + 2) β}
  have hE : ∀ u : SU2, g (Function.update U l u) * Real.exp (β * actionU (Function.update U l u) + energie β (Function.update U l u) φ)
      = g U * Real.exp (β * C) * E u := by
    intro u
    have e1 : energie β (Function.update U l u) φ = β * energie 1 (Function.update U l u) φ := by unfold energie; rw [one_mul]
    rw [hgl, e1, ← mul_add, hu u, add_assoc C, mul_add β C, Real.exp_add]
    exact (mul_assoc _ _ _).symm
  have hEc : Continuous E := by
    have hv : Continuous fun u : SU2 => (u : HH) := continuous_subtype_val
    exact Real.continuous_exp.comp (continuous_const.mul ((continuous_const.inner hv).add
      (continuous_const.inner ((hv.mul continuous_const).mul (continuous_star.comp hv)))))
  have hT : MeasurableSet T := (isOpen_lt (continuous_const.inner continuous_subtype_val).abs continuous_const).measurableSet
  have hG : 0 ≤ g U * Real.exp (β * C) := mul_nonneg (hg0 U) (Real.exp_pos _).le
  have hpb : ∫ u in T, E u ∂haar ≤ 1 / 4 * ∫ u, E u ∂haar :=
    petite_boule hN (D := d + 2) hβ (by push_cast; exact hA) (hφ _) (hφ _) hw
  have hint : Integrable (T.indicator fun u => g U * Real.exp (β * C) * E u) haar :=
    ((continuous_const.mul hEc).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)).indicator hT
  calc ∫ u, S.indicator (fun U => g U * Real.exp (β * actionU U + energie β U φ)) (Function.update U l u) ∂haar
      ≤ ∫ u, T.indicator (fun u => g U * Real.exp (β * C) * E u) u ∂haar := by
        refine integral_mono_of_nonneg (ae_of_all _ fun u => Set.indicator_nonneg (fun U _ => h0 U) _) hint (ae_of_all _ fun u => ?_)
        by_cases hS' : Function.update U l u ∈ S
        · have hT' : u ∈ T := hwS u hS'
          simp only [Set.indicator_of_mem hS', Set.indicator_of_mem hT', hE u, le_refl]
        · simp only [Set.indicator_of_notMem hS']
          exact Set.indicator_nonneg (fun u _ => mul_nonneg hG (Real.exp_pos _).le) u
    _ = g U * Real.exp (β * C) * ∫ u in T, E u ∂haar := by rw [integral_indicator hT, integral_const_mul]
    _ ≤ g U * Real.exp (β * C) * (1 / 4 * ∫ u, E u ∂haar) := mul_le_mul_of_nonneg_left hpb hG
    _ = ∫ u, 1 / 4 * (g (Function.update U l u) * Real.exp (β * actionU (Function.update U l u) + energie β (Function.update U l u) φ)) ∂haar := by
        simp only [hE]
        rw [integral_const_mul, integral_const_mul]; ring

omit [∀ i, NeZero (N i)] hN in
/-- Les axes de deux mots, comme fonctions du champ : le défaut d'alignement est continu. -/
theorem g6b_ecart_continue (p : Site N) (s s' : List (Pas (d + 2))) (t : ℝ) :
    Continuous fun U : ChampU N => ‖(hol U p s : HH).im - t • (hol U p s' : HH).im‖ := by
  have h : ∀ r : List (Pas (d + 2)), Continuous fun U : ChampU N => (hol U p r : HH).im := fun r =>
    Quaternion.continuous_im.comp (continuous_subtype_val.comp (g6b_hol_continue r p))
  exact ((h s).sub ((h s').const_smul t)).norm

omit hN in
theorem g6b_perte_mesurable (β : ℝ) (p : Site N) : Measurable fun U : ChampU N => perteBoite β U p := by
  unfold perteBoite
  refine Measurable.ite ?_ measurable_const measurable_const
  have e : {U : ChampU N | Bon (sB (d + 2) β) (hol U p (mot p 0) : HH) (hol U p (mot p 1) : HH)}
      = ⋂ t : ℝ, {U | sB (d + 2) β ≤ ‖(hol U p (mot p 0) : HH).im - t • (hol U p (mot p 1) : HH).im‖} ∩
          {U | sB (d + 2) β ≤ ‖(hol U p (mot p 1) : HH).im - t • (hol U p (mot p 0) : HH).im‖} := by
    ext U; simp only [Bon, Set.mem_iInter, Set.mem_inter_iff, Set.mem_ofPred_eq]
  rw [e]
  exact (isClosed_iInter fun t => (isClosed_le continuous_const (g6b_ecart_continue p _ _ t)).inter
    (isClosed_le continuous_const (g6b_ecart_continue p _ _ t))).measurableSet

omit [∀ i, NeZero (N i)] hN in
theorem g6b_perte_bornes {β : ℝ} (hβ : 1 ≤ β) (U : ChampU N) (p : Site N) : 0 ≤ perteBoite β U p ∧ perteBoite β U p ≤ 1 := by
  obtain ⟨h0, h1⟩ := g6b_sB hβ (d + 2)
  have h2 : sB (d + 2) β ^ 2 ≤ 1 := pow_le_one₀ h0.le h1
  have h3 := sq_nonneg (sB (d + 2) β)
  unfold perteBoite
  split_ifs
  · constructor <;> linarith
  · constructor <;> norm_num

/-- **Une boîte** du lemme 9. Le couple `(h₀, h₁)` n'est pas bon seulement si l'un des deux axes est près de la droite de l'autre : deux événements, un par lien
libre, chacun de poids au plus 1/4 (`g6b_quart`). `g` : le produit des pertes des autres boîtes. -/
theorem g6b_une_boite {β : ℝ} (hβ : 1 ≤ β) (φ : Site N → HH) (hφ : ∀ x, ‖φ x‖ ≤ 1) (p : Site N) {g : ChampU N → ℝ} (hg : Measurable g)
    (hg0 : ∀ U, 0 ≤ g U) (hg1 : ∀ U, g U ≤ 1) (hgl : ∀ l : Lien N, boite l.1 = boite p → ∀ U u, g (Function.update U l u) = g U) :
    ∫ U, perteBoite β U p * (g U * Real.exp (β * actionU U + energie β U φ)) ∂mesU N
      ≤ (1 - sB (d + 2) β ^ 2 / 18) * ∫ U, g U * Real.exp (β * actionU U + energie β U φ) ∂mesU N := by
  obtain ⟨hc, B, hB0, hB⟩ := g6b_poids (N := N) β φ
  let s := sB (d + 2) β
  let F : ChampU N → ℝ := fun U => g U * Real.exp (β * actionU U + energie β U φ)
  let S₁ : Set (ChampU N) := {U | ∃ t : ℝ, ‖(hol U p (mot p 0) : HH).im - t • (hol U p (mot p 1) : HH).im‖ < s}
  let S₂ : Set (ChampU N) := {U | ∃ t : ℝ, ‖(hol U p (mot p 1) : HH).im - t • (hol U p (mot p 0) : HH).im‖ < s}
  have mesurable : ∀ r r' : List (Pas (d + 2)), MeasurableSet {U : ChampU N | ∃ t : ℝ, ‖(hol U p r : HH).im - t • (hol U p r' : HH).im‖ < s} := by
    intro r r'
    rw [Set.ofPred_exists]
    exact (isOpen_iUnion fun t => isOpen_lt (g6b_ecart_continue p r r' t) continuous_const).measurableSet
  have hS₁ : MeasurableSet S₁ := mesurable _ _
  have hS₂ : MeasurableSet S₂ := mesurable _ _
  have hF : Measurable F := hg.mul hc.measurable
  have hF0 : ∀ U, 0 ≤ F U := fun U => mul_nonneg (hg0 U) (Real.exp_pos _).le
  have hF1 : ∀ U, F U ≤ B := fun U => (mul_le_of_le_one_left (Real.exp_pos _).le (hg1 U)).trans (hB U)
  have q₁ : ∫ U, S₁.indicator F U ∂mesU N ≤ 1 / 4 * ∫ U, F U ∂mesU N :=
    g6b_quart hN hβ φ hφ (lienUn p) hg hg0 hg1 (hgl _ (g6b_liens_boite hN p).1) hS₁ fun U => by
      obtain ⟨w, hw, hwt⟩ := g6b_evenement_un hN U p s
      exact ⟨w, hw, fun u ⟨t, ht⟩ => hwt u t ht⟩
  have q₂ : ∫ U, S₂.indicator F U ∂mesU N ≤ 1 / 4 * ∫ U, F U ∂mesU N :=
    g6b_quart hN hβ φ hφ (lienDeux p) hg hg0 hg1 (hgl _ (g6b_liens_boite hN p).2) hS₂ fun U => by
      obtain ⟨w, hw, hwt⟩ := g6b_evenement_deux hN U p s
      exact ⟨w, hw, fun u ⟨t, ht⟩ => hwt u t ht⟩
  have hs2 : 0 ≤ s ^ 2 / 9 := by positivity
  -- borne de l'union, point par point
  have hpt : ∀ U, perteBoite β U p * F U ≤ (1 - s ^ 2 / 9) * F U + s ^ 2 / 9 * (S₁.indicator F U + S₂.indicator F U) := by
    intro U
    have i₁ : 0 ≤ S₁.indicator F U := Set.indicator_nonneg (fun U _ => hF0 U) U
    have i₂ : 0 ≤ S₂.indicator F U := Set.indicator_nonneg (fun U _ => hF0 U) U
    by_cases hb : Bon s (hol U p (mot p 0) : HH) (hol U p (mot p 1) : HH)
    · have e : perteBoite β U p = 1 - s ^ 2 / 9 := by unfold perteBoite; exact ite_eq_left hb
      rw [e]
      linarith [mul_nonneg hs2 (add_nonneg i₁ i₂)]
    · have e : perteBoite β U p = 1 := by unfold perteBoite; exact ite_eq_right hb
      have hU : F U ≤ S₁.indicator F U + S₂.indicator F U := by
        have hU' : U ∈ S₁ ∨ U ∈ S₂ := by
          unfold Bon at hb
          push Not at hb
          obtain ⟨t, ht⟩ := hb
          by_cases h1 : s ≤ ‖(hol U p (mot p 0) : HH).im - t • (hol U p (mot p 1) : HH).im‖
          · exact Or.inr ⟨t, ht h1⟩
          · exact Or.inl ⟨t, not_le.1 h1⟩
        rcases hU' with hU' | hU'
        · rw [Set.indicator_of_mem hU' F]; linarith
        · rw [Set.indicator_of_mem hU' F]; linarith
      rw [e]
      linarith [mul_le_mul_of_nonneg_left hU hs2]
  have iF : Integrable F (mesU N) := g6b_integrable hF hF0 hF1
  have i₁ : Integrable (S₁.indicator F) (mesU N) := iF.indicator hS₁
  have i₂ : Integrable (S₂.indicator F) (mesU N) := iF.indicator hS₂
  have i₃ : Integrable (fun U => S₁.indicator F U + S₂.indicator F U) (mesU N) := i₁.add i₂
  calc ∫ U, perteBoite β U p * F U ∂mesU N
      ≤ ∫ U, ((1 - s ^ 2 / 9) * F U + s ^ 2 / 9 * (S₁.indicator F U + S₂.indicator F U)) ∂mesU N :=
        integral_mono_of_nonneg (ae_of_all _ fun U => mul_nonneg (g6b_perte_bornes hβ U p).1 (hF0 U))
          ((iF.const_mul _).add (i₃.const_mul _)) (ae_of_all _ hpt)
    _ = (1 - s ^ 2 / 9) * ∫ U, F U ∂mesU N + s ^ 2 / 9 * (∫ U, S₁.indicator F U ∂mesU N + ∫ U, S₂.indicator F U ∂mesU N) := by
        rw [integral_add (iF.const_mul _) (i₃.const_mul _), integral_const_mul, integral_const_mul, integral_add i₁ i₂]
    _ ≤ (1 - s ^ 2 / 18) * ∫ U, F U ∂mesU N := by
        linarith [mul_le_mul_of_nonneg_left (add_le_add q₁ q₂) hs2]

/-- **Lemme 9.** D'abord une boîte (Fubini sur `lienUn p`, `lienDeux p`, `petite_boule` deux fois, borne de l'union), puis récurrence sur l'ensemble `P`.
Un lien de Haar à la fois : `DamierSU2.Pivot.integre` (SmallBoxSU2D4.lean [S], 31025) est la même formule pour 32 spins, la preuve se recopie. -/
theorem toutes_boites {β : ℝ} (hβ : 1 ≤ β) (φ : Site N → HH) (hφ : ∀ x, ‖φ x‖ ≤ 1) (P : Finset (Site N))
    (hP : Set.InjOn (fun p : Site N => boite p) P) :
    ∫ U, (∏ p ∈ P, perteBoite β U p) * Real.exp (β * actionU U + energie β U φ) ∂mesU N
      ≤ (1 - sB (d + 2) β ^ 2 / 18) ^ P.card * ∫ U, Real.exp (β * actionU U + energie β U φ) ∂mesU N := by
  classical
  obtain ⟨hs0, hs1⟩ := g6b_sB hβ (d + 2)
  have hq : 0 ≤ 1 - sB (d + 2) β ^ 2 / 18 := by
    have : sB (d + 2) β ^ 2 ≤ 1 := pow_le_one₀ hs0.le hs1
    linarith
  induction P using Finset.induction_on with
  | empty => simp
  | insert p P hp ih =>
    have hP' : Set.InjOn (fun p : Site N => boite p) P := hP.mono (by rw [Finset.coe_insert]; exact Set.subset_insert _ _)
    have hdis : ∀ p' ∈ P, boite p' ≠ boite p := by
      intro p' hp' e
      have : p' = p := hP (Finset.mem_coe.2 (Finset.mem_insert_of_mem hp')) (Finset.mem_coe.2 (Finset.mem_insert_self p P)) e
      exact hp (this ▸ hp')
    -- le produit des autres pertes : mesurable, entre 0 et 1, ne lit aucun lien issu de la boîte de `p`
    have hbox := g6b_une_boite hN hβ φ hφ p (g := fun U => ∏ p' ∈ P, perteBoite β U p')
      (Finset.measurable_prod _ fun p' _ => g6b_perte_mesurable β p')
      (fun U => Finset.prod_nonneg fun p' _ => (g6b_perte_bornes hβ U p').1)
      (fun U => Finset.prod_le_one₀ (fun p' _ => (g6b_perte_bornes hβ U p').1) fun p' _ => (g6b_perte_bornes hβ U p').2)
      (fun l hl U u => Finset.prod_congr rfl fun p' hp' =>
        g6b_perte_ailleurs hN β U p' l u fun e => hdis p' hp' (e.symm.trans hl))
    calc ∫ U, (∏ p' ∈ insert p P, perteBoite β U p') * Real.exp (β * actionU U + energie β U φ) ∂mesU N
        = ∫ U, perteBoite β U p * ((∏ p' ∈ P, perteBoite β U p') * Real.exp (β * actionU U + energie β U φ)) ∂mesU N := by
          simp only [Finset.prod_insert hp, mul_assoc]
      _ ≤ (1 - sB (d + 2) β ^ 2 / 18) * ∫ U, (∏ p' ∈ P, perteBoite β U p') * Real.exp (β * actionU U + energie β U φ) ∂mesU N := hbox
      _ ≤ (1 - sB (d + 2) β ^ 2 / 18) * ((1 - sB (d + 2) β ^ 2 / 18) ^ P.card
            * ∫ U, Real.exp (β * actionU U + energie β U φ) ∂mesU N) := mul_le_mul_of_nonneg_left (ih hP') hq
      _ = (1 - sB (d + 2) β ^ 2 / 18) ^ (insert p P).card * ∫ U, Real.exp (β * actionU U + energie β U φ) ∂mesU N := by
          rw [Finset.card_insert_of_notMem hp, pow_succ]; ring

/-- `f(r) = ∫ e^{βS(U)} W_r(U) dU` ; `f(0) = Z`. -/
def poidsMoyen (m : ℕ → Measure Boule) (β : ℝ) (r : Site N → ℕ) : ℝ := ∫ U, Real.exp (β * actionU U) * W m β U r ∂mesU N

/-! ### Équation (12)

Tout est continu sur des espaces compacts : `U ↦ e^{βS(U)} W_r(U)` est intégrable, et l'encadrement (6), vrai pour chaque `U`, s'intègre. -/

omit hN in
/-- L'action des plaquettes d'espace est continue. -/
theorem g7_actionU_continue : Continuous fun U : ChampU N => actionU U := by
  have hl : ∀ l : Lien N, Continuous fun U : ChampU N => U l := fun l => continuous_apply l
  have hp : ∀ (x : Site N) (μ ν : Fin (d + 2)), Continuous fun U : ChampU N => plaquette U x μ ν := fun x μ ν =>
    (((hl (x, μ)).mul (hl (x + unite N μ, ν))).mul (hl (x + unite N ν, μ)).inv).mul (hl (x, ν)).inv
  unfold actionU
  refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
  split_ifs
  · exact Quaternion.continuous_re.comp (continuous_subtype_val.comp (hp x μ ν))
  · exact continuous_const

omit hN in
/-- L'énergie des spins est continue en `U` et en les spins à la fois. -/
theorem g7_energie_continue (β : ℝ) :
    Continuous fun p : ChampU N × (Site N → Boule) => energie β p.1 fun y => (p.2 y : HH) := by
  unfold energie
  refine continuous_const.mul (continuous_finsetSum _ fun l _ => ?_)
  have hφ : ∀ y : Site N, Continuous fun p : ChampU N × (Site N → Boule) => (p.2 y : HH) := fun y =>
    continuous_subtype_val.comp ((continuous_apply y).comp continuous_snd)
  have hU : Continuous fun p : ChampU N × (Site N → Boule) => (p.1 l : HH) :=
    continuous_subtype_val.comp ((continuous_apply l).comp continuous_fst)
  exact (hφ l.1).inner ((hU.mul (hφ _)).mul hU.star)

omit hN in
/-- L'exponentielle de l'énergie est continue en les spins, à `U` fixé. -/
theorem g7_exp_continue (β : ℝ) (U : ChampU N) :
    Continuous fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH)) := by
  have h : Continuous fun φ : Site N → Boule => (U, φ) := continuous_const.prodMk continuous_id
  have h' := (g7_energie_continue β).comp h
  exact h'.rexp

omit hN in
/-- `W_r(U)` est continu en `U`. -/
theorem g7_W_continue {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) :
    Continuous fun U : ChampU N => W m β U r := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have h := continuous_parametric_integral_of_continuous (μ := Measure.pi fun x => m (r x))
    (f := fun (U : ChampU N) (φ : Site N → Boule) => Real.exp (energie β U fun y => (φ y : HH)))
    (Real.continuous_exp.comp (g7_energie_continue β)) isCompact_univ
  simp only [Measure.restrict_univ] at h
  exact h

omit hN in
/-- `W_r(U) > 0` : intégrale d'une exponentielle contre une mesure finie non nulle. -/
theorem g7_W_pos {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) : 0 < W m β U r := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  have hne : NeZero (Measure.pi fun x => m (r x)) := by
    refine ⟨fun h => ?_⟩
    have h1 : (Measure.pi fun x => m (r x)) Set.univ = 0 := by rw [h, Measure.coe_zero, Pi.zero_apply]
    rw [Measure.pi_univ, Finset.prod_eq_zero_iff] at h1
    obtain ⟨x, -, hx⟩ := h1
    exact hm.non_nulle (r x) (Measure.measure_univ_eq_zero.1 hx)
  exact integral_exp_pos ((g7_exp_continue β U).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))

omit hN in
/-- Sans visite, les spins sont de Haar : `W_0(U) = ∫ e^{βE(U,V)} dV`. -/
theorem g7_W_zero {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (U : ChampU N) :
    W m β U (0 : Site N → ℕ) = ∫ V, Real.exp (β * actionV U V) ∂mesV N := by
  have hv : Continuous versBoule := continuous_induced_rng.2 (continuous_subtype_val : Continuous fun u : SU2 => (u : HH))
  have hmes : (Measure.pi fun x : Site N => m ((0 : Site N → ℕ) x)) = (mesV N).map fun (V : ChampV N) x => versBoule (V x) := by
    have : IsFiniteMeasure (haar.map versBoule) := hm.sphere ▸ hm.finie 0
    unfold mesV
    rw [Measure.pi_map_pi fun _ => hv.measurable.aemeasurable]
    simp only [Pi.zero_apply, hm.sphere]
  have hV : Continuous fun (V : ChampV N) x => versBoule (V x) := continuous_pi fun x => hv.comp (continuous_apply x)
  unfold W
  rw [hmes, integral_map hV.measurable.aemeasurable (g7_exp_continue β U).aestronglyMeasurable]
  exact integral_congr_ae (ae_of_all _ fun V => congrArg Real.exp (energie_spins β U V))

omit hN in
/-- La fonction intégrée dans `poidsMoyen` est intégrable. -/
theorem g7_poidsMoyen_integrable {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) :
    Integrable (fun U => Real.exp (β * actionU U) * W m β U r) (mesU N) := by
  have : IsFiniteMeasure (mesU N) := by unfold mesU; infer_instance
  have hc : Continuous fun U : ChampU N => Real.exp (β * actionU U) * W m β U r :=
    (Real.continuous_exp.comp (continuous_const.mul g7_actionU_continue)).mul (g7_W_continue hm β r)
  exact hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

omit hN in
theorem g7_poidsMoyen_pos {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) (r : Site N → ℕ) : 0 < poidsMoyen m β r := by
  have : IsProbabilityMeasure (mesU N) := by unfold mesU; infer_instance
  have hpos : ∀ U : ChampU N, 0 < Real.exp (β * actionU U) * W m β U r := fun U => mul_pos (Real.exp_pos _) (g7_W_pos hm β U r)
  refine (integral_pos_iff_support_of_nonneg (fun U => (hpos U).le) (g7_poidsMoyen_integrable hm β r)).2 ?_
  have hs : Function.support (fun U : ChampU N => Real.exp (β * actionU U) * W m β U r) = Set.univ :=
    Set.eq_univ_of_forall fun U => (hpos U).ne'
  rw [hs, measure_univ]
  exact one_pos

omit hN in
/-- `f 0 = Z`. -/
theorem g7_poidsMoyen_zero {m : ℕ → Measure Boule} (hm : Famille m) (β : ℝ) :
    poidsMoyen m β (0 : Site N → ℕ) = Z N β := by
  unfold poidsMoyen Z
  refine integral_congr_ae (ae_of_all _ fun U => ?_)
  show Real.exp (β * actionU U) * W m β U 0 = ∫ V, poids β U V ∂mesV N
  rw [g7_W_zero hm β U, ← integral_const_mul]
  refine integral_congr_ae (ae_of_all _ fun V => ?_)
  show Real.exp (β * actionU U) * Real.exp (β * actionV U V) = poids β U V
  unfold poids
  rw [← Real.exp_add, mul_add]

/-- Équation (12), et `f 0 = Z`. Intégration de `encadrement`, `poids_visites`, `masse`. -/
theorem poidsMoyen_encadrement {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (r : Site N → ℕ) (x : Site N) :
    0 < poidsMoyen m β r ∧ poidsMoyen m β (0 : Site N → ℕ) = Z N β ∧
      (2 * r x + 4) * poidsMoyen m β (r + Pi.single x 1) ≤ poidsMoyen m β r ∧
      poidsMoyen m β r ≤ (2 * r x + 4 + 2 * (d + 2) * β) * poidsMoyen m β (r + Pi.single x 1) := by
  have hN2 : ∀ i, 2 ≤ N i := fun i => (by norm_num : 2 ≤ 4).trans (hN i)
  have hE : ∀ U : ChampU N, 0 ≤ Real.exp (β * actionU U) := fun U => (Real.exp_pos _).le
  have h0 := g7_poidsMoyen_integrable hm β r
  have h1 := g7_poidsMoyen_integrable hm β (r + Pi.single x 1)
  refine ⟨g7_poidsMoyen_pos hm β r, g7_poidsMoyen_zero hm β, ?_, ?_⟩
  · unfold poidsMoyen
    rw [← integral_const_mul]
    refine integral_mono (h1.const_mul _) h0 fun U => ?_
    calc (2 * (r x : ℝ) + 4) * (Real.exp (β * actionU U) * W m β U (r + Pi.single x 1))
        = Real.exp (β * actionU U) * ((2 * (r x : ℝ) + 4) * W m β U (r + Pi.single x 1)) := by ring
      _ ≤ Real.exp (β * actionU U) * W m β U r := mul_le_mul_of_nonneg_left (encadrement hm hN2 hβ U r x).1 (hE U)
  · unfold poidsMoyen
    rw [← integral_const_mul]
    refine integral_mono h0 (h1.const_mul _) fun U => ?_
    have h := (encadrement hm hN2 hβ U r x).2
    push_cast at h
    calc Real.exp (β * actionU U) * W m β U r
        ≤ Real.exp (β * actionU U) * ((2 * (r x : ℝ) + 4 + 2 * (d + 2) * β) * W m β U (r + Pi.single x 1)) :=
          mul_le_mul_of_nonneg_left h (hE U)
      _ = (2 * (r x : ℝ) + 4 + 2 * (d + 2) * β) * (Real.exp (β * actionU U) * W m β U (r + Pi.single x 1)) := by ring

/-- `ρ_*` et `η` du lemme 10. -/
def rhoEtoile (D : ℕ) : ℝ := 3 * (2 / (88 * D + 9)) ^ 8
def eta (D : ℕ) (β : ℝ) : ℝ := sB D β ^ 2 / 18 * rhoEtoile D

/-! ### Lemme 10, une seule boîte

`SL n F` est une somme ordinaire sur l'ensemble fini des listes de `n` pas (`g7_SL_somme`). L'insertion envoie sans répétition les couples
(mot, marche de `n` pas qui touche `b`) dans les marches de `n + 8` pas qui commencent un mot en `b` : c'est `g7_insere_somme`. -/

/-- Les listes de `n` pas, en ensemble fini. -/
def g7_listes (D n : ℕ) : Finset (List (Pas D)) := (List.finite_length_eq (Pas D) n).toFinset

omit [∀ i, NeZero (N i)] hN in
theorem g7_mem_listes {D n : ℕ} {s : List (Pas D)} : s ∈ g7_listes D n ↔ s.length = n :=
  (List.finite_length_eq (Pas D) n).mem_toFinset

omit [∀ i, NeZero (N i)] hN in
/-- `SL n F` est la somme de `F` sur les listes de `n` pas. -/
theorem g7_SL_somme {D : ℕ} {M : Type*} [AddCommMonoid M] (n : ℕ) (F : List (Pas D) → M) :
    SL n F = ∑ s ∈ g7_listes D n, F s := by
  induction n generalizing F with
  | zero =>
    have h : g7_listes D 0 = {[]} := by
      ext s
      rw [g7_mem_listes, List.length_eq_zero_iff, Finset.mem_singleton]
    rw [h, Finset.sum_singleton]
    rfl
  | succ n ih =>
    calc SL (n + 1) F = ∑ a : Pas D, SL n fun s => F (a :: s) := rfl
      _ = ∑ a : Pas D, ∑ s ∈ g7_listes D n, F (a :: s) := Finset.sum_congr rfl fun a _ => ih _
      _ = ∑ p ∈ (Finset.univ : Finset (Pas D)) ×ˢ g7_listes D n, F (p.1 :: p.2) :=
        (Finset.sum_product' _ _ fun a s => F (a :: s)).symm
      _ = ∑ s ∈ g7_listes D (n + 1), F s := by
        refine Finset.sum_bij (fun p _ => p.1 :: p.2) ?_ ?_ ?_ fun _ _ => rfl
        · intro p hp
          rw [g7_mem_listes, List.length_cons, g7_mem_listes.1 (Finset.mem_product.1 hp).2]
        · intro p _ p' _ h
          exact Prod.ext (List.cons.inj h).1 (List.cons.inj h).2
        · intro s hs
          have hl : s.length = n + 1 := g7_mem_listes.1 hs
          cases s with
          | nil => exact absurd hl (Nat.succ_ne_zero n).symm
          | cons a s =>
            exact ⟨(a, s), Finset.mem_product.2 ⟨Finset.mem_univ _, g7_mem_listes.2 (Nat.succ.inj hl)⟩, rfl⟩

omit [∀ i, NeZero (N i)] hN in
/-- `SL n` ne lit que les listes de longueur `n`. -/
theorem g7_SL_congr {D : ℕ} {M : Type*} [AddCommMonoid M] (n : ℕ) {F F' : List (Pas D) → M}
    (h : ∀ s, s.length = n → F s = F' s) : SL n F = SL n F' := by
  rw [g7_SL_somme, g7_SL_somme]
  exact Finset.sum_congr rfl fun s hs => h s (g7_mem_listes.1 hs)

omit [∀ i, NeZero (N i)] hN in
theorem g7_SL_mono {D : ℕ} (n : ℕ) {F F' : List (Pas D) → ℝ} (h : ∀ s, F s ≤ F' s) : SL n F ≤ SL n F' := by
  rw [g7_SL_somme, g7_SL_somme]
  exact Finset.sum_le_sum fun s _ => h s

omit [∀ i, NeZero (N i)] hN in
theorem g7_SL_nonneg {D : ℕ} (n : ℕ) {F : List (Pas D) → ℝ} (h : ∀ s, 0 ≤ F s) : 0 ≤ SL n F := by
  rw [g7_SL_somme]
  exact Finset.sum_nonneg fun s _ => h s

omit [∀ i, NeZero (N i)] hN in
/-- `SL n (F - k F') = SL n F - k SL n F'`. -/
theorem g7_SL_sub_mul {D : ℕ} (n : ℕ) (k : ℝ) (F F' : List (Pas D) → ℝ) :
    SL n (fun s => F s - k * F' s) = SL n F - k * SL n F' := by
  rw [g7_SL_somme, g7_SL_somme, g7_SL_somme, Finset.sum_sub_distrib, Finset.mul_sum]

omit [∀ i, NeZero (N i)] hN in
/-- Une suite `SL n F` avec `0 ≤ F ≤ w` est sommable dès que `SL n w` l'est. -/
theorem g7_SL_sommable {D : ℕ} {w F : List (Pas D) → ℝ} (hs : Summable fun n => SL n w) (h0 : ∀ s, 0 ≤ F s)
    (h1 : ∀ s, F s ≤ w s) : Summable fun n => SL n F :=
  hs.of_nonneg_of_le (fun n => g7_SL_nonneg n h0) fun n => g7_SL_mono n h1

open Classical in
/-- Les trois insertions dans `b` d'une marche qui touche `b` sont des marches qui commencent un mot en `b`, toutes différentes. -/
theorem g7_insere_somme (b : Fin (d + 2) → ℕ) (x : Site N) (n : ℕ) {F : List (Pas (d + 2)) → ℝ} (hF : ∀ s, 0 ≤ F s) :
    SL n (fun s => if touche b x s then ∑ i, F (insere b i x s) else 0) ≤ SL (n + 8) fun s => if commence b x s then F s else 0 := by
  set T : Finset (List (Pas (d + 2)) × Fin 3) := ((g7_listes (d + 2) n).filter fun s => touche b x s) ×ˢ Finset.univ with hT
  have hmem : ∀ p ∈ T, p.1.length = n ∧ touche b x p.1 := by
    intro p hp
    have h := Finset.mem_filter.1 (Finset.mem_product.1 hp).1
    exact ⟨g7_mem_listes.1 h.1, h.2⟩
  have hinj : Set.InjOn (fun p : List (Pas (d + 2)) × Fin 3 => insere b p.2 x p.1) (T : Set (List (Pas (d + 2)) × Fin 3)) := by
    intro p hp p' hp' h
    obtain ⟨h1, h2⟩ := insere_injective hN b x p.2 p'.2 p.1 p'.1 (hmem p hp).2 (hmem p' hp').2 h
    exact Prod.ext h2 h1
  calc SL n (fun s => if touche b x s then ∑ i, F (insere b i x s) else 0)
      = ∑ s ∈ (g7_listes (d + 2) n).filter (fun s => touche b x s), ∑ i, F (insere b i x s) := by
        rw [g7_SL_somme, Finset.sum_filter]
    _ = ∑ p ∈ T, F (insere b p.2 x p.1) := (Finset.sum_product' _ _ fun s i => F (insere b i x s)).symm
    _ = ∑ t ∈ T.image (fun p => insere b p.2 x p.1), F t := (Finset.sum_image hinj).symm
    _ ≤ ∑ t ∈ (g7_listes (d + 2) (n + 8)).filter (fun t => commence b x t), F t := by
        refine Finset.sum_le_sum_of_subset_of_nonneg ?_ fun t _ _ => hF t
        intro t ht
        obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 ht
        obtain ⟨h1, -, h3, -⟩ := insere_proprietes hN b p.2 x p.1 (hmem p hp).2
        exact Finset.mem_filter.2 ⟨g7_mem_listes.2 (by rw [h1, (hmem p hp).1]), h3⟩
    _ = SL (n + 8) fun s => if commence b x s then F s else 0 := by rw [g7_SL_somme, Finset.sum_filter]

open Classical in
/-- **Lemme 10**, une seule boîte, énoncé purement combinatoire : `G` invariante par insertion dans `b`, `ρ` minore le rapport des poids.
Sur `SL` : `∑ i, SL n (1[touche] F ∘ insere b i) ≤ SL (n + 8) (1[commence] F)` pour `F ≥ 0`, par récurrence sur `n`. -/
theorem insertion_une_boite (b : Fin (d + 2) → ℕ) (x : Site N) {w G ρ : List (Pas (d + 2)) → ℝ} {q : ℝ} (hq : 0 ≤ q) (hq1 : q ≤ 1)
    (hw : ∀ s, 0 ≤ w s) (hG : ∀ s, 0 ≤ G s ∧ G s ≤ 1) (hρ0 : ∀ s, 0 ≤ ρ s) (hs : Summable fun n => SL n w)
    (hGb : ∀ i s, touche b x s → G (insere b i x s) = G s)
    (hρ : ∀ s, touche b x s → ρ s * w s ≤ ∑ i, w (insere b i x s)) :
    ∑' n, SL n (fun s => w s * G s * if commence b x s then q else 1)
      ≤ ∑' n, SL n fun s => w s * G s * if touche b x s then 1 - (1 - q) * ρ s else 1 := by
  have _ := hq -- `0 ≤ q` ne sert pas ici : seul `q ≤ 1` compte
  have hF0 : ∀ s, 0 ≤ w s * G s := fun s => mul_nonneg (hw s) (hG s).1
  have hF1 : ∀ s, w s * G s ≤ w s := fun s => mul_le_of_le_one_right (hw s) (hG s).2
  -- la somme totale, celle des marches qui commencent un mot en `b`, et la somme pondérée par `ρ` des marches qui touchent `b`
  set C : ℕ → ℝ := fun n => SL n fun s => w s * G s with hC
  set A : ℕ → ℝ := fun n => SL n fun s => if commence b x s then w s * G s else 0 with hA
  set B : ℕ → ℝ := fun n => SL n fun s => if touche b x s then ρ s * (w s * G s) else 0 with hB
  have hA0 : ∀ s, 0 ≤ (if commence b x s then w s * G s else 0) := by
    intro s
    split_ifs
    · exact hF0 s
    · exact le_rfl
  have hB0 : ∀ s, 0 ≤ (if touche b x s then ρ s * (w s * G s) else 0) := by
    intro s
    split_ifs
    · exact mul_nonneg (hρ0 s) (hF0 s)
    · exact le_rfl
  have hCs : Summable C := g7_SL_sommable hs hF0 hF1
  have hAs : Summable A := by
    refine g7_SL_sommable hs hA0 fun s => ?_
    split_ifs
    · exact hF1 s
    · exact hw s
  have hA8 : Summable fun n => A (n + 8) := (summable_nat_add_iff 8).2 hAs
  -- le rapport des poids, puis l'injectivité de l'insertion
  have hBA : ∀ n, B n ≤ A (n + 8) := by
    intro n
    refine (g7_SL_mono n fun s => ?_).trans (g7_insere_somme hN b x n hF0)
    split_ifs with ht
    · calc ρ s * (w s * G s) = ρ s * w s * G s := (mul_assoc _ _ _).symm
        _ ≤ (∑ i, w (insere b i x s)) * G s := mul_le_mul_of_nonneg_right (hρ s ht) (hG s).1
        _ = ∑ i, w (insere b i x s) * G (insere b i x s) := by
          rw [Finset.sum_mul]
          exact Finset.sum_congr rfl fun i _ => by rw [hGb i s ht]
    · exact le_rfl
  have hBs : Summable B := hA8.of_nonneg_of_le (fun n => g7_SL_nonneg n hB0) hBA
  have hAB : ∑' n, B n ≤ ∑' n, A n := by
    refine (hBs.tsum_le_tsum hBA hA8).trans ?_
    rw [← hAs.sum_add_tsum_nat_add 8]
    exact le_add_of_nonneg_left (Finset.sum_nonneg fun n _ => g7_SL_nonneg n hA0)
  have hgauche : ∀ n, SL n (fun s => w s * G s * if commence b x s then q else 1) = C n - (1 - q) * A n := by
    intro n
    rw [hC, hA, ← g7_SL_sub_mul]
    refine g7_SL_congr n fun s _ => ?_
    split_ifs <;> ring
  have hdroite : ∀ n, SL n (fun s => w s * G s * if touche b x s then 1 - (1 - q) * ρ s else 1) = C n - (1 - q) * B n := by
    intro n
    rw [hC, hB, ← g7_SL_sub_mul]
    refine g7_SL_congr n fun s _ => ?_
    split_ifs <;> ring
  calc ∑' n, SL n (fun s => w s * G s * if commence b x s then q else 1)
      = ∑' n, C n - (1 - q) * ∑' n, A n := by
        rw [tsum_congr hgauche, hCs.tsum_sub (hAs.mul_left _), tsum_mul_left]
    _ ≤ ∑' n, C n - (1 - q) * ∑' n, B n := sub_le_sub_left (mul_le_mul_of_nonneg_left hAB (sub_nonneg.2 hq1)) _
    _ = ∑' n, SL n fun s => w s * G s * if touche b x s then 1 - (1 - q) * ρ s else 1 := by
        rw [tsum_congr hdroite, hCs.tsum_sub (hBs.mul_left _), tsum_mul_left]

/-! ### Lemme 10, toutes les boîtes

Ordre : le poids `w(s) = 1_{x·s=y} β^{|s|} f(v(x,s))` et sa sommabilité ; les six sites d'un mot ; le rapport des poids `w(s)/w(ins(s))`
(huit fois l'équation (12), puis moyennes arithmétique et géométrique) ; la tangente `(1+y)⁻⁸ ≥ 1 - 8y` ; la récurrence sur les boîtes. -/

/-- `w(s)` : poids moyen d'une marche `s` de `x` à `y`. -/
def g7_poids (m : ℕ → Measure Boule) (β : ℝ) (x y : Site N) (s : List (Pas (d + 2))) : ℝ :=
  if arrivee x s = y then β ^ s.length * poidsMoyen m β (visites x s) else 0

omit hN in
theorem g7_poids_nonneg {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (x y : Site N) (s : List (Pas (d + 2))) :
    0 ≤ g7_poids m β x y s := by
  unfold g7_poids
  split_ifs
  · exact mul_nonneg (pow_nonneg hβ _) (g7_poidsMoyen_pos hm β _).le
  · exact le_rfl

/-- Équation (12) à droite : la borne de masse, intégrée contre `e^{βS(U)} dU`, dit que `w` est sommable. -/
theorem g7_poids_sommable {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (x y : Site N) :
    Summable fun n => SL n (g7_poids m β x y) := by
  have hN2 : ∀ i, 2 ≤ N i := fun i => (by norm_num : 2 ≤ 4).trans (hN i)
  -- le terme d'une marche, à `U` fixé
  set h : List (Pas (d + 2)) → ChampU N → ℝ := fun s U =>
    if arrivee x s = y then β ^ s.length * (Real.exp (β * actionU U) * W m β U (visites x s)) else 0 with hh
  have hint : ∀ s, Integrable (h s) (mesU N) := by
    intro s
    by_cases hs : arrivee x s = y
    · have : h s = fun U => β ^ s.length * (Real.exp (β * actionU U) * W m β U (visites x s)) := by
        funext U
        simp only [hh, hs, ite_true]
      rw [this]
      exact (g7_poidsMoyen_integrable hm β _).const_mul _
    · have : h s = fun _ => 0 := by
        funext U
        simp only [hh, hs, ite_false]
      rw [this]
      exact integrable_zero _ _ _
  have hval : ∀ s, ∫ U, h s U ∂mesU N = g7_poids m β x y s := by
    intro s
    unfold g7_poids
    by_cases hs : arrivee x s = y
    · simp only [hh, hs, ite_true]
      exact integral_const_mul _ _
    · simp only [hh, hs, ite_false]
      exact integral_zero _ _
  have hsomme : ∀ (n : ℕ) (U : ChampU N), ∑ s ∈ g7_listes (d + 2) n, h s U
      = Real.exp (β * actionU U) * SL n fun s => if arrivee x s = y then β ^ n * W m β U (0 + visites x s) else 0 := by
    intro n U
    rw [g7_SL_somme, Finset.mul_sum]
    refine Finset.sum_congr rfl fun s hs => ?_
    simp only [hh, g7_mem_listes.1 hs, zero_add]
    split_ifs
    · ring
    · rw [mul_zero]
  refine summable_of_sum_le (c := poidsMoyen m β (0 : Site N → ℕ)) (fun n => g7_SL_nonneg n (g7_poids_nonneg hm hβ x y)) fun T => ?_
  calc ∑ n ∈ T, SL n (g7_poids m β x y) = ∑ n ∈ T, ∫ U, ∑ s ∈ g7_listes (d + 2) n, h s U ∂mesU N := by
        refine Finset.sum_congr rfl fun n _ => ?_
        rw [integral_finsetSum _ fun s _ => hint s, g7_SL_somme]
        exact Finset.sum_congr rfl fun s _ => (hval s).symm
    _ = ∫ U, ∑ n ∈ T, ∑ s ∈ g7_listes (d + 2) n, h s U ∂mesU N :=
        (integral_finsetSum _ fun n _ => integrable_finsetSum _ fun s _ => hint s).symm
    _ ≤ ∫ U, Real.exp (β * actionU U) * W m β U (0 : Site N → ℕ) ∂mesU N := by
        refine integral_mono (integrable_finsetSum _ fun n _ => integrable_finsetSum _ fun s _ => hint s)
          (g7_poidsMoyen_integrable hm β 0) fun U => ?_
        obtain ⟨h1, h2⟩ := masse hm hN2 hβ U 0 x y
        have h3 := h1.sum_le_tsum T fun n _ => g7_SL_nonneg n fun s => by
          split_ifs
          · exact mul_nonneg (pow_nonneg hβ _) (g7_W_pos hm β U _).le
          · exact le_rfl
        calc ∑ n ∈ T, ∑ s ∈ g7_listes (d + 2) n, h s U
            = Real.exp (β * actionU U) * ∑ n ∈ T, SL n fun s => if arrivee x s = y then β ^ n * W m β U (0 + visites x s) else 0 := by
              rw [Finset.mul_sum]
              exact Finset.sum_congr rfl fun n _ => hsomme n U
          _ ≤ Real.exp (β * actionU U) * W m β U 0 := mul_le_mul_of_nonneg_left (h3.trans h2) (Real.exp_pos _).le

/-! Les six sites d'un mot. -/

/-- `p + k A` et `p + k A + B`, pour `k = 0, 1, 2`. -/
def g7_site (p : Site N) (j : Fin 3 × Bool) : Site N :=
  if j.2 then p + (j.1 : ℕ) • dep N (pasA p) + dep N (pasB p) else p + (j.1 : ℕ) • dep N (pasA p)

/-- Un mot visite deux fois de plus les sites du milieu, une fois de plus les quatre autres. -/
def g7_mult (j : Fin 3 × Bool) : ℕ := if j.1 = 1 then 2 else 1

/-- Les six sites sont dans la boîte de `p`. -/
theorem g7_site_boite (p : Site N) (j : Fin 3 × Bool) : boite (g7_site p j) = boite p := by
  have hj : (j.1 : ℕ) ≤ 2 := by omega
  unfold g7_site
  split_ifs
  · exact (boite_pas hN p j.1 hj).2
  · exact (boite_pas hN p j.1 hj).1

omit [∀ i, NeZero (N i)] hN in
/-- Coordonnée d'un pas sur son axe. -/
theorem g7_dep_axe (a : Pas (d + 2)) : dep N a a.1 = if a.2 then 1 else -1 := by
  unfold dep unite
  split_ifs <;> simp

omit [∀ i, NeZero (N i)] hN in
/-- Un pas ne change pas les coordonnées des autres axes. -/
theorem g7_dep_hors (a : Pas (d + 2)) (i : Fin (d + 2)) (h : i ≠ a.1) : dep N a i = 0 := by
  unfold dep unite
  split_ifs <;> simp [Pi.single_eq_of_ne h]

omit [∀ i, NeZero (N i)] in
/-- Les six sites sont distincts : les côtés des axes 0 et 1 dépassent 2. -/
theorem g7_site_injective (p : Site N) : Function.Injective (g7_site p) := by
  have h01 : (0 : Fin (d + 2)) ≠ 1 := by simp
  have hA0 : dep N (pasA p) 0 = if (pasA p).2 then 1 else -1 := g7_dep_axe (pasA p)
  have hA1 : dep N (pasA p) 1 = 0 := g7_dep_hors (pasA p) 1 h01.symm
  have hB0 : dep N (pasB p) 0 = 0 := g7_dep_hors (pasB p) 0 h01
  have hB1 : dep N (pasB p) 1 = if (pasB p).2 then 1 else -1 := g7_dep_axe (pasB p)
  have hn0 : 4 ≤ N 0 := hN 0
  have hn1 : 4 ≤ N 1 := hN 1
  have : Fact (1 < N 1) := ⟨by omega⟩
  -- les deux coordonnées
  have h0 : ∀ j, g7_site p j 0 = p 0 + (j.1 : ℕ) • dep N (pasA p) 0 := by
    intro j
    unfold g7_site
    split_ifs
    · rw [Pi.add_apply, Pi.add_apply, Pi.smul_apply, hB0, add_zero]
    · rw [Pi.add_apply, Pi.smul_apply]
  have h1 : ∀ j, g7_site p j 1 = p 1 + if j.2 then dep N (pasB p) 1 else 0 := by
    intro j
    unfold g7_site
    split_ifs
    · rw [Pi.add_apply, Pi.add_apply, Pi.smul_apply, hA1, smul_zero, add_zero]
    · rw [Pi.add_apply, Pi.smul_apply, hA1, smul_zero]
  have hB1' : dep N (pasB p) 1 ≠ 0 := by
    rw [hB1]
    split_ifs
    · exact one_ne_zero
    · exact neg_ne_zero.2 one_ne_zero
  intro j j' h
  have e0 : (j.1 : ℕ) • dep N (pasA p) 0 = (j'.1 : ℕ) • dep N (pasA p) 0 := by
    have := congrFun h 0
    rw [h0, h0] at this
    exact add_left_cancel this
  have e1 : (if j.2 then dep N (pasB p) 1 else 0) = if j'.2 then dep N (pasB p) 1 else 0 := by
    have := congrFun h 1
    rw [h1, h1] at this
    exact add_left_cancel this
  refine Prod.ext (Fin.ext ?_) ?_
  · have e2 : ((j.1 : ℕ) : ZMod (N 0)) = ((j'.1 : ℕ) : ZMod (N 0)) := by
      rw [hA0] at e0
      split_ifs at e0
      · rwa [nsmul_one, nsmul_one] at e0
      · rwa [smul_neg, smul_neg, nsmul_one, nsmul_one, neg_inj] at e0
    have e3 := congrArg ZMod.val e2
    rwa [ZMod.val_natCast_of_lt (by omega), ZMod.val_natCast_of_lt (by omega)] at e3
  · cases hj : j.2 <;> cases hj' : j'.2 <;> simp only [hj, hj', Bool.false_eq_true, ite_true, ite_false] at e1 ⊢
    · exact absurd e1.symm hB1'
    · exact absurd e1 hB1'

omit [∀ i, NeZero (N i)] hN in
/-- `δ^p`, écrit sur les six sites. -/
theorem g7_ajout (p : Site N) : ajout p = ∑ j, Pi.single (g7_site p j) (g7_mult j) := by
  set A := dep N (pasA p) with hA
  set B := dep N (pasB p) with hB
  have hA' : dep N (oppose (pasA p)) = -A := by
    rw [hA]
    unfold dep oppose
    cases (pasA p).2 <;> simp
  have hB' : dep N (oppose (pasB p)) = -B := by
    rw [hB]
    unfold dep oppose
    cases (pasB p).2 <;> simp
  -- le mot `w₀`, pas à pas
  have hv : visites p (mot p 0) = Pi.single p 1 + (Pi.single (p + A) 1 + (Pi.single (p + A + A) 1 + (Pi.single (p + A + A + -A) 1
      + (Pi.single (p + A + A + -A + B) 1 + (Pi.single (p + A + A + -A + B + A) 1 + (Pi.single (p + A + A + -A + B + A + -A) 1
      + (Pi.single (p + A + A + -A + B + A + -A + -A) 1 + Pi.single (p + A + A + -A + B + A + -A + -A + -B) 1))))))) := by
    rw [← hA', ← hB']
    rfl
  have e3 : p + A + A + -A = p + A := by abel
  have e5 : p + A + B + A = p + A + A + B := by abel
  have e6 : p + A + A + B + -A = p + A + B := by abel
  have e7 : p + A + B + -A = p + B := by abel
  have e8 : p + B + -B = p := by abel
  rw [e3, e5, e6, e7, e8] at hv
  -- les six sites
  have s00 : g7_site p (0, false) = p := by simp [g7_site]
  have s01 : g7_site p (0, true) = p + B := by simp [g7_site, hB]
  have s10 : g7_site p (1, false) = p + A := by simp [g7_site, hA]
  have s11 : g7_site p (1, true) = p + A + B := by simp [g7_site, hA, hB]
  have s20 : g7_site p (2, false) = p + A + A := by simp [g7_site, hA, two_smul, add_assoc]
  have s21 : g7_site p (2, true) = p + A + A + B := by simp [g7_site, hA, hB, two_smul, add_assoc]
  have m0 : ∀ e, g7_mult (0, e) = 1 := fun _ => rfl
  have m1 : ∀ e, g7_mult (1, e) = 1 + 1 := fun _ => rfl
  have m2 : ∀ e, g7_mult (2, e) = 1 := fun _ => rfl
  rw [Fintype.sum_prod_type, Fin.sum_univ_three, Fintype.sum_bool, Fintype.sum_bool, Fintype.sum_bool, s00, s01, s10, s11, s20, s21,
    m0, m0, m1, m1, m2, m2, Pi.single_add, Pi.single_add]
  funext z
  unfold ajout
  rw [hv]
  simp only [Pi.add_apply]
  omega

/-! Le rapport des poids. -/

/-- `j` visites de plus au site `z` : `j` fois l'équation (12). -/
theorem g7_visites_site {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (r : Site N → ℕ) (z : Site N) (j : ℕ) :
    poidsMoyen m β r
      ≤ (∏ k ∈ Finset.range j, (2 * ((r z : ℝ) + k) + 4 + 2 * (d + 2) * β)) * poidsMoyen m β (r + Pi.single z j) := by
  induction j with
  | zero => rw [Finset.prod_range_zero, one_mul, Pi.single_zero, add_zero]
  | succ j ih =>
    have h := (poidsMoyen_encadrement hN hm hβ (r + Pi.single z j) z).2.2.2
    have hr : r + Pi.single z j + Pi.single z 1 = r + Pi.single z (j + 1) := by rw [add_assoc, ← Pi.single_add]
    have hz : (r + Pi.single z j : Site N → ℕ) z = r z + j := by rw [Pi.add_apply, Pi.single_eq_same]
    rw [hr, hz, Nat.cast_add] at h
    have hp : 0 ≤ ∏ k ∈ Finset.range j, (2 * ((r z : ℝ) + k) + 4 + 2 * (d + 2) * β) :=
      Finset.prod_nonneg fun k _ => by positivity
    rw [Finset.prod_range_succ, mul_assoc (∏ k ∈ Finset.range j, (2 * ((r z : ℝ) + k) + 4 + 2 * (d + 2) * β))]
    exact ih.trans (mul_le_mul_of_nonneg_left h hp)

/-- Des visites de plus en des sites distincts. -/
theorem g7_visites_sites {κ : Type*} [DecidableEq κ] {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (r : Site N → ℕ)
    {site : κ → Site N} (hinj : Function.Injective site) (mult : κ → ℕ) (T : Finset κ) :
    poidsMoyen m β r ≤ (∏ j ∈ T, ∏ k ∈ Finset.range (mult j), (2 * ((r (site j) : ℝ) + k) + 4 + 2 * (d + 2) * β))
      * poidsMoyen m β (r + ∑ j ∈ T, Pi.single (site j) (mult j)) := by
  induction T using Finset.induction_on with
  | empty => rw [Finset.prod_empty, Finset.sum_empty, one_mul, add_zero]
  | insert i T hi ih =>
    have h := g7_visites_site hN hm hβ (r + ∑ j ∈ T, Pi.single (site j) (mult j)) (site i) (mult i)
    have hz : (r + ∑ j ∈ T, Pi.single (site j) (mult j) : Site N → ℕ) (site i) = r (site i) := by
      rw [Pi.add_apply, Finset.sum_apply, Finset.sum_eq_zero, add_zero]
      intro j hj
      refine Pi.single_eq_of_ne (fun e => hi ?_) _
      have e' : i = j := hinj e
      rwa [e']
    have hs : r + ∑ j ∈ T, Pi.single (site j) (mult j) + Pi.single (site i) (mult i)
        = r + (Pi.single (site i) (mult i) + ∑ j ∈ T, Pi.single (site j) (mult j)) := by abel
    rw [hz, hs] at h
    have hp : 0 ≤ ∏ j ∈ T, ∏ k ∈ Finset.range (mult j), (2 * ((r (site j) : ℝ) + k) + 4 + 2 * (d + 2) * β) :=
      Finset.prod_nonneg fun j _ => Finset.prod_nonneg fun k _ => by positivity
    rw [Finset.prod_insert hi, Finset.sum_insert hi]
    refine (ih.trans (mul_le_mul_of_nonneg_left h hp)).trans (le_of_eq ?_)
    ring

omit [∀ i, NeZero (N i)] hN in
/-- Moyennes arithmétique et géométrique, sous la forme : un produit de `n` facteurs de somme au plus `n M` est au plus `Mⁿ`.
Chaque facteur `t` vérifie `t ≤ M e^{t/M - 1}`. -/
theorem g7_produit {κ : Type*} (T : Finset κ) {t : κ → ℝ} (ht : ∀ j ∈ T, 0 ≤ t j) {M : ℝ} (hM : 0 < M)
    (h : ∑ j ∈ T, t j ≤ T.card * M) : ∏ j ∈ T, t j ≤ M ^ T.card := by
  have h1 : ∀ j ∈ T, t j ≤ M * Real.exp (t j / M - 1) := by
    intro j _
    have h2 := Real.add_one_le_exp (t j / M - 1)
    rw [sub_add_cancel, div_le_iff₀ hM] at h2
    linarith
  have h3 : ∑ j ∈ T, (t j / M - 1) ≤ 0 := by
    rw [Finset.sum_sub_distrib, ← Finset.sum_div, Finset.sum_const, nsmul_eq_mul, mul_one, sub_nonpos, div_le_iff₀ hM]
    exact h
  calc ∏ j ∈ T, t j ≤ ∏ j ∈ T, M * Real.exp (t j / M - 1) := Finset.prod_le_prod₀ ht h1
    _ = M ^ T.card * Real.exp (∑ j ∈ T, (t j / M - 1)) := by rw [Finset.prod_mul_distrib, Finset.prod_const, Real.exp_sum]
    _ ≤ M ^ T.card * 1 := mul_le_mul_of_nonneg_left (Real.exp_le_one_iff.2 h3) (pow_nonneg hM.le _)
    _ = M ^ T.card := mul_one _

/-- `f(v) ≤ ((v_B + 9 + 4(d+2)β)/2)⁸ f(v + δ^p)`, où `B` est la boîte de `p`. -/
theorem g7_rapport {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 0 ≤ β) (v : Site N → ℕ) (p : Site N) :
    poidsMoyen m β v ≤ ((((∑ z with boite z = boite p, v z : ℕ) : ℝ) + 9 + 4 * (d + 2) * β) / 2) ^ 8
      * poidsMoyen m β (v + ajout p) := by
  set V : ℝ := ((∑ z with boite z = boite p, v z : ℕ) : ℝ) with hV
  -- les six sites sont distincts et dans la boîte
  have hsix : ∑ j, (v (g7_site p j) : ℝ) ≤ V := by
    have h : ∑ j, v (g7_site p j) ≤ ∑ z with boite z = boite p, v z := by
      rw [← Finset.sum_image (f := v) (g7_site_injective hN p).injOn]
      refine Finset.sum_le_sum_of_subset_of_nonneg ?_ fun _ _ _ => Nat.zero_le _
      intro z hz
      obtain ⟨j, -, rfl⟩ := Finset.mem_image.1 hz
      exact Finset.mem_filter.2 ⟨Finset.mem_univ _, g7_site_boite hN p j⟩
    rw [hV]
    exact_mod_cast h
  have hβ' : 0 ≤ (d + 2 : ℝ) * β := by positivity
  have hv : ∀ j, (0 : ℝ) ≤ v (g7_site p j) := fun j => Nat.cast_nonneg _
  have hV0 : 0 ≤ V := Nat.cast_nonneg _
  have h1 := g7_visites_sites hN hm hβ v (g7_site_injective hN p) g7_mult Finset.univ
  rw [← g7_ajout] at h1
  refine h1.trans (mul_le_mul_of_nonneg_right ?_ (g7_poidsMoyen_pos hm β _).le)
  -- huit facteurs, de somme au plus `4 v_B + 36 + 16 (d+2) β`
  rw [Finset.prod_sigma']
  have hcard : ((Finset.univ : Finset (Fin 3 × Bool)).sigma fun j => Finset.range (g7_mult j)).card = 8 := by decide
  have h2 := g7_produit ((Finset.univ : Finset (Fin 3 × Bool)).sigma fun j => Finset.range (g7_mult j))
    (t := fun j => 2 * ((v (g7_site p j.1) : ℝ) + j.2) + 4 + 2 * (d + 2) * β) (M := (V + 9 + 4 * (d + 2) * β) / 2)
    (fun j _ => by positivity) (by positivity) ?_
  · rwa [hcard] at h2
  · rw [hcard, Finset.sum_sigma]
    rw [Fintype.sum_prod_type, Fin.sum_univ_three, Fintype.sum_bool, Fintype.sum_bool, Fintype.sum_bool] at hsix ⊢
    have m0 : ∀ e, g7_mult (0, e) = 1 := fun _ => rfl
    have m1 : ∀ e, g7_mult (1, e) = 2 := fun _ => rfl
    have m2 : ∀ e, g7_mult (2, e) = 1 := fun _ => rfl
    simp only [m0, m1, m2, Finset.sum_range_succ, Finset.sum_range_zero, Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat]
    have a0 := hv (0, true)
    have a1 := hv (0, false)
    have a2 := hv (2, true)
    have a3 := hv (2, false)
    linarith

omit [∀ i, NeZero (N i)] hN in
/-- La tangente : avec `K = 88 D + 9` et `y = (V - 84 D β)/(K β)`, on a `(1 - 8y)₊ (V + 9 + 4Dβ)⁸ ≤ (K β)⁸`, par `1 + t ≤ e^t` pour `t = y` et `t = -8y`. -/
theorem g7_tangente {D β V : ℝ} (hD : 0 ≤ D) (hβ : 1 ≤ β) (hV : 0 ≤ V) :
    3 * (2 / (88 * D + 9)) ^ 8 * max 0 (1 - 8 * (V - 84 * D * β) / ((88 * D + 9) * β)) * ((V + 9 + 4 * D * β) / 2) ^ 8 ≤ 3 * β ^ 8 := by
  have hβ0 : 0 < β := one_pos.trans_le hβ
  set K : ℝ := 88 * D + 9 with hK
  have hK0 : 0 < K := by positivity
  set t : ℝ := (V - 84 * D * β) / (K * β) with ht
  have hKβ : 0 < K * β := mul_pos hK0 hβ0
  have ht1 : K * β * (1 + t) = V + 4 * D * β + 9 * β := by
    rw [ht]
    field_simp
    rw [hK]
    ring
  have h8 : 8 * (V - 84 * D * β) / (K * β) = 8 * t := by rw [ht, mul_div_assoc]
  have ht0 : 0 ≤ 1 + t := by
    have h : 0 ≤ K * β * (1 + t) := by
      rw [ht1]
      positivity
    exact nonneg_of_mul_nonneg_right h hKβ
  -- le facteur `2/K` contre `(V + 9 + 4Dβ)/2`
  have hc : 2 / K * ((V + 9 + 4 * D * β) / 2) ≤ β * (1 + t) := by
    rw [div_mul_div_comm, mul_comm (2 : ℝ), mul_div_mul_right _ _ two_ne_zero, div_le_iff₀ hK0]
    linarith
  have hc0 : 0 ≤ 2 / K * ((V + 9 + 4 * D * β) / 2) := by positivity
  -- `(1 - 8t)₊ (1 + t)⁸ ≤ 1`
  have hexp : max 0 (1 - 8 * t) * (1 + t) ^ 8 ≤ 1 := by
    have h1 : max 0 (1 - 8 * t) ≤ Real.exp (-(8 * t)) :=
      max_le (Real.exp_pos _).le (by have := Real.add_one_le_exp (-(8 * t)); linarith)
    have h2 : (1 + t) ^ 8 ≤ Real.exp (8 * t) := by
      calc (1 + t) ^ 8 ≤ Real.exp t ^ 8 := pow_le_pow_left₀ ht0 (by have := Real.add_one_le_exp t; linarith) 8
        _ = Real.exp (8 * t) := by rw [← Real.exp_nat_mul]; norm_num
    calc max 0 (1 - 8 * t) * (1 + t) ^ 8 ≤ Real.exp (-(8 * t)) * Real.exp (8 * t) :=
          mul_le_mul h1 h2 (pow_nonneg ht0 8) (Real.exp_pos _).le
      _ = 1 := by rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  rw [h8]
  calc 3 * (2 / K) ^ 8 * max 0 (1 - 8 * t) * ((V + 9 + 4 * D * β) / 2) ^ 8
      = 3 * max 0 (1 - 8 * t) * (2 / K * ((V + 9 + 4 * D * β) / 2)) ^ 8 := by rw [mul_pow]; ring
    _ ≤ 3 * max 0 (1 - 8 * t) * (β * (1 + t)) ^ 8 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hc0 hc 8) (mul_nonneg (by norm_num) (le_max_left _ _))
    _ = 3 * β ^ 8 * (max 0 (1 - 8 * t) * (1 + t) ^ 8) := by rw [mul_pow]; ring
    _ ≤ 3 * β ^ 8 * 1 := mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = 3 * β ^ 8 := mul_one _

omit [∀ i, NeZero (N i)] hN in
/-- Le point d'entrée est dans la boîte. -/
theorem g7_boite_entree (b : Fin (d + 2) → ℕ) (x : Site N) (s : List (Pas (d + 2))) (h : touche b x s) : boite (entree b x s) = b := by
  induction s generalizing x with
  | nil => exact h
  | cons a s ih =>
    unfold entree
    split_ifs with hx
    · exact hx
    · exact ih _ (h.resolve_left hx)

/-- `(1 - 8 y_b(s))₊`, avec `y_b = (v_b - 84 (d+2) β) / ((88 (d+2) + 9) β)`. -/
def g7_part (β : ℝ) (x : Site N) (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) : ℝ :=
  max 0 (1 - 8 * (((∑ z with boite z = b, visites x s z : ℕ) : ℝ) - 84 * (d + 2) * β) / ((88 * (d + 2) + 9) * β))

omit hN in
theorem g7_part_nonneg (β : ℝ) (x : Site N) (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) : 0 ≤ g7_part β x b s :=
  le_max_left _ _

omit hN in
/-- `(1 - 8y)₊ ≤ 9`, car `y ≥ -84 (d+2) / (88 (d+2) + 9) ≥ -1`. -/
theorem g7_part_le {β : ℝ} (hβ : 0 < β) (x : Site N) (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) : g7_part β x b s ≤ 9 := by
  refine max_le (by norm_num) ?_
  have hV : (0 : ℝ) ≤ ((∑ z with boite z = b, visites x s z : ℕ) : ℝ) := Nat.cast_nonneg _
  have hK : 0 < (88 * (d + 2) + 9 : ℝ) * β := by positivity
  rw [sub_le_iff_le_add, ← sub_le_iff_le_add', le_div_iff₀ hK]
  have hd : 0 ≤ (d : ℝ) * β := by positivity
  linarith

/-- Le rapport des poids : les trois insertions pèsent ensemble au moins `ρ_* (1 - 8 y_b(s))₊` fois la marche. -/
theorem g7_rapport_insere {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) (b : Fin (d + 2) → ℕ)
    (s : List (Pas (d + 2))) (hs : touche b x s) :
    rhoEtoile (d + 2) * g7_part β x b s * g7_poids m β x y s ≤ ∑ i, g7_poids m β x y (insere b i x s) := by
  have hβ0 : 0 ≤ β := zero_le_one.trans hβ
  have hins : ∀ i, g7_poids m β x y (insere b i x s)
      = if arrivee x s = y then β ^ (s.length + 8) * poidsMoyen m β (visites x s + ajout (entree b x s)) else 0 := by
    intro i
    obtain ⟨h1, h2, -, h4⟩ := insere_proprietes hN b i x s hs
    unfold g7_poids
    rw [h1, h2, h4]
  rw [Finset.sum_congr rfl fun i _ => hins i, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
  unfold g7_poids
  split_ifs
  · have h1 := g7_rapport hN hm hβ0 (visites x s) (entree b x s)
    rw [g7_boite_entree b x s hs] at h1
    have h2 := g7_tangente (D := (d : ℝ) + 2) (V := ((∑ z with boite z = b, visites x s z : ℕ) : ℝ)) (by positivity) hβ (Nat.cast_nonneg _)
    have hρ : rhoEtoile (d + 2) = 3 * (2 / (88 * ((d : ℝ) + 2) + 9)) ^ 8 := by
      unfold rhoEtoile
      push_cast
      rfl
    have h3 : 0 ≤ rhoEtoile (d + 2) * g7_part β x b s := by
      rw [hρ]
      exact mul_nonneg (by positivity) (g7_part_nonneg β x b s)
    have h4 : 0 ≤ β ^ s.length := pow_nonneg hβ0 _
    have h5 := (g7_poidsMoyen_pos hm β (visites x s + ajout (entree b x s))).le
    set c : ℝ := (((∑ z with boite z = b, visites x s z : ℕ) : ℝ) + 9 + 4 * (d + 2) * β) / 2 with hc
    calc rhoEtoile (d + 2) * g7_part β x b s * (β ^ s.length * poidsMoyen m β (visites x s))
        ≤ rhoEtoile (d + 2) * g7_part β x b s * (β ^ s.length * (c ^ 8 * poidsMoyen m β (visites x s + ajout (entree b x s)))) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left h1 h4) h3
      _ = rhoEtoile (d + 2) * g7_part β x b s * c ^ 8 * (β ^ s.length * poidsMoyen m β (visites x s + ajout (entree b x s))) := by ring
      _ ≤ 3 * β ^ 8 * (β ^ s.length * poidsMoyen m β (visites x s + ajout (entree b x s))) := by
          refine mul_le_mul_of_nonneg_right ?_ (mul_nonneg h4 h5)
          rw [hρ]
          exact h2
      _ = 3 * (β ^ (s.length + 8) * poidsMoyen m β (visites x s + ajout (entree b x s))) := by rw [pow_add]; ring
  · rw [mul_zero, mul_zero]

omit [∀ i, NeZero (N i)] hN in
/-- `1 - q_β = s_β²/18` est dans `[0, 1]`. -/
theorem g7_sB {D : ℕ} {β : ℝ} (hβ : 1 ≤ β) : 0 ≤ sB D β ^ 2 / 18 ∧ sB D β ^ 2 / 18 ≤ 1 := by
  have h1 : 1 ≤ 960 * (4 * (D : ℝ) + 7) * β := by
    have hD : (0 : ℝ) ≤ D := Nat.cast_nonneg D
    nlinarith [mul_nonneg hD (zero_le_one.trans hβ)]
  have h2 : 1 ≤ Real.sqrt (960 * (4 * (D : ℝ) + 7) * β) := Real.one_le_sqrt.2 h1
  have h3 : 0 ≤ sB D β := inv_nonneg.2 (Real.sqrt_nonneg _)
  have h4 : sB D β ≤ 1 := inv_le_one_of_one_le₀ h2
  have h5 : sB D β ^ 2 ≤ 1 := pow_le_one₀ h3 h4
  exact ⟨by positivity, by linarith⟩

omit [∀ i, NeZero (N i)] hN in
/-- `0 ≤ ρ_* ≤ 1/9`. -/
theorem g7_rhoEtoile (D : ℕ) : 0 ≤ rhoEtoile D ∧ rhoEtoile D * 9 ≤ 1 := by
  unfold rhoEtoile
  have hD : (0 : ℝ) ≤ D := Nat.cast_nonneg D
  have h0 : 0 ≤ 2 / (88 * (D : ℝ) + 9) := by positivity
  have h1 : 2 / (88 * (D : ℝ) + 9) ≤ 2 / 9 := div_le_div_of_nonneg_left (by norm_num) (by norm_num) (by linarith)
  have h2 : (2 / (88 * (D : ℝ) + 9)) ^ 8 ≤ (2 / 9) ^ 8 := pow_le_pow_left₀ h0 h1 8
  refine ⟨by positivity, ?_⟩
  calc 3 * (2 / (88 * (D : ℝ) + 9)) ^ 8 * 9 ≤ 3 * (2 / 9) ^ 8 * 9 := by linarith
    _ ≤ 1 := by norm_num

open Classical in
/-- Facteur d'une boîte traitée : `e^{-η (1 - 8 y_b(s))₊}` si `s` touche `b`, 1 sinon. -/
def g7_facteur (β : ℝ) (x : Site N) (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) : ℝ :=
  if touche b x s then Real.exp (-(eta (d + 2) β * g7_part β x b s)) else 1

omit hN in
theorem g7_facteur_borne {β : ℝ} (hβ : 1 ≤ β) (x : Site N) (b : Fin (d + 2) → ℕ) (s : List (Pas (d + 2))) :
    0 ≤ g7_facteur β x b s ∧ g7_facteur β x b s ≤ 1 := by
  unfold g7_facteur
  split_ifs
  · have h : 0 ≤ eta (d + 2) β * g7_part β x b s :=
      mul_nonneg (mul_nonneg (g7_sB hβ).1 (g7_rhoEtoile (d + 2)).1) (g7_part_nonneg β x b s)
    exact ⟨(Real.exp_pos _).le, Real.exp_le_one_iff.2 (neg_nonpos.2 h)⟩
  · exact ⟨zero_le_one, le_rfl⟩

open Classical in
/-- Une boîte : on remplace `q_β^{1_b}` par `e^{-η (1 - 8 y_b)₊ 1_{touche b}}`. -/
theorem g7_une_boite {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) (b : Fin (d + 2) → ℕ)
    {G : List (Pas (d + 2)) → ℝ} (hG : ∀ s, 0 ≤ G s ∧ G s ≤ 1) (hGb : ∀ i s, touche b x s → G (insere b i x s) = G s) :
    ∑' n, SL n (fun s => g7_poids m β x y s * G s * if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
      ≤ ∑' n, SL n fun s => g7_poids m β x y s * G s * g7_facteur β x b s := by
  have hβ0 : 0 ≤ β := zero_le_one.trans hβ
  obtain ⟨hs0, hs1⟩ := g7_sB (D := d + 2) hβ
  obtain ⟨hρ0, hρ1⟩ := g7_rhoEtoile (d + 2)
  have hw := g7_poids_nonneg (N := N) hm hβ0 x y
  have hsom := g7_poids_sommable hN hm hβ0 x y
  have hP := g7_part_nonneg β x b
  have h := insertion_une_boite hN b x (w := g7_poids m β x y) (G := G) (ρ := fun s => rhoEtoile (d + 2) * g7_part β x b s)
    (q := 1 - sB (d + 2) β ^ 2 / 18) (sub_nonneg.2 hs1) (sub_le_self _ hs0) hw hG (fun s => mul_nonneg hρ0 (hP s)) hsom hGb
    (g7_rapport_insere hN hm hβ x y b)
  -- `1 - η (1 - 8y)₊` est dans `[0, 1]` et au plus `e^{-η (1 - 8y)₊}`
  have hη : ∀ s, (1 - (1 - sB (d + 2) β ^ 2 / 18)) * (rhoEtoile (d + 2) * g7_part β x b s) = eta (d + 2) β * g7_part β x b s := by
    intro s
    unfold eta
    ring
  have hη0 : ∀ s, 0 ≤ eta (d + 2) β * g7_part β x b s := fun s => mul_nonneg (mul_nonneg hs0 hρ0) (hP s)
  have hη1 : ∀ s, eta (d + 2) β * g7_part β x b s ≤ 1 := by
    intro s
    calc eta (d + 2) β * g7_part β x b s = sB (d + 2) β ^ 2 / 18 * (rhoEtoile (d + 2) * g7_part β x b s) := mul_assoc _ _ _
      _ ≤ 1 * (rhoEtoile (d + 2) * 9) := mul_le_mul hs1
          (mul_le_mul_of_nonneg_left (g7_part_le (one_pos.trans_le hβ) x b s) hρ0) (mul_nonneg hρ0 (hP s)) zero_le_one
      _ ≤ 1 := by rw [one_mul]; exact hρ1
  simp only [hη] at h
  have hwG : ∀ s, 0 ≤ g7_poids m β x y s * G s := fun s => mul_nonneg (hw s) (hG s).1
  have hwG1 : ∀ s, g7_poids m β x y s * G s ≤ g7_poids m β x y s := fun s => mul_le_of_le_one_right (hw s) (hG s).2
  have hmilieu : ∀ s, 0 ≤ (if touche b x s then 1 - eta (d + 2) β * g7_part β x b s else 1)
      ∧ (if touche b x s then 1 - eta (d + 2) β * g7_part β x b s else 1) ≤ g7_facteur β x b s := by
    intro s
    unfold g7_facteur
    split_ifs
    · refine ⟨sub_nonneg.2 (hη1 s), ?_⟩
      have := Real.add_one_le_exp (-(eta (d + 2) β * g7_part β x b s))
      linarith
    · exact ⟨zero_le_one, le_rfl⟩
  have hfac := g7_facteur_borne hβ x b
  refine h.trans (Summable.tsum_le_tsum (fun n => g7_SL_mono n fun s => mul_le_mul_of_nonneg_left (hmilieu s).2 (hwG s)) ?_ ?_)
  · exact g7_SL_sommable hsom (fun s => mul_nonneg (hwG s) (hmilieu s).1)
      fun s => (mul_le_of_le_one_right (hwG s) ((hmilieu s).2.trans (hfac s).2)).trans (hwG1 s)
  · exact g7_SL_sommable hsom (fun s => mul_nonneg (hwG s) (hfac s).1)
      fun s => (mul_le_of_le_one_right (hwG s) (hfac s).2).trans (hwG1 s)

open Classical in
/-- Les boîtes de `S` une à une. `G` porte les facteurs des boîtes déjà traitées ; insérer un mot dans une boîte de `S` ne le change pas. -/
theorem g7_toutes {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) (S : Finset (Fin (d + 2) → ℕ)) :
    ∀ G : List (Pas (d + 2)) → ℝ, (∀ s, 0 ≤ G s ∧ G s ≤ 1) → (∀ b ∈ S, ∀ i s, touche b x s → G (insere b i x s) = G s) →
      ∑' n, SL n (fun s => g7_poids m β x y s * G s * ∏ b ∈ S, if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
        ≤ ∑' n, SL n fun s => g7_poids m β x y s * G s * ∏ b ∈ S, g7_facteur β x b s := by
  obtain ⟨hs0, hs1⟩ := g7_sB (D := d + 2) hβ
  have hq : ∀ b s, 0 ≤ (if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
      ∧ (if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1) ≤ 1 := by
    intro b s
    split_ifs
    · exact ⟨sub_nonneg.2 hs1, sub_le_self _ hs0⟩
    · exact ⟨zero_le_one, le_rfl⟩
  induction S using Finset.induction_on with
  | empty =>
    intro G _ _
    simp only [Finset.prod_empty]
    exact le_rfl
  | insert b S hb ih =>
    intro G hG hinv
    -- d'abord la boîte `b`, les facteurs de `S` étant mis dans `G`
    have h1 := g7_une_boite hN hm hβ x y b (G := fun s => G s * ∏ b' ∈ S, if commence b' x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
      (fun s => ⟨mul_nonneg (hG s).1 (Finset.prod_nonneg fun b' _ => (hq b' s).1),
        (mul_le_of_le_one_left (Finset.prod_nonneg fun b' _ => (hq b' s).1) (hG s).2).trans
          (Finset.prod_le_one₀ (fun b' _ => (hq b' s).1) fun b' _ => (hq b' s).2)⟩)
      (fun i s hs => by
        rw [hinv b (Finset.mem_insert_self b S) i s hs]
        congr 1
        refine Finset.prod_congr rfl fun b' hb' => ?_
        have hne : b' ≠ b := fun e => hb (e ▸ hb')
        rw [if_congr (insere_autres hN b b' hne i x s hs).2.1 rfl rfl])
    -- puis les boîtes de `S`, le nouveau facteur de `b` étant mis dans `G`
    have h2 := ih (fun s => G s * g7_facteur β x b s)
      (fun s => ⟨mul_nonneg (hG s).1 (g7_facteur_borne hβ x b s).1,
        (mul_le_of_le_one_left (g7_facteur_borne hβ x b s).1 (hG s).2).trans (g7_facteur_borne hβ x b s).2⟩)
      (fun b' hb' i s hs => by
        have hne : b ≠ b' := fun e => hb (e ▸ hb')
        obtain ⟨ht, -, hv⟩ := insere_autres hN b' b hne i x s hs
        rw [hinv b' (Finset.mem_insert_of_mem hb') i s hs]
        congr 1
        unfold g7_facteur g7_part
        rw [hv]
        exact if_congr ht rfl rfl)
    calc ∑' n, SL n (fun s => g7_poids m β x y s * G s * ∏ b' ∈ insert b S, if commence b' x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
        = ∑' n, SL n (fun s => g7_poids m β x y s * (G s * ∏ b' ∈ S, if commence b' x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
            * if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1) := by
          refine tsum_congr fun n => g7_SL_congr n fun s _ => ?_
          rw [Finset.prod_insert hb]
          ring
      _ ≤ _ := h1
      _ = ∑' n, SL n (fun s => g7_poids m β x y s * (G s * g7_facteur β x b s)
            * ∏ b' ∈ S, if commence b' x s then 1 - sB (d + 2) β ^ 2 / 18 else 1) :=
          tsum_congr fun n => g7_SL_congr n fun s _ => by ring
      _ ≤ _ := h2
      _ = ∑' n, SL n fun s => g7_poids m β x y s * G s * ∏ b' ∈ insert b S, g7_facteur β x b' s := by
          refine tsum_congr fun n => g7_SL_congr n fun s _ => ?_
          rw [Finset.prod_insert hb]
          ring

open Classical in
/-- **Lemme 10**, toutes les boîtes ; avec `y_B = (v_B - 84 (d+2) β) / ((88 (d+2) + 9) β)`, le facteur `max 0 (1 - 8 y_B)` est dans `[0, 1 + 8·84/88]` ; voir `PROOF.md`, § 9. Rapport des poids : huit fois `poidsMoyen_encadrement`, puis `x y ≤ ((x+y)/2)²` trois fois, puis Bernoulli `(1+y)⁻⁸ ≥ 1 - 8y`. Récurrence sur `boites N`. -/
theorem insertion {m : ℕ → Measure Boule} (hm : Famille m) {β : ℝ} (hβ : 1 ≤ β) (x y : Site N) :
    ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) * (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s else 0)
      ≤ ∑' n, SL n fun s => if arrivee x s = y then β ^ n * poidsMoyen m β (visites x s) *
          Real.exp (-(eta (d + 2) β * ∑ b ∈ (boites N).filter (fun b => touche b x s),
            max 0 (1 - 8 * (((∑ z with boite z = b, visites x s z : ℕ) : ℝ) - 84 * (d + 2) * β) / ((88 * (d + 2) + 9) * β)))) else 0 := by
  have h := g7_toutes hN hm hβ x y (boites N) (fun _ => 1) (fun _ => ⟨zero_le_one, le_rfl⟩) fun _ _ _ _ _ => rfl
  have hgauche : ∀ s : List (Pas (d + 2)), ∏ b ∈ boites N, (if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1)
      = (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s := by
    intro s
    rw [Finset.prod_ite, Finset.prod_const, Finset.prod_const_one, mul_one]
    rfl
  have hdroite : ∀ s : List (Pas (d + 2)), ∏ b ∈ boites N, g7_facteur β x b s
      = Real.exp (-(eta (d + 2) β * ∑ b ∈ (boites N).filter (fun b => touche b x s), g7_part β x b s)) := by
    intro s
    unfold g7_facteur
    rw [← Finset.prod_filter, ← Real.exp_sum, Finset.sum_neg_distrib, Finset.mul_sum]
  calc ∑' n, SL n (fun s => if arrivee x s = y then
          β ^ n * poidsMoyen m β (visites x s) * (1 - sB (d + 2) β ^ 2 / 18) ^ nbMots x s else 0)
      = ∑' n, SL n (fun s => g7_poids m β x y s * 1 * ∏ b ∈ boites N, if commence b x s then 1 - sB (d + 2) β ^ 2 / 18 else 1) := by
        refine tsum_congr fun n => g7_SL_congr n fun s hs => ?_
        rw [hgauche, mul_one]
        unfold g7_poids
        rw [hs, ite_mul, zero_mul]
    _ ≤ _ := h
    _ = _ := by
        refine tsum_congr fun n => g7_SL_congr n fun s hs => ?_
        rw [hdroite, mul_one]
        unfold g7_poids g7_part
        rw [hs, ite_mul, zero_mul]

end Geometrie
end Ecran
