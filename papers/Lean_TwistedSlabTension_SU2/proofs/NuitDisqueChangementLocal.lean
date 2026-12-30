import NuitDisqueFenetre
import NuitDisqueEchelle
import NuitGazGap

/-!
Comparison of the global polar field and the sampled links in each
chart. The signed two-path defect is an ordinary plaquette norm.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame.Window
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side} {f : ℝ → ℝ} {a K η δ : ℝ} {m : ℕ} {b x : Site n} {j : Patch}
    (h : Window n m δ) (s : Scale f a K η δ)
    (hb : b ∈ Disk.Engine.Patch81.body n) (hz : coords b b ∈ region a j)
include h hb

lemma loop_eq (f : ℝ → ℝ) (j : Patch) (hx : x ∈ Disk.Cut.box b (m+4)) (p : Orient) :
    circuit (smoothLink f b j) x p.val.1 p.val.2 =
      (model f j).face (coords b x) (n.val:ℝ)⁻¹ p := by
  have he := h.shift hb (inside hx (show m+4 ≤ m+10 by omega))
  unfold circuit pair smoothLink
  simp only [he]
  rfl

include s hz

lemma split (hx : x ∈ Disk.Cut.box b (m+9)) (i : Fin 4) :
    physical f (x,i) = (gauge b x)⁻¹ * smoothLink f b j (x,i) * spin b (x,i) *
      gauge b (x+step i) := by
  have hw := inside hx (show m+9 ≤ m+10 by omega)
  have he := H_step b h.size hw i
  cases j with
  | none =>
    have hf := s.inner hz (h.close hb hw)
    change f ‖transversePoint x‖ = 0 at hf
    rw [transverse_norm] at hf
    simp only [smooth_trivial,physical,gauge,hf]
    exact bond_zero _ _ _ _ _ _ _ he
  | some j =>
    rw [smooth_actual _ _ _ _ _ (h.shift hb hw i),
      turn_shift _ _ _ (long_im _),turn_shift _ _ _ (long_im _)]
    exact bond_chart _ _ _ _ _ _ _ _ _ _ he (spin_comm b (x,i))
      (Quat.sign_comm _ _) (Quat.sign_comm _ _) (h.transition hb hx i s hz)

lemma local_gap (p : Orient) :
    defect (physical f) b p.val.1 p.val.2 =
      ‖((model f j).face (coords b b) (n.val:ℝ)⁻¹ p : Q) - 1‖ := by
  have he := h.loop_eq hb f j (x := b) (by simp [Disk.Cut.box]) p
  rw [← he]
  exact gap_local (J := gauge b) h.large
    (fun _ hx => h.split s hb hz (inside hx (by omega))) p.property

lemma control (hx : x ∈ Disk.Cut.box b (m+4)) :
    (model f j).Uniform (exactCost f) K η (coords b b) (coords b x) (n.val:ℝ)⁻¹ :=
  s.estimate _ _ hz _ (h.close hb (inside hx (by omega))) _ (mesh_pos n) h.spacing

#print axioms split
#print axioms local_gap
end Disk.Quat.Frame.Window
