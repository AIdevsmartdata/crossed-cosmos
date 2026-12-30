import YM.Copies.Tore

/-!
# NEW FILE (extracted from the project's three-dimensional files, adapted to this version of Mathlib)
# Traces of the powers of a continuous symmetric kernel, with an involution

The parts `SlabKernelOperator`, `SlabTransferAdjoint`, `KernelEigen` and `KernelPower` are adapted from the files of
the same names of Entroptics Mass Gap (Ikailo John Sessford), release v0.4.3, Copyright 2026 Ikailo Inc., Apache-2.0.
The definitions `conv`, `iter`, `hs`, `cyc` of `ChaineHaar.Noyau` are those of the same source.
Last theorem: `trace_projected`, the sum over the states even under an involution.
-/
set_option autoImplicit false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
noncomputable section

namespace ChaineHaar.Noyau

open MeasureTheory
open scoped BigOperators

variable {X : Type*} [MeasurableSpace X]

structure Borne (k : X → X → ℝ) : Prop where
  mes : Measurable (Function.uncurry k)
  borne : ∃ C : ℝ, ∀ x y, |k x y| ≤ C

def conv (μ : Measure X) (a c : X → X → ℝ) : X → X → ℝ :=
  fun x z => ∫ y, a x y * c y z ∂μ

def iter (μ : Measure X) (k : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => k
  | i + 1 => conv μ k (iter μ k i)

def hs (μ : Measure X) (h : X → X → ℝ) : ℝ :=
  ∫ x, ∫ z, h x z ^ 2 ∂μ ∂μ

def cyc (μ : Measure X) (a : X → X → ℝ) (m : ℕ) : ℝ :=
  ∫ W : Fin m → X, ∏ t, a (W t) (W (finRotate m t)) ∂(Measure.pi fun _ => μ)

def EstPropre (μ : Measure X) (k : X → X → ℝ) (φ : X → ℝ) (c : ℝ) : Prop :=
  Measurable φ ∧ (∃ B : ℝ, ∀ x, |φ x| ≤ B) ∧ ∫ x, φ x ^ 2 ∂μ = 1 ∧ c ≠ 0 ∧
    (∀ x, ∫ y, k x y * φ y ∂μ = c * φ x) ∧
    ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ x, |g x| ≤ B) →
      ∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ ≤ c ^ 2 * ∫ x, g x ^ 2 ∂μ

private theorem paire_mes {Y : Type*} [MeasurableSpace Y]
    {k : X → X → ℝ} (hk : Borne k) {f g : Y → X}
    (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun w => k (f w) (g w)) := by
  first
  | exact hk.mes.comp (hf.prodMk hg)
  | exact hk.mes.comp (hf.prod_mk hg)

private theorem borne_positive {k : X → X → ℝ} (hk : Borne k) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |k x y| ≤ C := by
  obtain ⟨C, hC⟩ := hk.borne
  exact ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩

private theorem integrable_borne_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsFiniteMeasure ν] {f : Y → ℝ}
    (hf : Measurable f) (C : ℝ) (hC : ∀ y, |f y| ≤ C) :
    Integrable f ν := by
  refine (integrable_const C).mono' hf.aestronglyMeasurable ?_
  exact Filter.Eventually.of_forall fun y => by
    simpa only [Real.norm_eq_abs] using hC y

private theorem integral_const_prob_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsProbabilityMeasure ν] (c : ℝ) :
    (∫ _ : Y, c ∂ν) = c := by
  simp [integral_const, Measure.real, measure_univ]

private theorem conv_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a c : X → X → ℝ} (ha : Borne a) (hc : Borne c) :
    Borne (conv μ a c) := by
  constructor
  · have hm : Measurable
        (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (paire_mes ha (measurable_fst.comp measurable_fst) measurable_snd).mul
        (paire_mes hc measurable_snd (measurable_snd.comp measurable_fst))
    have hsm : StronglyMeasurable
        (fun p : X × X => ∫ y, a p.1 y * c y p.2 ∂μ) := by
      first
      | exact hm.stronglyMeasurable.integral_prod_right'
      | exact hm.stronglyMeasurable.integral_prod_right' μ
      | exact hm.stronglyMeasurable.integral_prod_right
      | exact hm.stronglyMeasurable.integral_prod_right μ
    exact hsm.measurable
  · obtain ⟨A, hA₀, hA⟩ := borne_positive ha
    obtain ⟨C, _, hC⟩ := borne_positive hc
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
      _ = A * C := integral_const_prob_aux μ (A * C)

private theorem iter_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i : ℕ) :
    Borne (iter μ k i) := by
  induction i with
  | zero => exact hk
  | succ i ih => exact conv_borne_aux μ hk ih

private theorem conv_assoc_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a b c : X → X → ℝ} (ha : Borne a) (hb : Borne b) (hc : Borne c) :
    conv μ (conv μ a b) c = conv μ a (conv μ b c) := by
  funext x z
  obtain ⟨A, hA₀, hA⟩ := borne_positive ha
  obtain ⟨B, hB₀, hB⟩ := borne_positive hb
  obtain ⟨C, _, hC⟩ := borne_positive hc
  have hm : Measurable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z) :=
    ((paire_mes ha measurable_const measurable_snd).mul
      (paire_mes hb measurable_snd measurable_fst)).mul
        (paire_mes hc measurable_fst measurable_const)
  have hi : Integrable (fun p : X × X => (a x p.2 * b p.2 p.1) * c p.1 z)
      (μ.prod μ) := by
    apply integrable_borne_aux (μ.prod μ) hm (A * B * C)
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
      first
      | exact integral_integral_swap hi
      | exact integral_integral_swap _ hi
    _ = _ := by
      apply integral_congr_ae
      refine Filter.Eventually.of_forall fun t => ?_
      change (∫ y, (a x t * b t y) * c y z ∂μ) =
        a x t * (∫ y, b t y * c y z ∂μ)
      simp only [mul_assoc, integral_const_mul]

private theorem iter_add_aux (μ : Measure X) [IsProbabilityMeasure μ]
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
    exact (conv_assoc_aux μ hk (iter_borne_aux μ hk i) (iter_borne_aux μ hk l)).symm

private theorem iter_symm_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hsym : ∀ x y, k x y = k y x) (i : ℕ) :
    ∀ x z, iter μ k i x z = iter μ k i z x := by
  induction i with
  | zero => exact hsym
  | succ i ih =>
    intro x z
    have he : iter μ k (i + 1) = conv μ (iter μ k i) k := by
      simpa only [Nat.add_zero, iter] using (iter_add_aux μ hk i 0)
    change (∫ y, k x y * iter μ k i y z ∂μ) = iter μ k (i + 1) z x
    rw [he]
    change (∫ y, k x y * iter μ k i y z ∂μ) =
      ∫ y, iter μ k i z y * k y x ∂μ
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    change k x y * iter μ k i y z = iter μ k i z y * k y x
    rw [hsym x y, ih y z]
    exact mul_comm _ _

private theorem mes_prod_aux {Y ι : Type*} [MeasurableSpace Y] [Fintype ι]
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

private theorem abs_prod_borne_aux {ι : Type*} [Fintype ι]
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

private def ajout_g {m : ℕ} (x : X) (V : Fin m → X) : Fin (m + 1) → X :=
  @Fin.cons m (fun _ : Fin (m + 1) => X) x V

private def ajout_d {m : ℕ} (V : Fin m → X) (z : X) : Fin (m + 1) → X :=
  @Fin.snoc m (fun _ : Fin (m + 1) => X) V z

private theorem ajout_g_zero_aux {m : ℕ} (x : X) (V : Fin m → X) :
    ajout_g x V 0 = x := by
  simp only [ajout_g, Fin.cons_zero]

private theorem ajout_g_succ_aux {m : ℕ} (x : X) (V : Fin m → X) (i : Fin m) :
    ajout_g x V i.succ = V i := by
  simp only [ajout_g, Fin.cons_succ]

private theorem ajout_d_last_aux {m : ℕ} (V : Fin m → X) (z : X) :
    ajout_d V z (Fin.last m) = z := by
  simp only [ajout_d, Fin.snoc_last]

private theorem ajout_d_cast_aux {m : ℕ} (V : Fin m → X) (z : X) (i : Fin m) :
    ajout_d V z i.castSucc = V i := by
  simp only [ajout_d, Fin.snoc_castSucc]

private theorem pi_split_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} (F : (Fin (m + 1) → X) → ℝ) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ p : X × (Fin m → X), F (ajout_g p.1 p.2)
        ∂(μ.prod (Measure.pi fun _ => μ)) := by
  let G : X × (Fin m → X) → ℝ := fun p => F (ajout_g p.1 p.2)
  have hp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) =
    ∫ p, G p ∂(μ.prod (Measure.pi fun _ => μ))
  rw [← hp.integral_comp' G]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun W => ?_
  change F W = F (ajout_g (W 0) (fun i => W ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg F
  funext i
  refine Fin.cases ?_ (fun t => ?_) i
  · simp only [ajout_g_zero_aux]
  · simp [ajout_g_succ_aux]

private theorem pi_split_fubini_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} {F : (Fin (m + 1) → X) → ℝ} (hF : Measurable F)
    (C : ℝ) (hC : ∀ W, |F W| ≤ C) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ x, ∫ V : Fin m → X, F (ajout_g x V) ∂(Measure.pi fun _ => μ) ∂μ := by
  have hm : Measurable (fun p : X × (Fin m → X) => ajout_g p.1 p.2) := by
    apply measurable_pi_lambda
    intro i
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [ajout_g_zero_aux] using
        (measurable_fst : Measurable (fun p : X × (Fin m → X) => p.1))
    · simp only [ajout_g_succ_aux]
      exact (measurable_pi_apply t).comp measurable_snd
  have hi : Integrable (fun p : X × (Fin m → X) => F (ajout_g p.1 p.2))
      (μ.prod (Measure.pi fun _ => μ)) :=
    integrable_borne_aux _ (hF.comp hm) C (fun p => hC (ajout_g p.1 p.2))
  rw [pi_split_aux μ F]
  first
  | exact integral_prod _ hi
  | exact integral_prod hi

private def chemin (k : X → X → ℝ) (x z : X) {m : ℕ} (V : Fin m → X) : ℝ :=
  ∏ t : Fin (m + 1), k (ajout_g x V t) (ajout_d V z t)

private theorem chemin_mes_aux {k : X → X → ℝ} (hk : Borne k)
    (x z : X) (m : ℕ) : Measurable (chemin k x z : (Fin m → X) → ℝ) := by
  have h₁ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => ajout_g x V i) := by
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [ajout_g_zero_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => x))
    · simpa only [ajout_g_succ_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  have h₂ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => ajout_d V z i) := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · simpa only [ajout_d_last_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => z))
    · simpa only [ajout_d_cast_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  unfold chemin
  exact mes_prod_aux (fun i => paire_mes hk (h₁ i) (h₂ i))

private theorem chemin_cons_aux (k : X → X → ℝ) (x y z : X)
    {m : ℕ} (V : Fin m → X) :
    chemin k x z (ajout_g y V) = k x y * chemin k y z V := by
  have hzero : ajout_d (ajout_g y V) z (0 : Fin (m + 2)) = y := by
    have h : (0 : Fin (m + 1)).castSucc = (0 : Fin (m + 2)) := by
      apply Fin.ext
      simp
    rw [← h, ajout_d_cast_aux, ajout_g_zero_aux]
  have htail (i : Fin (m + 1)) :
      ajout_d (ajout_g y V) z i.succ = ajout_d V z i := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · have h : (Fin.last m).succ = Fin.last (m + 1) := by
        apply Fin.ext
        rfl
      simp only [h, ajout_d_last_aux]
    · have h : t.castSucc.succ = t.succ.castSucc := by
        apply Fin.ext
        rfl
      simp only [h, ajout_d_cast_aux, ajout_g_succ_aux]
  change
    (∏ t : Fin (m + 2), k (ajout_g x (ajout_g y V) t) (ajout_d (ajout_g y V) z t)) =
      k x y * (∏ t : Fin (m + 1), k (ajout_g y V t) (ajout_d V z t))
  rw [Fin.prod_univ_succ]
  simp only [ajout_g_zero_aux, hzero, ajout_g_succ_aux, htail]

private theorem chemin_integral_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) (x z : X) :
    (∫ V : Fin m → X, chemin k x z V ∂(Measure.pi fun _ => μ)) = iter μ k m x z := by
  induction m generalizing x z with
  | zero =>
    have h (V : Fin 0 → X) : chemin k x z V = k x z := by
      unfold chemin
      rw [Fin.prod_univ_one, ajout_g_zero_aux]
      have h0 : (0 : Fin 1) = Fin.last 0 := rfl
      rw [h0, ajout_d_last_aux]
    simp only [h, iter, integral_const_prob_aux]
  | succ m ih =>
    obtain ⟨C, hC⟩ := hk.borne
    have hb (W : Fin (m + 1) → X) :
        |chemin k x z W| ≤ C ^ Fintype.card (Fin (m + 2)) :=
      abs_prod_borne_aux (fun t : Fin (m + 2) => k (ajout_g x W t) (ajout_d W z t))
        C (fun t => hC (ajout_g x W t) (ajout_d W z t))
    rw [pi_split_fubini_aux μ (chemin_mes_aux hk x z (m + 1)) _ hb]
    change (∫ y, ∫ V : Fin m → X, chemin k x z (ajout_g y V)
      ∂(Measure.pi fun _ => μ) ∂μ) = ∫ y, k x y * iter μ k m y z ∂μ
    simp only [chemin_cons_aux, integral_const_mul, ih]

private theorem rotation_last_aux (m : ℕ) :
    finRotate (m + 1) (Fin.last m) = 0 := by
  first
  | exact finRotate_succ_apply_last m
  | exact finRotate_last m
  | simpa
  | rw [finRotate_succ_apply] <;> simpa
  | apply Fin.ext
    change (m + 1) % (m + 1) = 0
    exact Nat.mod_self _

private theorem rotation_cast_aux {m : ℕ} (i : Fin m) :
    finRotate (m + 1) i.castSucc = i.succ := by
  have hlt : i.val + 1 < m + 1 := Nat.succ_lt_succ i.isLt
  have hm : 1 < m + 1 := by omega
  first
  | exact finRotate_succ_apply_castSucc i
  | exact finRotate_apply_castSucc i
  | simpa
  | apply Fin.ext
    change (i.val + 1) % (m + 1) = i.val + 1
    exact Nat.mod_eq_of_lt hlt
  | rw [finRotate_succ_apply] <;> first
    | simpa
    | apply Fin.ext
      first
      | change (i.val + 1) % (m + 1) = i.val + 1
        exact Nat.mod_eq_of_lt hlt
      | change (i.val + 1 % (m + 1)) % (m + 1) = i.val + 1
        rw [Nat.mod_eq_of_lt hm, Nat.mod_eq_of_lt hlt]

private theorem cycle_cons_aux (k : X → X → ℝ) (x : X) {m : ℕ} (V : Fin m → X) :
    (∏ t : Fin (m + 1), k (ajout_g x V t) (ajout_g x V (finRotate (m + 1) t))) =
      chemin k x x V := by
  unfold chemin
  apply Finset.prod_congr rfl
  intro i _
  apply congrArg (k (ajout_g x V i))
  refine Fin.lastCases ?_ (fun t => ?_) i
  · simp only [rotation_last_aux, ajout_g_zero_aux, ajout_d_last_aux]
  · simp only [rotation_cast_aux, ajout_g_succ_aux, ajout_d_cast_aux]

private theorem cyc_succ_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) :
    cyc μ k (m + 1) = ∫ x, iter μ k m x x ∂μ := by
  let F : (Fin (m + 1) → X) → ℝ :=
    fun W => ∏ t, k (W t) (W (finRotate (m + 1) t))
  have hm : Measurable F :=
    mes_prod_aux (fun t =>
      paire_mes hk (measurable_pi_apply t) (measurable_pi_apply (finRotate (m + 1) t)))
  obtain ⟨C, hC⟩ := hk.borne
  have hb (W : Fin (m + 1) → X) : |F W| ≤ C ^ Fintype.card (Fin (m + 1)) :=
    abs_prod_borne_aux _ C (fun t => hC (W t) (W (finRotate (m + 1) t)))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) = _
  rw [pi_split_fubini_aux μ hm _ hb]
  simp only [F, cycle_cons_aux, chemin_integral_aux μ hk]

theorem cyc_pair (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Borne k)
    (hsym : ∀ x y, k x y = k y x) (j : ℕ) (hj : 1 ≤ j) :
    cyc μ k (2 * j) = hs μ (iter μ k (j - 1)) := by
  have hlen : 2 * j = (j - 1 + (j - 1) + 1) + 1 := by omega
  rw [hlen, cyc_succ_aux μ hk, iter_add_aux μ hk]
  unfold conv hs
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun x => ?_
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun y => ?_
  change iter μ k (j - 1) x y * iter μ k (j - 1) y x =
    iter μ k (j - 1) x y ^ 2
  rw [iter_symm_aux μ hk hsym (j - 1) y x, pow_two]

end ChaineHaar.Noyau

namespace MassGap.SlabKernelOperator

open MeasureTheory

section Abstract

variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]

/-- The kernel acting on a function: `kernelFun K ν f x = ∫ y, K x y * f y ∂ν`. No hypothesis on
`K`, `ν` or `f` is required to write it down; integrability is supplied by the callers.

DERIVED: no numeral. -/
noncomputable def kernelFun (K : X → Y → ℝ) (ν : Measure Y) (f : Y → ℝ) (x : X) : ℝ :=
  ∫ y, K x y * f y ∂ν

variable {K : X → Y → ℝ} {C : ℝ} {μ : Measure X} {ν : Measure Y}

/-- A row of a bounded kernel is an `L²` vector. Given joint measurability of `K` and the uniform
bound `|K x y| ≤ C`, the function `K x` is in `MemLp _ 2 ν` at every `x`. The measure is only
required to be finite here, not a probability measure; the proof is `MemLp.of_bound`.

DERIVED: the `2` is the `L²` exponent — the one exponent at which Mathlib's `Lp` carries an inner
product, which is what Cauchy–Schwarz is used through. It is not a chosen parameter. -/
theorem memLp_row (hK : Measurable (Function.uncurry K)) (hKb : ∀ x y, |K x y| ≤ C)
    (ν : Measure Y) [IsFiniteMeasure ν] (x : X) : MemLp (K x) 2 ν := by
  have hm : Measurable (K x) := hK.comp measurable_prodMk_left
  refine MemLp.of_bound hm.aestronglyMeasurable C (Filter.Eventually.of_forall (fun y => ?_))
  simpa [Real.norm_eq_abs] using hKb x y

/-- The kernel row times an integrable function is integrable. `f` is assumed integrable for `ν` and
`K` bounded by `C`, and the product is bounded times integrable (`Integrable.bdd_mul`). No
finiteness assumption on `ν` is needed.

DERIVED: no numeral. -/
theorem integrable_row_mul (hK : Measurable (Function.uncurry K)) (hKb : ∀ x y, |K x y| ≤ C)
    {f : Y → ℝ} (hf : Integrable f ν) (x : X) :
    Integrable (fun y => K x y * f y) ν := by
  have hm : Measurable (K x) := hK.comp measurable_prodMk_left
  refine hf.bdd_mul (c := C) hm.aestronglyMeasurable (Filter.Eventually.of_forall (fun y => ?_))
  simpa [Real.norm_eq_abs] using hKb x y

/-- The pointwise Cauchy–Schwarz bound: `|kernelFun K ν f x| ≤ C * ‖f‖` at every `x`, not merely at
almost every `x`. The kernel row is an `L²(ν)` vector of norm at most `C` — this is where `ν` being
a probability measure is used, since `Lp.norm_le_of_ae_bound` otherwise carries a factor of the
total mass — the pairing with `f` is the `L²` inner product, and `abs_real_inner_le_norm` bounds it.

DERIVED: the `2` is the `L²` exponent, as in `memLp_row`. The `0` is the sign tested in
`hC0 : 0 ≤ C`, required by `Lp.norm_le_of_ae_bound`. `C` is the caller's kernel bound. -/
theorem abs_kernelFun_le (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (x : X) :
    |kernelFun K ν (f : Y → ℝ) x| ≤ C * ‖f‖ := by
  have hrow : MemLp (K x) 2 ν := memLp_row hK hKb ν x
  set R : Lp ℝ 2 ν := hrow.toLp (K x) with hR
  have hcoe : (R : Y → ℝ) =ᵐ[ν] K x := hrow.coeFn_toLp
  have hinner : (inner ℝ R f : ℝ) = kernelFun K ν (f : Y → ℝ) x := by
    rw [L2.inner_def]
    unfold kernelFun
    refine integral_congr_ae ?_
    filter_upwards [hcoe] with y hy
    have hmul : (inner ℝ ((R : Y → ℝ) y) ((f : Y → ℝ) y) : ℝ)
        = (R : Y → ℝ) y * (f : Y → ℝ) y := by
      rw [RCLike.inner_apply]; simp [mul_comm]
    rw [hmul, hy]
  have hnormR : ‖R‖ ≤ C := by
    have hb : ∀ᵐ y ∂ν, ‖(R : Y → ℝ) y‖ ≤ C := by
      filter_upwards [hcoe] with y hy
      rw [hy]
      simpa [Real.norm_eq_abs] using hKb x y
    have h := Lp.norm_le_of_ae_bound (f := R) hC0 hb
    have hmu : measureUnivNNReal ν = 1 := by simp [measureUnivNNReal]
    rw [hmu] at h
    simpa using h
  calc |kernelFun K ν (f : Y → ℝ) x| = |(inner ℝ R f : ℝ)| := by rw [hinner]
    _ ≤ ‖R‖ * ‖f‖ := abs_real_inner_le_norm _ _
    _ ≤ C * ‖f‖ := mul_le_mul_of_nonneg_right hnormR (norm_nonneg f)

/-- The image `x ↦ ∫ K x y * f y ∂ν` is strongly measurable, from
`StronglyMeasurable.integral_prod_right'`. This needs joint measurability of `K` and `SFinite ν`,
and it is the only Fubini-flavoured input in the file.

DERIVED: the `2` is the `L²` exponent. -/
theorem stronglyMeasurable_kernelFun (hK : Measurable (Function.uncurry K))
    [SFinite ν] (f : Lp ℝ 2 ν) : StronglyMeasurable (kernelFun K ν (f : Y → ℝ)) :=
  StronglyMeasurable.integral_prod_right'
    (hK.stronglyMeasurable.mul ((Lp.stronglyMeasurable f).comp_measurable measurable_snd))

/-- The image is in `L²(μ)`: it is a strongly measurable function bounded by `C * ‖f‖` on a finite
measure space. The bound is `abs_kernelFun_le`'s, so it is uniform in `x`. `μ` need only be finite;
`ν` must be a probability measure, because `abs_kernelFun_le` requires that.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem memLp_kernelFun (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) [IsFiniteMeasure μ] [IsProbabilityMeasure ν]
    (f : Lp ℝ 2 ν) : MemLp (kernelFun K ν (f : Y → ℝ)) 2 μ := by
  refine MemLp.of_bound (stronglyMeasurable_kernelFun hK f).aestronglyMeasurable (C * ‖f‖)
    (Filter.Eventually.of_forall (fun x => ?_))
  simpa [Real.norm_eq_abs] using abs_kernelFun_le hK hC0 hKb f x

/-- The operator as a bare `LinearMap` `Lp ℝ 2 ν →ₗ[ℝ] Lp ℝ 2 μ`. It carries the kernel, the bound
`C` and the two proofs as explicit arguments, so two different bounds give two different terms.
Additivity and homogeneity are linearity of the integral, moved across the almost-everywhere classes
with `Lp.ext`; integrability of each row product comes from `integrable_row_mul`. Both measures are
probability measures here.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
noncomputable def kernelLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    Lp ℝ 2 ν →ₗ[ℝ] Lp ℝ 2 μ where
  toFun f := (memLp_kernelFun hK hC0 hKb μ f).toLp _
  map_add' f g := by
    refine Lp.ext ?_
    filter_upwards [(memLp_kernelFun hK hC0 hKb μ (f + g)).coeFn_toLp,
      Lp.coeFn_add ((memLp_kernelFun hK hC0 hKb μ f).toLp _)
        ((memLp_kernelFun hK hC0 hKb μ g).toLp _),
      (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp,
      (memLp_kernelFun hK hC0 hKb μ g).coeFn_toLp] with x h1 h2 h3 h4
    rw [h1, h2]
    simp only [Pi.add_apply]
    rw [h3, h4]
    have hf : Integrable (fun y => K x y * (f : Y → ℝ) y) ν :=
      integrable_row_mul hK hKb ((Lp.memLp f).integrable one_le_two) x
    have hg : Integrable (fun y => K x y * (g : Y → ℝ) y) ν :=
      integrable_row_mul hK hKb ((Lp.memLp g).integrable one_le_two) x
    unfold kernelFun
    rw [← integral_add hf hg]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_add f g] with y hy
    rw [hy]
    simp only [Pi.add_apply]
    ring
  map_smul' c f := by
    refine Lp.ext ?_
    filter_upwards [(memLp_kernelFun hK hC0 hKb μ (c • f)).coeFn_toLp,
      Lp.coeFn_smul c ((memLp_kernelFun hK hC0 hKb μ f).toLp _),
      (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp] with x h1 h2 h3
    rw [RingHom.id_apply]
    rw [h1, h2]
    simp only [Pi.smul_apply, smul_eq_mul]
    rw [h3]
    unfold kernelFun
    rw [← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul c f] with y hy
    rw [hy]
    simp only [Pi.smul_apply, smul_eq_mul]
    ring

/-- The linear map's value, as a function, agrees `μ`-almost everywhere with `kernelFun K ν f`. It
is `MemLp.coeFn_toLp` at `memLp_kernelFun`, and it is what every later `filter_upwards` rewrites
through.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem coeFn_kernelLM (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C)
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) :
    ((kernelLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ)
      =ᵐ[μ] kernelFun K ν (f : Y → ℝ) :=
  (memLp_kernelFun hK hC0 hKb μ f).coeFn_toLp

/-- The operator as a `ContinuousLinearMap` `Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 μ`, built from `kernelLM` by
`LinearMap.mkContinuous` with the constant `C`. Continuity comes from the pointwise bound
`abs_kernelFun_le` promoted to an `L²(μ)` norm bound by `Lp.norm_le_of_ae_bound`, where `μ` being a
probability measure removes the total-mass factor.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign tested in `hC0 : 0 ≤ C`. `C` is the
caller's kernel bound. -/
noncomputable def kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 μ :=
  LinearMap.mkContinuous (kernelLM K C hK hC0 hKb μ ν) C (fun f => by
    have hb : ∀ᵐ x ∂μ, ‖((kernelLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ) x‖ ≤ C * ‖f‖ := by
      filter_upwards [coeFn_kernelLM hK hC0 hKb μ ν f] with x hx
      rw [hx]
      simpa [Real.norm_eq_abs] using abs_kernelFun_le hK hC0 hKb f x
    have h := Lp.norm_le_of_ae_bound (f := kernelLM K C hK hC0 hKb μ ν f)
      (mul_nonneg hC0 (norm_nonneg f)) hb
    have hmu : measureUnivNNReal μ = 1 := by simp [measureUnivNNReal]
    rw [hmu] at h
    simpa using h)

/-- The operator's value, as a function, agrees `μ`-almost everywhere with `kernelFun K ν f`. It is
`coeFn_kernelLM` transported along the definition of `kernelCLM`.

DERIVED: the `2`s are the `L²` exponent. The `0` is the sign tested in `hC0 : 0 ≤ C`. -/
theorem coeFn_kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) :
    ((kernelCLM K C hK hC0 hKb μ ν f : Lp ℝ 2 μ) : X → ℝ)
      =ᵐ[μ] kernelFun K ν (f : Y → ℝ) :=
  coeFn_kernelLM hK hC0 hKb μ ν f

/-- The constant function `1` as an `L²(ν)` vector, via `memLp_const` at a probability measure. It
is the test vector used by `le_kernelCLM_one` and `kernelCLM_ne_zero`.

DERIVED: the `1` is the constant function's value, not a level. The `2` is the `L²` exponent. -/
noncomputable def oneLp (ν : Measure Y) [IsProbabilityMeasure ν] : Lp ℝ 2 ν :=
  (memLp_const (1 : ℝ)).toLp _

/-- Under a uniform lower bound `ε ≤ K x y`, the image of `oneLp ν` is at least `ε` at
`μ`-almost every `x`. The kernel action at `oneLp` is `∫ y, K x y ∂ν` and `integral_mono` against
the constant `ε` gives the bound; `ν` being a probability measure is what makes `∫ ε ∂ν = ε`. No
sign hypothesis is placed on `ε` here.

DERIVED: the `1` is `oneLp`'s constant, and it is also the total mass of `ν` that turns `∫ ε ∂ν`
into `ε`; the `0` is the sign tested in `hC0 : 0 ≤ C`. The `2`s are the `L²` exponent. `ε` is the
caller's lower bound. -/
theorem le_kernelCLM_one (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {ε : ℝ} (hKlb : ∀ x y, ε ≤ K x y) :
    ∀ᵐ x ∂μ, ε ≤ ((kernelCLM K C hK hC0 hKb μ ν (oneLp ν) : Lp ℝ 2 μ) : X → ℝ) x := by
  filter_upwards [coeFn_kernelCLM K C hK hC0 hKb μ ν (oneLp ν)] with x hx
  rw [hx]
  have hK1 : kernelFun K ν ((oneLp ν : Lp ℝ 2 ν) : Y → ℝ) x = ∫ y, K x y ∂ν := by
    unfold kernelFun
    refine integral_congr_ae ?_
    filter_upwards [(memLp_const (1 : ℝ) (μ := ν) (p := 2)).coeFn_toLp] with y hy
    rw [show ((oneLp ν : Lp ℝ 2 ν) : Y → ℝ) y = (1 : ℝ) from hy]
    ring
  rw [hK1]
  have hint : Integrable (K x) ν := (memLp_row hK hKb ν x).integrable one_le_two
  have hmono : ∫ _y : Y, ε ∂ν ≤ ∫ y, K x y ∂ν :=
    integral_mono (integrable_const ε) hint (fun y => hKlb x y)
  simpa using hmono

/-- With a uniform lower bound `ε ≤ K x y` at some `ε > 0`, `kernelCLM` is not the zero operator.
If it were, its value at `oneLp ν` would vanish `μ`-almost everywhere, while `le_kernelCLM_one`
puts that value at or above `ε` on a set of full measure; a probability measure's
almost-everywhere filter is not the bottom filter, so the two cannot both hold. This also excludes a
trivial domain, since the zero space admits only the zero operator.

DERIVED: the `0`s are the sign tested in `hC0 : 0 ≤ C`, the strict sign in `hε : 0 < ε`, and the
operator being excluded in `≠ 0`. The `2`s are the `L²` exponent. `ε` is the caller's. -/
theorem kernelCLM_ne_zero (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {ε : ℝ} (hε : 0 < ε)
    (hKlb : ∀ x y, ε ≤ K x y) :
    kernelCLM K C hK hC0 hKb μ ν ≠ 0 := by
  intro hzero
  have hval : (kernelCLM K C hK hC0 hKb μ ν) (oneLp ν) = 0 := by rw [hzero]; rfl
  have hae : ∀ᵐ x ∂μ, ((kernelCLM K C hK hC0 hKb μ ν (oneLp ν) : Lp ℝ 2 μ) : X → ℝ) x = 0 := by
    rw [hval]
    filter_upwards [Lp.coeFn_zero ℝ 2 μ] with x _
    simp
  have hcontra : ∀ᵐ _x ∂μ, False := by
    filter_upwards [hae, le_kernelCLM_one K C hK hC0 hKb μ ν hKlb] with x h0 hlb
    rw [h0] at hlb
    exact absurd hlb (not_le.mpr hε)
  exact hcontra.exists.elim (fun _ h => h)

end Abstract

end MassGap.SlabKernelOperator

/-
Attribution. The namespace `MassGap.SlabTransferAdjoint` below is an excerpt of `research/lean/MassGap/SlabTransferAdjoint.lean`, same
work, same release v0.4.3, same licence. Modified: only the declarations needed here are kept (lines 82–83, 93–112, 120–267, 639–649,
684–685 of the original), the `open` command is shortened, and one sentence of the docstring of `integrable_kernel_pair` is reworded.
-/
namespace MassGap.SlabTransferAdjoint

open MeasureTheory MassGap.SlabKernelOperator

section Pairing

variable {X : Type*} [MeasurableSpace X]

/-- The real `L²` inner product is the integral of the product.

DERIVED: the `2` is the `L²` exponent — the one exponent at which Mathlib's `Lp` carries an inner
product. It is not a chosen parameter. -/
theorem real_inner_Lp (μ : Measure X) (f g : Lp ℝ 2 μ) :
    (inner ℝ f g : ℝ) = ∫ x, (f : X → ℝ) x * (g : X → ℝ) x ∂μ := by
  rw [L2.inner_def]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun x => ?_))
  have hmul : (inner ℝ ((f : X → ℝ) x) ((g : X → ℝ) x) : ℝ)
      = (f : X → ℝ) x * (g : X → ℝ) x := by
    rw [RCLike.inner_apply]; simp [mul_comm]
  exact hmul

end Pairing

section Adjoint

variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]

/-- The transposed kernel. `Kᵀ y x = K x y`.

DERIVED: no numeral. -/
def kernelTranspose (K : X → Y → ℝ) : Y → X → ℝ := fun y x => K x y

/-- The transpose of a jointly measurable kernel is jointly measurable.

DERIVED: no numeral. -/
theorem measurable_kernelTranspose {K : X → Y → ℝ} (hK : Measurable (Function.uncurry K)) :
    Measurable (Function.uncurry (kernelTranspose K)) := hK.comp measurable_swap

omit [MeasurableSpace X] [MeasurableSpace Y] in
/-- The transpose carries the same uniform bound.

DERIVED: `C` is the caller's kernel bound; no numeral of this file's own. -/
theorem abs_kernelTranspose_le {K : X → Y → ℝ} {C : ℝ} (hKb : ∀ x y, |K x y| ≤ C) :
    ∀ y x, |kernelTranspose K y x| ≤ C := fun y x => hKb x y

/-- The pairing of the operator's image, as an iterated integral. No Fubini here — this is the
definition of the `L²` pairing with the operator's value substituted.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on the kernel
bound `C`. -/
theorem inner_kernelCLM_left (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (g : Lp ℝ 2 μ) :
    (inner ℝ (kernelCLM K C hK hC0 hKb μ ν f) g : ℝ)
      = ∫ x, ∫ y, (g : X → ℝ) x * (K x y * (f : Y → ℝ) y) ∂ν ∂μ := by
  rw [real_inner_Lp]
  refine integral_congr_ae ?_
  filter_upwards [coeFn_kernelCLM K C hK hC0 hKb μ ν f] with x hx
  rw [hx, integral_const_mul]
  unfold kernelFun
  ring

/-- The product integrand is integrable. This is the measure-theoretic input of this
part. `|g(x) · K(x,y) · f(y)| ≤ C · |g(x)| · |f(y)|`, and the right-hand side is a product of two
`L¹` functions on two probability spaces.

DERIVED: the `2`s are the `L²` exponent; `C` is the caller's kernel bound. -/
theorem integrable_kernel_pair {K : X → Y → ℝ} {C : ℝ} (hK : Measurable (Function.uncurry K))
    (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (f : Lp ℝ 2 ν) (g : Lp ℝ 2 μ) :
    Integrable (Function.uncurry
      (fun (x : X) (y : Y) => (g : X → ℝ) x * (K x y * (f : Y → ℝ) y))) (μ.prod ν) := by
  show Integrable
    (fun z : X × Y => (g : X → ℝ) z.1 * (K z.1 z.2 * (f : Y → ℝ) z.2)) (μ.prod ν)
  have hgi : Integrable (fun x => |(g : X → ℝ) x|) μ :=
    ((Lp.memLp g).integrable one_le_two).abs
  have hfi : Integrable (fun y => |(f : Y → ℝ) y|) ν :=
    ((Lp.memLp f).integrable one_le_two).abs
  have hprod : Integrable
      (fun z : X × Y => |(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) (μ.prod ν) :=
    hgi.mul_prod hfi
  have hm : StronglyMeasurable
      (fun z : X × Y => (g : X → ℝ) z.1 * (K z.1 z.2 * (f : Y → ℝ) z.2)) :=
    ((Lp.stronglyMeasurable g).comp_measurable measurable_fst).mul
      (hK.stronglyMeasurable.mul ((Lp.stronglyMeasurable f).comp_measurable measurable_snd))
  refine Integrable.mono' (hprod.const_mul C) hm.aestronglyMeasurable
    (Filter.Eventually.of_forall (fun z => ?_))
  rw [Real.norm_eq_abs, abs_mul, abs_mul]
  calc |(g : X → ℝ) z.1| * (|K z.1 z.2| * |(f : Y → ℝ) z.2|)
      = (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) * |K z.1 z.2| := by ring
    _ ≤ (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) * C :=
        mul_le_mul_of_nonneg_left (hKb _ _) (mul_nonneg (abs_nonneg _) (abs_nonneg _))
    _ = C * (|(g : X → ℝ) z.1| * |(f : Y → ℝ) z.2|) := by ring

/-- The adjoint of a kernel operator is the operator of the transposed kernel.

It identifies `T†` concretely rather than asserting that it exists, which turns self-adjointness of
`T` into symmetry of `K`.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on `C`; `C` is
the caller's kernel bound. -/
theorem adjoint_kernelCLM (K : X → Y → ℝ) (C : ℝ) (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C) (μ : Measure X) (ν : Measure Y)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] :
    ContinuousLinearMap.adjoint (kernelCLM K C hK hC0 hKb μ ν)
      = kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
          (abs_kernelTranspose_le hKb) ν μ := by
  refine ContinuousLinearMap.ext (fun g => ?_)
  refine ext_inner_left ℝ (fun v => ?_)
  rw [ContinuousLinearMap.adjoint_inner_right,
    inner_kernelCLM_left K C hK hC0 hKb μ ν v g]
  have hR : (inner ℝ v (kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
        (abs_kernelTranspose_le hKb) ν μ g) : ℝ)
      = ∫ y, ∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ ∂ν := by
    rw [real_inner_Lp]
    refine integral_congr_ae ?_
    filter_upwards [coeFn_kernelCLM (kernelTranspose K) C (measurable_kernelTranspose hK) hC0
      (abs_kernelTranspose_le hKb) ν μ g] with y hy
    rw [hy]
    simp only [kernelFun, kernelTranspose]
    have hstep : (∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ)
        = (∫ x, K x y * (g : X → ℝ) x ∂μ) * (v : Y → ℝ) y := by
      have h0 : (∫ x, (g : X → ℝ) x * (K x y * (v : Y → ℝ) y) ∂μ)
          = ∫ x, (K x y * (g : X → ℝ) x) * (v : Y → ℝ) y ∂μ :=
        integral_congr_ae (Filter.Eventually.of_forall (fun x => by ring))
      rw [h0, integral_mul_const]
    rw [hstep]
    ring
  rw [hR]
  exact integral_integral_swap (integrable_kernel_pair hK hKb μ ν v g)

/-- The operator is determined by the kernel, the proof arguments being irrelevant.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on the kernel
bound `C`. -/
theorem kernelCLM_congr {K K' : X → Y → ℝ} {C : ℝ} (hK : Measurable (Function.uncurry K))
    (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C)
    (hK' : Measurable (Function.uncurry K')) (hKb' : ∀ x y, |K' x y| ≤ C)
    (μ : Measure X) (ν : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (h : K = K') :
    kernelCLM K C hK hC0 hKb μ ν = kernelCLM K' C hK' hC0 hKb' μ ν := by
  subst h; rfl

end Adjoint

section SelfAdjoint

variable {X : Type*} [MeasurableSpace X]

/-- A symmetric kernel gives a self-adjoint operator. On one space, self-adjointness is exactly
kernel symmetry, through `adjoint_kernelCLM`.

DERIVED: the `2`s are the `L²` exponent; the `0` is the sign condition `hC0` places on `C`; `C` is
the caller's kernel bound. -/
theorem isSelfAdjoint_kernelCLM_of_symm (K : X → X → ℝ) (C : ℝ)
    (hK : Measurable (Function.uncurry K)) (hC0 : 0 ≤ C) (hKb : ∀ x y, |K x y| ≤ C)
    (μ : Measure X) [IsProbabilityMeasure μ] (hsymm : ∀ x y, K x y = K y x) :
    IsSelfAdjoint (kernelCLM K C hK hC0 hKb μ μ) := by
  have hstar : star (kernelCLM K C hK hC0 hKb μ μ)
      = ContinuousLinearMap.adjoint (kernelCLM K C hK hC0 hKb μ μ) :=
    ContinuousLinearMap.star_eq_adjoint _
  have hT : kernelTranspose K = K := by
    funext y x
    exact hsymm x y
  show star (kernelCLM K C hK hC0 hKb μ μ) = _
  rw [hstar, adjoint_kernelCLM K C hK hC0 hKb μ μ]
  exact kernelCLM_congr (measurable_kernelTranspose hK) hC0 (abs_kernelTranspose_le hKb)
    hK hKb μ μ hT

end SelfAdjoint

section L2

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-- `‖g‖² = ∫ g²` in `L²`. -/
theorem norm_sq_eq_integral (g : Lp ℝ 2 μ) : ‖g‖ ^ 2 = ∫ x, (g : X → ℝ) x ^ 2 ∂μ := by
  rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  simp [sq]

end L2

end MassGap.SlabTransferAdjoint

/-
Attribution. The namespace `MassGap.KernelEigen` below is an excerpt of `research/lean/MassGap/KernelEigen.lean`, same work, same
release v0.4.3, same licence. Modified: only lines 21–286 and 289–290 of the original are kept. The lines kept are identical to the original.
-/
namespace MassGap.KernelEigen

open MeasureTheory Real Filter Topology MassGap.SlabKernelOperator
open scoped BoundedContinuousFunction

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k : X → X → ℝ} (hkc : Continuous (Function.uncurry k)) {C : ℝ} (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C)

include hkc in
theorem kmeas : Measurable (Function.uncurry k) := hkc.measurable

include hkc in
/-- A uniform modulus of continuity in the first variable (tube lemma over the compact `X`). -/
theorem modulus {ε : ℝ} (hε : 0 < ε) (x₀ : X) : ∀ᶠ x in 𝓝 x₀, ∀ y, |k x y - k x₀ y| ≤ ε := by
  have h := (isCompact_univ (X := X)).eventually_forall_of_forall_eventually
    (x₀ := x₀) (P := fun x y => |k x y - k x₀ y| ≤ ε) (fun y _ => by
      have h1 := Metric.tendsto_nhds.mp (hkc.tendsto (x₀, y)) (ε / 2) (half_pos hε)
      have hc2 : Continuous fun z : X × X => Function.uncurry k (x₀, z.2) :=
        hkc.comp (continuous_const.prodMk continuous_snd)
      have h2 := Metric.tendsto_nhds.mp (hc2.tendsto (x₀, y)) (ε / 2) (half_pos hε)
      filter_upwards [h1, h2] with z hz1 hz2
      simp only [Function.uncurry, Real.dist_eq] at hz1 hz2
      have : |k z.1 z.2 - k x₀ z.2| ≤ |k z.1 z.2 - k x₀ y| + |k x₀ z.2 - k x₀ y| := by
        calc |k z.1 z.2 - k x₀ z.2| = |(k z.1 z.2 - k x₀ y) - (k x₀ z.2 - k x₀ y)| := by ring_nf
          _ ≤ _ := abs_sub _ _
      linarith)
  filter_upwards [h] with x hx y
  exact hx y (Set.mem_univ y)

include hkc hkb in
theorem kernelFun_sub_le {ε : ℝ} (hε : 0 ≤ ε) (f : Lp ℝ 2 μ) {x x₀ : X}
    (hb : ∀ y, |k x y - k x₀ y| ≤ ε) :
    |kernelFun k μ (f : X → ℝ) x - kernelFun k μ (f : X → ℝ) x₀| ≤ ε * ‖f‖ := by
  have hkm := kmeas hkc
  set D : X → X → ℝ := fun _ y => k x y - k x₀ y
  have hDm : Measurable (Function.uncurry D) :=
    ((hkm.comp (measurable_const.prodMk measurable_snd)).sub
      (hkm.comp (measurable_const.prodMk measurable_snd)))
  have hDb : ∀ a y, |D a y| ≤ ε := fun _ y => hb y
  have hf1 : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
  have e : kernelFun k μ (f : X → ℝ) x - kernelFun k μ (f : X → ℝ) x₀
      = kernelFun D μ (f : X → ℝ) x := by
    unfold kernelFun
    rw [← integral_sub (integrable_row_mul hkm hkb hf1 x) (integrable_row_mul hkm hkb hf1 x₀)]
    congr 1; funext y; simp only [D]; ring
  rw [e]
  exact abs_kernelFun_le hDm hε hDb f x

include hkc hC0 hkb in
theorem continuous_kernelFun (f : Lp ℝ 2 μ) : Continuous (kernelFun k μ (f : X → ℝ)) := by
  rw [continuous_iff_continuousAt]
  intro x₀
  rw [ContinuousAt, Metric.tendsto_nhds]
  intro ε hε
  filter_upwards [modulus hkc (ε := ε / (‖f‖ + 1)) (by positivity) x₀] with x hx
  rw [Real.dist_eq]
  have h := kernelFun_sub_le hkc hkb (by positivity) f hx
  have : ε / (‖f‖ + 1) * ‖f‖ < ε := by
    rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
    nlinarith [norm_nonneg f]
  linarith

/-- The image of `f` as a bounded continuous function. -/
noncomputable def imgBCF (f : Lp ℝ 2 μ) : X →ᵇ ℝ :=
  BoundedContinuousFunction.mkOfCompact ⟨kernelFun k μ (f : X → ℝ), continuous_kernelFun hkc hC0 hkb f⟩

include hkc in
theorem toLp_imgBCF (f : Lp ℝ 2 μ) :
    BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ (imgBCF hkc hC0 hkb f)
      = kernelCLM k C (kmeas hkc) hC0 hkb μ μ f := by
  apply Lp.ext
  filter_upwards [BoundedContinuousFunction.coeFn_toLp (E := ℝ) 2 μ ℝ (imgBCF hkc hC0 hkb f),
    coeFn_kernelCLM k C (kmeas hkc) hC0 hkb μ μ f] with x h1 h2
  rw [h1, h2]; rfl

end MassGap.KernelEigen

namespace MassGap.KernelPower

open MeasureTheory Real MassGap.SlabKernelOperator

variable {X : Type*} [MeasurableSpace X]

/-- Kernel composition. -/
noncomputable def conv (μ : Measure X) (a c : X → X → ℝ) : X → X → ℝ :=
  fun x z => ∫ y, a x y * c y z ∂μ

/-- `iter μ k i = k^{∗(i+1)}`. -/
noncomputable def iter (μ : Measure X) (k : X → X → ℝ) : ℕ → X → X → ℝ
  | 0 => k
  | i + 1 => conv μ k (iter μ k i)

/-- Squared Hilbert–Schmidt norm of a kernel. -/
noncomputable def hs (μ : Measure X) (h : X → X → ℝ) : ℝ := ∫ x, ∫ z, h x z ^ 2 ∂μ ∂μ

/-- A bounded jointly measurable kernel. -/
structure Bdd (h : X → X → ℝ) : Prop where
  meas : Measurable (Function.uncurry h)
  bdd : ∃ C, ∀ x y, |h x y| ≤ C

variable {μ : Measure X} [IsProbabilityMeasure μ]

/-! ## Integrability bookkeeping -/

theorem integrable_of_bdd {α : Type*} [MeasurableSpace α] {ν : Measure α} [IsFiniteMeasure ν]
    {f : α → ℝ} (hm : Measurable f) {C : ℝ} (hb : ∀ x, |f x| ≤ C) : Integrable f ν :=
  Integrable.of_bound hm.aestronglyMeasurable C
    (Filter.Eventually.of_forall fun x => by simpa [Real.norm_eq_abs] using hb x)

theorem measurable_integral_right {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) :
    Measurable (fun x => ∫ y, F x y ∂μ) :=
  (hF.stronglyMeasurable.integral_prod_right' (ν := μ)).measurable

theorem abs_integral_le {f : X → ℝ} {C : ℝ} (hb : ∀ y, |f y| ≤ C) : |∫ y, f y ∂μ| ≤ C := by
  have h := norm_integral_le_of_norm_le_const (μ := μ) (f := f) (C := C)
    (Filter.Eventually.of_forall fun y => by simpa [Real.norm_eq_abs] using hb y)
  simpa [Real.norm_eq_abs] using h

theorem Bdd.row {h : X → X → ℝ} (hh : Bdd h) (x : X) : Measurable (h x) :=
  hh.meas.comp measurable_prodMk_left

theorem Bdd.col {h : X → X → ℝ} (hh : Bdd h) (z : X) : Measurable (fun y => h y z) :=
  hh.meas.comp measurable_prodMk_right

theorem Bdd.add {a c : X → X → ℝ} (ha : Bdd a) (hc : Bdd c) : Bdd (fun x y => a x y + c x y) := by
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  refine ⟨ha.meas.add hc.meas, Ca + Cc, fun x y => ?_⟩
  exact (abs_add_le _ _).trans (add_le_add (hCa x y) (hCc x y))

theorem Bdd.conv {a c : X → X → ℝ} (ha : Bdd a) (hc : Bdd c) : Bdd (conv μ a c) := by
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  refine ⟨?_, Ca * Cc, fun x z => ?_⟩
  · have hm : Measurable (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (ha.meas.comp (measurable_fst.fst.prodMk measurable_snd)).mul
        (hc.meas.comp (measurable_snd.prodMk measurable_fst.snd))
    exact (hm.stronglyMeasurable.integral_prod_right' (ν := μ)).measurable
  · apply abs_integral_le
    intro y
    rw [abs_mul]
    exact mul_le_mul (hCa x y) (hCc y z) (abs_nonneg _) ((abs_nonneg _).trans (hCa x y))

theorem Bdd.iter {k : X → X → ℝ} (hk : Bdd k) : ∀ i, Bdd (iter μ k i)
  | 0 => hk
  | i + 1 => hk.conv (Bdd.iter hk i)

theorem Bdd.mul_swap_integrable {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) {C : ℝ}
    (hb : ∀ x y, |F x y| ≤ C) : Integrable (Function.uncurry F) (μ.prod μ) :=
  integrable_of_bdd hF (fun p => hb p.1 p.2)

theorem swap_bdd {F : X → X → ℝ} (hF : Measurable (Function.uncurry F)) {C : ℝ}
    (hb : ∀ x y, |F x y| ≤ C) :
    ∫ x, ∫ y, F x y ∂μ ∂μ = ∫ y, ∫ x, F x y ∂μ ∂μ :=
  integral_integral_swap (Bdd.mul_swap_integrable hF hb)

/-- `x ↦ ∫ F(x,·)²` is integrable for a bounded measurable kernel. -/
theorem integrable_rowsq {F : X → X → ℝ} (hF : Bdd F) :
    Integrable (fun x => ∫ z, F x z ^ 2 ∂μ) μ := by
  obtain ⟨C, hC⟩ := hF.bdd
  exact integrable_of_bdd (measurable_integral_right (hF.meas.pow_const 2)) (C := C ^ 2)
    (fun x => abs_integral_le fun z => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC x z) 2)

/-- `‖Kᵀ‖²_HS = ‖K‖²_HS`. -/
theorem hs_swap {F : X → X → ℝ} (hF : Bdd F) : hs μ (fun x z => F z x) = hs μ F := by
  obtain ⟨D, hD⟩ := hF.bdd
  exact swap_bdd (μ := μ) (F := fun x z => F z x ^ 2) ((hF.meas.comp measurable_swap).pow_const 2)
    (C := D ^ 2) (fun x z => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hD z x) 2)

/-! ## Associativity and powers -/

theorem conv_assoc {a b c : X → X → ℝ} (ha : Bdd a) (hb : Bdd b) (hc : Bdd c) :
    conv μ a (conv μ b c) = conv μ (conv μ a b) c := by
  funext x w
  obtain ⟨Ca, hCa⟩ := ha.bdd
  obtain ⟨Cb, hCb⟩ := hb.bdd
  obtain ⟨Cc, hCc⟩ := hc.bdd
  have hF : Measurable (Function.uncurry (fun y z => a x y * (b y z * c z w))) :=
    ((ha.row x).comp measurable_fst).mul
      (hb.meas.mul ((hc.col w).comp measurable_snd))
  have hFb : ∀ y z, |a x y * (b y z * c z w)| ≤ Ca * (Cb * Cc) := by
    intro y z
    rw [abs_mul, abs_mul]
    have h0a : 0 ≤ Ca := (abs_nonneg _).trans (hCa x y)
    have h0b : 0 ≤ Cb := (abs_nonneg _).trans (hCb y z)
    exact mul_le_mul (hCa x y) (mul_le_mul (hCb y z) (hCc z w) (abs_nonneg _) h0b)
      (by positivity) h0a
  unfold conv
  calc ∫ y, a x y * (∫ z, b y z * c z w ∂μ) ∂μ
      = ∫ y, ∫ z, a x y * (b y z * c z w) ∂μ ∂μ := by
        congr 1; funext y; rw [integral_const_mul]
    _ = ∫ z, ∫ y, a x y * (b y z * c z w) ∂μ ∂μ := swap_bdd hF hFb
    _ = ∫ z, (∫ y, a x y * b y z ∂μ) * c z w ∂μ := by
        congr 1; funext z; rw [← integral_mul_const]; congr 1; funext y; ring

theorem iter_add {k : X → X → ℝ} (hk : Bdd k) (i l : ℕ) :
    iter μ k (i + l + 1) = conv μ (iter μ k i) (iter μ k l) := by
  induction i with
  | zero => simp [iter]
  | succ i ih =>
    have e : i + 1 + l + 1 = (i + l + 1) + 1 := by omega
    rw [e]
    change conv μ k (iter μ k (i + l + 1)) = conv μ (conv μ k (iter μ k i)) (iter μ k l)
    rw [ih, conv_assoc hk (hk.iter i) (hk.iter l)]


section Operator

variable {k : X → X → ℝ} {C : ℝ} (hkm : Measurable (Function.uncurry k)) (hC0 : 0 ≤ C)
  (hkb : ∀ x y, |k x y| ≤ C)

omit [IsProbabilityMeasure μ] in
/-- `kernelFun` depends on `f` only through its a.e. class. -/
theorem kernelFun_congr {h : X → X → ℝ} {f g : X → ℝ} (hfg : f =ᵐ[μ] g) (x : X) :
    kernelFun h μ f x = kernelFun h μ g x := by
  unfold kernelFun
  refine integral_congr_ae ?_
  filter_upwards [hfg] with y hy
  rw [hy]

end Operator

end MassGap.KernelPower


namespace ChaineHaar

open MeasureTheory

section Raccord

variable {X : Type*} [MeasurableSpace X]

/-- R1. The iterates of `ChaineHaar.Noyau` and those of `KernelPower` coincide. -/
theorem iter_eq_kernelPower (μ : Measure X) (k : X → X → ℝ) (i : ℕ) :
    Noyau.iter μ k i = MassGap.KernelPower.iter μ k i := by
  induction i with
  | zero => rfl
  | succ i ih => exact congrArg (Noyau.conv μ k) ih

/-- R2. The Hilbert–Schmidt norms of `ChaineHaar.Noyau` and of `KernelPower` coincide. -/
theorem hs_eq_kernelPower (μ : Measure X) (h : X → X → ℝ) :
    Noyau.hs μ h = MassGap.KernelPower.hs μ h := by
  rfl

/-- R3. A kernel with `Noyau.Borne` satisfies `KernelPower.Bdd`. -/
theorem bdd_of_borne {k : X → X → ℝ} (hk : Noyau.Borne k) : MassGap.KernelPower.Bdd k := by
  exact ⟨hk.mes, hk.borne⟩


end Raccord

end ChaineHaar

namespace Haar3.Aire.Flux
open MeasureTheory ChaineHaar
section Abstrait

variable {X : Type*} [MeasurableSpace X]

theorem integrale_quatre {μ : Measure X} {a b c d : X → ℝ} (ha : Integrable a μ) (hb : Integrable b μ)
    (hc : Integrable c μ) (hd : Integrable d μ) (p q r s : ℝ) :
    ∫ y, (p * a y + q * b y + r * c y + s * d y) ∂μ =
      p * (∫ y, a y ∂μ) + q * (∫ y, b y ∂μ) + r * (∫ y, c y ∂μ) + s * ∫ y, d y ∂μ := by
  have h1 : Integrable (fun y => p * a y + q * b y) μ := (ha.const_mul p).add (hb.const_mul q)
  have h2 : Integrable (fun y => p * a y + q * b y + r * c y) μ := h1.add (hc.const_mul r)
  rw [integral_add h2 (hd.const_mul s), integral_add h1 (hc.const_mul r),
    integral_add (ha.const_mul p) (hb.const_mul q)]
  simp only [integral_const_mul]

/-- Trace of a cycle whose starting step has its left argument transformed by `f`. -/
theorem cyc_tordu (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ} (hK : Noyau.Borne K)
    {f : X → X} (hf : Measurable f) (m : ℕ) :
    ∫ W : Fin (m + 1) → X, ∏ t, K (if t.val = 0 then f (W t) else W t) (W (finRotate (m + 1) t))
        ∂(Measure.pi fun _ => μ) = ∫ x, Noyau.iter μ K m (f x) x ∂μ := by
  let F : (Fin (m + 1) → X) → ℝ :=
    fun W => ∏ t, K (if t.val = 0 then f (W t) else W t) (W (finRotate (m + 1) t))
  have hm : Measurable F := by
    refine Noyau.mes_prod_aux fun t => Noyau.paire_mes hK ?_ (measurable_pi_apply _)
    by_cases ht : t.val = 0
    · simp only [ht, if_true]
      exact hf.comp (measurable_pi_apply t)
    · simp only [ht, if_false]
      exact measurable_pi_apply t
  obtain ⟨C, hC⟩ := hK.borne
  have hb (W : Fin (m + 1) → X) : |F W| ≤ C ^ Fintype.card (Fin (m + 1)) :=
    Noyau.abs_prod_borne_aux _ C fun t => hC _ _
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) = _
  rw [Noyau.pi_split_fubini_aux μ hm _ hb]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  show (∫ V : Fin m → X, F (Noyau.ajout_g x V) ∂(Measure.pi fun _ => μ)) = _
  show _ = Noyau.iter μ K m (f x) x
  rw [← Noyau.chemin_integral_aux μ hK m (f x) x]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  show F (Noyau.ajout_g x V) = Noyau.chemin K (f x) x V
  have h2 (i : Fin (m + 1)) : Noyau.ajout_g x V (finRotate (m + 1) i) = Noyau.ajout_d V x i := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · simp only [Noyau.rotation_last_aux, Noyau.ajout_g_zero_aux, Noyau.ajout_d_last_aux]
    · simp only [Noyau.rotation_cast_aux, Noyau.ajout_g_succ_aux, Noyau.ajout_d_cast_aux]
  have h1 (i : Fin (m + 1)) : (if i.val = 0 then f (Noyau.ajout_g x V i) else Noyau.ajout_g x V i) =
      Noyau.ajout_g (f x) V i := by
    refine Fin.cases ?_ (fun t => ?_) i
    · simp [Noyau.ajout_g_zero_aux]
    · simp [Noyau.ajout_g_succ_aux]
  show (∏ t, K (if t.val = 0 then f (Noyau.ajout_g x V t) else Noyau.ajout_g x V t)
    (Noyau.ajout_g x V (finRotate (m + 1) t))) = _
  simp only [h1, h2]
  rfl

/-- Part of sign `s` (`s = 1` even, `s = -1` odd) of a kernel under a transformation of the left argument. -/
def partie (f : X → X) (K : X → X → ℝ) (s : ℝ) : X → X → ℝ := fun x y => (K x y + s * K (f x) y) / 2

theorem partie_borne {f : X → X} (hf : Measurable f) {K : X → X → ℝ} (hK : Noyau.Borne K) (s : ℝ) :
    Noyau.Borne (partie f K s) := by
  obtain ⟨C, hC⟩ := hK.borne
  refine ⟨?_, (C + |s| * C) / 2, fun x y => ?_⟩
  · exact (hK.mes.add ((Noyau.paire_mes hK (hf.comp measurable_fst) measurable_snd).const_mul s)).div_const 2
  · unfold partie
    rw [abs_div, abs_two]
    refine div_le_div_of_nonneg_right ((abs_add_le _ _).trans (add_le_add (hC _ _) ?_)) zero_le_two
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left (hC _ _) (abs_nonneg _)

theorem partie_symm {f : X → X} (hff : ∀ x, f (f x) = x) {K : X → X → ℝ} (hsym : ∀ x y, K x y = K y x)
    (hKf : ∀ x y, K (f x) (f y) = K x y) (s : ℝ) (x y : X) : partie f K s x y = partie f K s y x := by
  unfold partie
  have h : K (f x) y = K (f y) x := by
    rw [← hKf (f x) y, hff, hsym]
  rw [hsym x y, h]

/-- The iterates of the part of sign `s` are the parts of sign `s` of the iterates. -/
theorem iter_partie (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ} (hK : Noyau.Borne K)
    {f : X → X} (hf : MeasurePreserving f μ μ) (hff : ∀ x, f (f x) = x)
    (hKf : ∀ x y, K (f x) (f y) = K x y) {s : ℝ} (hs : s * s = 1) (m : ℕ) (x z : X) :
    Noyau.iter μ (partie f K s) m x z = (Noyau.iter μ K m x z + s * Noyau.iter μ K m (f x) z) / 2 := by
  induction m generalizing x with
  | zero => rfl
  | succ m ih =>
    have hI := Noyau.iter_borne_aux μ hK m
    obtain ⟨C, hC0, hC⟩ := Noyau.borne_positive hK
    obtain ⟨D, hD0, hD⟩ := Noyau.borne_positive hI
    let e : X ≃ᵐ X := ⟨⟨f, f, hff, hff⟩, hf.measurable, hf.measurable⟩
    have hsub (g : X → ℝ) : ∫ y, g (f y) ∂μ = ∫ y, g y ∂μ :=
      MeasurePreserving.integral_comp' (f := e) hf g
    have hKf' (x y : X) : K x (f y) = K (f x) y := by rw [← hKf x (f y), hff]
    have i1 (u : X) : Integrable (fun y => K u y * Noyau.iter μ K m y z) μ :=
      Noyau.integrable_borne_aux μ ((Noyau.paire_mes hK measurable_const measurable_id).mul
        (Noyau.paire_mes hI measurable_id measurable_const)) (C * D) fun y => by
          rw [abs_mul]; exact mul_le_mul (hC _ _) (hD _ _) (abs_nonneg _) hC0
    have i2 (u : X) : Integrable (fun y => K u y * Noyau.iter μ K m (f y) z) μ :=
      Noyau.integrable_borne_aux μ ((Noyau.paire_mes hK measurable_const measurable_id).mul
        (Noyau.paire_mes hI hf.measurable measurable_const)) (C * D) fun y => by
          rw [abs_mul]; exact mul_le_mul (hC _ _) (hD _ _) (abs_nonneg _) hC0
    have e1 (u : X) : ∫ y, K u y * Noyau.iter μ K m (f y) z ∂μ = ∫ y, K (f u) y * Noyau.iter μ K m y z ∂μ := by
      rw [← hsub (fun y => K (f u) y * Noyau.iter μ K m y z)]
      refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
      show K u y * _ = K (f u) (f y) * _
      rw [hKf]
    show ∫ y, partie f K s x y * Noyau.iter μ (partie f K s) m y z ∂μ =
      ((∫ y, K x y * Noyau.iter μ K m y z ∂μ) + s * ∫ y, K (f x) y * Noyau.iter μ K m y z ∂μ) / 2
    have h4 : (fun y => partie f K s x y * Noyau.iter μ (partie f K s) m y z) = fun y =>
        (1 / 4 : ℝ) * (K x y * Noyau.iter μ K m y z) + (s / 4) * (K x y * Noyau.iter μ K m (f y) z) +
          (s / 4) * (K (f x) y * Noyau.iter μ K m y z) + (s * s / 4) * (K (f x) y * Noyau.iter μ K m (f y) z) := by
      funext y
      rw [ih y]
      unfold partie
      ring
    rw [h4, integrale_quatre (i1 x) (i2 x) (i1 (f x)) (i2 (f x)), e1 x, e1 (f x), hff, hs]
    ring

/-- Trace of the part of sign `s`. -/
theorem cyc_partie (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ} (hK : Noyau.Borne K)
    {f : X → X} (hf : MeasurePreserving f μ μ) (hff : ∀ x, f (f x) = x)
    (hKf : ∀ x y, K (f x) (f y) = K x y) {s : ℝ} (hs : s * s = 1) (m : ℕ) :
    Noyau.cyc μ (partie f K s) (m + 1) =
      (Noyau.cyc μ K (m + 1) + s * ∫ x, Noyau.iter μ K m (f x) x ∂μ) / 2 := by
  have hI := Noyau.iter_borne_aux μ hK m
  obtain ⟨D, hD⟩ := hI.borne
  have i1 : Integrable (fun x => Noyau.iter μ K m x x) μ :=
    Noyau.integrable_borne_aux μ (Noyau.paire_mes hI measurable_id measurable_id) D fun y => hD _ _
  have i2 : Integrable (fun x => Noyau.iter μ K m (f x) x) μ :=
    Noyau.integrable_borne_aux μ (Noyau.paire_mes hI hf.measurable measurable_id) D fun y => hD _ _
  rw [Noyau.cyc_succ_aux μ (partie_borne hf.measurable hK s), Noyau.cyc_succ_aux μ hK]
  simp only [iter_partie μ hK hf hff hKf hs]
  rw [integral_div, integral_add i1 (i2.const_mul s), integral_const_mul]


end Abstrait
end Haar3.Aire.Flux

namespace OneBox

open MeasureTheory ChaineHaar MassGap.SlabKernelOperator MassGap.KernelEigen

/-! ## Hilbert bases of eigenvectors -/

section Hilbert

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- A vector orthogonal to a Hilbert basis is zero. -/
theorem eq_zero_of_basis {J : Type*} (b : HilbertBasis J ℝ E) {v : E} (h : ∀ j, inner ℝ (b j) v = 0) : v = 0 := by
  have h1 := b.hasSum_inner_mul_inner v v
  simp only [h, mul_zero] at h1
  exact inner_self_eq_zero.1 (h1.unique hasSum_zero)

/-- A compact symmetric operator has a Hilbert basis of eigenvectors. -/
theorem exists_eigenbasis [CompleteSpace E] (T : E →L[ℝ] E) (hc : IsCompactOperator T) (hs : (T : E →ₗ[ℝ] E).IsSymmetric) :
    ∃ (J : Type) (b : HilbertBasis J ℝ E) (l : J → ℝ), ∀ j, T (b j) = l j • b j := by
  have hbot := ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hc hs
  have hcl : ∀ m : ℝ, IsClosed ((Module.End.eigenspace (T : E →ₗ[ℝ] E) m : Submodule ℝ E) : Set E) := fun m => by
    have : ((Module.End.eigenspace (T : E →ₗ[ℝ] E) m : Submodule ℝ E) : Set E) = {v | T v = m • v} := by
      ext v; simp
    rw [this]
    exact isClosed_eq T.continuous (continuous_const_smul m)
  have hcomp : ∀ m : ℝ, CompleteSpace (Module.End.eigenspace (T : E →ₗ[ℝ] E) m) := fun m => (hcl m).completeSpace_coe
  choose w B hB using fun m : ℝ => exists_hilbertBasis ℝ (Module.End.eigenspace (T : E →ₗ[ℝ] E) m)
  have ho := hs.orthogonalFamily_eigenspaces.orthonormal_sigma_orthonormal (v_family := fun m => B m) fun m => (B m).orthonormal
  refine ⟨Σ m : ℝ, w m, HilbertBasis.mkOfOrthogonalEqBot ho ?_, fun a => a.1, fun a => ?_⟩
  · rw [Submodule.eq_bot_iff]
    intro v hv
    have hv' : ∀ a : Σ m : ℝ, w m, inner ℝ ((B a.1 a.2 : Module.End.eigenspace (T : E →ₗ[ℝ] E) a.1) : E) v = 0 := fun a =>
      (Submodule.mem_orthogonal _ v).1 hv _ (Submodule.subset_span ⟨a, rfl⟩)
    have hall : v ∈ (⨆ m, Module.End.eigenspace (T : E →ₗ[ℝ] E) m)ᗮ := by
      rw [Submodule.mem_orthogonal]
      intro u hu
      refine Submodule.iSup_induction _ (motive := fun u => inner ℝ u v = 0) hu (fun m x hx => ?_) (inner_zero_left _) fun x y hx hy => by rw [inner_add_left, hx, hy, add_zero]
      -- `v` is orthogonal to the eigenspace: its projection is orthogonal to a Hilbert basis
      have p0 : (Module.End.eigenspace (T : E →ₗ[ℝ] E) m).orthogonalProjectionOnto v = 0 := by
        exact eq_zero_of_basis (B m) fun j => (Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left _ v).trans (hv' ⟨m, j⟩)
      have := Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left (K := Module.End.eigenspace (T : E →ₗ[ℝ] E) m) ⟨x, hx⟩ v
      rw [← this, p0, inner_zero_right]
    rw [hbot] at hall
    exact (Submodule.mem_bot ℝ).1 hall
  · rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
    exact Module.End.mem_eigenspace_iff.1 (B a.1 a.2).2

/-- A Hilbert basis of a separable space is countable. -/
theorem countable_basis {J : Type*} (b : HilbertBasis J ℝ E) [TopologicalSpace.SeparableSpace E] : Countable J := by
  refine Pairwise.countable_of_isOpen_disjoint (s := fun j => Metric.ball (b j) (1 / 2)) (fun i j hij => ?_) (fun _ => Metric.isOpen_ball) fun j => ⟨b j, Metric.mem_ball_self (by norm_num)⟩
  refine Metric.ball_disjoint_ball ?_
  have h1 : ‖b i - b j‖ ^ 2 = 2 := by
    rw [@norm_sub_sq_real, b.orthonormal.2 hij, b.orthonormal.1 i, b.orthonormal.1 j]
    norm_num
  rw [dist_eq_norm]
  nlinarith [norm_nonneg (b i - b j)]

end Hilbert

/-! ## The operator of a continuous kernel -/

section Kernel

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {K : X → X → ℝ} (hc : Continuous (Function.uncurry K)) {C : ℝ} (hC0 : 0 ≤ C) (hCb : ∀ x y, |K x y| ≤ C)

include hc in
/-- The integral operator of a continuous kernel on a compact space is compact (Arzelà–Ascoli). The proof adapts `MassGap.KernelEigen.exists_subseq` (Entroptics Mass Gap, I. J. Sessford, v0.4.3, Apache-2.0;
see `NOTICE`). -/
theorem kernel_compact : IsCompactOperator (kernelCLM K C (kmeas hc) hC0 hCb μ μ) := by
  rw [isCompactOperator_iff_exists_mem_nhds_image_subset_compact]
  set G : Lp ℝ 2 μ → BoundedContinuousFunction X ℝ := fun f => imgBCF hc hC0 hCb f with hG
  set A : Set (BoundedContinuousFunction X ℝ) := G '' Metric.closedBall 0 1 with hA
  have hin : ∀ (g : BoundedContinuousFunction X ℝ) (x : X), g ∈ A → g x ∈ Set.Icc (-C) C := by
    rintro g x ⟨f, hf, rfl⟩
    have h1 := abs_kernelFun_le (kmeas hc) hC0 hCb f x
    have h2 : ‖f‖ ≤ 1 := by simpa using hf
    exact abs_le.1 (h1.trans (by nlinarith [norm_nonneg f]))
  have heq : Equicontinuous fun g : A => ⇑(g : BoundedContinuousFunction X ℝ) := by
    intro x₀
    rw [Metric.equicontinuousAt_iff_right]
    intro ε hε
    filter_upwards [modulus hc (ε := ε / 2) (by positivity) x₀] with x hx
    rintro ⟨g, f, hf, rfl⟩
    have h1 := kernelFun_sub_le (μ := μ) hc hCb (by positivity) f hx
    have h2 : ‖f‖ ≤ 1 := by simpa using hf
    change dist (kernelFun K μ (f : X → ℝ) x₀) (kernelFun K μ (f : X → ℝ) x) < ε
    rw [Real.dist_eq, abs_sub_comm]
    nlinarith [norm_nonneg f]
  have hcpt := BoundedContinuousFunction.arzela_ascoli (Set.Icc (-C) C) isCompact_Icc A hin heq
  refine ⟨Metric.closedBall 0 1, Metric.closedBall_mem_nhds 0 one_pos, _, hcpt.image (BoundedContinuousFunction.toLp (E := ℝ) 2 μ ℝ).continuous, ?_⟩
  rintro _ ⟨f, hf, rfl⟩
  exact ⟨G f, subset_closure ⟨f, hf, rfl⟩, toLp_imgBCF hc hC0 hCb f⟩

omit [CompactSpace X] [BorelSpace X] in
/-- Its powers are the operators of the iterated kernels, at the level of functions: on an eigenvector `f` with the eigenvalue `l`, the iterated kernel gives `l ^ (i + 1) f`. -/
theorem kernelFun_iter (hk : Noyau.Borne K) {f : Lp ℝ 2 μ} {l : ℝ} (hf : kernelFun K μ (f : X → ℝ) =ᵐ[μ] fun x => l * (f : X → ℝ) x) (i : ℕ) :
    kernelFun (Noyau.iter μ K i) μ (f : X → ℝ) =ᵐ[μ] fun x => l ^ (i + 1) * (f : X → ℝ) x := by
  induction i with
  | zero =>
    change kernelFun K μ (f : X → ℝ) =ᵐ[μ] _
    simpa using hf
  | succ i ih =>
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ K i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
    obtain ⟨C, hC⟩ := hk.borne
    obtain ⟨D, hD⟩ := hI.bdd
    have hfi : Integrable (f : X → ℝ) μ := (Lp.memLp f).integrable one_le_two
    have step : ∀ x, kernelFun (Noyau.iter μ K (i + 1)) μ (f : X → ℝ) x = kernelFun K μ (kernelFun (Noyau.iter μ K i) μ (f : X → ℝ)) x := fun x => by
      change ∫ y, (∫ t, K x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ t, K x t * (∫ y, Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ) ∂μ
      have hint : Integrable (fun p : X × X => K x p.2 * Noyau.iter μ K i p.2 p.1 * (f : X → ℝ) p.1) (μ.prod μ) := by
        have h1 : Integrable (fun p : X × X => (f : X → ℝ) p.1) (μ.prod μ) := hfi.comp_fst μ
        refine h1.bdd_mul (c := C * D) ?_ (Filter.Eventually.of_forall fun p => ?_)
        · exact ((hk.mes.comp (measurable_const.prodMk measurable_snd)).mul (hI.meas.comp measurable_swap)).aestronglyMeasurable
        · rw [Real.norm_eq_abs, abs_mul]
          exact mul_le_mul (hC _ _) (hD _ _) (abs_nonneg _) ((abs_nonneg _).trans (hC x x))
      calc ∫ y, (∫ t, K x t * Noyau.iter μ K i t y ∂μ) * (f : X → ℝ) y ∂μ = ∫ y, ∫ t, K x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := by
            simp only [integral_mul_const]
        _ = ∫ t, ∫ y, K x t * Noyau.iter μ K i t y * (f : X → ℝ) y ∂μ ∂μ := integral_integral_swap hint
        _ = _ := by simp only [mul_assoc, integral_const_mul]
    have e1 : kernelFun (Noyau.iter μ K (i + 1)) μ (f : X → ℝ) = fun x => l ^ (i + 1) * kernelFun K μ (f : X → ℝ) x := by
      funext x
      rw [step x, MassGap.KernelPower.kernelFun_congr ih x]
      unfold kernelFun
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
      ring
    rw [e1]
    filter_upwards [hf] with x hx
    rw [hx]
    ring

omit [CompactSpace X] [BorelSpace X] in
/-- The square of the norm of a kernel in `L²(μ ⊗ μ)` is the sum of the squares of the norms of the images of a Hilbert basis. -/
theorem hasSum_hs {R : X → X → ℝ} (hR : Noyau.Borne R) {J : Type} [Countable J] (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) :
    HasSum (fun j => ∫ x, kernelFun R μ (b j : X → ℝ) x ^ 2 ∂μ) (Noyau.hs μ R) := by
  obtain ⟨D₀, hD₀⟩ := hR.borne
  obtain ⟨D, hD0, hD⟩ : ∃ D : ℝ, 0 ≤ D ∧ ∀ x y, |R x y| ≤ D := ⟨max D₀ 0, le_max_right _ _, fun x y => (hD₀ x y).trans (le_max_left _ _)⟩
  -- Parseval for each row
  have row : ∀ x, HasSum (fun j => kernelFun R μ (b j : X → ℝ) x ^ 2) (∫ y, R x y ^ 2 ∂μ) := fun x => by
    have hm : MemLp (R x) 2 μ := memLp_row hR.mes hD μ x
    have h1 := b.hasSum_inner_mul_inner (hm.toLp (R x)) (hm.toLp (R x))
    have h2 : ∀ g : Lp ℝ 2 μ, inner ℝ (hm.toLp (R x)) g = kernelFun R μ (g : X → ℝ) x := fun g => by
      rw [L2.inner_def]
      unfold kernelFun
      refine integral_congr_ae ?_
      filter_upwards [hm.coeFn_toLp] with y hy
      rw [hy]
      simp [mul_comm]
    have h3 : inner ℝ (hm.toLp (R x)) (hm.toLp (R x)) = ∫ y, R x y ^ 2 ∂μ := by
      rw [h2]
      unfold kernelFun
      refine integral_congr_ae ?_
      filter_upwards [hm.coeFn_toLp] with y hy
      rw [hy, pow_two]
    rw [h3] at h1
    refine h1.congr_fun fun j => ?_
    have e1 := h2 (b j)
    have e2 : inner ℝ (b j) (hm.toLp (R x)) = kernelFun R μ (b j : X → ℝ) x := (real_inner_comm _ _).trans e1
    rw [e1, e2, pow_two]
  have hmeas : ∀ j, StronglyMeasurable (kernelFun R μ (b j : X → ℝ)) := fun j => stronglyMeasurable_kernelFun hR.mes (b j)
  have hbd : ∀ j x, |kernelFun R μ (b j : X → ℝ) x| ≤ D := fun j x => by
    have := abs_kernelFun_le hR.mes hD0 hD (b j) x
    rwa [b.orthonormal.1 j, mul_one] at this
  have hint : ∀ j, Integrable (fun x => kernelFun R μ (b j : X → ℝ) x ^ 2) μ := fun j =>
    MassGap.KernelPower.integrable_of_bdd ((hmeas j).measurable.pow_const 2) (C := D ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hbd j x) 2
  have hrow : Integrable (fun x => ∫ y, R x y ^ 2 ∂μ) μ := by
    refine MassGap.KernelPower.integrable_of_bdd (MassGap.KernelPower.measurable_integral_right (F := fun x y => R x y ^ 2) (hR.mes.pow_const 2)) (C := D ^ 2) fun x => ?_
    exact MassGap.KernelPower.abs_integral_le fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hD x y) 2
  have hsm : Summable fun j => ∫ x, ‖kernelFun R μ (b j : X → ℝ) x ^ 2‖ ∂μ := by
    refine summable_of_sum_le (c := ∫ x, ∫ y, R x y ^ 2 ∂μ ∂μ) (fun j => integral_nonneg fun x => norm_nonneg _) fun s => ?_
    have e : ∀ j x, ‖kernelFun R μ (b j : X → ℝ) x ^ 2‖ = kernelFun R μ (b j : X → ℝ) x ^ 2 := fun j x => by rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    simp only [e]
    rw [← integral_finsetSum s fun j _ => hint j]
    exact integral_mono (integrable_finsetSum s fun j _ => hint j) hrow fun x => sum_le_hasSum s (fun j _ => sq_nonneg _) (row x)
  have h := hasSum_integral_of_summable_integral_norm hint hsm
  have e : (∫ x, ∑' j, kernelFun R μ (b j : X → ℝ) x ^ 2 ∂μ) = Noyau.hs μ R := by
    unfold Noyau.hs
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    exact (row x).tsum_eq
  rwa [e] at h

omit [CompactSpace X] [BorelSpace X] in
/-- The scalar product of two kernels in `L²(μ ⊗ μ)`, by polarisation. -/
theorem hasSum_product {R S : X → X → ℝ} (hR : Noyau.Borne R) (hS : Noyau.Borne S) {J : Type} [Countable J] (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) :
    HasSum (fun j => ∫ x, kernelFun R μ (b j : X → ℝ) x * kernelFun S μ (b j : X → ℝ) x ∂μ) (∫ x, ∫ y, R x y * S x y ∂μ ∂μ) := by
  obtain ⟨A, hA⟩ := hR.borne
  obtain ⟨B, hB⟩ := hS.borne
  have hadd : Noyau.Borne fun x y => R x y + S x y := ⟨hR.mes.add hS.mes, A + B, fun x y => (abs_add_le _ _).trans (add_le_add (hA x y) (hB x y))⟩
  have hsub : Noyau.Borne fun x y => R x y - S x y := ⟨hR.mes.sub hS.mes, A + B, fun x y => (abs_sub _ _).trans (add_le_add (hA x y) (hB x y))⟩
  have h := ((hasSum_hs hadd b).sub (hasSum_hs hsub b)).mul_left (1 / 4 : ℝ)
  -- bounded measurable functions
  have ib : ∀ {T : X → X → ℝ}, Noyau.Borne T → ∀ x, Integrable (fun y => T x y) μ := fun {T} hT x => by
    obtain ⟨C, hC⟩ := hT.borne
    exact MassGap.KernelPower.integrable_of_bdd (hT.mes.comp (measurable_const.prodMk measurable_id)) (hC x)
  have fb : ∀ {T : X → X → ℝ}, Noyau.Borne T → ∀ j, Measurable (kernelFun T μ (b j : X → ℝ)) ∧ ∃ C : ℝ, ∀ x, |kernelFun T μ (b j : X → ℝ) x| ≤ C := fun {T} hT j => by
    obtain ⟨C, hC⟩ := hT.borne
    obtain ⟨D, hD0, hD⟩ : ∃ D : ℝ, 0 ≤ D ∧ ∀ x y, |T x y| ≤ D := ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩
    exact ⟨(stronglyMeasurable_kernelFun hT.mes (b j)).measurable, _, abs_kernelFun_le hT.mes hD0 hD (b j)⟩
  have lin : ∀ j x, kernelFun (fun x y => R x y + S x y) μ (b j : X → ℝ) x = kernelFun R μ (b j : X → ℝ) x + kernelFun S μ (b j : X → ℝ) x ∧
      kernelFun (fun x y => R x y - S x y) μ (b j : X → ℝ) x = kernelFun R μ (b j : X → ℝ) x - kernelFun S μ (b j : X → ℝ) x := fun j x => by
    have hi : Integrable (b j : X → ℝ) μ := (Lp.memLp (b j)).integrable one_le_two
    have h1 := integrable_row_mul hR.mes hA hi x
    have h2 := integrable_row_mul hS.mes hB hi x
    unfold kernelFun
    exact ⟨by rw [← integral_add h1 h2]; simp only [add_mul], by rw [← integral_sub h1 h2]; simp only [sub_mul]⟩
  have sq : ∀ {u v : X → ℝ}, Measurable u → Measurable v → (∃ C : ℝ, ∀ x, |u x| ≤ C) → (∃ C : ℝ, ∀ x, |v x| ≤ C) →
      1 / 4 * (∫ x, (u x + v x) ^ 2 ∂μ - ∫ x, (u x - v x) ^ 2 ∂μ) = ∫ x, u x * v x ∂μ := fun {u v} hu hv ⟨C, hC⟩ ⟨D, hD⟩ => by
    have i1 : Integrable (fun x => (u x + v x) ^ 2) μ := MassGap.KernelPower.integrable_of_bdd ((hu.add hv).pow_const 2) (C := (C + D) ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) ((abs_add_le _ _).trans (add_le_add (hC x) (hD x))) 2
    have i2 : Integrable (fun x => (u x - v x) ^ 2) μ := MassGap.KernelPower.integrable_of_bdd ((hu.sub hv).pow_const 2) (C := (C + D) ^ 2) fun x => by
      rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) ((abs_sub _ _).trans (add_le_add (hC x) (hD x))) 2
    rw [← integral_sub i1 i2, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    ring
  have e : 1 / 4 * (Noyau.hs μ (fun x y => R x y + S x y) - Noyau.hs μ fun x y => R x y - S x y) = ∫ x, ∫ y, R x y * S x y ∂μ ∂μ := by
    have m : ∀ {T : X → X → ℝ}, Noyau.Borne T → Integrable (fun x => ∫ y, T x y ^ 2 ∂μ) μ := fun {T} hT => by
      obtain ⟨C, hC⟩ := hT.borne
      refine MassGap.KernelPower.integrable_of_bdd (MassGap.KernelPower.measurable_integral_right (F := fun x y => T x y ^ 2) (hT.mes.pow_const 2)) (C := C ^ 2) fun x => ?_
      exact MassGap.KernelPower.abs_integral_le fun y => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC x y) 2
    unfold Noyau.hs
    rw [← integral_sub (m hadd) (m hsub), ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    exact sq (hR.mes.comp (measurable_const.prodMk measurable_id)) (hS.mes.comp (measurable_const.prodMk measurable_id)) ⟨A, hA x⟩ ⟨B, hB x⟩
  rw [e] at h
  refine h.congr_fun fun j => ?_
  obtain ⟨m1, b1⟩ := fb hR j
  obtain ⟨m2, b2⟩ := fb hS j
  rw [← sq m1 m2 b1 b2]
  simp only [(lin j _).1, (lin j _).2]

/-! ## Traces of powers -/

omit [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [BorelSpace X] in
/-- `Tr K ^ (i + 2) = ∫∫ K ^ (i + 1) (x, y) K (x, y)` for a symmetric kernel. -/
theorem cyc_eq (hk : Noyau.Borne K) (hsym : ∀ x y, K x y = K y x) (i : ℕ) : Noyau.cyc μ K (i + 2) = ∫ x, ∫ y, Noyau.iter μ K i x y * K x y ∂μ ∂μ := by
  have h := Haar3.Aire.Flux.cyc_tordu μ hk measurable_id (i + 1)
  simp only [id, ite_self] at h
  change Noyau.cyc μ K (i + 1 + 1) = _ at h
  rw [show i + 2 = i + 1 + 1 from rfl, h]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  have e : Noyau.iter μ K (i + 1) = MassGap.KernelPower.conv μ (Noyau.iter μ K i) K := by
    have h2 := MassGap.KernelPower.iter_add (μ := μ) (bdd_of_borne hk) i 0
    rw [← iter_eq_kernelPower, ← iter_eq_kernelPower, ← iter_eq_kernelPower] at h2
    exact h2
  change Noyau.iter μ K (i + 1) x x = _
  rw [e]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change Noyau.iter μ K i x y * K y x = _
  rw [hsym y x]

include hc in
/-- **The spectral representation.** The operator of a continuous symmetric kernel has a countable Hilbert basis of eigenvectors `b j`, with real eigenvalues `l j`, and
`Tr K ^ a = ∑ l_j ^ a` for every `a ≥ 2`. -/
theorem exists_spectrum (hsym : ∀ x y, K x y = K y x) :
    ∃ (J : Type) (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) (l : J → ℝ), (∀ j, kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j) = l j • b j) ∧
      ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc μ K a) := by
  have hk : Noyau.Borne K := ⟨kmeas hc, C, hCb⟩
  have hs := (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm K C (kmeas hc) hC0 hCb μ hsym).isSymmetric
  obtain ⟨J, b, l, hl⟩ := exists_eigenbasis _ (kernel_compact (μ := μ) hc hC0 hCb) hs
  have : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  have : SecondCountableTopology (Lp ℝ 2 μ) := Lp.SecondCountableTopology
  have : Countable J := countable_basis b
  refine ⟨J, b, l, hl, fun a ha => ?_⟩
  obtain ⟨i, rfl⟩ := Nat.exists_eq_add_of_le' ha
  have hf : ∀ j, kernelFun K μ (b j : X → ℝ) =ᵐ[μ] fun x => l j * (b j : X → ℝ) x := fun j => by
    filter_upwards [coeFn_kernelCLM K C (kmeas hc) hC0 hCb μ μ (b j), Lp.coeFn_smul (l j) (b j)] with x h1 h2
    rw [← h1, hl j, h2]
    rfl
  have hI : Noyau.Borne (Noyau.iter μ K i) := by
    have := (bdd_of_borne hk).iter (μ := μ) i
    rw [← iter_eq_kernelPower] at this
    exact ⟨this.meas, this.bdd⟩
  rw [cyc_eq hk hsym i]
  refine (hasSum_product hI hk b).congr_fun fun j => ?_
  have h1 : ∫ x, (b j : X → ℝ) x ^ 2 ∂μ = 1 := by
    rw [← MassGap.SlabTransferAdjoint.norm_sq_eq_integral, b.orthonormal.1 j, one_pow]
  calc l j ^ (i + 2) = ∫ x, l j ^ (i + 2) * (b j : X → ℝ) x ^ 2 ∂μ := by rw [integral_const_mul, h1, mul_one]
    _ = ∫ x, kernelFun (Noyau.iter μ K i) μ (b j : X → ℝ) x * kernelFun K μ (b j : X → ℝ) x ∂μ := by
      refine integral_congr_ae ?_
      filter_upwards [kernelFun_iter hk (hf j) i, hf j] with x hx hx'
      rw [hx, hx']
      ring

omit [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
theorem exists_bound [Nonempty X] (hc : Continuous (Function.uncurry K)) : ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |K x y| ≤ C := by
  obtain ⟨p, _, hp⟩ := (isCompact_univ (X := X × X)).exists_isMaxOn Set.univ_nonempty hc.abs.continuousOn
  exact ⟨|Function.uncurry K p|, abs_nonneg _, fun x y => isMaxOn_iff.mp hp (x, y) (Set.mem_univ _)⟩

end Kernel

end OneBox


namespace YM.Copies
open MeasureTheory ChaineHaar PlanLean2

/-- **The states which are even under an involution.** For a continuous symmetric kernel `K` on a compact space and a
measure-preserving involution `J` which commutes with it, there are numbers `t j ≥ 0`, with summable squares, such that
the half sum of the trace of the power `a` of `K` and of the same trace with one insertion of `J` is the sum of the
`t j ^ a`, for every even `a > 0`. -/
theorem trace_projected {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X]
    [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ} (hc : Continuous (Function.uncurry K))
    (hsym : ∀ x y, K x y = K y x) {J : X → X} (hJc : Continuous J) (hJ : MeasurePreserving J μ μ)
    (hJJ : ∀ x, J (J x) = x) (hKJ : ∀ x y, K (J x) (J y) = K x y) :
    ∃ (I : Type) (t : I → ℝ), (∀ i, 0 ≤ t i) ∧ (∀ a : ℕ, Even a → 0 < a →
      HasSum (fun i => t i ^ a) ((traceTordue μ K id a + traceTordue μ K J a) / 2)) := by
  haveI : Nonempty X := nonempty_of_isProbabilityMeasure μ
  let R := Haar3.Aire.Flux.partie J K 1
  have hR : Continuous (Function.uncurry R) := by
    have h1 : Continuous fun p : X × X => K (J p.1) p.2 := hc.comp ((hJc.comp continuous_fst).prodMk continuous_snd)
    exact (hc.add (continuous_const.mul h1)).div_const 2
  have hRs : ∀ x y, R x y = R y x := Haar3.Aire.Flux.partie_symm hJJ hsym hKJ 1
  obtain ⟨C, hC0, hCb⟩ := OneBox.exists_bound hR
  obtain ⟨I, b, l, -, h⟩ := OneBox.exists_spectrum (μ := μ) hR hC0 hCb hRs
  obtain ⟨D, -, hDb⟩ := OneBox.exists_bound hc
  have hK : Noyau.Borne K := ⟨hc.measurable, D, hDb⟩
  refine ⟨I, fun i => |l i|, fun i => abs_nonneg _, fun a ha h0 => ?_⟩
  obtain ⟨m, rfl⟩ : ∃ m, a = m + 1 := ⟨a - 1, by omega⟩
  have h2 : 2 ≤ m + 1 := by obtain ⟨r, hr⟩ := ha; omega
  have hs := h (m+1) h2
  have e1 : Noyau.cyc μ R (m+1) = (traceTordue μ K id (m+1) + traceTordue μ K J (m+1)) / 2 := by
    have h1 := Haar3.Aire.Flux.cyc_partie μ hK hJ hJJ hKJ (s := 1) (by norm_num) m
    have h3 : traceTordue μ K J (m+1) = ∫ x, Noyau.iter μ K m (J x) x ∂μ := Haar3.Aire.Flux.cyc_tordu μ hK hJ.measurable m
    have h4 : traceTordue μ K id (m+1) = Noyau.cyc μ K (m+1) := traceTordue_id μ K (m+1)
    rw [h3, h4]; rw [one_mul] at h1; exact h1
  rw [e1] at hs
  simpa only [ha.pow_abs] using hs
end YM.Copies
#print axioms YM.Copies.trace_projected
