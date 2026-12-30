import NuitAireDQuat

set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies
open scoped Matrix Quaternion
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

theorem rot_one : rot 1 1 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rot,basis,comp,quat_one]

lemma rot_apply (x y : S.El) (a : ℍ[ℝ]) :
    rot x y *ᵥ comp a = comp (quat x * a * star (quat y)) := by
  funext i
  fin_cases i <;> simp [rot,Matrix.mulVec,dotProduct,Fin.sum_univ_four,basis,comp] <;> ring

theorem rot_mul (x y u v : S.El) : rot (x*u) (y*v) = rot x y * rot u v := by
  ext i j
  have he := congrFun (rot_apply x y (quat u * basis j * star (quat v))) i
  rw [Matrix.mul_apply]
  change comp (quat (x*u) * basis j * star (quat (y*v))) i = _
  rw [quat_mul,quat_mul,star_mul]
  simpa only [Matrix.mulVec,dotProduct,rot,Matrix.of_apply,mul_assoc] using he.symm

theorem rot_inv (u v : S.El) : (rot u v)ᵀ = rot u⁻¹ v⁻¹ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rot,basis,comp,quat_inv] <;> ring

theorem rot_trace (u v : S.El) : (rot u v).trace = 4 * half u * half v := by
  simp [Matrix.trace, Fin.sum_univ_four, rot,basis,comp,half_quat]
  ring

lemma vec_dot (a b : ℍ[ℝ]) :
    ∑ i, comp b i * comp a i = (a * star b).re := by
  simp [comp,Fin.sum_univ_four]
  ring

theorem rot_vec (u v b c : S.El) :
    ∑ i, ∑ j, vec b i * rot u v i j * vec c j = half (u*c*v⁻¹*b⁻¹) := by
  simp_rw [mul_assoc, ← Finset.mul_sum]
  change ∑ i, comp (quat b) i * (rot u v *ᵥ comp (quat c)) i = _
  rw [rot_apply,vec_dot,half_quat,quat_mul,quat_mul,quat_mul,quat_inv,quat_inv]
  simp only [mul_assoc]

#print axioms rot_mul
#print axioms rot_inv
#print axioms rot_trace
#print axioms rot_vec
end Area.Wilson
