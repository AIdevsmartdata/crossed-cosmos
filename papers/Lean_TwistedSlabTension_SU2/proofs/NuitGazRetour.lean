import NuitGazDepliage
import NuitGazProlonge
import NuitHistoireBords

/-!
Projecting the extended quaternion layers back into the same
physical core coordinates preserves the entire fixed collar.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 300000
set_option maxRecDepth 8192
variable {n : Side} {X Y : Layers n} {u : ℝ} {P : Field n} {g : Site n → G81.El}
  {y : Carre.Fine n} {v : Disk.Engine.Patch81.V n} {t : Om → Site n → U}

lemma undo_move {G : Type} [Group G] {a b c d : G} (h : a*b*c⁻¹ = d) : a⁻¹*d*c = b := by
  rw [← h]
  group

lemma unmoved {G : Type} [Group G] (a b c : G) : a*(a⁻¹*b*c)*c⁻¹ = b := by group

lemma return_proj (hn : 12000 < n.val)
    (hx : Agrees (body n) (Lattice.gauge g (Disk.Engine.Patch81.fill y v)) (pack X))
    (Y : Layers n) (e : Bond n) (hf : e ∈ free n) :
    proj Om (Lattice.gauge g⁻¹ (pack Y) e) = proj Om (Disk.Engine.Patch81.flip y e) := by
  have hu := free_interior (n:=n) (by omega) hf
  have ha := congrArg (proj Om) (hx e hu.1 hu.2)
  simp only [Lattice.gauge,map_mul,map_inv,fill_proj,pack_proj] at ha
  rw [Lattice.gauge,Pi.inv_apply,Pi.inv_apply,inv_inv,map_mul,map_mul,map_inv,pack_proj,
    Disk.Engine.Patch81.flip,map_mul,sign_proj,one_mul]
  exact undo_move ha

lemma replace_free (Z B : Carre.Fine n) (e : Bond n) (hf : e ∈ free n)
    (hh : proj Om (Z e) = proj Om (B e)) :
    Disk.Engine.Patch81.fill B (extract Z) e = Z e := by
  have hl : label B e = label Z e := congrArg (sectionAt e) hh.symm
  rw [Disk.Engine.Patch81.fill,dif_pos hf,hl]
  exact Carre.elt_readLink (label Z e) (Z e) (section_eq e _).symm

lemma return_free (hn : 12000 < n.val)
    (hx : Agrees (body n) (Lattice.gauge g (Disk.Engine.Patch81.fill y v)) (pack X))
    (Y : Layers n) (e : Bond n) (hf : e ∈ free n) :
    Lattice.gauge g (Disk.Engine.Patch81.fill (Disk.Engine.Patch81.flip y)
      (extract (Lattice.gauge g⁻¹ (pack Y)))) e = pack Y e := by
  have hz := return_proj hn hx Y e hf
  rw [Lattice.gauge,replace_free _ _ _ hf hz,Lattice.gauge,Pi.inv_apply,Pi.inv_apply,inv_inv]
  exact unmoved _ _ _

#print axioms return_free
end Disk.Quat.Frame
