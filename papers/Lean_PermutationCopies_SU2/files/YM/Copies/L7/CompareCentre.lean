import YM.Copies.L7.Grille

/-!
Le rayon auxiliaire est la norme du maximum du représentant centré. Elle est
minorée par le demi-décalage magnétique et majorée par la norme euclidienne.
On centre les quatre coordonnées à nouveau à chaque évaluation de la dérivée.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Compare
open Finset

def turn (x : ℝ) : ℤ := ⌊x / (2 * Real.pi) + 1/2⌋
def center (x : ℝ) : ℝ := x - 2 * Real.pi * turn x
def centered (k : Mom) : Mom := fun i => center (k i)

theorem center_bound (x : ℝ) : |center x| ≤ Real.pi := by
  have hp := Real.pi_pos
  have ha : (turn x : ℝ) - 1/2 ≤ x / (2 * Real.pi) :=
    sub_le_iff_le_add.mpr (Int.floor_le _)
  have he := Int.lt_floor_add_one (x / (2 * Real.pi) + 1/2)
  have hb : x / (2 * Real.pi) ≤ (turn x : ℝ) + 1/2 := by unfold turn; linarith
  rw [le_div_iff₀ (by positivity)] at ha
  rw [div_le_iff₀ (by positivity)] at hb
  unfold center
  exact abs_le.mpr ⟨by linarith, by linarith⟩

theorem center_min (x : ℝ) (n : ℤ) : |center x| ≤ |x - 2 * Real.pi * n| := by
  have hp := Real.pi_pos
  rcases lt_trichotomy n (turn x) with h | h | h
  · have hh : (1 : ℝ) ≤ (turn x : ℝ) - n := by exact_mod_cast (show 1 ≤ turn x - n by omega)
    apply (center_bound x).trans
    apply le_trans _ (le_abs_self _)
    have hl := (abs_le.mp (center_bound x)).1
    unfold center at hl
    linarith [mul_le_mul_of_nonneg_left hh hp.le]
  · rw [h]; rfl
  · have hh : (1 : ℝ) ≤ (n : ℝ) - turn x := by exact_mod_cast (show 1 ≤ n - turn x by omega)
    apply (center_bound x).trans
    apply le_trans _ (neg_le_abs _)
    have hl := (abs_le.mp (center_bound x)).2
    unfold center at hl
    linarith [mul_le_mul_of_nonneg_left hh hp.le]

theorem center_lip (s t : ℝ) (h : s ≤ t) : |center s| ≤ |center t| + (t-s) := by
  apply (center_min s (turn t)).trans
  rw [show s - 2 * Real.pi * turn t = center t - (t-s) by unfold center; ring]
  simpa only [abs_of_nonneg (sub_nonneg.mpr h)] using abs_sub (center t) (t-s)

def radius (k : Mom) (t : ℝ) := ‖centered (ldSlice k t)‖

theorem component (k : Mom) (t : ℝ) (i : Dir) :
    |center (ldSlice k t i)| ≤ radius k t := by
  rw [← Real.norm_eq_abs]
  exact norm_le_pi_norm (centered (ldSlice k t)) i

theorem triangle (k : Mom) (s t : ℝ) (h : s ≤ t) :
    radius k s ≤ radius k t + (t-s) := by
  have hu : 0 ≤ radius k t := norm_nonneg _
  apply (pi_norm_le_iff_of_nonneg (add_nonneg hu (sub_nonneg.mpr h))).mpr
  intro i
  rw [Real.norm_eq_abs]
  have hi := component k t i
  by_cases he : i = 3
  · subst i
    simp only [centered,ldSlice,if_true] at hi ⊢
    exact (center_lip s t h).trans (add_le_add_left hi _)
  · simp only [centered,ldSlice,if_neg he] at hi ⊢
    exact hi.trans (le_add_of_nonneg_right (sub_nonneg.mpr h))

theorem center_half {b : ℕ} (hb : 0 < b) (i : ℕ) :
    Real.pi / b ≤ |center (2 * Real.pi * (i + 1/2) / b)| := by
  let n := turn (2 * Real.pi * (i + 1/2) / b)
  let d : ℤ := (i:ℤ) - b*n
  have hd : (1:ℝ) ≤ |2*(d:ℝ) + 1| := by
    have ho : (1:ℤ) ≤ |2*d+1| := by
      rcases le_total 0 (2*d+1) with h | h
      · rw [abs_of_nonneg h]; omega
      · rw [abs_of_nonpos h]; omega
    exact_mod_cast ho
  have he : center (2 * Real.pi * (i + 1/2) / b) = (Real.pi / b) * (2*(d:ℝ) + 1) := by
    change 2 * Real.pi * (i + 1/2) / b - 2 * Real.pi * n = _
    unfold d
    push_cast
    field_simp
    ring
  rw [he,abs_mul,abs_of_pos (by positivity : 0 < Real.pi / b)]
  exact le_mul_of_one_le_right (by positivity) hd

variable {b m : ℕ}

theorem gap (hb : 0 < b) (a : Colour) (p : TransverseMode b m) (t : ℝ) :
    Real.pi / b ≤ radius (transverse a p) t := by
  by_cases h : a = 0
  · subst a
    apply le_trans _ (component (transverse 0 p) t 1)
    exact center_half hb p.2.1.val
  · apply le_trans _ (component (transverse a p) t 0)
    change _ ≤ |center (2 * Real.pi * ((p.1.val : ℝ) + (if a = 0 then 0 else 1/2)) / b)|
    rw [if_neg h]
    exact center_half hb p.1.val

theorem gap_mesh (hb : 0 < b) (hm : 3 ≤ m) (a : Colour) (p : TransverseMode b m) (t : ℝ) :
    3 * mesh (m*b) ≤ radius (transverse a p) t := by
  apply le_trans _ (gap hb a p t)
  have hm' : (3:ℝ) ≤ m := by exact_mod_cast hm
  have hmp : (0:ℝ) < m := by linarith
  unfold mesh
  push_cast
  field_simp
  linarith

theorem radius_sq (k : Mom) : ‖k‖ ^ 2 ≤ ∑ j, (k j)^2 := by
  have h : ‖k‖ ≤ Real.sqrt (∑ j, (k j)^2) := by
    apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).mpr
    intro i
    rw [Real.norm_eq_abs, ← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt (single_le_sum (f := fun j => (k j)^2) (fun _ _ => sq_nonneg _) (mem_univ i))
  have hs := pow_le_pow_left₀ (norm_nonneg _) h 2
  rwa [Real.sq_sqrt (by positivity)] at hs

#print axioms gap_mesh
#print axioms triangle
end YM.Copies.L7.Compare
