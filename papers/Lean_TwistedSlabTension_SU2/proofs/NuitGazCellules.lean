import NuitDisqueVolume

/-!
Cell centres on an even periodic chessboard. A tangential reflection
reverses a plaquette edge, moving its lower endpoint by one lattice site.
The added parity correction keeps the same ordered pair of axes.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Tiles
open YM YM.Lattice Disk.Chess.Torus
set_option maxHeartbeats 1800000

variable {n : Side} {m l : ℕ} [NeZero (m+m)]

def parity : Chess.Torus.Circle m →+* ZMod 2 :=
  ZMod.castHom (show 2 ∣ m+m by exact ⟨m, (two_mul _).symm⟩) _

def tangent (q : PlaqAxes) (i : Axis) : Prop := q.val.1 = i ∨ q.val.2 = i

instance (q : PlaqAxes) (i : Axis) : Decidable (tangent q i) := by
  unfold tangent
  infer_instance

def bias (q : PlaqAxes) (i : Axis) (c : Chess.Torus.Circle m) : ℕ :=
  if tangent q i ∧ parity c = 1 then 1 else 0

def stride (n : Side) (l : ℕ) (c : Chess.Torus.Circle m) : Per n := c.val * (l:Per n)

def offset (n : Side) (l : ℕ) (q : PlaqAxes) (i : Axis) (c : Chess.Torus.Circle m) :
    Per n := stride n l c - (bias q i c : Per n)

def face (l : ℕ) (f : Face (Per n)) (c : Cells m) : Face (Per n) :=
  (fun i => f.1 i + offset n l f.2 i (c i), f.2)

def plane (l : ℕ) (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m) : Per n :=
  f.1 i + stride n l a - ((l/2:ℕ) : Per n)

def flip (i : Axis) : Signed := ⟨Equiv.refl _,fun j => decide (j = i)⟩

def translation (i : Axis) (t : Per n) : Site n := Pi.single i (2*t)

omit [NeZero (m+m)] in
lemma reflected_bias (q : PlaqAxes) (i : Axis) (a c : Chess.Torus.Circle m) :
    bias q i (turn a c) + bias q i c = if tangent q i then 1 else 0 := by
  simp only [bias,turn,map_sub,map_one]
  generalize parity a = x
  generalize parity c = y
  by_cases h : tangent q i
  · simp only [h,true_and,if_true]
    fin_cases x <;> fin_cases y <;> decide
  · simp [h]

omit [NeZero (m+m)] in
lemma small (q : PlaqAxes) (i : Axis) (c : Chess.Torus.Circle m) :
    bias q i c ≤ 1 := by unfold bias; split <;> omega

omit [NeZero (m+m)] in
lemma bound (hl : 2 ≤ l) (q : PlaqAxes) (i : Axis) (c : Chess.Torus.Circle m) :
    bias q i c ≤ c.val*l := by
  by_cases h : c = 0
  · simp [h,bias]
  · have hc : 0 < c.val := Nat.pos_of_ne_zero (mt (ZMod.val_eq_zero c).mp h)
    exact (small ..).trans (Nat.mul_pos hc (by omega))

lemma val_offset (hl : 2 ≤ l) (hm : (m+m)*l = n.val)
    (q : PlaqAxes) (i : Axis) (c : Chess.Torus.Circle m) :
    (offset n l q i c).val = c.val*l - bias q i c := by
  have hn : c.val*l < n.val := hm ▸ Nat.mul_lt_mul_of_pos_right (ZMod.val_lt c) (by omega)
  rw [offset, stride, ← Nat.cast_mul, ← Nat.cast_sub (bound hl q i c),
    ZMod.val_natCast_of_lt (by omega)]

lemma offset_injective (hl : 2 ≤ l) (hm : (m+m)*l = n.val)
    (q : PlaqAxes) (i : Axis) :
    Function.Injective (offset (m:=m) n l q i) := by
  intro c d h
  have hv := congrArg ZMod.val h
  rw [val_offset hl hm,val_offset hl hm] at hv
  have h₁ := small q i c
  have h₂ := small q i d
  apply ZMod.val_injective
  rcases lt_trichotomy c.val d.val with h|h|h
  · have he := Nat.mul_le_mul_right l (show c.val+1 ≤ d.val by omega)
    rw [add_mul,one_mul] at he
    omega
  · exact h
  · have he := Nat.mul_le_mul_right l (show d.val+1 ≤ c.val by omega)
    rw [add_mul,one_mul] at he
    omega

theorem injective (hl : 2 ≤ l) (hm : (m+m)*l = n.val) (f : Face (Per n)) :
    Function.Injective (face (m:=m) l f) := by
  intro c d h
  funext i
  exact offset_injective hl hm f.2 i (add_left_cancel
    (show f.1 i + offset n l f.2 i (c i) = f.1 i + offset n l f.2 i (d i)
      from congrArg (fun z => z.1 i) h))

omit [NeZero (m+m)] in
theorem centre (l : ℕ) (f : Face (Per n)) : face (m:=m) l f 0 = f := by
  refine Prod.ext ?_ rfl
  funext i
  simp [face,offset,stride,bias]

def stepHom (hm : (m+m)*l = n.val) : Chess.Torus.Circle m →+ Per n :=
  ZMod.lift _ ⟨(AddMonoidHom.mulRight (l:Per n)).comp (Int.castAddHom _), by
    change ((((m+m:ℕ):ℤ):Per n) * (l:Per n)) = 0
    rw [Int.cast_natCast, ← Nat.cast_mul, hm, ZMod.natCast_self]⟩

omit [NeZero (m+m)] in
lemma cast_step (hm : (m+m)*l = n.val) (v : ℤ) :
    stepHom hm v = (v : Per n) * l := by
  rw [stepHom,ZMod.lift_coe]
  rfl

lemma stride_step (hm : (m+m)*l = n.val) (c : Chess.Torus.Circle m) :
    stride n l c = stepHom hm c := by
  have h := cast_step hm (c.val : ℤ)
  rw [Int.cast_natCast,ZMod.natCast_zmod_val,Int.cast_natCast] at h
  exact h.symm

lemma reflected_offset (hm : (m+m)*l = n.val) (q : PlaqAxes) (i : Axis)
    (a c : Chess.Torus.Circle m) :
    offset n l q i (turn a c) =
      2 * stride n l a - l - offset n l q i c - if tangent q i then 1 else 0 := by
  have hv : stepHom hm 1 = (l:Per n) := by simpa using cast_step hm 1
  have he := congrArg (fun k : ℕ => (k:Per n)) (reflected_bias q i a c)
  simp only [Nat.cast_add,apply_ite,Nat.cast_one,Nat.cast_zero] at he
  simp only [offset, stride_step hm, turn, map_sub, hv] at *
  split at he <;> rename_i hh <;> simp only [hh, if_true, if_false] <;> rw [← he]
  all_goals ring

#print axioms injective
#print axioms reflected_offset
end Disk.Engine.Tiles
