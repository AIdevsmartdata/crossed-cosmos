import NuitDisquePavage
import NuitHistoireRay

/-!
Physical window where the lifted coordinates and the chart are
simultaneously valid, with ten extra lattice steps for the loops.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side} {f : ℝ → ℝ} {a K η δ : ℝ} {m : ℕ} {b x : Site n}

structure Window (n : Side) (m : ℕ) (δ : ℝ) : Prop where
  large : 12000 < n.val
  narrow : 10000*(m+10) ≤ n.val
  fine : 3*((m+10:ℕ):ℝ)/n.val < δ

lemma step_inside {r : ℕ} (h : x ∈ Disk.Cut.box b r) (i : Fin 4) :
    x + step i ∈ Disk.Cut.box b (r+1) := by
  change separation b x ≤ r at h
  change separation b (x+step i) ≤ r+1
  apply (separation_triangle b x (x+step i)).trans
  refine Nat.add_le_add h ?_
  rw [separation_comm,separation,add_sub_cancel_left]
  exact pdist_step _

lemma inside {r s : ℕ} (h : x ∈ Disk.Cut.box b r) (hrs : r ≤ s) :
    x ∈ Disk.Cut.box b s := (show separation b x ≤ r from h).trans hrs

lemma npos (n : Side) : 0 < (n.val:ℝ) := by exact_mod_cast n.property

lemma mesh_pos (n : Side) : 0 < (n.val:ℝ)⁻¹ := inv_pos.mpr (npos n)

lemma long_im (x : Site n) : (transversePoint x).im ≠ 0 := by
  change long x 1 ≠ 0
  rcases le_or_gt (x (axesPerm 1)).val (n.val/4) with h|h
  · exact ((long_negative x 1).mpr h).ne
  · exact ((long_positive x 1).mpr h).ne'

namespace Window
variable (h : Window n m δ)
include h

lemma size : 2*(m+10+1) < n.val := by have := h.narrow; omega

lemma spacing : (n.val:ℝ)⁻¹ < δ := by
  apply lt_of_le_of_lt _ h.fine
  rw [← one_div]
  exact div_le_div_of_nonneg_right (by push_cast; linarith [(Nat.cast_nonneg (α := ℝ) m)]) (npos n).le

lemma close (hb : b ∈ Disk.Engine.Patch81.body n) (hx : x ∈ Disk.Cut.box b (m+10)) :
    dist (coords b x) (coords b b) < δ :=
  (coords_near h.large h.narrow hb hx).trans_lt h.fine

lemma shift (hb : b ∈ Disk.Engine.Patch81.body n) (hx : x ∈ Disk.Cut.box b (m+10))
    (i : Fin 4) :
    coords b (x+step i) = slide (coords b x) (direction i) (n.val:ℝ)⁻¹ :=
  coords_step h.large h.narrow hb hx i

lemma transition (hb : b ∈ Disk.Engine.Patch81.body n) (hx : x ∈ Disk.Cut.box b (m+9))
    (i : Fin 4) {j : Bool} (s : Scale f a K η δ) (hz : coords b b ∈ region a (some j)) :
    (Quat.sign j (transversePoint x))⁻¹ * Quat.sign j (transversePoint (x+step i)) =
      ray (x,i) := by
  have hw := inside hx (show m+9 ≤ m+10 by omega)
  have he : (transversePoint x).im ≤ (transversePoint (x+step i)).im := by
    change long x 1 ≤ long (x+step i) 1
    rw [long_axis h.large h.narrow hb hw _ _ (Or.inr rfl)]
    apply le_add_of_nonneg_right
    split <;> positivity
  have hh := s.branch hz (h.close hb hw) (h.close hb (step_inside hx i))
  have hg : center 1 = antipode := Subtype.ext center_one
  rw [jump_sign j (long_im x) (long_im _) he hh,
    ray_formula h.large (long_range h.large h.narrow hb hw),hg]
  rfl

#print axioms transition
end Window
end Disk.Quat.Frame
