import NuitDisqueQuaternion

/-!
Rotation equivariance of the unitary interpolation and exact endpoint
values, including the zero quaternion convention.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
set_option maxHeartbeats 550000

lemma unit_id (u : U) : unit (u : ℍ[ℝ]) = u := by
  apply Subtype.ext
  simpa only [unit_norm,one_smul] using (reconstruct (u : ℍ[ℝ]))

lemma nonzero_unit (u : U) : (u : ℍ[ℝ]) ≠ 0 :=
  norm_ne_zero_iff.mp ((unit_norm u).trans_ne one_ne_zero)

lemma unit_equivariant (u : U) (x : ℍ[ℝ]) :
    unit ((u : ℍ[ℝ]) * x * ((u⁻¹ : U) : ℍ[ℝ])) = u * unit x * u⁻¹ := by
  by_cases hx : x = 0
  · have h : unit 0 = 1 := by rw [unit,dif_pos rfl]
    rw [hx,mul_zero,zero_mul,h,mul_one,mul_inv_cancel]
  rw [unit_mul (mul_ne_zero (nonzero_unit u) hx) (nonzero_unit _),
    unit_mul (nonzero_unit u) hx,unit_id,unit_id]

def interpolate (t : ℝ) (u : U) := unit (1 + t • ((u : ℍ[ℝ]) - 1))

lemma interpolate_zero (u : U) : interpolate 0 u = 1 := by
  rw [interpolate,zero_smul,add_zero]
  exact unit_id 1

lemma interpolate_one (u : U) : interpolate 1 u = u := by
  rw [interpolate,one_smul,add_sub_cancel,unit_id]

lemma interpolate_equivariant (t : ℝ) (h u : U) :
    interpolate t (h*u*h⁻¹) = h * interpolate t u * h⁻¹ := by
  have he : (h : ℍ[ℝ]) * ((h⁻¹ : U) : ℍ[ℝ]) = 1 :=
    congrArg (fun z : U => (z : ℍ[ℝ])) (mul_inv_cancel h)
  unfold interpolate
  rw [← unit_equivariant,mul_add,mul_one,add_mul,mul_smul_comm,
    smul_mul_assoc,mul_sub,mul_one,sub_mul,he]
  rfl

#print axioms interpolate_equivariant
end Disk.Quat
