import NuitDisqueCosinus

/-!
The twisted unit imaginary quaternion and its two short derivatives.
Vector norms and dot products use the three real coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real
set_option maxHeartbeats 1300000
set_option maxRecDepth 3400

abbrev V := Fin 3 → ℝ
def dot (u v : V) := u 0 * v 0 + u 1 * v 1 + u 2 * v 2
def sq (u : V) := dot u u
def cross (u v : V) : V :=
  ![u 1*v 2 - u 2*v 1, u 2*v 0 - u 0*v 2, u 0*v 1 - u 1*v 0]
def swap (u : V) : V := ![u 1,u 0,u 2]
def raw (x y : ℝ) : V := ![cs y, cs x, sn x * sn y]
def dr (x y : ℝ) : V := ![0,-sn x,cs x*sn y]
def den (x y : ℝ) := 1 + c x * c y
def q (x y : ℝ) : V := fun i => raw x y i / √(den x y)
def d₁ (x y : ℝ) : V := fun i =>
  π * (dr x y i - (dot (dr x y) (raw x y) / den x y) * raw x y i) / √(den x y)
def d₂ (x y : ℝ) : V := swap (d₁ y x)

lemma sq_nonnegative (u : V) : 0 ≤ sq u := by
  unfold sq dot
  nlinarith only [sq_nonneg (u 0),sq_nonneg (u 1),sq_nonneg (u 2)]

lemma cross_sq (u v : V) : sq (cross u v) = sq u * sq v - dot u v ^ 2 := by
  simp [sq,dot,cross]
  ring

lemma swap_sq (u : V) : sq (swap u) = sq u := by simp [sq,dot,swap]; ring

lemma den_pos (x y : ℝ) : 0 < den x y := by
  unfold den c
  positivity

lemma raw_sq (x y : ℝ) : sq (raw x y) = den x y := by
  simp [sq,dot,raw,den,c]
  linear_combination sn y ^ 2 * (trig x) + (1 - cs x ^ 2) * (trig y)

lemma dr_sq (x y : ℝ) : sq (dr x y) = 1 - c x * c y := by
  simp [sq,dot,dr,c]
  linear_combination trig x + cs x ^ 2 * (trig y)

lemma dr_dot (x y : ℝ) : dot (dr x y) (raw x y) = -sn x * cs x * c y := by
  simp [dot,raw,dr,c]
  linear_combination sn x * cs x * (trig y)

lemma q_sq (x y : ℝ) : sq (q x y) = 1 := by
  have hp := den_pos x y
  calc
    _ = sq (raw x y) / (√(den x y))^2 := by unfold sq dot q; ring
    _ = 1 := by rw [Real.sq_sqrt hp.le,raw_sq,div_self hp.ne']

lemma q_swap (x y : ℝ) : q x y = swap (q y x) := by
  ext i
  fin_cases i <;> simp [q,swap,raw,den,mul_comm]

lemma q_period₁ (x y : ℝ) :
    q (x+1) y = ![q x y 0,-q x y 1,-q x y 2] := by
  ext i
  fin_cases i <;> simp [q,raw,den,c,cs,sn,mul_add,cos_add_pi,sin_add_pi] <;> ring

lemma q_period₂ (x y : ℝ) :
    q x (y+1) = ![-q x y 0,q x y 1,-q x y 2] := by
  ext i
  fin_cases i <;> simp [q,raw,den,c,cs,sn,mul_add,cos_add_pi,sin_add_pi] <;> ring

lemma raw_deriv (x y : ℝ) (i : Fin 3) :
    HasDerivAt (fun t => raw t y i) (π * dr x y i) x := by
  fin_cases i <;> simp [raw,dr]
  · exact hasDerivAt_const _ _
  · convert! cs_deriv x using 1
    ring
  · convert! (sn_deriv x).mul_const (sn y) using 1
    ring

lemma den_deriv (x y : ℝ) :
    HasDerivAt (fun t => den t y) (2 * π * dot (dr x y) (raw x y)) x := by
  rw [dr_dot]
  convert! (((cs_deriv x).pow 2).mul_const (c y)).const_add 1 using 1
  norm_num
  ring

lemma deriv₁ (x y : ℝ) : HasDerivAt (fun t => q t y) (d₁ x y) x := by
  have hp := den_pos x y
  have hq := Real.sqrt_pos.mpr hp
  refine hasDerivAt_pi.mpr fun i => ?_
  convert! (raw_deriv x y i).div ((den_deriv x y).sqrt hp.ne') hq.ne' using 1
  unfold d₁
  field_simp
  ring_nf
  rw [Real.sq_sqrt hp.le]
  ring

lemma deriv₂ (x y : ℝ) : HasDerivAt (fun t => q x t) (d₂ x y) y := by
  have h := fun j => hasDerivAt_pi.mp (deriv₁ y x) j
  refine hasDerivAt_pi.mpr fun i => ?_
  simp_rw [q_swap x]
  fin_cases i
  · exact h 1
  · exact h 0
  · exact h 2

#print axioms deriv₁
#print axioms deriv₂
end Disk.Axis
