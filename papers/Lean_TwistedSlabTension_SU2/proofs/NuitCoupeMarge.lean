import NuitCoupeCharges
import NuitCoupeHaute
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

variable {n : Side} {Q : Rep G81 n} {T : Stage} {B Z q Λ K : ℝ} {m : ℕ}

lemma Charges.margin (g : Charges T Q B Z q m Λ)
    (hx : 4 ≤ 81*B) (hl : 1 ≤ Real.log (81*B))
    (h : K+1 ≤ (n.val:ℝ)^2 * Q.p.threshold) :
    K / (n.val:ℝ)^2 + 8*((81*B)^3)⁻¹ ≤ Q.p.threshold := by
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hn' : 1 ≤ (n.val:ℝ) := by exact_mod_cast (show 1 ≤ n.val from n.property)
  have he := g.control.volume
  rw [site_card,Nat.cast_pow] at he
  have hv : (n.val:ℝ)^2 ≤ 81*B := calc
    _ ≤ (n.val:ℝ)^4 := pow_le_pow_right₀ hn' (by decide)
    _ ≤ (n.val:ℝ)^4 * Real.log (81*B)^2 :=
      le_mul_of_one_le_right (by positivity) (one_le_pow₀ hl)
    _ ≤ _ := he.trans (by linarith)
  have hh : 8*(n.val:ℝ)^2 ≤ (81*B)^3 := by
    have := mul_le_mul_of_nonneg_right (show (8:ℝ) ≤ (81*B)^2 by nlinarith only [hx])
      (by linarith only [hx] : 0 ≤ 81*B)
    linarith only [this,hv]
  have hi : 8*((81*B)^3)⁻¹ ≤ 1/(n.val:ℝ)^2 := by
    rw [← div_eq_mul_inv]
    have hpos : 0 < 81*B := by linarith
    exact (div_le_div_iff₀ (by positivity) (by positivity)).mpr (by rwa [one_mul])
  calc
    _ ≤ K/(n.val:ℝ)^2 + 1/(n.val:ℝ)^2 := add_le_add le_rfl hi
    _ = (K+1)/(n.val:ℝ)^2 := (add_div ..).symm
    _ ≤ _ := (div_le_iff₀ (by positivity)).mpr (by rwa [mul_comm Q.p.threshold])

lemma period_four {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {M C : ℝ} {k d b h : ℕ} {H : History G81} {E : GasEngine H.levels H}
    (pf : Profile81 θ M C k d (81*B) b h H E) :
    4 ∣ (H.S.side h 0).val := by
  have hper : (H.S.period 0).val = b := pf.2.2.2.2.2.1.period
  rw [Schedule.side, PNat.mul_coe, hper]
  exact dvd_mul_of_dvd_left pf.1 _

#print axioms Charges.margin
end Disk.Engine
