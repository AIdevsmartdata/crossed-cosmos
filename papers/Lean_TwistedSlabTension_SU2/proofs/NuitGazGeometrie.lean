import NuitGazResultat
import NuitHistoireBords
import NuitGazRadii

/-!
Enlarged centres, local boxes, and a uniform radial margin.
The interior alternative is chosen if any vertex of the smaller
inspection box belongs to the inner disk.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {x y b : Site n} {m R : ℕ}

lemma enlarged_in (hx : x ∈ centers n) (hy : separation x y ≤ 2) : y ∈ enlarged n :=
  Finset.mem_filter.mpr ⟨Finset.mem_univ _,x,hx,hy⟩

lemma nearby_body (hr : 100000*(m+6) < n.val) (hb : b ∈ centers n)
    (hy : separation b y ≤ R) (hR : R ≤ m+5) (i : Fin 4) :
    (y,i) ∈ interior n := by
  refine ⟨center_near hb hy (by omega),?_⟩
  have hh : separation b (y+step i) ≤ R + 1 :=
    (separation_triangle ..).trans (Nat.add_le_add hy (near_step y i))
  exact center_near hb hh (by omega)

lemma nearby_face (hr : 100000*(m+6) < n.val) (hb : b ∈ centers n)
    (hy : separation b y ≤ R) (hR : R ≤ m+4) (q : PlaqAxes) :
    (y,q) ∈ tested n := by
  have hi := nearby_body hr hb hy (by omega) q.val.1
  have hj := nearby_body hr hb hy (by omega) q.val.2
  have hk : separation b (y+step q.val.1) ≤ R + 1 :=
    (separation_triangle ..).trans (Nat.add_le_add hy (near_step _ _))
  exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi.1,hi.2,hj.2,
    (nearby_body hr hb hk (by omega) q.val.2).2⟩

lemma enlarged_tested (hr : 100000*(m+6) < n.val) (hy : y ∈ enlarged n)
    (q : PlaqAxes) : (y,q) ∈ tested n := by
  obtain ⟨_,x,hx,hxy⟩ := Finset.mem_filter.mp hy
  exact nearby_face hr hx hxy (by omega) q

lemma long_near (hr : 100000*(m+6) < n.val) (hb : b ∈ centers n)
    (hy : separation b y ≤ m+4) (d : Fin 4) (hd : d=0 ∨ d=1) :
    |long y d - long b d| ≤ 0.00001 := by
  have hh := center_body hb d hd
  have ht := val_near hy (axesPerm d) (by omega) (by omega)
  have he : |((y (axesPerm d)).val:ℝ)-(b (axesPerm d)).val| ≤ (m:ℝ)+4 := by
    have hu : ((y (axesPerm d)).val:ℝ) ≤ (b (axesPerm d)).val + (m+4:ℝ) := by
      exact_mod_cast ht.2
    have hv : ((b (axesPerm d)).val:ℝ) ≤ (y (axesPerm d)).val + (m+4:ℝ) := by
      exact_mod_cast ht.1
    rw [abs_le]
    constructor <;> linarith
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hw : (100000:ℝ)*(m+6:ℝ) < n.val := by exact_mod_cast hr
  rw [long,long,← sub_div,sub_sub_sub_cancel_right,sub_sub_sub_cancel_right,
    abs_div,abs_of_pos hn,div_le_iff₀ hn]
  linarith

lemma rho_near (hr : 100000*(m+6) < n.val) (hb : b ∈ centers n)
    (hy : separation b y ≤ m+4) : |rho y - rho b| ≤ 0.00002 := by
  have hw (z : Site n) (d : Fin 4) (hd : d = 0 ∨ d = 1) : |long z d| ≤ rho z := by
    refine le_trans ?_ (radius_le z)
    rcases hd with rfl|rfl
    · exact le_max_left _ _
    · exact le_max_right _ _
  have aux (d : Fin 4) (hd : d = 0 ∨ d = 1) :
      |long y d ^ 2 - long b d ^ 2| ≤ 0.00001 * (rho y + rho b) := by
    rw [sq_sub_sq,abs_mul]
    exact mul_le_mul ((abs_add_le _ _).trans (add_le_add (hw y d hd) (hw b d hd)))
      (long_near hr hb hy d hd) (abs_nonneg _) (add_nonneg (rho_pos _) (rho_pos _)) |>.trans
      (by rw [mul_comm])
  have he : |rho y^2 - rho b^2| ≤ 0.00002*(rho y + rho b) := by
    rw [rho_sq,rho_sq,add_sub_add_comm]
    refine (abs_add_le _ _).trans ?_
    linarith only [aux 0 (Or.inl rfl),aux 1 (Or.inr rfl)]
  by_cases hh : rho y + rho b = 0
  · have hh₁ := rho_pos y
    have hh₂ := rho_pos b
    rw [abs_le]
    constructor <;> linarith
  have hp := lt_of_le_of_ne (add_nonneg (rho_pos y) (rho_pos b)) (Ne.symm hh)
  rw [sq_sub_sq,abs_mul,abs_of_pos hp] at he
  exact (mul_le_mul_iff_right₀ hp).mp (by rwa [mul_comm 0.00002] at he)

#print axioms enlarged_tested
#print axioms rho_near
end Disk.Quat.Frame
