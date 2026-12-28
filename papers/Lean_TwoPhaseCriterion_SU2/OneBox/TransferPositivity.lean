/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.KernelTrace
import OneBox.Positivity

/-!
# The transfer kernels are positive for `β ≥ 0`

The quadratic form of the kernel of one time step is nonnegative: `HaarPos.wilson_transfer_haar_nonneg`, copied from an earlier deposit, treats any finite graph and any weight of the slice. The two
twists of the section, and with them the projections on the sectors of charges, commute with the kernel, so every sector kernel is positive as well.
-/

noncomputable section

namespace OneBox

open MeasureTheory ChaineHaar ChaineHaar.Haar Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube

/-- The part of sign `s` of a positive kernel under a measure preserving involution which leaves the kernel invariant is positive. -/
theorem PosForm.part {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ} (hk : Noyau.Borne K) (hP : PosForm μ K) {f : X → X}
    (hf : MeasurePreserving f μ μ) (hff : ∀ x, f (f x) = x) (hKf : ∀ x y, K (f x) (f y) = K x y) {s : ℝ} (hs : s * s = 1) : PosForm μ (partie f K s) := by
  intro g hg
  let e : X ≃ᵐ X := ⟨⟨f, f, hff, hff⟩, hf.measurable, hf.measurable⟩
  have he : MeasurePreserving e μ μ := hf
  obtain ⟨C, hC⟩ := hk.borne
  have hgf : Integrable (fun x => g (f x)) μ := (hf.integrable_comp_emb e.measurableEmbedding).2 hg
  have hKf' : ∀ x y, K x (f y) = K (f x) y := fun x y => by rw [← hKf x (f y), hff]
  -- products with the kernel, or with the kernel moved by `f`, are integrable
  have int1 : ∀ {u v : X → ℝ}, Integrable u μ → Integrable v μ → Integrable (fun p : X × X => u p.1 * v p.2 * K p.1 p.2) (μ.prod μ) := fun hu hv =>
    (hu.mul_prod hv).mul_bdd (c := C) hk.mes.aestronglyMeasurable (Filter.Eventually.of_forall fun p => by simpa [Real.norm_eq_abs] using hC p.1 p.2)
  have int2 : Integrable (fun p : X × X => g p.1 * g p.2 * K (f p.1) p.2) (μ.prod μ) :=
    (hg.mul_prod hg).mul_bdd (c := C) (hk.mes.comp ((hf.measurable.comp measurable_fst).prodMk measurable_snd)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun p => by simpa [Real.norm_eq_abs] using hC (f p.1) p.2)
  have hid : MeasurePreserving (MeasurableEquiv.refl X) μ μ := MeasurePreserving.id μ
  have I2 : ∫ p : X × X, g (f p.1) * g p.2 * K p.1 p.2 ∂(μ.prod μ) = ∫ p : X × X, g p.1 * g p.2 * K (f p.1) p.2 ∂(μ.prod μ) := by
    rw [← (he.prod hid).integral_comp (e.prodCongr (MeasurableEquiv.refl X)).measurableEmbedding]
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    change g (f (f p.1)) * g p.2 * K (f p.1) p.2 = _
    rw [hff]
  have I3 : ∫ p : X × X, g p.1 * g (f p.2) * K p.1 p.2 ∂(μ.prod μ) = ∫ p : X × X, g p.1 * g p.2 * K (f p.1) p.2 ∂(μ.prod μ) := by
    rw [← (hid.prod he).integral_comp ((MeasurableEquiv.refl X).prodCongr e).measurableEmbedding]
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    change g p.1 * g (f (f p.2)) * K p.1 (f p.2) = _
    rw [hff, hKf']
  have I4 : ∫ p : X × X, g (f p.1) * g (f p.2) * K p.1 p.2 ∂(μ.prod μ) = ∫ p : X × X, g p.1 * g p.2 * K p.1 p.2 ∂(μ.prod μ) := by
    rw [← (he.prod he).integral_comp (e.prodCongr e).measurableEmbedding]
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    change g (f (f p.1)) * g (f (f p.2)) * K (f p.1) (f p.2) = _
    rw [hff, hff, hKf]
  have h := hP (fun x => (g x + s * g (f x)) / 2) ((hg.add (hgf.const_mul s)).div_const 2)
  have e1 : (fun p : X × X => (g p.1 + s * g (f p.1)) / 2 * ((g p.2 + s * g (f p.2)) / 2) * K p.1 p.2) = fun p : X × X =>
      (1 / 4 : ℝ) * (g p.1 * g p.2 * K p.1 p.2) + s / 4 * (g (f p.1) * g p.2 * K p.1 p.2) + s / 4 * (g p.1 * g (f p.2) * K p.1 p.2) + s * s / 4 * (g (f p.1) * g (f p.2) * K p.1 p.2) := by
    funext p; ring
  rw [e1, integrale_quatre (int1 hg hg) (int1 hgf hg) (int1 hg hgf) (int1 hgf hgf), I2, I3, I4, hs] at h
  have e2 : (fun p : X × X => g p.1 * g p.2 * partie f K s p.1 p.2) = fun p : X × X => (1 / 2 : ℝ) * (g p.1 * g p.2 * K p.1 p.2) + s / 2 * (g p.1 * g p.2 * K (f p.1) p.2) := by
    funext p; unfold partie; ring
  rw [e2, integral_add ((int1 hg hg).const_mul _) (int2.const_mul _), integral_const_mul, integral_const_mul]
  linarith

/-- **Positivity of the transfer kernel** of a slice, ordinary (`z = false`) or with one flipped plaquette (`z = true`). -/
theorem posForm_kernel {β : ℝ} (hβ : 0 ≤ β) (z : Bool) (a b : ℕ) : PosForm (mesTranche2 a b) (noyau8 β z a b) := by
  intro g hg
  let w : (Lien2 a b → unitary (Quaternion ℝ)) → ℝ := fun x => Real.sqrt (poidsK (pas2 a b) (couplageS8 β z a b) x)
  have hw : Continuous w := Real.continuous_sqrt.comp (poidsK_continue _ _)
  obtain ⟨W, hW⟩ := isCompact_univ.exists_bound_of_continuousOn hw.continuousOn
  have h := HaarPos.wilson_transfer_haar_nonneg (L := Lien2 a b) (S := Site2 a b) Prod.fst (fun e => pas2 a b e.1 e.2) w hw.measurable W
    (fun x => by simpa [Real.norm_eq_abs] using hW x (Set.mem_univ x)) β hβ g hg
  refine h.trans_eq (integral_congr_ae (Filter.Eventually.of_forall fun p => ?_))
  have t : ∀ h : Site2 a b → unitary (Quaternion ℝ), (∏ l : Lien2 a b, WilsonQuat.wilsonW β (p.1 l * (HaarPos.gaugeAct Prod.fst (fun e : Lien2 a b => pas2 a b e.1 e.2) h p.2 l)⁻¹)) =
      tempK (fun _ => β) p.1 h p.2 := fun h => by
    unfold tempK
    refine Finset.prod_congr rfl fun l _ => ?_
    simp only [HaarPos.gaugeAct, _root_.mul_inv_rev, inv_inv, mul_assoc]
  change g p.1 * g p.2 * (w p.1 * (∫ h, ∏ l, WilsonQuat.wilsonW β (p.1 l * (HaarPos.gaugeAct Prod.fst (fun e : Lien2 a b => pas2 a b e.1 e.2) h p.2 l)⁻¹) ∂_) * w p.2) = g p.1 * g p.2 * noyau8 β z a b p.1 p.2
  simp only [t]
  rw [noyau8_eq]
  rfl

/-- **Positivity of the kernels of the sectors of charges.** -/
theorem posForm_sector {β : ℝ} (hβ : 0 ≤ β) (z h₁ h₂ : Bool) (a b : ℕ) : PosForm (mesTranche2 a b) (noyauS8 β z h₁ h₂ a b) :=
  PosForm.part (noyauP8_borne β z h₂ a b) (PosForm.part (noyau8_borne β z a b) (posForm_kernel hβ z a b) (flip1_preserve a b) (flip1_flip1 a b) (noyau8_flip1_flip1 β z a b) (sgn8_carre h₂))
    (flip_preserve a b) (flip_flip a b) (noyauP8_inv β z h₂ a b) (sgn8_carre h₁)

end OneBox
