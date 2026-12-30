import NuitGazPartage
import NuitGazCarres

/-!
For fixed boundary links the Wilson energy is a sum of two terms.
Evaluation on diagonal fields assigns half of the boundary energy
to each side without any extra choice of normalization.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
set_option maxHeartbeats 2400000
variable {G : Gauge} {n : Side} (i : Axis) (t : Per n)

lemma first_half (z x y : Config G n) (e : Bond n) (h : ¬neg i t e) :
    joint i t z x y e = joint i t z x x e := by
  by_cases hp : pos i t e
  · rw [joint_pos i t z x y hp,joint_pos i t z x x hp]
  · have hw : wall i t e := ⟨hp,h⟩
    rw [joint_wall i t z x y hw,joint_wall i t z x x hw]

lemma last_half (z x y : Config G n) (e : Bond n) (h : ¬pos i t e) :
    joint i t z x y e = joint i t z y y e := by
  by_cases hn : neg i t e
  · rw [joint_neg i t z x y hn,joint_neg i t z y y hn]
  · have hw : wall i t e := ⟨h,hn⟩
    rw [joint_wall i t z x y hw,joint_wall i t z y y hw]

lemma half_energy (hn : 2 ∣ n.val) (z x y : Config G n) :
    energy (joint i t z x y) + energy (joint i t z x y) =
      energy (joint i t z x x) + energy (joint i t z y y) := by
  have he : energy (joint i t z y x) = energy (joint i t z x y) := by
    rw [← joint_reflect i t z x y hn]
    exact energy_pull _ _ _
  conv_lhs => rhs; rw [← he]
  unfold energy
  rw [← Finset.sum_add_distrib,← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun f _ => ?_
  rcases one_side i t hn f with h|h
  · rw [same_face f (h.mono (first_half i t z x y)),same_face f (h.mono (first_half i t z y x))]
  · rw [same_face f (h.mono (last_half i t z x y)),same_face f (h.mono (last_half i t z y x)),
      add_comm]

def factor (β : ℝ) (z x : Config G n) : ℝ :=
  Real.exp ((-β / 2) * energy (joint i t z x x))

lemma bare_joint (hn : 2 ∣ n.val) (β : ℝ) (z x y : Config G n) :
    bare β (joint i t z x y) = factor i t β z x * factor i t β z y := by
  rw [bare,factor,factor,← Real.exp_add]
  congr 1
  linear_combination (-β/2) * half_energy i t hn z x y

#print axioms bare_joint
end Disk.Engine.Planes
