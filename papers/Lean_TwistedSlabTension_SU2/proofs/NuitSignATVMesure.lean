import NuitSignADatesPas
import NuitSignBFlip

/-! Weighted L¹ errors and their quadratic estimate for the two
multipliers (1 ± u)/2. No atomlessness at the zeros is required. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.TV
open MeasureTheory Markov Detect MassGap.SlabTransferAdjoint
open scoped InnerProductSpace
set_option maxHeartbeats 1100000
set_option maxRecDepth 8192

variable {X : Type} [MeasurableSpace X] {ν : Measure X}
  (u : Observable X) (ψ : Lp ℝ 2 ν)

def fee (y : Bool) (z : Lp ℝ 2 ν) :=
  ⟪modulus ψ,pick (u.act ν) y (modulus z)⟫_ℝ

def coin (y : Bool) (x : X) := (1 + val y * u.val x)/2

lemma coin_pos (y : Bool) (x : X) : 0 ≤ coin u y x := by
  have hw : |val y * u.val x| ≤ 1 := by rw [abs_mul,abs_val,one_mul]; exact u.bound x
  unfold coin
  linarith only [(abs_le.mp hw).1]

lemma pick_ae (y : Bool) (z : Lp ℝ 2 ν) :
    ∀ᵐ x ∂ν, pick (u.act ν) y z x = coin u y x * z x := by
  let A := u.act ν
  unfold pick
  filter_upwards [Lp.coeFn_smul (1/2:ℝ) (z + val y • A z),
    Lp.coeFn_add z (val y • A z),Lp.coeFn_smul (val y) (A z),u.act_ae z]
    with x h1 h2 h3 h4
  change ((1/2:ℝ) • (z + val y • A z)) x = _
  rw [h1,Pi.smul_apply,h2,Pi.add_apply,h3,Pi.smul_apply,smul_eq_mul,smul_eq_mul]
  change A z x = _ at h4
  rw [h4,coin]
  ring

lemma pick_abs (y : Bool) (z : Lp ℝ 2 ν) :
    modulus (pick (u.act ν) y z) = pick (u.act ν) y (modulus z) := by
  apply Lp.ext
  filter_upwards [pick_ae u y z, pick_ae u y (modulus z),modulus_ae z,
    modulus_ae (pick (u.act ν) y z)] with x he hf hg hh
  rw [hh,he,hf,hg,abs_mul,abs_of_nonneg (coin_pos u y x)]

lemma inner_le {z w : Lp ℝ 2 ν} (h : ∀ᵐ x ∂ν, z x ≤ w x) :
    ⟪modulus ψ,z⟫_ℝ ≤ ⟪modulus ψ,w⟫_ℝ := by
  rw [real_inner_Lp,real_inner_Lp]
  refine integral_mono_ae ((Lp.memLp _).integrable_mul (Lp.memLp _))
    ((Lp.memLp _).integrable_mul (Lp.memLp _)) ?_
  filter_upwards [h,modulus_ae ψ] with x hx hy
  rw [hy]
  exact mul_le_mul_of_nonneg_left hx (abs_nonneg _)

lemma fee_bound (x : Bool) (z : Lp ℝ 2 ν) :
    |⟪ψ,pick (u.act ν) x z⟫_ℝ| ≤ fee u ψ x z := by
  rw [fee,← pick_abs,real_inner_Lp,real_inner_Lp]
  refine abs_integral_le_integral_abs.trans_eq ?_
  refine integral_congr_ae ?_
  filter_upwards [modulus_ae ψ,modulus_ae (pick (u.act ν) x z)] with y h1 h2
  rw [h1,h2,abs_mul]

lemma fee_zero (x : Bool) : fee u ψ x 0 = 0 := by
  have hz : modulus (0 : Lp ℝ 2 ν) = 0 := norm_eq_zero.mp (by rw [modulus_norm,norm_zero])
  simp [fee,hz,pick]

lemma fee_tri (y : Bool) (z w : Lp ℝ 2 ν) :
    fee u ψ y (z+w) ≤ fee u ψ y z + fee u ψ y w := by
  simp only [fee,← inner_add_right]
  apply inner_le
  filter_upwards [pick_ae u y (modulus (z+w)),pick_ae u y (modulus z),
    pick_ae u y (modulus w),modulus_ae (z+w),modulus_ae z,modulus_ae w,
    Lp.coeFn_add z w,Lp.coeFn_add (pick (u.act ν) y (modulus z))
      (pick (u.act ν) y (modulus w))] with x h₁ h₂ h₃ h₄ h₅ h₆ h₇ h₈
  rw [h₁,h₈,Pi.add_apply,h₂,h₃,h₄,h₅,h₆,h₇,Pi.add_apply,← mul_add]
  exact mul_le_mul_of_nonneg_left (abs_add_le _ _) (coin_pos u y x)

lemma fee_scale (y : Bool) (c : ℝ) (z : Lp ℝ 2 ν) :
    fee u ψ y (c • z) = |c| * fee u ψ y z := by
  have he : modulus (c • z) = |c| • modulus z := by
    apply Lp.ext
    filter_upwards [modulus_ae (c • z),Lp.coeFn_smul c z,
      Lp.coeFn_smul |c| (modulus z),modulus_ae z] with x h1 h2 h3 h4
    rw [h1,h2,h3,Pi.smul_apply,Pi.smul_apply,smul_eq_mul,smul_eq_mul,h4,abs_mul]
  rw [fee,fee,he,← real_inner_smul_right]
  congr 1
  simp only [pick,map_smul]
  module

private lemma quad_pos (y : Bool) (z : Lp ℝ 2 ν) :
    0 ≤ ⟪z,pick (u.act ν) y z⟫_ℝ := by
  rw [real_inner_Lp]
  refine integral_nonneg_of_ae ?_
  filter_upwards [pick_ae u y z] with x hx
  rw [hx,mul_left_comm,← sq]
  exact mul_nonneg (coin_pos u y x) (sq_nonneg _)

private lemma quad_abs (y : Bool) (z : Lp ℝ 2 ν) :
    ⟪modulus z,pick (u.act ν) y (modulus z)⟫_ℝ = ⟪z,pick (u.act ν) y z⟫_ℝ := by
  rw [real_inner_Lp,real_inner_Lp]
  apply integral_congr_ae
  filter_upwards [pick_ae u y (modulus z),pick_ae u y z,modulus_ae z] with x h1 h2 h3
  rw [h1,h2,h3,mul_left_comm,← sq,sq_abs,mul_left_comm (z x),sq]

private lemma cross (y : Bool) (z w : Lp ℝ 2 ν) :
    ⟪z,pick (u.act ν) y w⟫_ℝ = ⟪w,pick (u.act ν) y z⟫_ℝ := by
  simp only [pick,real_inner_smul_right,inner_add_right]
  rw [real_inner_comm z w, u.flip z w]

private lemma young (y : Bool) (z : Lp ℝ 2 ν) (m : ℝ) :
    2*m*fee u ψ y z ≤ m^2 * ⟪ψ,pick (u.act ν) y ψ⟫_ℝ + ⟪z,pick (u.act ν) y z⟫_ℝ := by
  have h := quad_pos u y (modulus z - m • modulus ψ)
  have he : pick (u.act ν) y (modulus z - m • modulus ψ) =
      pick (u.act ν) y (modulus z) - m • pick (u.act ν) y (modulus ψ) := by
    simp only [pick,map_sub,map_smul]
    module
  rw [he,inner_sub_left,inner_sub_right,real_inner_smul_right,real_inner_smul_left,
    inner_sub_right,real_inner_smul_right,cross u y (modulus z) (modulus ψ),
    quad_abs,quad_abs] at h
  unfold fee
  linarith only [h]

theorem fee_sq (hψ : ‖ψ‖ = 1) (z : Bool → Lp ℝ 2 ν) :
    (∑ y, fee u ψ y (z y))^2 ≤ ∑ y, ⟪z y,pick (u.act ν) y (z y)⟫_ℝ := by
  let m := ∑ y, fee u ψ y (z y)
  have h := Finset.sum_le_sum (s:=Finset.univ) fun y _ => young u ψ y (z y) m
  rw [← Finset.mul_sum,Finset.sum_add_distrib,← Finset.mul_sum,← inner_sum,sum_pick,
    real_inner_self_eq_norm_sq,hψ,one_pow,mul_one] at h
  change 2*m*m ≤ m^2 + _ at h
  change m^2 ≤ _
  linarith only [h]

#print axioms fee_sq
end Tension.Telegraph.TV
