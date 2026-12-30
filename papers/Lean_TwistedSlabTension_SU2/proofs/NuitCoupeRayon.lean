import YM.RG.History
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

/-! Distance on the torus, with both endpoints of each link included.
The estimate for inspected is the eight-step bound in
YM.Extra.ITERATION_NO_LOSS.Geometry, here using cover walks directly. -/

def box (x : Site n) (r : ℕ) := {y : Site n | separation x y ≤ r}

lemma step_le (s : Step) : pdist (s.vec : Site n) ≤ 1 := by
  unfold Step.vec
  split
  · rw [pdist_neg]; exact pdist_step _
  exact pdist_step _

lemma visits_dist (x : Site n) (w : Walk) {y : Site n} (h : y ∈ visits x w) :
    separation x y ≤ w.length := by
  induction w generalizing x with
  | nil => simp [show y = x by simpa [visits] using h]
  | cons s w ih =>
    rcases List.mem_cons.mp h with rfl|h
    · simp
    have hh : separation x (x+s.vec) ≤ 1 := by
      rw [separation_comm,separation,add_sub_cancel_left]; exact step_le _
    have := (separation_triangle x (x+s.vec) y).trans (Nat.add_le_add hh (ih _ h))
    simpa [Nat.add_comm] using this

lemma visits_wrap (x : Cover) (w : Walk) {y : Cover} (h : y ∈ visits x w) :
    wrap n y ∈ visits (wrap n x) w := by
  induction w generalizing x with
  | nil => simpa [visits] using congrArg (wrap n) (show y=x by simpa [visits] using h)
  | cons s w ih =>
    rcases List.mem_cons.mp h with rfl|h
    · simp [visits]
    have hi := ih _ h
    rw [map_add, wrap_vec] at hi
    exact List.mem_cons_of_mem _ hi

lemma stop_visited (x : Cover) (w : Walk) : stop x w ∈ visits x w := by
  induction w generalizing x with
  | nil => simp [stop,visits]
  | cons d w ih => exact List.mem_cons_of_mem _ (ih _)

lemma stencil_dist (a : Slot) {y : Cover} (h : y ∈ a.stencil) (x : Site n) :
    separation x (wrap n y + x) ≤ a.length := by
  have he : separation x (wrap n y + x) = separation 0 (wrap n y) := by
    rw [separation_comm x, separation_comm 0]
    simp [separation]
  rw [he,← map_zero (wrap n)]
  unfold Slot.stencil at h
  rcases Finset.mem_union.mp h with h | h
  · exact (visits_dist _ _ (visits_wrap _ _ (List.mem_toFinset.mp h))).trans
      (Nat.le_add_right ..)
  · have hh := visits_dist (wrap n 0) _ (visits_wrap _ _ (stop_visited 0 a.walk))
    have hj := visits_dist (wrap n a.offset) _ (visits_wrap _ _ (List.mem_toFinset.mp h))
    exact (separation_triangle _ (wrap n a.offset) _).trans (Nat.add_le_add hh hj)

lemma footprint_dist {k : ℕ} (a : Atom G k) {x y : Site n} (h : y ∈ a.footprint x) :
    separation x y ≤ a.length := by
  obtain ⟨z,hz,rfl⟩ := Finset.mem_image.mp h
  rcases Finset.mem_insert.mp hz with rfl|hz
  · simp
  obtain ⟨i,hi,hu⟩ := Finset.mem_biUnion.mp hz
  exact (stencil_dist _ hu _).trans (Finset.single_le_sum
    (f := fun i => (a.leg i).length) (fun _ _ => Nat.zero_le _) hi)

lemma touch_dist (p : Face (Per n)) {z : Site n} (h : z ∈ touched p) :
    separation p.1 z ≤ 4 := visits_dist _ _ (List.mem_toFinset.mp h)

lemma seen_dist {k : ℕ} (a : Atom G k) {x y : Site n} (h : y ∈ inspected (a.footprint x)) :
    separation x y ≤ a.length + 8 := by
  rcases Finset.mem_union.mp h with h|h
  · exact Nat.le_add_right_of_le (footprint_dist a h)
  obtain ⟨p,_,hp⟩ := Finset.mem_biUnion.mp h
  by_cases hd : Disjoint (a.footprint x) (touched p)
  · simp [hd] at hp
  rw [if_neg hd] at hp
  obtain ⟨u,hu,ht⟩ := Finset.not_disjoint_iff.mp hd
  refine (separation_triangle x u y).trans (Nat.add_le_add (footprint_dist _ hu) ?_)
  refine (separation_triangle u p.1 y).trans ?_
  rw [separation_comm u]
  exact Nat.add_le_add (touch_dist p ht) (touch_dist p hp)

lemma slot_local (a : Slot) {r : ℕ} (hr : a.length ≤ r) (U V : Config G n)
    (x : Site n) (h : Agrees (box x r) U V) : a.atSite U x = a.atSite V x := by
  apply a.covered
  intro e he hf
  unfold expandAt
  refine h _ ((stencil_dist a he x).trans hr) ?_
  have hi := (stencil_dist a hf x).trans hr
  rw [map_add,wrap_step,add_right_comm] at hi
  exact hi

end Disk.Cut
