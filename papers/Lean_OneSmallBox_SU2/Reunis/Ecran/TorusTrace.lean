/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The torus read slice by slice: means and the partition function as traces of powers of the kernel.
Part 12 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Slices
/-! # Lecture du tore par tranches (étape 2 du § 12)

1. Pour un noyau continu `K` sur un espace compact, l'intégrale de `∏ K(X_t, X_{t+1})` le long d'un cycle de `n` points est une trace de puissances
   de `K` (`lec_cycle_deux`, `lec_cycle_trace`).
2. L'action du tore, hauteur par hauteur (`lec_action`, `lec_poids`). Chaque plaquette est comptée une fois, par son site de base : le côté 2,
   où les deux hauteurs voisines coïncident, ne demande rien de spécial, car les liens montants des deux hauteurs restent distincts.
3. La mesure de Haar du tore est le produit, sur les hauteurs, des mesures des tranches et des liens montants (`lec_lire_mesure`).
4. Fubini : on intègre les liens montants, qui donnent le noyau (4.1) entre deux hauteurs voisines (`lec_ensemble`), puis les deux énoncés.

L'invariance de Haar ne sert pas : le terme entre deux hauteurs est déjà celui du noyau (4.1), à `Re g⁻¹ = Re g` près.
Modèles, sans copie : `ZHaar_cyc` (SmallBoxSU2D4.lean [S], 11538) et `cycle_deux` (Haar3.lean [H], 17737), Apache-2.0. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Chaînes et cycles d'un noyau continu sur un espace compact -/

section Chaine

/-- Sur un espace compact, une fonction continue est intégrable pour toute mesure finie. -/
theorem lec_integrable {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [OpensMeasurableSpace Y]
    {ν : Measure Y} [IsFiniteMeasure ν] {f : Y → ℝ} (hf : Continuous f) : Integrable f ν :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- L'intégrale en `y` d'une fonction continue de `(a, y)` est continue en `a`. -/
theorem lec_partielle {A Y : Type*} [TopologicalSpace A] [FirstCountableTopology A] [LocallyCompactSpace A]
    [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [OpensMeasurableSpace Y] {ν : Measure Y} [IsFiniteMeasure ν]
    {f : A → Y → ℝ} (hf : Continuous fun p : A × Y => f p.1 p.2) : Continuous fun a => ∫ y, f a y ∂ν := by
  have h := continuous_parametric_integral_of_continuous (μ := ν) (f := f) hf isCompact_univ
  simpa only [Measure.restrict_univ] using h

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X]
  {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

omit [CompactSpace X] [T2Space X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
/-- Un noyau continu, lu en deux points qui varient continûment. -/
theorem lec_noyau_continu {L : X → X → ℝ} (hL : Continuous fun p : X × X => L p.1 p.2) {A : Type*} [TopologicalSpace A] {f g : A → X}
    (hf : Continuous f) (hg : Continuous g) : Continuous fun a => L (f a) (g a) :=
  hL.comp (hf.prodMk hg)

/-- Les puissances d'un noyau continu sont continues. -/
theorem lec_itere_continue (hK : Continuous fun p : X × X => K p.1 p.2) : ∀ n, Continuous fun p : X × X => itere μ K n p.1 p.2
  | 0 => hK
  | n + 1 => lec_partielle (A := X × X) (f := fun p y => K p.1 y * itere μ K n y p.2)
      ((lec_noyau_continu hK (continuous_fst.comp continuous_fst) continuous_snd).mul
        (lec_noyau_continu (lec_itere_continue hK n) continuous_snd (continuous_snd.comp continuous_fst)))

/-- Chaîne de `n + 1` noyaux `K`, avec un poids `w i` au départ du `i`-ème. -/
def lec_chaine (μ : Measure X) (K : X → X → ℝ) : ℕ → (ℕ → X → ℝ) → X → X → ℝ
  | 0, w => fun x z => w 0 x * K x z
  | n + 1, w => fun x z => w 0 x * ∫ y, K x y * lec_chaine μ K n (fun i => w (i + 1)) y z ∂μ

/-- Une chaîne est l'intégrale sur ses `n` points intérieurs. -/
theorem lec_chemin (hK : Continuous fun p : X × X => K p.1 p.2) : ∀ (n : ℕ) (w : ℕ → X → ℝ), (∀ i, Continuous (w i)) → ∀ x z : X,
    ∫ ω : Fin n → X, ∏ i : Fin (n + 1), (w i (Fin.cons (α := fun _ => X) x ω i)
      * K (Fin.cons (α := fun _ => X) x ω i) (Fin.snoc (α := fun _ => X) ω z i)) ∂Measure.pi (fun _ => μ) = lec_chaine μ K n w x z
  | 0, w, _, x, z => by
    have e : ∀ ω : Fin 0 → X, ∏ i : Fin (0 + 1), (w i (Fin.cons (α := fun _ => X) x ω i)
        * K (Fin.cons (α := fun _ => X) x ω i) (Fin.snoc (α := fun _ => X) ω z i)) = w 0 x * K x z := by
      intro ω
      rw [Fin.prod_univ_one]
      rfl
    simp_rw [e]
    rw [integral_const, probReal_univ, one_smul]
    rfl
  | n + 1, w, hw, x, z => by
    have ih := lec_chemin hK n (fun i => w (i + 1)) (fun i => hw (i + 1))
    -- le produit, une fois le premier point intérieur mis à part
    have e : ∀ (y : X) (η : Fin n → X), ∏ i : Fin (n + 1 + 1), (w i (Fin.cons (α := fun _ => X) x (Fin.cons (α := fun _ => X) y η) i)
        * K (Fin.cons (α := fun _ => X) x (Fin.cons (α := fun _ => X) y η) i) (Fin.snoc (α := fun _ => X) (Fin.cons (α := fun _ => X) y η) z i))
        = w 0 x * (K x y * ∏ i : Fin (n + 1), (w (i + 1) (Fin.cons (α := fun _ => X) y η i)
          * K (Fin.cons (α := fun _ => X) y η i) (Fin.snoc (α := fun _ => X) η z i))) := by
      intro y η
      rw [Fin.prod_univ_succ, ← Fin.cons_snoc_eq_snoc_cons]
      simp only [Fin.cons_zero, Fin.cons_succ, Fin.val_zero, Fin.val_succ]
      ring
    have hc : ∀ i : Fin (n + 1), Continuous fun p : X × (Fin n → X) => Fin.cons (α := fun _ => X) p.1 p.2 i := by
      intro i
      refine Fin.cases ?_ (fun k => ?_) i
      · simp only [Fin.cons_zero]
        exact continuous_fst
      · simp only [Fin.cons_succ]
        exact (continuous_apply k).comp continuous_snd
    have hs : ∀ i : Fin (n + 1), Continuous fun p : X × (Fin n → X) => Fin.snoc (α := fun _ => X) p.2 z i := by
      intro i
      refine Fin.lastCases ?_ (fun k => ?_) i
      · simp only [Fin.snoc_last]
        exact continuous_const
      · simp only [Fin.snoc_castSucc]
        exact (continuous_apply k).comp continuous_snd
    have hint : Integrable (fun p : X × (Fin n → X) => w 0 x * (K x p.1 * ∏ i : Fin (n + 1), (w (i + 1) (Fin.cons (α := fun _ => X) p.1 p.2 i)
          * K (Fin.cons (α := fun _ => X) p.1 p.2 i) (Fin.snoc (α := fun _ => X) p.2 z i)))) (μ.prod (Measure.pi fun _ => μ)) :=
      lec_integrable (continuous_const.mul ((lec_noyau_continu hK continuous_const continuous_fst).mul
        (continuous_finsetProd _ fun i _ => ((hw _).comp (hc i)).mul (lec_noyau_continu hK (hc i) (hs i)))))
    rw [← ((measurePreserving_piFinSuccAbove (fun _ : Fin (n + 1) => μ) 0).symm).integral_comp']
    calc _ = ∫ p : X × (Fin n → X), w 0 x * (K x p.1 * ∏ i : Fin (n + 1), (w (i + 1) (Fin.cons (α := fun _ => X) p.1 p.2 i)
          * K (Fin.cons (α := fun _ => X) p.1 p.2 i) (Fin.snoc (α := fun _ => X) p.2 z i))) ∂μ.prod (Measure.pi fun _ => μ) := by
          refine integral_congr_ae (ae_of_all _ fun p => ?_)
          beta_reduce
          rw [← e p.1 p.2]
          simp only [MeasurableEquiv.piFinSuccAbove_symm_apply, Fin.insertNthEquiv, Fin.insertNth_zero', Equiv.coe_fn_mk]
      _ = _ := by
          rw [integral_prod _ hint]
          simp_rw [integral_const_mul, ih]
          rfl

/-- **Cycle.** L'intégrale d'un produit de noyaux le long d'un cycle de `n + 1` points est la trace de la chaîne. -/
theorem lec_cycle_fin (hK : Continuous fun p : X × X => K p.1 p.2) (n : ℕ) {w : ℕ → X → ℝ} (hw : ∀ i, Continuous (w i)) :
    ∫ ω : Fin (n + 1) → X, ∏ i : Fin (n + 1), (w i (ω i) * K (ω i) (ω (i + 1))) ∂Measure.pi (fun _ => μ) = ∫ x, lec_chaine μ K n w x x ∂μ := by
  have hint : Integrable (fun ω : Fin (n + 1) → X => ∏ i : Fin (n + 1), (w i (ω i) * K (ω i) (ω (i + 1)))) (Measure.pi fun _ => μ) :=
    lec_integrable (continuous_finsetProd _ fun i _ => ((hw _).comp (continuous_apply i)).mul
      (lec_noyau_continu hK (continuous_apply i) (continuous_apply (i + 1))))
  have hp := (measurePreserving_piFinSuccAbove (fun _ : Fin (n + 1) => μ) 0).symm
  rw [← hp.integral_comp']
  refine (integral_prod _ (hp.integrable_comp_of_integrable hint)).trans (integral_congr_ae (ae_of_all _ fun x => ?_))
  beta_reduce
  rw [← lec_chemin hK n w hw x x]
  refine integral_congr_ae (ae_of_all _ fun η => Finset.prod_congr rfl fun i _ => ?_)
  have h : ∀ k : Fin (n + 1), (MeasurableEquiv.piFinSuccAbove (fun _ => X) 0).symm (x, η) k = Fin.cons (α := fun _ => X) x η k := by
    intro k
    simp only [MeasurableEquiv.piFinSuccAbove_symm_apply, Fin.insertNthEquiv, Fin.insertNth_zero', Equiv.coe_fn_mk]
  have h' : (Fin.cons (α := fun _ => X) x η (i + 1) : X) = Fin.snoc (α := fun _ => X) η x i := by
    refine Fin.lastCases ?_ (fun k => ?_) i
    · rw [Fin.last_add_one, Fin.cons_zero, Fin.snoc_last]
    · rw [Fin.coeSucc_eq_succ, Fin.cons_succ, Fin.snoc_castSucc]
  rw [h, h, h']

/-- Le même énoncé, les points étant repérés par `ZMod n`. -/
theorem lec_cycle (hK : Continuous fun p : X × X => K p.1 p.2) (n : ℕ) [NeZero n] {w : ℕ → X → ℝ} (hw : ∀ i, Continuous (w i)) :
    ∫ ω : ZMod n → X, ∏ t : ZMod n, (w t.val (ω t) * K (ω t) (ω (t + 1))) ∂Measure.pi (fun _ => μ) = ∫ x, lec_chaine μ K (n - 1) w x x ∂μ := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne n)
  exact lec_cycle_fin hK m hw

omit [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X] [BorelSpace X] [IsProbabilityMeasure μ] in
/-- Sans poids, la chaîne est une puissance du noyau. -/
theorem lec_chaine_un : ∀ (n : ℕ) (x z : X), lec_chaine μ K n (fun _ _ => 1) x z = itere μ K n x z
  | 0, x, z => one_mul _
  | n + 1, x, z => by
    change 1 * ∫ y, K x y * lec_chaine μ K n (fun _ _ => 1) y z ∂μ = ∫ y, K x y * itere μ K n y z ∂μ
    simp_rw [one_mul, lec_chaine_un n]

omit [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X] [BorelSpace X] [IsProbabilityMeasure μ] in
/-- Un poids au départ, et aucun ensuite. -/
theorem lec_chaine_tete (n : ℕ) {w : ℕ → X → ℝ} (h : ∀ i, w (i + 1) = fun _ => 1) (x z : X) :
    lec_chaine μ K n w x z = w 0 x * itere μ K n x z := by
  cases n with
  | zero => rfl
  | succ n =>
    change w 0 x * ∫ y, K x y * lec_chaine μ K n (fun i => w (i + 1)) y z ∂μ = w 0 x * ∫ y, K x y * itere μ K n y z ∂μ
    rw [show (fun i => w (i + 1)) = fun _ _ => 1 from funext h]
    simp_rw [lec_chaine_un]

/-- Fubini : composer `K` avec une puissance de `K`, devant une fonction continue. -/
theorem lec_compose (hK : Continuous fun p : X × X => K p.1 p.2) (s : ℕ) {H : X → ℝ} (hH : Continuous H) (x : X) :
    ∫ y, K x y * ∫ u, itere μ K s y u * H u ∂μ ∂μ = ∫ u, itere μ K (s + 1) x u * H u ∂μ := by
  change _ = ∫ u, (∫ y, K x y * itere μ K s y u ∂μ) * H u ∂μ
  have hc : Continuous fun p : X × X => K x p.1 * (itere μ K s p.1 p.2 * H p.2) :=
    (lec_noyau_continu hK continuous_const continuous_fst).mul
      ((lec_noyau_continu (lec_itere_continue hK s) continuous_fst continuous_snd).mul (hH.comp continuous_snd))
  simp_rw [← integral_const_mul, ← integral_mul_const]
  rw [integral_integral_swap (f := fun y u => K x y * (itere μ K s y u * H u)) (lec_integrable hc)]
  simp_rw [mul_assoc]

/-- Deux poids : l'un au départ, l'autre au point `s + 1`. -/
theorem lec_chaine_deux (hK : Continuous fun p : X × X => K p.1 p.2) {G : X → ℝ} (hG : Continuous G) (b : ℕ) : ∀ (s : ℕ) (w : ℕ → X → ℝ),
    (∀ i, 1 ≤ i → i ≤ s → w i = fun _ => 1) → w (s + 1) = G → (∀ i, s + 1 < i → w i = fun _ => 1) → ∀ x z : X,
      lec_chaine μ K (b + (s + 1)) w x z = w 0 x * ∫ y, itere μ K s x y * (G y * itere μ K b y z) ∂μ
  | 0, w, _, h2, h3, x, z => by
    change w 0 x * ∫ y, K x y * lec_chaine μ K b (fun i => w (i + 1)) y z ∂μ = w 0 x * ∫ y, K x y * (G y * itere μ K b y z) ∂μ
    simp_rw [lec_chaine_tete b (w := fun i => w (i + 1)) (fun i => h3 (i + 1 + 1) (by omega))]
    rw [h2]
  | s + 1, w, h1, h2, h3, x, z => by
    have ih := lec_chaine_deux hK hG b s (fun i => w (i + 1)) (fun i _ hi => h1 (i + 1) (by omega) (by omega)) h2
      (fun i hi => h3 (i + 1) (by omega))
    change w 0 x * ∫ y, K x y * lec_chaine μ K (b + (s + 1)) (fun i => w (i + 1)) y z ∂μ = _
    simp_rw [ih, h1 1 le_rfl (by omega), one_mul]
    exact congrArg (w 0 x * ·) (lec_compose hK s (H := fun y => G y * itere μ K b y z)
      (hG.mul (lec_noyau_continu (lec_itere_continue hK b) continuous_id continuous_const)) x)

/-- **Lecture d'un cycle** : deux fonctions aux points `0` et `s` d'un cycle de `n` points, `0 < s < n`. -/
theorem lec_cycle_deux (hK : Continuous fun p : X × X => K p.1 p.2) {F G : X → ℝ} (hF : Continuous F) (hG : Continuous G)
    (n : ℕ) [NeZero n] {s : ℕ} (hs : 1 ≤ s) (hsn : s < n) :
    ∫ ω : ZMod n → X, F (ω 0) * G (ω (s : ZMod n)) * ∏ t : ZMod n, K (ω t) (ω (t + 1)) ∂Measure.pi (fun _ => μ)
      = ∫ x, ∫ y, F x * itere μ K (s - 1) x y * G y * itere μ K (n - s - 1) y x ∂μ ∂μ := by
  obtain ⟨a, rfl⟩ : ∃ a, s = a + 1 := ⟨s - 1, by omega⟩
  let w : ℕ → X → ℝ := fun i x => (if i = 0 then F x else 1) * (if i = a + 1 then G x else 1)
  have hw : ∀ i, Continuous (w i) := by
    intro i
    refine Continuous.mul ?_ ?_
    · split_ifs
      · exact hF
      · exact continuous_const
    · split_ifs
      · exact hG
      · exact continuous_const
  have hv0 : ∀ t : ZMod n, t.val = 0 ↔ t = 0 := fun t => ZMod.val_eq_zero t
  have hvs : ∀ t : ZMod n, t.val = a + 1 ↔ t = ((a + 1 : ℕ) : ZMod n) := by
    intro t
    constructor
    · intro h
      rw [← h, ZMod.natCast_zmod_val]
    · rintro rfl
      exact ZMod.val_cast_of_lt hsn
  have e : ∀ ω : ZMod n → X, F (ω 0) * G (ω ((a + 1 : ℕ) : ZMod n)) * ∏ t : ZMod n, K (ω t) (ω (t + 1))
      = ∏ t : ZMod n, (w t.val (ω t) * K (ω t) (ω (t + 1))) := by
    intro ω
    rw [Finset.prod_mul_distrib, Finset.prod_mul_distrib]
    simp only [hv0, hvs, Finset.prod_ite_eq', Finset.mem_univ, ite_true]
  simp_rw [e]
  rw [lec_cycle hK n hw]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  have hb : n - 1 = (n - (a + 1) - 1) + (a + 1) := by omega
  beta_reduce
  rw [hb, lec_chaine_deux hK hG (n - (a + 1) - 1) a w, ← integral_const_mul]
  · refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp only [w, Nat.add_sub_cancel, ite_true, (Nat.succ_ne_zero a).symm, ite_false, mul_one]
    ring
  · intro i h1 h2
    funext x
    simp only [w, show i ≠ 0 by omega, show i ≠ a + 1 by omega, ite_false, mul_one]
  · funext x
    simp only [w, Nat.succ_ne_zero, ite_false, ite_true, one_mul]
  · intro i h1
    funext x
    simp only [w, show i ≠ 0 by omega, show i ≠ a + 1 by omega, ite_false, mul_one]

/-- La trace d'une puissance, lue sur un cycle de `n` points. -/
theorem lec_cycle_trace (hK : Continuous fun p : X × X => K p.1 p.2) (n : ℕ) [NeZero n] :
    ∫ ω : ZMod n → X, ∏ t : ZMod n, K (ω t) (ω (t + 1)) ∂Measure.pi (fun _ => μ) = ∫ x, itere μ K (n - 1) x x ∂μ := by
  have h := lec_cycle (μ := μ) hK n (w := fun _ _ => 1) (fun _ => continuous_const)
  simpa only [one_mul, lec_chaine_un] using h

end Chaine

/-! ## 2. Géométrie : sites, liens et action, hauteur par hauteur -/

section Geometrie

/-- `Re` ne voit pas l'inverse. -/
theorem lec_re_inv (g : SU2) : ((g⁻¹ : SU2) : HH).re = (g : HH).re := by
  rw [← Unitary.star_eq_inv, Unitary.coe_star, Quaternion.re_star]

/-- Terme de l'action entre deux tranches voisines, celui du noyau (4.1). -/
def lec_entre {M : Fin d → ℕ} [∀ i, NeZero (M i)] (X : Tranche M) (h : ChampV M) (X' : Tranche M) : ℝ :=
  ∑ l : Lien M, ((X.1 l * h (l.1 + unite M l.2) * (X'.1 l)⁻¹ * (h l.1)⁻¹ : SU2) : HH).re
    + ∑ y : Site M, ((X.2 y * h y * (X'.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re

/-- Une somme sur deux axes, l'axe `j` mis à part. -/
theorem lec_somme_axes (j : Fin (d + 1)) (g : Fin (d + 1) → Fin (d + 1) → ℝ) (h0 : g j j = 0) :
    ∑ μ, ∑ ν, g μ ν = ∑ m, ∑ n, g (j.succAbove m) (j.succAbove n) + ∑ m, (g j (j.succAbove m) + g (j.succAbove m) j) := by
  have h : ∀ μ, ∑ ν, g μ ν = g μ j + ∑ n, g μ (j.succAbove n) := fun μ => Fin.sum_univ_succAbove _ j
  rw [Fin.sum_univ_succAbove _ j]
  simp only [h, h0, Finset.sum_add_distrib]
  ring

variable {N : Fin (d + 1) → ℕ} (j : Fin (d + 1))

/-- Le site de hauteur `t` au-dessus du site transverse `y`. -/
def lec_site (t : ZMod (N j)) (y : Site fun i => N (j.succAbove i)) : Site N := Fin.insertNth (α := fun i => ZMod (N i)) j t y

theorem lec_site_j (t : ZMod (N j)) (y : Site fun i => N (j.succAbove i)) : lec_site j t y j = t :=
  Fin.insertNth_apply_same (α := fun i => ZMod (N i)) j t y

theorem lec_site_succAbove (t : ZMod (N j)) (y : Site fun i => N (j.succAbove i)) (m : Fin d) : lec_site j t y (j.succAbove m) = y m :=
  Fin.insertNth_apply_succAbove (α := fun i => ZMod (N i)) j t y m

/-- Un pas dans la direction `j` monte d'une hauteur. -/
theorem lec_site_monte (t : ZMod (N j)) (y : Site fun i => N (j.succAbove i)) : lec_site j t y + unite N j = lec_site j (t + 1) y := by
  funext i
  refine Fin.succAboveCases j ?_ (fun m => ?_) i
  · rw [Pi.add_apply, lec_site_j, lec_site_j, unite, Pi.single_eq_same]
  · rw [Pi.add_apply, lec_site_succAbove, lec_site_succAbove, unite, Pi.single_eq_of_ne (Fin.succAbove_ne j m), add_zero]

/-- Un pas dans une direction transverse reste à la même hauteur. -/
theorem lec_site_avance (t : ZMod (N j)) (y : Site fun i => N (j.succAbove i)) (m : Fin d) :
    lec_site j t y + unite N (j.succAbove m) = lec_site j t (y + unite (fun i => N (j.succAbove i)) m) := by
  funext i
  refine Fin.succAboveCases j ?_ (fun k => ?_) i
  · rw [Pi.add_apply, lec_site_j, lec_site_j, unite, Pi.single_eq_of_ne (Fin.succAbove_ne j m).symm, add_zero]
  · rw [Pi.add_apply, lec_site_succAbove, lec_site_succAbove, Pi.add_apply]
    congr 1
    rcases eq_or_ne k m with rfl | h
    · rw [unite, unite, Pi.single_eq_same, Pi.single_eq_same]
    · rw [unite, unite, Pi.single_eq_of_ne h, Pi.single_eq_of_ne fun e => h (Fin.succAbove_right_injective e)]

/-- Liens de direction `j` entre les hauteurs `t` et `t + 1`. -/
def lec_montants (U : ChampU N) (t : ZMod (N j)) : ChampV fun i => N (j.succAbove i) := fun y => U (lec_site j t y, j)

variable [∀ i, NeZero (N i)]

/-- Les sites du tore, hauteur par hauteur. -/
theorem lec_somme_sites (f : Site N → ℝ) : ∑ x, f x = ∑ t : ZMod (N j), ∑ y : Site fun i => N (j.succAbove i), f (lec_site j t y) := by
  rw [← (Fin.insertNthEquiv (fun i => ZMod (N i)) j).sum_comp, Fintype.sum_prod_type]
  rfl

/-- Les plaquettes d'espace : celles des tranches, et celles qui montent. -/
theorem lec_actionU (U : ChampU N) (V : ChampV N) :
    actionU U = ∑ t : ZMod (N j), (actionU (couper j U V t).1 + ∑ l : Lien fun i => N (j.succAbove i),
      (((couper j U V t).1 l * lec_montants j U t (l.1 + unite (fun i => N (j.succAbove i)) l.2) * ((couper j U V (t + 1)).1 l)⁻¹
        * (lec_montants j U t l.1)⁻¹ : SU2) : HH).re) := by
  unfold actionU
  rw [lec_somme_sites j]
  refine Finset.sum_congr rfl fun t _ => ?_
  rw [Fintype.sum_prod_type, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [lec_somme_axes j _ (by simp only [lt_irrefl, ite_false])]
  congr 1
  · refine Finset.sum_congr rfl fun m _ => Finset.sum_congr rfl fun n _ => ?_
    simp only [Fin.succAbove_lt_succAbove_iff, plaquette, lec_site_avance]
    rfl
  · refine Finset.sum_congr rfl fun m _ => ?_
    rcases lt_or_gt_of_ne (Fin.succAbove_ne j m) with h | h
    · rw [ite_eq_right (lt_asymm h), ite_eq_left h, zero_add, plaquette, lec_site_avance, lec_site_monte]
      rfl
    · rw [ite_eq_left h, ite_eq_right (lt_asymm h), add_zero, plaquette, lec_site_avance, lec_site_monte, ← lec_re_inv]
      simp only [mul_inv_rev, inv_inv, mul_assoc]
      rfl

/-- Les plaquettes mixtes : celles des tranches, et celles qui montent. -/
theorem lec_actionV (U : ChampU N) (V : ChampV N) :
    actionV U V = ∑ t : ZMod (N j), (actionV (couper j U V t).1 (couper j U V t).2 + ∑ y : Site fun i => N (j.succAbove i),
      (((couper j U V t).2 y * lec_montants j U t y * ((couper j U V (t + 1)).2 y)⁻¹ * (lec_montants j U t y)⁻¹ : SU2) : HH).re) := by
  unfold actionV
  rw [Fintype.sum_prod_type, lec_somme_sites j]
  refine Finset.sum_congr rfl fun t _ => ?_
  rw [Fintype.sum_prod_type, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [Fin.sum_univ_succAbove _ j, add_comm]
  congr 1
  · refine Finset.sum_congr rfl fun m _ => ?_
    simp only [lec_site_avance]
    rfl
  · simp only [lec_site_monte]
    rfl

/-- **L'action du tore**, hauteur par hauteur : l'action de chaque tranche, et le terme entre deux tranches voisines. -/
theorem lec_action (U : ChampU N) (V : ChampV N) :
    actionU U + actionV U V = ∑ t : ZMod (N j), (actionT (couper j U V t) + lec_entre (couper j U V t) (lec_montants j U t) (couper j U V (t + 1))) := by
  rw [lec_actionU j U V, lec_actionV j U V, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun t _ => ?_
  unfold actionT lec_entre
  ring

/-- Poids d'un pas de hauteur, moitié de chaque tranche comprise. -/
def lec_pas {M : Fin d → ℕ} [∀ i, NeZero (M i)] (β : ℝ) (X : Tranche M) (h : ChampV M) (X' : Tranche M) : ℝ :=
  Real.exp (β * (actionT X + actionT X') / 2) * Real.exp (β * lec_entre X h X')

/-- Le poids du tore est le produit des poids des pas. -/
theorem lec_poids (β : ℝ) (U : ChampU N) (V : ChampV N) :
    poids β U V = ∏ t : ZMod (N j), lec_pas β (couper j U V t) (lec_montants j U t) (couper j U V (t + 1)) := by
  unfold poids lec_pas
  rw [lec_action j U V]
  simp_rw [← Real.exp_add]
  rw [← Real.exp_sum]
  congr 1
  have h : ∑ t : ZMod (N j), actionT (couper j U V (t + 1)) = ∑ t : ZMod (N j), actionT (couper j U V t) :=
    Equiv.sum_comp (Equiv.addRight (1 : ZMod (N j))) fun t => actionT (couper j U V t)
  have e : ∀ t : ZMod (N j), β * (actionT (couper j U V t) + actionT (couper j U V (t + 1))) / 2
      + β * lec_entre (couper j U V t) (lec_montants j U t) (couper j U V (t + 1))
      = β / 2 * actionT (couper j U V t) + β / 2 * actionT (couper j U V (t + 1))
        + β * lec_entre (couper j U V t) (lec_montants j U t) (couper j U V (t + 1)) := fun t => by ring
  simp_rw [e]
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.mul_sum, h]
  ring

end Geometrie

/-! ## 3. La mesure de Haar du tore, hauteur par hauteur -/

section Mesure
variable {N : Fin (d + 1) → ℕ} (j : Fin (d + 1))

/-- Les variables d'une hauteur `t` : liens transverses, sites, liens de direction `j`. À chacune sa place dans le tore. -/
def lec_indice : ZMod (N j) × (((Lien fun i => N (j.succAbove i)) ⊕ (Site fun i => N (j.succAbove i))) ⊕ (Site fun i => N (j.succAbove i)))
    → Lien N ⊕ Site N
  | (t, .inl (.inl l)) => .inl (lec_site j t l.1, j.succAbove l.2)
  | (t, .inl (.inr y)) => .inr (lec_site j t y)
  | (t, .inr y) => .inl (lec_site j t y, j)

/-- Le site et sa hauteur se déterminent l'un l'autre. -/
theorem lec_site_inj {t t' : ZMod (N j)} {y y' : Site fun i => N (j.succAbove i)} : lec_site j t y = lec_site j t' y' ↔ t = t' ∧ y = y' :=
  Fin.insertNth_inj (α := fun i => ZMod (N i))

theorem lec_site_surj (x : Site N) : lec_site j (x j) (fun i => x (j.succAbove i)) = x :=
  Fin.insertNth_self_removeNth (α := fun i => ZMod (N i)) j x

/-- Chaque variable du tore est à une hauteur et une seule. -/
theorem lec_indice_bij : Function.Bijective (lec_indice (N := N) j) := by
  constructor
  · rintro ⟨t, (⟨y, m⟩ | y) | y⟩ ⟨t', (⟨y', m'⟩ | y') | y'⟩ h
    · simp only [lec_indice, Sum.inl.injEq, Prod.mk.injEq, lec_site_inj, Fin.succAbove_right_inj] at h
      obtain ⟨⟨rfl, rfl⟩, rfl⟩ := h
      rfl
    · simp only [lec_indice, reduceCtorEq] at h
    · simp only [lec_indice, Sum.inl.injEq, Prod.mk.injEq] at h
      exact absurd h.2 (Fin.succAbove_ne j m)
    · simp only [lec_indice, reduceCtorEq] at h
    · simp only [lec_indice, Sum.inr.injEq, lec_site_inj] at h
      obtain ⟨rfl, rfl⟩ := h
      rfl
    · simp only [lec_indice, reduceCtorEq] at h
    · simp only [lec_indice, Sum.inl.injEq, Prod.mk.injEq] at h
      exact absurd h.2.symm (Fin.succAbove_ne j m')
    · simp only [lec_indice, reduceCtorEq] at h
    · simp only [lec_indice, Sum.inl.injEq, Prod.mk.injEq, lec_site_inj] at h
      obtain ⟨⟨rfl, rfl⟩, -⟩ := h
      rfl
  · rintro (⟨x, μ⟩ | x)
    · rcases Fin.eq_self_or_eq_succAbove j μ with rfl | ⟨m, rfl⟩
      · exact ⟨(x μ, .inr fun i => x (μ.succAbove i)), by simp only [lec_indice, lec_site_surj]⟩
      · exact ⟨(x j, .inl (.inl (fun i => x (j.succAbove i), m))), by simp only [lec_indice, lec_site_surj]⟩
    · exact ⟨(x j, .inl (.inr fun i => x (j.succAbove i))), by simp only [lec_indice, lec_site_surj]⟩

/-- Tout le champ du tore, lu hauteur par hauteur : à la hauteur `t`, la tranche et les liens qui en montent. -/
def lec_lire (p : ChampU N × ChampV N) (t : ZMod (N j)) : (Tranche fun i => N (j.succAbove i)) × ChampV fun i => N (j.succAbove i) :=
  (couper j p.1 p.2 t, lec_montants j p.1 t)

/-- Mesure produit sur un produit d'indices : on peut intégrer hauteur par hauteur. -/
theorem lec_curry (ι κ : Type*) [Fintype ι] [Fintype κ] : MeasurePreserving (MeasurableEquiv.curry ι κ SU2)
    (Measure.pi fun _ => haar) (Measure.pi fun _ => Measure.pi fun _ => haar) := by
  refine ⟨MeasurableEquiv.measurable _, ?_⟩
  have h := Measure.infinitePi_map_curry (ι := ι) (κ := κ) (fun _ _ => haar)
  simpa only [Measure.infinitePi_eq_pi] using h

/-- La mesure d'une tranche est une probabilité. -/
theorem lec_probaT {M : Fin d → ℕ} [∀ i, NeZero (M i)] : IsProbabilityMeasure (mesT M) := by
  have := g8b_probaU (N := M)
  have := g8b_probaV (N := M)
  unfold mesT
  infer_instance

variable [∀ i, NeZero (N i)]

/-- **Bijection des liens** : la mesure de Haar du tore est le produit, sur les hauteurs, des mesures des tranches et des liens qui montent. -/
theorem lec_lire_mesure : MeasurePreserving (lec_lire (N := N) j) ((mesU N).prod (mesV N))
    (Measure.pi fun _ => (mesT fun i => N (j.succAbove i)).prod (mesV fun i => N (j.succAbove i))) := by
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  let e := Equiv.ofBijective _ (lec_indice_bij (N := N) j)
  have h1 : MeasurePreserving (MeasurableEquiv.sumPiEquivProdPi (fun _ : Lien N ⊕ Site N => SU2)).symm ((mesU N).prod (mesV N))
      (Measure.pi fun _ => haar) := measurePreserving_sumPiEquivProdPi_symm (fun _ => haar)
  have h2 : MeasurePreserving (MeasurableEquiv.piCongrLeft (fun _ => SU2) e).symm (Measure.pi fun _ => haar) (Measure.pi fun _ => haar) :=
    (measurePreserving_piCongrLeft (fun _ => haar) e).symm
  have h3 := lec_curry (ZMod (N j)) (((Lien fun i => N (j.succAbove i)) ⊕ (Site fun i => N (j.succAbove i))) ⊕ (Site fun i => N (j.succAbove i)))
  have h4 : MeasurePreserving (fun ω : ((Lien fun i => N (j.succAbove i)) ⊕ (Site fun i => N (j.succAbove i))) ⊕ (Site fun i => N (j.succAbove i)) → SU2 =>
      (((fun l => ω (.inl (.inl l)), fun y => ω (.inl (.inr y))), fun y => ω (.inr y)) :
        (Tranche fun i => N (j.succAbove i)) × ChampV fun i => N (j.succAbove i)))
      (Measure.pi fun _ => haar) ((mesT fun i => N (j.succAbove i)).prod (mesV fun i => N (j.succAbove i))) :=
    ((measurePreserving_sumPiEquivProdPi (X := fun _ => SU2) (fun _ => haar)).prod (MeasurePreserving.id _)).comp
      (measurePreserving_sumPiEquivProdPi (X := fun _ => SU2) (fun _ => haar))
  exact (measurePreserving_pi _ _ fun _ => h4).comp (h3.comp (h2.comp h1))

end Mesure

/-! ## 4. Le noyau (4.1), et le tore comme cycle de tranches -/

section Noyau
variable {M : Fin d → ℕ} [∀ i, NeZero (M i)]

/-- La partie réelle est continue sur SU(2). -/
theorem lec_re_continue : Continuous fun u : SU2 => (u : HH).re :=
  Quaternion.continuous_re.comp continuous_subtype_val

/-- L'action d'une tranche est continue. -/
theorem lec_actionT_continue : Continuous fun X : Tranche M => actionT X := by
  unfold actionT actionU actionV plaquette
  refine Continuous.add ?_ ?_
  · refine continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun μ _ => continuous_finsetSum _ fun ν _ => ?_
    split_ifs
    · exact lec_re_continue.comp (by fun_prop)
    · exact continuous_const
  · exact continuous_finsetSum _ fun l _ => lec_re_continue.comp (by fun_prop)

/-- Le terme entre deux tranches est continu. -/
theorem lec_entre_continu : Continuous fun q : (Tranche M × Tranche M) × ChampV M => lec_entre q.1.1 q.2 q.1.2 := by
  unfold lec_entre
  exact (continuous_finsetSum _ fun l _ => lec_re_continue.comp (by fun_prop)).add
    (continuous_finsetSum _ fun y _ => lec_re_continue.comp (by fun_prop))

/-- Le poids d'un pas est continu. -/
theorem lec_pas_continu (β : ℝ) : Continuous fun q : (Tranche M × Tranche M) × ChampV M => lec_pas β q.1.1 q.2 q.1.2 := by
  have h1 : Continuous fun q : (Tranche M × Tranche M) × ChampV M => actionT q.1.1 := lec_actionT_continue.comp (continuous_fst.comp continuous_fst)
  have h2 : Continuous fun q : (Tranche M × Tranche M) × ChampV M => actionT q.1.2 := lec_actionT_continue.comp (continuous_snd.comp continuous_fst)
  unfold lec_pas
  exact (Real.continuous_exp.comp ((continuous_const.mul (h1.add h2)).div_const _)).mul
    (Real.continuous_exp.comp (continuous_const.mul lec_entre_continu))

/-- Le noyau (4.1) est l'intégrale du poids d'un pas sur les liens qui montent. -/
theorem lec_noyauT (β : ℝ) (X X' : Tranche M) : noyauT β X X' = ∫ h, lec_pas β X h X' ∂mesV M := by
  unfold noyauT lec_pas
  rw [integral_const_mul]
  rfl

/-- Le noyau (4.1) est continu. -/
theorem lec_noyauT_continu (β : ℝ) : Continuous fun p : Tranche M × Tranche M => noyauT β p.1 p.2 := by
  have := g8b_probaV (N := M)
  simp_rw [lec_noyauT]
  exact lec_partielle (f := fun (p : Tranche M × Tranche M) h => lec_pas β p.1 h p.2) (lec_pas_continu β)

end Noyau

section Assemblage

/-- Un produit le long d'un cycle de points `(X t, h t)` est continu. -/
theorem lec_cycle_continu {Y H : Type*} [TopologicalSpace Y] [TopologicalSpace H] (n : ℕ) [NeZero n]
    {r : Y → H → Y → ℝ} (hr : Continuous fun q : (Y × Y) × H => r q.1.1 q.2 q.1.2) {F G : Y → ℝ} (hF : Continuous F) (hG : Continuous G) (s : ZMod n) :
    Continuous fun q : (ZMod n → Y) × (ZMod n → H) => F (q.1 0) * G (q.1 s) * ∏ t, r (q.1 t) (q.2 t) (q.1 (t + 1)) := by
  have h1 : ∀ t : ZMod n, Continuous fun q : (ZMod n → Y) × (ZMod n → H) => q.1 t := fun t => (continuous_apply t).comp continuous_fst
  have h2 : ∀ t : ZMod n, Continuous fun q : (ZMod n → Y) × (ZMod n → H) => q.2 t := fun t => (continuous_apply t).comp continuous_snd
  exact ((hF.comp (h1 0)).mul (hG.comp (h1 s))).mul
    (continuous_finsetProd _ fun t _ => hr.comp (((h1 t).prodMk (h1 (t + 1))).prodMk (h2 t)))

/-- **Fubini sur un cycle.** Un champ `(u, v)` se lit comme `n` points `X t` et `n` variables indépendantes `h t`, `h t` ne paraissant qu'entre `X t`
et `X (t + 1)` : on intègre d'abord les `h t`. -/
theorem lec_liens_caches {Y H A B : Type*} [TopologicalSpace Y] [CompactSpace Y] [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y]
    [TopologicalSpace H] [CompactSpace H] [SecondCountableTopology H] [MeasurableSpace H] [BorelSpace H] [MeasurableSpace A] [MeasurableSpace B]
    {μ : Measure Y} [IsProbabilityMeasure μ] {ν : Measure H} [IsProbabilityMeasure ν] {P : Measure A} [SFinite P] {Q : Measure B} [SFinite Q]
    {n : ℕ} [NeZero n] {L : A × B → ZMod n → Y × H} (hL : MeasurePreserving L (P.prod Q) (Measure.pi fun _ => μ.prod ν))
    {r : Y → H → Y → ℝ} (hr : Continuous fun q : (Y × Y) × H => r q.1.1 q.2 q.1.2) {F G : Y → ℝ} (hF : Continuous F) (hG : Continuous G) (s : ZMod n) :
    ∫ u, ∫ v, F (L (u, v) 0).1 * G (L (u, v) s).1 * ∏ t, r (L (u, v) t).1 (L (u, v) t).2 (L (u, v) (t + 1)).1 ∂Q ∂P
      = ∫ X : ZMod n → Y, F (X 0) * G (X s) * ∏ t, ∫ h, r (X t) h (X (t + 1)) ∂ν ∂Measure.pi fun _ => μ := by
  let Ψ : (ZMod n → Y) × (ZMod n → H) → ℝ := fun q => F (q.1 0) * G (q.1 s) * ∏ t, r (q.1 t) (q.2 t) (q.1 (t + 1))
  have hΨ : Continuous Ψ := lec_cycle_continu n hr hF hG s
  have hM := (measurePreserving_arrowProdEquivProdArrow Y H (ZMod n) (fun _ => μ) (fun _ => ν)).comp hL
  have h1 : ∫ p, Ψ (((MeasurableEquiv.arrowProdEquivProdArrow Y H (ZMod n)) ∘ L) p) ∂P.prod Q
      = ∫ q, Ψ q ∂(Measure.pi fun _ => μ).prod (Measure.pi fun _ => ν) := by
    rw [← hM.map_eq, integral_map hM.measurable.aemeasurable hΨ.aestronglyMeasurable]
  refine (integral_prod _ (hM.integrable_comp_of_integrable (lec_integrable hΨ))).symm.trans (h1.trans ?_)
  refine (integral_prod _ (lec_integrable hΨ)).trans (integral_congr_ae (ae_of_all _ fun X => ?_))
  dsimp only [Ψ]
  rw [integral_const_mul, integral_fintype_prod_eq_prod (fun (t : ZMod n) h => r (X t) h (X (t + 1)))]

variable {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (j : Fin (d + 1))

/-- **Le tore est un cycle de tranches** : on intègre d'abord les liens de direction `j`, qui donnent un noyau (4.1) entre deux hauteurs voisines. -/
theorem lec_ensemble (β : ℝ) {F G : Tranche (fun i => N (j.succAbove i)) → ℝ} (hF : Continuous F) (hG : Continuous G) (s : ZMod (N j)) :
    ∫ U, ∫ V, F (couper j U V 0) * G (couper j U V s) * poids β U V ∂mesV N ∂mesU N
      = ∫ X : ZMod (N j) → Tranche fun i => N (j.succAbove i), F (X 0) * G (X s) * ∏ t, noyauT β (X t) (X (t + 1)) ∂Measure.pi fun _ => mesT _ := by
  have := g8b_probaU (N := N)
  have := g8b_sfiniV (N := N)
  have := g8b_probaV (N := fun i => N (j.succAbove i))
  have := lec_probaT (M := fun i => N (j.succAbove i))
  have h := lec_liens_caches (lec_lire_mesure (N := N) j) (lec_pas_continu β) hF hG s
  simp_rw [← lec_noyauT] at h
  rw [← h]
  refine integral_congr_ae (ae_of_all _ fun U => integral_congr_ae (ae_of_all _ fun V => ?_))
  dsimp only
  rw [lec_poids j β U V]
  rfl

end Assemblage

/-- **Lecture du tore par tranches** le long de l'axe `j`. Bijection des liens et des plaquettes, puis Fubini. -/
theorem lecture_tore {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (j : Fin (d + 1)) (hN : ∀ i, 2 ≤ N i) (β : ℝ)
    {F G : Tranche (fun i => N (j.succAbove i)) → ℝ} (hF : Continuous F) (hG : Continuous G) {t : ℕ} (ht : 1 ≤ t) (htn : t < N j) :
    ∫ U, ∫ V, F (couper j U V 0) * G (couper j U V (t : ZMod (N j))) * poids β U V ∂mesV N ∂mesU N
      = ∫ X, ∫ Y, F X * itere (mesT _) (noyauT β) (t - 1) X Y * G Y * itere (mesT _) (noyauT β) (N j - t - 1) Y X ∂mesT _ ∂mesT _ := by
  have _ := hN -- ne sert pas : la lecture vaut pour tous les côtés
  have := lec_probaT (M := fun i => N (j.succAbove i))
  rw [lec_ensemble j β hF hG]
  exact lec_cycle_deux (lec_noyauT_continu β) hF hG (N j) ht htn

/-- La fonction de partition, lue de la même façon. -/
theorem lecture_Z {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (j : Fin (d + 1)) (hN : ∀ i, 2 ≤ N i) (β : ℝ) :
    Z N β = ∫ X, itere (mesT _) (noyauT β) (N j - 1) X X ∂mesT (fun i => N (j.succAbove i)) := by
  have _ := hN -- ne sert pas : la lecture vaut pour tous les côtés
  have := lec_probaT (M := fun i => N (j.succAbove i))
  have h := lec_ensemble (N := N) j β (F := fun _ => 1) (G := fun _ => 1) continuous_const continuous_const 0
  simp only [one_mul] at h
  exact h.trans (lec_cycle_trace (lec_noyauT_continu β) (N j))

end Ecran
