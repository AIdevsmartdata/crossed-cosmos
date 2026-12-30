import YM.Copies.Arrivee

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical


variable {G : Gauge}

theorem noise_on_shallow_levels (M C : ℝ) (k : ℕ) (hM : 0 < M) (hC : 0 < C) :
    ∀ᶠ x : ℝ in atTop, 1 ≤ x ∧ ∀ H : History G,
      ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^k →
      ∀ i : ℕ, H.S.scale i ≤ 4*x →
        (Fintype.card (Edge (Site (H.S.side i 0))) : ℝ) *
          (M * Real.exp (-100*x)) ≤ 1 / 2 := by
  have ht := (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero (k*4)).const_mul (4*M*C^4)
  rw [mul_zero] at ht
  filter_upwards [eventually_ge_atTop (1:ℝ),
    ht.eventually (ge_mem_nhds (show (0:ℝ) < 1 / 2 by norm_num))] with x hx hsmall
  refine ⟨hx,fun H hper i hi => ?_⟩
  have hcard : (Fintype.card (Edge (Site (H.S.side i 0))) : ℝ) = 4 * ((H.S.side i 0).val : ℝ)^4 := by
    have hc : Fintype.card (Edge (Site (H.S.side i 0))) = (H.S.side i 0).val^4 * 4 := by
      rw [Fintype.card_prod, site_card, Fintype.card_fin]
    rw [hc]; push_cast; ring
  have hp : ((H.S.period 0).val : ℝ) ≤ C * x^k := by
    have hl := Real.log_le_sub_one_of_pos (show 0 < x by linarith)
    exact hper.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (Real.log_nonneg hx)
      (by linarith : Real.log x ≤ x) k) hC.le)
  change 4*M*C^4 * (x^(k*4)*Real.exp (-x)) ≤ 1/2 at hsmall
  rw [hcard, side_eq]
  calc
    _ = 4*M*((H.S.period 0).val : ℝ)^4 * Real.exp (4*H.S.scale i + -100*x) := by
      rw [Real.exp_add,show (4:ℝ) = ((4:ℕ):ℝ) by norm_num,Real.exp_nat_mul]; ring
    _ ≤ 4*M*(C*x^k)^4 * Real.exp (-x) := by
      exact mul_le_mul (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hp 4)
        (by positivity)) (Real.exp_le_exp.mpr (by linarith)) (by positivity) (by positivity)
    _ = 4*M*C^4 * (x^(k*4)*Real.exp (-x)) := by rw [pow_mul]; ring
    _ ≤ 1/2 := hsmall

lemma om81_large : 28 ≤ Fintype.card Om := by
  simp [Om, Fintype.card_prod, ZMod.card]

lemma om81_slope : 0 ≤ (groupe Om).slopeConstant := by
  exact le_trans (by norm_num : (0:ℝ) ≤ 10 + 1/16) (slope_large Om om81_large)

lemma copy_price (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] :
    ∀ u : (groupe Ω).El, proj Ω u ≠ 1 → 1 ≤ (groupe Ω).price u :=
  fun u hu => (price_one Ω u fun h => hu ((proj_one Ω u).mpr h)).ge

lemma shallow_mono (S : Schedule) : Monotone S.scale := by
  apply monotone_nat_of_le_succ
  intro i
  rw [Schedule.scale_succ]
  exact le_add_of_nonneg_right (Real.log_nonneg (by exact_mod_cast (S.block i).property))

#print axioms noise_on_shallow_levels
end YM.PhysicalNext.Repeat.ClearanceR
