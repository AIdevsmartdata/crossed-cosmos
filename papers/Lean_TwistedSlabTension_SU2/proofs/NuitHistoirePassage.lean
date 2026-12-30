import NuitHistoireFibre
import NuitHistoireRemplit
import NuitGazHaar
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 350000
set_option maxRecDepth 8192
variable {n : Side} {y z : Carre.Fine n} {u t : ℝ} {hut : u ≤ t}

variable {g : Site n → G81.El}

lemma links_pres {E : Type} [Fintype E] (T : E → Carre.Fibre → Carre.Fibre)
    (ht : ∀ i, MeasurePreserving (T i) (haarΩ Om) (haarΩ Om)) :
    MeasurePreserving (fun (v : E × Om → S.El) (j : E × Om) => T j.1 (fun k => v (j.1,k)) j.2)
      (coreHaar (E × Om)) (coreHaar (E × Om)) := by
  have he := PlanLean2.mesure_tableau S.probHaar E Om
  exact he.symm.comp ((measurePreserving_pi _ _ ht).comp he)

namespace FrameMatch
variable (h : FrameMatch g y z) (hn : 4000 < n.val)
include h hn

lemma pres : MeasurePreserving (replaceAll g y z) (coreHaar (I n)) (coreHaar (I n)) := by
  apply links_pres (replaceLink g y z)
  intro e
  exact Carre.linkChange_pres (label y e) (label z e) (g e.val.1)
    (g (e.val.1 + step e.val.2))⁻¹ (h.on_slot hn e)

def rechart (A : Action n) (u t : ℝ) (hut : u ≤ t) :
    Core.Change (A.D u t hut) y z where
  act := replaceAll g y z
  pres := h.pres hn
  tight v := pass_move g (h.filled hn v)
  loose v := pass_move g (h.filled hn v)
  action v _ := (A.localize _ _ (h.filled hn v)).symm.trans (A.gauge g _)

end FrameMatch

theorem same_coord (A : Action n) (hn : 4000 < n.val) (hc : Central)
    (u t : ℝ) (hut : u ≤ t) {v : V n}
    (ha : Agrees (body n) (Lattice.gauge g (fill y v)) z) :
    (A.D u t hut).Same (some (y,v)) (some (z,extract z)) := by
  have h := matched ha
  have he : extract z = replaceAll g y z v := by
    funext i
    have h1 := free_interior hn i.1.property
    have hh := ha i.1 h1.1 h1.2
    change Carre.readLink (label z i.1) (z i.1) i.2 = _
    rw [← hh]
    unfold Lattice.gauge
    rw [fill_free]
    rfl
  rw [he]
  exact Core.Same.some _ _ _ (h.rechart hn A u t hut) ((h.flipped hc).rechart hn A u t hut)

#print axioms same_coord
end Disk.Engine.Patch81
