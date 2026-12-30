import NuitCoupeCouleur
import YM.Work.E05
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

def uniformFaces (mask : Finset (Site n)) (X : Config G n) (s : Signed) (b : ℝ) :=
  ∀ x ∈ mask, ∀ i : PlaqAxes, G.chord (faceValue (pull s 0 X) ((s⁻¹).act x,i)) ≤ b

lemma count (mask : Finset (Site n)) (F : Site n → PlaqAxes → ℝ)
    {w : ℝ} (hw : 0 ≤ w) (hb : ∀ x ∈ mask, ∀ i, F x i ≤ w) :
    (∑ x ∈ mask, ∑ i, F x i) ≤ (n.val:ℝ)^4 * (Fintype.card PlaqAxes * w) := by
  refine (Finset.sum_le_sum (fun x hx => Finset.sum_le_sum (fun i _ => hb x hx i))).trans ?_
  simp only [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]
  have hc := Finset.card_le_univ mask
  rw [site_card] at hc
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast hc) (by positivity)

lemma chord_residual {κ b : ℝ} (hκ : 0 ≤ κ) {s : Signed}
    (hu : ∀ v : G.El, G.chord v ≤ b → G.chord v^2 - κ * G.chord v^4 ≤ ‖G.curvature v‖^2)
    (hb : uniformFaces mask X s b) :
    chordCost mask X s - norm (observed mask X s) ≤
      (n.val:ℝ)^4 * (Fintype.card PlaqAxes * (κ * b^4)) := by
  rw [observe_eq]
  unfold chordCost
  simp only [← Finset.sum_sub_distrib]
  apply count _ _ (by positivity)
  intro x hx i
  have hp := hb x hx i
  apply (sub_le_comm.mp (hu _ hp)).trans
  exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (G.chord_nonneg _) hp 4) hκ

lemma short_residual {b e : ℝ} {s : Signed} (h : Q.path.Bounds Q.clip σ C Λ)
    (hb : uniformFaces mask X s b) (he : 0 ≤ e)
    (hm : b ≤ Real.exp (σ*m) * e)
    (ht : ∀ x ∈ mask, ∀ a : Slot, a.length ≤ m →
      ‖a.atSite (pull s 0 X) ((s⁻¹).act x) - sample X s x a.plaq‖ ≤ e) :
    norm (error (ideal Q.path (observed mask X s)) (values Q m mask X s)) ≤
      (n.val:ℝ)^4 * (Fintype.card PlaqAxes * (C * e)^2) := by
  rw [error_eq]
  apply count _ _ (by positivity)
  intro x hx i
  have hh (j : PlaqAxes) : ‖sample X s x j‖ ≤ b :=
    (G.curvature_norm _).trans (hb x hx j)
  exact pow_le_pow_left₀ (_root_.norm_nonneg _)
    (Cut.row_estimate h _ _ _ he hh hm (ht x hx) i) _

#print axioms short_residual
end Disk.Mode
