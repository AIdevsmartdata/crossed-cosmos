import NuitCoupeAtomes
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


lemma adjoint_gap (u : G.El) (x y : G.Color) :
    ‖G.adjoint u x - G.adjoint u y‖ = ‖x - y‖ := by
  rw [← map_sub,Gauge.norm_adjoint]

lemma transfer (U : Config G n) (x : Site n) (w : Walk) (F : Site n → G.Color) {d : ℝ}
    (hd : ∀ y ∈ visits x w, ∀ b : Step, y+b.vec ∈ visits x w →
      ‖G.adjoint (b.read U y) (F (y+b.vec)) - F y‖ ≤ d) :
    ‖G.adjoint (travel U x w) (F (stop x w)) - F x‖ ≤ (w.length : ℝ)*d := by
  induction w generalizing x with
  | nil => simp [travel,stop]
  | cons b w ih =>
    have hv : x+b.vec ∈ visits x (b::w) := by cases w <;> simp [visits]
    have h := hd x (by simp [visits]) b hv
    have hh := ih (x+b.vec) (fun y hy c hc =>
      hd y (List.mem_cons_of_mem _ hy) c (List.mem_cons_of_mem _ hc))
    rw [travel,stop,Gauge.adjoint_mul,List.length_cons,Nat.cast_add,Nat.cast_one,add_mul,one_mul]
    refine (norm_sub_le_norm_sub_add_norm_sub _
      (G.adjoint (b.read U x) (F (x+b.vec))) _).trans ?_
    rw [adjoint_gap]
    exact add_le_add hh h

lemma travel_lift (a : Cover) (w : Walk) (U : Config G n) (x : Site n) :
    travel (expandAt x U) a w = travel U (wrap n a + x) w := by
  induction w generalizing a with
  | nil => rfl
  | cons b w ih =>
    rw [travel,travel,ih,map_add,wrap_vec,add_right_comm (wrap n a)]
    have he : b.read (expandAt x U) a = b.read U (wrap n a + x) := by
      rcases b with ⟨i,_|_⟩ <;> simp [Step.read,Step.used,expandAt,sub_eq_add_neg,add_comm,add_left_comm]
    rw [he]

lemma stop_lift (a : Cover) (w : Walk) (x : Site n) :
    wrap n (stop a w) + x = stop (wrap n a + x) w := by
  induction w generalizing a with
  | nil => rfl
  | cons b w ih =>
    rw [stop,stop,ih,map_add,wrap_vec,add_right_comm (wrap n a)]

lemma slot_path (a : Slot) (U : Config G n) (x : Site n) :
    a.atSite U x = G.adjoint (travel U x a.walk)
      (G.curvature (faceValue U (stop x a.walk,a.plaq))) := by
  unfold Slot.atSite Slot.eval Slot.offset
  rw [travel_lift,face_lift,stop_lift,map_zero,zero_add]


lemma slot_stable {m : ℕ} (a : Slot) (ha : a.length ≤ m) (U : Config G n) (x : Site n)
    (F : Site n → G.Color) {e d : ℝ} (hd0 : 0 ≤ d)
    (he : ∀ y ∈ box x m, ‖G.curvature (faceValue U (y,a.plaq)) - F y‖ ≤ e)
    (hd : ∀ y ∈ box x m, ∀ b : Step, y+b.vec ∈ box x m →
      ‖G.adjoint (b.read U y) (F (y+b.vec)) - F y‖ ≤ d) :
    ‖a.atSite U x - G.curvature (faceValue U (x,a.plaq))‖ ≤ 2*e + m*d := by
  have hw : a.walk.length ≤ m := (Nat.le_add_right _ 4).trans ha
  have hb (y : Site n) (hy : y ∈ visits x a.walk) : y ∈ box x m :=
    (visits_dist _ _ hy).trans hw
  have hh : stop x a.walk ∈ visits x a.walk := by
    suffices ∀ (w : Walk) (z : Site n), stop z w ∈ visits z w from this _ _
    intro w
    induction w with
    | nil => simp [stop,visits]
    | cons b w ih => exact fun z => List.mem_cons_of_mem _ (ih _)
  rw [slot_path]
  have h1 := he _ (hb _ hh)
  have h2 := transfer U x a.walk F (d := d) (fun y hy b ht => hd y (hb _ hy) b (hb _ ht))
  have h3 := he x (by simp [box])
  have h4 := mul_le_mul_of_nonneg_right (Nat.cast_le.mpr hw) hd0
  refine (norm_sub_le_norm_sub_add_norm_sub _
    (G.adjoint (travel U x a.walk) (F (stop x a.walk))) _).trans ?_
  rw [adjoint_gap]
  refine (add_le_add h1 (norm_sub_le_norm_sub_add_norm_sub _ (F x) _)).trans ?_
  rw [norm_sub_rev (F x)]
  linarith only [h2,h3,h4]

#print axioms slot_stable
end Disk.Cut
