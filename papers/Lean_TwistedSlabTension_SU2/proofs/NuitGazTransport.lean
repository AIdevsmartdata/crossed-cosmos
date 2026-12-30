import NuitGazRectangle

/-!
Parallel transport by the relative connection. At every square the
reference sign cancels the corresponding sign in the actual field.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
open scoped Classical
set_option maxHeartbeats 650000
variable {n : Side} {x : Site n} {v : Pt} {i j : Dir} {δ : ℝ} {X : Field n}

def move (a b t : U) : U := a⁻¹ * t * b

lemma move_mul (a b c d t : U) : move c d (move a b t) = move (a*c) (b*d) t := by
  unfold move
  group

lemma mul_coe (a b : U) : ((a*b:U) : ℍ[ℝ]) = (a:ℍ[ℝ]) * (b:ℍ[ℝ]) := rfl
lemma inv_coe (a : U) : ((a⁻¹:U) : ℍ[ℝ]) = star (a:ℍ[ℝ]) := rfl
lemma one_coe : ((1:U) : ℍ[ℝ]) = 1 := rfl

lemma distance (a b : U) : dist a b = ‖(a:ℍ[ℝ]) - (b:ℍ[ℝ])‖ :=
  dist_eq_norm (a:ℍ[ℝ]) (b:ℍ[ℝ])

lemma ldist (a b c : U) : dist (a*b) (a*c) = dist b c := by
  rw [distance,distance,mul_coe,mul_coe,← mul_sub,norm_mul,unit_norm,one_mul]

lemma rdist (a b c : U) : dist (a*c) (b*c) = dist a b := by
  rw [distance,distance,mul_coe,mul_coe,← sub_mul,norm_mul,unit_norm,mul_one]

lemma move_dist (a b t u : U) : dist (move a b t) (move a b u) = dist t u :=
  (rdist _ _ _).trans (ldist _ _ _)

lemma move_gap (a b t u : U) : dist (move a b t) u = dist (t*b) (a*u) := by
  rw [← ldist a,move,mul_assoc,mul_inv_cancel_left]

lemma opposite (a b c d t : U) (h : (a:ℍ[ℝ]) = -(c:ℍ[ℝ])) :
    dist (move a b t) (move c d t) = ‖(b:ℍ[ℝ]) + (d:ℍ[ℝ])‖ := by
  simp only [distance,move,mul_coe,inv_coe,h,star_neg,neg_mul]
  rw [show ∀ a b : ℍ[ℝ], -a - b = -(a+b) by intros; abel,norm_neg,← mul_add,norm_mul,norm_mul,norm_star,unit_norm,unit_norm,one_mul,one_mul]

def act (X : Field n) : Action U := fun v i =>
  move (vac (site n v,i)) (X (site n v,i))

lemma per (X : Field n) (i : Dir) : Periodic (act X) i n.val := by
  intro v j
  rw [act,act,site_shift]

lemma duo (X : Field n) (v : Pt) (i j : Dir) (t : U) :
    act X (up v i) j (act X v i t) =
      move (pair vac (site n v) i j) (pair X (site n v) i j) t := by
  rw [act,act,site_up,move_mul,pair,pair]

lemma smooth (hn : 12000 < n.val) (h : Small X δ) : Smooth (act X) (extent n) δ := by
  refine ⟨fun _ _ => move_dist _ _,?_⟩
  intro v i j hij hv t
  have ha := (up_le _ _).trans hv
  have hb : up v j ≤ extent n := (up_le _ _).trans (by rwa [up_up])
  have hc := (up_le _ _).trans ha
  have he : (site n v, ⟨(i,j),hij⟩) ∈ tested n := by
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _,site_body hn hc,?_,?_,?_⟩
    · simpa only [site_up] using site_body hn ha
    · simpa only [site_up] using site_body hn hb
    · simpa only [site_up] using site_body hn hv
  have hw : defect X (site n v) i j ≤ δ := h _ he
  rw [duo,duo]
  by_cases hk : kink (site n v) i j
  · rw [defect,if_pos hk] at hw
    rwa [opposite _ _ _ _ _ (vac_anti _ _ _ hk)]
  · rw [defect,if_neg hk] at hw
    rwa [vac_comm _ i j hij hk,move,move,ldist,distance]

#print axioms smooth
end Disk.Quat.Frame
