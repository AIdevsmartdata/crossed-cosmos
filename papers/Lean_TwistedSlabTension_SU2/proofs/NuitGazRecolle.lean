import NuitGazRetour
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 350000
set_option maxRecDepth 8192
variable {n : Side} {X Y : Layers n} {u : ℝ} {P : Field n} {g : Site n → G81.El}
  {y : Carre.Fine n} {v : Disk.Engine.Patch81.V n} {t : Om → Site n → U}

lemma same_outside (he : ∀ a, Extension P (X a) (Y a) (t a) u)
    (e : Bond n) (hf : e ∉ free n) : pack Y e = Disk.Engine.Patch81.flip (pack X) e := by
  rw [Disk.Engine.Patch81.flip,← pack_mark,pack,pack]
  congr 1
  funext a
  exact congrArg liftS ((he a).fixed _ hf)

lemma return_pack (hn : 12000 < n.val)
    (hx : Agrees (body n) (Lattice.gauge g (Disk.Engine.Patch81.fill y v)) (pack X))
    (he : ∀ a, Extension P (X a) (Y a) (t a) u) :
    ∃ w, Agrees (body n) (Lattice.gauge g (Disk.Engine.Patch81.fill (Disk.Engine.Patch81.flip y) w)) (pack Y) := by
  refine ⟨extract (Lattice.gauge g⁻¹ (pack Y)),?_⟩
  intro e h h'
  by_cases hf : e ∈ free n
  · exact return_free hn hx Y e hf
  · have hh := hx e h h'
    rw [Lattice.gauge,fill_other _ _ _ hf] at hh
    rw [Lattice.gauge,fill_other _ _ _ hf,same_outside he e hf,Disk.Engine.Patch81.flip,Disk.Engine.Patch81.flip,← hh]
    rw [← mul_assoc,← sign_comm]
    simp only [mul_assoc]

#print axioms return_pack
end Disk.Quat.Frame
