import NuitGazDeuxPas
import NuitGazCouronne

/-!
A tested face of the unmarked interpolation costs only a constant
times the original face bound. The square of the frame error is
absorbed using n²δ ≤ 1.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open scoped Classical
set_option maxHeartbeats 650000
variable {n : Side} {x : Site n} {i j : Fin 4} {δ : ℝ} {Y : Field n}

def between (Y : Field n) : Field n :=
  fun e => cut (weight e.1) (Y e) (vac e)

def Close (Y : Field n) (δ : ℝ) :=
  ∀ e ∈ interior n, ‖(Y e : ℍ[ℝ]) - (vac e : ℍ[ℝ])‖ ≤ 1000*(n.val:ℝ)*δ

lemma pair_between (hx : x ∈ body n) (hi : x+step i ∈ body n) (hij : x+step i+step j ∈ body n)
    (hy : Close Y δ) (h : (n.val:ℝ)^2*δ ≤ 1) (hδ : 0 ≤ δ) :
    ‖(pair (between Y) x i j : ℍ[ℝ]) - chord (weight x) (pair Y x i j) (pair vac x i j)‖ ≤
      7000000*δ := by
  have hw := cut_mul (weight_nonneg x) (weight_le x) (weight_nonneg (x+step i))
    (weight_le (x+step i)) (weight_step hx i) (hy (x,i) ⟨hx,hi⟩)
    (hy (x+step i,j) ⟨hi,hij⟩)
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have he : 4000/(n.val:ℝ)*(1000*n.val*δ) = 4000000*δ := by field_simp; ring
  exact hw.trans (by rw [he]; nlinarith only [mul_le_mul_of_nonneg_right h hδ])

lemma signed_dist {a b c d : ℍ[ℝ]} {E : ℝ}
    (h₁ : ‖a-c‖ ≤ E) (h₂ : ‖b-d‖ ≤ E) (h₃ : ‖c-d‖ ≤ δ) :
    ‖a-b‖ ≤ 2*E + δ := by
  rw [norm_sub_rev] at h₂
  refine (norm_sub_le_norm_sub_add_norm_sub _ c _).trans ?_
  have he := (norm_sub_le_norm_sub_add_norm_sub c d b).trans (add_le_add h₃ h₂)
  linarith only [he,h₁]

lemma defect_between (hy : Close Y δ) (h : (n.val:ℝ)^2*δ ≤ 1) (hδ : 0 ≤ δ)
    (hs : Small Y δ) : Small (between Y) (14000001*δ) := by
  rintro ⟨x,⟨⟨i,j⟩,hij⟩⟩ hf
  have ht := hs _ hf
  change defect Y x i j ≤ δ at ht
  change defect (between Y) x i j ≤ _
  obtain ⟨_,hx,hi,hj,hij'⟩ := Finset.mem_filter.mp hf
  change x+step i+step j ∈ body n at hij'
  have ha := pair_between hx hi hij' hy h hδ
  rw [add_right_comm] at hij'
  have hb := pair_between hx hj hij' hy h hδ
  have hw := weight_le x
  rw [defect] at ht ⊢
  split
  next hk =>
    rw [if_pos hk] at ht
    rw [← sub_neg_eq_add]
    refine (signed_dist ha (b:=-((pair (between Y) x j i : ℍ[ℝ])))
      (d:=-chord (weight x) (pair Y x j i) (pair vac x j i))
      (by rw [neg_sub_neg,norm_sub_rev]; exact hb) (δ:=δ) ?_).trans (by linarith)
    rw [sub_neg_eq_add,chord,chord,add_add_add_comm,← smul_add,← smul_add,vac_anti _ _ _ hk,
      neg_add_cancel,smul_zero,add_zero,norm_smul,Real.norm_eq_abs,abs_of_nonneg (weight_nonneg x)]
    exact (mul_le_of_le_one_left (norm_nonneg _) hw).trans ht
  next hk =>
    rw [if_neg hk] at ht
    refine (signed_dist ha hb (δ:=δ) ?_).trans (by linarith)
    rw [vac_comm _ _ _ hij hk,chord,chord,add_sub_add_right_eq_sub,← smul_sub,
      norm_smul,Real.norm_eq_abs,abs_of_nonneg (weight_nonneg x)]
    exact (mul_le_of_le_one_left (norm_nonneg _) hw).trans ht

#print axioms defect_between
end Disk.Quat.Frame
