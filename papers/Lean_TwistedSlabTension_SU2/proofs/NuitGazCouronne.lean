import NuitGazRayonQuat

/-!
The maximum-radius cut has a uniform modulus across all tested
bonds. The Euclidean radius used for the inner disk changes by
at most two lattice spacings.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
variable {n : Side} {x : Site n} {i j : Fin 4}

def radius (x : Site n) := max |long x 0| |long x 1|
def weight (x : Site n) := max 0 (min 1 (4000*(radius x - 0.2485)))

lemma weight_nonneg (x : Site n) : 0 ≤ weight x := le_max_left _ _
lemma weight_le (x : Site n) : weight x ≤ 1 :=
  max_le zero_le_one (min_le_left _ _)
lemma weight_zero (h : radius x ≤ 0.2485) : weight x = 0 := by
  refine max_eq_left ((min_le_right _ _).trans ?_)
  linarith
lemma weight_one (h : 0.24875 ≤ radius x) : weight x = 1 := by
  rw [weight,min_eq_left (by linarith),max_eq_right zero_le_one]

lemma radius_le (x : Site n) : radius x ≤ rho x := by
  unfold radius rho
  refine max_le ?_ ?_ <;> apply Real.le_sqrt_of_sq_le <;> rw [sq_abs] <;>
    nlinarith only [sq_nonneg (long x 0),sq_nonneg (long x 1)]

lemma long_step (hx : x ∈ body n) (i : Fin 4) (hi : i = 0 ∨ i = 1) (j : Fin 4) :
    |long (x+step j) i - long x i| ≤ 1/(n.val:ℝ) := by
  have hn : (0 : ℝ) < n.val := by exact_mod_cast n.property
  have hu := hx i hi
  by_cases hj : axesPerm i = j
  · have hh : (x (axesPerm i)).val + 1 < n.val := by
      have hz (a b : ℕ) (hb : 0 < b) (h : 2*b ≤ 4000*a ∧ 4000*a ≤ 1998*b) : a+1 < b := by omega
      exact hz _ _ n.property hu
    have he : (x (axesPerm i) + 1).val = (x (axesPerm i)).val + 1 := by
      rw [show x (axesPerm i) + 1 = (((x (axesPerm i)).val + 1:ℕ) : Per n) by simp,
        ZMod.val_natCast_of_lt hh]
    rw [long,long,Pi.add_apply,step_apply,if_pos hj,he,Nat.cast_succ,← sub_div]
    ring_nf
    exact le_of_eq (abs_of_nonneg (by positivity))
  · simp [long,step_apply,hj,hn.le]

lemma max_delta {a b c d t : ℝ} (h : |a-c| ≤ t) (k : |b-d| ≤ t) :
    |max a b - max c d| ≤ t := by
  obtain ⟨hl,hu⟩ := abs_le.mp h
  obtain ⟨kl,ku⟩ := abs_le.mp k
  rw [max_def,max_def]
  split_ifs <;> rw [abs_le] <;> constructor <;> linarith

lemma min_delta {a b c d t : ℝ} (h : |a-c| ≤ t) (k : |b-d| ≤ t) :
    |min a b - min c d| ≤ t := by
  obtain ⟨hl,hu⟩ := abs_le.mp h
  obtain ⟨kl,ku⟩ := abs_le.mp k
  rw [min_def,min_def]
  split_ifs <;> rw [abs_le] <;> constructor <;> linarith

lemma weight_step (hx : x ∈ body n) (j : Fin 4) :
    |weight (x+step j) - weight x| ≤ 4000/(n.val:ℝ) := by
  have h (i : Fin 4) (hi : i = 0 ∨ i = 1) :=
    (abs_abs_sub_abs_le_abs_sub _ _).trans (long_step hx i hi j)
  have he : |radius (x+step j) - radius x| ≤ 1/(n.val:ℝ) :=
    max_delta (h 0 (Or.inl rfl)) (h 1 (Or.inr rfl))
  have hz : ∀ a : ℝ, |a-a| ≤ 4000/(n.val:ℝ) := fun _ => by rw [sub_self,abs_zero]; positivity
  apply max_delta (hz _)
  apply min_delta (hz _)
  rw [← mul_sub,sub_sub_sub_cancel_right,abs_mul,abs_of_pos (by norm_num : (0:ℝ)<4000)]
  exact (mul_le_mul_of_nonneg_left he (by norm_num : (0:ℝ)≤4000)).trans (by ring_nf; exact le_rfl)

#print axioms weight_step
end Disk.Quat.Frame
