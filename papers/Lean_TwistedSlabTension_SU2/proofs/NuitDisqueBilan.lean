import NuitDisqueMouvement
import NuitHistoireBords
import NuitCoupePhysique

/-!
The multiplicity of the free links is at most four times the number
of sites in each copy. The room estimate for a local cut also gives
the required clearance for the row masks.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut Patch81
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000

variable {n : Side} {u Z q B Λ : ℝ} {Q : Rep G81 n} {m : ℕ} {T : Stage}

lemma Patch81.links_bound (n : Side) :
    Fintype.card (Patch81.I n) ≤ 4*81*Fintype.card (Site n) := by
  have he : Fintype.card (Patch81.Slot n) ≤ Fintype.card (Bond n) :=
    Fintype.card_le_of_injective Subtype.val Subtype.val_injective
  rw [Fintype.card_prod,card_Om_nat]
  refine (Nat.mul_le_mul_right _ he).trans_eq ?_
  rw [show Fintype.card (Bond n) = Fintype.card (Site n) * 4 by
    rw [Fintype.card_prod]; rfl]
  ring

lemma Charges.cost (h : Charges T Q B Z q m Λ) (hb : 1 ≤ 81*B) :
    Cost Q m B ((81*B)^3)⁻¹ T.width T.paths Λ where
  Bpos := by linarith
  rad := by have hp : 0 < 81*B := by linarith
            exact inv_pos.mpr (pow_pos hp _)
  short := inv_le_one_of_one_le₀ (one_le_pow₀ hb)
  price := h.price _ (links_bound n)
  beta := h.control.beta
  coupling := h.coupling
  bounds := h.bounds
  atom := h.atom _
  variation := h.variation _
  room := fun _ hx _ hd => center_near hx hd (by have := h.room; omega)

#print axioms Charges.cost
end Disk.Engine
