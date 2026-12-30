import NuitGazSpinPlat
import NuitDisqueContinu

/-!
A single face in the actual polar frame. The signed defect is
precisely the norm of the local circuit minus the identity.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

lemma gap_local {b : Site n} (hn : 12000 < n.val) {P L : Field n} {J : Site n → U}
    (he : ∀ x ∈ Disk.Cut.box b 1, ∀ i,
      P (x,i) = (J x)⁻¹ * L (x,i) * spin b (x,i) * J (x+step i))
    {i j : Fin 4} (hij : i < j) : defect P b i j = ‖(circuit L b i j : ℍ[ℝ]) - 1‖ := by
  have hb : b ∈ Disk.Cut.box b 1 := by simp [Disk.Cut.box]
  have hs (i : Fin 4) : b+step i ∈ Disk.Cut.box b 1 := by
    change separation b (b+step i) ≤ 1
    rw [separation_comm,separation,add_sub_cancel_left]
    exact pdist_step _
  have hh (x : Site n) (hx : x ∈ Disk.Cut.box b 1) (i : Fin 4) :
      signed b P (x,i) = (J x)⁻¹ * L (x,i) * J (x+step i) := by
    have hu : spin b (x,i) * spin b (x,i) = 1 := by
      rw [spin,← center_mul,Disk.Wilson.bit_twice,center_zero]
    rw [signed,he x hx i,← mul_assoc,← mul_assoc,spin_comm,
      mul_assoc ((J x)⁻¹ * L (x,i)),hu,mul_one]
  have hp (i j : Fin 4) : pair (signed b P) b i j =
      (J b)⁻¹ * pair L b i j * J (b+step i+step j) := by
    rw [pair,hh b hb,hh _ (hs _),pair]
    group
  rw [← signed_gap _ _ (by omega) hb hij,hp,hp,add_right_comm b (step j),rdist,ldist,
    ← rdist _ _ (pair L b j i)⁻¹,mul_inv_cancel,distance,one_coe,circuit]

#print axioms gap_local
end Disk.Quat.Frame
