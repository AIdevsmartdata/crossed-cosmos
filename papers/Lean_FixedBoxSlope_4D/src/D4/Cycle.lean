/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M03_Commun

namespace D4

-- Extracted through cyc_succ_diag, with the direct import.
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

end ChaineHaar.Noyau
end
end Module_Impair
end D4
