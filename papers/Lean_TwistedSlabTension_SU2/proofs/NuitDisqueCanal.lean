import NuitDisqueEcart
import NuitDisquePerturbation

/-!
Comparison between the actual short rows in each signed channel
and the leading curvature array. Errors are squared Euclidean norms
over the retained sites, colours and face orientations.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000

variable {G : Gauge} {n : Side}
abbrev ArrayIndex (G : Gauge) (mask : Finset (Site n)) := ↥mask × G.ColorIndex
abbrev Array (G : Gauge) (mask : Finset (Site n)) :=
  ArrayIndex G mask → PlaqAxes → ℝ

def chordCost (mask : Finset (Site n)) (X : Config G n) (s : Signed) :=
  ∑ x ∈ mask, ∑ i : PlaqAxes, G.chord (faceValue (pull s 0 X) ((s⁻¹).act x,i)) ^ 2

def values (Q : Rep G n) (m : ℕ) (mask : Finset (Site n)) (X : Config G n) (s : Signed) :
    Array G mask :=
  fun a i => shortRow Q.path m (pull s 0 X) ((s⁻¹).act a.1.val,i) a.2

lemma values_norm (Q : Rep G n) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) (s : Signed) :
    norm (values Q m mask X s) =
      ∑ x ∈ mask, ∑ i : PlaqAxes, ‖shortRow Q.path m (pull s 0 X) ((s⁻¹).act x,i)‖^2 := by
  unfold norm values
  rw [Fintype.sum_prod_type,← Finset.sum_attach mask]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => by simp [EuclideanSpace.norm_sq_eq]

def channel (Q : Rep G n) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) (s : Signed) :=
  ∑ x ∈ mask, Q.beta * ∑ i : PlaqAxes,
    shortBase Q.path Q.clip Q.p m (pull s 0 X) ((s⁻¹).act x,i)

lemma channel_upper (Q : Rep G n) (hb : 0 ≤ Q.beta) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) (s : Signed) :
    channel Q m mask X s ≤ Q.beta/2 *
      (Q.clip.direct * chordCost mask X s + norm (values Q m mask X s)) := by
  unfold channel chordCost
  rw [values_norm,Finset.mul_sum,← Finset.sum_add_distrib,Finset.mul_sum]
  refine Finset.sum_le_sum fun x _ => ?_
  rw [Finset.mul_sum,Finset.mul_sum,← Finset.sum_add_distrib,Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  apply (mul_le_mul_of_nonneg_left (base_upper _ _ _ _ _ _) hb).trans_eq
  unfold freeBase
  rw [G.chord_price]
  ring

lemma average_channel (Q : Rep G n) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) {a : ℝ} (h : ∀ s, channel Q m mask X s ≤ a) :
    kinetic Q m mask X ≤ a := by
  unfold kinetic mainSite
  rw [← Finset.mul_sum,Finset.sum_comm]
  have hc : (Fintype.card Signed : ℝ) ≠ 0 := by positivity
  apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum (fun s _ => h s))
    (by positivity : 0 ≤ (Fintype.card Signed : ℝ)⁻¹)).trans_eq
  simp [hc]

theorem kinetic_upper (Q : Rep G n) (hb : 0 ≤ Q.beta) (hm : Q.path.metric_zero Q.clip)
    (m : ℕ) (mask : Finset (Site n)) (X : Config G n) {t : ℝ}
    (h : ∀ s, ∃ (x : Array G mask) (a d e : ℝ), 0 < a ∧
      chordCost mask X s ≤ norm x + d ∧
      norm (error (ideal Q.path x) (values Q m mask X s)) ≤ e ∧
      Q.beta/2 * ((1+a)*norm x + Q.clip.direct*d + (1+a⁻¹)*e) ≤ t) :
    kinetic Q m mask X ≤ t := by
  refine average_channel Q m mask X fun s => ?_
  obtain ⟨x,a,d,e,ha,hd,he,hb'⟩ := h s
  exact (channel_upper Q hb m mask X s).trans
    ((mul_le_mul_of_nonneg_left (upper hm x _ ha hd he) (by positivity)).trans hb')

#print axioms kinetic_upper
end Disk.Mode
