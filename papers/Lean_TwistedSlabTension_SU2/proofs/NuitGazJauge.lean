import NuitGazCocycle

/-!
Physical gauge on each exterior box and pointwise conservation
of the full face chord off the marked stacks.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open PlanLean2 hiding Site
open Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192
variable {n : Side}
local instance gaugeSquarePos (n : Side) : ∀ i, NeZero (Square n.val i) :=
  sides_pos n.property n.property n.property

def changed (E : Mark) (U : Carre.Input n) : Carre.Fine n :=
  Carre.fixed n (parity E) (Disk.Wilson.rotate (rays (midpoint n) E) U)

lemma straight (E : Mark) (U : Carre.Input n) (x : Site n) (z : Cover) (i : Axis) :
    let a := (build x false).frame
    let b := (build x (parity E)).frame
    b z * changed E U (here x z,i) * (b (z+step i))⁻¹ =
      sign (defect E x z i) * (a z * Carre.fixed n false U (here x z,i) * (a (z+step i))⁻¹) := by
  dsimp only [changed]
  rw [Lift.normalize,Lift.normalize]
  let α := (build x false).mark z i
  let β := (build x (parity E)).mark z i
  let d := wire E x z i
  let V := fun k => U (Carre.sheetIndex k) (index (here x z,i))
  change sign β * emb Om (fun k => center d * V k) =
    sign (α+β+d) * (sign α * emb Om V)
  have he : α+β+d+α = β+d := by
    rw [add_right_comm,add_right_comm α,bit_twice,zero_add]
  rw [← mul_assoc,← sign_add,he,sign_add,mul_assoc]
  rw [show sign d = emb Om (fun _ => center d) from rfl,← map_mul]
  rfl

lemma sign_inv (b : Bit) : (sign b)⁻¹ = sign b := inv_eq_of_mul_eq_one_right (sign_sq b)

lemma rearrange (a b c d X Y : G81.El) (r s : Bit)
    (h : c * Y * d⁻¹ = sign (r+s) * (a * X * b⁻¹)) :
    c⁻¹ * sign r * a * X * (d⁻¹ * sign s * b)⁻¹ = Y := by
  calc
    _ = c⁻¹ * (sign r * ((a * X * b⁻¹) * (sign s)⁻¹)) * d := by group
    _ = c⁻¹ * (sign (r+s) * (a * X * b⁻¹)) * d := by
      rw [sign_inv,← sign_comm s,sign_add,mul_assoc (sign r)]
    _ = _ := by rw [← h]; group

theorem exterior (E : Mark) (U : Carre.Input n) (x : Site n) (R : ℕ)
    (hr : 4000*(R+3) < n.val) (hx : ∀ y ∈ Disk.Cut.box x R, avoids E y) :
    ∃ g : Site n → G81.El, Agrees (Disk.Cut.box x R)
      (Lattice.gauge g (Carre.fixed n false U)) (changed E U) := by
  have hh : 2*(R+1) < n.val := by omega
  obtain ⟨r,h⟩ := Window.exactness (R:=R) (s:=defect E x)
    (fun z hz => defect_flux E x z (hx _ (Window.wrap_inside x hh hz)))
  let a := (build x false).frame
  let b := (build x (parity E)).frame
  let G := fun z => (b z)⁻¹ * sign (r z) * a z
  refine ⟨fun y => G (Lattice.lift (y-x)),?_⟩
  rintro ⟨y,i⟩ hy hy'
  let z := Lattice.lift (y-x)
  have he : here x z = y := by unfold here z; rw [wrap_lift,sub_add_cancel]
  have hv := Window.next_lift hh hy i
  have hu := Window.inside_lift hy'
  change Window.within R (Lattice.lift (y+step i-x)) at hu
  rw [hv] at hu
  have hd := h z i (Window.inside_lift hy) hu
  have hs := straight E U x z i
  dsimp only at hs
  rw [he,← hd] at hs
  change G z * Carre.fixed n false U (y,i) * (G (Lattice.lift (y+step i-x)))⁻¹ = _
  rw [hv]
  exact rearrange _ _ _ _ _ _ _ _ hs

lemma signed_mul (a b : Bit) (X Y : G81.El) :
    sign a * X * (sign b * Y) = sign (a+b) * (X*Y) := by
  rw [sign_add, mul_assoc (sign a),← mul_assoc X, ← sign_comm b X]
  simp only [mul_assoc]

lemma signed_inv (a : Bit) (X : G81.El) : (sign a * X)⁻¹ = sign a * X⁻¹ := by
  rw [mul_inv_rev,sign_inv,sign_comm]

theorem chord_off (E : Mark) (U : Carre.Input n) (f : Face (Per n)) (hx : avoids E f.1) :
    G81.chord (faceValue (changed E U) f) = G81.chord (faceValue (Carre.fixed n false U) f) := by
  obtain ⟨x,q⟩ := f
  let A := Carre.fixed n false U
  let B := changed E U
  let a := (build x false).frame
  let b := (build x (parity E)).frame
  let F : Face ℤ := (0,q)
  have hh : avoids E (here x 0) := by simpa [here] using (show avoids E x from hx)
  have hs := defect_flux E x 0 hh q.val.1 q.val.2 q.property
  have h (z : Cover) (i : Axis) :
      Lattice.gauge b (expandAt x B) (z,i) =
      sign (defect E x z i) * Lattice.gauge a (expandAt x A) (z,i) :=
    straight E U x z i
  have he : faceValue (Lattice.gauge b (expandAt x B)) F =
      faceValue (Lattice.gauge a (expandAt x A)) F := by
    unfold faceValue
    rw [face_eq,face_eq]
    simp only [F,h,signed_inv,signed_mul]
    rw [show defect E x 0 q.val.1 + defect E x (0+step q.val.1) q.val.2 +
      defect E x (0+step q.val.2) q.val.1 + defect E x 0 q.val.2 = 0 from hs,sign_zero,one_mul]
  have hq := congrArg G81.chord he
  rw [face_gauge,face_gauge,G81.chord_conj,G81.chord_conj] at hq
  have hu (W : Carre.Fine n) : faceValue (expandAt x W) F = faceValue W (x,q) := by
    unfold faceValue
    rw [travel_at]
    simp only [F,map_zero,zero_add]
  rwa [hu,hu] at hq

#print axioms exterior
#print axioms chord_off
end Disk.Engine.Patch81
