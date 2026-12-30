import NuitHistoireSection
import NuitHistoireBords
import NuitDisqueJauge

/-!
The section of a finite link need not commute with the gauge action.
On the free links we therefore transport the continuous variables by
the actual change between the two fibres. Each change preserves Haar.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 130000
set_option maxRecDepth 8192
variable {n : Side} {y z : Carre.Fine n} {u t : ℝ} {hut : u ≤ t}

lemma compatible_of_agrees (ha : Agrees (body n) y z) (hy : compatible y) :
    compatible z := by
  obtain ⟨g,hg⟩ := hy
  exact ⟨g,fun e he => (congrArg (proj Om) (ha e he.1 he.2).symm).trans (hg e he)⟩

lemma compatible_gauge (g : Site n → G81.El) (hy : compatible y) :
    compatible (Lattice.gauge g y) := by
  obtain ⟨k,hk⟩ := hy
  refine ⟨fun x => proj Om (g x) * k x,fun e he => ?_⟩
  simp only [Lattice.gauge,map_mul,map_inv,hk e he,mul_inv_rev,mul_assoc]

lemma pass_of_agrees (ha : Agrees (body n) y z) (hy : pass u y) : pass u z := by
  refine ⟨compatible_of_agrees ha hy.1,fun f hf => ?_⟩
  have hh := (Finset.mem_filter.mp hf).2
  obtain ⟨h0,h1,h2,h12⟩ := hh
  have h21 : f.1 + step f.2.val.2 + step f.2.val.1 ∈ body n := by
    rw [add_right_comm]; exact h12
  have he : faceValue y f = faceValue z f := by
    rw [faceValue,faceValue,face_eq,face_eq,ha (f.1,f.2.val.1) h0 h1,
      ha (f.1,f.2.val.2) h0 h2,ha (f.1+step f.2.val.1,f.2.val.2) h1 h12,
      ha (f.1+step f.2.val.2,f.2.val.1) h2 h21]
  rw [← he]
  exact hy.2 f hf

lemma pass_gauge (g : Site n → G81.El) (hy : pass u y) : pass u (Lattice.gauge g y) := by
  refine ⟨compatible_gauge g hy.1,fun f hf => ?_⟩
  rw [face_gauge,Gauge.chord_conj]
  exact hy.2 f hf

lemma undo (g : Site n → G81.El) (U : Carre.Fine n) :
    Lattice.gauge (fun x => (g x)⁻¹) (Lattice.gauge g U) = U := by
  funext e
  simp only [Lattice.gauge,inv_inv]
  group

lemma pass_move (g : Site n → G81.El) (ha : Agrees (body n) (Lattice.gauge g y) z) :
    pass u z ↔ pass u y := by
  constructor
  · intro hz
    have hg := pass_of_agrees (u := u) (y := z) (z := Lattice.gauge g y)
      (fun e he hf => (ha e he hf).symm) hz
    simpa only [undo] using pass_gauge (fun x => (g x)⁻¹) hg
  · exact fun hy => pass_of_agrees ha (pass_gauge g hy)

#print axioms pass_move
end Disk.Engine.Patch81
