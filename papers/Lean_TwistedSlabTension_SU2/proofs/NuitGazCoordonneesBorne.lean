import NuitGazCoordonnees

/-!
Diameter and range of the local real coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {r : ℕ} {b x : Site n}

lemma shortAt_dist (hx : x ∈ Disk.Cut.box b r) (i : Fin 4) :
    |shortAt b x i - shortAt b b i| ≤ (r:ℝ)/n.val := by
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hh : |((x i).val:ℝ) + (period b x i:ℝ)*n.val - (b i).val| ≤ r := by
    have hu := period_bound b hx i
    have hv : |((x i).val:ℤ)+period b x i*n.val-(b i).val| ≤ r := by rw [abs_le]; omega
    exact_mod_cast hv
  rw [shortAt,shortAt,coords_self,Int.cast_zero,add_zero]
  have he : ((x i).val:ℝ)/n.val + (period b x i:ℝ) - (b i).val/n.val =
      (((x i).val:ℝ) + (period b x i:ℝ)*n.val - (b i).val)/n.val := by field_simp
  rw [he,abs_div,abs_of_pos hn]
  exact div_le_div_of_nonneg_right hh hn.le

lemma long_dist (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hb : b ∈ body n) (hx : x ∈ Disk.Cut.box b r) (i : Fin 4) (hi : i=0 ∨ i=1) :
    |long x i - long b i| ≤ (r:ℝ)/n.val := by
  have hh := hb i hi
  have he := val_near (show separation b x ≤ r from hx) (axesPerm i) (by omega) (by omega)
  have ht : |((x (axesPerm i)).val:ℝ) - (b (axesPerm i)).val| ≤ r := by
    have ha : ((b (axesPerm i)).val:ℝ) ≤ (x (axesPerm i)).val+r := by exact_mod_cast he.1
    have hc : ((x (axesPerm i)).val:ℝ) ≤ (b (axesPerm i)).val+r := by exact_mod_cast he.2
    rw [abs_le]
    constructor <;> linarith
  rw [long,long,← sub_div,sub_sub_sub_cancel_right,sub_sub_sub_cancel_right,
    abs_div,abs_of_nonneg (by positivity : 0 ≤ (n.val:ℝ))]
  exact div_le_div_of_nonneg_right ht (by positivity)

lemma coords_near (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hb : b ∈ body n) (hx : x ∈ Disk.Cut.box b r) :
    dist (coords b x) (coords b b) ≤ 3*(r:ℝ)/n.val := by
  have he : 3*(r:ℝ)/n.val = 3*((r:ℝ)/n.val) := by ring
  have hp : 0 ≤ (r:ℝ)/n.val := by positivity
  rw [he,Prod.dist_eq,Prod.dist_eq,Real.dist_eq,Real.dist_eq]
  refine max_le (max_le ?_ ?_) ?_
  · change |shortAt b x 0 - shortAt b b 0| ≤ _
    linarith only [hp,shortAt_dist hx 0]
  · change |shortAt b x 1 - shortAt b b 1| ≤ _
    linarith only [hp,shortAt_dist hx 1]
  · rw [dist_eq_norm]
    refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
    change |long x 0 - long b 0| + |long x 1 - long b 1| ≤ _
    linarith only [hp,long_dist hn hr hb hx 0 (Or.inl rfl),long_dist hn hr hb hx 1 (Or.inr rfl)]

lemma coords_bound (b : Site n) : ‖coords b b‖ ≤ 4 := by
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hu : (1:ℝ) ≤ n.val := by exact_mod_cast n.property
  have hh (i : Fin 4) : |shortAt b b i| ≤ 1 := by
    have ht : ((b i).val:ℝ) < n.val := by exact_mod_cast (b i).val_lt
    rw [shortAt,coords_self,Int.cast_zero,add_zero,abs_of_nonneg (by positivity),div_le_one hn]
    exact ht.le
  have hl (i : Fin 4) : |long b i| ≤ 2 := by
    have ht : ((b (axesPerm i)).val:ℝ) < n.val := by exact_mod_cast (b (axesPerm i)).val_lt
    have hv : ((n.val / 4:ℕ):ℝ) ≤ n.val := by exact_mod_cast Nat.div_le_self n.val 4
    rw [long,abs_div,abs_of_pos hn,div_le_iff₀ hn,abs_le]
    have := Nat.cast_nonneg (α:=ℝ) (b (axesPerm i)).val
    have := Nat.cast_nonneg (α:=ℝ) (n.val/4)
    constructor <;> linarith
  rw [Prod.norm_def,Prod.norm_def,Real.norm_eq_abs,Real.norm_eq_abs]
  refine max_le (max_le ((hh 0).trans (by norm_num)) ((hh 1).trans (by norm_num)))
    ((Complex.norm_le_abs_re_add_abs_im _).trans ?_)
  change |long b 0| + |long b 1| ≤ _
  linarith only [hl 0,hl 1]

#print axioms coords_near
#print axioms coords_bound
end Disk.Quat.Frame
