import NuitHistoireRayon
import NuitGazRayonQuat

/-!
The quaternion sign on each link is precisely the indicator of crossing
the negative horizontal ray of the centred physical coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}
local instance sqray (n : Side) : ∀ i, NeZero (Disk.Wilson.Square n.val i) :=
  sides_pos n.property n.property n.property

lemma long_negative (x : Site n) (d : Fin 4) :
    long x d < 0 ↔ (x (axesPerm d)).val ≤ n.val/4 := by
  have hp : (0 : ℝ) < n.val := by exact_mod_cast n.property
  unfold long
  rw [div_lt_iff₀ hp,zero_mul]
  constructor
  · intro h
    by_contra! hle
    have hh : ((n.val / 4 : ℕ) : ℝ) + 1 ≤ ((x (axesPerm d)).val : ℝ) := by
      exact_mod_cast hle
    linarith
  · intro h
    have hh : ((x (axesPerm d)).val : ℝ) ≤ ((n.val / 4 : ℕ) : ℝ) := by exact_mod_cast h
    linarith

lemma long_positive (x : Site n) (d : Fin 4) :
    0 < long x d ↔ n.val/4 < (x (axesPerm d)).val := by
  have hp : (0 : ℝ) < n.val := by exact_mod_cast n.property
  unfold long
  rw [div_pos_iff_of_pos_right hp]
  constructor
  · intro h
    by_contra! hle
    have hh : ((x (axesPerm d)).val : ℝ) ≤ ((n.val / 4 : ℕ) : ℝ) := by exact_mod_cast hle
    linarith
  · intro h
    have hh : ((n.val / 4 : ℕ) : ℝ) + 1 ≤ ((x (axesPerm d)).val : ℝ) := by exact_mod_cast h
    linarith

lemma ray_formula {n : Side} (hn : 12000 < n.val) {x : Site n}
    (hx : ∀ j : Fin 4, j=0 ∨ j=1 → 0 < (x (axesPerm j)).val ∧ (x (axesPerm j)).val + 2 < n.val)
    (i : Fin 4) : ray (x,i) =
      if long x 0 < 0 ∧ long x 1 < 0 ∧ 0 < long (x+step i) 1 then center 1 else 1 := by
  have hx0 := hx 0 (Or.inl rfl)
  have hx1 := hx 1 (Or.inr rfl)
  have hv : ((index (x,i)).1 0).val = (x (axesPerm 0)).val+1 := by
    rw [index_zero]; exact low_val (x (axesPerm 0)) (by omega)
  have hw : ((index (x,i)).1 1).val = (x (axesPerm 1)).val+1 := by
    rw [index_one]; exact low_val (x (axesPerm 1)) (by omega)
  have hz : (index (x,i)).1 0 ≠ 0 := by
    rw [ne_eq,← ZMod.val_eq_zero,hv]; omega
  have hu : Disk.Wilson.half (midpoint n 0).1 = false :=
    congrArg Prod.fst (pivot_quad hn 0)
  have hp : (midpoint n 0).1.val = n.val/4+1 :=
    ZMod.val_natCast_of_lt (by omega : n.val/4+1 < n.val)
  have hq : (midpoint n 0).2.val = n.val/4+1 :=
    ZMod.val_natCast_of_lt (by omega : n.val/4+1 < n.val)
  have hd : (index (x,i)).2 = 1 ↔ i = axesPerm 1 := axesPerm.symm_apply_eq
  have he : (index (x,i)).1 1 = (midpoint n 0).2 ↔ (x (axesPerm 1)).val = n.val/4 := by
    rw [← (ZMod.val_injective (Disk.Wilson.Square n.val 1)).eq_iff,hw,hq]
    omega
  have hδ : Disk.Wilson.delta ((index (x,i)).1 0) 0 = 0 := if_neg hz
  have hvv : (x (axesPerm 1) + 1).val = (x (axesPerm 1)).val+1 := low_val _ (by omega)
  simp only [long_negative,long_positive]
  unfold ray cross
  by_cases hi : i = axesPerm 1
  · have hj : (index (x,i)).2 ≠ 0 := by rw [hd.mpr hi]; decide
    simp only [Disk.Wilson.outgoing,Disk.Wilson.ray,Disk.Wilson.along,hu,Bool.false_eq_true,
      and_false,if_false,if_neg hj,if_pos (hd.mpr hi),Disk.Wilson.interval,Disk.Wilson.delta,
      he,hv,hp,add_zero]
    rw [hi]
    simp only [Pi.add_apply,step_apply,if_true,hvv]
    split_ifs <;> first | rfl | omega
  · have hj := mt hd.mp hi
    have hs : (x+step i : Site n) (axesPerm 1) = x (axesPerm 1) := by
      simp [step_apply,Ne.symm hi]
    have hh : ¬((x (axesPerm 0)).val ≤ n.val/4 ∧ (x (axesPerm 1)).val ≤ n.val/4 ∧
        n.val/4 < ((x+step i : Site n) (axesPerm 1)).val) := by
      rw [hs]; omega
    rw [if_neg hh]
    simp only [Disk.Wilson.outgoing,Disk.Wilson.along,Disk.Wilson.ray,if_neg hj,hδ,zero_mul,
      ite_self,hu,Bool.false_eq_true,and_false,if_false,add_zero,center_zero]

#print axioms ray_formula
end Disk.Quat.Frame
