import NuitHistoireEtiquette
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 90000
set_option maxRecDepth 2500
variable {n : Side} {y z : Carre.Fine n} {u t : ℝ} {hut : u ≤ t}

variable {g : Site n → G81.El}

lemma replaced_generic (b c : Fin3 Om) (L R : Carre.Link)
    (h : proj Om L * cls Om b * proj Om R = cls Om c) (v w : Carre.Fibre)
    (hw : ∀ k, w k = Carre.linkChange b c L R v k) :
    elt w c = L * elt v b * R :=
  (congrArg (fun f => elt f c) (funext hw)).trans (Carre.elt_linkChange b c L R h v)

lemma replacement (g : Site n → G81.El) (y z : Carre.Fine n) (i : Slot n) (v : V n) (k : Om) :
    replaceAll g y z v (i,k) = Carre.linkChange (label y i) (label z i) (g i.val.1)
      ((g (i.val.1+step i.val.2))⁻¹) (fun a => v (i,a)) k := rfl

namespace FrameMatch
variable (h : FrameMatch g y z) (hn : 4000 < n.val)
include h hn

lemma replaced (v : V n) (i : Slot n) :
    elt (fun a => replaceAll g y z v (i,a)) (label z i) =
      g i.val.1 * elt (fun a => v (i,a)) (label y i) * (g (i.val.1 + step i.val.2))⁻¹ := by
  exact replaced_generic (label y i) (label z i) (g i.val.1)
    ((g (i.val.1 + step i.val.2))⁻¹) (h.on_slot hn i) (fun a => v (i,a))
    (fun a => replaceAll g y z v (i,a)) (replacement g y z i v)

lemma filled (v : V n) :
    Agrees (body n) (Lattice.gauge g (fill y v)) (fill z (replaceAll g y z v)) := by
  intro e h1 h2
  by_cases he : e ∈ free n
  · let i : Slot n := ⟨e,he⟩
    rw [Lattice.gauge,show fill y v e = _ from fill_free y v i,
      show fill z (replaceAll g y z v) e = _ from fill_free z (replaceAll g y z v) i]
    exact (h.replaced hn v i).symm
  · have hh := h.outside e ⟨h1,h2⟩ he
    simpa only [Lattice.gauge,fill_other y v e he,fill_other z _ e he] using hh

#print axioms filled
end FrameMatch
end Disk.Engine.Patch81
