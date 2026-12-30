import NuitGazRayonQuat

/-!
Quadratic error in the radial projection of a chord of two unit
quaternions. The radial bound is also valid at the origin.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
variable {n : Side} {p q : U} {t s m : ℝ}

def chord (t : ℝ) (p q : U) : ℍ[ℝ] := t • (p:ℍ[ℝ]) + (1-t) • (q:ℍ[ℝ])
def cut (t : ℝ) (p q : U) : U := unit (chord t p q)

lemma project_self (p : U) : unit (p:ℍ[ℝ]) = p := by
  apply Subtype.ext
  have hn : (p:ℍ[ℝ]) ≠ 0 := norm_ne_zero_iff.mp (by rw [unit_norm]; exact one_ne_zero)
  exact (unit_formula hn).trans (by rw [unit_norm,inv_one,one_smul])

lemma cut_zero (p q : U) : cut 0 p q = q := by simp [cut,chord,project_self]
lemma cut_one (p q : U) : cut 1 p q = p := by simp [cut,chord,project_self]

lemma chord_norm (p q : U) (t : ℝ) :
    ‖chord t p q‖^2 = 1 - t*(1-t)*‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖^2 := by
  have he := radial t (-(1-t)) p q
  rw [neg_smul,sub_neg_eq_add] at he
  rw [chord,he]
  ring

lemma chord_bound (p q : U) (ht : 0 ≤ t) (hu : t ≤ 1) : ‖chord t p q‖ ≤ 1 := by
  have he := chord_norm p q t
  have h : 0 ≤ t*(1-t)*‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖^2 :=
    mul_nonneg (mul_nonneg ht (sub_nonneg.mpr hu)) (sq_nonneg _)
  nlinarith only [he,h]

lemma cut_error (ht : 0 ≤ t) (hu : t ≤ 1) (hm : ‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖ ≤ m) :
    ‖(cut t p q : ℍ[ℝ]) - chord t p q‖ ≤ m^2 := by
  have he := chord_norm p q t
  have hb := chord_bound p q ht hu
  have hs := pow_le_pow_left₀ (norm_nonneg _) hm 2
  have hw : t*(1-t) ≤ 1 := by nlinarith only [hu,sq_nonneg t]
  have hc := mul_le_of_le_one_left (sq_nonneg ‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖) hw
  rw [cut,norm_diff,abs_of_nonpos (sub_nonpos.mpr hb)]
  nlinarith only [he,hb,hc,hs,mul_nonneg (norm_nonneg (chord t p q)) (sub_nonneg.mpr hb)]

lemma chord_step (p q : U) (s t : ℝ) :
    ‖chord s p q - chord t p q‖ = |s-t| * ‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖ := by
  have he : chord s p q - chord t p q = (s-t) • ((p:ℍ[ℝ]) - (q:ℍ[ℝ])) := by
    unfold chord
    rw [add_sub_add_comm,← sub_smul,← sub_smul,show 1-s-(1-t) = -(s-t) by ring,neg_smul,smul_sub]
    abel
  rw [he,norm_smul,Real.norm_eq_abs]

#print axioms cut_error
end Disk.Quat.Frame
