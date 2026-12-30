import NuitDisqueTrajectoire

/-!
The four deterministic regions used to read the disk. In each long
direction the protected margin at level j is 18 times the stage index
plus a fixed offset. This pays for the actual 9-radius patch at the
next step, including the cost of changing the stage by one.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ}

def margin (H : YM.RG.History G81) (j : ℕ) : ℕ :=
  18 * (H.levels.clock.J (j+1) + 4)

theorem margin_paid (H : YM.RG.History G81) (j : ℕ) :
    9 * (H.levels.clock.op j 0).patch.radius + margin H (j+1) ≤
      (H.levels.clock.op j 0).patch.L.val * margin H j := by
  let L := (H.levels.clock.op j 0).patch.L.val
  let d := H.levels.clock.J (j+1)
  have hl : 3 ≤ L := (H.levels.clock.op j 0).patch.coarse
  have hn : H.levels.clock.J (j+1+1) ≤ d+1 := H.levels.fits.stepSlow (j+1)
  change 9 * ((d + 3) * L) + 18 * (H.levels.clock.J (j+1+1) + 4) ≤
    L * (18 * (d+4))
  nlinarith [Nat.mul_le_mul_right d hl]

def sideSign (b : Bool) (x : ℤ) := if b then -x else x

def band (b : Bool) (n m : ℕ) (x : ℤ) : Prop :=
  (m : ℤ) < sideSign b x ∧ 2 * (sideSign b x + m) < (n : ℤ)

lemma band_step {n m n' m' L r : ℕ} (hL : 0 < L)
    (hs : n' = n * L) (hp : r + m' ≤ L * m) {b : Bool} {z x : ℤ}
    (hx : band b n m x) (hz : -(r : ℤ) ≤ z ∧ z ≤ (r : ℤ)) :
    band b n' m' (z + (L : ℤ)*x) := by
  have he : (n' : ℤ) = (n : ℤ) * L := by exact_mod_cast hs
  have ha : (r : ℤ) + m' ≤ (L : ℤ)*m := by exact_mod_cast hp
  have hl : (0 : ℤ) < L := by exact_mod_cast hL
  have hh := mul_lt_mul_of_pos_left hx.1 hl
  have ht := mul_lt_mul_of_pos_left hx.2 hl
  cases b <;> simp only [band, sideSign, Bool.false_eq_true,if_false,if_true] at hh ht ⊢ <;>
    constructor <;> nlinarith

lemma band_centers {b : Bool} {n m : ℕ} {x : ℤ} (h : band b n m x) :
    -(n : ℤ) < 2*x ∧ 2*x ≤ n := by
  cases b <;> simp [band,sideSign] at h <;> omega

lemma val_of_band {n : Side} (y : Site n) {m : ℕ} (d : Axis)
    (h : band false n.val m (Lattice.lift y d)) :
    0 < (y d).val ∧ 2*(y d).val < n.val := by
  simp only [band,sideSign,Bool.false_eq_true,if_false] at h
  have hz : (Lattice.lift y d).toNat < n.val := by omega
  have he : ((Lattice.lift y d).toNat : Per n) = y d := by
    rw [← Int.cast_natCast,Int.toNat_of_nonneg (by omega)]
    exact ZMod.coe_valMinAbs _
  have hv : (y d).val = (Lattice.lift y d).toNat := by
    exact (congrArg ZMod.val he.symm).trans (ZMod.val_natCast_of_lt hz)
  omega

#print axioms margin_paid
#print axioms band_step
#print axioms val_of_band
end Disk.Engine.Chain
