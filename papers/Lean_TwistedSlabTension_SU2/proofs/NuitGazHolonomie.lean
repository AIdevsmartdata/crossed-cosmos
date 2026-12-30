import NuitGazTransport
import NuitGazQuaternion
import NuitGazPeriode

/-!
The two short periods have an almost anticommuting pair of
holonomies, with the area bound obtained by moving ordered paths.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion Vide YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {i j : Fin 4} {δ : ℝ} {X : Field n}

def along (X : Field n) (i : Fin 4) : ℕ → U
  | 0 => 1
  | m+1 => along X i m * X (site n (go 0 i m),i)

lemma period_pass (X : Field n) (i : Fin 4) (m : ℕ) (H : U) :
    pass (act X) i 0 m H = move (along (n:=n) vac i m) (along X i m) H := by
  induction m with
  | zero => simp [FrameGrid.pass,move,along]
  | succ m ih => rw [FrameGrid.pass,ih,act,move_mul,along,along]

lemma seam_axis {i : Fin 4} (hi : i < 2) (m : ℕ) :
    site n (go 0 i m) i = (m : Per n) := by
  simp [site,go,floorAt,hi]

lemma vac_first (n : Side) (i : Fin 4) (hi : i < 2) {m : ℕ} (hm : m < n.val) :
    along (n:=n) vac i m = 1 := by
  induction m with
  | zero => rfl
  | succ m ih =>
    have hh : (m:Per n) ≠ -1 := by
      intro he
      have hz : ((m+1:ℕ) : Per n) = 0 := by rw [Nat.cast_add,Nat.cast_one,he,neg_add_cancel]
      have h := (ZMod.val_eq_zero _).mpr hz
      rw [ZMod.val_natCast_of_lt hm] at h
      omega
    rw [along,ih (by omega)]
    simp only [vac,seam_axis hi,if_neg hh,mul_one]

lemma vac_period (n : Side) (i : Fin 4) (hi : i < 2) :
    along (n:=n) vac i n.val = gamma i := by
  obtain ⟨m,hm⟩ : ∃ m, n.val = m+1 := Nat.exists_eq_succ_of_ne_zero n.property.ne'
  have he : (m:Per n) = -1 := by
    apply eq_neg_of_add_eq_zero_left
    rw [← Nat.cast_one,← Nat.cast_add,← hm]
    exact ZMod.natCast_self n.val
  rw [hm,along,vac_first n i hi (by omega),one_mul]
  simp only [vac,seam_axis hi,if_pos he]

def hol (X : Field n) (i : Fin 4) := along X i n.val

lemma pass_full (X : Field n) (i : Fin 4) (hi : i < 2) (H : U) :
    pass (act X) i 0 n.val H = move (gamma i) (hol X i) H := by
  rw [period_pass,vac_period n i hi]
  rfl

lemma anti (hn : 12000 < n.val) (hδ : 0 ≤ δ) (hx : Small X δ) :
    ‖(hol X 0 : ℍ[ℝ])*(hol X 1 : ℍ[ℝ]) + (hol X 1 : ℍ[ℝ])*(hol X 0 : ℍ[ℝ])‖ ≤
      24*(n.val:ℝ)^2*δ := by
  have ha := smooth hn hx
  have hf := ha.ordered_good hδ (extent_bound n) 1
  have he := commutator ha hf (per X 0) (per X 1) (period_corner _ (by decide) (by decide))
  simp only [ordered_zero,pass_full X 0 (by decide),pass_full X 1 (by decide),move_mul] at he
  have hu : ((gamma 0 * gamma 1 : U) : ℍ[ℝ]) = -((gamma 1 * gamma 0 : U) : ℍ[ℝ]) := by
    change qI * qJ = -(qJ*qI)
    rw [qIJ,qJI,neg_neg]
  rw [opposite _ _ _ _ _ hu,mul_coe,mul_coe] at he
  exact he.trans (by linarith)

lemma start (hn : 12000 < n.val) (hδ : 0 ≤ δ) (hx : Small X δ) :
    ∃ H, ∀ i : Fin 4, i < 2 → dist (pass (act X) i 0 n.val H) H ≤ 96*(n.val:ℝ)^2*δ := by
  obtain ⟨H,h₀,h₁⟩ := near_conj (unit_norm _) (unit_norm _) (anti hn hδ hx)
  refine ⟨H,?_⟩
  intro i hi
  rw [pass_full _ i hi,move_gap,distance,mul_coe,mul_coe]
  rcases (show i = 0 ∨ i = 1 by omega) with rfl | rfl
  · have hh : (gamma 0 : ℍ[ℝ]) = qI := rfl
    rw [hh]
    have hz : 0 ≤ (n.val:ℝ)^2*δ := by positivity
    linarith only [h₀,hz]
  · have hh : (gamma 1 : ℍ[ℝ]) = qJ := rfl
    rw [hh]
    linarith only [h₁]

#print axioms start
end Disk.Quat.Frame
