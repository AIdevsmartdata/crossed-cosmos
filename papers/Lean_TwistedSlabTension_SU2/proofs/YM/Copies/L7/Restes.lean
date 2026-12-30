import YM.Copies.Contrat
import YM.Copies.L7.RapportGauss
/- Bounds on the common prefactor, used for both exponentially small remainders. -/
noncomputable section
namespace YM.Copies.L7
open Filter YM.Lattice

-- log-log growth simply set t = log(log x) and show t^2 ≥ a*t + b eventually.
open Filter
theorem mon_log (a b : ℝ) : ∀ᶠ x : ℝ in atTop,
    a * Real.log (Real.log x) + b ≤ (Real.log (Real.log x))^2 := by
  have hlog : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  filter_upwards [hlog.eventually (eventually_ge_atTop (a + 1)),
    hlog.eventually (eventually_ge_atTop 1),
    hlog.eventually (eventually_ge_atTop b)] with x hax hx hb
  have hx0 : 0 ≤ Real.log (Real.log x) := by linarith
  have hmul := mul_le_mul_of_nonneg_left
    (show 1 ≤ Real.log (Real.log x) - a by linarith) hx0
  nlinarith


-- Real.exp_nat_mul, Real.exp_log, Real.exp_le_exp.mpr.
theorem monpow_bound {a x : ℝ} (n : ℕ) (ha : 0 < a) (hx : 0 < Real.log x)
    (h : (n:ℝ) * Real.log (Real.log x) + Real.log a ≤ (Real.log (Real.log x))^2) :
    a * Real.log x ^ n ≤ Real.exp (Real.log (Real.log x)^2) := by
  calc
    a * Real.log x ^ n =
        Real.exp ((n : ℝ) * Real.log (Real.log x) + Real.log a) := by
      rw [Real.exp_add, Real.exp_nat_mul, Real.exp_log hx, Real.exp_log ha]
      ring
    _ ≤ Real.exp (Real.log (Real.log x) ^ 2) := Real.exp_le_exp.mpr h


-- Use Real.isLittleO_pow_log_id_atTop or exponential domination of a quadratic
-- at t = log(log x) via Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero. 
open Filter
theorem mon_sqrt : ∀ᶠ x : ℝ in atTop,
    Real.exp (Real.log (Real.log x)^2) ≤ x/8 := by
  have ht : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  have hf : ∀ᶠ t : ℝ in atTop, t ^ 2 * Real.exp (-t) < (1 / 2 : ℝ) :=
    (tendsto_order.1 (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 2)).2 _
      (by norm_num)
  have he : ∀ᶠ t : ℝ in atTop, 2 * Real.log 8 ≤ Real.exp t := by
    filter_upwards [Real.tendsto_exp_atTop.eventually
      (eventually_gt_atTop (2 * Real.log 8))] with t ht
    exact ht.le
  filter_upwards [ht.eventually (hf.and he), eventually_gt_atTop (1 : ℝ),
    Real.tendsto_log_atTop.eventually (eventually_gt_atTop (1 : ℝ))] with x hx hx1 hlogx
  have hxpos : 0 < x := lt_trans zero_lt_one hx1
  have hlogxpos : 0 < Real.log x := lt_trans zero_lt_one hlogx
  have hmul := mul_le_mul_of_nonneg_right hx.1.le
    (Real.exp_pos (Real.log (Real.log x))).le
  have hcancel : (Real.log (Real.log x)) ^ 2 *
      Real.exp (-Real.log (Real.log x)) * Real.exp (Real.log (Real.log x)) =
      (Real.log (Real.log x)) ^ 2 := by
    rw [mul_assoc, ← Real.exp_add]
    simp
  rw [hcancel] at hmul
  have hlog8 : Real.log 8 ≤ (1 / 2 : ℝ) * Real.exp (Real.log (Real.log x)) := by
    linarith [hx.2]
  calc
    Real.exp (Real.log (Real.log x) ^ 2)
        ≤ Real.exp (Real.exp (Real.log (Real.log x)) - Real.log 8) :=
      Real.exp_le_exp.mpr (by linarith)
    _ = x / 8 := by
      rw [Real.exp_log hlogxpos, Real.exp_sub, Real.exp_log hxpos,
        Real.exp_log (show (0 : ℝ) < 8 by norm_num)]

theorem mon_large (a : ℝ) : ∀ᶠ x in atTop, a ≤ mon x := by
  filter_upwards [mon_log 0 a] with x hx
  unfold mon
  linarith [Real.add_one_le_exp (Real.log (Real.log x)^2)]

theorem restes_scalar {x w c : ℝ} (hc : 0 < c) (hx : 32 ≤ x)
    (hu : w ≤ x/8) (hw : 10^16 ≤ w) (hcw : 4/c ≤ w) :
    4 * Real.exp (-x/4) ≤ Real.exp (-w) ∧
    Real.exp (-(c*w^2/2)) ≤ (1/10^16:ℝ) * Real.exp (-w) := by
  have hw0 : 0 ≤ w := by linarith
  constructor
  · have h4 : 4 ≤ Real.exp 4 := by linarith [Real.add_one_le_exp 4]
    refine (mul_le_mul_of_nonneg_right h4 (Real.exp_pos _).le).trans ?_
    rw [← Real.exp_add, Real.exp_le_exp]
    linarith
  · have h4 : 4 ≤ w * c := (div_le_iff₀ hc).mp hcw
    have hex : (10:ℝ)^16 ≤ Real.exp w := by linarith [Real.add_one_le_exp w]
    rw [one_div, inv_mul_eq_div, le_div_iff₀ (by norm_num)]
    refine (mul_le_mul_of_nonneg_left hex (Real.exp_pos _).le).trans ?_
    rw [← Real.exp_add, Real.exp_le_exp]
    nlinarith [mul_le_mul_of_nonneg_right h4 hw0]

theorem gaussian_floor (b : Side) (Q : Symbol) (x c₀ : ℝ)
    (hf : Real.exp (-(c₀ * (b.val:ℝ)^4)) ≤ facteur b)
    (hc : c₀ * (b.val:ℝ)^4 - logGaussian Q .long b.val 3 (x/81) ≤ mon x) :
    Real.exp (-(mon x)) ≤ facteur b * principal Q .long b.val 3 (x/81) := by
  let L := logGaussian Q .long b.val 3 (x/81)
  have he : -mon x ≤ -(c₀*(b.val:ℝ)^4) + L := by unfold L; linarith
  refine (Real.exp_le_exp.mpr he).trans ?_
  rw [Real.exp_add]
  exact mul_le_mul hf (show Real.exp L ≤ 2 * Real.exp L by linarith [Real.exp_pos L])
    (Real.exp_pos _).le ((Real.exp_pos _).le.trans hf)

theorem restes_uniform (c a : ℝ) (n : ℕ) (hc : 0 < c) (ha : 0 < a) :
    ∀ᶠ x in atTop, ∀ b : Side, ∀ Q : Symbol, ∀ c₀ : ℝ,
      Real.exp (-(c₀ * (b.val:ℝ)^4)) ≤ facteur b →
      c₀ * (b.val:ℝ)^4 - logGaussian Q .long b.val 3 (x/81) ≤ a * Real.log x ^ n →
      4 * Real.exp (-x/4) ≤ facteur b * principal Q .long b.val 3 (x/81) ∧
      Real.exp (-(c * mon x ^ 2 / 2)) ≤
        (1/10^16:ℝ) * (facteur b * principal Q .long b.val 3 (x/81)) := by
  filter_upwards [mon_large (10^16), mon_large (4/c), mon_log n (Real.log a),
    mon_sqrt, eventually_ge_atTop (32:ℝ)] with x hw hv ht hu hx
  intro b Q c₀ hf hcost
  have lo := gaussian_floor b Q x c₀ hf
    (hcost.trans (monpow_bound n ha (Real.log_pos (by linarith)) ht))
  have hr := restes_scalar hc hx hu hw hv
  exact ⟨hr.1.trans lo, hr.2.trans (mul_le_mul_of_nonneg_left lo (by norm_num))⟩

#print axioms restes_uniform
end YM.Copies.L7
