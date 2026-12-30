import NuitCoupeEchantillon
import NuitCoupeRepere
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

open Filter
open scoped Topology

/-- Local comparison data in each of the signed frames of the action. -/
def LocalControl (m : ℕ) (mask : Finset (Site n)) (X : Config G n)
    (f : ℝ → ℝ) (K η : ℝ) : Prop :=
  ∀ s : Signed, chordCost mask X s ≤ 2 * Disk.Axis.polarEnergy f + 0.02 ∧
    uniformFaces mask X s (K / (n.val:ℝ)^2) ∧
    ∀ x ∈ mask, ∀ i : PlaqAxes,
      Cut.Near (pull s 0 X) ((s⁻¹).act x) m i (η / (4*(n.val:ℝ)^2)) (K / (n.val:ℝ)^3)

lemma LocalControl.sampled {K η : ℝ} (h : LocalControl m mask X f K η)
    (hK : 0 ≤ K) (hm : 2*m*K ≤ (n.val:ℝ)*η) : SmoothSample m mask X f K η := by
  intro s
  obtain ⟨hl,hu,hh⟩ := h s
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  refine ⟨hl,hu,fun x hx a ha => ?_⟩
  apply ((hh x hx _).slot (by positivity) a ha rfl).trans
  field_simp
  linarith

lemma LocalControl.close {K η : ℝ} (h : LocalControl m mask X f K η)
    (hK : 0 ≤ K) (hm : 2*m*K ≤ (n.val:ℝ)*η)
    (hw : Q.path.Bounds Q.clip σ C Λ)
    (hu : 0 < η) (hη : Fintype.card PlaqAxes * (C * η)^2 ≤ (0.00001:ℝ))
    (hk : K ≤ Real.exp (σ*m) * η)
    (hs : ∀ s, uniformFaces mask X s (K / (n.val:ℝ)^2) →
      chordCost mask X s ≤ norm (observed mask X s) + 0.02) :
    Close Q m mask X f :=
  close_of_sample hw hu hη hk hs (h.sampled hK hm)

#print axioms LocalControl.close
end Disk.Mode
