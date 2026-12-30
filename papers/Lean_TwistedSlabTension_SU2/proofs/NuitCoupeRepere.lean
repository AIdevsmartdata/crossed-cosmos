import NuitCoupeTransport
import YM.Next.FLUCTUATIONS.Charts
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def Near (U : Config G n) (x : Site n) (m : ℕ) (i : PlaqAxes) (e d : ℝ) : Prop :=
  ∃ (g : Site n → G.El) (v : G.Color),
    (∀ y ∈ box x m, ‖G.curvature (faceValue (Lattice.gauge g U) (y,i)) - v‖ ≤ e) ∧
    ∀ y ∈ box x m, ∀ b : Step, y+b.vec ∈ box x m →
      ‖G.adjoint (b.read (Lattice.gauge g U) y) v - v‖ ≤ d

namespace Near

variable {U : Config G n} {x : Site n} {m : ℕ} {i : PlaqAxes} {e d r D : ℝ}

lemma flat (hd : 0 ≤ d)
    (h : ∀ y ∈ box x m, G.chord (faceValue U (y,i)) ≤ e) :
    Near U x m i e d := by
  refine ⟨fun _ => 1,0,?_,?_⟩
  · intro y hy
    simp only [face_gauge,one_mul,inv_one,mul_one,sub_zero]
    exact (G.curvature_norm _).trans (h y hy)
  · intro y _ b _
    simpa only [map_zero,sub_zero,norm_zero] using hd

lemma framed (g : Site n → G.El) (v : G.Color)
    (h : ∀ y ∈ box x m, ‖G.curvature (faceValue (Lattice.gauge g U) (y,i)) - v‖ ≤ e)
    (hl : ∀ y ∈ box x m, ∀ b : Step, y+b.vec ∈ box x m →
      G.chord (b.read (Lattice.gauge g U) y) ≤ r)
    (hv : ‖v‖ ≤ D) (hw : 2*G.colorScale*r*D ≤ d) :
    Near U x m i e d := by
  refine ⟨g,v,h,fun y hy b hb => ?_⟩
  have hp := G.colorScale_pos
  exact (YM.Next.Fluctuations.adjoint_norm_sub _ _).trans ((mul_le_mul
    (mul_le_mul_of_nonneg_left (hl y hy b hb) (by positivity)) hv
    (norm_nonneg _) (mul_nonneg (by positivity)
      ((G.chord_nonneg _).trans (hl y hy b hb)))).trans hw)

lemma slot (h : Near U x m i e d) (hd : 0 ≤ d) (a : Slot)
    (ha : a.length ≤ m) (hi : a.plaq = i) :
    ‖a.atSite U x - G.curvature (faceValue U (x,i))‖ ≤ 2*e + m*d := by
  subst i
  obtain ⟨g,v,he,ht⟩ := h
  have hh := slot_stable a ha (Lattice.gauge g U) x (fun _ => v) hd he ht
  rw [slot_gauge, face_gauge,Gauge.curvature_conjugate,adjoint_gap] at hh
  exact hh

end Near
#print axioms Near.slot
end Disk.Cut
