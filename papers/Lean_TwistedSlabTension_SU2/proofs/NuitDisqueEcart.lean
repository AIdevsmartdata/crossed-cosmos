import NuitDisqueMode

/-!
Comparison at one filling centre, using the zero frequency symbol
on the leading curvature. A Young inequality is applied only to the
row discrepancy. No norm estimate on the leading row is substituted
for the exact zero-frequency identity.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG
set_option maxHeartbeats 850000

variable {G : Gauge} {R : PathData G} {c : Clip}
    {α : Type*} [Fintype α]

lemma norm_nonneg (u : α → PlaqAxes → ℝ) : 0 ≤ norm u := by
  unfold norm
  positivity

lemma young (u v : ℝ) {a : ℝ} (ha : 0 < a) :
    v^2 ≤ (1+a)*u^2 + (1+a⁻¹)*(v-u)^2 := by
  apply (mul_le_mul_iff_right₀ ha).mp
  field_simp
  nlinarith only [sq_nonneg (a*u-(v-u))]

def error (u v : α → PlaqAxes → ℝ) := fun j i => v j i - u j i

lemma norm_young (u v : α → PlaqAxes → ℝ) {a : ℝ} (ha : 0 < a) :
    norm v ≤ (1+a)*norm u + (1+a⁻¹)*norm (error u v) := by
  unfold norm error
  rw [Finset.mul_sum,Finset.mul_sum,← Finset.sum_add_distrib]
  refine Finset.sum_le_sum fun j _ => ?_
  rw [Finset.mul_sum,Finset.mul_sum,← Finset.sum_add_distrib]
  exact Finset.sum_le_sum fun i _ => young _ _ ha

def ideal (R : PathData G) (x : α → PlaqAxes → ℝ) := fun j => row R (x j)

lemma upper (h : R.metric_zero c) (x y : α → PlaqAxes → ℝ)
    {direct d e a : ℝ} (ha : 0 < a) (hd : direct ≤ norm x + d)
    (he : norm (error (ideal R x) y) ≤ e) :
    c.direct * direct + norm y ≤ (1+a)*norm x + c.direct*d + (1+a⁻¹)*e := by
  have hm : c.direct * norm x + norm (ideal R x) = norm x := metric R c h x
  have h₀ := c.quadratic_pos.le
  have h₁ := mul_le_mul_of_nonneg_left hd h₀
  have h₂ := norm_young (ideal R x) y ha
  have h₃ := mul_le_mul_of_nonneg_left he (show 0 ≤ 1+a⁻¹ by positivity)
  have h₄ := mul_nonneg (mul_nonneg ha.le h₀) (norm_nonneg x)
  have h₅ := congrArg (fun t => (1+a)*t) hm
  linarith only [h₁,h₂,h₃,h₄,h₅]

#print axioms upper
end Disk.Mode
