/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Ecran
import StatementScreening

/-! # Check: the statements of `Statement.lean`, written with matrices, are proved by the files of the folder `Ecran`, written with unit quaternions -/

open MeasureTheory

noncomputable section

namespace CheckStatement

open Ecran.Fidelite (mat versMatrices mat_trace)
open ElectricScreening (halfTrace meanAbsCond rate)

/-! ## The group and its Haar measure -/

theorem toMatrix_continuous : Continuous versMatrices := by
  have hc : ∀ {f g : Ecran.SU2 → ℝ}, Continuous f → Continuous g → Continuous fun u => (⟨f u, g u⟩ : ℂ) := fun hf hg =>
    Complex.equivRealProdCLM.symm.continuous.comp (hf.prodMk hg)
  have h := Ecran.g0_coord_continue
  refine Continuous.subtype_mk (continuous_matrix fun i j => ?_) _
  fin_cases i <;> fin_cases j
  exacts [hc (h 0) (h 1), hc (h 2) (h 3), hc (h 2).neg (h 3), hc (h 0) (h 1).neg]

/-- Unit quaternions and matrices of SU(2): a homeomorphism, hence a measurable equivalence. -/
def toMatrix : Ecran.SU2 ≃ᵐ ElectricScreening.SU2 :=
  (Continuous.homeoOfEquivCompactToT2 (f := versMatrices.toEquiv) toMatrix_continuous).toMeasurableEquiv

theorem toMatrix_apply (u : Ecran.SU2) : toMatrix u = versMatrices u := rfl

instance : SecondCountableTopology ElectricScreening.SU2 :=
  have : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) := inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
  TopologicalSpace.Subtype.secondCountableTopology _

/-- It carries the Haar measure to the Haar measure. -/
theorem haar_map : MeasurePreserving toMatrix Ecran.haar ElectricScreening.haar := by
  refine ⟨toMatrix.measurable, ?_⟩
  obtain ⟨h1, h2⟩ := Ecran.Fidelite.haar_matrices
  change Ecran.haar.map versMatrices = _
  have h := Measure.haarMeasure_unique (Ecran.haar.map versMatrices) (⊤ : TopologicalSpace.PositiveCompacts ElectricScreening.SU2)
  rw [h, TopologicalSpace.PositiveCompacts.coe_top, measure_univ, one_smul]
  rfl

/-- The same for a field: one element of the group for each index. -/
theorem field_map (I : Type*) [Fintype I] :
    MeasurePreserving (MeasurableEquiv.piCongrRight fun _ : I => toMatrix) (Measure.pi fun _ => Ecran.haar) (Measure.pi fun _ => ElectricScreening.haar) := by
  have : IsProbabilityMeasure ElectricScreening.haar := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts ElectricScreening.SU2))⟩
  exact measurePreserving_pi _ _ fun _ => haar_map

theorem integral_field {I : Type*} [Fintype I] (G : (I → ElectricScreening.SU2) → ℝ) :
    ∫ W, G W ∂(Measure.pi fun _ => ElectricScreening.haar) = ∫ W : I → Ecran.SU2, G (fun a => toMatrix (W a)) ∂(Measure.pi fun _ => Ecran.haar) :=
  ((field_map I).integral_comp' G).symm

theorem halfTrace_toMatrix (u : Ecran.SU2) : halfTrace (toMatrix u) = ((u : Ecran.SU2) : Ecran.HH).re := by
  change (Matrix.trace (mat u)).re / 2 = _
  rw [mat_trace]; simp

theorem coord_toMatrix (u : Ecran.SU2) (i : Fin 4) : ElectricScreening.coord (toMatrix u) i = Ecran.coord u i := by
  change ![(mat u 0 0).re, (mat u 0 0).im, (mat u 0 1).re, (mat u 0 1).im] i = _
  fin_cases i <;> simp [mat, Ecran.coord]

/-! ## The action and the mean -/

variable {d : ℕ} {N : Fin d → ℕ} [∀ i, NeZero (N i)]

omit [∀ i, NeZero (N i)] in
theorem halfTrace_four (a b c e : Ecran.SU2) :
    halfTrace (toMatrix a * toMatrix b * (toMatrix c)⁻¹ * (toMatrix e)⁻¹) = ((a * b * c⁻¹ * e⁻¹ : Ecran.SU2) : Ecran.HH).re := by
  rw [← halfTrace_toMatrix]
  simp only [toMatrix_apply, map_mul, map_inv]

theorem action_toMatrix (U : Ecran.ChampU N) (V : Ecran.ChampV N) :
    ElectricScreening.action (fun l => toMatrix (U l)) (fun x => toMatrix (V x)) = Ecran.actionU U + Ecran.actionV U V := by
  have h := halfTrace_four
  unfold ElectricScreening.action Ecran.actionU Ecran.actionV
  rw [Fintype.sum_prod_type]
  simp only [h]
  rfl

theorem weight_toMatrix (β : ℝ) (U : Ecran.ChampU N) (V : Ecran.ChampV N) :
    Real.exp (β * ElectricScreening.action (fun l => toMatrix (U l)) (fun x => toMatrix (V x))) = Ecran.poids β U V := by
  rw [action_toMatrix]; rfl

/-- `meanAbsCond` is the left side of `Ecran.proposition_2_1`. -/
theorem meanAbsCond_eq (β : ℝ) (F : (ElectricScreening.Site N → ElectricScreening.SU2) → ℝ) :
    meanAbsCond N β F = ∫ U, |Ecran.moyV β U (fun V => F fun x => toMatrix (V x))| ∂Ecran.margeU N β := by
  rw [Ecran.g8b_marge (Ecran.Z_pos β), meanAbsCond, integral_field, integral_field]
  simp only [integral_field (I := ElectricScreening.Site N), weight_toMatrix]
  rw [div_eq_inv_mul]
  rfl

theorem rate_eq (d : ℕ) : rate d = Ecran.cPublie d := by
  simp only [rate, Ecran.cPublie, one_div]

/-! ## The statement, and two remarks -/

/-- **The statement of `Statement.lean` is proved.** -/
theorem screening : ElectricScreening.Screening := by
  intro d N _ hd hN β hβ A B hAB D hD q x i hx hA hB
  rw [meanAbsCond_eq, rate_eq]
  simp only [coord_toMatrix]
  exact Ecran.proposition_2_1 hd hN hβ hAB (fun a ha b hb => (hD a ha b hb).trans_eq (Ecran.Fidelite.distance_graphe a b).symm) x i hx hA hB

/-- The left side is not zero: for the first vector coordinate at two sites `x`, `y` (distinct or not) it is positive, for every `β > 0`. -/
theorem left_side_pos {β : ℝ} (hβ : 0 < β) (x y : ElectricScreening.Site N) :
    0 < meanAbsCond N β (fun V => ElectricScreening.coord (V x) 1 * ElectricScreening.coord (V y) 1) := by
  rw [meanAbsCond_eq]
  simp only [coord_toMatrix]
  exact Ecran.Fidelite.temoin_partout hβ x y

/-- The hypotheses are met by any two distinct sites, with `q = 2`. -/
theorem two_sites (hd : 2 ≤ d) (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) {x y : ElectricScreening.Site N} (hxy : x ≠ y) :
    meanAbsCond N β (fun V => ElectricScreening.coord (V x) 1 * ElectricScreening.coord (V y) 1)
      ≤ 6 * Real.exp 1 * Real.exp (-(rate d * (ElectricScreening.torus N).dist x y / β)) := by
  rw [meanAbsCond_eq, rate_eq]
  simp only [coord_toMatrix]
  have h := (Ecran.Fidelite.deux_sites hd hN hβ hxy).2
  rwa [Ecran.Fidelite.distance_graphe] at h

/-! ## The transfer operator -/

open ElectricScreening (Slice sliceMeasure reflect transferKernel)

/-- A slice of quaternions, seen with matrices. -/
def up (X : Ecran.Tranche N) : Slice N := (fun l => toMatrix (X.1 l), fun y => toMatrix (X.2 y))

/-- The inverse of `up`. -/
def down (X : Slice N) : Ecran.Tranche N := (fun l => toMatrix.symm (X.1 l), fun y => toMatrix.symm (X.2 y))

omit [∀ i, NeZero (N i)] in
theorem down_up (X : Ecran.Tranche N) : down (up X) = X := by simp [up, down]

omit [∀ i, NeZero (N i)] in
theorem up_down (X : Slice N) : up (down X) = X := by simp [up, down]

omit [∀ i, NeZero (N i)] in
theorem down_continuous : Continuous (down : Slice N → Ecran.Tranche N) := by
  have h : Continuous toMatrix.symm := (Continuous.homeoOfEquivCompactToT2 (f := versMatrices.toEquiv) toMatrix_continuous).symm.continuous
  exact (continuous_pi fun l => h.comp ((continuous_apply l).comp continuous_fst)).prodMk (continuous_pi fun y => h.comp ((continuous_apply y).comp continuous_snd))

omit [∀ i, NeZero (N i)] in
theorem reflect_up (X : Ecran.Tranche N) : reflect (up X) = up (Ecran.J X) := by
  simp only [reflect, up, Ecran.J, toMatrix_apply, map_inv]

theorem slice_map : MeasurePreserving (MeasurableEquiv.prodCongr (MeasurableEquiv.piCongrRight fun _ : Ecran.Lien N => toMatrix) (MeasurableEquiv.piCongrRight fun _ : Ecran.Site N => toMatrix))
    (Ecran.mesT N) (sliceMeasure N) := by
  have : IsProbabilityMeasure ElectricScreening.haar := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts ElectricScreening.SU2))⟩
  unfold Ecran.mesT Ecran.mesU Ecran.mesV sliceMeasure
  exact MeasurePreserving.prod (field_map (Ecran.Lien N)) (field_map (Ecran.Site N))

theorem integral_slice (G : Slice N → ℝ) : ∫ X, G X ∂sliceMeasure N = ∫ X, G (up X) ∂Ecran.mesT N := (slice_map.integral_comp' G).symm

/-- `transferKernel` is the kernel (4.1) of the folder `Ecran`. -/
theorem kernel_up (β : ℝ) (X X' : Ecran.Tranche N) : transferKernel β (up X) (up X') = Ecran.noyauT β X X' := by
  unfold transferKernel Ecran.noyauT
  simp only [up, action_toMatrix, integral_field (I := ElectricScreening.Site N), halfTrace_four, Fintype.sum_prod_type]
  rfl

/-- **The second statement of `Statement.lean` is proved.** -/
theorem oddSectorGap : ElectricScreening.OddSectorGap := by
  intro d N _ hN β hβ
  obtain ⟨ψ, lam, hlam, hψc, hψ0, hψJ, hψe, hS, h⟩ := Ecran.trou_impair hN hβ
  have hint : ∀ (f : Slice N → ℝ) (X : Ecran.Tranche N), ∫ Y, transferKernel β (up X) Y * f Y ∂sliceMeasure N = ∫ Y, Ecran.noyauT β X Y * f (up Y) ∂Ecran.mesT N := fun f X => by
    rw [integral_slice]; simp only [kernel_up]
  have hL : ∀ f : Slice N → ℝ, MemLp f 2 (sliceMeasure N) → MemLp (fun X => f (up X)) 2 (Ecran.mesT N) := fun f hf => hf.comp_measurePreserving slice_map
  have hc : Real.exp (-(Ecran.kappa (d + 2) / β)) ≤ Real.exp (-(rate (d + 2) / β)) := by
    rw [rate_eq]
    exact Real.exp_le_exp.2 (neg_le_neg (div_le_div_of_nonneg_right (Ecran.cPublie_le_kappa (by omega)) (zero_le_one.trans hβ)))
  refine ⟨fun X => ψ (down X), lam, hlam, hψc.comp down_continuous, fun X => hψ0 _, fun X => ?_, fun X => ?_, fun f hf => ?_, fun f hf hodd => ?_⟩
  · obtain ⟨X', rfl⟩ : ∃ X', up X' = X := ⟨down X, up_down X⟩
    change ψ (down (reflect (up X'))) = ψ (down (up X'))
    rw [reflect_up, down_up, down_up, hψJ]
  · obtain ⟨X', rfl⟩ : ∃ X', up X' = X := ⟨down X, up_down X⟩
    rw [hint]; simp only [down_up]; exact hψe X'
  · rw [integral_slice, integral_slice]; simp only [hint]; exact hS _ (hL f hf)
  · rw [integral_slice, integral_slice]; simp only [hint]
    have ho : ∀ᵐ X ∂Ecran.mesT N, f (up (Ecran.J X)) = -f (up X) := by
      filter_upwards [slice_map.quasiMeasurePreserving.ae hodd] with X hX
      rw [← reflect_up]; exact hX
    refine (h _ (hL f hf) ho).trans ?_
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (mul_pos hlam (Real.exp_pos _)).le (mul_le_mul_of_nonneg_left hc hlam.le) 2) (integral_nonneg fun X => sq_nonneg _)

end CheckStatement

#print axioms CheckStatement.screening
#print axioms CheckStatement.left_side_pos
#print axioms CheckStatement.two_sites
#print axioms CheckStatement.oddSectorGap
