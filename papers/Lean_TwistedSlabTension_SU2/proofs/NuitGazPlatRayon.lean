import NuitGazRadii
import NuitGazCocycle

/-!
The actual ray has no curvature on any tested face outside
the polar disk, including all short seams.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side} {x : Site n} {i j : Fin 4}
local instance squarePositive (n : Side) : ∀ i, NeZero (Disk.Wilson.Square n.val i) :=
  sides_pos n.property n.property n.property

lemma point_val (hn : 12000 < n.val) (hx : x ∈ body n) (d : Fin 4) (hd : d=0 ∨ d=1) :
    (point x d).val = (x (axesPerm d)).val + 1 := by
  have hh : (x (axesPerm d)).val + 1 < n.val := by have := hx d hd; omega
  unfold point index
  rw [Carre.toSite_coordinate]
  change (x (axesPerm d) + 1).val = _
  rw [show x (axesPerm d) + 1 = (((x (axesPerm d)).val + 1:ℕ) : Per n) by simp,
    ZMod.val_natCast_of_lt hh]

lemma avoids_single (hn : 12000 < n.val) (hx : x ∈ body n) (ho : 0.24825 < rho x) :
    avoids {0} x := by
  intro c hc h
  have : c = 0 := Finset.mem_singleton.mp hc
  subst c
  have h₀ := point_val hn hx 0 (Or.inl rfl)
  have h₁ := point_val hn hx 1 (Or.inr rfl)
  rw [h.1] at h₀
  rw [h.2] at h₁
  change (((n.val/4+1:ℕ) : Per n)).val = _ at h₀ h₁
  rw [ZMod.val_natCast_of_lt (by omega : n.val/4+1 < n.val)] at h₀ h₁
  have a : (x (axesPerm 0)).val = n.val/4 := by omega
  have b : (x (axesPerm 1)).val = n.val/4 := by omega
  have ht := rho_sq x
  simp only [long,a,b,sub_self,zero_sub] at ht
  have hv : (12000:ℝ) < n.val := by exact_mod_cast hn
  have hp : (0:ℝ) < n.val := by linarith
  have hu : |(-(1/2:ℝ))/(n.val:ℝ)| ≤ 0.001 := by
    rw [abs_div,abs_of_pos hp,div_le_iff₀ hp,abs_neg,abs_of_pos (by norm_num)]
    linarith
  have he := pow_le_pow_left₀ (abs_nonneg _) hu 2
  rw [sq_abs] at he
  nlinarith only [ht,he,ho]

lemma plain_seam (hn : 12000 < n.val) (hx : x ∈ body n) (b : Bool) (i j : Fin 4) :
    Disk.Wilson.seam b (point x) i j = Disk.Wilson.seam false (point x) i j := by
  have hz : point x 0 ≠ 0 := by
    rw [ne_eq,← ZMod.val_eq_zero,point_val hn hx _ (Or.inl rfl)]
    omega
  by_cases hi : i = 0
  · subst i; unfold Disk.Wilson.seam; split <;> split <;> first | rfl | exact False.elim (hz (by tauto))
  by_cases hj : j = 0
  · subst j; unfold Disk.Wilson.seam; split <;> split <;> first | rfl | exact False.elim (hz (by tauto))
  simp [Disk.Wilson.seam,flux,hi,hj]

lemma ray_flat (hn : 12000 < n.val) (hx : x ∈ body n) (ho : 0.24825 < rho x)
    (hij : i < j) : ray (x,i) * ray (x+step i,j) = ray (x,j) * ray (x+step j,i) := by
  have he := off {0} x (avoids_single hn hx ho) (axesPerm.symm i) (axesPerm.symm j)
    (axesPerm.symm.injective.ne hij.ne)
  rw [plain_seam hn hx,add_eq_left] at he
  have h (y : Site n) (d : Fin 4) : index (y,d) = (point y,axesPerm.symm d) := rfl
  have h₀ : cross 0 (x,i) + cross 0 (x+step i,j) + cross 0 (x+step j,i) + cross 0 (x,j) = 0 := by
    simpa only [Disk.Wilson.rays,Finset.sum_singleton,Disk.Wilson.bitFace,cross,h,point_step]
      using he
  rw [add_assoc (cross 0 (x,i) + _),add_comm (cross 0 (x+step j,i))] at h₀
  rw [ray,ray,ray,ray,← center_mul,← center_mul]
  congr 1
  exact (eq_neg_of_add_eq_zero_left h₀).trans (Disk.Wilson.bit_sign _)

#print axioms ray_flat
end Disk.Quat.Frame
