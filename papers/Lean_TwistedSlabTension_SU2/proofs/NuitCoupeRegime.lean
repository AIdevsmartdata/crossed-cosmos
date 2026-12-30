import NuitGazDamiers
import NuitCoupeExacte
import NuitCoupePartage
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

namespace Regime
variable {x : ℝ} {a : Levels G81} {i : ℕ}

lemma threshold (hx : 0 < x)
    (hr : x ≤ a.clock.hatBeta i ∧ a.clock.hatBeta i ≤ x^2) :
    x⁻¹ ≤ a.clock.threshold i := by
  have hh := hx.trans_le hr.1
  have hu : x⁻¹ ≤ a.clock.hatCoupling i :=
    inv_anti₀ (Real.sqrt_pos.mpr hh) (Real.sqrt_le_iff.mpr ⟨hx.le, hr.2⟩)
  exact hu.trans (le_mul_of_one_le_right (le_trans (by positivity) hu)
    (Real.one_le_exp (sq_nonneg _)))

lemma allowance (hx : 0 < x) (hr : x ≤ a.clock.hatBeta i) :
    a.clock.allowance i ≤ x ^ (-(11:ℝ)/10) := by
  have hh := hx.trans_le hr
  unfold Calendar.allowance Calendar.hatCoupling
  rw [Real.inv_rpow (by positivity),Real.sqrt_eq_rpow,← Real.rpow_mul hh.le,
    neg_div,Real.rpow_neg hx.le,show (1:ℝ)/2*(11/5) = 11/10 by norm_num]
  exact inv_anti₀ (by positivity) (Real.rpow_le_rpow hx.le hr (by norm_num))

lemma lcap (ready : NuitGaz.LoopReady (a.clock.hatBeta i)) :
    a.clock.loopCap i * (a.clock.threshold i)^2 ≤ 1 := by
  refine ready.2.2 _ ((a.fits.thetaRange i).2.trans ?_)
  have hj : (1:ℝ) ≤ a.clock.J i := by
    have ha := a.clock.adm i
    exact_mod_cast (by omega : 1 ≤ a.clock.J i)
  exact (inv_anti₀ zero_lt_one hj).trans inv_one.le

lemma cap (hx : 0 < x) (ht : x⁻¹ ≤ a.clock.threshold i)
    (ready : NuitGaz.LoopReady (a.clock.hatBeta i)) :
    a.clock.loopCap i ≤ x^2 := by
  have ih : (0:ℝ) < x⁻¹ := by positivity
  apply le_trans ((le_div_iff₀ (pow_pos (ih.trans_le ht) 2)).mpr (lcap ready))
  rw [one_div]
  refine le_trans (inv_anti₀ (by positivity) (pow_le_pow_left₀ ih.le ht 2)) ?_
  rw [inv_pow,inv_inv]

lemma toll_bound {T : Stage} {β : ℝ}
    (ready : NuitGaz.LoopReady (a.clock.hatBeta i))
    (hb : 0 ≤ β) (hb' : β ≤ 2 * a.clock.hatBeta i) :
    toll T.paths (a.clock.loopCap i) β (a.clock.threshold i) ≤ 4*T.paths + 1 := by
  have hp := T.paths_pos
  have ht : 0 < a.clock.threshold i := (a.budget i).threshold_pos
  have h3 : a.clock.hatBeta i * (a.clock.threshold i)^3 ≤ 1 := ready.1
  have h4 : a.clock.hatBeta i * (a.clock.threshold i)^4 ≤ 1 := ready.2.1
  unfold toll
  rw [abs_of_nonneg hb]
  apply add_le_add _ (lcap ready)
  refine (mul_le_mul_of_nonneg_right hb' (by positivity)).trans ?_
  nlinarith only [mul_le_mul_of_nonneg_left h3 hp.le,mul_le_mul_of_nonneg_left h4 hp.le]

lemma drift {Q : ℝ} (bar : a.clock.bar = x)
    (hv : gasVolume a.S 0 i ≤ x) (close : |Q - a.clock.hatBeta i| ≤ ladderRadius a i i) :
    |Q - x| ≤ (1 + G81.slopeConstant)*Real.log x := by
  have hd : (0:ℝ) < (a.S.denominator i).val := by exact_mod_cast (a.S.denominator i).property
  have hs : a.S.scale i ≤ Real.log x := by
    simpa only [Schedule.scale, Schedule.a, inv_inv] using
      Real.log_le_log hd ((NuitGaz.denVolume a.S i).trans hv)
  have hz : 0 ≤ a.S.scale i := by simpa using shallow_mono a.S (Nat.zero_le i)
  have hp := om81_slope
  change |Q - (a.clock.bar + G81.slopeConstant*a.S.scale i)| ≤ _ at close
  rw [bar,ladderRadius] at close
  obtain ⟨h1,h2⟩ := abs_le.mp close
  apply abs_le.mpr
  constructor <;> nlinarith only [h1,h2,hs,hz,mul_nonneg hp hz,mul_le_mul_of_nonneg_left hs hp]

end Regime
end Disk.Engine
