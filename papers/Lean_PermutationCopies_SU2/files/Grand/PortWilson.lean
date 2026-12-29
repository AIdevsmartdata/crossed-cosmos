/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import StatementGrand
import Grand.PortNorm
/- Gap-only adaptation of Grand.Matrices and Grand.Rapport. The operator bound is used directly, with no area law or higher powers. -/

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

open D4.MassGap.SlabKernelOperator D4.MassGap.KernelEigen

theorem gap_of_trace_ratio (β : ℝ) (a b c : ℕ) {m : ℝ} (hm : 0 < m)
    (H : ∀ {J : Type} {l : J → ℝ}, (∀ d, 2 ≤ d → HasSum (fun j => l j ^ d) (ZHaar β a b c d)) →
      ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * Real.exp (-m)) : Gap β a b c m := by
  let t := Real.exp (-m)
  have ht0 : 0 ≤ t := (Real.exp_pos _).le
  have ht1 : t < 1 := Real.exp_lt_one_iff.mpr (neg_lt_zero.mpr hm)
  have hsym := noyauT_symm β a b c
  obtain ⟨C, hC0, hkb, φ, c0, hφ, hnorm⟩ :=
    existe_estPropre_norme (mesTranche a b c) (noyauT_continu β a b c) hsym (noyauT_pos β a b c)
  have hc0 := (signe_estPropre_SU2Haar β a b c hφ).1
  rw [abs_of_pos hc0] at hnorm
  have H' : ∀ {J : Type} {l : J → ℝ}, (∀ d, 2 ≤ d → HasSum (fun j => l j ^ d)
      (Noyau.cyc (mesTranche a b c) (noyauT β a b c) d)) →
      ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * t :=
    fun h => H fun d hd => by rw [ZHaar_cyc]; exact h d hd
  have hf := Grand.norm_orthogonal_le (noyauT_continu β a b c) hsym hC0 hkb hφ hc0 hnorm ht0 ht1 H'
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
    set K := kernelCLM (noyauT β a b c) C (kmeas (noyauT_continu β a b c)) hC0 hkb
      (mesTranche a b c) (mesTranche a b c) with hK
    have hb : ‖K F‖ ^ 2 ≤ t ^ 2 * c0 ^ 2 * ‖F‖ ^ 2 := by
      simpa only [mul_pow, mul_comm (c0 ^ 2) (t ^ 2)] using hf F horth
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
    have htm : t ≤ Real.exp (-m) := le_rfl
    have ht2 : t ^ 2 ≤ Real.exp (-m) ^ 2 := pow_le_pow_left₀ ht0 htm 2
    calc κ ^ 2 * ‖K F‖ ^ 2 ≤ κ ^ 2 * (t ^ 2 * c0 ^ 2 * ‖F‖ ^ 2) := mul_le_mul_of_nonneg_left hb (sq_nonneg _)
      _ ≤ κ ^ 2 * (Real.exp (-m) ^ 2 * c0 ^ 2 * ‖F‖ ^ 2) := by
          refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right ht2 (sq_nonneg _)) (sq_nonneg _)) (sq_nonneg _)
      _ = (κ * c0 * Real.exp (-m)) ^ 2 * ‖F‖ ^ 2 := by ring

end Bridge

theorem ratioTestGapOnly (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hR : OneBoxRatio β n) : GapConclusion β n := by
  have h2 : 2 ∣ n := (by norm_num : (2 : ℕ) ∣ 4).trans h4
  have hq := (Bridge.oneBoxRatio_iff β h2).1 hR
  intro a b c ea eb ec ha hb hc
  refine Bridge.gap_of_trace_ratio β a b c (by positivity) ?_
  intro J l hl
  exact OneBox4.ratio_gap (ZHaar β) (Grand.boites β) hn h4
    (ZHaar_pos _ _ _ _ _) hq ea eb ec ha hb hc hl

#print axioms ratioTestGapOnly
end OneSmallBox
