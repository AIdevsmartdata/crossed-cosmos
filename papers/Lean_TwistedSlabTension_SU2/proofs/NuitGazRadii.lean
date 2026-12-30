import NuitGazCouronne

/-!
Separation margins between the support of the polar field, the
interpolation annulus, and the unchanged boundary collar.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
variable {n : Side} {x : Site n} {i j : Fin 4}

lemma rho_sq (x : Site n) : rho x ^ 2 = long x 0 ^ 2 + long x 1 ^ 2 :=
  Real.sq_sqrt (by positivity)
lemma rho_pos (x : Site n) : 0 ≤ rho x := Real.sqrt_nonneg _

lemma rho_step (hn : 12000 < n.val) (hx : x ∈ body n) (i : Fin 4) :
    |rho (x+step i) - rho x| ≤ 0.00025 := by
  let y := x + step i
  have hn' : 12000 < (n.val:ℝ) := by exact_mod_cast hn
  have h (d : Fin 4) (hd : d = 0 ∨ d = 1) : |long y d - long x d| ≤ 0.000125 :=
    (long_step hx _ hd _).trans ((div_le_iff₀ (by linarith only [hn'])).mpr (by linarith only [hn']))
  have hw (z : Site n) (d : Fin 4) (hd : d = 0 ∨ d = 1) : |long z d| ≤ rho z := by
    refine le_trans ?_ (radius_le z)
    rcases hd with rfl|rfl
    · exact le_max_left _ _
    · exact le_max_right _ _
  have aux (d : Fin 4) (hd : d = 0 ∨ d = 1) :
      |long y d ^ 2 - long x d ^ 2| ≤ 0.000125 * (rho y + rho x) := by
    rw [sq_sub_sq,abs_mul]
    exact mul_le_mul ((abs_add_le _ _).trans (add_le_add (hw y d hd) (hw x d hd)))
      (h d hd) (abs_nonneg _) (add_nonneg (rho_pos _) (rho_pos _)) |>.trans
      (by rw [mul_comm])
  have he : |rho y^2 - rho x^2| ≤ 0.00025*(rho y + rho x) := by
    rw [rho_sq,rho_sq,add_sub_add_comm]
    refine (abs_add_le _ _).trans ?_
    linarith only [aux 0 (Or.inl rfl),aux 1 (Or.inr rfl)]
  by_cases hh : rho y + rho x = 0
  · have hh₁ := rho_pos y
    have hh₂ := rho_pos x
    change |rho y - rho x| ≤ _
    rw [abs_le]
    constructor <;> linarith
  have hp := lt_of_le_of_ne (add_nonneg (rho_pos y) (rho_pos x)) (Ne.symm hh)
  rw [sq_sub_sq,abs_mul,abs_of_pos hp] at he
  exact (mul_le_mul_iff_right₀ hp).mp (by rwa [mul_comm 0.00025] at he)

lemma small_core (hn : 12000 < n.val) (h : radius x < 0.24875) : x ∈ core n := by
  intro d hd
  have ht : |long x d| < 0.24875 := by
    rcases hd with rfl|rfl
    · exact (le_max_left _ _).trans_lt h
    · exact (le_max_right _ _).trans_lt h
  have hn' : (12000:ℝ) < n.val := by exact_mod_cast hn
  have hp : (0:ℝ) < n.val := by linarith
  have hm : (n.val:ℝ)-3 ≤ 4*((n.val/4:ℕ):ℝ) := by
    rw [sub_le_iff_le_add]
    exact_mod_cast (show n.val ≤ 4*(n.val/4) + 3 by omega)
  have hu : 4*((n.val/4:ℕ):ℝ) ≤ n.val := by
    exact_mod_cast (show 4*(n.val/4) ≤ n.val by omega)
  rw [long,abs_lt,lt_div_iff₀ hp,div_lt_iff₀ hp] at ht
  exact_mod_cast (show 4*(n.val:ℝ) < 4000*((x (axesPerm d)).val:ℝ) ∧
    4000*((x (axesPerm d)).val:ℝ) < 1996*n.val by constructor <;> linarith)

#print axioms rho_step
#print axioms small_core
end Disk.Quat.Frame
