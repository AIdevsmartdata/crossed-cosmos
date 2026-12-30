import NuitGazMiroir

/-!
Link decomposition at opposite site planes. A normal bond is assigned
to the half containing its midpoint, and tangent boundary bonds are
left on the two planes.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open YM YM.Lattice YM.Wilson YM.RG
open Disk.Engine.Tiles
set_option maxHeartbeats 1800000
variable {n : Side} (i : Axis) (t : Per n)

abbrev Bond (n : Side) := Edge (Site n)

def pos (e : Bond n) : Prop :=
  let v := (e.1 i - t).val
  2*v < n.val ∧ (e.2 = i ∨ 0 < v)

def neg (e : Bond n) : Prop :=
  let v := (e.1 i - t).val
  n.val < 2*v ∨ e.2 = i ∧ n.val = 2*v

def wall (e : Bond n) : Prop := ¬pos i t e ∧ ¬neg i t e

def reflect (x : Site n) : Site n := affine (Tiles.flip i) (translation i t) x

def other (e : Bond n) : Bond n :=
  (if e.2 = i then reflect i t e.1 - step i else reflect i t e.1,e.2)

lemma reflect_twice (x : Site n) : reflect i t (reflect i t x) = x := by
  funext j
  by_cases h : j = i <;> simp [reflect,reflected_site,h]

lemma other_twice (e : Bond n) : other i t (other i t e) = e := by
  rcases e with ⟨x,d⟩
  by_cases hd : d = i
  · subst d
    refine Prod.ext ?_ rfl
    funext j
    by_cases h : j = i <;> simp [other,reflect,reflected_site,step_apply,h]
    ring
  · simp [other,hd,reflect_twice]

lemma minus (v : Per n) : (-v-1).val = n.val - 1 - v.val := by
  have hv := ZMod.val_lt v
  have he : -v-1 = (((n.val - 1 - v.val : ℕ)) : Per n) := by
    rw [Nat.cast_sub (by omega : v.val ≤ n.val-1),Nat.cast_sub (by omega : 1 ≤ n.val),
      ZMod.natCast_self,ZMod.natCast_zmod_val,Nat.cast_one]
    ring
  rw [he,ZMod.val_natCast_of_lt (by omega)]

lemma opp (v : Per n) (hv : 0 < v.val) : (-v).val = n.val - v.val := by
  have hu := ZMod.val_lt v
  have he : -v = ((n.val - v.val : ℕ) : Per n) := by
    rw [Nat.cast_sub hu.le,ZMod.natCast_self,ZMod.natCast_zmod_val,zero_sub]
  rw [he,ZMod.val_natCast_of_lt (by omega)]

lemma plus (v : Per n) :
    (v+1).val = if v.val+1 < n.val then v.val+1 else 0 := by
  have hu := ZMod.val_lt v
  have he : v+1 = ((v.val+1 : ℕ) : Per n) := by simp
  rw [he]
  split
  · exact ZMod.val_natCast_of_lt (by omega)
  · rw [show v.val+1 = n.val by omega,ZMod.natCast_self,ZMod.val_zero]

lemma opposite (hn : 2 ∣ n.val) (e : Bond n) :
    pos i t (other i t e) ↔ neg i t e := by
  rcases e with ⟨x,d⟩
  obtain ⟨k,hk⟩ := hn
  by_cases hd : d = i
  · subst d
    have hu := ZMod.val_lt (x i - t)
    simp only [pos,neg,other,reflect,if_true,Pi.sub_apply,reflected_site,step_apply,
      show 2*t-x i-1-t = -(x i-t)-1 by ring, minus]
    simp only [true_or, true_and, and_true]
    omega
  · simp only [pos,neg,other,reflect,hd,if_false,reflected_site,if_true,
      show 2*t-x i-t = -(x i-t) by ring]
    by_cases hv : 0 < (x i - t).val
    · have hu := ZMod.val_lt (x i - t)
      rw [opp _ hv]
      simp only [false_or,false_and,or_false]
      omega
    · have hz := (ZMod.val_eq_zero _).mp (Nat.eq_zero_of_not_pos hv)
      simp [hz]

lemma opposite' (hn : 2 ∣ n.val) (e : Bond n) :
    neg i t (other i t e) ↔ pos i t e := by
  rw [← opposite i t hn,other_twice]

lemma not_both (e : Bond n) (h : pos i t e) : ¬neg i t e := by
  unfold pos neg at *
  dsimp only at *
  omega

lemma still (e : Bond n) (h : wall i t e) : e.2 ≠ i ∧ other i t e = e := by
  rcases e with ⟨x,d⟩
  simp only [wall,pos,neg] at h
  have hd : d ≠ i := by
    intro hdi
    subst d
    simp only [eq_self,true_or,true_and,and_true] at h
    omega
  have he : reflect i t x = x := by
    funext j
    by_cases hj : j = i
    · subst j
      have hh : -(x i-t) = x i-t := by
        by_cases hv : 0 < (x i-t).val
        · apply ZMod.val_injective
          rw [opp _ hv]
          omega
        · simp [(ZMod.val_eq_zero _).mp (Nat.eq_zero_of_not_pos hv)]
      rw [reflect,reflected_site,if_pos rfl]
      linear_combination hh
    · simp [reflect,reflected_site,hj]
  exact ⟨hd,by simp [other,hd,he]⟩

#print axioms opposite
#print axioms still
end Disk.Engine.Planes
