import NuitHistoireBoite
import NuitGazFibre
import NuitDisqueBorel
import NuitDisqueEntree

/-!
Physical collar coordinates. Keep the quotient on every link and
the exterior continuous links. Only the continuous core variables are
integrated out. The section agrees with the untwisted seam on its class.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 350000
set_option maxRecDepth 8192
variable {n : Side}

def sectionAt (e : Bond n) (p : YM.Copies.Part Om) : Fin3 Om :=
  if cls Om (standard e) = p then standard e else (cls_surj Om p).choose

lemma section_eq (e : Bond n) (p : YM.Copies.Part Om) : cls Om (sectionAt e p) = p := by
  unfold sectionAt
  split
  · assumption
  · exact (cls_surj Om p).choose_spec

lemma section_standard (e : Bond n) : sectionAt e (cls Om (standard e)) = standard e :=
  if_pos rfl

def label (y : Carre.Fine n) (e : Bond n) := sectionAt e (proj Om (y e))

def extract (y : Carre.Fine n) : V n :=
  fun i => Carre.readLink (label y i.1) (y i.1) i.2

def fill (y : Carre.Fine n) (v : V n) : Carre.Fine n :=
  fun e => if he : e ∈ free n then elt (fun a => v (⟨e,he⟩,a)) (label y e) else y e

lemma fill_free (y : Carre.Fine n) (v : V n) (e : Slot n) :
    fill y v e = elt (fun a => v (e,a)) (label y e) := by
  simp only [fill,dif_pos e.property]

lemma fill_other (y : Carre.Fine n) (v : V n) (e : Bond n) (he : e ∉ free n) :
    fill y v e = y e := dif_neg he

lemma fill_proj (y : Carre.Fine n) (v : V n) (e : Bond n) :
    proj Om (fill y v e) = proj Om (y e) := by
  unfold fill
  split
  · rw [proj_elt, label, section_eq]
  · rfl

lemma fill_extract (y : Carre.Fine n) : fill y (extract y) = y := by
  funext e
  by_cases he : e ∈ free n
  · simp only [fill,dif_pos he,extract]
    exact Carre.elt_readLink (label y e) (y e) (section_eq e (proj Om (y e))).symm
  · exact fill_other _ _ _ he

lemma extract_fill (y : Carre.Fine n) (v : V n) : extract (fill y v) = v := by
  funext i
  change Carre.readLink (label (fill y v) i.1) (fill y v i.1) i.2 = _
  rw [show label (fill y v) i.1 = label y i.1 by unfold label; rw [fill_proj],fill_free,Carre.readLink_elt]

#print axioms fill_extract
end Disk.Engine.Patch81
