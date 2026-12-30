import NuitSignBAction

/-! The sign at zero is zero. This preserves oddness at every point
and the identity for the matrix element, even if a nodal set has positive measure. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory
open MassGap.SlabTransferAdjoint

def phase (a : ℝ) : ℝ := a / |a|

lemma phase_neg (a : ℝ) : phase (-a) = -phase a := by
  rw [phase,phase,abs_neg,neg_div]

lemma phase_bound (a : ℝ) : |phase a| ≤ 1 := by
  by_cases h : a = 0
  · simp [phase,h]
  rw [phase,abs_div,abs_abs,div_self (abs_ne_zero.mpr h)]

lemma phase_mul (a : ℝ) : phase a * a = |a| := by
  by_cases h : a = 0
  · simp [h]
  rw [phase,div_mul_eq_mul_div,div_eq_iff (abs_ne_zero.mpr h),← sq,← sq,sq_abs]

variable {X : Type} [MeasurableSpace X] {μ : Measure X}

def signal {f g : X → ℝ} (hf : Measurable f) (hg : Measurable g) : Observable X where
  val x := phase (f x * g x)
  meas := (hf.mul hg).div (hf.mul hg).abs
  bound _ := phase_bound _

lemma matrix_element {u : Observable X} {φ ψ : Lp ℝ 2 μ}
    (hu : ∀ᵐ x ∂μ, u.val x = phase (φ x * ψ x)) :
    inner ℝ φ (u.act μ ψ) = inner ℝ (modulus φ) (modulus ψ) := by
  rw [real_inner_Lp,real_inner_Lp]
  apply integral_congr_ae
  filter_upwards [hu, u.act_ae ψ, modulus_ae φ, modulus_ae ψ] with x hx hx' hφ hψ
  rw [hx',hx,hφ,hψ,mul_left_comm,phase_mul,abs_mul]

lemma dominates {u : Observable X} {φ ψ : Lp ℝ 2 μ}
    (hu : ∀ᵐ x ∂μ, u.val x = phase (φ x * ψ x)) :
    |inner ℝ (modulus φ) ψ| ≤ inner ℝ φ (u.act μ ψ) := by
  rw [matrix_element hu,real_inner_Lp,real_inner_Lp]
  refine abs_integral_le_integral_abs.trans (le_of_eq ?_)
  apply integral_congr_ae
  filter_upwards [modulus_ae φ,modulus_ae ψ] with x hx hy
  rw [hx,hy,abs_mul,abs_abs]

#print axioms matrix_element
#print axioms dominates
end Tension.Detect
