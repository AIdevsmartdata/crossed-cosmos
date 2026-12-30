import NuitCoupeRayon
import YM.Copies.Plat
import NuitDisqueWilson

/-!
A binary cocycle on a small box has a primitive. Coordinatewise
projection of the integer lattice onto the box turns collapsed
bonds into zero, so the global lattice Poincaré lemma applies.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Window
open YM YM.Lattice YM.Copies Disk.Wilson
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
variable {n : Side} {R : ℕ}

def clip (R : ℕ) (z : Cover) : Cover := fun i =>
  max (-(R:ℤ)) (min R (z i))

def live (R : ℕ) (z : Cover) (i : Axis) := -(R:ℤ) ≤ z i ∧ z i < R

instance (R : ℕ) (z : Cover) (i : Axis) : Decidable (live R z i) := by
  unfold live
  infer_instance

def within (R : ℕ) (z : Cover) := ∀ i, (z i).natAbs ≤ R

lemma clip_within (R : ℕ) (z : Cover) : within R (clip R z) := by
  intro i
  unfold clip
  omega

lemma clip_id {z : Cover} (hz : within R z) : clip R z = z := by
  funext i
  have := hz i
  unfold clip
  omega

lemma clip_step (R : ℕ) (z : Cover) (i : Axis) :
    clip R (z+step i) = if live R z i then clip R z + step i else clip R z := by
  funext j
  by_cases h : j = i
  · subst j
    by_cases hz : live R z i
    · rw [if_pos hz]; unfold live at hz
      simp only [Pi.add_apply,step_apply,if_true,clip]; omega
    · rw [if_neg hz]; unfold live at hz
      simp only [Pi.add_apply,step_apply,if_true,clip]; omega
  · split <;> simp [clip,step_apply,h]

lemma live_step (R : ℕ) (z : Cover) {i j : Axis} (h : i ≠ j) :
    live R (z + step i) j ↔ live R z j := by simp [live,step_apply,h.symm]

def project (R : ℕ) (s : Cover → Axis → Bit) (z : Cover) (i : Axis) : Bit :=
  if live R z i then s (clip R z) i else 0

def flux (s : Cover → Axis → Bit) (z : Cover) (i j : Axis) :=
  s z i + s (z + step i) j + s (z + step j) i + s z j

lemma projected {s : Cover → Axis → Bit} (h : ∀ z, within R z → ∀ i j, i < j → flux s z i j = 0)
    (z : Cover) (i j : Axis) (hij : i < j) : flux (project R s) z i j = 0 := by
  simp only [flux,project,live_step R z hij.ne,live_step R z hij.ne.symm,clip_step]
  by_cases hi : live R z i <;> by_cases hj : live R z j <;> simp [hi,hj,bit_twice]
  exact h _ (clip_within _ _) i j hij

lemma exactness {s : Cover → Axis → Bit}
    (h : ∀ z, within R z → ∀ i j, i < j → flux s z i j = 0) :
    ∃ r : Cover → Bit, ∀ z i, within R z → within R (z+step i) →
      r z + r (z+step i) = s z i := by
  let W : Links ℤ (Multiplicative Bit) := fun e => Multiplicative.ofAdd (project R s e.1 e.2)
  have he : ∀ p : Face ℤ, faceValue W p = 1 := by
    rintro ⟨z,⟨⟨i,j⟩,hij⟩⟩
    unfold faceValue
    rw [face_eq]
    apply Multiplicative.toAdd.injective
    simp only [W,toAdd_mul,toAdd_inv,toAdd_ofAdd,toAdd_one]
    have hn (a : Bit) : -a = a := neg_eq_of_add_eq_zero_left (bit_twice a)
    simp only [hn]
    exact projected h z i j hij
  let r := fun z => Multiplicative.toAdd (travel W 0 (route 0 z 1))
  refine ⟨r,?_⟩
  intro z i hz hz'
  have hu := hz i
  have hv := hz' i
  simp only [Pi.add_apply,step_apply,if_true] at hv
  have hl : live R z i := by unfold live; omega
  have hh := congrArg Multiplicative.toAdd (poincare he z i)
  change r z + project R s z i = r (z + step i) at hh
  rw [← hh,← add_assoc,bit_twice,zero_add,project,if_pos hl,clip_id hz]

lemma wrap_inside (x : Site n) (hr : 2*(R+1) < n.val) {z : Cover} (hz : within R z) :
    wrap n z + x ∈ Disk.Cut.box x R := by
  have he : Lattice.lift (wrap n z) = z :=
    lift_eq_iff.mpr ⟨rfl,fun i => by have := hz i; omega⟩
  change separation x (wrap n z+x) ≤ R
  rw [separation_comm,separation,add_sub_cancel_right]
  unfold pdist
  rw [he]
  exact Finset.sup_le fun i _ => hz i

lemma inside_lift {x y : Site n} (hy : y ∈ Disk.Cut.box x R) :
    within R (Lattice.lift (y-x)) := by
  change separation x y ≤ R at hy
  rw [separation_comm] at hy
  exact fun i => (component_le _ i).trans hy

lemma next_lift {x y : Site n} (hr : 2*(R+1) < n.val) (hy : y ∈ Disk.Cut.box x R)
    (i : Axis) : Lattice.lift (y+step i-x) = Lattice.lift (y-x)+step i := by
  apply lift_eq_iff.mpr
  refine ⟨by rw [map_add,wrap_lift,wrap_step]; abel,?_⟩
  intro j
  have := inside_lift hy j
  by_cases h : j = i
  · subst j; simp only [Pi.add_apply,step_apply,if_true]; omega
  · simp only [Pi.add_apply,step_apply,if_neg h]; omega

#print axioms exactness
#print axioms next_lift
end Disk.Engine.Window
