import NuitGazSpin
import NuitGazTransport

/-!
The lifted physical sign exactly cancels the obstruction at the
intersection of the two short seams.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side} {x : Site n} {i j : Fin 4} {r : ℕ}

def phase (b : Site n) (z : Cover) (i : Fin 4) := (build b false).mark z i

lemma mark_curvature (b : Site n) (z : Cover) (i j : Fin 4) (hij : i < j) :
    phase b z i + phase b (z+step i) j + phase b (z+step j) i + phase b z j =
      if kink (here b z) i j then 1 else 0 := by
  have hk (d : Fin 4) :
      point (here b z) (axesPerm.symm d) = 0 ↔ (here b z) d = -1 := by
    rw [← ZMod.val_eq_zero]
    unfold point index
    rw [Carre.toSite_coordinate,Equiv.apply_symm_apply,ZMod.val_eq_zero]
    exact eq_neg_iff_add_eq_zero.symm
  have hp := kap_perm false (axesPerm.symm i) (axesPerm.symm j)
  rw [Equiv.apply_symm_apply,Equiv.apply_symm_apply] at hp
  have he : kap false i j = true ↔ i = 0 ∧ j = 1 := by
    simp [kap,show ¬(i=1 ∧ j=0) by omega]
  unfold phase
  rw [Lift.curvature _ _ _ _ hij,Disk.Wilson.seam,← hp]
  simp only [hk,he,kink,and_assoc]
  split_ifs <;> rfl

lemma center_balance (a b : Disk.Wilson.Bit) (p q : U) :
    dist (center a * p) (center b * q) =
      ‖((center (a+b) * p : U) : ℍ[ℝ]) - (q:ℍ[ℝ])‖ := by
  rw [← ldist (center b),← mul_assoc,← mul_assoc,← center_mul,← center_mul,
    Disk.Wilson.bit_twice,center_zero,one_mul,add_comm b,distance]

lemma center_pair (a b : Disk.Wilson.Bit) (p q : U) :
    center a * p * (center b * q) = center (a+b) * (p*q) := by
  rw [center_mul,mul_assoc (center a),← mul_assoc p,← center_comm b p]
  simp only [mul_assoc]

def lifted (b : Site n) (X : Field n) : Links ℤ U :=
  fun e => center (phase b e.1 e.2) * X (here b e.1,e.2)

lemma lifted_gap (b : Site n) (X : Field n) (z : Cover) (i j : Fin 4) (hij : i < j) :
    dist (lifted b X (z,i) * lifted b X (z+step i,j))
      (lifted b X (z,j) * lifted b X (z+step j,i)) = defect X (here b z) i j := by
  simp only [lifted,here_step,center_pair]
  rw [center_balance,add_comm (phase b z j),← add_assoc,mark_curvature _ _ _ _ hij,defect]
  split
  · rw [mul_coe,center_one,neg_one_mul,show ∀ a b : ℍ[ℝ], -a - b = -(a+b) by intros; abel,norm_neg]
    rfl
  · rw [center_zero,one_mul]
    rfl

lemma vac_defect (x : Site n) (i j : Fin 4) (hij : i < j) : defect vac x i j = 0 := by
  rw [defect]
  split
  next h => rw [vac_anti x i j h,neg_add_cancel,norm_zero]
  next h => rw [vac_comm x i j hij h,sub_self,norm_zero]

lemma flat (b : Site n) (p : Face ℤ) : faceValue (lifted b vac) p = 1 := by
  obtain ⟨z,⟨⟨i,j⟩,hij⟩⟩ := p
  have he := dist_eq_zero.mp ((lifted_gap b vac z i j hij).trans (vac_defect _ _ _ hij))
  rw [faceValue,face_eq,mul_inv_eq_one,mul_inv_eq_iff_eq_mul]
  exact he

lemma here_at (b x : Site n) : here b (Lattice.lift (x-b)) = x := by
  rw [here,wrap_lift,sub_add_cancel]

lemma signed_gap (b : Site n) (X : Field n) (hr : 2*(r+1) < n.val)
    (hx : x ∈ Disk.Cut.box b r) (hij : i < j) :
    dist (pair (signed b X) x i j) (pair (signed b X) x j i) = defect X x i j := by
  have hh := lifted_gap b X (Lattice.lift (x-b)) i j hij
  simp only [lifted,here_step,here_at] at hh
  simp only [pair,signed,spin,Disk.Engine.Window.next_lift hr hx]
  exact hh

#print axioms flat
#print axioms signed_gap
end Disk.Quat.Frame
