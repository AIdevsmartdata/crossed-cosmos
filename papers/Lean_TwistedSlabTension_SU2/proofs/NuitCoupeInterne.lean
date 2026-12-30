import NuitCoupeCircuit
import NuitCoupeEntree
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM.Wilson YM YM.Lattice YM.RG YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 620000
set_option maxRecDepth 8192
variable {n : Side} {P : Field n} {b : Site n} {m : ℕ} {K η : ℝ} {W : Config G81 n}

open Disk.Mode

lemma SmoothPatch.chart (p : SmoothPatch P b m K (η/32))
    (h : InFrame W P b m) (hr : 16*K^2 ≤ η*(n.val:ℝ)^2) :
    SheetControl m W b K η := by
  obtain ⟨k,hk⟩ := p.smooth_links h
  right
  refine ⟨k, SmoothPatch.gentle_of_links ?_, ?_⟩
  · intro x hx i
    have hh : x ∈ Cut.box b (m+4) := Nat.le_trans hx (by omega)
    rw [hk x hh,diag,chord_diagonal]
    exact p.link x hh i
  · intro i
    apply (p.spread hk i).smaller le_rfl
    have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
    field_simp
    linarith only [hr]

#print axioms SmoothPatch.chart
end Disk.Quat.Frame
