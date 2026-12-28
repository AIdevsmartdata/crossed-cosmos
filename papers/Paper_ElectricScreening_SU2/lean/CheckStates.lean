/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.
-/
import CheckStatement
import StatementStates

/-! # Check: the statement of `StatementStates.lean`, written with matrices, is proved by the files of the folder `Ecran`, written with unit quaternions

`Ecran.theoreme_1_1` is the theorem for fields of unit quaternions. The isomorphism of `CheckStatement.lean` between unit quaternions and matrices, applied to each link and to each site, carries it
to fields of matrices. The last part shows that the bound is not empty. -/

open MeasureTheory Filter Topology
open scoped ComplexConjugate

noncomputable section

namespace CheckStates

open CheckStatement (toMatrix toMatrix_apply toMatrix_continuous integral_field weight_toMatrix coord_toMatrix rate_eq)
open ElectricScreening

variable {d : ℕ}

/-! ## Fields of unit quaternions and fields of matrices on `ℤ^d` -/

/-- A field of unit quaternions on `ℤ^d`, seen with matrices. -/
def field : Ecran.ChampZ d ≃ᵐ ZField d :=
  MeasurableEquiv.prodCongr (MeasurableEquiv.piCongrRight fun _ : Ecran.LienZ d => toMatrix) (MeasurableEquiv.piCongrRight fun _ : Ecran.SiteZ d => toMatrix)

theorem field_continuous : Continuous (field : Ecran.ChampZ d → ZField d) :=
  (continuous_pi fun l => toMatrix_continuous.comp ((continuous_apply l).comp continuous_fst)).prodMk
    (continuous_pi fun x => toMatrix_continuous.comp ((continuous_apply x).comp continuous_snd))

theorem toMatrix_symm_continuous : Continuous toMatrix.symm :=
  (Continuous.homeoOfEquivCompactToT2 (f := Ecran.Fidelite.versMatrices.toEquiv) toMatrix_continuous).symm.continuous

theorem field_symm_continuous : Continuous (field.symm : ZField d → Ecran.ChampZ d) :=
  (continuous_pi fun l => toMatrix_symm_continuous.comp ((continuous_apply l).comp continuous_fst)).prodMk
    (continuous_pi fun x => toMatrix_symm_continuous.comp ((continuous_apply x).comp continuous_snd))

theorem field_shift (z : ZSite d) (ω : Ecran.ChampZ d) : field (Ecran.decale z ω) = shift z (field ω) := rfl

theorem field_timeReflect (ω : Ecran.ChampZ d) : field (Ecran.JZ ω) = timeReflect (field ω) := by
  refine Prod.ext rfl (funext fun x => ?_)
  change toMatrix (ω.2 x)⁻¹ = (toMatrix (ω.2 x))⁻¹
  rw [toMatrix_apply, toMatrix_apply, map_inv]

theorem shift_continuous (z : ZSite d) : Continuous (shift z) := by
  unfold shift
  fun_prop

/-- The space of the fields is compact, and its σ-algebra (a product) is the Borel σ-algebra. -/
theorem fields_compact_borel : CompactSpace (ZField d) ∧ BorelSpace (ZField d) := ⟨inferInstance, inferInstance⟩

/-! ## The mean on the torus, and the periodic limits -/

/-- `torusMean` is the integral for the law (1.1) of the text, read periodically on `ℤ^d`. -/
theorem torusMean_eq (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β : ℝ) {F : ZField d → ℝ} (hF : Continuous F) :
    torusMean N β F = ∫ ω, F (field ω) ∂Ecran.loiZ N β := by
  have hc : Continuous fun ω => F (field ω) := hF.comp field_continuous
  have h := Ecran.Fidelite.loi_integrale (N := N) β (hc.comp (Ecran.periodise_continue N)) MeasurableSet.univ
  rw [Set.preimage_univ, Measure.restrict_univ, Measure.restrict_univ, integral_const_mul] at h
  rw [Ecran.loiZ_integrale β hc]
  refine Eq.trans ?_ h.symm
  unfold torusMean
  rw [integral_field, integral_field]
  simp only [integral_field (I := Site N), weight_toMatrix]
  rw [div_eq_inv_mul]
  rfl

/-- The mean of a constant is this constant: the denominator of `torusMean` is not zero. -/
theorem torusMean_const (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β c : ℝ) : torusMean N β (fun _ => c) = c := by
  have := Ecran.loiZ_proba (N := N) β
  rw [torusMean_eq N β continuous_const, integral_const, probReal_univ, one_smul]

/-- The periodic limits of `StatementStates.lean` are those of the folder `Ecran`. -/
theorem isPeriodicLimit_iff {β : ℝ} {μ : Measure (ZField d)} : IsPeriodicLimit β μ ↔ Ecran.LimitePeriodique β (μ.map field.symm) := by
  have hp : IsProbabilityMeasure (μ.map field.symm) ↔ IsProbabilityMeasure μ := Measure.isProbabilityMeasure_map_iff field.symm.measurable.aemeasurable
  constructor
  · rintro ⟨hμ, N, hN, hlim, h⟩
    refine ⟨hp.2 hμ, N, hN, hlim, fun F => ?_⟩
    have hF : Continuous fun ω => F (field.symm ω) := F.continuous.comp field_symm_continuous
    rw [integral_map_equiv]
    refine (h ⟨_, hF⟩).congr fun k => ?_
    refine (torusMean_eq (N k) β hF).trans ?_
    simp only [MeasurableEquiv.symm_apply_apply]
  · rintro ⟨hμ, N, hN, hlim, h⟩
    refine ⟨hp.1 hμ, N, hN, hlim, fun F => ?_⟩
    have hF : Continuous fun ω => F (field ω) := F.continuous.comp field_continuous
    have h1 := h ⟨_, hF⟩
    rw [integral_map_equiv] at h1
    simp only [ContinuousMap.coe_mk, MeasurableEquiv.apply_symm_apply] at h1
    exact h1.congr fun k => (torusMean_eq (N k) β F.continuous).symm

/-! ## The statement -/

/-- A Borel function that depends only on the region `P` is measurable for the σ-algebra of `P` used in the folder `Ecran`. -/
theorem measurable_region {P : Set (ZSite d)} {F : ZField d → ℂ} (hF : Measurable F) (hP : DependsOnlyOn P F) : Measurable[Ecran.tribu P] fun ω => F (field ω) :=
  (Ecran.mesurable_tribu_iff P _).2 ⟨hF.comp field.measurable, fun _ _ h1 h2 => hP _ _ (fun x hx => congrArg toMatrix (h2 x hx)) fun x i hx hx' => congrArg toMatrix (h1 (x, i) ⟨hx, hx'⟩)⟩

/-- The screening bound in the state `ν`, from `Ecran.theoreme_1_1`. The dimension, at least 2, is written `d + 2`. -/
theorem screeningBound {β : ℝ} (hβ : 1 ≤ β) {μ ν : Measure (ZField (d + 2))} (hμ : IsPeriodicLimit β μ) (hν1 : IsProbabilityMeasure ν) (hνμ : ν ≪ μ)
    (hν : ∀ z, ν.map (shift z) = ν) : ScreeningBound β ν := by
  intro j t F G hFb hGb hF hG hFP hGP hodd
  -- the image of `ν` on the fields of quaternions
  have hS : MeasurePreserving field (ν.map field.symm) ν := ⟨field.measurable, MeasurableEquiv.map_map_symm field⟩
  have hν' : ∀ z, (ν.map field.symm).map (Ecran.decale z) = ν.map field.symm := fun z => by
    have e : Ecran.decale z ∘ field.symm = field.symm ∘ shift z := by
      funext ω
      obtain ⟨ω, rfl⟩ := field.surjective ω
      change Ecran.decale z (field.symm (field ω)) = field.symm (shift z (field ω))
      rw [← field_shift, MeasurableEquiv.symm_apply_apply, MeasurableEquiv.symm_apply_apply]
    rw [Measure.map_map (Ecran.decale_continue z).measurable field.symm.measurable, e, ← Measure.map_map field.symm.measurable (shift_continuous z).measurable, hν]
  have hJ : ∀ {H : ZField (d + 2) → ℂ}, IsOdd ν H → ∀ᵐ ω ∂ν.map field.symm, H (field (Ecran.JZ ω)) = -H (field ω) := fun hH => by
    filter_upwards [hS.quasiMeasurePreserving.ae hH] with ω h
    rw [field_timeReflect]
    exact h
  have h := ((Ecran.theoreme_1_1 hβ).2.1 _ (isPeriodicLimit_iff.1 hμ)).2 (ν.map field.symm) ((Measure.isProbabilityMeasure_map_iff field.symm.measurable.aemeasurable).2 hν1)
    (hνμ.map field.symm.measurable) hν' j t _ _ (hF.comp_measurePreserving hS) (hG.comp_measurePreserving hS)
    (measurable_region hFb hFP).stronglyMeasurable.aestronglyMeasurable (measurable_region hGb hGP).stronglyMeasurable.aestronglyMeasurable (hodd.imp hJ hJ)
  have e1 := hS.integral_comp' fun ω => conj (F ω) * G ω
  have e2 := hS.integral_comp' F
  have e3 := hS.integral_comp' G
  have e4 := hS.integral_comp' fun ω => ‖F ω‖ ^ 2
  have e5 := hS.integral_comp' fun ω => ‖G ω‖ ^ 2
  simp only [Function.comp_apply] at h
  rw [e1, e2, e3, e4, e5, ← rate_eq] at h
  exact h

/-- Every periodic limit is invariant under translations, from `Ecran.theoreme_1_1`. -/
theorem shift_invariant {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ZField (d + 2))} (hμ : IsPeriodicLimit β μ) (z : ZSite (d + 2)) : μ.map (shift z) = μ := by
  have h := ((Ecran.theoreme_1_1 hβ).2.1 _ (isPeriodicLimit_iff.1 hμ)).1.2.2 z
  have e : field ∘ Ecran.decale z = shift z ∘ (field : Ecran.ChampZ (d + 2) → ZField (d + 2)) := rfl
  have h1 : (μ.map field.symm).map field = μ := MeasurableEquiv.map_map_symm field
  conv_rhs => rw [← h1, ← h]
  rw [Measure.map_map field.measurable (Ecran.decale_continue z).measurable, e, ← Measure.map_map (shift_continuous z).measurable field.measurable, h1]

/-- There is a periodic limit, from `Ecran.theoreme_1_1`. -/
theorem exists_periodicLimit {β : ℝ} (hβ : 1 ≤ β) : ∃ μ : Measure (ZField (d + 2)), IsPeriodicLimit β μ := by
  obtain ⟨μ, hμ⟩ := (Ecran.theoreme_1_1 (d := d) hβ).1
  exact ⟨μ.map field, isPeriodicLimit_iff.2 (by rwa [MeasurableEquiv.map_symm_map])⟩

/-- **The statement of `StatementStates.lean` is proved.** -/
theorem infiniteVolumeScreening : InfiniteVolumeScreening := by
  intro d β hd hβ
  obtain ⟨d, rfl⟩ : ∃ d', d = d' + 2 := ⟨d - 2, by omega⟩
  exact ⟨exists_periodicLimit hβ, fun _ hμ => ⟨shift_invariant hβ hμ, screeningBound hβ hμ hμ.1 Measure.AbsolutelyContinuous.rfl (shift_invariant hβ hμ)⟩,
    fun _ _ hμ hν1 hνμ hν => screeningBound hβ hμ hν1 hνμ hν⟩

/-- **Theorem 1.1 of the text in full**: the infinite states (`StatementStates.lean`) and the transfer operator (`Statement.lean`). -/
theorem theorem_1_1 : InfiniteVolumeScreening ∧ OddSectorGap := ⟨infiniteVolumeScreening, CheckStatement.oddSectorGap⟩

/-! ## The bound is not empty -/

/-- **An equality.** Let `F` be the first vector coordinate of the time link at a site `x` with `x_j = 0`. In every periodic limit, `F` meets all the hypotheses that `ScreeningBound` makes on `F` and
on `G` for `t = 0`; the left side for `F = G` is the square of the norm of `F`; and this number is positive. So at `t = 0` the bound is an equality between positive numbers. -/
theorem equality_at_zero {β : ℝ} (hβ : 1 ≤ β) {μ : Measure (ZField d)} (hμ : IsPeriodicLimit β μ) (j : Fin d) {x : ZSite d} (hx : x j = 0) :
    let F : ZField d → ℂ := fun ω => (coord (ω.2 x) 1 : ℂ)
    Measurable F ∧ MemLp F 2 μ ∧ DependsOnlyOn {x | x j ≤ 0} F ∧ DependsOnlyOn {x | ((0 : ℕ) : ℤ) ≤ x j} F ∧ IsOdd μ F ∧
      ‖∫ ω, conj (F ω) * F ω ∂μ - conj (∫ ω, F ω ∂μ) * ∫ ω, F ω ∂μ‖ = √(∫ ω, ‖F ω‖ ^ 2 ∂μ) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) ∧ 0 < ∫ ω, ‖F ω‖ ^ 2 ∂μ := by
  intro F
  have hS : MeasurePreserving field (μ.map field.symm) μ := ⟨field.measurable, MeasurableEquiv.map_map_symm field⟩
  have hT : MeasurePreserving field.symm μ (μ.map field.symm) := ⟨field.symm.measurable, rfl⟩
  obtain ⟨h1, -, -, h3, h4, h5⟩ := Ecran.egalite_zero hβ (isPeriodicLimit_iff.1 hμ) j hx
  -- `F`, read on the fields of quaternions
  have e : ∀ ω : Ecran.ChampZ d, F (field ω) = ((Ecran.coord (ω.2 x : Ecran.HH) 1 : ℝ) : ℂ) := fun ω => congrArg Complex.ofReal (coord_toMatrix (ω.2 x) 1)
  have hP : ∀ P : Set (ZSite d), x ∈ P → DependsOnlyOn P F := fun P hP ω ω' h _ => by
    simp only [F]
    rw [h x hP]
  have hc : Continuous F := by
    have h : Continuous fun ω : Ecran.ChampZ d => F (field ω) := by
      simp only [e]
      exact Complex.continuous_ofReal.comp ((Ecran.g0_coord_continue 1).comp ((continuous_apply x).comp continuous_snd))
    have h2 := h.comp field_symm_continuous
    simpa only [Function.comp_def, MeasurableEquiv.apply_symm_apply] using h2
  have hF : MemLp F 2 μ := by
    have h := h1.comp_measurePreserving hT
    refine h.congr_norm hc.aestronglyMeasurable (ae_of_all _ fun ω => ?_)
    rw [Function.comp_apply, ← e, MeasurableEquiv.apply_symm_apply]
  refine ⟨hc.measurable, hF, hP _ (le_of_eq hx), hP _ ?_, ?_, ?_, ?_⟩
  · change ((0 : ℕ) : ℤ) ≤ x j
    rw [hx, Nat.cast_zero]
  · refine ae_of_all _ fun ω => ?_
    obtain ⟨ω, rfl⟩ := field.surjective ω
    rw [← field_timeReflect, e, e]
    exact h3 ω
  · simp only [← e] at h4
    rw [hS.integral_comp' fun ω => conj (F ω) * F ω, hS.integral_comp' F, hS.integral_comp' fun ω => ‖F ω‖ ^ 2, Nat.cast_zero, mul_zero, zero_div, neg_zero, Real.exp_zero, one_mul] at h4
    exact h4
  · simp only [← e] at h5
    rwa [hS.integral_comp' fun ω => ‖F ω‖ ^ 2] at h5

end CheckStates

#print axioms CheckStates.infiniteVolumeScreening
#print axioms CheckStates.theorem_1_1
#print axioms CheckStates.equality_at_zero
