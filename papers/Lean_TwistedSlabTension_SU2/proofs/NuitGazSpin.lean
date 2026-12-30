import NuitGazRayonQuat
import NuitGazRelief
import NuitGazClamp

/-!
Physical local signs and the two short-axis winding numbers.
The lift always starts at the centre of the inspection box.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

def spin (b : Site n) (e : Bond n) : U :=
  center ((build b false).mark (Lattice.lift (e.1-b)) e.2)

def signed (b : Site n) (P : Field n) : Field n := fun e => spin b e * P e

def period (b x : Site n) (i : Fin 4) : ℤ :=
  (((b i).val:ℤ)+Lattice.lift (x-b) i-(x i).val) / (n.val:ℤ)

lemma spin_sign (b : Site n) (e : Bond n) : spin b e = 1 ∨ (spin b e : ℍ[ℝ]) = -1 := by
  unfold spin
  rcases bit_cases ((build b false).mark (Lattice.lift (e.1-b)) e.2) with h|h
  · exact Or.inl (h ▸ center_zero)
  · exact Or.inr (h ▸ center_one)

lemma spin_comm (b : Site n) (e : Bond n) (u : U) : spin b e * u = u * spin b e :=
  center_comm _ _

lemma period_eq (b x : Site n) (i : Fin 4) :
    (x i).val + period b x i * (n.val:ℤ) - (b i).val = Lattice.lift (x-b) i := by
  have hh : (n.val:ℤ) ∣ ((b i).val:ℤ)+Lattice.lift (x-b) i-(x i).val := by
    apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mp
    rw [Int.cast_sub,Int.cast_add,Int.cast_natCast,Int.cast_natCast,
      ZMod.natCast_zmod_val,ZMod.natCast_zmod_val]
    have he : (Lattice.lift (x-b) i : Per n) = x i - b i := ZMod.coe_valMinAbs _
    rw [he]; abel
  rw [period,Int.ediv_mul_cancel hh]
  abel

lemma period_bound (b : Site n) {x : Site n} {r : ℕ} (h : x ∈ Disk.Cut.box b r) (i : Fin 4) :
    ((x i).val + period b x i * (n.val:ℤ) - (b i).val).natAbs ≤ r := by
  rw [period_eq]
  exact Disk.Engine.Window.inside_lift h i

lemma period_shift (b : Site n) {x : Site n} {r : ℕ} (hr : 2*(r+1) < n.val)
    (h : x ∈ Disk.Cut.box b r) (i j : Fin 4) :
    (((x+step j : Site n) i).val:ℤ) + period b (x+step j) i * (n.val:ℤ) =
      (x i).val + period b x i * (n.val:ℤ) + if i=j then 1 else 0 := by
  have he := period_eq b (x+step j) i
  have hw := congrFun (Disk.Engine.Window.next_lift hr h j) i
  rw [Pi.add_apply,step_apply] at hw
  rw [hw] at he
  linarith only [he,period_eq b x i]

#print axioms period_shift
end Disk.Quat.Frame
