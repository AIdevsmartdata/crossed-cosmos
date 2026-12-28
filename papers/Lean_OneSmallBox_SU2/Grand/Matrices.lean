/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import StatementGrand
import D4.M08_HaarCourt

/-!
# From matrices of SU(2) to unit quaternions

`StatementGrand.lean` states everything with complex matrices of SU(2) and the weight `exp (-β ∑ (1 - ½ tr U_p))`. The package `D4` works with unit quaternions and the weight `exp (β ∑ Re U_p)`. This file is
the dictionary between the two. It copies the isomorphism of `test3d/Haar3.lean` (section `Relecture`) and then proves, for every box:

* `Z_eq` : `Z β a b c d = exp (-6 β a b c d) · ZHaar β a b c d`;
* `oneBoxRatio_iff` : test (R) in the two forms;
* `transferKernel_eq`, `kernelReadsLattice` : the kernel of the statement is the transfer kernel of the lattice;
* `mean_eq`, `mean_shift` : the two mean values, and the invariance of the mean under translations;
* `gap_of_sortie`, `limitConclusion_of_quat`, `areaConclusion_of_quat` : the three conclusions of the statement follow from the three conclusions in quaternions;
* `ratioAtZero`, `memoryAtZero` : tests (R) and (M) hold at `β = 0`; `wilsonMeasure_isProbability` : the measure of test (M) has mass 1.
-/

open MeasureTheory Filter Topology
open D4 D4.BoiteWilson D4.ChaineHaar D4.ChaineHaar.Haar

noncomputable section

namespace OneSmallBox

namespace Bridge

/-- The group of unit quaternions. -/
abbrev Q := unitary (Quaternion ℝ)

/-! ## Unit quaternions are SU(2) (copied from `test3d/Haar3.lean`) -/

/-- The usual map from the quaternions to `M₂(ℂ)`. -/
def mat (q : Quaternion ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![⟨q.re, q.imI⟩, ⟨q.imJ, q.imK⟩; ⟨-q.imJ, q.imK⟩, ⟨q.re, -q.imI⟩]

set_option linter.unreachableTactic false in
set_option linter.unusedTactic false in
theorem mat_one : mat 1 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [mat] <;> rfl

theorem mat_mul (p q : Quaternion ℝ) : mat (p * q) = mat p * mat q := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    simp [mat, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

theorem mat_star (q : Quaternion ℝ) : mat (star q) = star (mat q) := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [mat, Matrix.star_apply]

theorem mat_det (q : Quaternion ℝ) : (mat q).det = ((q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 : ℝ) : ℂ) := by
  rw [Matrix.det_fin_two]
  apply Complex.ext <;> simp [mat, pow_two] <;> ring

theorem mat_trace (q : Quaternion ℝ) : (mat q).trace = ((2 * q.re : ℝ) : ℂ) := by
  rw [Matrix.trace_fin_two]
  apply Complex.ext <;> simp [mat] <;> ring

theorem mat_continue : Continuous mat := by
  refine continuous_matrix fun i j => ?_
  fin_cases i <;> fin_cases j <;> simp only [mat] <;>
  · refine (Complex.equivRealProdCLM.symm.continuous).comp (Continuous.prodMk ?_ ?_) <;>
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_imI
    | exact Quaternion.continuous_imJ
    | exact Quaternion.continuous_imK
    | exact Quaternion.continuous_imJ.neg
    | exact Quaternion.continuous_imI.neg

theorem unit_coords (u : unitary (Quaternion ℝ)) :
    (u : Quaternion ℝ).re ^ 2 + (u : Quaternion ℝ).imI ^ 2 + (u : Quaternion ℝ).imJ ^ 2 +
      (u : Quaternion ℝ).imK ^ 2 = 1 := by
  have h : star (u : Quaternion ℝ) * (u : Quaternion ℝ) = 1 := (Unitary.mem_iff.1 u.2).1
  rw [Quaternion.star_mul_self, Quaternion.normSq_def'] at h
  exact Quaternion.coe_injective (h.trans Quaternion.coe_one.symm)

theorem mat_mem (u : unitary (Quaternion ℝ)) : mat (u : Quaternion ℝ) ∈ SU2 := by
  refine Matrix.mem_specialUnitaryGroup_iff.2 ⟨Unitary.mem_iff.2 ⟨?_, ?_⟩, ?_⟩
  · rw [← mat_star, ← mat_mul, (Unitary.mem_iff.1 u.2).1, mat_one]
  · rw [← mat_star, ← mat_mul, (Unitary.mem_iff.1 u.2).2, mat_one]
  · rw [mat_det, unit_coords]; simp

/-- The morphism `unitary ℍ → SU(2)`. -/
def versSU2 : unitary (Quaternion ℝ) →* SU2 where
  toFun u := ⟨mat u, mat_mem u⟩
  map_one' := Subtype.ext mat_one
  map_mul' u v := Subtype.ext (mat_mul u v)

theorem versSU2_injective : Function.Injective versSU2 := by
  intro u v h
  have hm : mat (u : Quaternion ℝ) = mat (v : Quaternion ℝ) := congrArg Subtype.val h
  have h00 := congrFun (congrFun hm 0) 0
  have h01 := congrFun (congrFun hm 0) 1
  simp only [mat, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_fin_one, Complex.mk.injEq] at h00 h01
  apply Subtype.ext
  ext
  · exact h00.1
  · exact h00.2
  · exact h01.1
  · exact h01.2

theorem versSU2_surjective : Function.Surjective versSU2 := by
  intro A
  obtain ⟨hU, hdet⟩ := Matrix.mem_specialUnitaryGroup_iff.1 A.2
  have hs : star (A : Matrix (Fin 2) (Fin 2) ℂ) = Matrix.adjugate (A : Matrix (Fin 2) (Fin 2) ℂ) := by
    have h1 : star (A : Matrix (Fin 2) (Fin 2) ℂ) * (A : Matrix (Fin 2) (Fin 2) ℂ) = 1 :=
      (Unitary.mem_iff.1 hU).1
    calc star (A : Matrix (Fin 2) (Fin 2) ℂ)
        = star (A : Matrix (Fin 2) (Fin 2) ℂ) *
            ((A : Matrix (Fin 2) (Fin 2) ℂ) * Matrix.adjugate (A : Matrix (Fin 2) (Fin 2) ℂ)) := by
          rw [Matrix.mul_adjugate, hdet, one_smul, mul_one]
      _ = _ := by rw [← mul_assoc, h1, one_mul]
  rw [Matrix.adjugate_fin_two] at hs
  have h11 : (A : Matrix (Fin 2) (Fin 2) ℂ) 1 1 = star ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 0) := by
    have := congrFun (congrFun hs 0) 0
    simpa [Matrix.star_apply] using this.symm
  have h10 : (A : Matrix (Fin 2) (Fin 2) ℂ) 1 0 = - star ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 1) := by
    have h := congrFun (congrFun hs 1) 0
    have h' : star ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 1) = - (A : Matrix (Fin 2) (Fin 2) ℂ) 1 0 := by
      simpa [Matrix.star_apply] using h
    rw [h', neg_neg]
  let q : Quaternion ℝ := ⟨((A : Matrix (Fin 2) (Fin 2) ℂ) 0 0).re, ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 0).im,
    ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 1).re, ((A : Matrix (Fin 2) (Fin 2) ℂ) 0 1).im⟩
  have hq : mat q = (A : Matrix (Fin 2) (Fin 2) ℂ) := by
    ext i j
    fin_cases i <;> fin_cases j
    · apply Complex.ext <;> simp [mat, q]
    · apply Complex.ext <;> simp [mat, q]
    · change _ = (A : Matrix (Fin 2) (Fin 2) ℂ) 1 0
      rw [h10]; apply Complex.ext <;> simp [mat, q]
    · change _ = (A : Matrix (Fin 2) (Fin 2) ℂ) 1 1
      rw [h11]; apply Complex.ext <;> simp [mat, q]
  have hn : q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
    have := mat_det q
    rw [hq, hdet] at this
    exact_mod_cast this.symm
  have hqu : q ∈ unitary (Quaternion ℝ) := by
    have h1 : Quaternion.normSq q = 1 := by rw [Quaternion.normSq_def']; exact hn
    refine Unitary.mem_iff.2 ⟨?_, ?_⟩
    · rw [Quaternion.star_mul_self, h1]; simp
    · rw [Quaternion.self_mul_star, h1]; simp
  exact ⟨⟨q, hqu⟩, Subtype.ext hq⟩

/-- **`unitary (Quaternion ℝ)` is SU(2)**: an isomorphism of groups. -/
def isoSU2 : unitary (Quaternion ℝ) ≃* SU2 :=
  MulEquiv.ofBijective versSU2 ⟨versSU2_injective, versSU2_surjective⟩


theorem versSU2_continuous : Continuous versSU2 :=
  Continuous.subtype_mk (mat_continue.comp continuous_subtype_val) _

/-- Half the trace of the matrix is the real part of the quaternion. -/
theorem halfTrace_versSU2 (u : Q) : halfTrace (versSU2 u) = (u : Quaternion ℝ).re := by
  change (Matrix.trace (mat (u : Quaternion ℝ))).re / 2 = _
  rw [mat_trace]; simp

instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _

instance haar_isProbability : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

/-- The Haar measure of the unit quaternions is carried to the Haar measure of SU(2). -/
theorem haar_transport : Measure.map versSU2 haarSU2 = haar := by
  haveI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  haveI : haar.IsHaarMeasure := by unfold haar; infer_instance
  haveI : (Measure.map versSU2 haarSU2).IsHaarMeasure :=
    Measure.isHaarMeasure_map_of_isFiniteMeasure haarSU2 versSU2 versSU2_continuous versSU2_surjective
  haveI : IsProbabilityMeasure (Measure.map versSU2 haarSU2) :=
    (Measure.isProbabilityMeasure_map_iff versSU2_continuous.measurable.aemeasurable).2 inferInstance
  exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _

/-- SU(2) in unit quaternions and in matrices: a homeomorphism. -/
def homeoSU2 : Q ≃ₜ SU2 := Continuous.homeoOfEquivCompactToT2 (f := isoSU2.toEquiv) versSU2_continuous

def measEquiv : Q ≃ᵐ SU2 := homeoSU2.toMeasurableEquiv

theorem measEquiv_apply (u : Q) : measEquiv u = versSU2 u := rfl

theorem measEquiv_preserving : MeasurePreserving measEquiv haarSU2 haar := ⟨measEquiv.measurable, haar_transport⟩

/-- A field of unit quaternions read as a field of matrices. -/
def lift (I : Type) : (I → Q) ≃ᵐ (I → SU2) := MeasurableEquiv.piCongrRight fun _ => measEquiv

theorem lift_apply {I : Type} (x : I → Q) : lift I x = fun i => versSU2 (x i) := rfl

theorem lift_preserving (I : Type) [Fintype I] :
    MeasurePreserving (lift I) (Measure.pi fun _ : I => haarSU2) (Measure.pi fun _ : I => haar) :=
  measurePreserving_pi _ _ fun _ => measEquiv_preserving

theorem integral_lift {I : Type} [Fintype I] (g : (I → SU2) → ℝ) :
    ∫ U, g U ∂(Measure.pi fun _ : I => haar) = ∫ x, g (fun i => versSU2 (x i)) ∂(Measure.pi fun _ : I => haarSU2) :=
  ((lift_preserving I).integral_comp' g).symm

/-! ## The partition function and test (R) -/

theorem step_eq (a b c d : ℕ) (v : Site a b c d) (i : Fin 4) : step a b c d v i = pas4 a b c d v i := by
  obtain ⟨x, y, z, t⟩ := v
  rfl

theorem step3_eq {a b c : ℕ} (v : Site3 a b c) (i : Fin 3) : step3 v i = pas3 a b c v i := by
  obtain ⟨x, y, z⟩ := v
  rfl

theorem plaquette_lift (a b c d : ℕ) (x : Link a b c d → Q) (p : Site a b c d × Plane) :
    plaquette a b c d (fun l => versSU2 (x l)) p = versSU2 (D4.TransfertFini.faceHol x (bordCarre (pas4 a b c d) p)) := by
  simp [plaquette, step_eq, D4.TransfertFini.faceHol, bordCarre, mul_assoc]

/-- The number of sites of a box, times six, is the number of its plaquettes. -/
theorem card_faces (a b c d : ℕ) : (Finset.univ : Finset (Site a b c d × Plane)).card = 6 * (a * b * c * d) := by
  have hP : Fintype.card Plane = 6 := by decide
  rw [Finset.card_univ]
  simp only [Fintype.card_prod, Fintype.card_fin, hP]
  ring

/-- The constant between the two weights on the box. -/
def cst (β : ℝ) (a b c d : ℕ) : ℝ := Real.exp (-(6 * β * ((a : ℝ) * b * c * d)))

theorem cst_pos (β : ℝ) (a b c d : ℕ) : 0 < cst β a b c d := Real.exp_pos _

theorem weight_lift (β : ℝ) (a b c d : ℕ) (x : Link a b c d → Q) :
    Real.exp (-β * action a b c d (fun l => versSU2 (x l))) = cst β a b c d * poids4 (D4.WilsonQuat.wilsonW β) a b c d x := by
  unfold action poids4 D4.WilsonQuat.wilsonW cst
  rw [← Real.exp_sum, ← Real.exp_add]
  congr 1
  simp only [plaquette_lift, halfTrace_versSU2]
  rw [Finset.sum_sub_distrib, Finset.sum_const, card_faces, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

/-- **The partition function in matrices and in quaternions.** -/
theorem Z_eq (β : ℝ) (a b c d : ℕ) : Z β a b c d = cst β a b c d * ZHaar β a b c d := by
  unfold Z ZHaar
  rw [integral_lift, ← integral_const_mul]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x => weight_lift β a b c d x)

theorem Z_pos (β : ℝ) (a b c d : ℕ) : 0 < Z β a b c d := by
  rw [Z_eq]
  exact mul_pos (cst_pos _ _ _ _ _) (ZHaar_pos _ _ _ _ _)

/-- The side `A` may be moved from the first place to the time. -/
theorem ZHaar_move (β : ℝ) (A B : ℕ) : ZHaar β A B B B = ZHaar β B B B A := by
  refine Real.log_injOn_pos (ZHaar_pos β A B B B) (ZHaar_pos β B B B A) ?_
  change FHaar β A B B B = FHaar β B B B A
  rw [FHaar_s12 β A B B B, FHaar_s23 β B A B B, FHaar_s34 β B B A B]

/-- **Test (R) in matrices and in quaternions**, with the short side as the time, the form used by the proofs. -/
theorem oneBoxRatio_iff (β : ℝ) {n : ℕ} (h : 2 ∣ n) :
    OneBoxRatio β n ↔ ZHaar β (2 * n) (2 * n) (2 * n) (3 * n / 2) ^ 4 ≤ 1.014 * ZHaar β (2 * n) (2 * n) (2 * n) (2 * n) ^ 3 := by
  obtain ⟨k, rfl⟩ := h
  have h3 : 3 * (2 * k) / 2 = 3 * k := by omega
  have e : cst β (3 * k) (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) ^ 4 = cst β (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) ^ 3 := by
    unfold cst
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  unfold OneBoxRatio
  rw [h3, Z_eq, Z_eq, ZHaar_move, mul_pow, mul_pow, e, mul_left_comm (1.014 : ℝ)]
  exact mul_le_mul_iff_right₀ (pow_pos (cst_pos _ _ _ _ _) 3)

/-- Test (R) is not empty. -/
theorem ratioAtZero : RatioAtZero := by
  have h : ∀ a b c d : ℕ, Z 0 a b c d = 1 := fun a b c d => by simp [Z]
  intro n
  unfold OneBoxRatio
  rw [h, h]
  norm_num

/-! ## The transfer kernel -/

theorem card_faces3 (a b c : ℕ) : (Finset.univ : Finset (Site3 a b c × Plane3)).card = 3 * (a * b * c) := by
  have hP : Fintype.card Plane3 = 3 := by decide
  rw [Finset.card_univ]
  simp only [Fintype.card_prod, Fintype.card_fin, hP]
  ring

theorem card_links3 (a b c : ℕ) : (Finset.univ : Finset (Site3 a b c × Fin 3)).card = 3 * (a * b * c) := by
  rw [Finset.card_univ]
  simp only [Fintype.card_prod, Fintype.card_fin]
  ring

theorem slice_weight (β : ℝ) {a b c : ℕ} (x : Lien3 a b c → Q) :
    Real.exp (-β / 2 * sliceAction (fun l => versSU2 (x l))) =
      Real.exp (-(3 * β * ((a : ℝ) * b * c)) / 2) * Real.sqrt (D4.TransfertFini.spatial (slice3 a b c) (D4.WilsonQuat.wilsonW β) x) := by
  have hpl : ∀ p : Site3 a b c × Plane3,
      versSU2 (x (p.1, p.2.val.1)) * versSU2 (x (step3 p.1 p.2.val.1, p.2.val.2)) * (versSU2 (x (step3 p.1 p.2.val.2, p.2.val.1)))⁻¹ * (versSU2 (x (p.1, p.2.val.2)))⁻¹ =
        versSU2 (D4.TransfertFini.faceHol x (bordCarre (pas3 a b c) p)) := fun p => by
    simp [step3_eq, D4.TransfertFini.faceHol, bordCarre, mul_assoc]
  have hs : D4.TransfertFini.spatial (slice3 a b c) (D4.WilsonQuat.wilsonW β) x =
      Real.exp (∑ p : Site3 a b c × Plane3, β * ((D4.TransfertFini.faceHol x (bordCarre (pas3 a b c) p) : Q) : Quaternion ℝ).re) := by
    rw [Real.exp_sum]
    rfl
  rw [hs, ← Real.exp_half, ← Real.exp_add]
  congr 1
  unfold sliceAction
  simp only [hpl, halfTrace_versSU2]
  rw [Finset.sum_sub_distrib, Finset.sum_const, card_faces3, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

theorem layer_weight (β : ℝ) {a b c : ℕ} (x y : Lien3 a b c → Q) (h : Site3 a b c → Q) :
    Real.exp (-β * layerAction (fun l => versSU2 (x l)) (fun v => versSU2 (h v)) (fun l => versSU2 (y l))) =
      Real.exp (-(3 * β * ((a : ℝ) * b * c))) * D4.TransfertFini.temporal (slice3 a b c) (D4.WilsonQuat.wilsonW β) x h y := by
  have hpl : ∀ e : Site3 a b c × Fin 3, versSU2 (x e) * versSU2 (h (step3 e.1 e.2)) * (versSU2 (y e))⁻¹ * (versSU2 (h e.1))⁻¹ =
      versSU2 (x e * h (pas3 a b c e.1 e.2) * (y e)⁻¹ * (h e.1)⁻¹) := fun e => by
    simp [step3_eq]
  have ht : D4.TransfertFini.temporal (slice3 a b c) (D4.WilsonQuat.wilsonW β) x h y =
      Real.exp (∑ e : Site3 a b c × Fin 3, β * ((x e * h (pas3 a b c e.1 e.2) * (y e)⁻¹ * (h e.1)⁻¹ : Q) : Quaternion ℝ).re) := by
    rw [Real.exp_sum]
    rfl
  rw [ht, ← Real.exp_add]
  congr 1
  unfold layerAction
  simp only [hpl, halfTrace_versSU2]
  rw [Finset.sum_sub_distrib, Finset.sum_const, card_links3, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

/-- **The kernel of the statement and the kernel of the proofs** differ by the constant of one time step. -/
theorem transferKernel_eq (β : ℝ) {a b c : ℕ} (x y : Lien3 a b c → Q) :
    transferKernel β a b c (fun l => versSU2 (x l)) (fun l => versSU2 (y l)) = cst β a b c 1 * noyauT β a b c x y := by
  have hint : ∫ h : Site3 a b c → SU2, Real.exp (-β * layerAction (fun l => versSU2 (x l)) h (fun l => versSU2 (y l))) ∂(Measure.pi fun _ => haar) =
      Real.exp (-(3 * β * ((a : ℝ) * b * c))) *
        ∫ h, D4.TransfertFini.temporal (slice3 a b c) (D4.WilsonQuat.wilsonW β) x h y ∂(Measure.pi fun _ : Site3 a b c => haarSU2) := by
    rw [integral_lift, ← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun h => layer_weight β x y h)
  have hc : cst β a b c 1 = Real.exp (-(3 * β * ((a : ℝ) * b * c)) / 2) * Real.exp (-(3 * β * ((a : ℝ) * b * c))) *
      Real.exp (-(3 * β * ((a : ℝ) * b * c)) / 2) := by
    unfold cst
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    push_cast
    ring
  unfold transferKernel noyauT
  rw [hint, slice_weight, slice_weight, hc]
  ring

theorem next_eq_finRotate {t : ℕ} (s : Fin t) : next s = finRotate t s := by
  cases t with
  | zero => exact s.elim0
  | succ t =>
    apply Fin.ext
    rw [finRotate_apply, Fin.val_add, Fin.val_one', Nat.add_mod_mod]
    rfl

/-- **The kernel reads the lattice**: the partition function is the trace of the powers of the transfer operator. -/
theorem kernelReadsLattice : KernelReadsLattice := by
  intro β a b c t
  have hp : MeasurePreserving (MeasurableEquiv.piCongrRight fun _ : Fin t => lift (Lien3 a b c))
      (Measure.pi fun _ : Fin t => mesTranche a b c) (Measure.pi fun _ : Fin t => sliceMeasure a b c) :=
    measurePreserving_pi _ _ fun _ => lift_preserving _
  have hc : cst β a b c t = cst β a b c 1 ^ t := by
    unfold cst
    rw [← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [Z_eq, ZHaar_cyc, ← hp.integral_comp', hc]
  unfold D4.ChaineHaar.Noyau.cyc
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
  change _ = ∏ s : Fin t, transferKernel β a b c (fun l => versSU2 (W s l)) (fun l => versSU2 (W (next s) l))
  simp only [transferKernel_eq, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin, next_eq_finRotate]

/-! ## The gap -/

/-- From the form `SortieR` of the gap (quaternions, on `L²`) to the form `Gap` of the statement (matrices, with a continuous positive eigenfunction). -/
theorem gap_of_sortie {β m : ℝ} {a b c : ℕ} (h : D4.Rectangles.SortieR β a b c 1 (Real.exp (-m))) : Gap β a b c m := by
  obtain ⟨C, hC0, hkb, φ, c0, t, hφ, hc0, hnorm, ht0, htσ, hf⟩ := h
  have hφ' := hφ
  obtain ⟨hφm, ⟨B, hB⟩, -, -, heig, -⟩ := hφ
  have hk : Continuous (Function.uncurry (noyauT β a b c)) := noyauT_continu β a b c
  have hB0 : 0 ≤ B := (abs_nonneg _).trans (hB fun _ => 1)
  -- the eigenfunction is continuous
  have hI : Continuous fun x => ∫ y, noyauT β a b c x y * φ y ∂mesTranche a b c := by
    refine continuous_of_dominated (bound := fun _ => C * B) (fun x => ?_) (fun x => Filter.Eventually.of_forall fun y => ?_) (integrable_const _)
      (Filter.Eventually.of_forall fun y => ?_)
    · exact ((hk.comp (Continuous.prodMk_right x)).measurable.mul hφm).aestronglyMeasurable
    · rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
      exact mul_le_mul (hkb x y) (hB y) (abs_nonneg _) hC0
    · exact (hk.comp (Continuous.prodMk_left y)).mul continuous_const
  have hφc : Continuous φ := by
    have e : φ = fun x => c0⁻¹ * ∫ y, noyauT β a b c x y * φ y ∂mesTranche a b c := by
      funext x
      rw [heig x, inv_mul_cancel_left₀ hc0.ne']
    rw [e]
    exact continuous_const.mul hI
  -- and it has a constant sign
  have hsign : ∃ ε : ℝ, ε ^ 2 = 1 ∧ ∀ x, 0 < ε * φ x := by
    rcases (signe_estPropre_SU2Haar β a b c hφ').2 with ⟨d, hd, h'⟩ | ⟨d, hd, h'⟩
    · exact ⟨1, by norm_num, fun x => by linarith [h' x]⟩
    · exact ⟨-1, by norm_num, fun x => by linarith [h' x]⟩
  obtain ⟨ε, hε, hpos⟩ := hsign
  set e := lift (Lien3 a b c) with he
  set κ := cst β a b c 1 with hκ
  have hκ0 : 0 < κ := cst_pos _ _ _ _ _
  set ψ : Slice a b c → ℝ := fun U => ε * φ (e.symm U) with hψ
  have hψe : ∀ x, ψ (fun l => versSU2 (x l)) = ε * φ x := fun x => by
    change ε * φ (e.symm (e x)) = _
    rw [e.symm_apply_apply]
  have hsurj : ∀ U : Slice a b c, ∃ x : Lien3 a b c → Q, (fun l => versSU2 (x l)) = U := fun U => ⟨e.symm U, e.apply_symm_apply U⟩
  have hker : ∀ (x : Lien3 a b c → Q) (g : Slice a b c → ℝ), ∫ U', transferKernel β a b c (fun l => versSU2 (x l)) U' * g U' ∂sliceMeasure a b c =
      κ * ∫ y, noyauT β a b c x y * g (fun l => versSU2 (y l)) ∂mesTranche a b c := fun x g => by
    unfold sliceMeasure
    rw [integral_lift, ← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun y => by
      change transferKernel β a b c (fun l => versSU2 (x l)) (fun l => versSU2 (y l)) * _ = κ * (_ * _)
      rw [transferKernel_eq, mul_assoc])
  refine ⟨ψ, κ * c0, mul_pos hκ0 hc0, ?_, fun U => ?_, fun U => ?_, fun f hfL hfo => ?_⟩
  · have hs : Continuous fun U : Slice a b c => e.symm U :=
      continuous_pi fun l => homeoSU2.symm.continuous.comp (continuous_apply l)
    exact continuous_const.mul (hφc.comp hs)
  · obtain ⟨x, rfl⟩ := hsurj U
    rw [hψe]
    exact hpos x
  · obtain ⟨x, rfl⟩ := hsurj U
    rw [hker, hψe]
    simp only [hψe]
    have : ∫ y, noyauT β a b c x y * (ε * φ y) ∂mesTranche a b c = ε * (c0 * φ x) := by
      rw [← heig x, ← integral_const_mul]
      exact integral_congr_ae (Filter.Eventually.of_forall fun y => by ring)
    rw [this]
    ring
  · set g : (Lien3 a b c → Q) → ℝ := fun x => f (fun l => versSU2 (x l)) with hg
    have hmp : MeasurePreserving e (mesTranche a b c) (sliceMeasure a b c) := lift_preserving _
    have hgL : MemLp g 2 (mesTranche a b c) := hfL.comp_measurePreserving hmp
    set F := hgL.toLp g with hF
    have hFg : (F : (Lien3 a b c → Q) → ℝ) =ᵐ[mesTranche a b c] g := hgL.coeFn_toLp
    have horth : ∫ y, φ y * (F : (Lien3 a b c → Q) → ℝ) y ∂mesTranche a b c = 0 := by
      have h1 : ∫ U, f U * ψ U ∂sliceMeasure a b c = ε * ∫ y, φ y * g y ∂mesTranche a b c := by
        unfold sliceMeasure
        rw [integral_lift, ← integral_const_mul]
        exact integral_congr_ae (Filter.Eventually.of_forall fun y => by
          change f (fun l => versSU2 (y l)) * ψ (fun l => versSU2 (y l)) = ε * (φ y * g y)
          rw [hψe]; simp only [hg]; ring)
      have h2 : ∫ y, φ y * (F : (Lien3 a b c → Q) → ℝ) y ∂mesTranche a b c = ∫ y, φ y * g y ∂mesTranche a b c :=
        integral_congr_ae (hFg.mono fun y hy => by simp only [hy])
      have hε0 : ε ≠ 0 := fun h0 => by rw [h0] at hε; norm_num at hε
      rw [h2]
      exact (mul_eq_zero.1 (h1.symm.trans hfo)).resolve_left hε0
    set K := D4.Rectangles.transfertR β a b c C hC0 hkb with hK
    have hb : ‖K F‖ ^ 2 ≤ t ^ 2 * c0 ^ 2 * ‖F‖ ^ 2 := by
      have := (hf F horth).1 1
      rwa [pow_one, mul_one, ← hnorm] at this
    have hsq : ∀ G : Lp ℝ 2 (mesTranche a b c), ‖G‖ ^ 2 = ∫ y, (G : (Lien3 a b c → Q) → ℝ) y ^ 2 ∂mesTranche a b c := fun G => by
      rw [← real_inner_self_eq_norm_sq, L2.inner_def]
      exact integral_congr_ae (Filter.Eventually.of_forall fun y => by simp [pow_two])
    have hKF : (K F : (Lien3 a b c → Q) → ℝ) =ᵐ[mesTranche a b c] fun x => ∫ y, noyauT β a b c x y * g y ∂mesTranche a b c := by
      have h1 := D4.MassGap.SlabKernelOperator.coeFn_kernelCLM (noyauT β a b c) C (D4.MassGap.KernelEigen.kmeas (noyauT_continu β a b c)) hC0 hkb
        (mesTranche a b c) (mesTranche a b c) F
      refine h1.trans (Filter.Eventually.of_forall fun x => ?_)
      unfold D4.MassGap.SlabKernelOperator.kernelFun
      exact integral_congr_ae (hFg.mono fun y hy => by simp only [hy])
    have hF2 : ‖F‖ ^ 2 = ∫ U, f U ^ 2 ∂sliceMeasure a b c := by
      rw [hsq]
      unfold sliceMeasure
      rw [integral_lift]
      exact integral_congr_ae (hFg.mono fun y hy => by simp only [hy, hg])
    have hL : ∫ U, (∫ U', transferKernel β a b c U U' * f U' ∂sliceMeasure a b c) ^ 2 ∂sliceMeasure a b c = κ ^ 2 * ‖K F‖ ^ 2 := by
      rw [hsq, ← integral_const_mul]
      conv_lhs => unfold sliceMeasure
      rw [integral_lift]
      refine integral_congr_ae (hKF.mono fun x hx => ?_)
      have h1 := hker x f
      unfold sliceMeasure at h1
      simp only [h1, hx, hg]
      ring
    rw [hL, ← hF2]
    have htm : t ≤ Real.exp (-m) := by simpa using htσ
    have ht2 : t ^ 2 ≤ Real.exp (-m) ^ 2 := pow_le_pow_left₀ ht0 htm 2
    calc κ ^ 2 * ‖K F‖ ^ 2 ≤ κ ^ 2 * (t ^ 2 * c0 ^ 2 * ‖F‖ ^ 2) := mul_le_mul_of_nonneg_left hb (sq_nonneg _)
      _ ≤ κ ^ 2 * (Real.exp (-m) ^ 2 * c0 ^ 2 * ‖F‖ ^ 2) := by
          refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right ht2 (sq_nonneg _)) (sq_nonneg _)) (sq_nonneg _)
      _ = (κ * c0 * Real.exp (-m)) ^ 2 * ‖F‖ ^ 2 := by ring

/-! ## The second test: the objects are what they should be -/

theorem halfTrace_continuous : Continuous halfTrace :=
  (Complex.continuous_re.comp (Continuous.matrix_trace continuous_subtype_val)).div_const 2

theorem plaquette_continuous (a b c d : ℕ) (p : Site a b c d × Plane) : Continuous fun U : Link a b c d → SU2 => plaquette a b c d U p := by
  have h (l : Link a b c d) : Continuous fun U : Link a b c d → SU2 => U l := continuous_apply l
  exact (((h (p.1, p.2.val.1)).mul (h (step a b c d p.1 p.2.val.1, p.2.val.2))).mul (h (step a b c d p.1 p.2.val.2, p.2.val.1)).inv).mul
    (h (p.1, p.2.val.2)).inv

theorem action_continuous (a b c d : ℕ) : Continuous (action a b c d) := by
  unfold action
  exact continuous_finsetSum _ fun p _ => continuous_const.sub (halfTrace_continuous.comp (plaquette_continuous a b c d p))

/-- The Wilson measure has mass 1. -/
theorem wilsonMeasure_isProbability (β : ℝ) (a b c d : ℕ) : IsProbabilityMeasure (wilsonMeasure β a b c d) := by
  constructor
  have hc : Continuous fun U : Link a b c d → SU2 => Real.exp (-β * action a b c d U) :=
    Real.continuous_exp.comp (continuous_const.mul (action_continuous a b c d))
  have hi : Integrable (fun U : Link a b c d → SU2 => Real.exp (-β * action a b c d U)) (Measure.pi fun _ => haar) :=
    hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold wilsonMeasure
  rw [Measure.smul_apply, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    ← ofReal_integral_eq_lintegral_ofReal hi (Filter.Eventually.of_forall fun U => (Real.exp_pos _).le), smul_eq_mul]
  exact ENNReal.inv_mul_cancel (by simpa [Z] using Z_pos β a b c d) ENNReal.ofReal_ne_top

theorem wilsonMeasure_zero (a b c d : ℕ) : wilsonMeasure 0 a b c d = Measure.pi fun _ => haar := by
  have h : Z 0 a b c d = 1 := by simp [Z]
  unfold wilsonMeasure
  simp [h]

/-- At `β = 0` the sections at two different times are independent, so their mutual information vanishes. -/
theorem memoryAtZero : MemoryAtZero := by
  intro n hn h4
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  set N := 2 * (4 * m) with hN
  set μ : Measure (Link N N N (4 * m) → SU2) := Measure.pi fun _ => haar with hμ
  set X : (Link N N N (4 * m) → SU2) → Slice N N N := atTime N N N (4 * m) 0 with hX
  set Y : (Link N N N (4 * m) → SU2) → Slice N N N := atTime N N N (4 * m) (4 * m / 2) with hY
  have h0 : 0 < 4 * m := by omega
  -- the two sets of links
  let l₁ : Site3 N N N × Fin 3 → Link N N N (4 * m) := fun e => ((e.1.1, e.1.2.1, e.1.2.2, ⟨0 % (4 * m), Nat.mod_lt _ h0⟩), e.2.castSucc)
  let l₂ : Site3 N N N × Fin 3 → Link N N N (4 * m) := fun e => ((e.1.1, e.1.2.1, e.1.2.2, ⟨4 * m / 2 % (4 * m), Nat.mod_lt _ h0⟩), e.2.castSucc)
  have hXe : X = fun U e => U (l₁ e) := by
    funext U e
    simp only [hX, atTime, dite_eq_left h0, l₁]
  have hYe : Y = fun U e => U (l₂ e) := by
    funext U e
    simp only [hY, atTime, dite_eq_left h0, l₂]
  have hdis : Disjoint (Finset.univ.image l₁) (Finset.univ.image l₂) := by
    rw [Finset.disjoint_left]
    intro l h1 h2
    obtain ⟨e₁, -, rfl⟩ := Finset.mem_image.1 h1
    obtain ⟨e₂, -, h⟩ := Finset.mem_image.1 h2
    have ht := congrArg (fun l : Link N N N (4 * m) => l.1.2.2.2.val) h
    change 4 * m / 2 % (4 * m) = 0 % (4 * m) at ht
    rw [Nat.zero_mod, Nat.mod_eq_of_lt (by omega)] at ht
    omega
  have hind : ProbabilityTheory.iIndepFun (fun (l : Link N N N (4 * m)) (U : Link N N N (4 * m) → SU2) => U l) μ :=
    ProbabilityTheory.iIndepFun_pi (μ := fun _ : Link N N N (4 * m) => haar) (X := fun _ => id) (fun _ => aemeasurable_id)
  have h2 := hind.indepFun_finset (Finset.univ.image l₁) (Finset.univ.image l₂) hdis (fun l => measurable_pi_apply l)
  have hXY : ProbabilityTheory.IndepFun X Y μ := by
    rw [hXe, hYe]
    exact h2.comp (φ := fun u e => u ⟨l₁ e, Finset.mem_image_of_mem _ (Finset.mem_univ e)⟩)
      (ψ := fun u e => u ⟨l₂ e, Finset.mem_image_of_mem _ (Finset.mem_univ e)⟩)
      (measurable_pi_iff.2 fun _ => measurable_pi_apply _) (measurable_pi_iff.2 fun _ => measurable_pi_apply _)
  have mX : Measurable X := by rw [hXe]; exact measurable_pi_iff.2 fun _ => measurable_pi_apply _
  have mY : Measurable Y := by rw [hYe]; exact measurable_pi_iff.2 fun _ => measurable_pi_apply _
  have hlaw : sectionsLaw 0 (4 * m) = μ.map fun U => (X U, Y U) := by
    unfold sectionsLaw
    rw [wilsonMeasure_zero]
  have hprod : sectionsLaw 0 (4 * m) = (μ.map X).prod (μ.map Y) := by
    rw [hlaw]
    exact (ProbabilityTheory.indepFun_iff_map_prod_eq_prod_map_map mX.aemeasurable mY.aemeasurable).1 hXY
  have h1 : (sectionsLaw 0 (4 * m)).map Prod.fst = μ.map X := by
    rw [hlaw, Measure.map_map measurable_fst (mX.prodMk mY)]
    rfl
  have h3 : (sectionsLaw 0 (4 * m)).map Prod.snd = μ.map Y := by
    rw [hlaw, Measure.map_map measurable_snd (mX.prodMk mY)]
    rfl
  unfold OneBoxMemory sectionsInformation
  rw [h1, h3, hprod]
  haveI : IsProbabilityMeasure (μ.map X) := (Measure.isProbabilityMeasure_map_iff mX.aemeasurable).2 inferInstance
  haveI : IsProbabilityMeasure (μ.map Y) := (Measure.isProbabilityMeasure_map_iff mY.aemeasurable).2 inferInstance
  rw [InformationTheory.klDiv_self]
  exact zero_le

/-! ## Mean values -/

/-- **The two mean values are the same.** -/
theorem mean_eq (β : ℝ) (a b c d : ℕ) (f : Field → ℝ) :
    mean β a b c d f = D4.Limite4D.Cylindre.moyenne β (fun x : Link a b c d → Q => f (periodic a b c d (fun l => versSU2 (x l)))) := by
  unfold mean D4.Limite4D.Cylindre.moyenne D4.Limite4D.Cylindre.numerateur
  rw [Z_eq, integral_lift]
  have h : ∫ x : Link a b c d → Q, f (periodic a b c d fun l => versSU2 (x l)) * Real.exp (-β * action a b c d fun l => versSU2 (x l)) ∂(Measure.pi fun _ => haarSU2) =
      cst β a b c d * ∫ x : Link a b c d → Q, f (periodic a b c d fun l => versSU2 (x l)) * poids4 (D4.WilsonQuat.wilsonW β) a b c d x
        ∂(Measure.pi fun _ => haarSU2) := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x => by
      simp only [weight_lift]; ring)
  rw [h, mul_div_mul_left _ _ (cst_pos β a b c d).ne']

/-! ## Translations -/

/-- The field translated by `t`. -/
def shiftZ (t : SiteZ) (U : Field) : Field := fun l => U (l.1 + t, l.2)

theorem reduce_val (M : ℕ) (hM : 0 < M) (x : ℤ) : (((reduce M hM x).val : ℕ) : ℤ) = x % (M : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))

theorem reduce_reduce_add (M : ℕ) (hM : 0 < M) (x k : ℤ) : reduce M hM (((reduce M hM x).val : ℤ) + k) = reduce M hM (x + k) := by
  apply Fin.ext
  have h : ((((reduce M hM x).val : ℤ) + k) % (M : ℤ)) = (x + k) % (M : ℤ) := by rw [reduce_val, Int.emod_add_emod]
  exact congrArg Int.toNat h

theorem reduce_self (M : ℕ) (hM : 0 < M) (x : Fin M) : reduce M hM (x.val : ℤ) = x := by
  apply Fin.ext
  have h : ((x.val : ℤ) % (M : ℤ)) = (x.val : ℤ) := Int.emod_eq_of_lt (by omega) (by exact_mod_cast x.isLt)
  change (((x.val : ℤ) % (M : ℤ))).toNat = x.val
  rw [h]; simp

/-- Rotation of the cycle of `M` points by `k`. -/
def rot (M : ℕ) (hM : 0 < M) (k : ℤ) : Fin M ≃ Fin M where
  toFun x := reduce M hM ((x.val : ℤ) + k)
  invFun x := reduce M hM ((x.val : ℤ) + -k)
  left_inv x := by
    change reduce M hM (((reduce M hM ((x.val : ℤ) + k)).val : ℤ) + -k) = x
    rw [reduce_reduce_add, add_neg_cancel_right, reduce_self]
  right_inv x := by
    change reduce M hM (((reduce M hM ((x.val : ℤ) + -k)).val : ℤ) + k) = x
    rw [reduce_reduce_add, neg_add_cancel_right, reduce_self]

theorem rot_reduce (M : ℕ) (hM : 0 < M) (x k : ℤ) : rot M hM k (reduce M hM x) = reduce M hM (x + k) := reduce_reduce_add M hM x k

theorem next_eq_reduce {M : ℕ} (hM : 0 < M) (x : Fin M) : next x = reduce M hM ((x.val : ℤ) + 1) := by
  apply Fin.ext
  change (x.val + 1) % M = (((x.val : ℤ) + 1) % (M : ℤ)).toNat
  rw [show ((x.val : ℤ) + 1) = ((x.val + 1 : ℕ) : ℤ) by push_cast; ring, ← Int.natCast_mod, Int.toNat_natCast]

theorem next_rot (M : ℕ) (hM : 0 < M) (k : ℤ) (x : Fin M) : next (rot M hM k x) = rot M hM k (next x) := by
  rw [next_eq_reduce hM, next_eq_reduce hM x, rot_reduce]
  change reduce M hM (((reduce M hM ((x.val : ℤ) + k)).val : ℤ) + 1) = _
  rw [reduce_reduce_add, add_right_comm]

/-- The translation of the sites of the box. -/
def rotSite (a b c d : ℕ) (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (t : SiteZ) : Site a b c d ≃ Site a b c d :=
  (rot a h.1 t.1).prodCongr ((rot b h.2.1 t.2.1).prodCongr ((rot c h.2.2.1 t.2.2.1).prodCongr (rot d h.2.2.2 t.2.2.2)))

theorem step_rotSite {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (t : SiteZ) (v : Site a b c d) (i : Fin 4) :
    step a b c d (rotSite a b c d h t v) i = rotSite a b c d h t (step a b c d v i) := by
  obtain ⟨x, y, z, w⟩ := v
  have hi : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
  rcases hi with rfl | rfl | rfl | rfl <;> simp [step, rotSite, next_rot]

theorem periodic_shift {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (t : SiteZ) (U : Link a b c d → SU2) :
    shiftZ t (periodic a b c d U) = periodic a b c d (fun l => U (rotSite a b c d h t l.1, l.2)) := by
  funext l
  unfold shiftZ periodic
  simp only [dite_eq_left h]
  congr 2
  simp [rotSite, rot_reduce]

theorem action_rot {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (t : SiteZ) (U : Link a b c d → SU2) :
    action a b c d (fun l => U (rotSite a b c d h t l.1, l.2)) = action a b c d U := by
  unfold action
  refine Fintype.sum_equiv ((rotSite a b c d h t).prodCongr (Equiv.refl Plane)) _ _ fun p => ?_
  change _ = 1 - halfTrace (plaquette a b c d U (rotSite a b c d h t p.1, p.2))
  unfold plaquette
  simp only [step_rotSite]

theorem integral_reindex {I : Type} [Fintype I] (σ : I ≃ I) (g : (I → SU2) → ℝ) :
    ∫ U, g (fun i => U (σ i)) ∂(Measure.pi fun _ : I => haar) = ∫ U, g U ∂(Measure.pi fun _ : I => haar) := by
  have hp := measurePreserving_piCongrLeft (α := fun _ : I => SU2) (fun _ : I => haar) σ.symm
  have e : ∀ U : I → SU2, MeasurableEquiv.piCongrLeft (fun _ : I => SU2) σ.symm U = fun i => U (σ i) := fun U => by
    funext i
    have := MeasurableEquiv.piCongrLeft_apply_apply (β := fun _ : I => SU2) σ.symm U (σ i)
    rwa [σ.symm_apply_apply] at this
  have := hp.integral_comp' g
  simp only [e] at this
  exact this

/-- **The mean value of the periodic box is invariant under translations.** -/
theorem mean_shift (β : ℝ) {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (t : SiteZ) (f : Field → ℝ) :
    mean β a b c d (fun U => f (shiftZ t U)) = mean β a b c d f := by
  unfold mean
  congr 1
  have := integral_reindex ((rotSite a b c d h t).prodCongr (Equiv.refl (Fin 4)))
    (fun U => f (periodic a b c d U) * Real.exp (-β * action a b c d U))
  rw [← this]
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  change f (shiftZ t (periodic a b c d U)) * _ = f (periodic a b c d fun l => U (rotSite a b c d h t l.1, l.2)) * _
  rw [periodic_shift h]
  change _ = _ * Real.exp (-β * action a b c d fun l => U (rotSite a b c d h t l.1, l.2))
  rw [action_rot]

/-! ## One limit -/

/-- The links of the cube `[0,d]⁴`, as a finite type. -/
abbrev Cube (d : ℕ) := {k : (Fin 4 → Fin (d + 1)) × Fin 4 // (k.1 k.2).val < d}

/-- The same as a `Support` of the package `D4`. -/
def cubeSupport (d : ℕ) : D4.Limite4D.Cylindre.Support (Cube d) d where
  x i := i.1.1 0
  y i := i.1.1 1
  z i := i.1.1 2
  t i := i.1.1 3
  axe i := i.1.2
  hx i h := by have := i.2; rwa [h] at this
  hy i h := by have := i.2; rwa [h] at this
  hz i h := by have := i.2; rwa [h] at this
  ht i h := by have := i.2; rwa [h] at this

/-- The link of the cube at a link of `ℤ⁴` which lies in the cube. -/
def cubeLink (d : ℕ) (l : LinkZ) (h : InCube d l) : Cube d :=
  ⟨(fun i => ⟨(coord l.1 i).toNat, by have := h.1 i; omega⟩, l.2), by
    have h1 := (h.1 l.2).1
    have h2 := h.2
    change (coord l.1 l.2).toNat < d
    omega⟩

open Classical in
/-- A field on `ℤ⁴` which has the values `u` on the cube. -/
def extend (d : ℕ) (u : Cube d → Q) : Field := fun l => if h : InCube d l then versSU2 (u (cubeLink d l h)) else 1

theorem extend_measurable (d : ℕ) : Measurable (extend d) := by
  refine measurable_pi_iff.2 fun l => ?_
  unfold extend
  by_cases h : InCube d l
  · simp only [dite_eq_left h]
    exact versSU2_continuous.measurable.comp (measurable_pi_apply _)
  · simp only [dite_eq_right h]
    exact measurable_const

theorem reduce_eq_place (M : ℕ) (hM : 0 < M) (x : ℤ) (hx : 0 ≤ x) : reduce M hM x = D4.Limite4D.Cylindre.place M hM x.toNat := by
  apply Fin.ext
  obtain ⟨k, rfl⟩ := Int.eq_ofNat_of_zero_le hx
  change ((k : ℤ) % (M : ℤ)).toNat = k % M
  rw [← Int.natCast_mod, Int.toNat_natCast]

theorem extend_extrait {a b c e d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < e) (x : Link a b c e → Q) (l : LinkZ) (hl : InCube d l) :
    extend d ((cubeSupport d).extrait x) l = periodic a b c e (fun k => versSU2 (x k)) l := by
  have h0 : reduce a h.1 l.1.1 = D4.Limite4D.Cylindre.place a h.1 (coord l.1 0).toNat := reduce_eq_place a h.1 _ (hl.1 0).1
  have h1 : reduce b h.2.1 l.1.2.1 = D4.Limite4D.Cylindre.place b h.2.1 (coord l.1 1).toNat := reduce_eq_place b h.2.1 _ (hl.1 1).1
  have h2 : reduce c h.2.2.1 l.1.2.2.1 = D4.Limite4D.Cylindre.place c h.2.2.1 (coord l.1 2).toNat := reduce_eq_place c h.2.2.1 _ (hl.1 2).1
  have h3 : reduce e h.2.2.2 l.1.2.2.2 = D4.Limite4D.Cylindre.place e h.2.2.2 (coord l.1 3).toNat := reduce_eq_place e h.2.2.2 _ (hl.1 3).1
  unfold extend periodic D4.Limite4D.Cylindre.Support.extrait
  simp only [dite_eq_left h, dite_eq_left hl]
  rw [h0, h1, h2, h3]
  rfl

/-- The second conclusion in quaternions, as it is proved by the package `D4` for one small box (with `s = n`). -/
def LimitQuat (β : ℝ) (n : ℕ) : Prop :=
  ∀ (I : Type) (d : ℕ) (S : D4.Limite4D.Cylindre.Support I d) (F : (I → Q) → ℝ) (M : ℝ), Measurable F → (∀ u, |F u| ≤ M) →
    ∃ ν : ℝ, D4.Limite4D.Converge (D4.Limite4D.Cylindre.moyenneLocale β S F) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ, max (260 * n) (2 * d + 1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |D4.Limite4D.Cylindre.moyenneLocale β S F n₁ n₂ n₃ n₄ - ν| ≤ D4.Limite4D.borne n d M m

/-- `Converge` of `D4` and the limit of the statement, for two functions which agree when all sides are positive. -/
theorem boxLimit_of_converge {β ν : ℝ} {f : Field → ℝ} {w : ℕ → ℕ → ℕ → ℕ → ℝ} (h : D4.Limite4D.Converge w ν)
    (e : ∀ a b c d : ℕ, 0 < a → 0 < b → 0 < c → 0 < d → mean β a b c d f = w a b c d) : IsBoxLimit β f ν := by
  refine Metric.tendsto_atTop.2 fun ε hε => ?_
  obtain ⟨m, hm⟩ := h ε hε
  refine ⟨(m + 1, m + 1, m + 1, m + 1), fun p hp => ?_⟩
  obtain ⟨h1, h2, h3, h4⟩ : m + 1 ≤ p.1 ∧ m + 1 ≤ p.2.1 ∧ m + 1 ≤ p.2.2.1 ∧ m + 1 ≤ p.2.2.2 := ⟨hp.1, hp.2.1, hp.2.2.1, hp.2.2.2⟩
  rw [Real.dist_eq, e _ _ _ _ (by omega) (by omega) (by omega) (by omega)]
  exact hm _ _ _ _ (by omega) (by omega) (by omega) (by omega)

theorem withError_of_quat {β : ℝ} {n : ℕ} (hn : 0 < n) (H : LimitQuat β n) (d : ℕ) (f : Field → ℝ) (M : ℝ) (hf : Measurable f) (hM : ∀ U, |f U| ≤ M)
    (hr : ReadsOnly {l | InCube d l} f) :
    ∃ ν : ℝ, IsBoxLimit β f ν ∧ ∀ a b c e m : ℕ, max (260 * n) (2 * d + 1) ≤ m → m ≤ a → m ≤ b → m ≤ c → m ≤ e →
      |mean β a b c e f - ν| ≤ errorBound n d M m := by
  obtain ⟨ν, hc, herr⟩ := H (Cube d) d (cubeSupport d) (fun u => f (extend d u)) M (hf.comp (extend_measurable d)) (fun u => hM _)
  have key : ∀ a b c e : ℕ, 0 < a → 0 < b → 0 < c → 0 < e →
      mean β a b c e f = D4.Limite4D.Cylindre.moyenneLocale β (cubeSupport d) (fun u => f (extend d u)) a b c e := by
    intro a b c e ha hb hc' he
    rw [mean_eq]
    unfold D4.Limite4D.Cylindre.moyenneLocale
    congr 1
    funext x
    exact (hr _ _ fun l hl => extend_extrait ⟨ha, hb, hc', he⟩ x l hl).symm
  refine ⟨ν, boxLimit_of_converge hc key, fun a b c e m hm ha hb hc' he => ?_⟩
  have hm0 : 0 < m := by omega
  rw [key a b c e (by omega) (by omega) (by omega) (by omega)]
  exact herr a b c e m hm ha hb hc' he

/-- **The second conclusion of the statement**, from the one in quaternions. A finite set of links is brought into a cube by a translation. -/
theorem limitConclusion_of_quat {β : ℝ} {n : ℕ} (hn : 0 < n) (H : LimitQuat β n) : LimitConclusion β n where
  with_error := fun d f M hf hM hr => withError_of_quat hn H d f M hf hM hr
  finitely_many S f M hf hM hr := by
    set K : ℕ := S.sup fun l => (l.1.1.natAbs + l.1.2.1.natAbs) + (l.1.2.2.1.natAbs + l.1.2.2.2.natAbs) with hK
    set t : SiteZ := ((K : ℤ), (K : ℤ), (K : ℤ), (K : ℤ)) with ht
    have hsm : Measurable (shiftZ t) := measurable_pi_iff.2 fun l => measurable_pi_apply _
    have hr' : ReadsOnly {l | InCube (2 * K + 1) l} (fun U => f (shiftZ t U)) := by
      intro U V hUV
      refine hr _ _ fun l hl => hUV _ ?_
      have hk : (l.1.1.natAbs + l.1.2.1.natAbs) + (l.1.2.2.1.natAbs + l.1.2.2.2.natAbs) ≤ K :=
        Finset.le_sup (f := fun l : LinkZ => (l.1.1.natAbs + l.1.2.1.natAbs) + (l.1.2.2.1.natAbs + l.1.2.2.2.natAbs)) (Finset.mem_coe.1 hl)
      have hco : ∀ i, 0 ≤ coord (l.1 + t) i ∧ coord (l.1 + t) i ≤ 2 * (K : ℤ) := by
        intro i
        have hi : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
        rcases hi with rfl | rfl | rfl | rfl <;> simp [coord, ht] <;> omega
      refine ⟨fun i => ⟨(hco i).1, ?_⟩, ?_⟩
      · have := (hco i).2
        push_cast
        omega
      · have := (hco l.2).2
        change coord (l.1 + t) l.2 < ((2 * K + 1 : ℕ) : ℤ)
        push_cast
        omega
    obtain ⟨ν, hν, -⟩ := withError_of_quat hn H (2 * K + 1) (fun U => f (shiftZ t U)) M (hf.comp hsm) (fun U => hM _) hr'
    refine ⟨ν, hν.congr' ?_⟩
    filter_upwards [eventually_ge_atTop ((1, 1, 1, 1) : ℕ × ℕ × ℕ × ℕ)] with p hp
    exact mean_shift β ⟨hp.1, hp.2.1, hp.2.2.1, hp.2.2.2⟩ t f

/-! ## Wilson loops and the area law -/

theorem line_periodic {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (x : Link a b c d → Q) (s : SiteZ) (i : Fin 4) (k : ℕ) (g : Fin k → Q)
    (hg : ∀ j : Fin k, periodic a b c d (fun l => versSU2 (x l)) (s + along i (j.val : ℤ), i) = versSU2 (g j)) :
    line s i k (periodic a b c d (fun l => versSU2 (x l))) = versSU2 (List.ofFn g).prod := by
  unfold line
  rw [map_list_prod, List.map_ofFn]
  congr 1
  exact congrArg List.ofFn (funext hg)

theorem reduce_natCast (M : ℕ) (hM : 0 < M) (k : ℕ) : reduce M hM (k : ℤ) = D4.Limite4D.Cylindre.place M hM k :=
  reduce_eq_place M hM (k : ℤ) (by omega)

theorem reduce_zero (M : ℕ) (hM : 0 < M) : reduce M hM 0 = D4.Limite4D.Cylindre.place M hM 0 :=
  reduce_eq_place M hM 0 le_rfl

theorem wilsonLoop_periodic {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (x : Link a b c d → Q) (R T : ℕ) :
    wilsonLoop R T (periodic a b c d (fun l => versSU2 (x l))) =
      D4.Limite4D.Rectangle.demiTrace ((D4.Limite4D.Rectangle.bord R T).extrait x) := by
  set u := (D4.Limite4D.Rectangle.bord R T).extrait x with hu
  have h1 : line 0 0 R (periodic a b c d (fun l => versSU2 (x l))) = versSU2 (D4.Limite4D.Rectangle.segment (fun i : Fin R => (Sum.inl i, false)) u) := by
    refine line_periodic h x _ _ _ _ fun j => ?_
    rw [hu]
    unfold periodic D4.Limite4D.Cylindre.Support.extrait
    simp only [dite_eq_left h]
    congr 3
    simp [along, D4.Limite4D.Rectangle.bord, reduce_natCast, reduce_zero]
  have h2 : line (along 0 (R : ℤ)) 1 T (periodic a b c d (fun l => versSU2 (x l))) =
      versSU2 (D4.Limite4D.Rectangle.segment (fun i : Fin T => (Sum.inr i, true)) u) := by
    refine line_periodic h x _ _ _ _ fun j => ?_
    rw [hu]
    unfold periodic D4.Limite4D.Cylindre.Support.extrait
    simp only [dite_eq_left h]
    congr 3
    simp [along, D4.Limite4D.Rectangle.bord, reduce_natCast, reduce_zero]
  have h3 : line (along 1 (T : ℤ)) 0 R (periodic a b c d (fun l => versSU2 (x l))) =
      versSU2 (D4.Limite4D.Rectangle.segment (fun i : Fin R => (Sum.inl i, true)) u) := by
    refine line_periodic h x _ _ _ _ fun j => ?_
    rw [hu]
    unfold periodic D4.Limite4D.Cylindre.Support.extrait
    simp only [dite_eq_left h]
    congr 3
    simp [along, D4.Limite4D.Rectangle.bord, reduce_natCast, reduce_zero]
  have h4 : line 0 1 T (periodic a b c d (fun l => versSU2 (x l))) = versSU2 (D4.Limite4D.Rectangle.segment (fun i : Fin T => (Sum.inr i, false)) u) := by
    refine line_periodic h x _ _ _ _ fun j => ?_
    rw [hu]
    unfold periodic D4.Limite4D.Cylindre.Support.extrait
    simp only [dite_eq_left h]
    congr 3
    simp [along, D4.Limite4D.Rectangle.bord, reduce_natCast, reduce_zero]
  unfold wilsonLoop D4.Limite4D.Rectangle.demiTrace D4.Limite4D.Rectangle.hol
  rw [h1, h2, h3, h4, ← map_inv, ← map_inv, ← map_mul, ← map_mul, ← map_mul, halfTrace_versSU2]

theorem mean_wilsonLoop (β : ℝ) {a b c d : ℕ} (h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d) (R T : ℕ) :
    mean β a b c d (wilsonLoop R T) = D4.Limite4D.Rectangle.Wilson β R T a b c d := by
  rw [mean_eq, D4.Limite4D.Rectangle.Wilson_eq]
  congr 1
  funext x
  exact wilsonLoop_periodic h x R T

/-- The third conclusion in quaternions. -/
def AreaQuat (β : ℝ) (n : ℕ) : Prop :=
  ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → ∃ ν : ℝ, D4.Limite4D.Converge (D4.Limite4D.Rectangle.Wilson β R T) ν ∧ 0 ≤ ν ∧ ν ≤ Real.exp (-(3 / (1400 * (n : ℝ)) ^ 2) * R * T) ∧
    ∀ a b c d m : ℕ, max (260 * n) (2 * max R T + 1) ≤ m → m ≤ a → m ≤ b → m ≤ c → m ≤ d →
      |D4.Limite4D.Rectangle.Wilson β R T a b c d - ν| ≤ D4.Limite4D.borne n (max R T) 1 m

theorem areaConclusion_of_quat {β : ℝ} {n : ℕ} (H : AreaQuat β n) : AreaConclusion β n := by
  intro R T hR hT
  obtain ⟨ν, hc, h0, h1, -⟩ := H R T hR hT
  exact ⟨ν, boxLimit_of_converge hc fun a b c d ha hb hc' hd => mean_wilsonLoop β ⟨ha, hb, hc', hd⟩ R T, h0, h1⟩

/-! ## The three conclusions together -/

/-- The first conclusion in quaternions. -/
def GapQuat (β : ℝ) (n : ℕ) : Prop :=
  ∀ U V W : ℕ, Even U → Even V → Even W → 2 * n ≤ U → 2 * n ≤ V → 2 * n ≤ W → D4.Rectangles.SortieR β U V W 1 (Real.exp (-(1 / (5 * (n : ℝ)))))

/-- **The dictionary for the conclusions**: what is proved in quaternions gives the conclusions of the statement, in matrices. -/
theorem conclusions_of_quat {β : ℝ} {n : ℕ} (hn : 0 < n) (hg : GapQuat β n) (hl : LimitQuat β n) (ha : AreaQuat β n) : Conclusions β n where
  gap M₁ M₂ M₃ e1 e2 e3 h1 h2 h3 := gap_of_sortie (hg M₁ M₂ M₃ e1 e2 e3 h1 h2 h3)
  limit := limitConclusion_of_quat hn hl
  area := areaConclusion_of_quat ha

end Bridge

end OneSmallBox

#print axioms OneSmallBox.Bridge.Z_eq
#print axioms OneSmallBox.Bridge.oneBoxRatio_iff
#print axioms OneSmallBox.Bridge.ratioAtZero
#print axioms OneSmallBox.Bridge.wilsonMeasure_isProbability
#print axioms OneSmallBox.Bridge.memoryAtZero
#print axioms OneSmallBox.Bridge.transferKernel_eq
#print axioms OneSmallBox.Bridge.kernelReadsLattice
#print axioms OneSmallBox.Bridge.mean_eq
#print axioms OneSmallBox.Bridge.mean_shift
#print axioms OneSmallBox.Bridge.gap_of_sortie
#print axioms OneSmallBox.Bridge.limitConclusion_of_quat
#print axioms OneSmallBox.Bridge.areaConclusion_of_quat
#print axioms OneSmallBox.Bridge.conclusions_of_quat
