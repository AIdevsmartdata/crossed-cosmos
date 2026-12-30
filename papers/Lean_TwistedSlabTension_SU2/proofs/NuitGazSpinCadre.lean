import NuitGazSpinPlat
import NuitGazSpinTours

/-!
A fixed local frame for the actual spin signs. Its conjugation
is exactly the pair of elementary quaternion rotations determined
by the winding numbers of the two short coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

def transportVac (b : Site n) (z : Cover) : U :=
  travel (lifted b vac) 0 (route 0 z 1)

lemma transport_step (b : Site n) (z : Cover) (i : Fin 4) :
    transportVac b (z+step i) = transportVac b z * lifted b vac (z,i) :=
  (poincare (flat b) z i).symm

lemma transport_zero (b : Site n) : transportVac b 0 = 1 := by
  have he : route (0:Cover) 0 1 = [] := by unfold route axisRoute; simp [straight,allAxes]
  rw [transportVac,he]
  rfl

lemma transport_cycles (b : Site n) (z : Cover) :
    MulAut.conj (transportVac b z) = cycles b z := by
  let d := fun v => MulAut.conj (transportVac b v) * (cycles b v)⁻¹
  have he (v : Cover) (i : Fin 4) : d (v+step i) = d v := by
    unfold d
    rw [transport_step,cycles_step,lifted,map_mul,map_mul,central,one_mul]
    group
  have hz : d 0 = 1 := by
    have hu (i : Fin 4) : wind b 0 i = 0 := by simp [wind,here]
    simp [d,transport_zero,cycles,hu]
  exact mul_inv_eq_one.mp ((const_of_steps d he z).trans hz)

def H (b x : Site n) : U := transportVac b (Lattice.lift (x-b))

lemma conjH (b x : Site n) (u : U) :
    H b x * u * (H b x)⁻¹ = (gi ^ period b x 0 * gj ^ period b x 1) * u *
      (gi ^ period b x 0 * gj ^ period b x 1)⁻¹ := by
  have hh := transport_cycles b (Lattice.lift (x-b))
  rw [cycles,wind_lift,wind_lift] at hh
  exact congrArg (fun c : MulAut U => c u) hh

lemma H_step (b : Site n) {x : Site n} {r : ℕ} (hr : 2*(r+1) < n.val)
    (hx : x ∈ Disk.Cut.box b r) (i : Fin 4) :
    H b x * vac (x,i) = spin b (x,i) * H b (x+step i) := by
  rw [H,H,Disk.Engine.Window.next_lift hr hx,transport_step,lifted,here_at,spin]
  simp only [phase]
  rw [← mul_assoc (center _) (transportVac _ _),center_comm,mul_assoc,← mul_assoc (center _),
    ← center_mul,Disk.Wilson.bit_twice,center_zero,one_mul]

lemma defect_spin (b : Site n) {x : Site n} {r : ℕ} (hr : 2*(r+1) < n.val)
    (hx : x ∈ Disk.Cut.box b r) {i j : Fin 4} (hij : i < j) : defect (spin b) x i j = 0 := by
  let one : Field n := fun _ => 1
  have hw := signed_gap b (spin b) hr hx hij
  have hu : signed b (spin b) = one := by
    funext e
    rw [signed,spin,← center_mul,Disk.Wilson.bit_twice,center_zero]
  rw [hu] at hw
  simpa [pair,one] using hw.symm

#print axioms H_step
#print axioms conjH
end Disk.Quat.Frame
