import NuitGazMiroir

/-!
Margins for a centred face and all its reflected copies. Translating
one plane to the origin reduces the two cones to opposite open bands.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Tiles
open YM YM.Lattice Disk.Chess.Torus
set_option maxHeartbeats 1600000
variable {n : Side} {m l R : ℕ} [NeZero (m+m)]

def origin (l : ℕ) (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m) : Site n :=
  Pi.single i (plane l f i a)

def centred (l : ℕ) (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m)
    (c : Cells m) : Face (Per n) :=
  ((face l f c).1 - origin l f i a, f.2)

lemma centred_axis (hm : (m+m)*l = n.val) (f : Face (Per n)) (i : Axis)
    (a : Chess.Torus.Circle m) (c : Cells m) :
    (centred l f i a c).1 i =
      stride n l (c i - a) + ((l/2:ℕ):Per n) - (bias f.2 i (c i):Per n) := by
  simp only [centred,face,origin,Pi.sub_apply,Pi.single_eq_same,plane,offset,
    stride_step hm,map_sub]
  ring

lemma centred_send (hl : 2 ∣ l) (hm : (m+m)*l = n.val) (f : Face (Per n))
    (i : Axis) (a : Chess.Torus.Circle m) (c : Cells m) :
    Face.send (Tiles.flip i) 0 (centred l f i a c) = centred l f i a (mirror i a c) := by
  refine Prod.ext ?_ (rotate _ _)
  have he := send hl hm f i a c
  funext j
  have hh := congrArg (fun p => p.1 j) he
  simp only [Face.send,reflected_lower] at hh
  have hz : (0 : Site n) = translation i (0:Per n) := by simp [translation]
  change Face.lower _ _ _ _ = _
  rw [hz,reflected_lower]
  simp only [centred,Pi.sub_apply,← hh,origin]
  by_cases h : j = i
  · subst j
    simp only [if_true, Pi.single_eq_same]
    change 2*0 - _ - (if tangent f.2 i then (1:Per n) else 0) =
      2*_ - _ - (if tangent f.2 i then (1:Per n) else 0) - _
    ring
  · simp [h]

lemma interval (hR : R+2 < l/2) (hm : (m+m)*l = n.val)
    (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m) (c : Cells m)
    (k : ℕ) (hk : k ≤ 1) :
    let v := ((centred l f i a c).1 i + (k:Per n)).val
    if half i a c then R < v ∧ 2*(v+R) < n.val
    else R < n.val - v ∧ 2*(n.val-v+R) < n.val := by
  let d := (c i - a).val
  have hd : d < m+m := ZMod.val_lt _
  have hx := small f.2 i (c i)
  have ht := Nat.mul_le_mul_right l (show d+1 ≤ m+m by omega)
  rw [add_mul,one_mul,hm] at ht
  have hb : bias f.2 i (c i) ≤ d*l + l/2 := by omega
  have hs : d*l + l/2 - bias f.2 i (c i) + k < n.val := by omega
  have hv : ((centred l f i a c).1 i + (k:Per n)).val =
      d*l + l/2 - bias f.2 i (c i) + k := by
    rw [centred_axis hm, stride,← Nat.cast_mul,← Nat.cast_add,← Nat.cast_sub hb,
      ← Nat.cast_add,ZMod.val_natCast_of_lt hs]
  simp only [hv,half,side,decide_eq_true_eq]
  rw [add_mul] at hm
  split
  · rename_i h
    have hu := Nat.mul_le_mul_right l (show d+1 ≤ m from h)
    rw [add_mul,one_mul] at hu
    omega
  · rename_i h
    have hu := Nat.mul_le_mul_right l (show m ≤ d from le_of_not_gt h)
    omega

#print axioms centred_send
#print axioms interval
end Disk.Engine.Tiles
