import NuitGazClamp
import NuitGazRelief

/-!
The difference of the two straightened markings is a local cocycle.
Its curvature is supported exactly at the chosen centres.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open PlanLean2 hiding Site
open Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192
variable {n : Side}
local instance squarePos (n : Side) : ∀ i, NeZero (Square n.val i) :=
  sides_pos n.property n.property n.property

def avoids (E : Mark) (y : Site n) : Prop :=
  ∀ c ∈ E, ¬(point y 0 = (midpoint n c).1 ∧ point y 1 = (midpoint n c).2)

def wire (E : Mark) (x : Site n) (z : Cover) (i : Axis) : Bit :=
  rays (midpoint n) E (index (here x z,i))

def defect (E : Mark) (x : Site n) (z : Cover) (i : Axis) : Bit :=
  (build x false).mark z i + (build x (parity E)).mark z i + wire E x z i

lemma shell_swap (b : Bool) (x : PlanLean2.Site (Square n.val)) (i j : Axis) :
    Disk.Wilson.seam b x i j = Disk.Wilson.seam b x j i := by
  rw [Disk.Wilson.seam,Disk.Wilson.seam,flux_symm b i j]
  split <;> split <;> first | rfl | tauto

lemma ray_swap (c : Lien (Square n.val) → Bit) (x : PlanLean2.Site (Square n.val)) (i j : Axis) :
    bitFace c x i j = bitFace c x j i := by
  unfold bitFace
  abel

lemma off_ordered (E : Mark) (y : Site n) (hy : avoids E y) (i j : Axis) (hij : i < j) :
    Disk.Wilson.seam (parity E) (point y) i j +
      bitFace (rays (midpoint n) E) (point y) i j = Disk.Wilson.seam false (point y) i j := by
  rw [rays_face _ _ _ _ _ hij,chain_face _ _ _ _ _ hij]
  rw [Finset.sum_eq_zero,add_zero]
  intro c hc
  simp [column,delta]
  exact fun _ _ h₁ h₀ => hy c hc ⟨h₀,h₁⟩

lemma off (E : Mark) (y : Site n) (hy : avoids E y) (i j : Axis) (hij : i ≠ j) :
    Disk.Wilson.seam (parity E) (point y) i j +
      bitFace (rays (midpoint n) E) (point y) i j = Disk.Wilson.seam false (point y) i j := by
  rcases hij.lt_or_gt with h|h
  · exact off_ordered E y hy i j h
  · rw [shell_swap,ray_swap,shell_swap false]
    exact off_ordered E y hy j i h

lemma wire_flux (E : Mark) (x : Site n) (z : Cover) (i j : Axis) :
    Window.flux (wire E x) z i j =
      bitFace (rays (midpoint n) E) (point (here x z)) (axesPerm.symm i) (axesPerm.symm j) := by
  have he (y : Site n) (d : Axis) : index (y,d) = (point y,axesPerm.symm d) := rfl
  simp only [Window.flux,wire,here_step,he,point_step,bitFace]

lemma defect_flux (E : Mark) (x : Site n) (z : Cover) (hy : avoids E (here x z))
    (i j : Axis) (hij : i < j) : Window.flux (defect E x) z i j = 0 := by
  have he : Window.flux (defect E x) z i j =
      Window.flux (build x false).mark z i j +
      (Window.flux (build x (parity E)).mark z i j + Window.flux (wire E x) z i j) := by
    unfold Window.flux defect
    abel
  rw [he,wire_flux]
  simp only [Window.flux,Lift.curvature _ _ _ _ hij]
  rw [off E _ hy _ _ (axesPerm.symm.injective.ne hij.ne),bit_twice]

#print axioms defect_flux
end Disk.Engine.Patch81
