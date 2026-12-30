import Mathlib

/-!
Unit quaternion projection. A sharp product-of-radii bound allows
the two two-link transports of a face to be normalized only after
taking their difference.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion Classical
set_option maxHeartbeats 650000

abbrev U := unitary ℍ[ℝ]

lemma unit_norm (p : U) : ‖(p : ℍ[ℝ])‖ = 1 := by
  have he := (Unitary.mem_iff.mp p.property).1
  rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self] at he
  have hp := Quaternion.coe_injective (he.trans Quaternion.coe_one.symm)
  nlinarith only [hp,norm_nonneg (p : ℍ[ℝ])]

lemma unit_mem {p : ℍ[ℝ]} (hp : ‖p‖ = 1) : p ∈ unitary ℍ[ℝ] := by
  refine Unitary.mem_iff.mpr ⟨?_,?_⟩
  · rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self,hp]; norm_num
  · rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self,hp]; norm_num

def unit (p : ℍ[ℝ]) : U :=
  if h : p = 0 then 1 else ⟨‖p‖⁻¹ • p, unit_mem (by
    rw [norm_smul,norm_inv,norm_norm,inv_mul_cancel₀ (norm_ne_zero_iff.mpr h)])⟩

lemma unit_formula {p : ℍ[ℝ]} (hp : p ≠ 0) : (unit p : ℍ[ℝ]) = ‖p‖⁻¹ • p :=
  by rw [unit,dif_neg hp]

lemma reconstruct (p : ℍ[ℝ]) : ‖p‖ • (unit p : ℍ[ℝ]) = p := by
  by_cases hp : p = 0
  · simp [hp]
  · rw [unit_formula hp,smul_smul,mul_inv_cancel₀ (norm_ne_zero_iff.mpr hp),one_smul]

lemma norm_diff (p : ℍ[ℝ]) : ‖(unit p : ℍ[ℝ]) - p‖ = |‖p‖-1| := by
  have he : (unit p : ℍ[ℝ]) - p = (1-‖p‖) • (unit p : ℍ[ℝ]) := by
    rw [sub_smul,one_smul,reconstruct]
  rw [he,norm_smul,unit_norm,Real.norm_eq_abs,mul_one,abs_sub_comm]

lemma unit_mul {p q : ℍ[ℝ]} (hp : p ≠ 0) (hq : q ≠ 0) :
    unit (p*q) = unit p * unit q := by
  apply Subtype.ext
  change (unit (p*q) : ℍ[ℝ]) = (unit p : ℍ[ℝ]) * (unit q : ℍ[ℝ])
  rw [unit_formula (mul_ne_zero hp hq),unit_formula hp,unit_formula hq,
    norm_mul,mul_inv,smul_mul_assoc,mul_smul_comm,smul_smul]

lemma norm_decomp (p : ℍ[ℝ]) : ‖p‖^2 = p.re^2 + p.imI^2 + p.imJ^2 + p.imK^2 := by
  rw [sq,← Quaternion.normSq_eq_norm_mul_self,Quaternion.normSq_def']

lemma radial (a b : ℝ) (p q : U) :
    ‖a • (p : ℍ[ℝ]) - b • (q : ℍ[ℝ])‖^2 =
      (a-b)^2 + (a*b) * ‖(p : ℍ[ℝ]) - (q : ℍ[ℝ])‖^2 := by
  have hp := norm_decomp (p : ℍ[ℝ])
  have hq := norm_decomp (q : ℍ[ℝ])
  rw [unit_norm] at hp hq
  rw [norm_decomp,norm_decomp]
  simp
  linear_combination -(a^2-a*b)*hp - (b^2-a*b)*hq

lemma projected (p q : ℍ[ℝ]) :
    ‖p‖ * ‖q‖ * ‖(unit p : ℍ[ℝ]) - (unit q : ℍ[ℝ])‖^2 ≤ ‖p-q‖^2 := by
  have he := radial ‖p‖ ‖q‖ (unit p) (unit q)
  rw [reconstruct,reconstruct] at he
  exact he.symm ▸ le_add_of_nonneg_left (sq_nonneg _)

lemma unit_lipschitz {p q : ℍ[ℝ]} {r : ℝ} (hr : 0 ≤ r) (hp : r ≤ ‖p‖) (hq : r ≤ ‖q‖) :
    r * ‖(unit p : ℍ[ℝ]) - (unit q : ℍ[ℝ])‖ ≤ ‖p-q‖ := by
  apply le_of_pow_le_pow_left₀ two_ne_zero (norm_nonneg _)
  rw [mul_pow,sq r]
  exact (mul_le_mul_of_nonneg_right (mul_le_mul hp hq hr (norm_nonneg _))
    (sq_nonneg _)).trans (projected p q)

#print axioms unit_lipschitz
end Disk.Quat
