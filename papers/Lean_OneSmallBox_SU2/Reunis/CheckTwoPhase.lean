/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Reading
import TwoPhase.ThickReading
import TwoPhase.Theta
import TwoPhase.Examples
import StatementTwoPhase

/-!
# Check: the statements of `Statement.lean`, written with matrices, are proved by the files of the folder `TwoPhase`, written with unit quaternions

The dictionary between quaternions and matrices follows `CheckStatement.lean` of the one-box test in dimension three, here for rectangular slices and with twists.
-/

open MeasureTheory

noncomputable section

namespace CheckStatement

open Haar3 Haar3.Aire Haar3.Torsions Haar3.Cube Relecture ChaineHaar ChaineHaar.Haar
open OneInequality (halfTrace Slice sliceAction layerAction transferKernel sliceMeasure minusOne centre seam)

/-! ## The partition functions -/

theorem twistSign_eq (x y z : Bool) {a b c : ℕ} (p : OneInequality.Site a b c × OneInequality.Plane) :
    OneInequality.twistSign x y z p = if EstTordue8 x y z (a := a) (b := b) (c := c) p then -1 else 1 := by
  unfold OneInequality.twistSign
  exact if_congr Iff.rfl rfl rfl

theorem twistedAction_eq (x y z : Bool) (a b c : ℕ) (U : OneInequality.Link a b c → OneInequality.SU2) :
    OneInequality.twistedAction x y z a b c U = Relecture.actionTordue a b c (EstTordue8 x y z) U := by
  unfold OneInequality.twistedAction Relecture.actionTordue
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [twistSign_eq]
  rfl

theorem Ztwisted_eq (β : ℝ) (x y z : Bool) (a b c : ℕ) : OneInequality.Ztwisted β x y z a b c = Real.exp (-(3 * β * ((a : ℝ) * b * c))) * Z8 β x y z a b c := by
  have h := Relecture.ZtexteTordu_eq β a b c (EstTordue8 x y z)
  refine Eq.trans ?_ h
  unfold OneInequality.Ztwisted Relecture.ZtexteTordu
  simp only [twistedAction_eq]
  rfl

/-- The short axis goes from the place 0 to the place 2. -/
theorem Z8_turn (β : ℝ) (x y z : Bool) (s a b : ℕ) : Z8 β x y z s a b = Z8 β y z x a b s := by rw [Z8_sym01, Z8_sym12]

theorem P_eq (β : ℝ) (s a b : ℕ) : OneInequality.P β s a b = Real.exp (-(3 * β * ((s : ℝ) * a * b))) * ((∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z a b s) / 4) := by
  have t := fun x y z => Z8_turn β x y z s a b
  unfold OneInequality.P
  simp only [Ztwisted_eq, t, Fintype.sum_bool]
  ring

theorem W_eq (β : ℝ) (s a b : ℕ) : OneInequality.W β s a b = Real.exp (-(3 * β * ((s : ℝ) * a * b))) * TwoPhase.W₂ β s a b := by
  have t := fun x y z => Z8_turn β x y z s a b
  unfold OneInequality.W TwoPhase.W₂
  simp only [Ztwisted_eq, t, Fintype.sum_bool]
  ring

/-! ## Unit quaternions and matrices -/

/-- The unit quaternions. -/
abbrev Q := unitary (Quaternion ℝ)

/-- Unit quaternions and matrices of SU(2): a homeomorphism. -/
def toMatrix : Q ≃ₜ OneInequality.SU2 := Continuous.homeoOfEquivCompactToT2 (f := Relecture.isoSU2.toEquiv) Relecture.versSU2_continue

theorem toMatrix_apply (u : Q) : toMatrix u = Relecture.versSU2 u := rfl

/-- It carries the Haar measure to the Haar measure. -/
theorem haar_map : MeasurePreserving toMatrix haarSU2 OneInequality.haar := by
  refine ⟨toMatrix.continuous.measurable, ?_⟩
  have e : (toMatrix : Q → OneInequality.SU2) = Relecture.versSU2 := rfl
  rw [e]
  exact Relecture.haar_transporte

theorem halfTrace_toMatrix (u : Q) : halfTrace (toMatrix u) = (u : Quaternion ℝ).re := (Relecture.demi_trace u).symm

theorem halfTrace_four (a b c e : Q) :
    halfTrace (toMatrix a * toMatrix b * (toMatrix c)⁻¹ * (toMatrix e)⁻¹) = ((a * b * c⁻¹ * e⁻¹ : Q) : Quaternion ℝ).re := by
  rw [← halfTrace_toMatrix]
  simp only [toMatrix_apply, map_mul, map_inv]

/-- The quaternion `-1` gives the matrix `-1`. -/
theorem toMatrix_neg (u : Q) : toMatrix (-u) = minusOne * toMatrix u := by
  have h1 : toMatrix (-1) = minusOne := by
    apply Subtype.ext
    change Relecture.mat ((-1 : Q) : Quaternion ℝ) = -1
    have h : ((-1 : Q) : Quaternion ℝ) = -1 := rfl
    rw [h]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [Relecture.mat, Complex.ext_iff]
  rw [← h1, toMatrix_apply, toMatrix_apply, toMatrix_apply, ← map_mul, neg_one_mul]

/-- One matrix for each index. -/
def fieldMap (I : Type) : (I → Q) ≃ₜ (I → OneInequality.SU2) := Homeomorph.piCongrRight fun _ => toMatrix

instance : IsProbabilityMeasure OneInequality.haar := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts OneInequality.SU2))⟩

theorem field_map (I : Type) [Fintype I] : MeasurePreserving (fieldMap I) (Measure.pi fun _ => haarSU2) (Measure.pi fun _ => OneInequality.haar) :=
  measurePreserving_pi _ _ fun _ => haar_map

theorem integral_field {I : Type} [Fintype I] (G : (I → OneInequality.SU2) → ℝ) :
    ∫ W, G W ∂(Measure.pi fun _ : I => OneInequality.haar) = ∫ W : I → Q, G (fieldMap I W) ∂(Measure.pi fun _ : I => haarSU2) :=
  ((field_map I).integral_comp (fieldMap I).measurableEmbedding G).symm

/-! ## The kernel of the transfer operator -/

section Kernel

variable {s L : ℕ}

theorem halfTrace_plaquette (U : Lien2 s L → Q) (v : Fin s × Fin L) :
    halfTrace (fieldMap _ U (v, 0) * fieldMap _ U (OneInequality.step2 v 0, 1) * (fieldMap _ U (OneInequality.step2 v 1, 0))⁻¹ * (fieldMap _ U (v, 1))⁻¹) =
      ((U (v, 0) * U (pas2 s L v 0, 1) * (U (pas2 s L v 1, 0))⁻¹ * (U (v, 1))⁻¹ : Q) : Quaternion ℝ).re :=
  halfTrace_four _ _ _ _

/-- The only plane of the slice. -/
theorem sum_planes (F : Face2 s L → ℝ) : ∑ p, F p = ∑ v : Fin s × Fin L, F (v, ⟨(0, 1), by decide⟩) := by
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun v _ => ?_
  refine Fintype.sum_eq_single _ fun q hq => absurd ?_ hq
  obtain ⟨⟨i, j⟩, hij⟩ := q
  have h1 : i.val < j.val := hij
  have h2 := j.isLt
  apply Subtype.ext
  apply Prod.ext <;> apply Fin.ext <;> simp <;> omega

theorem couplageS8_eq (β : ℝ) (z : Bool) (p : Face2 s L) : couplageS8 β z s L p = β * (if z = true ∧ p.1.1.val = 0 ∧ p.1.2.val = 0 then -1 else 1) := by
  cases z
  · simp [couplageS8]
  · simp only [couplageS8, couplageMag, ite_true, true_and]
    split_ifs <;> ring

theorem faceHol_eq (U : Lien2 s L → Q) (v : Fin s × Fin L) :
    TransfertFini.faceHol U (BoiteWilson.bordCarre (pas2 s L) (v, ⟨(0, 1), by decide⟩)) = U (v, 0) * U (pas2 s L v 0, 1) * (U (pas2 s L v 1, 0))⁻¹ * (U (v, 1))⁻¹ := by
  simp [TransfertFini.faceHol, BoiteWilson.bordCarre, mul_assoc]

theorem spatial_eq (β : ℝ) (z : Bool) (U : Lien2 s L → Q) :
    poidsK (pas2 s L) (couplageS8 β z s L) U = Real.exp (β * ((s : ℝ) * L)) * Real.exp (-β * sliceAction z (fieldMap _ U)) := by
  have e : poidsK (pas2 s L) (couplageS8 β z s L) U =
      Real.exp (∑ v : Fin s × Fin L, β * ((if z = true ∧ v.1.val = 0 ∧ v.2.val = 0 then -1 else 1) *
        ((U (v, 0) * U (pas2 s L v 0, 1) * (U (pas2 s L v 1, 0))⁻¹ * (U (v, 1))⁻¹ : Q) : Quaternion ℝ).re)) := by
    unfold poidsK WilsonQuat.wilsonW
    rw [← Real.exp_sum]
    congr 1
    refine (sum_planes _).trans (Finset.sum_congr rfl fun v _ => ?_)
    rw [couplageS8_eq, faceHol_eq, mul_assoc β]
  rw [e, ← Real.exp_add]
  congr 1
  unfold sliceAction
  simp only [halfTrace_plaquette]
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

theorem temporal_eq (β : ℝ) (U : Lien2 s L → Q) (h : Site2 s L → Q) (U' : Lien2 s L → Q) :
    tempK (fun _ => β) U h U' = Real.exp (2 * β * ((s : ℝ) * L)) * Real.exp (-β * layerAction (fieldMap _ U) (fieldMap _ h) (fieldMap _ U')) := by
  have e : tempK (fun _ => β) U h U' = Real.exp (∑ e : Lien2 s L, β * ((U e * h (pas2 s L e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹ : Q) : Quaternion ℝ).re) := by
    unfold tempK WilsonQuat.wilsonW
    rw [← Real.exp_sum]
  rw [e, ← Real.exp_add]
  congr 1
  unfold layerAction
  have t : ∀ e : (Fin s × Fin L) × Fin 2, halfTrace (fieldMap _ U e * fieldMap _ h (OneInequality.step2 e.1 e.2) * (fieldMap _ U' e)⁻¹ * (fieldMap _ h e.1)⁻¹) =
      ((U e * h (pas2 s L e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹ : Q) : Quaternion ℝ).re := fun e => halfTrace_four _ _ _ _
  simp only [t]
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin, Fintype.card_fin, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

/-- The kernel of `Statement.lean` is the kernel `noyau8` of `Haar3.lean`, up to a factor. -/
theorem kernel_eq (β : ℝ) (z : Bool) (U U' : Lien2 s L → Q) :
    transferKernel β z s L (fieldMap _ U) (fieldMap _ U') = Real.exp (-(3 * β * ((s : ℝ) * L))) * noyau8 β z s L U U' := by
  have r : ∀ V : Lien2 s L → Q, Real.sqrt (poidsK (pas2 s L) (couplageS8 β z s L) V) = Real.exp (β * ((s : ℝ) * L) / 2) * Real.exp (-β / 2 * sliceAction z (fieldMap _ V)) := fun V => by
    rw [spatial_eq, ← Real.exp_add, ← Real.exp_add, Real.sqrt_eq_iff_mul_self_eq (Real.exp_pos _).le (Real.exp_pos _).le, ← Real.exp_add]
    congr 1
    ring
  rw [noyau8_eq, r, r]
  unfold transferKernel
  rw [integral_field]
  simp only [temporal_eq, integral_const_mul]
  have f : Real.exp (-(3 * β * ((s : ℝ) * L))) * (Real.exp (β * ((s : ℝ) * L) / 2) * Real.exp (2 * β * ((s : ℝ) * L)) * Real.exp (β * ((s : ℝ) * L) / 2)) = 1 := by
    rw [← Real.exp_add, ← Real.exp_add, ← Real.exp_add, ← Real.exp_zero]
    congr 1
    ring
  linear_combination (-(Real.exp (-β / 2 * sliceAction z (fieldMap _ U)) * (∫ h : Fin s × Fin L → Q, Real.exp (-β * layerAction (fieldMap _ U) (fieldMap _ h) (fieldMap _ U')) ∂(Measure.pi fun _ => haarSU2)) *
    Real.exp (-β / 2 * sliceAction z (fieldMap _ U')))) * f

/-! ## The flips -/

theorem centre_eq (U : Lien2 s L → Q) : centre (fieldMap _ U) = fieldMap _ (Haar3.Aire.flip s L U) := by
  funext e
  change (if e.2.val = 0 ∧ e.1.1.val = 0 then minusOne * toMatrix (U e) else toMatrix (U e)) = toMatrix (if e.2.val = 0 ∧ e.1.1.val = 0 then -U e else U e)
  split_ifs
  · rw [toMatrix_neg]
  · rfl

theorem seam_eq (U : Lien2 s L → Q) : seam (fieldMap _ U) = fieldMap _ (flip1 s L U) := by
  funext e
  change (if e.2.val = 1 ∧ e.1.2.val = 0 then minusOne * toMatrix (U e) else toMatrix (U e)) = toMatrix (if e.2.val = 1 ∧ e.1.2.val = 0 then -U e else U e)
  split_ifs
  · rw [toMatrix_neg]
  · rfl

/-! ## Integrals over slices -/

instance (s L : ℕ) : IsProbabilityMeasure (sliceMeasure s L) := by
  unfold sliceMeasure
  infer_instance

theorem slice_map (s L : ℕ) : MeasurePreserving (fieldMap (Lien2 s L)) (mesTranche2 s L) (sliceMeasure s L) := field_map _

theorem integral_slice (G : Slice s L → ℝ) : ∫ U, G U ∂sliceMeasure s L = ∫ U, G (fieldMap (Lien2 s L) U) ∂mesTranche2 s L := integral_field G

/-- The factor between the two kernels. -/
def scale (β : ℝ) (s L : ℕ) : ℝ := Real.exp (-(3 * β * ((s : ℝ) * L)))

theorem scale_pos (β : ℝ) (s L : ℕ) : 0 < scale β s L := Real.exp_pos _

/-- The operator in the two languages. -/
theorem operator_eq (β : ℝ) (f : Slice s L → ℝ) (U : Lien2 s L → Q) :
    ∫ U', transferKernel β false s L (fieldMap _ U) U' * f U' ∂sliceMeasure s L = scale β s L * ∫ U', noyau2 β s L U U' * f (fieldMap _ U') ∂mesTranche2 s L := by
  rw [integral_slice, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun U' => ?_)
  change transferKernel β false s L (fieldMap _ U) (fieldMap _ U') * _ = _
  rw [kernel_eq, mul_assoc]
  rfl

theorem operator_sq (β : ℝ) (f : Slice s L → ℝ) :
    ∫ U, (∫ U', transferKernel β false s L U U' * f U' ∂sliceMeasure s L) ^ 2 ∂sliceMeasure s L =
      scale β s L ^ 2 * ∫ X, (∫ Y, noyau2 β s L X Y * f (fieldMap _ Y) ∂mesTranche2 s L) ^ 2 ∂mesTranche2 s L := by
  rw [integral_slice, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun X => ?_)
  change (∫ U', transferKernel β false s L (fieldMap _ X) U' * f U' ∂sliceMeasure s L) ^ 2 = _
  rw [operator_eq, mul_pow]

end Kernel

/-! ## Statement 2 -/

/-- The two normalisations of the partition function of the box `s × L × u`: one factor for each step of the transfer operator. -/
theorem Z_scale (β : ℝ) (x y z : Bool) (s L u : ℕ) : OneInequality.Ztwisted β x y z s L u = scale β s L ^ u * Z8 β x y z s L u := by
  rw [Ztwisted_eq, scale, ← Real.exp_nat_mul]
  congr 2
  ring

theorem P_scale (β : ℝ) (s u L : ℕ) : OneInequality.P β s u L = scale β s L ^ u * TwoPhase.quarter β s u L := by
  rw [P_eq, scale, ← Real.exp_nat_mul, TwoPhase.quarter]
  congr 2
  ring

theorem two_vacua_matrices {β : ℝ} (hβ : 0 ≤ β) {s L : ℕ} {m ε : ℝ} (h : TwoPhase.DeuxVidesProches β s L 1 (Real.exp (-m)) ε) : OneInequality.TwoVacua β s L m ε := by
  obtain ⟨ψ, φ, lam, mu, hlam, h1, h2, ψc, φc, ψ0, ψe, φo, ψv, φv, φ0, gap, near, ⟨tr1, tr2⟩, mupos⟩ := h
  have hmu := mupos hβ
  rw [abs_of_pos hmu] at h1 h2 near
  simp only [abs_of_pos hmu, one_mul] at tr1 tr2
  have turn : ∀ u, Z8 β false false false s L u = Z8 β false false false u L s := fun u => by rw [Z8_sym02]
  have c0 := scale_pos β s L
  let e := fieldMap (Lien2 s L)
  have es : ∀ U, e.symm (e U) = U := e.symm_apply_apply
  refine ⟨fun U => ψ (e.symm U), fun U => φ (e.symm U), scale β s L * lam, scale β s L * mu, mul_pos c0 hlam, ?_, mul_le_mul_of_nonneg_left h2 c0.le, ?_, ψc.comp e.symm.continuous, φc.comp e.symm.continuous,
    fun U => ψ0 _, fun h0 => φ0 ?_, fun U => ?_, fun U => ?_, fun U => ?_, fun U => ?_, fun f hf fψ fφ => ?_, fun u hu => ?_, fun u hu hLu => ?_⟩
  · calc scale β s L * lam * Real.exp (-m) = scale β s L * (Real.exp (-m) * lam) := by ring
      _ < _ := mul_lt_mul_of_pos_left h1 c0
  · calc (1 - ε) * (scale β s L * lam) = scale β s L * ((1 - ε) * lam) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left near c0.le
  · funext U
    have := congrFun h0 (e U)
    change φ (e.symm (e U)) = 0 at this
    rwa [es] at this
  · obtain ⟨X, rfl⟩ := e.surjective U
    change ψ (e.symm (centre (fieldMap _ X))) = ψ (e.symm (e X))
    rw [centre_eq, es, es, ψe]
  · obtain ⟨X, rfl⟩ := e.surjective U
    change φ (e.symm (centre (fieldMap _ X))) = -φ (e.symm (e X))
    rw [centre_eq, es, es, φo]
  · obtain ⟨X, rfl⟩ := e.surjective U
    refine (operator_eq β _ X).trans ?_
    change scale β s L * ∫ U', noyau2 β s L X U' * ψ (e.symm (e U')) ∂mesTranche2 s L = _
    simp only [es]
    rw [ψv, mul_assoc]
  · obtain ⟨X, rfl⟩ := e.surjective U
    refine (operator_eq β _ X).trans ?_
    change scale β s L * ∫ U', noyau2 β s L X U' * φ (e.symm (e U')) ∂mesTranche2 s L = _
    simp only [es]
    rw [φv, mul_assoc]
  · have hf' : MemLp (fun X => f (e X)) 2 (mesTranche2 s L) := hf.comp_measurePreserving (slice_map s L)
    rw [integral_slice] at fψ fφ
    have o1 : ∫ X, f (e X) * ψ X ∂mesTranche2 s L = 0 := by
      refine Eq.trans ?_ fψ
      refine integral_congr_ae (Filter.Eventually.of_forall fun X => ?_)
      change _ = f (e X) * ψ (e.symm (e X))
      rw [es]
    have o2 : ∫ X, f (e X) * φ X ∂mesTranche2 s L = 0 := by
      refine Eq.trans ?_ fφ
      refine integral_congr_ae (Filter.Eventually.of_forall fun X => ?_)
      change _ = f (e X) * φ (e.symm (e X))
      rw [es]
    have g := gap _ hf' o1 o2
    rw [operator_sq, integral_slice]
    calc scale β s L ^ 2 * ∫ X, (∫ Y, noyau2 β s L X Y * f (e Y) ∂mesTranche2 s L) ^ 2 ∂mesTranche2 s L ≤ scale β s L ^ 2 * ((Real.exp (-m) * lam) ^ 2 * ∫ X, f (e X) ^ 2 ∂mesTranche2 s L) :=
          mul_le_mul_of_nonneg_left g (sq_nonneg _)
      _ = _ := by ring
  · rw [Z_scale, turn, mul_pow, mul_pow, ← mul_add]
    exact mul_le_mul_of_nonneg_left (tr1 u hu) (pow_pos c0 u).le
  · rw [Z_scale, turn]
    calc scale β s L ^ u * Z8 β false false false u L s ≤ scale β s L ^ u * (lam ^ u + mu ^ u + 2 * (Real.exp (-m) * lam) ^ u) := mul_le_mul_of_nonneg_left (tr2 u hLu) (pow_pos c0 u).le
      _ = _ := by simp only [mul_pow]; ring

/-- **Statement 2 of `Statement.lean` is proved.** -/
theorem twoVacuaFromOneBox : OneInequality.TwoVacuaFromOneBox := by
  intro β s l hβ _ hl test L hL
  refine two_vacua_matrices hβ (TwoPhase.critere_deux_phases_positif hβ hl ?_ hL)
  rw [W_eq, W_eq, mul_pow, mul_pow] at test
  have e : Real.exp (-(3 * β * ((s : ℝ) * (6 * l : ℕ) * (8 * l : ℕ)))) ^ 4 = Real.exp (-(3 * β * ((s : ℝ) * (8 * l : ℕ) * (8 * l : ℕ)))) ^ 3 := by
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [e] at test
  exact le_of_mul_le_mul_left (by linarith) (pow_pos (Real.exp_pos (-(3 * β * ((s : ℝ) * (8 * l : ℕ) * (8 * l : ℕ))))) 3)

/-! ## Statement 1 -/

/-- On the functions which are even under the two flips, the projected kernel acts as the transfer kernel. -/
theorem neutral_kernel (β : ℝ) (s L : ℕ) {g : (Lien2 s L → Q) → ℝ} (hg : Integrable g (mesTranche2 s L)) (h0 : ∀ᵐ U ∂mesTranche2 s L, g (Haar3.Aire.flip s L U) = g U)
    (h1 : ∀ᵐ U ∂mesTranche2 s L, g (flip1 s L U) = g U) (U : Lien2 s L → Q) :
    ∫ U', noyauS8 β false false false s L U U' * g U' ∂mesTranche2 s L = ∫ U', noyau2 β s L U U' * g U' ∂mesTranche2 s L := by
  -- the flips go from one argument of the kernel to the other
  have k0 : ∀ V W, noyau2 β s L (Haar3.Aire.flip s L V) W = noyau2 β s L V (Haar3.Aire.flip s L W) := fun V W => by rw [← noyau2_flip_flip, Haar3.Aire.flip_flip]
  have k1 : ∀ V W, noyau2 β s L (flip1 s L V) W = noyau2 β s L V (flip1 s L W) := fun V W => by rw [← noyau2_flip1_flip1, flip1_flip1]
  let e0 : (Lien2 s L → Q) ≃ᵐ (Lien2 s L → Q) := ⟨⟨Haar3.Aire.flip s L, Haar3.Aire.flip s L, Haar3.Aire.flip_flip s L, Haar3.Aire.flip_flip s L⟩, (flip_preserve s L).measurable, (flip_preserve s L).measurable⟩
  let e1 : (Lien2 s L → Q) ≃ᵐ (Lien2 s L → Q) := ⟨⟨flip1 s L, flip1 s L, flip1_flip1 s L, flip1_flip1 s L⟩, (flip1_preserve s L).measurable, (flip1_preserve s L).measurable⟩
  have s0 : ∀ V, ∫ W, noyau2 β s L (Haar3.Aire.flip s L V) W * g W ∂mesTranche2 s L = ∫ W, noyau2 β s L V W * g W ∂mesTranche2 s L := fun V => by
    rw [← MeasurePreserving.integral_comp' (f := e0) (flip_preserve s L) fun W => noyau2 β s L (Haar3.Aire.flip s L V) W * g W]
    refine integral_congr_ae ?_
    filter_upwards [h0] with W hW
    change noyau2 β s L (Haar3.Aire.flip s L V) (Haar3.Aire.flip s L W) * g (Haar3.Aire.flip s L W) = _
    rw [noyau2_flip_flip, hW]
  have s1 : ∀ V, ∫ W, noyau2 β s L (flip1 s L V) W * g W ∂mesTranche2 s L = ∫ W, noyau2 β s L V W * g W ∂mesTranche2 s L := fun V => by
    rw [← MeasurePreserving.integral_comp' (f := e1) (flip1_preserve s L) fun W => noyau2 β s L (flip1 s L V) W * g W]
    refine integral_congr_ae ?_
    filter_upwards [h1] with W hW
    change noyau2 β s L (flip1 s L V) (flip1 s L W) * g (flip1 s L W) = _
    rw [noyau2_flip1_flip1, hW]
  obtain ⟨C, -, hC⟩ := OneBox.exists_bound (noyau2_continu β s L)
  have int : ∀ V, Integrable (fun W => noyau2 β s L V W * g W) (mesTranche2 s L) := fun V =>
    MassGap.SlabKernelOperator.integrable_row_mul (MassGap.KernelEigen.kmeas (noyau2_continu β s L)) hC hg V
  have e : ∀ W, noyauS8 β false false false s L U W * g W = 1 / 4 * (noyau2 β s L U W * g W) + 1 / 4 * (noyau2 β s L (flip1 s L U) W * g W) +
      1 / 4 * (noyau2 β s L (Haar3.Aire.flip s L U) W * g W) + 1 / 4 * (noyau2 β s L (flip1 s L (Haar3.Aire.flip s L U)) W * g W) := fun W => by
    rw [noyauS8_neutre]
    change (noyau2 β s L U W + noyau2 β s L (flip1 s L U) W + (noyau2 β s L (Haar3.Aire.flip s L U) W + noyau2 β s L (flip1 s L (Haar3.Aire.flip s L U)) W)) / 4 * g W = _
    ring
  simp only [e]
  rw [Haar3.Aire.Flux.integrale_quatre (int _) (int _) (int _) (int _), s1, s1, s0]
  ring

theorem neutral_gap_matrices {β : ℝ} {s L : ℕ} {m : ℝ} (h : TwoPhase.UnVide β s L 1 (Real.exp (-m))) : OneInequality.NeutralGap β s L m := by
  obtain ⟨ψ, lam, hlam, ψc, ψ0, ψv, gap, tr1, tr2⟩ := h
  simp only [one_mul] at tr1 tr2
  have c0 := scale_pos β s L
  let e := fieldMap (Lien2 s L)
  have es : ∀ U, e.symm (e U) = U := e.symm_apply_apply
  -- the ground state is even under both flips
  have k : ∀ U W, noyauS8 β false false false s L (Haar3.Aire.flip s L U) W = noyauS8 β false false false s L U W := fun U W => by
    rw [noyauS8_neutre, noyauS8_neutre, Haar3.Aire.flip_flip]
    ring
  have k' : ∀ U W, noyauS8 β false false false s L (flip1 s L U) W = noyauS8 β false false false s L U W := fun U W => by
    rw [noyauS8_neutre, noyauS8_neutre, flip1_flip1, flip_flip1, flip1_flip1]
    ring
  have ψe : ∀ U, ψ (Haar3.Aire.flip s L U) = ψ U := fun U => by
    have a := ψv (Haar3.Aire.flip s L U)
    simp only [k] at a
    rw [ψv U] at a
    exact (mul_left_cancel₀ hlam.ne' a).symm
  have ψe' : ∀ U, ψ (flip1 s L U) = ψ U := fun U => by
    have a := ψv (flip1 s L U)
    simp only [k'] at a
    rw [ψv U] at a
    exact (mul_left_cancel₀ hlam.ne' a).symm
  have ψi : Integrable ψ (mesTranche2 s L) := by
    obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn ψc.continuousOn
    exact Integrable.of_bound ψc.aestronglyMeasurable B (Filter.Eventually.of_forall fun x => hB x (Set.mem_univ x))
  refine ⟨fun U => ψ (e.symm U), scale β s L * lam, mul_pos c0 hlam, ψc.comp e.symm.continuous, fun U => ψ0 _, fun U => ?_, fun f hf fc fs fψ => ?_, fun u hu => ?_, fun u _ hLu => ?_⟩
  · obtain ⟨X, rfl⟩ := e.surjective U
    refine (operator_eq β _ X).trans ?_
    change scale β s L * ∫ U', noyau2 β s L X U' * ψ (e.symm (e U')) ∂mesTranche2 s L = _
    simp only [es]
    rw [← neutral_kernel β s L ψi (Filter.Eventually.of_forall ψe) (Filter.Eventually.of_forall ψe'), ψv, mul_assoc]
  · have hf' : MemLp (fun X => f (e X)) 2 (mesTranche2 s L) := hf.comp_measurePreserving (slice_map s L)
    rw [integral_slice] at fψ
    have o1 : ∫ X, f (e X) * ψ X ∂mesTranche2 s L = 0 := by
      refine Eq.trans ?_ fψ
      refine integral_congr_ae (Filter.Eventually.of_forall fun X => ?_)
      change _ = f (e X) * ψ (e.symm (e X))
      rw [es]
    have p0 : ∀ᵐ X ∂mesTranche2 s L, f (e (Haar3.Aire.flip s L X)) = f (e X) := by
      filter_upwards [(slice_map s L).quasiMeasurePreserving.ae fc] with X hX
      rwa [centre_eq] at hX
    have p1 : ∀ᵐ X ∂mesTranche2 s L, f (e (flip1 s L X)) = f (e X) := by
      filter_upwards [(slice_map s L).quasiMeasurePreserving.ae fs] with X hX
      rwa [seam_eq] at hX
    have g := gap _ hf' o1
    simp only [neutral_kernel β s L (hf'.integrable one_le_two) p0 p1] at g
    rw [operator_sq, integral_slice]
    calc scale β s L ^ 2 * ∫ X, (∫ Y, noyau2 β s L X Y * f (e Y) ∂mesTranche2 s L) ^ 2 ∂mesTranche2 s L ≤ scale β s L ^ 2 * ((lam * Real.exp (-m)) ^ 2 * ∫ X, f (e X) ^ 2 ∂mesTranche2 s L) :=
          mul_le_mul_of_nonneg_left g (sq_nonneg _)
      _ = _ := by ring
  · rw [P_scale, mul_pow]
    exact mul_le_mul_of_nonneg_left (tr1 u hu) (pow_pos c0 u).le
  · have e1 : Real.exp (-m) ^ u = Real.exp (-(m * u)) := by rw [← Real.exp_nat_mul]; congr 1; ring
    rw [P_scale, mul_pow, ← e1]
    calc scale β s L ^ u * TwoPhase.quarter β s u L ≤ scale β s L ^ u * ((1 + Real.exp (-m) ^ u) * lam ^ u) := mul_le_mul_of_nonneg_left (tr2 u hLu) (pow_pos c0 u).le
      _ = _ := by ring

/-- The inequality with matrices is the inequality with unit quaternions: the two boxes have the same number of plaquettes, counted with the powers. -/
theorem test_quaternions {β h : ℝ} {s l : ℕ} (test : OneInequality.P β s l (2 * l) ^ 2 ≤ (1 + h) * OneInequality.P β s (2 * l) (2 * l)) :
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) ^ 2 ≤ 4 * (1 + h) * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s := by
  rw [P_eq, P_eq, mul_pow] at test
  have e : Real.exp (-(3 * β * ((s : ℝ) * (l : ℕ) * (2 * l : ℕ)))) ^ 2 = Real.exp (-(3 * β * ((s : ℝ) * (2 * l : ℕ) * (2 * l : ℕ)))) := by
    rw [← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [e] at test
  have := le_of_mul_le_mul_left (by linarith : Real.exp (-(3 * β * ((s : ℝ) * (2 * l : ℕ) * (2 * l : ℕ)))) * ((∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) / 4) ^ 2 ≤
    Real.exp (-(3 * β * ((s : ℝ) * (2 * l : ℕ) * (2 * l : ℕ)))) * ((1 + h) * ((∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s) / 4))) (Real.exp_pos _)
  linarith

/-- **Statement 1 of `Statement.lean` is proved.** -/
theorem neutralGapFromOneBox : OneInequality.NeutralGapFromOneBox := fun _ _ _ _ hβ h0 h1 _ hl test _ hL =>
  neutral_gap_matrices (TwoPhase.critere_positif hβ h0 h1 hl (test_quaternions test) hL)

/-! ## Statements 1' and 1'' -/

theorem actionTordue_field (β : ℝ) (a b c : ℕ) (U : BoiteWilson.Lien3 a b c → Q) :
    Real.exp (-β * OneInequality.twistedAction false false false a b c (fieldMap _ U)) = Real.exp (-(3 * β * ((a : ℝ) * b * c))) * poidsK (BoiteWilson.pas3 a b c) (fun _ => β) U := by
  rw [twistedAction_eq]
  have h := Relecture.poids_tordu β a b c (EstTordue8 false false false) U
  have e : (fun p : BoiteWilson.Face3 a b c => if EstTordue8 false false false p then -β else β) = fun _ => β := by
    funext p
    refine ite_eq_right ?_
    unfold EstTordue8
    simp
  rw [e] at h
  exact h

/-- The expectation with matrices and with unit quaternions. -/
theorem mean_eq (β : ℝ) (a b c : ℕ) (F : (OneInequality.Link a b c → OneInequality.SU2) → ℝ) :
    OneInequality.mean β a b c F * Z8 β false false false a b c =
      ∫ U, poidsK (BoiteWilson.pas3 a b c) (fun _ => β) U * F (fieldMap _ U) ∂(Measure.pi fun _ : BoiteWilson.Lien3 a b c => haarSU2) := by
  have h0 : 0 < Real.exp (-(3 * β * ((a : ℝ) * b * c))) := Real.exp_pos _
  have h1 := TwoPhase.Z8_pos β false false false a b c
  unfold OneInequality.mean
  rw [Ztwisted_eq, div_mul_eq_mul_div, div_eq_iff (mul_pos h0 h1).ne']
  have e : ∫ U : OneInequality.Link a b c → OneInequality.SU2, F U * Real.exp (-β * OneInequality.twistedAction false false false a b c U) ∂(Measure.pi fun _ => OneInequality.haar) =
      Real.exp (-(3 * β * ((a : ℝ) * b * c))) * ∫ U, poidsK (BoiteWilson.pas3 a b c) (fun _ => β) U * F (fieldMap _ U) ∂(Measure.pi fun _ : BoiteWilson.Lien3 a b c => haarSU2) := by
    rw [integral_field, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
    change F (fieldMap _ U) * Real.exp (-β * OneInequality.twistedAction false false false a b c (fieldMap _ U)) = _
    rw [actionTordue_field]
    ring
  rw [e]
  ring

theorem slice1_eq {s a b : ℕ} (U : BoiteWilson.Lien3 s a b → Q) {t : ℕ} (h : t < a) : OneInequality.slice1 t (fieldMap _ U) = fieldMap _ (TwoPhase.slice1 U ⟨t, h⟩) := by
  funext e
  unfold OneInequality.slice1
  rw [dite_eq_left h]
  rfl

theorem slice2_eq {s a b : ℕ} (U : BoiteWilson.Lien3 s a b → Q) {t : ℕ} (h : t < b) : OneInequality.slice2 t (fieldMap _ U) = fieldMap _ (tranches U ⟨t, h⟩) := by
  funext e
  unfold OneInequality.slice2
  rw [dite_eq_left h]
  obtain ⟨⟨i, j⟩, k⟩ := e
  fin_cases k <;> rfl

theorem oddObservable {s L : ℕ} {M : Slice s L → ℝ} (h : OneInequality.OddObservable M) : TwoPhase.OddObservable s L fun U => M (fieldMap _ U) where
  meas := h.measurable.comp (fieldMap (Lien2 s L)).continuous.measurable
  bound U := h.bounded _
  odd := by
    filter_upwards [(slice_map s L).quasiMeasurePreserving.ae h.odd] with U hU
    rwa [centre_eq] at hU

/-- **Statement 1' of `Statement.lean` is proved.** -/
theorem neutralGapFromOrder : OneInequality.NeutralGapFromOrder := by
  intro β h s l hβ h0 h1 _ hl hle M₁ M₂ o₁ o₂
  obtain ⟨T, rfl⟩ := hle.two_dvd
  have hT : 1 ≤ T := by omega
  intro r₁ r₂ u₁ u₂ η test L hL
  have e₁ : r₁ * Z8 β false false false s (2 * T) (2 * (2 * T)) = _ := mean_eq β s (2 * T) (2 * (2 * T)) _
  have e₂ : r₂ * Z8 β false false false s (2 * T) (2 * (2 * T)) = _ := mean_eq β s (2 * T) (2 * (2 * T)) _
  have hh : 2 * T / 2 = T := by omega
  simp only [hh, slice1_eq _ (by omega : 0 < 2 * T), slice1_eq _ (by omega : T < 2 * T)] at e₁
  simp only [slice2_eq _ (by omega : 0 < 2 * (2 * T)), slice2_eq _ (by omega : 2 * T < 2 * (2 * T))] at e₂
  have test' : Z8 β false false false s (2 * T) (2 * (2 * T)) ^ 2 * (1 + TwoPhase.defect r₁ r₂) ^ 2 ≤ 2 * (1 + h) * Z8 β false false false s (2 * (2 * T)) (2 * (2 * T)) := by
    change OneInequality.Ztwisted β false false false s (2 * T) (2 * (2 * T)) ^ 2 * (1 + TwoPhase.defect r₁ r₂) ^ 2 ≤ _ at test
    rw [Ztwisted_eq, Ztwisted_eq, mul_pow] at test
    have e : Real.exp (-(3 * β * ((s : ℝ) * (2 * T : ℕ) * (2 * (2 * T) : ℕ)))) ^ 2 = Real.exp (-(3 * β * ((s : ℝ) * (2 * (2 * T) : ℕ) * (2 * (2 * T) : ℕ)))) := by
      rw [← Real.exp_nat_mul]
      congr 1
      push_cast
      ring
    rw [e] at test
    exact le_of_mul_le_mul_left (by linarith) (Real.exp_pos (-(3 * β * ((s : ℝ) * (2 * (2 * T) : ℕ) * (2 * (2 * T) : ℕ)))))
  exact neutral_gap_matrices (TwoPhase.critere_positif hβ h0 h1 (by omega) (TwoPhase.criterion_from_order β s hT (oddObservable o₁) (oddObservable o₂) (by linarith) (by linarith) e₁ e₂ test') hL)

theorem halfTrace_continuous : Continuous halfTrace := (Complex.continuous_re.comp (Continuous.matrix_trace continuous_subtype_val)).div_const 2

theorem halfTrace_minusOne (g : OneInequality.SU2) : halfTrace (minusOne * g) = -halfTrace g := by
  have h : ((minusOne * g : OneInequality.SU2) : Matrix (Fin 2) (Fin 2) ℂ) = -(g : Matrix (Fin 2) (Fin 2) ℂ) := neg_one_mul _
  unfold OneInequality.halfTrace
  rw [h, Matrix.trace_neg, Complex.neg_re, neg_div]

/-- The line which winds around the short axis changes its sign under the centre. -/
theorem line_centre {s L : ℕ} (hs : 0 < s) (U : Slice s L) (j : Fin L) : (List.ofFn fun i : Fin s => centre U ((i, j), 0)).prod = minusOne * (List.ofFn fun i : Fin s => U ((i, j), 0)).prod := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le' hs
  rw [List.ofFn_succ, List.ofFn_succ, List.prod_cons, List.prod_cons, ← mul_assoc]
  have h0 : centre U (((0 : Fin (n + 1)), j), 0) = minusOne * U ((0, j), 0) := by simp [OneInequality.centre]
  have h1 : ∀ i : Fin n, centre U ((i.succ, j), 0) = U ((i.succ, j), 0) := fun i => by simp [OneInequality.centre]
  simp only [h0, h1]

/-- **Statement 1'' of `Statement.lean` is proved.** -/
theorem signIsOdd : OneInequality.SignIsOdd := by
  intro s L hs
  have hc : Continuous fun U : Slice s L => ∑ j : Fin L, halfTrace (List.ofFn fun i : Fin s => U ((i, j), 0)).prod := by
    refine continuous_finsetSum _ fun j _ => halfTrace_continuous.comp ?_
    simp only [List.ofFn_eq_map]
    exact continuous_list_prod _ fun t _ => continuous_apply _
  refine ⟨?_, fun U => ?_, Filter.Eventually.of_forall fun U => ?_⟩
  · have hsign : Measurable Real.sign := by
      unfold Real.sign
      exact Measurable.ite measurableSet_Iio measurable_const (Measurable.ite measurableSet_Ioi measurable_const measurable_const)
    exact hsign.comp hc.measurable
  · unfold OneInequality.orderSign
    rcases Real.sign_apply_eq (∑ j : Fin L, halfTrace (List.ofFn fun i : Fin s => U ((i, j), 0)).prod) with h | h | h <;> rw [h] <;> norm_num
  · unfold OneInequality.orderSign
    simp only [line_centre hs, halfTrace_minusOne, Finset.sum_neg_distrib, Real.sign_neg]

/-! ## Statement 1''' -/

section Thick

open BoiteWilson Haar3.VolumeInfini

/-- A field of `ℤ³`, read on the box `a × b × c`. -/
def restrict (a b c : ℕ) (U : ChampZ) : Lien3 a b c → Q := fun e => U (((e.1.1.val : ℤ), (e.1.2.1.val : ℤ), (e.1.2.2.val : ℤ)), e.2)

theorem reduit_cast {n : ℕ} (hn : 0 < n) (x : Fin n) (t : ℕ) : reduit n hn ((x.val : ℤ) + (t : ℤ)) = OneInequality.next^[t] x := by
  induction t with
  | zero =>
    apply Fin.ext
    have h := reduit_val hn ((x.val : ℤ) + ((0 : ℕ) : ℤ))
    rw [Nat.cast_zero, add_zero, Int.emod_eq_of_lt (by omega) (by exact_mod_cast x.isLt)] at h
    exact_mod_cast h
  | succ t ih =>
    rw [Function.iterate_succ_apply', ← ih]
    apply Fin.ext
    have h1 := reduit_val hn ((x.val : ℤ) + ((t + 1 : ℕ) : ℤ))
    have h2 := reduit_val hn ((x.val : ℤ) + (t : ℤ))
    change _ = ((reduit n hn ((x.val : ℤ) + (t : ℤ))).val + 1) % n
    have h3 : (((reduit n hn ((x.val : ℤ) + (t : ℤ))).val + 1) % n : ℕ) = (((x.val : ℤ) + ((t + 1 : ℕ) : ℤ)) % (n : ℤ)) := by
      push_cast
      rw [h2, Int.emod_add_emod, add_assoc]
    exact_mod_cast h1.trans h3.symm

/-- The periodic field, translated and read on the box, is the translated field of the box. -/
theorem restrict_translate {a b c : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (U : Lien3 a b c → Q) (t : ℕ) :
    fieldMap _ (restrict a b c (decale (versAxe 2 (t : ℤ)) (periodise3 a b c U))) = OneInequality.translate t (fieldMap _ U) := by
  funext e
  change toMatrix (periodise3 a b c U (((e.1.1.val : ℤ), (e.1.2.1.val : ℤ), (e.1.2.2.val : ℤ)) + versAxe 2 (t : ℤ), e.2)) = toMatrix (U ((e.1.1, e.1.2.1, OneInequality.next^[t] e.1.2.2), e.2))
  congr 1
  unfold periodise3
  rw [dite_eq_left ⟨ha, hb, hc⟩]
  congr 2
  have z1 := reduit_cast ha e.1.1 0
  have z2 := reduit_cast hb e.1.2.1 0
  have z3 := reduit_cast hc e.1.2.2 t
  simp only [Nat.cast_zero, Function.iterate_zero, id] at z1 z2
  refine Prod.ext ?_ (Prod.ext ?_ ?_)
  · simpa [siteTore3, versAxe] using z1
  · simpa [siteTore3, versAxe] using z2
  · simpa [siteTore3, versAxe] using z3

theorem restrict_periodic {a b c : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (U : Lien3 a b c → Q) : fieldMap _ (restrict a b c (periodise3 a b c U)) = fieldMap _ U := by
  have h := restrict_translate ha hb hc U 0
  have e1 : decale (versAxe 2 ((0 : ℕ) : ℤ)) (periodise3 a b c U) = periodise3 a b c U := by
    funext l
    have v0 : versAxe 2 ((0 : ℕ) : ℤ) = 0 := by simp [versAxe]
    change periodise3 a b c U (l.1 + versAxe 2 ((0 : ℕ) : ℤ), l.2) = _
    rw [v0, add_zero]
  rw [e1] at h
  exact h

/-- The observable of the box, as a function of the fields of `ℤ³`. -/
theorem thick_quaternions {a b c R : ℕ} {M : (OneInequality.Link a b c → OneInequality.SU2) → ℝ} (h : OneInequality.OddThickObservable R M) :
    Measurable (fun U : ChampZ => M (fieldMap _ (restrict a b c U))) ∧ (∀ U : ChampZ, |M (fieldMap _ (restrict a b c U))| ≤ 1) ∧
      DependTranche 2 R (fun U : ChampZ => M (fieldMap _ (restrict a b c U))) ∧ ∀ U : ChampZ, M (fieldMap _ (restrict a b c (TwoPhase.centreZ a U))) = -M (fieldMap _ (restrict a b c U)) := by
  refine ⟨?_, fun U => h.bounded _, fun U V hUV => ?_, fun U => ?_⟩
  · have hr : Measurable (restrict a b c) := measurable_pi_iff.2 fun e => measurable_pi_apply _
    exact h.measurable.comp ((fieldMap (Lien3 a b c)).continuous.measurable.comp hr)
  · refine h.reads _ _ fun e he => ?_
    change toMatrix (U _) = toMatrix (V _)
    rw [hUV _ (by simp [coord]) (by simpa [coord] using he)]
  · rw [← h.odd]
    congr 1
    funext e
    have hz : ((e.1.1.val : ℤ) % (a : ℤ) = 0) ↔ e.1.1.val = 0 := by
      rw [Int.emod_eq_of_lt (by omega) (by exact_mod_cast e.1.1.isLt)]
      omega
    change toMatrix (if e.2.val = 0 ∧ (e.1.1.val : ℤ) % (a : ℤ) = 0 then -U _ else U _) = if e.2.val = 0 ∧ e.1.1.val = 0 then minusOne * toMatrix (U _) else toMatrix (U _)
    simp only [hz]
    split_ifs
    · rw [toMatrix_neg]
    · rfl

/-- The correlation on the box is the expectation `esp3` of `Haar3.lean`. -/
theorem thick_mean (β : ℝ) {a b c : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (M : (OneInequality.Link a b c → OneInequality.SU2) → ℝ) (t : ℕ) :
    OneInequality.mean β a b c (fun U => M U * M (OneInequality.translate t U)) =
      esp3 β a b c (fun U => M (fieldMap _ (restrict a b c U)) * M (fieldMap _ (restrict a b c (decale (versAxe 2 (t : ℤ)) U)))) := by
  have Z := TwoPhase.Z8_pos β false false false a b c
  have e := mean_eq β a b c fun U => M U * M (OneInequality.translate t U)
  rw [Z8_sans] at Z e
  unfold esp3
  rw [eq_div_iff Z.ne', e]
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  change poidsK (pas3 a b c) (fun _ => β) U * (M (fieldMap _ U) * M (OneInequality.translate t (fieldMap _ U))) =
    M (fieldMap _ (restrict a b c (periodise3 a b c U))) * M (fieldMap _ (restrict a b c (decale (versAxe 2 (t : ℤ)) (periodise3 a b c U)))) * poidsGen (pas3 a b c) (WilsonQuat.wilsonW β) U
  rw [restrict_periodic ha hb hc, restrict_translate ha hb hc, mul_comm]
  rfl

/-- **Statement 1''' of `Statement.lean` is proved.** -/
theorem neutralGapFromThickOrder : OneInequality.NeutralGapFromThickOrder := by
  intro β h s k hβ h0 h1 hs hk M₁ M₂ o₁ o₂ r₁ r₂ u₁ u₂ η test L hL
  obtain ⟨m₁, b₁, d₁, c₁⟩ := thick_quaternions o₁
  obtain ⟨m₂, b₂, d₂, c₂⟩ := thick_quaternions o₂
  have e₁ : r₁ = _ := thick_mean β hs (by omega) (by omega) M₁ (2 * k)
  have e₂ : r₂ = _ := thick_mean β hs (by omega) (by omega) M₂ (4 * k)
  have l8 : 2 * (4 * k) = 8 * k := by ring
  rw [Ztwisted_eq, Ztwisted_eq, mul_pow] at test
  have e : Real.exp (-(3 * β * ((s : ℝ) * (4 * k : ℕ) * (2 * (4 * k) : ℕ)))) ^ 2 = Real.exp (-(3 * β * ((s : ℝ) * (2 * (4 * k) : ℕ) * (2 * (4 * k) : ℕ)))) := by
    rw [← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [e] at test
  have test' : Z8 β false false false s (4 * k) (2 * (4 * k)) ^ 2 * (1 + η) ^ 2 ≤ 2 * (1 + h) * Z8 β false false false s (2 * (4 * k)) (2 * (4 * k)) :=
    le_of_mul_le_mul_left (by linarith) (Real.exp_pos (-(3 * β * ((s : ℝ) * (2 * (4 * k) : ℕ) * (2 * (4 * k) : ℕ)))))
  refine neutral_gap_matrices (TwoPhase.critere_positif hβ h0 h1 (by omega) ?_ hL)
  have e₁' : r₁ = esp3 β s (8 * k) (4 * k) (fun U => M₁ (fieldMap _ (restrict s (2 * (4 * k)) (4 * k) U)) * M₁ (fieldMap _ (restrict s (2 * (4 * k)) (4 * k) (decale (versAxe 2 ((2 * k : ℕ) : ℤ)) U)))) := by
    rw [← l8]; exact e₁
  have e₂' : r₂ = esp3 β s (4 * k) (8 * k) (fun U => M₂ (fieldMap _ (restrict s (4 * k) (2 * (4 * k)) U)) * M₂ (fieldMap _ (restrict s (4 * k) (2 * (4 * k)) (decale (versAxe 2 ((4 * k : ℕ) : ℤ)) U)))) := by
    rw [← l8]; exact e₂
  have test'' : Z8 β false false false s (4 * k) (8 * k) ^ 2 * (1 + (Real.sqrt (1 - r₁ ^ 4) + Real.sqrt (1 - r₂ ^ 4) + min (Real.sqrt (1 - r₁ ^ 4)) (Real.sqrt (1 - r₂ ^ 4)))) ^ 2 ≤
      2 * (1 + h) * Z8 β false false false s (8 * k) (8 * k) := by
    rw [← l8]; exact test'
  exact TwoPhase.criterion_from_slabs β hs hk (R₁ := k - 1) (R₂ := 2 * k - 1) (by omega) (by omega) m₁ m₂ b₁ b₂ d₁ d₂ c₁ c₂ (r₁ := r₁) (r₂ := r₂) (by linarith) (by linarith) e₁' e₂' test''

end Thick

/-! ## Statement 3 -/

theorem next_eq {m : ℕ} (t : Fin m) : OneInequality.next t = finRotate m t := by
  cases m with
  | zero => exact t.elim0
  | succ m =>
    rw [finRotate_apply]
    apply Fin.ext
    simp [OneInequality.next, Fin.val_add]

/-- **Statement 3 of `Statement.lean` is proved.** -/
theorem kernelReadsLattice : OneInequality.KernelReadsLattice := by
  intro β x y z s L u hu
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' hu
  have hmap : MeasurePreserving (fun (V : Fin (m + 1) → Lien2 s L → Q) t => fieldMap (Lien2 s L) (V t)) (Measure.pi fun _ => mesTranche2 s L) (Measure.pi fun _ => sliceMeasure s L) :=
    measurePreserving_pi _ _ fun _ => slice_map s L
  let E : (Fin (m + 1) → Lien2 s L → Q) ≃ₜ (Fin (m + 1) → Slice s L) := Homeomorph.piCongrRight fun _ => fieldMap (Lien2 s L)
  have hint : ∀ G : (Fin (m + 1) → Slice s L) → ℝ, ∫ U, G U ∂(Measure.pi fun _ => sliceMeasure s L) =
      ∫ V : Fin (m + 1) → Lien2 s L → Q, G (fun t => fieldMap (Lien2 s L) (V t)) ∂(Measure.pi fun _ => mesTranche2 s L) := fun G => (hmap.integral_comp E.measurableEmbedding G).symm
  have fl : ∀ V : Lien2 s L → Q, (if x then seam else id) ((if y then centre else id) (fieldMap (Lien2 s L) V)) = fieldMap (Lien2 s L) (flip8 x y s L V) := fun V => by
    cases x <;> cases y <;> simp only [Bool.false_eq_true, ite_true, ite_false, id, centre_eq, seam_eq, flip8]
  rw [hint, Ztwisted_eq, lecture8, ← Haar3.Aire.Flux.cyc_tordu _ (noyau8_borne β z s L) (flip8_mesurable x y s L) m, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  have k : ∀ t : Fin (m + 1), transferKernel β z s L (if t.val = 0 then (if x then seam else id) ((if y then centre else id) (fieldMap (Lien2 s L) (V t))) else fieldMap (Lien2 s L) (V t))
      (fieldMap (Lien2 s L) (V (OneInequality.next t))) = Real.exp (-(3 * β * ((s : ℝ) * L))) * noyau8 β z s L (if t.val = 0 then flip8 x y s L (V t) else V t) (V (finRotate (m + 1) t)) := fun t => by
    rw [next_eq]
    by_cases ht : t.val = 0
    · rw [ite_eq_left ht, ite_eq_left ht, fl, kernel_eq]
    · rw [ite_eq_right ht, ite_eq_right ht, kernel_eq]
  simp only [k]
  rw [Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin, ← Real.exp_nat_mul]
  congr 2
  push_cast
  ring

/-! ## Statements 4 and 5 -/

/-- **Statement 4 of `Statement.lean` is proved.** -/
theorem limitBelowThreshold : OneInequality.LimitBelowThreshold := fun _ hu => TwoPhase.theta_ratio hu

theorem Ztwisted_zero (x y z : Bool) (a b c : ℕ) : OneInequality.Ztwisted 0 x y z a b c = 1 := by
  unfold OneInequality.Ztwisted
  simp

/-- **Statement 5 of `Statement.lean` is proved.** -/
theorem falseAtZero : OneInequality.FalseAtZero := by
  intro s l
  unfold OneInequality.P OneInequality.W
  simp only [Ztwisted_zero, Fintype.sum_bool]
  norm_num

/-! ## The rate of the texts -/

/-- The gap of statement 1 is larger than the rate `ζ = -log (3.71 h) / l` of the texts. -/
theorem rate_of_texts {h : ℝ} (h0 : 0 < h) {l : ℕ} (hl : 0 < l) : -(1 / (l : ℝ)) * Real.log (371 / 100 * h) ≤ (1 / 6 + Real.log (1 / (4 * h))) / l := by
  have hl' : (0 : ℝ) < l := by exact_mod_cast hl
  have a : Real.log (371 / 100 * h) = Real.log (4 * h) + Real.log (371 / 400) := by
    rw [← Real.log_mul (by positivity) (by norm_num)]
    congr 1
    ring
  have b : -(29 / 371 : ℝ) ≤ Real.log (371 / 400) := by
    have := Real.one_sub_inv_le_log_of_pos (by norm_num : (0 : ℝ) < 371 / 400)
    norm_num at this ⊢
    linarith
  rw [one_div (4 * h), Real.log_inv, a, neg_mul, one_div, ← div_eq_inv_mul, ← neg_div]
  exact div_le_div_of_nonneg_right (by linarith) hl'.le

end CheckStatement

#print axioms CheckStatement.neutralGapFromOneBox
#print axioms CheckStatement.neutralGapFromOrder
#print axioms CheckStatement.signIsOdd
#print axioms CheckStatement.neutralGapFromThickOrder
#print axioms CheckStatement.twoVacuaFromOneBox
#print axioms CheckStatement.kernelReadsLattice
#print axioms CheckStatement.limitBelowThreshold
#print axioms CheckStatement.falseAtZero
#print axioms CheckStatement.rate_of_texts
