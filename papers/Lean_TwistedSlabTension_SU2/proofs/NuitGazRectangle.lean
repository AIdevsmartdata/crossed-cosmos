import NuitGazReference
import NuitGazAxes

/-!
Native sites as a rectangular chart. Two short coordinates range
over two periods. The other coordinates use the actual open body.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
set_option maxHeartbeats 600000
variable {n : Side} {x : Site n} {v : Pt} {i j : Fin 4}

def bottom (n : Side) := (2*n.val + 3999)/4000
def top (n : Side) := 1998*n.val/4000
def floorAt (n : Side) (i : Fin 4) := if i < 2 then 0 else bottom n
def extent (n : Side) (i : Fin 4) := if i < 2 then 2*n.val else top n - bottom n

def coord (x : Site n) : Pt := fun i => (x i).val - floorAt n i
def site (n : Side) (v : Pt) : Site n := fun i => ↑(floorAt n i + v i)

lemma short (n : Side) {i : Fin 4} (h : i < 2) : extent n i = 2*n.val := if_pos h

lemma extent_bound (n : Side) (i : Fin 4) : extent n i ≤ 2*n.val := by
  unfold extent top
  split <;> omega

lemma body_range (hx : x ∈ body n) (i : Fin 4) (h : 2 ≤ i) :
    bottom n ≤ (x i).val ∧ (x i).val ≤ top n := by
  have hh : i = 2 ∨ i = 3 := by omega
  unfold bottom top
  rcases hh with rfl | rfl
  · have hh := hx 1 (Or.inr rfl)
    rw [show axesPerm 1 = 2 from rfl] at hh
    omega
  · have hh := hx 0 (Or.inl rfl)
    rw [show axesPerm 0 = 3 from rfl] at hh
    omega

lemma site_val (hn : 12000 < n.val) (hv : v ≤ extent n) (i : Fin 4) (h : 2 ≤ i) :
    (site n v i).val = bottom n + v i := by
  have he : v i ≤ extent n i := hv i
  rw [extent,if_neg (not_lt.mpr h)] at he
  rw [site,floorAt,if_neg (not_lt.mpr h),ZMod.val_natCast_of_lt]
  unfold top at he
  unfold bottom at he ⊢
  omega

lemma site_body (hn : 12000 < n.val) (hv : v ≤ extent n) : site n v ∈ body n := by
  intro d hd
  have hs : 2 ≤ axesPerm d := by rcases hd with rfl | rfl <;> decide
  have he : v (axesPerm d) ≤ extent n (axesPerm d) := hv (axesPerm d)
  rw [extent,if_neg (not_lt.mpr hs)] at he
  rw [site_val hn hv _ hs]
  unfold top at he
  unfold bottom at he ⊢
  omega

lemma coord_le (hx : x ∈ body n) : coord x ≤ extent n := by
  intro i
  unfold coord floorAt extent
  by_cases h : i < 2
  · simp only [if_pos h,Nat.sub_zero]
    have := (x i).val_lt
    omega
  · simp only [if_neg h]
    exact Nat.sub_le_sub_right (body_range hx i (le_of_not_gt h)).2 _

lemma coord_short (x : Site n) (i : Fin 4) (h : i < 2) : coord x i < n.val := by
  rw [coord,floorAt,if_pos h,Nat.sub_zero]
  exact (x i).val_lt

lemma site_coord (hx : x ∈ body n) : site n (coord x) = x := by
  funext i
  have h : floorAt n i ≤ (x i).val := by
    unfold floorAt
    split
    · exact Nat.zero_le _
    · exact (body_range hx i (by omega)).1
  rw [site,coord,Nat.add_sub_of_le h,ZMod.natCast_zmod_val]

lemma site_up (n : Side) (v : Pt) (i : Fin 4) :
    site n (up v i) = site n v + step i := by
  funext d
  by_cases hd : d = i <;> simp [site,up,go,hd,step_apply,add_assoc]

lemma site_shift (n : Side) (v : Pt) (i : Fin 4) :
    site n (go v i n.val) = site n v := by
  funext d
  by_cases hd : d = i <;> simp [site,go,hd,Per]

lemma period_corner (n : Side) {i j : Fin 4} (hi : i < 2) (hj : j < 2) :
    go (go 0 i n.val) j n.val ≤ extent n := by
  intro d
  by_cases hd : d < 2
  · rw [short n hd]
    simp only [go,Pi.zero_apply]
    split <;> split <;> omega
  · have h₁ : d ≠ i := fun hh => hd (hh.symm ▸ hi)
    have h₂ : d ≠ j := fun hh => hd (hh.symm ▸ hj)
    simp [go,h₁,h₂]

lemma coord_step (hn : 12000 < n.val) (hx : x ∈ body n) (i : Fin 4) :
    up (coord x) i = coord (x+step i) ∨
      (i < 2 ∧ coord (x+step i) i = 0 ∧ up (coord x) i = go (coord (x+step i)) i n.val) := by
  have he : x i + 1 = ((x i).val + 1 : ℕ) := by simp
  by_cases hi : (x i).val + 1 < n.val
  · left
    funext d
    by_cases hd : d = i
    · subst d
      have h : floorAt n i ≤ (x i).val := by
        unfold floorAt
        split
        · exact Nat.zero_le _
        · exact (body_range hx i (by omega)).1
      rw [up_val,coord,coord,Pi.add_apply,step_apply,if_pos rfl,he,ZMod.val_natCast_of_lt hi]
      omega
    · simp [up,coord,go,step_apply,hd]
  · have ht := (x i).val_lt
    have hp : (x i).val + 1 = n.val := by omega
    have hz : x i + 1 = 0 := by rw [he,hp]; exact ZMod.natCast_self n.val
    have hs : i < 2 := by
      by_contra! h
      have := (body_range hx i h).2
      unfold top at this
      omega
    have hh : coord (x+step i) i = 0 := by simp [coord,step_apply,hz]
    refine Or.inr ⟨hs,hh,?_⟩
    funext d
    by_cases hd : d = i
    · subst d
      rw [up_val,go,hh,if_pos rfl,zero_add,coord,floorAt,if_pos hs,Nat.sub_zero,hp]
    · simp [up,coord,go,step_apply,hd]

#print axioms coord_step
end Disk.Quat.Frame
