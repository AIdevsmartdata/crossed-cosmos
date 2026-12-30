import NuitGazRayonQuat

/-!
Covariances of the signed defect under changes of site frame
and under multiplication by a flat local ray.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
variable {n : Side} {x : Site n} {i j : Fin 4}

def twist (g : Site n → U) (X : Field n) : Field n :=
  fun e => g e.1 * X e * (g (e.1 + step e.2))⁻¹

def marked (X : Field n) : Field n := fun e => ray e * X e

lemma twist_inverse (g : Site n → U) (X : Field n) : twist g⁻¹ (twist g X) = X := by
  funext e
  simp [twist,mul_assoc]

lemma twist_mark (g : Site n → U) (X : Field n) :
    twist g (marked X) = marked (twist g X) := by
  funext e
  rw [twist,marked,marked,twist,← mul_assoc,← ray_comm]
  simp only [mul_assoc]

lemma pair_twist (g : Site n → U) (X : Field n) (x : Site n) (i j : Fin 4) :
    pair (twist g X) x i j = g x * pair X x i j * (g (x+step i+step j))⁻¹ := by
  simp [pair,twist,mul_assoc]

lemma defect_twist (g : Site n → U) (X : Field n) (x : Site n) (i j : Fin 4) :
    defect (twist g X) x i j = defect X x i j := by
  have he (a b : U) : ((a*b:U) : ℍ[ℝ]) = (a:ℍ[ℝ]) * (b:ℍ[ℝ]) := rfl
  rw [defect,defect,pair_twist,pair_twist,add_right_comm x (step j)]
  simp only [he]
  split
  · rw [← add_mul,← mul_add,norm_mul,norm_mul,unit_norm,unit_norm,one_mul,mul_one]
  · rw [← sub_mul,← mul_sub,norm_mul,norm_mul,unit_norm,unit_norm,one_mul,mul_one]

lemma pair_marked (X : Field n) (x : Site n) (i j : Fin 4) :
    pair (marked X) x i j = (ray (x,i) * ray (x+step i,j)) * pair X x i j := by
  rw [pair,pair,marked,marked,mul_assoc (ray (x,i)),← mul_assoc (X (x,i)),← ray_comm]
  simp only [mul_assoc]

lemma defect_marked (X : Field n) (h :
      ray (x,i) * ray (x+step i,j) = ray (x,j) * ray (x+step j,i)) :
    defect (marked X) x i j = defect X x i j := by
  have he (a b : U) : ((a*b:U) : ℍ[ℝ]) = (a:ℍ[ℝ]) * (b:ℍ[ℝ]) := rfl
  rw [defect,defect,pair_marked,pair_marked,h]
  split
  · rw [he,he _ (pair X x j i),← mul_add,norm_mul,unit_norm,one_mul]
  · rw [he,he _ (pair X x j i),← mul_sub,norm_mul,unit_norm,one_mul]

#print axioms defect_twist
#print axioms defect_marked
end Disk.Quat.Frame
