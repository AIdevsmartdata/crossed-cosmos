import NuitDisquePose
import NuitDisquePont

/-!
The half-angle quaternion at coordinates in the universal cover is
obtained by conjugating by powers of i and j at each short seam.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Axis
set_option maxHeartbeats 650000

def rotor (t x y : ℝ) : U := ⟨pose t (q x y),unit_mem (pose_norm t _ (q_sq x y))⟩

lemma rotor₁ (t x y : ℝ) (i : U) (hi : (i : Q) = ⟨0,1,0,0⟩) :
    rotor t (x+1) y = i * rotor t x y * i⁻¹ := by
  apply Subtype.ext
  change pose t (q (x+1) y) = (i : Q) * pose t (q x y) * star (i : Q)
  rw [hi,q_period₁]
  ext <;> simp [pose]

lemma rotor₂ (t x y : ℝ) (j : U) (hj : (j : Q) = ⟨0,0,1,0⟩) :
    rotor t x (y+1) = j * rotor t x y * j⁻¹ := by
  apply Subtype.ext
  change pose t (q x (y+1)) = (j : Q) * pose t (q x y) * star (j : Q)
  rw [hj,q_period₂]
  ext <;> simp [pose]

lemma periods (g : ℝ → U) (u : U) (hg : ∀ t, g (t+1) = u * g t * u⁻¹)
    (x : ℝ) (k : ℤ) : g (x+k) = u^k * g x * (u^k)⁻¹ := by
  induction k using Int.induction_on with
  | zero => simp
  | succ k ih =>
    rw [Int.cast_add,Int.cast_one,← add_assoc,hg,ih,zpow_add,zpow_one]
    group
  | pred k ih =>
    have he := hg (x+((-k:ℤ):ℝ)-1)
    rw [sub_add_cancel,ih] at he
    rw [Int.cast_sub,Int.cast_one,← add_sub_assoc,zpow_sub,zpow_one]
    calc
      _ = u⁻¹ * (u^(-k:ℤ) * g x * (u^(-k:ℤ))⁻¹) * u := by rw [he]; group
      _ = _ := by group

lemma rotor_shift (t x y : ℝ) (i j : U) (hi : (i : Q) = ⟨0,1,0,0⟩)
    (hj : (j : Q) = ⟨0,0,1,0⟩) (k l : ℤ) :
    rotor t (x+k) (y+l) =
      (i^k*j^l) * rotor t x y * (i^k*j^l)⁻¹ := by
  rw [periods (fun s => rotor t s (y+l)) i (fun s => rotor₁ _ _ _ i hi),
    periods (fun s => rotor t x s) j (fun s => rotor₂ _ _ _ j hj)]
  group

#print axioms rotor_shift
end Disk.Quat
