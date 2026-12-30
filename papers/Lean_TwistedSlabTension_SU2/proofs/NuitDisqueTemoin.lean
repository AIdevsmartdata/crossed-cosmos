import NuitDisqueChangementLocal
import NuitDisqueCandidat

/-!
Physical witness on every active torus. The coefficient K is common
to all centres and controls the complete plaquette as well as the
leading imaginary part in a single local gauge.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open scoped Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {f : ℝ → ℝ} {a K η δ : ℝ} {m : ℕ} {b : Site n} {j : Patch}

namespace Window
variable (h : Window n m δ) (s : Scale f a K η δ)
    (hb : b ∈ Disk.Engine.Patch81.body n) (hz : coords b b ∈ region a j)
include h s hb hz

lemma base :
    (model f j).Bounds (exactCost f) K (coords b b) (n.val:ℝ)⁻¹ :=
  (h.control s hb hz (x := b) (by simp [Disk.Cut.box])).bound

lemma defect_le (p : Orient) :
    defect (physical f) b p.val.1 p.val.2 ≤ K/(n.val:ℝ)^2 := by
  rw [h.local_gap s hb hz p,div_eq_mul_inv,← inv_pow]
  exact (h.base s hb hz).face_le (mesh_pos n) (zero_le_one.trans s.large) p

lemma defect_sq :
    (∑ p : PlaqAxes, defect (physical f) b p.val.1 p.val.2 ^ 2) ≤
      ((n.val:ℝ)⁻¹)^4 * (fieldCost f (long b 0,long b 1)
        (((b 0).val:ℝ)/n.val,((b 1).val:ℝ)/n.val) + 0.001) := by
  have he : exactCost f (coords b b) =
      fieldCost f (long b 0,long b 1) (((b 0).val:ℝ)/n.val,((b 1).val:ℝ)/n.val) := by
    simp [exactCost,coords,shortAt,coords_self]
  rw [← he]
  change (∑ p : Orient, defect (physical f) b p.val.1 p.val.2 ^ 2) ≤ _
  simp_rw [h.local_gap s hb hz]
  exact (h.base s hb hz).faces (mesh_pos n)

lemma local_smooth : Nonempty (SmoothPatch (physical f) b m K η) := by
  refine ⟨⟨gauge b,smoothLink f b j,(model f j).target (coords b b) (n.val:ℝ)⁻¹,?_,?_,?_,?_,?_⟩⟩
  · intro x hx i
    exact h.split s hb hz (inside hx (by omega)) i
  · intro x hx i
    rw [div_eq_mul_inv]
    exact (h.control s hb hz hx).bound.link i
  · intro i k hik
    rw [div_eq_mul_inv,← inv_pow]
    exact (h.base s hb hz).target_le hik
  · intro x hx i k hik
    have he := h.loop_eq hb f j hx ⟨(i,k),hik⟩
    change circuit (smoothLink f b j) x i k = _ at he
    rw [he,div_eq_mul_inv,← inv_pow]
    exact (h.control s hb hz hx).bound.face_le (mesh_pos n)
      (zero_le_one.trans s.large) _
  · intro x hx i k hik
    have he := h.loop_eq hb f j hx ⟨(i,k),hik⟩
    change circuit (smoothLink f b j) x i k = _ at he
    rw [he,div_eq_mul_inv,← inv_pow]
    exact (h.control s hb hz hx).variation (mesh_pos n) ⟨(i,k),hik⟩

end Window

lemma center_inside (hb : b ∈ centers n) : b ∈ Disk.Engine.Patch81.body n := by
  have hh : b ∈ Disk.Engine.Patch81.box n 997 := Set.mem_toFinset.mp hb
  intro i hi
  have := hh i hi
  omega

theorem candidate (hf : Collar.SmoothDisk f) (s : Scale f a K η δ) (n : Side) (m : ℕ)
    (hn : 12000 < n.val) (hr : 10000*(m+10) ≤ n.val)
    (hw : 3*((m+10:ℕ):ℝ)/n.val < δ) :
    ∃ P : Field n, Candidate f P m K η := by
  have h : Window n m δ := ⟨hn,hr,hw⟩
  refine ⟨physical f,physical_matches hf,?_,?_,?_⟩
  · intro p hp
    obtain ⟨j,hj⟩ := region_cover a (coords_bound p.1)
    exact h.defect_le s (Finset.mem_filter.mp hp).2.1 hj p.2
  · intro b hb
    obtain ⟨j,hj⟩ := region_cover a (coords_bound b)
    exact h.defect_sq s hb hj
  · intro b hb
    obtain ⟨j,hj⟩ := region_cover a (coords_bound b)
    exact h.local_smooth s (center_inside hb) hj

#print axioms candidate
end Disk.Quat.Frame
