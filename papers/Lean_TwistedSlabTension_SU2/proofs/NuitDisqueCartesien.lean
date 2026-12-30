import NuitDisqueTenseur

/-!
The six squared Cartesian tensor components agree with the polar
density, divided by its radial volume factor. Coordinates 0 and 1
are short. The remaining two variables are Cartesian in the disk.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open scoped Quaternion
open Disk.Axis Sample
set_option maxHeartbeats 850000

def six (f d c s r : ℝ) (u v w : V) :=
  let p := r⁻¹ • imag (angular u)
  let a := imag v
  let b := imag w
  ‖tensor f 0 0 a b‖^2 +
  (‖tensor f 0 (d*c) a ((-s) • p)‖^2 + ‖tensor f 0 (d*s) a (c • p)‖^2) +
  (‖tensor f 0 (d*c) b ((-s) • p)‖^2 + ‖tensor f 0 (d*s) b (c • p)‖^2) +
  ‖tensor f (d*c) (d*s) ((-s) • p) (c • p)‖^2

lemma six_eq (f d c s r t : ℝ) (h : c^2+s^2 = 1) (hr : 0 < r)
    (u v w : V) : six f d c s r u (spin t u v) (spin t u w) =
    polar u v w r t f d / r := by
  unfold six polar
  dsimp only
  rw [short_sq,mixed_sq _ _ _ _ _ h,mixed_sq _ _ _ _ _ h,radial_sq _ _ _ _ h,
    norm_smul,mul_pow,imag_sq,Real.norm_eq_abs,sq_abs]
  field_simp
  ring

def A (r d : ℝ) := d^2 / (4*r^2)
def B (r a d : ℝ) := d^2 + (a^2-a)^2 / r^2
def D (a : ℝ) := 4 * (a^2-a)^2

def Cartesian (r a d k g h : ℝ) := A r d + B r a d * k * g + D a * k^2 * h

lemma polar_eq_cartesian (r t a d x y : ℝ) (hr : 0 < r) :
    density r t a d x y / r =
      Cartesian r a d (sn t^2) (speed x y) (area x y) := by
  rw [density_eq]
  unfold radialCoeff speedCoeff areaCoeff Cartesian A B D
  field_simp
  ring

lemma six_tensor (r t a d x y c s : ℝ) (h : c^2+s^2 = 1) (hr : 0 < r) :
    six a d c s r (q x y) (spin t (q x y) (d₁ x y)) (spin t (q x y) (d₂ x y)) =
    Cartesian r a d (sn t^2) (speed x y) (area x y) :=
  (six_eq _ _ _ _ _ _ h hr _ _ _).trans (polar_eq_cartesian r t a d x y hr)

lemma rotation_four (r a d c s g h : ℝ) (hs : c^2+s^2=1) :
    Cartesian r a d ((1-c)/2) g h + Cartesian r a d ((1-s)/2) g h +
    Cartesian r a d ((1+c)/2) g h + Cartesian r a d ((1+s)/2) g h =
      4 * (A r d + B r a d * g /2 + D a * (3*h/8)) := by
  unfold Cartesian
  linear_combination D a * h / 2 * hs

#print axioms six_tensor
#print axioms rotation_four
end Disk.Quat
