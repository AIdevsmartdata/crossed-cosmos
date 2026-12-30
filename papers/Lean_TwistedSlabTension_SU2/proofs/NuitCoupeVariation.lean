import NuitCoupeEspace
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

def rate (T : Stage) : ℝ :=
  4 * (Fintype.card PlaqAxes : ℝ) * (8*T.clip.direct + 4*T.paths^2*extent T)

lemma bill_small (Q : Rep G81 n) (m : ℕ) (mask : Finset (Site n))
    (hx : 2 ≤ x) (hl : 1 ≤ Real.log x)
    (hv : (Fintype.card (Site n):ℝ) * (Real.log x)^2 ≤ x/4)
    (hm : (m:ℝ) ≤ extent T * Real.log x)
    (hc : Q.clip = T.clip) (hb : Q.beta ≤ 1.0005*x)
    (ht : 81 * rate T ≤ Real.log x) :
    bill Q T.paths m mask (2*(x^3)⁻¹) ≤ 0.1*x := by
  have hp : 0 < x := by linarith
  have hd := T.clip.quadratic_pos
  have he : 8*T.clip.direct + 4*T.paths^2*m ≤
      (8*T.clip.direct + 4*T.paths^2 * extent T) * Real.log x := by
    rw [add_mul,mul_assoc (4*T.paths^2)]
    exact add_le_add (le_mul_of_one_le_right (by positivity) hl)
      (mul_le_mul_of_nonneg_left hm (by positivity))
  let p : ℝ := Fintype.card PlaqAxes
  let z := 8*T.clip.direct+4*T.paths^2*m
  have hz : 0 ≤ z := by unfold z; positivity
  have hP : 0 ≤ p := Nat.cast_nonneg _
  have hov : Q.beta*p*(z*(2*(x^3)⁻¹)) ≤ rate T * Real.log x := by
    have hh : Q.beta ≤ 2*x^3 := by
      have hh1 : 1 ≤ x^2 := by nlinarith
      nlinarith only [hb,mul_le_mul_of_nonneg_left hh1 hp.le,hp]
    refine le_trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hh hP) (by positivity : 0 ≤ z*(2*(x^3)⁻¹))) ?_
    have eq : 2*x^3*p*(z*(2*(x^3)⁻¹)) = 4*p*z := by field_simp; ring
    rw [eq]
    unfold rate
    rw [mul_assoc (4*(Fintype.card PlaqAxes:ℝ))]
    exact mul_le_mul_of_nonneg_left he (by positivity)
  have hc' : (mask.card : ℝ) ≤ Fintype.card (Site n) :=
    Nat.cast_le.mpr (Finset.card_le_univ _)
  have hv' := (mul_le_mul_of_nonneg_right hc' (sq_nonneg _)).trans hv
  unfold bill
  rw [hc,mul_assoc (mask.card:ℝ) Q.beta, mul_assoc (mask.card:ℝ)]
  exact (absorb hp (Nat.cast_nonneg _) hl hv' ht hov).trans (by linarith)

end Regime
end Disk.Engine
