import NuitCoupePassage
import NuitDisqueCharges
import NuitHistoireCartes
import NuitDisqueResiduel

/-!
The assembly is performed on one common Wilson history. The codimension-two
filling and the modification in the annulus use the same observation mesh.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

open Disk.Quat.Frame Disk.Engine.Patch81
variable {s : Sheet G81} {D : Rolls s} {M C : ℝ} {f : ℝ → ℝ}

theorem layouts81 (θ : Protection D) (hM : 0 < M) (hC : 0 < C) (k d : ℕ)
    (ext : PhysicalExtension) (hf : Collar.SmoothDisk f) (ready : Disk.Quat.Frame.Ready f) :
    HasLayouts θ M C k d := by
  intro q hq
  filter_upwards [prepare81 θ hM hC k d ext hf ready hq] with B he
  intro b h H E pf J hj
  have hh : h ≤ J := (le_max_left _ _).trans hj
  obtain ⟨hb,hut,m,Λ,g,ha⟩ := he b h H E pf J hh
  have hc : Cut.Confined (H.rep J 0 h) (gasZ81 H J) q
      (Cut.extent (s.profile s.first) * Real.log (81*B)) m := by
    rw [g.exactLength]
    exact g.control.confined
  have hr : Patch81.room (H.rep J 0 h) m := g.room
  exact Patch81.exists_layout (H := H) (h := h) (J := J) hc hr hut
    (g.stable hb (tileAction hc hr) hut (fun _ => rfl) ha)

theorem disk81 (ext : PhysicalExtension) (hf : Collar.SmoothDisk f)
    (ready : Disk.Quat.Frame.Ready f) : ∀ (s : Sheet G81) (D : Rolls s) (θ : Protection D) 
      (M C : ℝ) (k : ℕ), 0 < M → 0 < C →
      ∃ m : ℕ, Disk.Realized (family81 θ M C k m Disk.Engine.reading) := by
  intro s D θ M C k hM hC
  exact ⟨cellPeriod s, ((layouts81 θ hM hC k _ ext hf ready).base hM hC
    (period_spec s).1).realized hM hC⟩

#print axioms layouts81
#print axioms disk81
end Disk.Engine
