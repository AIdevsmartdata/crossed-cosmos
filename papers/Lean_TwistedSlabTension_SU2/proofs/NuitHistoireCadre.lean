import NuitHistoireAdmis
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 110000
set_option maxRecDepth 8192
variable {n : Side} {y z : Carre.Fine n} {u t : ℝ} {hut : u ≤ t}

structure FrameMatch (g : Site n → G81.El) (y z : Carre.Fine n) : Prop where
  fibre : ∀ e ∈ interior n, proj Om (Lattice.gauge g y e) = proj Om (z e)
  outside : ∀ e ∈ interior n, e ∉ free n → Lattice.gauge g y e = z e

variable {g : Site n → G81.El}

theorem matched {v : V n} (ha : Agrees (body n) (Lattice.gauge g (fill y v)) z) :
    FrameMatch g y z := by
  constructor
  · intro e he
    rw [← ha e he.1 he.2]
    simp only [Lattice.gauge,map_mul,fill_proj]
  · intro e he hf
    have hh := ha e he.1 he.2
    simpa only [Lattice.gauge,fill_other y v e hf] using hh

def Central : Prop := ∀ (b : Disk.Wilson.Bit) (u : G81.El), sign b * u = u * sign b

lemma FrameMatch.flipped (h : FrameMatch g y z) (hc : Central) :
    FrameMatch g (flip y) (flip z) := by
  constructor
  · intro e he
    have hh := h.fibre e he
    simp only [Lattice.gauge,flip,map_mul,sign_proj,one_mul] at hh ⊢
    exact hh
  · intro e he hf
    unfold flip
    rw [← h.outside e he hf]
    simp only [Lattice.gauge]
    rw [← mul_assoc (g e.1) (sign (cross 0 e)),← hc (cross 0 e) (g e.1)]
    simp only [mul_assoc]

#print axioms FrameMatch.flipped
end Disk.Engine.Patch81
