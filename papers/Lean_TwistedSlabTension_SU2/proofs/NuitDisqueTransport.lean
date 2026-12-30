import NuitDisqueVariation

/-!
Variation of a transported slot in the actual Wilson gauge. The
curvature is a contraction for the normalized matrix chord. Transport
adds twice the length of the walk to the four face steps.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG YM.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000

variable (G : Gauge)

lemma matrix_step (u v : G.El) :
    ‖G.mat u - G.mat v‖ / G.colorScale = step G u v := by
  rw [← Gauge.frob_mul_eq _ (G.mat v⁻¹) (G.mat_mul_star _),sub_mul,
    ← G.mat_mul,← G.mat_mul,mul_inv_cancel,G.mat_one]
  rfl

lemma curvature_step (u v : G.El) :
    ‖G.curvature u - G.curvature v‖ ≤ step G u v := by
  have hh : G.mat u - G.mat u⁻¹ - (G.mat v - G.mat v⁻¹) =
      (G.mat u - G.mat v) - (G.mat u⁻¹ - G.mat v⁻¹) := by abel
  unfold Gauge.curvature
  rw [← map_sub,← smul_sub,hh]
  apply (G.project_norm _).trans
  rw [norm_smul,Real.norm_of_nonneg (by norm_num : (0:ℝ) ≤ 1/2)]
  have he := div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left (norm_sub_le (G.mat u-G.mat v) (G.mat u⁻¹-G.mat v⁻¹))
      (show (0:ℝ) ≤ 1/2 by norm_num)) G.colorScale_pos.le
  exact he.trans_eq (by
    rw [mul_add,add_div,mul_div_assoc,mul_div_assoc,matrix_step,matrix_step,step_inv]
    ring)

variable {G} {R : Type*} [CommRing R] {r : ℝ} {U V : Links R G.El}

lemma change_read (h : ∀ e, step G (U e) (V e) ≤ r) (d : Step) (x : Four R) :
    step G (d.read U x) (d.read V x) ≤ r := by
  unfold Step.read
  split
  · rw [step_inv]; exact h _
  · exact h _

lemma change_travel (h : ∀ e, step G (U e) (V e) ≤ r) (w : Walk) (x : Four R) :
    step G (travel U x w) (travel V x w) ≤ w.length * r := by
  induction w generalizing x with
  | nil => simp [travel,step]
  | cons d w ih =>
    rw [travel,travel]
    exact (step_mul G _ _ _ _).trans ((add_le_add (change_read h d x) (ih _)).trans_eq
      (by simp; ring))

lemma change_face (h : ∀ e, step G (U e) (V e) ≤ r) (p : Face R) :
    step G (faceValue U p) (faceValue V p) ≤ 4*r := by
  unfold faceValue
  exact (change_travel h _ _).trans_eq (by simp [square])

lemma change_pull (h : ∀ e, step G (U e) (V e) ≤ r) (s : Signed) (b : Four R)
    (e : Edge (Four R)) : step G (pull s b U e) (pull s b V e) ≤ r :=
  change_read h _ _

variable {n : Side} {X Y : Config G n}

lemma change_slot (h : ∀ e, step G (X e) (Y e) ≤ r) (a : Slot) (x : Site n) :
    ‖a.atSite X x - a.atSite Y x‖ ≤ (2*a.walk.length + 4:ℝ)*r := by
  have hh : ∀ e, step G (expandAt x X e) (expandAt x Y e) ≤ r := fun _ => h _
  have ht := change_travel hh a.walk 0
  have hf := change_face hh (a.offset,a.plaq)
  unfold Slot.atSite Slot.eval
  rw [← G.curvature_conjugate,← G.curvature_conjugate]
  refine (curvature_step G _ _).trans ((step_mul G _ _ _ _).trans ?_)
  rw [step_inv]
  exact (add_le_add ((step_mul G _ _ _ _).trans (add_le_add ht hf)) ht).trans_eq (by ring)

#print axioms change_slot
end Disk.Collar
