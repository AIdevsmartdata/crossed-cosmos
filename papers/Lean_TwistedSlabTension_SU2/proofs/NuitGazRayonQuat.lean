import NuitGazReference

/-!
The prescribed ray acts centrally on the quaternion coordinates.
The polar filling only needs to match it outside the disk.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 600000
variable {n : Side}

def center (b : Disk.Wilson.Bit) : U :=
  if b = 0 then 1 else ⟨-1,unit_mem (by simp)⟩

def ray (e : Bond n) : U := center (cross 0 e)

def Matches (P : Field n) :=
  ∀ e ∈ interior n, 0.248 ≤ rho e.1 → P e = ray e * vac e

lemma bit_cases : ∀ a : Disk.Wilson.Bit, a = 0 ∨ a = 1 := by decide

lemma center_zero : center 0 = 1 := if_pos rfl
lemma center_one : (center 1 : ℍ[ℝ]) = -1 := by rw [center,if_neg one_ne_zero]

lemma center_mul (a b : Disk.Wilson.Bit) : center (a+b) = center a * center b := by
  rcases bit_cases a with rfl|rfl <;> rcases bit_cases b with rfl|rfl
  · simp [center_zero]
  · simp [center_zero]
  · simp [center_zero]
  · rw [Disk.Wilson.bit_twice,center_zero]
    apply Subtype.ext
    change (1:ℍ[ℝ]) = (center 1 : ℍ[ℝ]) * (center 1 : ℍ[ℝ])
    rw [center_one]
    simp

lemma center_comm (a : Disk.Wilson.Bit) (x : U) : center a * x = x * center a := by
  rcases bit_cases a with rfl|rfl
  · rw [center_zero,one_mul,mul_one]
  · apply Subtype.ext
    change (center 1:ℍ[ℝ]) * (x:ℍ[ℝ]) = (x:ℍ[ℝ]) * (center 1:ℍ[ℝ])
    simp [center_one]

lemma ray_comm (e : Bond n) (x : U) : ray e * x = x * ray e := center_comm _ _

#print axioms center_mul
end Disk.Quat.Frame
