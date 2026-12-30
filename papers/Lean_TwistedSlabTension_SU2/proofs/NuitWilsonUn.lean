import YM.Copies.Familles

/-! A one-link winding loop distinguishes the two projected kernels at
every positive coupling. No renormalization hypotheses. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open MeasureTheory ChaineHaar PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 250000

lemma wt_centre {β : ℝ} (hb : 0 < β) : wt β negOne < wt β 1 := by
  have n : S.n = 1 := rfl
  unfold wt
  have h1 : S.price 1 = 0 := by
    rw [← priceZ_one]
    norm_num [priceZ, S.mat_one, Matrix.trace_one,n]
  have h2 : S.price negOne = 2 := by
    rw [← priceZ_one]
    norm_num [priceZ, mat_negOne, Matrix.trace_neg, Matrix.trace_one,n]
  rw [h1,h2,Real.exp_lt_exp]
  linarith

section
variable {L : Fin 3 → ℕ} [∀ i, NeZero (L i)]

omit [∀ i, NeZero (L i)] in
lemma zero_step (hL : L 0 = 1) (y : Site L) : y + Pi.single 0 1 = y := by
  have hz : (1 : ZMod (L 0)) = 0 := by rw [hL]; exact Subsingleton.elim _ _
  rw [hz, Pi.single_zero, add_zero]

lemma vertical {β : ℝ} (hb : 0 < β) (hL : L 0 = 1) (H : Site L → S.El) :
    entre (wt β) (1 : Lien L → S.El) H
      (torsion negOne ![true,false,false] 1) < entre (wt β) 1 H 1 := by
  unfold entre
  apply Finset.prod_lt_prod_of_nonempty
    (fun y _ => Finset.prod_pos fun i _ => (wt_poids β).pos _)
    _ Finset.univ_nonempty
  intro y _
  have hy : y 0 = 0 := by
    have hz : Subsingleton (ZMod (L 0)) := by rw [hL]; infer_instance
    exact Subsingleton.elim _ _
  have main : H y * negOne * (H y)⁻¹ = negOne := by
    rw [← negOne_comm (H y), mul_assoc, mul_inv_cancel, mul_one]
  have hit : wt β (H y * torsion negOne ![true,false,false] (1 : Lien L → S.El) (y,0) *
      (H (y + Pi.single 0 1))⁻¹ * ((1 : Lien L → S.El) (y,0))⁻¹) <
      wt β (H y * (1 : Lien L → S.El) (y,0) * (H (y + Pi.single 0 1))⁻¹ *
        ((1 : Lien L → S.El) (y,0))⁻¹) := by
    simp [torsion, hy, zero_step hL, main, wt_centre hb]
  apply Finset.prod_lt_prod (fun i _ => (wt_poids β).pos _)
    _ ⟨0, Finset.mem_univ _,hit⟩
  intro i _
  fin_cases i
  · exact hit.le
  · simp [torsion]
  · simp [torsion]

lemma integrate_strict {X : Type} [MeasurableSpace X] [TopologicalSpace X]
    [CompactSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {f g : X → ℝ} (hf : Continuous f) (hg : Continuous g) (hs : ∀ H, f H < g H) :
    (∫ H, f H ∂μ) < ∫ H, g H ∂μ := by
  have hf' := hf.integrable_of_hasCompactSupport (μ := μ) (HasCompactSupport.of_compactSpace _)
  have hg' := hg.integrable_of_hasCompactSupport (μ := μ) (HasCompactSupport.of_compactSpace _)
  apply sub_pos.mp
  rw [← integral_sub hg' hf']
  rw [integral_pos_iff_support_of_nonneg (fun H => (sub_pos.mpr (hs H)).le) (hg'.sub hf')]
  have hall : Function.support (fun H => g H - f H) = Set.univ :=
    Set.eq_univ_of_forall (fun H => (sub_pos.mpr (hs H)).ne')
  rw [hall,measure_univ]
  exact zero_lt_one

lemma step_cont (β : ℝ) (m : Fin 3 → Fin 3 → Bool) (X Y : Lien L → S.El) :
    Continuous (fun H => pas (wt β) negOne m X H Y) := by
  have h := pas_continu (L := L) (wt_poids β).cont negOne m
  exact h.comp (f := fun H : Site L → S.El => ((X,Y), H))
    (continuous_const.prodMk continuous_id)

lemma kernel_strict {β : ℝ} (hb : 0 < β) (hL : L 0 = 1) (m : Fin 3 → Fin 3 → Bool) :
    noyau (wt β) negOne m (1 : Lien L → S.El) (torsion negOne ![true,false,false] 1) <
      noyau (wt β) negOne m (1 : Lien L → S.El) 1 := by
  let μ : Measure (Site L → S.El) := Measure.pi fun _ => haarP S.El
  haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
  unfold noyau
  apply integrate_strict μ (step_cont β m _ _) (step_cont β m _ _)
  intro H
  unfold pas
  rw [dens_torsion _ negOne_comm]
  have hr := Real.sqrt_pos.mpr (dens_pos (wt_poids β).pos negOne m (1 : Lien L → S.El))
  exact mul_lt_mul_of_pos_left (vertical hb hL H) (mul_pos hr hr)

end
#print axioms kernel_strict
end YM.Copies.TwoSigns
