import NuitDisqueCosinus

/-!
A one-sided polynomial approximation suffices for the Dirichlet cost
of the twisted axis. Its error has a nonnegative factorization, so no
numerical integration or change of variables is needed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real
set_option maxHeartbeats 1300000
set_option maxRecDepth 3400

def ratio (x y : ℝ) := (1-y^2*x) / (1+x*y)^2
def bound (x y : ℝ) := (1-y^2*x) * (1-(44/27)*(x*y)+(28/27)*(x*y)^2)

lemma ratio_le {x y : ℝ} (hx : x ∈ Icc (0:ℝ) 1) (hy : y ∈ Icc (0:ℝ) 1) :
    ratio x y ≤ bound x y := by
  have hn := hx.1
  have hm := hy.1
  have ha : 0 ≤ 1 - y^2*x := sub_nonneg.mpr (mul_le_one₀
    (pow_le_one₀ hm hy.2) hn hx.2)
  unfold ratio bound
  rw [div_le_iff₀ (by positivity)]
  have he : 0 ≤ (1-y^2*x) * (x*y) * (x*y-1/2)^2 * (40 + 28*x*y) / 27 := by
    positivity
  linarith only [he]

lemma bound_symm (x y : ℝ) :
    bound x y + bound y x = polynomial 2 (-88/27*y-y^2)
      (56/27*y^2+44/27*y^3-y) (44/27*y^2-28/27*y^4) (-28/27*y^3) x := by
  unfold polynomial bound
  ring

def sumCost (y : ℝ) := ∫ x in (0:ℝ)..1, bound (c x) (c y) + bound (c y) (c x)

lemma sumCost_eq (y : ℝ) :
    sumCost y = polynomial 2 (-88/27/2-3/8)
      (-1/2+56/27*3/8+44/27*5/16)
      (44/27*3/8-28/27*35/128) (-28/27*5/16) (c y) := by
  unfold sumCost
  simp_rw [bound_symm]
  rw [quadrature]
  unfold polynomial
  ring

lemma bound_int : π^2 * (∫ y in (0:ℝ)..1, sumCost y) < 13.4 := by
  simp_rw [sumCost_eq]
  rw [quadrature]
  have hp := pow_le_pow_left₀ pi_pos.le pi_lt_d4.le 2
  norm_num
  linarith only [hp]

#print axioms bound_int
end Disk.Axis
