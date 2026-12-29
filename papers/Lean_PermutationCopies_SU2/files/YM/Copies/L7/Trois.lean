import YM.Copies.L7.Plancher
import YM.Copies.L7.Flux
import YM.Copies.L7.Vide.CheckVide

/-! No small field can carry the additional flux, uniformly over the allowed
range of b. This proof includes the cost theorem, not just its statement. -/
noncomputable section
namespace YM.Copies.L7
open YM.RG YM.Lattice Filter IsolatedVacuum

lemma mon_cube_limit : ∀ᶠ x : ℝ in atTop, mon x ^ 3 ≤ x := by
  have ht : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  have hf : ∀ᶠ t : ℝ in atTop, t ^ 2 * Real.exp (-t) < (1/3:ℝ) :=
    (tendsto_order.1 (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 2)).2 _ (by norm_num)
  filter_upwards [ht.eventually hf, eventually_gt_atTop (1:ℝ)] with x hw hx
  have hlogx := Real.log_pos hx
  have hmul := mul_le_mul_of_nonneg_right hw.le
    (Real.exp_pos (Real.log (Real.log x))).le
  rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one, Real.exp_log hlogx] at hmul
  change Real.exp (Real.log (Real.log x)^2) ^ 3 ≤ x
  rw [← Real.exp_nat_mul]
  exact (Real.exp_le_exp.mpr (show (↑(3:ℕ):ℝ)*Real.log (Real.log x)^2 ≤ Real.log x by
    push_cast; linarith)).trans_eq (Real.exp_log (by linarith))

lemma flux_scalar_bound {x b m : ℝ} (hx : 0 < x)
    (hu : 216 * 81 * 10^4 * b^4 ≤ m) (hm : m^3 ≤ x) :
    216 * b^4 * (9 * ((Real.sqrt x)⁻¹ * m))^2 ≤ 1 / 10^4 := by
  rw [mul_pow, mul_pow, inv_pow, Real.sq_sqrt hx.le]
  have hw := mul_le_mul_of_nonneg_right hu (sq_nonneg m)
  field_simp
  linarith only [hw, hm]

lemma no_twist_large (C : ℝ) (A : ℕ) :
    ∀ᶠ x : ℝ in atTop, ∀ b : Side, (b.val:ℝ) ≤ C * (Real.log x)^A →
      Sain true (big b.val 3) (9 * seuil x) = ∅ := by
  let a := 216 * 81 * 10^4 * (|C|+1)^4
  have ha : 0 < a := by unfold a; positivity
  filter_upwards [mon_cube_limit, mon_log ((A*4:ℕ):ℝ) (Real.log a),
    eventually_gt_atTop (1:ℝ)] with x hm hw hx
  intro b hu
  have hl := Real.log_pos hx
  have ht : (b.val:ℝ) ≤ (|C|+1) * Real.log x ^ A :=
    hu.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self C]) (by positivity))
  letI : NeZero b.val := ⟨b.property.ne'⟩
  apply Flux.no_twist second_flux_costs
  apply flux_scalar_bound (by linarith : 0 < x) _ hm
  refine le_trans ?_ (monpow_bound (A*4) ha hl hw)
  unfold a
  rw [pow_mul, mul_assoc (216 * 81 * 10^4:ℝ)]
  have hp := pow_le_pow_left₀ (show (0:ℝ) ≤ b.val by positivity) ht 4
  rw [mul_pow] at hp
  exact mul_le_mul_of_nonneg_left hp (by norm_num)

structure ThreeBounds (st : Stage) (x : ℝ) (b : Side) (R : Rep (groupe Om) b)
    (Q : Symbol) : Prop where
  long_lower : (1-1/1000:ℝ) * principal Q .long b.val 3 (x/81) ≤
    integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)
  short_upper : integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
    (1+1/1000:ℝ) * principal Q .short b.val 3 (x/81)
  comparison : y Q b.val 3 ≤ 1/9

def ThreeEstimates : Prop :=
  ∀ (st : Stage) (θ C : ℝ) (A : ℕ), 0 < θ → θ ≤ 1/4 → ∃ M : ℝ, 0 ≤ M ∧
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100 * (Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R → ∃ Q : Symbol,
        (∀ k i j, ‖Q k i j‖ ≤ M) ∧ ThreeBounds st x b R Q

theorem four_of_three (h : ThreeEstimates) : FourEstimates := by
  intro st θ C A hp hu
  obtain ⟨M,hM,H⟩ := h st θ C A hp hu
  refine ⟨M,hM,?_⟩
  filter_upwards [H, no_twist_large C A] with x hx hw
  intro b hb hl hr R hR
  obtain ⟨Q,hQ,hF⟩ := hx b hb hl hr R hR
  refine ⟨Q,hQ,hF.long_lower,hF.short_upper,?_,hF.comparison⟩
  rw [integrale, hw b hr]
  simp only [MeasureTheory.setIntegral_empty, zero_pow (by decide : (3:ℕ) ≠ 0)]
  exact mul_nonneg (by norm_num) (principal_pos _ _ _ _ _).le

theorem arrival_of_three (hc : Contrat) (h : ThreeEstimates) : Arrival 4.59 :=
  arrival_of_four hc (four_of_three h)

#print axioms no_twist_large
#print axioms arrival_of_three
end YM.Copies.L7
