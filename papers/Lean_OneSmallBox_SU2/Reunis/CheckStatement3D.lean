/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Diagonal
import OneBox.Wilson
import Statement3D

/-! # Check: the statements of `Statement.lean`, written with matrices, are proved by the files of the folder `OneBox` and by `Haar3.lean`, written with unit quaternions -/

open MeasureTheory

noncomputable section

namespace CheckStatement

open Haar3 Relecture ChaineHaar ChaineHaar.Haar
open OneBoxTest (halfTrace Slice sliceAction layerAction transferKernel sliceMeasure)

/-! ## The abstract test -/

/-- The two forms of hypothesis (T) are the same. -/
def transferData {d : ℕ} {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} {x : Bool} {b c : ℕ} {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] (D : OneBoxTest.TransferData d Z x b c H) :
    OneBox.TransferData d Z x b c H :=
  ⟨D.T, D.C₁, D.C₂, D.T_pos, D.C₁_symm, D.C₂_symm, D.C₁_sq, D.C₂_sq, D.T_C₁, D.T_C₂, D.C₁_C₂, D.sq_trace, fun h1 h2 => D.trace ⟨h1, h2⟩⟩

/-- The abstract test with a better conclusion: all sections `M₁ × M₂` with both sides at least `6n`, and the gap `1/(10n)`. -/
theorem abstractTest_rectangles {d : ℕ} (hd : 0 < d) {Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (hS : OneBoxTest.AxisSymmetric d Z)
    (hT : ∀ (x : Bool) (b c : ℕ), OneBoxTest.Length d b → OneBoxTest.Length d c →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (OneBoxTest.TransferData d Z x b c H))
    {n : ℕ} (hn : 0 < n) (hdn : 2 * d ∣ n) (hpos : 0 < OneBoxTest.w Z false false false (2 * n) (2 * n) (2 * n)) (h : OneBoxTest.TwoInequalities Z n)
    {M₁ M₂ : ℕ} (hd₁ : d ∣ M₁) (hd₂ : d ∣ M₂) (hM₁ : 6 * n ≤ M₁) (hM₂ : 6 * n ≤ M₂)
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (D : OneBoxTest.TransferData d Z false M₁ M₂ H) :
    ∃ (Ω : H) (lam : ℝ), ‖Ω‖ = 1 ∧ 0 < lam ∧ D.T Ω = (lam : ℂ) • Ω ∧ ∀ v, inner ℂ Ω v = 0 → ‖D.T v‖ ≤ lam * Real.exp (-(1 / (10 * n))) * ‖v‖ :=
  OneBox.one_box_test_operators hd (fun x y z a b c ha hb hc h1 h2 h3 => (hS x y z a b c ⟨ha, h1⟩ ⟨hb, h2⟩ ⟨hc, h3⟩).1)
    (fun x y z a b c ha hb hc h1 h2 h3 => (hS x y z a b c ⟨ha, h1⟩ ⟨hb, h2⟩ ⟨hc, h3⟩).2)
    (fun x b c hb hc h1 h2 => by
      obtain ⟨H', i1, i2, i3, ⟨D'⟩⟩ := hT x b c ⟨hb, h1⟩ ⟨hc, h2⟩
      exact ⟨H', i1, i2, i3, ⟨transferData D'⟩⟩) hn hdn hpos h.1 h.2 hd₁ hd₂ hM₁ hM₂ (transferData D)

/-- **Statement 1 of `Statement.lean` is proved.** -/
theorem abstractTest : OneBoxTest.AbstractTest := by
  intro d hd Z hS hT n hn hdn hpos h M hM hM8 H _ _ _ D
  obtain ⟨Ω, lam, h1, h2, h3, h4⟩ := abstractTest_rectangles hd hS hT hn hdn hpos h hM hM (by omega) (by omega) D
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  refine ⟨Ω, lam, h1, h2, h3, fun v hv => (h4 v hv).trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (neg_le_neg ?_)) h2.le) (norm_nonneg v))⟩
  exact one_div_le_one_div_of_le (by positivity) (by linarith)

/-! ## The partition functions -/

theorem twistSign_eq (x y z : Bool) {a b c : ℕ} (p : OneBoxTest.Site a b c × OneBoxTest.Plane) :
    OneBoxTest.twistSign x y z p = if Haar3.Cube.EstTordue8 x y z (a := a) (b := b) (c := c) p then -1 else 1 := by
  unfold OneBoxTest.twistSign
  exact if_congr Iff.rfl rfl rfl

theorem twistedAction_eq (x y z : Bool) (a b c : ℕ) (U : OneBoxTest.Link a b c → OneBoxTest.SU2) :
    OneBoxTest.twistedAction x y z a b c U = Relecture.actionTordue a b c (Haar3.Cube.EstTordue8 x y z) U := by
  unfold OneBoxTest.twistedAction Relecture.actionTordue
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [twistSign_eq]
  rfl

theorem Ztwisted_eq (β : ℝ) (x y z : Bool) (a b c : ℕ) :
    OneBoxTest.Ztwisted β x y z a b c = Relecture.ZtexteTordu β a b c (Haar3.Cube.EstTordue8 x y z) := by
  unfold OneBoxTest.Ztwisted Relecture.ZtexteTordu
  simp only [twistedAction_eq]
  rfl

theorem w_eq (β : ℝ) (h₀ h₁ h₂ : Bool) (a b c : ℕ) :
    OneBoxTest.w (OneBoxTest.Ztwisted β) h₀ h₁ h₂ a b c = Real.exp (-(3 * β * ((a : ℝ) * b * c))) * Haar3.Cube.poids (Haar3.Cube.Z8 β) h₀ h₁ h₂ a b c := by
  rw [← Relecture.texte8_eq]
  unfold OneBoxTest.w Relecture.texte8
  simp only [Ztwisted_eq]
  rfl

/-- The partition functions with matrices have the form of (S) and (T) which the proof uses. -/
theorem Ztwisted_cells {β : ℝ} (hβ : 0 ≤ β) : OneBox.Cells (OneBoxTest.Ztwisted β) := by
  have h := (OneBox.wilson_cells hβ).normalise (Real.exp_pos (-(3 * β))).le
  have e : (fun x y z a b c => Real.exp (-(3 * β)) ^ (a * b * c) * Haar3.Cube.Z8 β x y z a b c) = OneBoxTest.Ztwisted β := by
    funext x y z a b c
    rw [Ztwisted_eq, Relecture.ZtexteTordu_eq, ← Real.exp_nat_mul]
    change _ = _ * Haar3.Cube.Z8 β x y z a b c
    congr 2
    push_cast
    ring
  rwa [e] at h

/-- **Statement 2 of `Statement.lean` is proved.** The operators are diagonal operators on `ℓ²`, made of the eigenvalues of the transfer operators of the four sectors. -/
theorem wilsonHypotheses : OneBoxTest.WilsonHypotheses := by
  intro β hβ
  have h := (Ztwisted_cells hβ).twistedFamily
  refine ⟨fun x y z a b c ha hb hc => ⟨h.symm01 x y z ha.1 hb.1 hc.1 ha.2 hb.2 hc.2, h.symm12 x y z ha.1 hb.1 hc.1 ha.2 hb.2 hc.2⟩, fun x b c hb hc => ?_⟩
  obtain ⟨J, t, p, q, s⟩ := h.transfer x hb.1 hc.1 hb.2 hc.2
  obtain ⟨D⟩ := s.transferData
  exact ⟨OneBox.L2 J, inferInstance, inferInstance, inferInstance,
    ⟨⟨D.T, D.C₁, D.C₂, D.T_pos, D.C₁_symm, D.C₂_symm, D.C₁_sq, D.C₂_sq, D.T_C₁, D.T_C₂, D.C₁_C₂, D.sq_trace, fun ha => D.trace ha.1 ha.2⟩⟩⟩

/-! ## Unit quaternions and matrices -/

/-- The unit quaternions. -/
abbrev Q := unitary (Quaternion ℝ)

/-- Unit quaternions and matrices of SU(2): a homeomorphism. -/
def toMatrix : Q ≃ₜ OneBoxTest.SU2 := Continuous.homeoOfEquivCompactToT2 (f := Relecture.isoSU2.toEquiv) Relecture.versSU2_continue

theorem toMatrix_apply (u : Q) : toMatrix u = Relecture.versSU2 u := rfl

/-- It carries the Haar measure to the Haar measure. -/
theorem haar_map : MeasurePreserving toMatrix haarSU2 OneBoxTest.haar := by
  refine ⟨toMatrix.continuous.measurable, ?_⟩
  have e : (toMatrix : Q → OneBoxTest.SU2) = Relecture.versSU2 := rfl
  rw [e]
  exact Relecture.haar_transporte

theorem halfTrace_toMatrix (u : Q) : halfTrace (toMatrix u) = (u : Quaternion ℝ).re := (Relecture.demi_trace u).symm

theorem halfTrace_four (a b c e : Q) :
    halfTrace (toMatrix a * toMatrix b * (toMatrix c)⁻¹ * (toMatrix e)⁻¹) = ((a * b * c⁻¹ * e⁻¹ : Q) : Quaternion ℝ).re := by
  rw [← halfTrace_toMatrix]
  simp only [toMatrix_apply, map_mul, map_inv]

/-- One matrix for each index. -/
def fieldMap (I : Type) : (I → Q) ≃ₜ (I → OneBoxTest.SU2) := Homeomorph.piCongrRight fun _ => toMatrix

theorem field_map (I : Type) [Fintype I] : MeasurePreserving (fieldMap I) (Measure.pi fun _ => haarSU2) (Measure.pi fun _ => OneBoxTest.haar) := by
  have : IsProbabilityMeasure OneBoxTest.haar := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts OneBoxTest.SU2))⟩
  exact measurePreserving_pi _ _ fun _ => haar_map

theorem integral_field {I : Type} [Fintype I] (G : (I → OneBoxTest.SU2) → ℝ) :
    ∫ W, G W ∂(Measure.pi fun _ : I => OneBoxTest.haar) = ∫ W : I → Q, G (fieldMap I W) ∂(Measure.pi fun _ : I => haarSU2) := by
  have h := (field_map I).integral_comp (fieldMap I).measurableEmbedding G
  exact h.symm

/-! ## The kernel of the transfer operator -/

theorem halfTrace_plaquette {M : ℕ} (U : Lien2 M M → Q) (v : Fin M × Fin M) :
    halfTrace (fieldMap _ U (v, 0) * fieldMap _ U (OneBoxTest.step2 v 0, 1) * (fieldMap _ U (OneBoxTest.step2 v 1, 0))⁻¹ * (fieldMap _ U (v, 1))⁻¹) =
      ((U (v, 0) * U (pas2 M M v 0, 1) * (U (pas2 M M v 1, 0))⁻¹ * (U (v, 1))⁻¹ : Q) : Quaternion ℝ).re :=
  halfTrace_four _ _ _ _

/-- The only plane of the slice. -/
theorem sum_planes {M : ℕ} (F : Face2 M M → ℝ) : ∑ p, F p = ∑ v : Fin M × Fin M, F (v, ⟨(0, 1), by decide⟩) := by
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun v _ => ?_
  refine Fintype.sum_eq_single _ fun q hq => absurd ?_ hq
  obtain ⟨⟨i, j⟩, hij⟩ := q
  have h1 : i.val < j.val := hij
  have h2 := j.isLt
  apply Subtype.ext
  apply Prod.ext <;> apply Fin.ext <;> simp <;> omega

theorem spatial_eq (β : ℝ) {M : ℕ} (U : Lien2 M M → Q) :
    TransfertFini.spatial (slice2 M M) (WilsonQuat.wilsonW β) U = Real.exp (β * ((M : ℝ) * M)) * Real.exp (-β * sliceAction (fieldMap _ U)) := by
  have e : TransfertFini.spatial (slice2 M M) (WilsonQuat.wilsonW β) U =
      Real.exp (∑ v : Fin M × Fin M, β * ((U (v, 0) * U (pas2 M M v 0, 1) * (U (pas2 M M v 1, 0))⁻¹ * (U (v, 1))⁻¹ : Q) : Quaternion ℝ).re) := by
    unfold TransfertFini.spatial WilsonQuat.wilsonW
    rw [← Real.exp_sum]
    congr 1
    refine (sum_planes _).trans (Finset.sum_congr rfl fun v _ => ?_)
    simp [TransfertFini.faceHol, slice2, BoiteWilson.bordCarre, mul_assoc]
  rw [e, ← Real.exp_add]
  congr 1
  unfold sliceAction
  simp only [halfTrace_plaquette]
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

theorem temporal_eq (β : ℝ) {M : ℕ} (U : Lien2 M M → Q) (h : Site2 M M → Q) (U' : Lien2 M M → Q) :
    TransfertFini.temporal (slice2 M M) (WilsonQuat.wilsonW β) U h U' =
      Real.exp (2 * β * ((M : ℝ) * M)) * Real.exp (-β * layerAction (fieldMap _ U) (fieldMap _ h) (fieldMap _ U')) := by
  have e : TransfertFini.temporal (slice2 M M) (WilsonQuat.wilsonW β) U h U' =
      Real.exp (∑ e : Lien2 M M, β * ((U e * h (pas2 M M e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹ : Q) : Quaternion ℝ).re) := by
    unfold TransfertFini.temporal WilsonQuat.wilsonW
    rw [← Real.exp_sum]
    rfl
  rw [e, ← Real.exp_add]
  congr 1
  unfold layerAction
  have t : ∀ e : (Fin M × Fin M) × Fin 2, halfTrace (fieldMap _ U e * fieldMap _ h (OneBoxTest.step2 e.1 e.2) * (fieldMap _ U' e)⁻¹ * (fieldMap _ h e.1)⁻¹) =
      ((U e * h (pas2 M M e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹ : Q) : Quaternion ℝ).re := fun e => halfTrace_four _ _ _ _
  simp only [t]
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin, ← Finset.mul_sum]
  simp only [nsmul_eq_mul]
  push_cast
  ring

/-- The kernel of `Statement.lean` is the kernel `noyau2` of `Haar3.lean`, up to a factor. -/
theorem kernel_eq (β : ℝ) (M : ℕ) (U U' : Lien2 M M → Q) :
    transferKernel β M (fieldMap _ U) (fieldMap _ U') = Real.exp (-(3 * β * ((M : ℝ) * M))) * noyau2 β M M U U' := by
  have s : ∀ V : Lien2 M M → Q, Real.sqrt (TransfertFini.spatial (slice2 M M) (WilsonQuat.wilsonW β) V) =
      Real.exp (β * ((M : ℝ) * M) / 2) * Real.exp (-β / 2 * sliceAction (fieldMap _ V)) := fun V => by
    rw [spatial_eq, ← Real.exp_add, ← Real.exp_add, Real.sqrt_eq_iff_mul_self_eq (Real.exp_pos _).le (Real.exp_pos _).le, ← Real.exp_add]
    congr 1
    ring
  unfold transferKernel noyau2
  rw [s, s, integral_field]
  simp only [temporal_eq, integral_const_mul]
  have f : Real.exp (-(3 * β * ((M : ℝ) * M))) * (Real.exp (β * ((M : ℝ) * M) / 2) * Real.exp (2 * β * ((M : ℝ) * M)) * Real.exp (β * ((M : ℝ) * M) / 2)) = 1 := by
    rw [← Real.exp_add, ← Real.exp_add, ← Real.exp_add, ← Real.exp_zero]
    congr 1
    ring
  linear_combination (-(Real.exp (-β / 2 * sliceAction (fieldMap _ U)) * (∫ h : Fin M × Fin M → Q, Real.exp (-β * layerAction (fieldMap _ U) (fieldMap _ h) (fieldMap _ U')) ∂(Measure.pi fun _ => haarSU2)) *
    Real.exp (-β / 2 * sliceAction (fieldMap _ U')))) * f

/-! ## The gap -/

instance (M : ℕ) : IsProbabilityMeasure (sliceMeasure M) := by
  have : IsProbabilityMeasure OneBoxTest.haar := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts OneBoxTest.SU2))⟩
  unfold sliceMeasure
  infer_instance

theorem slice_map (M : ℕ) : MeasurePreserving (fieldMap (Lien2 M M)) (mesTranche2 M M) (sliceMeasure M) := field_map _

theorem integral_slice {M : ℕ} (G : Slice M → ℝ) : ∫ U, G U ∂sliceMeasure M = ∫ U, G (fieldMap (Lien2 M M) U) ∂mesTranche2 M M := integral_field G

/-- The gap with unit quaternions gives the gap with matrices. -/
theorem gap_matrices {β : ℝ} {M : ℕ} {q m : ℝ} (hq0 : 0 ≤ q) (hq : q ≤ Real.exp (-m)) (h : OneBox.HasGap (mesTranche2 M M) (noyau2 β M M) q) : OneBoxTest.Gap β M m := by
  obtain ⟨ψ, lam, hlam, hψc, hψ0, heig, hgap⟩ := h
  obtain ⟨s, hs⟩ : ∃ s, s = Real.exp (-(3 * β * ((M : ℝ) * M))) := ⟨_, rfl⟩
  have s0 : 0 < s := hs ▸ Real.exp_pos _
  let e := fieldMap (Lien2 M M)
  have hint : ∀ (f : Slice M → ℝ) (U : Lien2 M M → Q), ∫ U', transferKernel β M (e U) U' * f U' ∂sliceMeasure M = s * ∫ U', noyau2 β M M U U' * f (e U') ∂mesTranche2 M M := fun f U => by
    rw [integral_slice, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun U' => ?_)
    change transferKernel β M (fieldMap _ U) (fieldMap _ U') * _ = _
    rw [kernel_eq, ← hs, mul_assoc]
  refine ⟨fun U => ψ (e.symm U), s * lam, mul_pos s0 hlam, hψc.comp e.symm.continuous, fun U => hψ0 _, fun U => ?_, fun f hf hfψ => ?_⟩
  · obtain ⟨X, rfl⟩ := e.surjective U
    rw [hint]
    simp only [Homeomorph.symm_apply_apply]
    rw [heig X, mul_assoc]
  · have hf' : MemLp (fun X => f (e X)) 2 (mesTranche2 M M) := hf.comp_measurePreserving (slice_map M)
    have h0 : ∫ X, f (e X) * ψ X ∂mesTranche2 M M = 0 := by
      rw [integral_slice] at hfψ
      simpa only [e, Homeomorph.symm_apply_apply] using hfψ
    have h1 := hgap _ hf' h0
    have h2 : ∫ U, (∫ U', transferKernel β M U U' * f U' ∂sliceMeasure M) ^ 2 ∂sliceMeasure M = s ^ 2 * ∫ X, (∫ Y, noyau2 β M M X Y * f (e Y) ∂mesTranche2 M M) ^ 2 ∂mesTranche2 M M := by
      rw [integral_slice, ← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun X => ?_)
      change (∫ U', transferKernel β M (e X) U' * f U' ∂sliceMeasure M) ^ 2 = _
      rw [hint, mul_pow]
    have h3 : ∫ U, f U ^ 2 ∂sliceMeasure M = ∫ X, f (e X) ^ 2 ∂mesTranche2 M M := integral_slice _
    have h4 : 0 ≤ ∫ X, f (e X) ^ 2 ∂mesTranche2 M M := integral_nonneg fun X => sq_nonneg _
    rw [h2, h3]
    calc s ^ 2 * ∫ X, (∫ Y, noyau2 β M M X Y * f (e Y) ∂mesTranche2 M M) ^ 2 ∂mesTranche2 M M ≤ s ^ 2 * ((lam * q) ^ 2 * ∫ X, f (e X) ^ 2 ∂mesTranche2 M M) :=
          mul_le_mul_of_nonneg_left h1 (sq_nonneg s)
      _ = (s * lam * q) ^ 2 * ∫ X, f (e X) ^ 2 ∂mesTranche2 M M := by ring
      _ ≤ (s * lam * Real.exp (-m)) ^ 2 * ∫ X, f (e X) ^ 2 ∂mesTranche2 M M :=
          mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by positivity) (mul_le_mul_of_nonneg_left hq (by positivity)) 2) h4

/-- The two inequalities with matrices are those with unit quaternions. -/
theorem inequalities_quaternions {β : ℝ} {n : ℕ} (hn : 2 ∣ n) (h : OneBoxTest.TwoInequalities (OneBoxTest.Ztwisted β) n) : OneBox.Inequalities β n := by
  obtain ⟨h1, h2⟩ := h
  obtain ⟨l, rfl⟩ := hn
  unfold OneBox.Inequalities
  rw [show 3 * (2 * l) / 2 = 3 * l by omega] at h1 h2 ⊢
  rw [w_eq, w_eq] at h1 h2
  have hx : 0 < Real.exp (-(3 * β * (((3 * l : ℕ) : ℝ) * (2 * (2 * l) : ℕ) * (2 * (2 * l) : ℕ)))) := Real.exp_pos _
  have hy : 0 < Real.exp (-(3 * β * (((2 * (2 * l) : ℕ) : ℝ) * (2 * (2 * l) : ℕ) * (2 * (2 * l) : ℕ)))) := Real.exp_pos _
  have hxy : Real.exp (-(3 * β * (((3 * l : ℕ) : ℝ) * (2 * (2 * l) : ℕ) * (2 * (2 * l) : ℕ)))) ^ 4 = Real.exp (-(3 * β * (((2 * (2 * l) : ℕ) : ℝ) * (2 * (2 * l) : ℕ) * (2 * (2 * l) : ℕ)))) ^ 3 := by
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  constructor
  · refine le_of_mul_le_mul_left ?_ (pow_pos hy 3)
    rw [mul_pow, mul_pow, hxy] at h1
    linarith
  · refine le_of_mul_le_mul_left ?_ hx
    linarith

/-- The better gap `1 / (10 n)`, on all square slices of side `M ≥ 6 n`, for `β ≥ 0` and even `n`. `OneBox.wilson_gap` has it on all rectangles with both sides at least `6 n`, with unit quaternions. -/
theorem gapFromOneBox_six {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h2 : 2 ∣ n) (h : OneBoxTest.TwoInequalities (OneBoxTest.Ztwisted β) n) {M : ℕ} (hM : 6 * n ≤ M) :
    OneBoxTest.Gap β M (1 / (10 * n)) :=
  gap_matrices (Real.exp_pos _).le le_rfl (OneBox.wilson_gap hβ hn h2 (inequalities_quaternions h2 h) hM hM)

/-- The same for every real `β`, with `4 ∣ n` and `M` even. -/
theorem gapFromOneBox_real (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h : OneBoxTest.TwoInequalities (OneBoxTest.Ztwisted β) n) {M : ℕ} (hMe : Even M) (hM : 6 * n ≤ M) :
    OneBoxTest.Gap β M (1 / (10 * n)) :=
  gap_matrices (Real.exp_pos _).le le_rfl (OneBox.wilson_gap_even β hn h4 (inequalities_quaternions ((by norm_num : 2 ∣ 4).trans h4) h) hMe hMe hM hM)

/-- **Statement 3 of `Statement.lean` is proved.** -/
theorem gapFromOneBox : OneBoxTest.GapFromOneBox := by
  intro β hβ n hn h2 h M hM
  refine gap_matrices (Real.exp_pos _).le (Real.exp_le_exp.2 (neg_le_neg ?_)) (OneBox.wilson_gap hβ hn h2 (inequalities_quaternions h2 h) (by omega) (by omega))
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  exact one_div_le_one_div_of_le (by positivity) (by linarith)

/-- **The hypotheses are met at very strong coupling**, `0 ≤ β ≤ 10⁻⁷` and `n = 4`, so they do not contradict each other. In this range the conclusion is classical. -/
theorem strong_coupling (β : ℝ) (h0 : 0 ≤ β) (h1 : β ≤ 1 / 10000000) : OneBoxTest.TwoInequalities (OneBoxTest.Ztwisted β) 4 := by
  obtain ⟨a, b⟩ := Relecture.temoin_deux_huit β h0 h1
  have p : ∀ k : ℕ, 1 ≤ k → 0 < Relecture.texte8 β false false false (2 * k) 8 8 := fun k hk => by
    rw [Relecture.texte8_eq]; exact mul_pos (Real.exp_pos _) (OneBox.wilson_pos β hk _ _)
  have e : ∀ h₀ h₁ h₂ a b c, OneBoxTest.w (OneBoxTest.Ztwisted β) h₀ h₁ h₂ a b c = Relecture.texte8 β h₀ h₁ h₂ a b c := fun h₀ h₁ h₂ a b c => by rw [w_eq, Relecture.texte8_eq]
  have p6 := p 3 (by norm_num)
  have p8 := pow_pos (p 4 (by norm_num)) 3
  constructor
  · rw [e, e]
    norm_num at a p8 ⊢
    linarith
  · rw [e, e]
    norm_num at b p6 ⊢
    linarith

/-- At very strong coupling SU(2) meets all the hypotheses of the abstract test together, with `d = 1` and `n = 4`. -/
theorem abstractTest_applies {β : ℝ} (h0 : 0 ≤ β) (h1 : β ≤ 1 / 10000000) {M : ℕ} (hM : 32 ≤ M) {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (D : OneBoxTest.TransferData 1 (OneBoxTest.Ztwisted β) false M M H) :
    ∃ (Ω : H) (lam : ℝ), ‖Ω‖ = 1 ∧ 0 < lam ∧ D.T Ω = (lam : ℂ) • Ω ∧ ∀ v, inner ℂ Ω v = 0 → ‖D.T v‖ ≤ lam * Real.exp (-(1 / (12 * (4 : ℕ)))) * ‖v‖ := by
  have hpos : 0 < OneBoxTest.w (OneBoxTest.Ztwisted β) false false false (2 * 4) (2 * 4) (2 * 4) := by
    rw [w_eq]
    exact mul_pos (Real.exp_pos _) (OneBox.wilson_pos β (by norm_num) _ _)
  exact abstractTest 1 one_pos _ (wilsonHypotheses β h0).1 (wilsonHypotheses β h0).2 4 (by norm_num) (by norm_num) hpos (strong_coupling β h0 h1) M (one_dvd M) (by omega) H D

/-- **In terms of eigenvalues.** Under the gap `m`, the operator has an eigenvalue `lam > 0` with a continuous positive eigenfunction, and every other eigenvalue `l` on `L²` satisfies
`|l| ≤ lam e^{-m}`: this is `log (λ₀ / λ₁) ≥ m`. -/
theorem other_eigenvalues {β : ℝ} {M : ℕ} {m : ℝ} (h : OneBoxTest.Gap β M m) :
    ∃ lam : ℝ, 0 < lam ∧ (∃ ψ : Slice M → ℝ, Continuous ψ ∧ (∀ U, 0 < ψ U) ∧ ∀ U, ∫ U', transferKernel β M U U' * ψ U' ∂sliceMeasure M = lam * ψ U) ∧
      ∀ f : Slice M → ℝ, MemLp f 2 (sliceMeasure M) → 0 < ∫ U, f U ^ 2 ∂sliceMeasure M → ∀ l : ℝ,
        (∀ᵐ U ∂sliceMeasure M, ∫ U', transferKernel β M U U' * f U' ∂sliceMeasure M = l * f U) → l ≠ lam → |l| ≤ lam * Real.exp (-m) := by
  obtain ⟨ψ, lam, hlam, hψc, hψ0, heig, hgap⟩ := h
  let e := fieldMap (Lien2 M M)
  have hK : Continuous (Function.uncurry (transferKernel β M)) := by
    have h1 : Function.uncurry (transferKernel β M) = fun p => Real.exp (-(3 * β * ((M : ℝ) * M))) * Function.uncurry (noyau2 β M M) (e.symm p.1, e.symm p.2) := by
      funext p
      obtain ⟨X, hX⟩ := e.surjective p.1
      obtain ⟨Y, hY⟩ := e.surjective p.2
      change transferKernel β M p.1 p.2 = _
      rw [← hX, ← hY, Homeomorph.symm_apply_apply, Homeomorph.symm_apply_apply]
      exact kernel_eq β M X Y
    rw [h1]
    exact continuous_const.mul ((noyau2_continu β M M).comp ((e.symm.continuous.comp continuous_fst).prodMk (e.symm.continuous.comp continuous_snd)))
  have hsym : ∀ U U', transferKernel β M U U' = transferKernel β M U' U := fun U U' => by
    obtain ⟨X, rfl⟩ := e.surjective U
    obtain ⟨Y, rfl⟩ := e.surjective U'
    change transferKernel β M (fieldMap _ X) (fieldMap _ Y) = transferKernel β M (fieldMap _ Y) (fieldMap _ X)
    rw [kernel_eq, kernel_eq, noyau2_symm]
  have : SecondCountableTopology (Slice M) := e.symm.secondCountableTopology
  have : Nonempty (Slice M) := ⟨fun _ => 1⟩
  obtain ⟨C, -, hC⟩ := OneBox.exists_bound hK
  obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn hψc.continuousOn
  exact ⟨lam, hlam, ⟨ψ, hψc, hψ0, heig⟩, fun f hf hf0 l hl hne =>
    OneBox.eigenvalue_le hK.measurable hC hsym hlam (Real.exp_pos _).le hψc.measurable (fun U => by simpa [Real.norm_eq_abs] using hB U (Set.mem_univ U)) heig hgap hf hf0 hl hne⟩

/-! ## The trace -/

theorem next_eq {m : ℕ} (t : Fin m) : OneBoxTest.next t = finRotate m t := by
  cases m with
  | zero => exact t.elim0
  | succ m =>
    rw [finRotate_apply]
    apply Fin.ext
    simp [OneBoxTest.next, Fin.val_add]

/-- **Statement 4 of `Statement.lean` is proved.** -/
theorem kernelReadsLattice : OneBoxTest.KernelReadsLattice := by
  intro β M m
  have hmap : MeasurePreserving (fun (W : Fin m → Lien2 M M → Q) t => fieldMap (Lien2 M M) (W t)) (Measure.pi fun _ => mesTranche2 M M) (Measure.pi fun _ => sliceMeasure M) :=
    measurePreserving_pi _ _ fun _ => slice_map M
  let E : (Fin m → Lien2 M M → Q) ≃ₜ (Fin m → Slice M) := Homeomorph.piCongrRight fun _ => fieldMap (Lien2 M M)
  have hint : ∀ G : (Fin m → Slice M) → ℝ, ∫ U, G U ∂(Measure.pi fun _ => sliceMeasure M) = ∫ W : Fin m → Lien2 M M → Q, G (fun t => fieldMap (Lien2 M M) (W t)) ∂(Measure.pi fun _ => mesTranche2 M M) :=
    fun G => (hmap.integral_comp E.measurableEmbedding G).symm
  rw [hint, Ztwisted_eq, Relecture.ZtexteTordu_eq]
  change _ * Haar3.Cube.Z8 β false false false M M m = _
  rw [Haar3.Cube.Z8_sans, Z3_cyc]
  unfold Noyau.cyc
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
  simp only [kernel_eq, next_eq]
  rw [Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin, ← Real.exp_nat_mul]
  congr 2
  ring

end CheckStatement

#print axioms CheckStatement.abstractTest
#print axioms CheckStatement.abstractTest_rectangles
#print axioms CheckStatement.wilsonHypotheses
#print axioms CheckStatement.gapFromOneBox
#print axioms CheckStatement.gapFromOneBox_six
#print axioms CheckStatement.gapFromOneBox_real
#print axioms OneBox.wilson_gap
#print axioms OneBox.wilson_gap_even
#print axioms CheckStatement.kernelReadsLattice
#print axioms CheckStatement.strong_coupling
#print axioms CheckStatement.abstractTest_applies
#print axioms CheckStatement.other_eigenvalues
