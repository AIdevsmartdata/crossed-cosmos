import NuitCoupeVariation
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

structure Charges {n : Side} (T : Stage) (Q : Rep G81 n) (B Z q : ℝ) (m : ℕ) (Λ : ℝ) : Prop where
  control : Control T Q (81*B) Z q
  exactLength : m = Cut.length T (81*B)
  room : 4000*(Cut.radius Q.clip Q.p m + 3) < n.val
  coupling : Q.beta ≤ 1.0005*81*B
  bounds : Q.path.Bounds Q.clip T.width T.paths Λ
  price : ∀ k : ℕ, k ≤ 4*81*Fintype.card (Site n) →
    volumeCost S k (((81*B)^3)⁻¹) ≤ B
  atom : ∀ mask : Finset (Site n), mask.card * toll T.paths Λ Q.beta Q.p.threshold ≤ B
  variation : ∀ mask : Finset (Site n), bill Q T.paths m mask (2*((81*B)^3)⁻¹) ≤ 0.1*81*B

namespace Regime
variable {T : Stage} {B Z q : ℝ} {n : Side}
lemma charges (Q : Rep G81 n) (hc : Control T Q (81*B) Z q)
    (hx : 2 ≤ 81*B) (hl : 1 ≤ Real.log (81*B))
    (hn : 100*(Real.log (81*B))^2 ≤ (n.val:ℝ))
    (ht : 41*(extent T + 3) ≤ Real.log (81*B))
    (he : 2000 * (1 + G81.slopeConstant) ≤ Real.log (81*B))
    (hf : 81*(4*81*(Module.finrank ℝ S.Mat:ℝ)*5) ≤ Real.log (81*B))
    (ha : 81*(4*T.paths+1) ≤ Real.log (81*B))
    (hw : 81*rate T ≤ Real.log (81*B)) :
    ∃ m Λ, Charges T Q B Z q m Λ := by
  let x := 81*B
  let m := Cut.length T x
  have hp : 0 < 81*B := by linarith
  have hv := hc.volume
  have hv1 : (1:ℝ) ≤ Fintype.card (Site n) := by
    exact_mod_cast (show 1 ≤ Fintype.card (Site n) from Fintype.card_pos)
  have hc' : Real.log (81*B)^2 ≤ 81*B :=
    (le_mul_of_one_le_left (sq_nonneg _) hv1).trans (hv.trans (by linarith))
  have hb := charge_limit hl hc' he hc.drift
  obtain ⟨Λ,hbnd,htoll⟩ := hc.cap
  have hm : (m:ℝ) ≤ extent T * Real.log (81*B) := by
    have hm' : m ≤ Cut.radius Q.clip Q.p m := by unfold Cut.radius; omega
    exact (Nat.cast_le.mpr hm').trans hc.confined.range
  refine ⟨m,Λ,hc,rfl,size hl ht hn hc.confined.range,?_,hbnd,?_,?_,?_⟩
  · rw [mul_assoc]; exact hb
  · intro k hk
    have hk' : (k : ℝ) ≤ 4*81*(Fintype.card (Site n) : ℝ) := by exact_mod_cast hk
    exact (absorb_price hx (Nat.cast_nonneg _) hl hv hk' hf).trans_eq (by ring)
  · intro mask
    have hcard : (mask.card : ℝ) ≤ Fintype.card (Site n) :=
      Nat.cast_le.mpr (Finset.card_le_univ _)
    have hcost := htoll.trans (le_mul_of_one_le_right
      (by have := T.paths_pos; positivity) hl)
    exact (absorb hp (Nat.cast_nonneg _) hl
      ((mul_le_mul_of_nonneg_right hcard (sq_nonneg _)).trans hv) ha hcost).trans_eq (by ring)
  · intro mask
    exact (bill_small Q m mask hx hl hv hm hc.clip hb hw).trans_eq (by ring)

end Regime
end Disk.Engine
