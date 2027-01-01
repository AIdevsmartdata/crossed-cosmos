import Mathlib

/-!
A sector label is a magnetic bit and an electric bit. The other cuts
are indexed by the same opposite-plane pairs, so each change of time
acts by a symplectic Walsh transform on two coordinates.
-/

noncomputable section
namespace Neutral.Walsh

abbrev K := Bool × Bool
def o : K := (false, false)
abbrev Block := K → K → ℝ
abbrev Table := K → K → K → ℝ

def chi (u x : K) : ℝ :=
  if (u.1 && x.2) == (u.2 && x.1) then 1 else -1

def H (f : K → ℝ) (u : K) : ℝ := (∑ x, chi u x * f x) / 2

def rot (f : Block) (u v : K) : ℝ :=
  (∑ x, ∑ y, chi u x * chi v y * f x y) / 4

def Positive (f : Block) : Prop := ∀ u v, 0 ≤ rot f u v

structure Good (A : Table) : Prop where
  nonneg : ∀ x y z, 0 ≤ A x y z
  vac : A o o o = 1
  p1 : ∀ x, Positive (A x)
  p2 : ∀ y, Positive (fun x z => A x y z)
  p3 : ∀ z, Positive (fun x y => A x y z)
  v1 : rot (A o) o o = 1
  v2 : rot (fun x z => A x o z) o o = 1
  v3 : rot (fun x y => A x y o) o o = 1
  i1 : ∀ x, ∃ n : ℤ, A x o o = (n:ℝ)
  i2 : ∀ y, ∃ n : ℤ, A o y o = (n:ℝ)
  i3 : ∀ z, ∃ n : ℤ, A o o z = (n:ℝ)

theorem chi_zero (x : K) : chi o x = 1 := by simp [chi, o]

theorem chi_sign (u x : K) : chi u x = 1 ∨ chi u x = -1 := by
  unfold chi
  split <;> simp

theorem block_zero (f : Block) : rot f o o = (∑ x, ∑ y, f x y) / 4 := by
  simp only [rot, chi_zero, one_mul]

theorem H_involutive (f : K → ℝ) (x : K) : H (H f) x = f x := by
  rcases x with ⟨x₁, x₂⟩
  cases x₁ <;> cases x₂ <;>
    simp [H, chi, K, Fintype.sum_prod_type, Fintype.sum_bool] <;> ring

theorem H_smul (c : ℝ) (f : K → ℝ) (u : K) :
    H (fun x => c * f x) u = c * H f u := by
  unfold H
  rw [← mul_div_assoc, Finset.mul_sum]
  congr 1
  exact Finset.sum_congr rfl fun x _ => by ring

theorem rot_H (f : Block) (u v : K) :
    rot f u v = H (fun x => H (f x) v) u := by
  simp only [rot, H, ← mul_div_assoc, ← Finset.sum_div, Finset.mul_sum, mul_assoc]
  ring

theorem rot_prod (c : ℝ) (f g : K → ℝ) (u v : K) :
    rot (fun x y => c * f x * g y) u v = c * H f u * H g v := by
  calc
    _ = H (fun x => (c * H g v) * f x) u := by
      rw [rot_H]
      congr 1
      funext x
      rw [H_smul]
      ring
    _ = _ := by rw [H_smul]; ring

theorem rot_H_rev (f : Block) (u v : K) :
    rot f u v = H (fun y => H (fun x => f x y) u) v := by
  rw [← rot_H (fun y x => f x y)]
  unfold rot
  rw [Finset.sum_comm]
  congr 1
  exact Finset.sum_congr rfl fun y _ => Finset.sum_congr rfl fun x _ => by ring

theorem rot_involutive (f : Block) (x y : K) : rot (rot f) x y = f x y := by
  have he (u : K) : H (rot f u) y = H (fun t => f t y) u := by
    have hr : rot f u = H (fun z => H (fun t => f t z) u) :=
      funext (fun z => rot_H_rev f u z)
    rw [hr, H_involutive]
  rw [rot_H]
  simp_rw [he]
  exact H_involutive (fun t => f t y) x

theorem block_upper (f : Block) (h : Positive f) (x y : K) :
    f x y ≤ f o o := by
  calc
    f x y = rot (rot f) x y := (rot_involutive f x y).symm
    _ ≤ rot (rot f) o o := by
      rw [rot, block_zero]
      refine div_le_div_of_nonneg_right ?_ (by norm_num)
      refine Finset.sum_le_sum fun u _ => Finset.sum_le_sum fun v _ => ?_
      rcases chi_sign x u with h₁ | h₁ <;> rcases chi_sign y v with h₂ | h₂ <;>
        rw [h₁, h₂] <;> linarith only [h u v]
    _ = f o o := rot_involutive f o o

/-- The factor (1 - chi x u) (1 - chi y v) is nonnegative. -/
private theorem rot_lower (g : Block) (h : ∀ u v, 0 ≤ g u v) (x y : K) :
    rot g x o + rot g o y - rot g o o ≤ rot g x y := by
  unfold rot
  rw [← add_div, ← sub_div, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
  refine div_le_div_of_nonneg_right ?_ (by norm_num)
  refine Finset.sum_le_sum fun u _ => ?_
  rw [← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun v _ => ?_
  rw [chi_zero, chi_zero]
  rcases chi_sign x u with h₁ | h₁ <;> rcases chi_sign y v with h₂ | h₂ <;>
    rw [h₁, h₂] <;> linarith only [h u v]

theorem block_lower (f : Block) (h : Positive f) (x y : K) :
    f x o + f o y - f o o ≤ f x y := by
  simpa only [rot_involutive] using rot_lower (rot f) h x y

#print axioms rot_involutive
#print axioms block_upper
#print axioms block_lower

end Neutral.Walsh
