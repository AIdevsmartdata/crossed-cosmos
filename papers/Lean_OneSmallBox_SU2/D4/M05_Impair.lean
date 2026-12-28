/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M04_Entiers

namespace D4

-- ==== Part Impair ====
section Module_Impair

/- ATTRIBUTION: auxiliary lemmas copied from the part "bounded kernels, iterates and cyclic integrals" above, with the prefix `impair_`. They follow
lemmas of `MassGap/KernelPower.lean` and `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified: `impair_iter_add_aux` after `iter_add`,
`impair_conv_assoc_aux` after `conv_assoc`, `impair_iter_symm_aux` after `iter_symm`, `impair_abs_prod_borne_aux` after `abs_prod_le`,
`impair_pi_split_fubini_aux` after `integral_cons`, `impair_chemin` after `chain`, `impair_cyc_succ_aux` after `cyc_succ`. -/

noncomputable section
namespace ChaineHaar.Noyau
open MeasureTheory
open scoped BigOperators
variable {X : Type*} [MeasurableSpace X]

private theorem impair_paire_mes {Y : Type*} [MeasurableSpace Y]
    {k : X → X → ℝ} (hk : Borne k) {f g : Y → X}
    (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun w => k (f w) (g w)) := by
  exact hk.mes.comp (hf.prodMk hg)

private theorem impair_borne_positive {k : X → X → ℝ} (hk : Borne k) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |k x y| ≤ C := by
  obtain ⟨C, hC⟩ := hk.borne
  exact ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩

private theorem impair_integrable_borne_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsFiniteMeasure ν] {f : Y → ℝ}
    (hf : Measurable f) (C : ℝ) (hC : ∀ y, |f y| ≤ C) :
    Integrable f ν := by
  refine (integrable_const C).mono' hf.aestronglyMeasurable ?_
  exact Filter.Eventually.of_forall fun y => by
    simpa only [Real.norm_eq_abs] using hC y

private theorem impair_integral_const_prob_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsProbabilityMeasure ν] (c : ℝ) :
    (∫ _ : Y, c ∂ν) = c := by
  simp [integral_const, Measure.real, measure_univ]

private theorem impair_conv_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a c : X → X → ℝ} (ha : Borne a) (hc : Borne c) :
    Borne (conv μ a c) := by
  constructor
  · have hm : Measurable
        (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (impair_paire_mes ha (measurable_fst.comp measurable_fst) measurable_snd).mul
        (impair_paire_mes hc measurable_snd (measurable_snd.comp measurable_fst))
    have hsm : StronglyMeasurable
        (fun p : X × X => ∫ y, a p.1 y * c y p.2 ∂μ) := by
      exact hm.stronglyMeasurable.integral_prod_right'
    exact hsm.measurable
  · obtain ⟨A, hA₀, hA⟩ := impair_borne_positive ha
    obtain ⟨C, _, hC⟩ := impair_borne_positive hc
    refine ⟨A * C, fun x z => ?_⟩
    have hle : ∀ y, ‖a x y * c y z‖ ≤ A * C := by
      intro y
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (hA x y) (hC y z) (abs_nonneg _) hA₀
    rw [conv, ← Real.norm_eq_abs]
    calc
      _ ≤ ∫ _ : X, A * C ∂μ :=
        norm_integral_le_of_norm_le (integrable_const _)
          (Filter.Eventually.of_forall hle)
      _ = A * C := impair_integral_const_prob_aux μ (A * C)

private theorem impair_iter_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i : ℕ) :
    Borne (iter μ k i) := by
  induction i with
  | zero => exact hk
  | succ i ih => exact impair_conv_borne_aux μ hk ih

private theorem impair_conv_assoc_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a b c : X → X → ℝ} (ha : Borne a) (hb : Borne b) (hc : Borne c) :
    conv μ (conv μ a b) c = conv μ a (conv μ b c) := by
  funext x z
  obtain ⟨A, hA₀, hA⟩ := impair_borne_positive ha
  obtain ⟨B, hB₀, hB⟩ := impair_borne_positive hb
  obtain ⟨C, _, hC⟩ := impair_borne_positive hc
  have hm : Measurable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z) :=
    ((impair_paire_mes ha measurable_const measurable_snd).mul
      (impair_paire_mes hb measurable_snd measurable_fst)).mul
        (impair_paire_mes hc measurable_fst measurable_const)
  have hi : Integrable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z)
      (μ.prod μ) := by
    apply impair_integrable_borne_aux (μ.prod μ) hm (A * B * C)
    intro p
    simp only [abs_mul]
    exact mul_le_mul (mul_le_mul (hA x p.2) (hB p.2 p.1) (abs_nonneg _) hA₀)
      (hC p.1 z) (abs_nonneg _) (mul_nonneg hA₀ hB₀)
  change (∫ y, (∫ t, a x t * b t y ∂μ) * c y z ∂μ) =
    ∫ t, a x t * (∫ y, b t y * c y z ∂μ) ∂μ
  calc
    _ = ∫ y, ∫ t, (a x t * b t y) * c y z ∂μ ∂μ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall fun y => ?_
      change (∫ t, a x t * b t y ∂μ) * c y z =
        ∫ t, (a x t * b t y) * c y z ∂μ
      rw [integral_mul_const]
    _ = ∫ t, ∫ y, (a x t * b t y) * c y z ∂μ ∂μ := by
      exact integral_integral_swap hi
    _ = _ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall fun t => ?_
      change (∫ y, (a x t * b t y) * c y z ∂μ) =
        a x t * (∫ y, b t y * c y z ∂μ)
      simp only [mul_assoc, integral_const_mul]

private theorem impair_iter_add_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i l : ℕ) :
    iter μ k (i + l + 1) = conv μ (iter μ k i) (iter μ k l) := by
  induction i with
  | zero => simp only [Nat.zero_add, iter]
  | succ i ih =>
    have hn : i.succ + l + 1 = (i + l + 1) + 1 := by omega
    rw [hn]
    change conv μ k (iter μ k (i + l + 1)) =
      conv μ (conv μ k (iter μ k i)) (iter μ k l)
    rw [ih]
    exact (impair_conv_assoc_aux μ hk (impair_iter_borne_aux μ hk i) (impair_iter_borne_aux μ hk l)).symm

private theorem impair_iter_symm_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i : ℕ) :
    ∀ x z, iter μ k i x z = iter μ k i z x := by
  induction i with
  | zero => exact hsym
  | succ i ih =>
    intro x z
    have he : iter μ k (i + 1) = conv μ (iter μ k i) k := by
      simpa only [Nat.add_zero, iter] using (impair_iter_add_aux μ hk i 0)
    change (∫ y, k x y * iter μ k i y z ∂μ) = iter μ k (i + 1) z x
    rw [he]
    change (∫ y, k x y * iter μ k i y z ∂μ) =
      ∫ y, iter μ k i z y * k y x ∂μ
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    change k x y * iter μ k i y z = iter μ k i z y * k y x
    rw [hsym x y, ih y z]
    exact mul_comm _ _

private theorem impair_mes_prod_aux {Y ι : Type*} [MeasurableSpace Y] [Fintype ι]
    {f : ι → Y → ℝ} (hf : ∀ i, Measurable (f i)) :
    Measurable (fun y => ∏ i, f i y) := by
  classical
  have h (s : Finset ι) : Measurable (fun y => ∏ i ∈ s, f i y) := by
    induction s using Finset.induction_on with
    | empty => simpa only [Finset.prod_empty] using
        (measurable_const : Measurable (fun _ : Y => (1 : ℝ)))
    | @insert i s hi ih =>
      have he : (fun y : Y => ∏ j ∈ insert i s, f j y) =
          f i * (fun y : Y => ∏ j ∈ s, f j y) := by
        funext y
        change (∏ j ∈ insert i s, f j y) = f i y * (∏ j ∈ s, f j y)
        exact Finset.prod_insert hi
      rw [he]
      exact (hf i).mul ih
  exact h Finset.univ

private theorem impair_abs_prod_borne_aux {ι : Type*} [Fintype ι]
    (f : ι → ℝ) (C : ℝ) (hC : ∀ i, |f i| ≤ C) :
    |∏ i, f i| ≤ C ^ Fintype.card ι := by
  classical
  have h (s : Finset ι) : |∏ i ∈ s, f i| ≤ ∏ _i ∈ s, C := by
    induction s using Finset.induction_on with
    | empty => simp
    | @insert i s hi ih =>
      simp only [Finset.prod_insert hi, abs_mul]
      exact mul_le_mul (hC i) ih (abs_nonneg _) ((abs_nonneg _).trans (hC i))
  simpa only [Finset.prod_const, Finset.card_univ] using h Finset.univ

private def impair_ajout_g {m : ℕ} (x : X) (V : Fin m → X) : Fin (m + 1) → X :=
  @Fin.cons m (fun _ : Fin (m + 1) => X) x V

private def impair_ajout_d {m : ℕ} (V : Fin m → X) (z : X) : Fin (m + 1) → X :=
  @Fin.snoc m (fun _ : Fin (m + 1) => X) V z

omit [MeasurableSpace X] in
private theorem impair_ajout_g_zero_aux {m : ℕ} (x : X) (V : Fin m → X) :
    impair_ajout_g x V 0 = x := by
  simp only [impair_ajout_g, Fin.cons_zero]

omit [MeasurableSpace X] in
private theorem impair_ajout_g_succ_aux {m : ℕ} (x : X) (V : Fin m → X) (i : Fin m) :
    impair_ajout_g x V i.succ = V i := by
  simp only [impair_ajout_g, Fin.cons_succ]

omit [MeasurableSpace X] in
private theorem impair_ajout_d_last_aux {m : ℕ} (V : Fin m → X) (z : X) :
    impair_ajout_d V z (Fin.last m) = z := by
  simp only [impair_ajout_d, Fin.snoc_last]

omit [MeasurableSpace X] in
private theorem impair_ajout_d_cast_aux {m : ℕ} (V : Fin m → X) (z : X) (i : Fin m) :
    impair_ajout_d V z i.castSucc = V i := by
  simp only [impair_ajout_d, Fin.snoc_castSucc]

private theorem impair_pi_split_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} (F : (Fin (m + 1) → X) → ℝ) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ p : X × (Fin m → X), F (impair_ajout_g p.1 p.2)
        ∂(μ.prod (Measure.pi fun _ => μ)) := by
  let G : X × (Fin m → X) → ℝ := fun p => F (impair_ajout_g p.1 p.2)
  have hp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) =
    ∫ p, G p ∂(μ.prod (Measure.pi fun _ => μ))
  rw [← hp.integral_comp' G]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun W => ?_
  change F W = F (impair_ajout_g (W 0) (fun i => W ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg F
  funext i
  refine Fin.cases ?_ (fun t => ?_) i
  · simp only [impair_ajout_g_zero_aux]
  · simp [impair_ajout_g_succ_aux]

private theorem impair_pi_split_fubini_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} {F : (Fin (m + 1) → X) → ℝ} (hF : Measurable F)
    (C : ℝ) (hC : ∀ W, |F W| ≤ C) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ x, ∫ V : Fin m → X, F (impair_ajout_g x V) ∂(Measure.pi fun _ => μ) ∂μ := by
  have hm : Measurable (fun p : X × (Fin m → X) => impair_ajout_g p.1 p.2) := by
    apply measurable_pi_lambda
    intro i
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [impair_ajout_g_zero_aux] using
        (measurable_fst : Measurable (fun p : X × (Fin m → X) => p.1))
    · simp only [impair_ajout_g_succ_aux]
      exact (measurable_pi_apply t).comp measurable_snd
  have hi : Integrable (fun p : X × (Fin m → X) => F (impair_ajout_g p.1 p.2))
      (μ.prod (Measure.pi fun _ => μ)) :=
    impair_integrable_borne_aux _ (hF.comp hm) C (fun p => hC (impair_ajout_g p.1 p.2))
  rw [impair_pi_split_aux μ F]
  exact integral_prod _ hi

private def impair_chemin (k : X → X → ℝ) (x z : X) {m : ℕ} (V : Fin m → X) : ℝ :=
  ∏ t : Fin (m + 1), k (impair_ajout_g x V t) (impair_ajout_d V z t)

private theorem impair_chemin_mes_aux {k : X → X → ℝ} (hk : Borne k)
    (x z : X) (m : ℕ) : Measurable (impair_chemin k x z : (Fin m → X) → ℝ) := by
  have h₁ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => impair_ajout_g x V i) := by
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [impair_ajout_g_zero_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => x))
    · simpa only [impair_ajout_g_succ_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  have h₂ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => impair_ajout_d V z i) := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · simpa only [impair_ajout_d_last_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => z))
    · simpa only [impair_ajout_d_cast_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  unfold impair_chemin
  exact impair_mes_prod_aux (fun i => impair_paire_mes hk (h₁ i) (h₂ i))

omit [MeasurableSpace X] in
private theorem impair_chemin_cons_aux (k : X → X → ℝ) (x y z : X)
    {m : ℕ} (V : Fin m → X) :
    impair_chemin k x z (impair_ajout_g y V) = k x y * impair_chemin k y z V := by
  have hzero : impair_ajout_d (impair_ajout_g y V) z (0 : Fin (m + 2)) = y := by
    have h : (0 : Fin (m + 1)).castSucc = (0 : Fin (m + 2)) := by
      apply Fin.ext
      simp
    rw [← h, impair_ajout_d_cast_aux, impair_ajout_g_zero_aux]
  have htail (i : Fin (m + 1)) :
      impair_ajout_d (impair_ajout_g y V) z i.succ = impair_ajout_d V z i := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · have h : (Fin.last m).succ = Fin.last (m + 1) := by
        apply Fin.ext
        rfl
      simp only [h, impair_ajout_d_last_aux]
    · have h : t.castSucc.succ = t.succ.castSucc := by
        apply Fin.ext
        rfl
      simp only [h, impair_ajout_d_cast_aux, impair_ajout_g_succ_aux]
  change
    (∏ t : Fin (m + 2), k (impair_ajout_g x (impair_ajout_g y V) t) (impair_ajout_d (impair_ajout_g y V) z t)) =
      k x y * (∏ t : Fin (m + 1), k (impair_ajout_g y V t) (impair_ajout_d V z t))
  rw [Fin.prod_univ_succ]
  simp only [impair_ajout_g_zero_aux, hzero, impair_ajout_g_succ_aux, htail]

private theorem impair_chemin_integral_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) (x z : X) :
    (∫ V : Fin m → X, impair_chemin k x z V ∂(Measure.pi fun _ => μ)) = iter μ k m x z := by
  induction m generalizing x z with
  | zero =>
    have h (V : Fin 0 → X) : impair_chemin k x z V = k x z := by
      unfold impair_chemin
      rw [Fin.prod_univ_one, impair_ajout_g_zero_aux]
      have h0 : (0 : Fin 1) = Fin.last 0 := rfl
      rw [h0, impair_ajout_d_last_aux]
    simp only [h, iter, impair_integral_const_prob_aux]
  | succ m ih =>
    obtain ⟨C, hC⟩ := hk.borne
    have hb (W : Fin (m + 1) → X) :
        |impair_chemin k x z W| ≤ C ^ Fintype.card (Fin (m + 2)) :=
      impair_abs_prod_borne_aux (fun t : Fin (m + 2) => k (impair_ajout_g x W t) (impair_ajout_d W z t))
        C (fun t => hC (impair_ajout_g x W t) (impair_ajout_d W z t))
    rw [impair_pi_split_fubini_aux μ (impair_chemin_mes_aux hk x z (m + 1)) _ hb]
    change (∫ y, ∫ V : Fin m → X, impair_chemin k x z (impair_ajout_g y V)
      ∂(Measure.pi fun _ => μ) ∂μ) = ∫ y, k x y * iter μ k m y z ∂μ
    simp only [impair_chemin_cons_aux, integral_const_mul, ih]

private theorem impair_rotation_last_aux (m : ℕ) :
    finRotate (m + 1) (Fin.last m) = 0 := by
  simp

private theorem impair_rotation_cast_aux {m : ℕ} (i : Fin m) :
    finRotate (m + 1) i.castSucc = i.succ := by
  simp

omit [MeasurableSpace X] in
private theorem impair_cycle_cons_aux (k : X → X → ℝ) (x : X) {m : ℕ} (V : Fin m → X) :
    (∏ t : Fin (m + 1), k (impair_ajout_g x V t) (impair_ajout_g x V (finRotate (m + 1) t))) =
      impair_chemin k x x V := by
  unfold impair_chemin
  apply Finset.prod_congr rfl
  intro i _
  apply congrArg (k (impair_ajout_g x V i))
  refine Fin.lastCases ?_ (fun t => ?_) i
  · simp only [impair_rotation_last_aux, impair_ajout_g_zero_aux, impair_ajout_d_last_aux]
  · simp only [impair_rotation_cast_aux, impair_ajout_g_succ_aux, impair_ajout_d_cast_aux]

private theorem impair_cyc_succ_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) :
    cyc μ k (m + 1) = ∫ x, iter μ k m x x ∂μ := by
  let F : (Fin (m + 1) → X) → ℝ :=
    fun W => ∏ t, k (W t) (W (finRotate (m + 1) t))
  have hm : Measurable F :=
    impair_mes_prod_aux (fun t =>
      impair_paire_mes hk (measurable_pi_apply t) (measurable_pi_apply (finRotate (m + 1) t)))
  obtain ⟨C, hC⟩ := hk.borne
  have hb (W : Fin (m + 1) → X) : |F W| ≤ C ^ Fintype.card (Fin (m + 1)) :=
    impair_abs_prod_borne_aux _ C (fun t => hC (W t) (W (finRotate (m + 1) t)))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) = _
  rw [impair_pi_split_fubini_aux μ hm _ hb]
  simp only [F, impair_cycle_cons_aux, impair_chemin_integral_aux μ hk]

/-- Ouverture d'un cycle sur une seule variable, y compris au temps impair. -/
theorem cyc_succ_diag (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (m : ℕ) :
    cyc μ k (m+1) = ∫ x, iter μ k m x x ∂μ :=
  impair_cyc_succ_aux μ hk m

/-- Deux arcs de longueurs i+1 et l+1. La symétrie retourne le deuxième arc. -/
theorem cyc_deux_arcs (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i l : ℕ) :
    cyc μ k (i+l+2) =
      ∫ x, ∫ y, iter μ k i x y * iter μ k l x y ∂μ ∂μ := by
  rw [show i+l+2 = i+l+1+1 by omega, impair_cyc_succ_aux μ hk,
    impair_iter_add_aux μ hk]
  unfold conv
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun x => ?_
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun y => ?_
  change iter μ k i x y * iter μ k l y x = iter μ k i x y * iter μ k l x y
  rw [impair_iter_symm_aux μ hk hsym l y x]

/-- Le cycle impair est le produit scalaire de deux noyaux successifs. -/
theorem cyc_impair {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2*j+1) =
      ∫ y, ∫ x, iter μ k (j-1) x y * iter μ k j x y ∂μ ∂μ := by
  rw [show 2*j+1 = j-1+j+2 by omega, cyc_deux_arcs μ hk hsym]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun y => ?_
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun x => ?_
  change iter μ k (j-1) y x * iter μ k j y x = iter μ k (j-1) x y * iter μ k j x y
  rw [impair_iter_symm_aux μ hk hsym (j-1) y x,impair_iter_symm_aux μ hk hsym j y x]

/-- Cauchy sur la mesure produit, applicable aussi à un noyau résiduel signé. -/
theorem noyaux_cauchy (μ : Measure X) [IsProbabilityMeasure μ] {a b : X → X → ℝ}
    (ha : Borne a) (hb : Borne b) :
    (∫ x, ∫ y, a x y * b x y ∂μ ∂μ)^2 ≤ hs μ a * hs μ b := by
  let f : X × X → ℝ := Function.uncurry a
  let g : X × X → ℝ := Function.uncurry b
  have hf : Measurable f := ha.mes
  have hg : Measurable g := hb.mes
  obtain ⟨A,hA,hfa⟩ := impair_borne_positive ha
  obtain ⟨B,_,hgb⟩ := impair_borne_positive hb
  have hf2 : Integrable (fun p => f p ^ 2) (μ.prod μ) := by
    refine impair_integrable_borne_aux _ (hf.pow_const 2) (A^2) ?_
    intro p
    rw [abs_pow]
    exact pow_le_pow_left₀ (abs_nonneg _) (hfa p.1 p.2) 2
  have hg2 : Integrable (fun p => g p ^ 2) (μ.prod μ) := by
    refine impair_integrable_borne_aux _ (hg.pow_const 2) (B^2) ?_
    intro p
    rw [abs_pow]
    exact pow_le_pow_left₀ (abs_nonneg _) (hgb p.1 p.2) 2
  have hfg : Integrable (fun p => f p * g p) (μ.prod μ) := by
    refine impair_integrable_borne_aux _ (hf.mul hg) (A*B) ?_
    intro p
    rw [abs_mul]
    exact mul_le_mul (hfa p.1 p.2) (hgb p.1 p.2) (abs_nonneg _) hA
  have h := MassGap.KernelPower.sq_integral_mul_le hf2 hg2 hfg
  rw [integral_prod (fun p => f p*g p) hfg, integral_prod (fun p => f p^2) hf2,
    integral_prod (fun p => g p^2) hg2] at h
  exact h

theorem cyc_impair_cauchy (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2*j+1)^2 ≤ cyc μ k (2*j) * cyc μ k (2*(j+1)) := by
  rw [show 2*j+1 = j-1+j+2 by omega,cyc_deux_arcs μ hk hsym,
    cyc_pair μ hk hsym j hj,cyc_pair μ hk hsym (j+1) (by omega),Nat.add_sub_cancel]
  exact noyaux_cauchy μ (impair_iter_borne_aux μ hk (j-1)) (impair_iter_borne_aux μ hk j)

theorem cyc_impair_moyenne (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2*j+1) ≤ (cyc μ k (2*j) + cyc μ k (2*(j+1))) / 2 := by
  have h := cyc_impair_cauchy μ hk hsym j hj
  have hp (i : ℕ) (hi : 1 ≤ i) : 0 ≤ cyc μ k (2*i) := by
    rw [cyc_pair μ hk hsym i hi,hs]
    exact integral_nonneg fun _ => integral_nonneg fun _ => sq_nonneg _
  apply le_of_pow_le_pow_left₀ (show (2:ℕ) ≠ 0 by decide)
    (div_nonneg (add_nonneg (hp j hj) (hp (j+1) (by omega))) (by norm_num))
  nlinarith only [h,sq_nonneg (cyc μ k (2*j)-cyc μ k (2*(j+1)))]

theorem cyc_impair_normalise (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    (lam : ℝ) (hlam : 0 < lam) (j : ℕ) (hj : 1 ≤ j) :
    (cyc μ k (2*j+1) / lam^(2*j+1))^2 ≤
      momentResiduel μ k lam j * momentResiduel μ k lam (j+1) := by
  have he : (lam^(2*j+1))^2 = lam^(2*j)*lam^(2*(j+1)) := by
    rw [← pow_mul, ← pow_add,show (2*j+1)*2 = 2*j+2*(j+1) by omega]
  have h := cyc_impair_cauchy μ hk hsym j hj
  rw [cyc_pair μ hk hsym j hj,cyc_pair μ hk hsym (j+1) (by omega)] at h
  rw [momentResiduel,momentResiduel,div_pow,div_mul_div_comm,he]
  exact div_le_div_of_nonneg_right h (by positivity)

end ChaineHaar.Noyau
end

end Module_Impair

-- ==== Part Residuel ====
section Module_Residuel

noncomputable section
namespace ChaineHaar.Noyau
open MeasureTheory
variable {X : Type*} [MeasurableSpace X]

theorem rem_borne_symm (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c) :
    let r := MassGap.KernelPower.rem k c φ
    Borne r ∧ ∀ x y, r x y = r y x := by
  obtain ⟨hm, ⟨B,hb⟩, -⟩ := he
  have hr := MassGap.KernelPower.Bdd.rem (bdd_of_borne hk) hm hb (c := c)
  dsimp only
  refine ⟨⟨hr.meas,hr.bdd⟩,?_⟩
  intro x y
  unfold MassGap.KernelPower.rem
  rw [hsym x y]
  ring

/-- La valeur propre est gardée avec son signe, pour toute durée positive. -/
theorem cyc_retrait (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c) (m : ℕ) :
    cyc μ k (m+1) = c^(m+1) + cyc μ (MassGap.KernelPower.rem k c φ) (m+1) := by
  let r := MassGap.KernelPower.rem k c φ
  have hr : Borne r := (rem_borne_symm μ hk hsym he).1
  obtain ⟨hm, ⟨B,hb⟩, hn, _, hφ, _⟩ := he
  have hpt (x : X) : iter μ k m x x = c^(m+1) * φ x ^ 2 + iter μ r m x x := by
    rw [iter_eq_kernelPower,iter_eq_kernelPower,MassGap.KernelPower.iter_decomp
      (bdd_of_borne hk) hsym hm hb hn hφ m]
    dsimp only [r]
    ring
  have hφ2 : Integrable (fun x => φ x ^ 2) μ := by
    refine MassGap.KernelPower.integrable_of_bdd (hm.pow_const 2) (C := B^2) ?_
    intro x
    rw [abs_pow]
    exact pow_le_pow_left₀ (abs_nonneg _) (hb x) 2
  have hrm := (bdd_of_borne hr).iter (μ := μ) m
  have hir : Integrable (fun x => iter μ r m x x) μ := by
    rw [iter_eq_kernelPower]
    obtain ⟨C,hC⟩ := hrm.bdd
    exact MassGap.KernelPower.integrable_of_bdd
      (hrm.meas.comp (measurable_id.prodMk measurable_id)) (fun x => hC x x)
  rw [cyc_succ_diag μ hk,cyc_succ_diag μ hr]
  simp_rw [hpt]
  rw [integral_add (hφ2.const_mul _) hir, integral_const_mul,hn,mul_one]

theorem cyc_pair_retrait (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2*j) = |c|^(2*j) *
      (1+momentResiduel μ (MassGap.KernelPower.rem k c φ) |c| j) := by
  let r := MassGap.KernelPower.rem k c φ
  have hrs : Borne r ∧ ∀ x y, r x y = r y x := rem_borne_symm μ hk hsym he
  have h := cyc_retrait μ hk hsym he (2*j-1)
  rw [show 2*j-1+1 = 2*j by omega,cyc_pair μ hrs.1 hrs.2 j hj] at h
  have hc : 0 < |c| := abs_pos.mpr he.2.2.2.1
  have ee : c^(2*j) = |c|^(2*j) := by rw [pow_mul,pow_mul,sq_abs]
  rw [h,ee,momentResiduel,mul_add,mul_one,mul_div_cancel₀ _ (pow_pos hc _).ne']

/-- Trois moments pairs du même résidu et cinquième moment avec son signe.
Cette représentation reste valide si la direction propre choisie est négative. -/
theorem raccord_cinq (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x)
    {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c) :
    let r := MassGap.KernelPower.rem k c φ
    let R := momentResiduel μ r |c|
    let V := cyc μ r 5 / |c|^5
    0 < |c| ∧ 0 ≤ R 2 ∧ 0 ≤ R 4 ∧ R 4 ≤ R 2 ∧ R 4 ≤ (R 2)^2 ∧
    V^2 ≤ R 2 * R 3 ∧ (R 3)^2 ≤ R 2 * R 4 ∧
    cyc μ k 4 = |c|^4 * (1+R 2) ∧ cyc μ k 8 = |c|^8 * (1+R 4) ∧
    cyc μ k 5 = c^5 + |c|^5*V := by
  let r := MassGap.KernelPower.rem k c φ
  let R := momentResiduel μ r |c|
  have hrs : Borne r ∧ ∀ x y, r x y = r y x := rem_borne_symm μ hk hsym he
  have hf := faitsPairs_of_estPropre_un μ hk hsym he
  have hl : 0 < |c| := hf.1
  have nn (j : ℕ) : 0 ≤ R j := by
    exact div_nonneg (integral_nonneg (fun _ => integral_nonneg (fun _ => sq_nonneg _)))
      (pow_nonneg hl.le _)
  have hz (j : ℕ) (hj : 1 ≤ j) : cyc μ k (2*j) = |c|^(2*j) * (1+R j) :=
    cyc_pair_retrait μ hk hsym he j hj
  have step (j : ℕ) (hj : 1 ≤ j) : R (j+1) ≤ R j := by
    have h : cyc μ k (2*(j+1)) ≤ |c|^2 * cyc μ k (2*j) := by
      rw [cyc_pair μ hk hsym (j+1) (by omega),cyc_pair μ hk hsym j hj]
      exact (hf.2 j hj).2.1
    rw [hz (j+1) (by omega), hz j hj, show 2*(j+1) = 2+2*j by omega, pow_add,
      ← mul_assoc] at h
    have h' := le_of_mul_le_mul_left h (show (0:ℝ) < |c|^2 * |c|^(2*j) by positivity)
    linarith
  dsimp only
  refine ⟨hl,nn 2, nn 4,(step 3 (by decide)).trans (step 2 (by decide)),
    momentResiduel_double_le μ hrs.1 |c| hl 2 (by decide),
    cyc_impair_normalise μ hrs.1 hrs.2 |c| hl 2 (by decide),
    momentResiduel_milieu μ hrs.1 hrs.2 |c| hl 2 4 3 (by decide) (by decide)
      (by decide) (by decide),hz 2 (by decide),hz 4 (by decide),?_⟩
  rw [mul_div_cancel₀ _ (pow_pos hl _).ne']
  exact cyc_retrait μ hk hsym he 4

/-- Le signe de la direction propre est imposé par la petite branche et la durée cinq. -/
theorem signe_cinq {c x u w v Z : ℝ}
    (hc : 0 < |c|) (hZ : 0 < Z) (hz : Z = c^5 + |c|^5*v)
    (hx : 0 ≤ x) (hx1 : x < 1) (hu : u ≤ x) (hv : v^2 ≤ x*w) (hw : w^2 ≤ x*u) :
    0 < c := by
  have ww : w ≤ x := le_of_pow_le_pow_left₀ (show (2:ℕ) ≠ 0 by decide) hx
    (by nlinarith only [hw,mul_le_mul_of_nonneg_left hu hx])
  have vv : v ≤ x := le_of_pow_le_pow_left₀ (show (2:ℕ) ≠ 0 by decide) hx
    (by nlinarith only [hv,mul_le_mul_of_nonneg_left ww hx])
  by_contra! h
  have hh : c^5 = -|c|^5 := by rw [abs_of_nonpos h]; ring
  rw [hh] at hz
  linarith only [hZ,hz,mul_lt_mul_of_pos_left (vv.trans_lt hx1) (pow_pos hc 5)]

end ChaineHaar.Noyau
end
end Module_Residuel

-- ==== Part Milieux ====
section Module_Milieux

noncomputable section
namespace ChaineHaar.Noyau
open MeasureTheory
open MassGap.KernelPower (Bdd integrable_mul_of_bdd)

variable {X : Type*} [MeasurableSpace X] {a b d r : X → X → ℝ}

private def gramCycles (μ : Measure X) (a b : X → X → ℝ) : ℝ :=
  ∫ p : X × X, a p.1 p.2 * b p.1 p.2 ∂(μ.prod μ)

private def combineCycles (t : ℝ) (a b : X → X → ℝ) (x y : X) : ℝ :=
  t*a x y + b x y

private theorem combineBdd (ha : Bdd a) (hb : Bdd b) (t : ℝ) :
    Bdd (combineCycles t a b) := by
  obtain ⟨A,hA⟩ := ha.bdd
  obtain ⟨B,hB⟩ := hb.bdd
  refine ⟨(measurable_const.mul ha.meas).add hb.meas, |t| * A+B, fun x y => ?_⟩
  apply (abs_add_le _ _).trans
  rw [abs_mul]
  exact add_le_add (mul_le_mul_of_nonneg_left (hA x y) (abs_nonneg _)) (hB x y)

private theorem gramSymm (μ : Measure X) (a b : X → X → ℝ) :
    gramCycles μ a b = gramCycles μ b a := by
  unfold gramCycles
  congr 1
  funext p
  exact mul_comm _ _

private theorem gramIntegrable (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Bdd a) (hb : Bdd b) :
    Integrable (fun p : X × X => a p.1 p.2 * b p.1 p.2) (μ.prod μ) := by
  obtain ⟨A,hA⟩ := ha.bdd
  obtain ⟨B,hB⟩ := hb.bdd
  exact integrable_mul_of_bdd ha.meas hb.meas
    (Cf := A) (Cg := B) (fun p => hA p.1 p.2) (fun p => hB p.1 p.2)

private theorem gramGauche (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Bdd a) (hb : Bdd b) (hd : Bdd d) (t : ℝ) :
    gramCycles μ (combineCycles t a b) d =
    t * gramCycles μ a d + gramCycles μ b d := by
  unfold gramCycles combineCycles
  simp_rw [add_mul,mul_assoc]
  rw [integral_add ((gramIntegrable μ ha hd).const_mul t) (gramIntegrable μ hb hd),
    integral_const_mul]

private theorem gramDroite (μ : Measure X) [IsProbabilityMeasure μ]
    (hd : Bdd d) (ha : Bdd a) (hb : Bdd b) (t : ℝ) :
    gramCycles μ d (combineCycles t a b) =
    t * gramCycles μ d a + gramCycles μ d b := by
  rw [gramSymm,gramGauche μ ha hb hd,gramSymm μ a d,gramSymm μ b d]

private theorem iterBddMilieu (μ : Measure X) [IsProbabilityMeasure μ]
    (hr : Borne r) (i : ℕ) : Bdd (iter μ r i) := by
  rw [iter_eq_kernelPower]
  exact (bdd_of_borne hr).iter i

private theorem gramIter (μ : Measure X) [IsProbabilityMeasure μ] (hr : Borne r)
    (hsym : ∀ x y, r x y = r y x) (i j : ℕ) :
    gramCycles μ (iter μ r i) (iter μ r j) = cyc μ r (i+j+2) := by
  rw [cyc_deux_arcs μ hr hsym,gramCycles,integral_prod _
    (gramIntegrable μ (iterBddMilieu μ hr i) (iterBddMilieu μ hr j))]

private theorem gramPos (μ : Measure X) [IsProbabilityMeasure μ]
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂μ) ∂μ)
    (ha : Bdd a) (hb : Bdd b) (he : ∀ x y, b x y = ∫ z, r x z * a z y ∂μ) :
    0 ≤ gramCycles μ a b := by
  obtain ⟨A,hA⟩ := ha.bdd
  rw [gramCycles,integral_prod_symm _ (gramIntegrable μ ha hb)]
  apply integral_nonneg
  intro y
  change 0 ≤ ∫ x, a x y * b x y ∂μ
  simp_rw [he]
  exact hpos (fun x => a x y) (ha.col y) ⟨A, fun x => hA x y⟩

private theorem combineConvolution (μ : Measure X) [IsProbabilityMeasure μ] (hr : Borne r)
    (i j : ℕ) (t : ℝ) (x y : X) :
    combineCycles t (iter μ r (i+1)) (iter μ r (j+1)) x y =
      ∫ z, r x z * combineCycles t (iter μ r i) (iter μ r j) z y ∂μ := by
  obtain ⟨C,hC⟩ := hr.borne
  have int (l : ℕ) : Integrable (fun z => r x z * iter μ r l z y) μ := by
    have hl := iterBddMilieu μ hr l
    obtain ⟨D,hD⟩ := hl.bdd
    exact integrable_mul_of_bdd ((bdd_of_borne hr).row x) (hl.col y)
      (hC x) (Cg := D) (fun z => hD z y)
  have f : (fun z => r x z * combineCycles t (iter μ r i) (iter μ r j) z y) =
      fun z => t * (r x z * iter μ r i z y) + r x z * iter μ r j z y := by
    funext z
    unfold combineCycles
    ring
  rw [f, integral_add ((int i).const_mul t) (int j),integral_const_mul]
  rfl

/-- Les deux extrémités sont impaires. La forme positive est appliquée
à chaque colonne avant d'intégrer le paramètre de cette colonne. -/
theorem cyc_milieu_impairs (μ : Measure X) [IsProbabilityMeasure μ]
    (hr : Borne r) (hsym : ∀ x y, r x y = r y x)
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂μ) ∂μ) (i j : ℕ) :
    cyc μ r (i+j+3)^2 ≤ cyc μ r (2*i+3) * cyc μ r (2*j+3) := by
  have h := iterBddMilieu μ hr
  have quad : ∀ t : ℝ, 0 ≤ cyc μ r (2*i+3) * (t*t) +
      (2*cyc μ r (i+j+3))*t + cyc μ r (2*j+3) := by
    intro t
    have g := gramPos μ hpos (combineBdd (h i) (h j) t)
      (combineBdd (h (i+1)) (h (j+1)) t) (combineConvolution μ hr i j t)
    rw [gramGauche μ (h i) (h j) (combineBdd (h (i+1)) (h (j+1)) t),
      gramDroite μ (h i) (h (i+1)) (h (j+1)),gramDroite μ (h j) (h (i+1)) (h (j+1)),
      gramIter μ hr hsym,gramIter μ hr hsym,gramIter μ hr hsym,gramIter μ hr hsym,
      show i+(i+1)+2=2*i+3 by omega,show j+(j+1)+2=2*j+3 by omega,
      show i+(j+1)+2=i+j+3 by omega,show j+(i+1)+2=i+j+3 by omega] at g
    linarith only [g]
  have e := discrim_le_zero quad
  unfold discrim at e
  nlinarith only [e]

/-- Les deux extrémités sont paires. Cauchy suffit pour tout noyau symétrique. -/
theorem cyc_milieu_pairs (μ : Measure X) [IsProbabilityMeasure μ]
    (hr : Borne r) (hsym : ∀ x y, r x y = r y x) (i j : ℕ) :
    cyc μ r (i+j+2)^2 ≤ cyc μ r (2*i+2)*cyc μ r (2*j+2) := by
  have hi := iterBddMilieu μ hr i
  have hj := iterBddMilieu μ hr j
  rw [cyc_deux_arcs μ hr hsym,show 2*i+2=2*(i+1) by omega,show 2*j+2=2*(j+1) by omega,
    cyc_pair μ hr hsym (i+1) (by omega),cyc_pair μ hr hsym (j+1) (by omega),
    Nat.add_sub_cancel,Nat.add_sub_cancel]
  exact noyaux_cauchy μ ⟨hi.meas,hi.bdd⟩ ⟨hj.meas,hj.bdd⟩

theorem cyc_nonneg_psd (μ : Measure X) [IsProbabilityMeasure μ]
    (hr : Borne r) (hsym : ∀ x y, r x y = r y x)
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂μ) ∂μ)
    (i : ℕ) (hi : 2 ≤ i) :
    0 ≤ cyc μ r i := by
  by_cases e : i%2 = 0
  · rw [show i = 2*(i/2) by omega,cyc_pair μ hr hsym (i/2) (by omega),hs]
    exact integral_nonneg (fun _ => integral_nonneg (fun _ => sq_nonneg _))
  · let j := i/2-1
    have he : i = j+(j+1)+2 := by dsimp [j]; omega
    rw [he, ← gramIter μ hr hsym]
    apply gramPos μ hpos (iterBddMilieu μ hr j) (iterBddMilieu μ hr (j+1))
    intro x y
    rfl

theorem cyc_milieu (μ : Measure X) [IsProbabilityMeasure μ]
    (hr : Borne r) (hsym : ∀ x y, r x y = r y x)
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂μ) ∂μ)
    (i j k : ℕ) (hi : 2 ≤ i) (hj : 2 ≤ j) (hk : 2 ≤ k) (hij : i+j=2*k) :
    cyc μ r k ^2 ≤ cyc μ r i * cyc μ r j := by
  rw [← Nat.sub_add_cancel hk]
  let a := i/2-1
  let b := j/2-1
  by_cases e : i%2 = 0
  · have eq : i = 2*a+2 ∧ j = 2*b+2 ∧ k-2+2 = a+b+2 := by dsimp [a,b]; omega
    rw [eq.1,eq.2.1,eq.2.2]
    exact cyc_milieu_pairs μ hr hsym a b
  · have eq : i = 2*a+3 ∧ j = 2*b+3 ∧ k-2+2 = a+b+3 := by dsimp [a,b]; omega
    rw [eq.1,eq.2.1,eq.2.2]
    exact cyc_milieu_impairs μ hr hsym hpos a b

end ChaineHaar.Noyau
end
end Module_Milieux

-- ==== Part Contraction ====
section Module_Contraction

namespace ChaineHaar.Noyau

open MeasureTheory MassGap.KernelPower

/- ATTRIBUTION: the exchange of integrals in this part and in the part on the remainder below follows `iter_rem_col_orth` of
`MassGap/KernelPower.lean` (Sessford, Apache-2.0), modified. -/
/-- La positivité de la forme suffit pour comparer deux puissances consécutives.
    On l'applique à |c| f − Kf et majore ⟨Kf,K²f⟩ par Cauchy. -/
theorem psd_contraction {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c)
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ)
    (f : X → ℝ) (hf : Measurable f) (hb : ∃ B : ℝ, ∀ x, |f x| ≤ B) :
    ∫ x, (∫ y, k x y * f y ∂μ)^2 ∂μ ≤ |c| * ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ := by
  obtain ⟨B,hB⟩ := hb
  obtain ⟨D,hD⟩ := hk.borne
  have hbdd : Bdd k := ⟨hk.mes,hk.borne⟩
  let K (a : X → ℝ) (x : X) := ∫ y, k x y * a y ∂μ
  let g := K f
  let h := K g
  have image (a : X → ℝ) (ha : Measurable a) {A : ℝ} (hA : ∀ x, |a x| ≤ A) :
      Measurable (K a) ∧ ∀ x, |K a x| ≤ D * A := by
    refine ⟨measurable_integral_right (F := fun x y => k x y * a y)
      (hk.mes.mul (ha.comp measurable_snd)), fun x => ?_⟩
    apply MassGap.KernelPower.abs_integral_le
    intro y
    rw [abs_mul]
    exact mul_le_mul (hD x y) (hA y) (abs_nonneg _) ((abs_nonneg _).trans (hD x y))
  have hg : Measurable g := (image f hf hB).1
  have hgb : ∀ x, |g x| ≤ D*B := (image f hf hB).2
  have hh : Measurable h := (image g hg hgb).1
  have hhb : ∀ x, |h x| ≤ D*(D*B) := (image g hg hgb).2
  have ifg := integrable_mul_of_bdd (μ := μ) hf hg hB hgb
  have ifh := integrable_mul_of_bdd (μ := μ) hf hh hB hhb
  have igh := integrable_mul_of_bdd (μ := μ) hg hh hgb hhb
  have igg : Integrable (fun x => g x ^ 2) μ := by
    simpa only [pow_two] using integrable_mul_of_bdd (μ := μ) hg hg hgb hgb
  have ihh : Integrable (fun x => h x ^ 2) μ := by
    simpa only [pow_two] using integrable_mul_of_bdd (μ := μ) hh hh hhb hhb
  have hs : (∫ x, f x * h x ∂μ) = ∫ x, g x ^ 2 ∂μ := by
    have hm : Measurable (Function.uncurry (fun x y => f x * (k x y * g y))) :=
      (hf.comp measurable_fst).mul (hk.mes.mul (hg.comp measurable_snd))
    have ht (x y : X) : |f x * (k x y * g y)| ≤ B * (D * (D*B)) := by
      rw [abs_mul, abs_mul]
      exact mul_le_mul (hB x)
        (mul_le_mul (hD x y) (hgb y) (abs_nonneg _) ((abs_nonneg _).trans (hD x y)))
        (by positivity) ((abs_nonneg _).trans (hB x))
    calc
      _ = ∫ x, ∫ y, f x * (k x y * g y) ∂μ ∂μ := by
        congr 1; funext x; rw [integral_const_mul]
      _ = ∫ y, ∫ x, f x * (k x y * g y) ∂μ ∂μ := swap_bdd hm ht
      _ = ∫ y, g y ^ 2 ∂μ := by
        congr 1; funext y
        rw [pow_two]
        change _ = (∫ x, k y x * f x ∂μ) * g y
        rw [← integral_mul_const]
        congr 1; funext x
        rw [hsym x y]; ring
  obtain ⟨_, _, _, hc, _, hmax⟩ := he
  have hup : (∫ x, g x * h x ∂μ) ≤ |c| * ∫ x, g x ^ 2 ∂μ := by
    have hnn : 0 ≤ ∫ x, g x ^ 2 ∂μ := integral_nonneg (fun _ => sq_nonneg _)
    have hmax' : (∫ x, h x ^ 2 ∂μ) ≤ c^2 * ∫ x, g x ^ 2 ∂μ := hmax g hg ⟨_,hgb⟩
    have hsq : (∫ x, g x * h x ∂μ)^2 ≤ (|c| * ∫ x, g x ^ 2 ∂μ)^2 := by
      refine (sq_integral_mul_le igg ihh igh).trans ?_
      refine (mul_le_mul_of_nonneg_left hmax' hnn).trans ?_
      rw [mul_pow, sq_abs]
      exact le_of_eq (by ring)
    simpa only [abs_of_nonneg (mul_nonneg (abs_nonneg _) hnn)] using
      (le_abs_self _).trans (sq_le_sq.mp hsq)
  have heq (x : X) :
      (|c| * f x - g x) * (∫ y, k x y * (|c| * f y - g y) ∂μ) =
      (|c|^2 * (f x * g x) - |c| * (f x * h x)) - (|c| * g x ^ 2 - g x * h x) := by
    have hlin : (∫ y, k x y * (|c| * f y - g y) ∂μ) = |c| * g x - h x := by
      have hy : (fun y => k x y * (|c| * f y - g y)) =
          (fun y => |c| * (k x y * f y) - k x y * g y) := by funext y; ring
      rw [hy, integral_sub ((integrable_mul_of_bdd (hbdd.row x) hf (hD x) hB).const_mul _)
        (integrable_mul_of_bdd (hbdd.row x) hg (hD x) hgb), integral_const_mul]
    rw [hlin]; ring
  have hquad := hpos (fun x => |c| * f x - g x) ((measurable_const.mul hf).sub hg)
    ⟨|c| * B + D*B, fun x => by
      refine (abs_sub _ _).trans (add_le_add ?_ (hgb x))
      rw [abs_mul, abs_abs]
      exact mul_le_mul_of_nonneg_left (hB x) (abs_nonneg _)⟩
  simp_rw [heq] at hquad
  have ifp : Integrable (fun x => |c|^2 * (f x * g x) - |c| * (f x * h x)) μ :=
    (ifg.const_mul _).sub (ifh.const_mul _)
  have igp : Integrable (fun x => |c| * g x ^ 2 - g x * h x) μ := (igg.const_mul _).sub igh
  rw [integral_sub ifp igp,
      integral_sub (ifg.const_mul _) (ifh.const_mul _),
      integral_sub (igg.const_mul _) igh, integral_const_mul, integral_const_mul,
      integral_const_mul, hs] at hquad
  change (∫ x, g x ^ 2 ∂μ) ≤ |c| * ∫ x, f x * g x ∂μ
  apply le_of_mul_le_mul_left _ (abs_pos.mpr hc)
  linarith only [hquad, hup]

end ChaineHaar.Noyau

end Module_Contraction

-- ==== Part Residu ====
section Module_Residu

namespace ChaineHaar.Noyau

open MeasureTheory MassGap.KernelPower

/-- La positivité de la forme passe au complément orthogonal d'une fonction
    propre normalisée. Aucune hypothèse de signe ponctuel sur le résidu. -/
theorem psd_residu {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) {φ : X → ℝ} {c : ℝ} (he : EstPropre μ k φ c)
    (hpos : ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ) :
    0 < c ∧ ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, MassGap.KernelPower.rem k c φ x y * f y ∂μ) ∂μ := by
  obtain ⟨hφm, ⟨B,hφb⟩, hφ1, hc, heig, _⟩ := he
  constructor
  · have h := hpos φ hφm ⟨B,hφb⟩
    have e (x : X) : φ x * (∫ y, k x y * φ y ∂μ) = c * φ x ^ 2 := by
      rw [heig x]; ring
    simp_rw [e] at h
    rw [integral_const_mul, hφ1, mul_one] at h
    exact lt_of_le_of_ne h (Ne.symm hc)
  intro f hf hb
  obtain ⟨C,hC⟩ := hb
  have hk' : Bdd k := ⟨hk.mes,hk.borne⟩
  obtain ⟨D,hD⟩ := hk'.bdd
  let r := MassGap.KernelPower.rem k c φ
  have hr : Bdd r := Bdd.rem hk' hφm hφb (c := c)
  obtain ⟨E,hE⟩ := hr.bdd
  let α := ∫ y, φ y * f y ∂μ
  let g (x : X) := ∫ y, r x y * f y ∂μ
  have mg : Measurable g := measurable_integral_right (F := fun x y => r x y * f y)
    (hr.meas.mul (hf.comp measurable_snd))
  have bg (x : X) : |g x| ≤ E * C := by
    apply MassGap.KernelPower.abs_integral_le
    intro y
    rw [abs_mul]
    exact mul_le_mul (hE x y) (hC y) (abs_nonneg _) ((abs_nonneg _).trans (hE x y))
  -- Le résidu est orthogonal à φ sur les colonnes.
  have horth : ∫ x, φ x * g x ∂μ = 0 := by
    have hm : Measurable (Function.uncurry (fun x y => φ x * (r x y * f y))) :=
      (hφm.comp measurable_fst).mul (hr.meas.mul (hf.comp measurable_snd))
    have ht (x y : X) : |φ x * (r x y * f y)| ≤ B * (E * C) := by
      rw [abs_mul, abs_mul]
      exact mul_le_mul (hφb x)
        (mul_le_mul (hE x y) (hC y) (abs_nonneg _) ((abs_nonneg _).trans (hE x y)))
        (by positivity) ((abs_nonneg _).trans (hφb x))
    calc
      _ = ∫ x, ∫ y, φ x * (r x y * f y) ∂μ ∂μ := by
        congr 1; funext x; rw [integral_const_mul]
      _ = ∫ y, ∫ x, φ x * (r x y * f y) ∂μ ∂μ := swap_bdd hm ht
      _ = ∫ y, (∫ x, φ x * r x y ∂μ) * f y ∂μ := by
        congr 1; funext y; rw [← integral_mul_const]; congr 1; funext x; ring
      _ = 0 := by simp [r, rem_col_orth hk' hsym hφm hφb hφ1 heig]
  -- Ainsi Rf = K(f − αφ), puis ⟨f,Rf⟩ = ⟨f − αφ,K(f − αφ)⟩.
  have hlin (x : X) : (∫ y, k x y * (f y - α * φ y) ∂μ) = g x := by
    have e : (fun y => k x y * (f y - α * φ y)) =
        fun y => k x y * f y - α * (k x y * φ y) := by funext y; ring
    have e' : (fun y => r x y * f y) =
        fun y => k x y * f y - (c * φ x) * (φ y * f y) := by
      funext y; unfold r MassGap.KernelPower.rem; ring
    have ixf := integrable_mul_of_bdd (μ := μ) (hk'.row x) hf (hD x) hC
    unfold g
    rw [e, e', integral_sub ixf
          ((integrable_mul_of_bdd (hk'.row x) hφm (hD x) hφb).const_mul _),
        integral_sub ixf ((integrable_mul_of_bdd hφm hf hφb hC).const_mul _),
        integral_const_mul, integral_const_mul, heig x]
    unfold α; ring
  have hquad := hpos (fun x => f x - α * φ x) (hf.sub (measurable_const.mul hφm))
    ⟨C + |α| * B, fun x => by
      refine (abs_sub _ _).trans (add_le_add (hC x) ?_)
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left (hφb x) (abs_nonneg _)⟩
  have ep (x : X) : (f x - α * φ x) * g x = f x * g x - α * (φ x * g x) := by ring
  simp_rw [hlin, ep] at hquad
  rw [integral_sub (integrable_mul_of_bdd hf mg hC bg)
    ((integrable_mul_of_bdd hφm mg hφb bg).const_mul _),
    integral_const_mul, horth, mul_zero, sub_zero] at hquad
  exact hquad

end ChaineHaar.Noyau

end Module_Residu

end D4
