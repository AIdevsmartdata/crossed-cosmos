import NuitGazSections

/-!
Two successive hat averages retain the order of the gradient bound.
The first average does not enlarge the discrepancy in the second
short direction.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {i j : Fin 4} {v : Pt} {δ : ℝ} {X : Field n}

def chart (n : Side) (v : Pt) :=
  v ≤ extent n ∧ v 0 ≤ n.val ∧ v 1 ≤ n.val

lemma chart_le {w : Pt} (h : chart n v) (hw : w ≤ v) : chart n w :=
  ⟨hw.trans h.1,(hw 0).trans h.2.1,(hw 1).trans h.2.2⟩

namespace Section
variable (S : Section X δ)

def first := blend 0 n.val S.f
def second := blend 1 n.val S.first

lemma first_diff (hv : up v j ≤ extent n) (h : up v j 0 ≤ n.val) :
    dist (transport X v j (S.first v)) (S.first (up v j)) ≤ 206*(n.val:ℝ)*δ := by
  have he := stays hv (show (0:Dir)<2 by decide) h
  have hd := S.diff (go v 0 n.val) j (by rwa [← go_up])
  refine (blend_err n.property (((up_le v j) 0).trans h) (cov X) (torus X 0)
    (S.diff _ j hv) hd (S.shift _ _ (by decide) he)).trans ?_
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have key (z : ℝ) (hz : 0 < z) : 6*z*δ + 200*z^2*δ/z ≤ 206*z*δ := by field_simp; linarith
  exact key _ hn

lemma first_shift (hv : chart n v) :
    dist (S.first (go v 1 n.val)) (S.first v) ≤ 200*(n.val:ℝ)^2*δ := by
  have ht : (v 0:ℝ)/n.val ≤ 1 :=
    (div_le_one (by positivity)).mpr (by exact_mod_cast hv.2.1)
  have he : go v 1 n.val 0 = v 0 := by simp [go]
  have hw := within_shift hv.1 (show (0:Dir)<2 by decide) hv.2.1
    (show (1:Dir)<2 by decide) hv.2.2 (by decide)
  unfold first blend
  rw [he,go_comm]
  exact mix_dist (by positivity) ht (S.shift _ _ (by decide) (stays hv.1 (by decide) hv.2.2))
    (S.shift _ _ (by decide) hw)

lemma second_diff (hv : chart n (up v j)) :
    dist (transport X v j (S.second v)) (S.second (up v j)) ≤ 406*(n.val:ℝ)*δ := by
  have he := stays hv.1 (show (1:Dir)<2 by decide) hv.2.2
  have hd := S.first_diff (v:=go v 1 n.val) (j:=j) (by rwa [← go_up])
    (by rw [← go_up]; simpa [go] using hv.2.1)
  refine (blend_err n.property (((up_le v j) 1).trans hv.2.2) (cov X) (torus X 1)
    (S.first_diff hv.1 hv.2.1) hd (S.first_shift hv)).trans ?_
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have key (z : ℝ) (hz : 0 < z) : 206*z*δ + 200*z^2*δ/z ≤ 406*z*δ := by field_simp; linarith
  exact key _ hn

lemma second_norm (hv : chart n v) (h : 1000*(n.val:ℝ)^2*δ ≤ 1) :
    1/2 ≤ ‖S.second v‖ := by
  have h₀ : dist (S.first v) (S.f v) ≤ 200*(n.val:ℝ)^2*δ :=
    blend_close n.property hv.2.1 (S.shift _ _ (by decide) (stays hv.1 (by decide) hv.2.1))
  have h₁ : dist (S.second v) (S.first v) ≤ 200*(n.val:ℝ)^2*δ :=
    blend_close n.property hv.2.2 (S.first_shift hv)
  have he := (dist_triangle _ _ _).trans (add_le_add h₁ h₀)
  rw [dist_eq_norm] at he
  have ht := (abs_norm_sub_norm_le _ _).trans he
  rw [S.norm] at ht
  linarith only [h,(abs_le.mp ht).1]

lemma second_same (hi : i < 2) (hv : v i = 0) : S.second (go v i n.val) = S.second v := by
  rcases (show i = 0 ∨ i = 1 by omega) with rfl | rfl
  · exact blend_other (by decide) (blend_same n.property hv)
      (blend_same n.property (by simp [go,hv]))
  · exact blend_same n.property hv

def gauge (x : Site n) : U := unit (S.second (coord x))

lemma at_step (hn : 12000 < n.val) {x : Site n} (hx : x ∈ body n) (i : Fin 4) :
    S.gauge (x+step i) = unit (S.second (up (coord x) i)) := by
  unfold gauge
  rcases coord_step hn hx i with he|⟨hi,hz,he⟩
  · rw [he]
  · rw [he,S.second_same hi hz]

end Section
end Disk.Quat.Frame
