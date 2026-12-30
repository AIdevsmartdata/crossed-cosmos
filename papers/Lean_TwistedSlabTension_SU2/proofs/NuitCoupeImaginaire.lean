import NuitCoupeDiagonale
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open YM YM.Lattice YM.RG YM.Copies YM.Copies.L7 Disk.Collar
open scoped Matrix.Norms.Frobenius Quaternion
set_option maxHeartbeats 1000000
set_option maxRecDepth 8192

lemma radial_error (p : U) :
    ‖(p : ℍ[ℝ]) - 1 - (p : ℍ[ℝ]).im‖ = ‖(p : ℍ[ℝ]) - 1‖^2 / 2 := by
  have he : (p : ℍ[ℝ]) - 1 - (p : ℍ[ℝ]).im = (((p : ℍ[ℝ]).re - 1 : ℝ) : ℍ[ℝ]) := by
    ext <;> simp
  rw [he,Quaternion.norm_coe, Real.norm_eq_abs]
  have h := norm_one p
  have hn := sq_nonneg ‖(p : ℍ[ℝ]) - 1‖
  rw [abs_of_nonpos (by linarith)]
  linarith

lemma imaginary_chord_bound (p q : U) (z : ℍ[ℝ]) {D e : ℝ}
    (hp : ‖(p : ℍ[ℝ]) - 1‖ ≤ D) (hq : ‖(q : ℍ[ℝ]) - 1‖ ≤ D)
    (hu : ‖(p : ℍ[ℝ]).im - z‖ ≤ e) (hv : ‖(q : ℍ[ℝ]).im - z‖ ≤ e) :
    ‖(p : ℍ[ℝ]) - q‖ ≤ 2*e + D^2 := by
  have aux (a : U) (ha : ‖(a : ℍ[ℝ]) - 1‖ ≤ D) (hb : ‖(a : ℍ[ℝ]).im - z‖ ≤ e) :
      ‖(a : ℍ[ℝ]) - (1+z)‖ ≤ D^2/2 + e := by
    rw [← sub_sub]
    refine (norm_sub_le_norm_sub_add_norm_sub _ (a : ℍ[ℝ]).im _).trans (add_le_add ?_ hb)
    rw [radial_error]
    exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) ha _) (by norm_num)
  refine (norm_sub_le_norm_sub_add_norm_sub _ (1+z) _).trans ?_
  rw [norm_sub_rev (1+z)]
  exact (add_le_add (aux p hp hu) (aux q hq hv)).trans_eq (by ring)
#print axioms imaginary_chord_bound
end Disk.Quat
