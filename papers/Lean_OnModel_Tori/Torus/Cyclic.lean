import Mathlib

/-!
Cyclic distance in `ZMod L`: `cyc a` is the absolute value of the representative of `a` of
smallest absolute value.
-/

namespace OAI

noncomputable section
namespace ClassicalON.Torus
variable {L : ℕ}

def cyc (a : ZMod L) : ℤ := |a.valMinAbs|

theorem cyc_nonneg (a : ZMod L) : 0 ≤ cyc a := abs_nonneg _

@[simp] theorem cyc_zero : cyc (0 : ZMod L) = 0 := by simp [cyc]

theorem cyc_neg (a : ZMod L) : cyc (-a) = cyc a := by
  unfold cyc
  rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs, ZMod.natAbs_valMinAbs_neg]

theorem cyc_sub_comm (a b : ZMod L) : cyc (a - b) = cyc (b - a) := by
  rw [← cyc_neg, neg_sub]

/-- Any integer representative bounds the cyclic size. -/
theorem cyc_le [NeZero L] (a : ZMod L) (m : ℤ) (h : (m : ZMod L) = a) : cyc a ≤ |m| := by
  unfold cyc
  rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs]
  exact_mod_cast ZMod.natAbs_min_of_le_div_two L a.valMinAbs m
    (by rw [ZMod.coe_valMinAbs, h]) (ZMod.natAbs_valMinAbs_le a)

theorem cyc_add [NeZero L] (a b : ZMod L) : cyc (a + b) ≤ cyc a + cyc b :=
  (cyc_le (a + b) (a.valMinAbs + b.valMinAbs) (by simp)).trans
    (abs_add_le _ _)

theorem cyc_one [NeZero L] : cyc (1 : ZMod L) ≤ 1 := by
  simpa using cyc_le (1 : ZMod L) 1 (by simp)

/-- Far from the cut, adding one to the class adds one to the representative. -/
theorem valMinAbs_add_one [NeZero L] (a : ZMod L) (R : ℤ) (h : cyc a ≤ R) (hR : 2*R + 2 ≤ L) :
    (a + 1).valMinAbs = a.valMinAbs + 1 := by
  have ha := abs_le.mp h
  rw [ZMod.valMinAbs_spec]
  refine ⟨by simp, ?_, ?_⟩ <;> omega

end ClassicalON.Torus

end

end OAI
