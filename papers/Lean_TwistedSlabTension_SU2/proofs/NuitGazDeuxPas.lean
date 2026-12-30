import NuitGazInterpole

/-!
Comparison between a product of two normalized interpolated edges
and interpolation of their product. Quadratic remainders only.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion
set_option maxHeartbeats 650000
variable {p q r u : U} {t s m D : ℝ}

lemma chord_mul (ht : 0 ≤ t) (hu : t ≤ 1) (hm : ‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖ ≤ m)
    (hn : ‖(r:ℍ[ℝ]) - (u:ℍ[ℝ])‖ ≤ m) :
    ‖chord t p q * chord t r u - chord t (p*r) (q*u)‖ ≤ m^2 := by
  have he : chord t p q * chord t r u - chord t (p*r) (q*u) =
      -(t*(1-t)) • (((p:ℍ[ℝ]) - (q:ℍ[ℝ])) * ((r:ℍ[ℝ]) - (u:ℍ[ℝ]))) := by
    change chord t p q * chord t r u -
      (t • ((p:ℍ[ℝ])*(r:ℍ[ℝ])) + (1-t) • ((q:ℍ[ℝ])*(u:ℍ[ℝ]))) = _
    simp only [chord,mul_add,add_mul,mul_sub,sub_mul,mul_smul_comm,smul_mul_assoc,
      smul_smul,smul_add,smul_sub]
    module
  rw [he,norm_smul,norm_neg,Real.norm_eq_abs,abs_of_nonneg (mul_nonneg ht
    (sub_nonneg.mpr hu)),norm_mul]
  have hw : t*(1-t) ≤ 1 := by nlinarith only [hu,sq_nonneg t]
  refine (mul_le_of_le_one_left (mul_nonneg (norm_nonneg _) (norm_nonneg _)) hw).trans ?_
  rw [sq]
  exact mul_le_mul hm hn (norm_nonneg _) ((norm_nonneg _).trans hm)

lemma cut_mul (ht : 0 ≤ t) (hu : t ≤ 1) (hs : 0 ≤ s) (hv : s ≤ 1) (hd : |s-t| ≤ D)
    (hm : ‖(p:ℍ[ℝ]) - (q:ℍ[ℝ])‖ ≤ m) (hn : ‖(r:ℍ[ℝ]) - (u:ℍ[ℝ])‖ ≤ m) :
    ‖((cut t p q * cut s r u : U) : ℍ[ℝ]) - chord t (p*r) (q*u)‖ ≤ 3*m^2 + D*m := by
  let a := chord t p q
  let b := chord t r u
  let c := (cut t p q : ℍ[ℝ])
  let d := (cut s r u : ℍ[ℝ])
  let w := chord t (p*r) (q*u)
  have he : ‖d - b‖ ≤ m^2 + D*m := by
    refine (norm_sub_le_norm_sub_add_norm_sub _ (chord s r u) _).trans
      (add_le_add (cut_error hs hv hn) ?_)
    unfold b
    rw [chord_step]
    exact mul_le_mul hd hn (norm_nonneg _) ((abs_nonneg _).trans hd)
  have h₁ : ‖(c-a)*d‖ ≤ m^2 := by
    rw [norm_mul,show ‖d‖ = 1 from unit_norm _,mul_one]
    exact cut_error ht hu hm
  have h₂ : ‖a*(d-b)‖ ≤ m^2 + D*m := by
    rw [norm_mul]
    exact (mul_le_of_le_one_left (norm_nonneg _) (chord_bound p q ht hu)).trans he
  change ‖c*d - w‖ ≤ _
  rw [show c*d-w = (c-a)*d + a*(d-b) + (a*b-w) by noncomm_ring]
  refine (norm_add_le _ _).trans ((add_le_add ((norm_add_le _ _).trans (add_le_add h₁ h₂))
    (chord_mul ht hu hm hn)).trans ?_)
  linarith

#print axioms cut_mul
end Disk.Quat.Frame
