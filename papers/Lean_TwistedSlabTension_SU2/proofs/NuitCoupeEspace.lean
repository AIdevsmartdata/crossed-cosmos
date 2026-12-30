import NuitCoupeControle
import NuitDisquePerturbation
import NuitDisqueVoisinage
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

open Disk.Collar
namespace Regime
variable {T : Stage} {x V L a w : ℝ} {n : Side}

lemma absorb (hx : 0 < x) (hV : 0 ≤ V) (hl : 1 ≤ L)
    (hv : V * L^2 ≤ x/4) (ha : 81*a ≤ L) (hw : w ≤ a*L) :
    V*w ≤ x/81 := by
  have hL : 0 < L := by linarith
  have he : 81*w ≤ L^2 := by nlinarith only [hw,mul_le_mul_of_nonneg_right ha hL.le]
  linarith only [mul_le_mul_of_nonneg_left he hV,hv,hx]

lemma absorb_price {k t : ℕ} (hx : 2 ≤ x) (hV : 0 ≤ V) (hl : 1 ≤ Real.log x)
    (hv : V * (Real.log x)^2 ≤ x/4)
    (hk : (k : ℝ) ≤ 4*81*V) (ht : 81*(4*81*(t:ℝ)*5) ≤ Real.log x) :
    (k:ℝ)*t * Real.log (4/(x^3)⁻¹) ≤ x/81 := by
  have hp : 0 < x := by linarith
  have he : Real.log (4/(x^3)⁻¹) ≤ 5 * Real.log x := by
    rw [div_inv_eq_mul,Real.log_mul (by norm_num) (by positivity),Real.log_pow]
    have hi := Real.log_le_log (by norm_num : (0:ℝ)<4) (show (4:ℝ) ≤ x^2 by nlinarith)
    rw [Real.log_pow] at hi
    push_cast at *
    linarith only [hi]
  refine le_trans (mul_le_mul_of_nonneg_left he (by positivity : 0 ≤ (k:ℝ)*t)) ?_
  refine le_trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_right hk (Nat.cast_nonneg t)) (by linarith : 0 ≤ 5*Real.log x)) ?_
  apply le_trans _ (absorb hp hV hl hv ht le_rfl)
  exact le_of_eq (by ring)

lemma size {r : ℕ} (hl : 1 ≤ L) (ht : 41*(a+3) ≤ L)
    (hs : 100*L^2 ≤ (n.val:ℝ)) (hr : (r:ℝ) ≤ a*L) :
    4000*(r+3) < n.val := by
  have hL : 0 < L := by linarith
  have hc : 4000*((r:ℝ)+3) < (n.val:ℝ) := by
    nlinarith only [mul_le_mul_of_nonneg_right ht hL.le,hl,hr,hs,sq_pos_of_pos hL]
  exact_mod_cast hc

lemma charge_limit {β : ℝ} (hl : 1 ≤ L) (hs : L^2 ≤ x)
    (he : 2000 * (1 + G81.slopeConstant) ≤ L)
    (hq : |β - x| ≤ (1 + G81.slopeConstant) * L) :
    β ≤ 1.0005 * x := by
  have hL : 0 ≤ L := by linarith
  nlinarith only [mul_le_mul_of_nonneg_right he hL, (abs_le.mp hq).2, hs]

end Regime
end Disk.Engine
