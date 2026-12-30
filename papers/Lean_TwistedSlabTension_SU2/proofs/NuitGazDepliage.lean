import NuitGazSpin
import NuitGazTransformation
import NuitCoupeDiagonale
import NuitHistoireSection

/-!
Physical interpretation of a family of 81 quaternion connections.
A compatible field is gauge equivalent on the entire body to a
family in the common finite section.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies YM.Copies.L7 Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side}

abbrev Layers (n : Side) := Om → Field n
def pack (X : Layers n) : Carre.Fine n :=
  fun e => elt (fun a => liftS (X a e)) (standard e)

lemma lift_center (s : Disk.Wilson.Bit) : liftS (center s) = Disk.Wilson.center s := by
  rcases bit_cases s with rfl | rfl
  · rw [center_zero,map_one,Disk.Wilson.center_zero]
  · rw [Disk.Wilson.center_one]
    apply S.mat_injective
    change ChartRepresentation.mat (center 1:ℍ[ℝ]) = -1
    rw [center_one]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [ChartRepresentation.mat] <;> apply Complex.ext <;> simp

lemma pack_proj (X : Layers n) (e : Bond n) :
    proj Om (pack X e) = cls Om (standard e) := proj_elt _ _ _

lemma pack_mark (X : Layers n) (e : Bond n) :
    pack (fun a => marked (X a)) e = Disk.Engine.Patch81.sign (cross 0 e) * pack X e := by
  rw [pack,pack,sign_times]
  simp only [marked,ray,map_mul,lift_center]

lemma lift_finite (b : YM.Copies.Part Om) : ∃ t : G81.El, proj Om t = b := by
  obtain ⟨a,ha⟩ := cls_surj Om b
  exact ⟨elt 1 a,ha⟩

lemma pack_compatible (y : Carre.Fine n) (hy : compatible y) :
    ∃ (g : Site n → G81.El) (X : Layers n),
      Agrees (body n) (Lattice.gauge g y) (pack X) := by
  obtain ⟨k,hk⟩ := hy
  choose g hg using fun x => lift_finite (k x)⁻¹
  let Z := Lattice.gauge g y
  let X : Layers n := fun a e =>
    ChartRepresentation.isoSU2.symm (Carre.readLink (standard e) (Z e) a)
  refine ⟨g,X,?_⟩
  intro e h h'
  have hz : proj Om (Z e) = cls Om (standard e) := by
    unfold Z Lattice.gauge
    rw [map_mul,map_mul,map_inv,hg,hg,hk e ⟨h,h'⟩]
    group
  have he (a : Om) : liftS (X a e) = Carre.readLink (standard e) (Z e) a :=
    MulEquiv.apply_symm_apply ChartRepresentation.isoSU2 _
  rw [pack,funext he,Carre.elt_readLink _ _ hz]

def signs (b : Site n) : Site n → G81.El :=
  fun x => (build b false).frame (Lattice.lift (x-b))

def liftedLayer (b : Site n) (X : Layers n) : Carre.Fine n :=
  fun e => emb Om (fun a => liftS (signed b (X a) e))

lemma lift_pack (b : Site n) (X : Layers n) {r : ℕ} (hr : 2*(r+1) < n.val)
    (e : Bond n) (he : e.1 ∈ Disk.Cut.box b r) :
    Lattice.gauge (signs b) (pack X) e = liftedLayer b X e := by
  obtain ⟨x,i⟩ := e
  let z := Lattice.lift (x-b)
  let T := build b false
  let V := fun a => liftS (X a (x,i))
  have hs : here b z = x := by rw [here]; unfold z; rw [wrap_lift,sub_add_cancel]
  have hw : T.code (z+step i) = T.code z + standard (x,i) := by
    rw [T.next,hs]; rfl
  change T.frame z * elt V (standard (x,i)) * (T.frame (Lattice.lift (x+step i-b)))⁻¹ = _
  rw [Disk.Engine.Window.next_lift hr he, Lift.frame,Lift.frame]
  change elt 1 (T.code z) * elt V (standard (x,i)) * (elt 1 (T.code (z+step i)))⁻¹ = _
  rw [hw,elt_transport,liftedLayer]
  congr 1
  funext a
  rw [T.untranslated,sub_zero,signed,spin,map_mul,lift_center]
  have hw' : sg (T.code z) (standard (x,i)) = T.phase z i := by rw [Lift.phase,hs]; rfl
  rw [hw']
  exact congrArg (fun u => u * V a) (bit_center (T.phase z i)).symm

#print axioms pack_compatible
#print axioms lift_pack
end Disk.Quat.Frame
