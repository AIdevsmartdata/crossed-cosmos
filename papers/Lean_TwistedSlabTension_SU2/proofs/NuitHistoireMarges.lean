import NuitHistoireBande
import NuitHistoireCones
import NuitHistoireOrientation

/-!
The four deterministic regions used to read the disk. In each long
direction the protected margin at level j is 18 times the stage index
plus a fixed offset. This pays for the actual 9-radius patch at the
next step, including the cost of changing the stage by one.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ}

def region (H : YM.RG.History G81) (j : ℕ) (t : Tile) : Sites H j :=
  {y | ∀ d : Axis, d = 0 ∨ d = 1 →
    band (Disk.Wilson.rev t d) (H.S.side j 0).val (margin H j) (Lattice.lift y (axesPerm d))}

theorem region_step (H : YM.RG.History G81) (j : ℕ) (t : Tile) :
    shadow (H.levels.clock.op j 0) (region H j t) ⊆ region H (j+1) t := by
  rintro _ ⟨x,hx,z,hz,rfl⟩ d hd
  let S := H.levels.clock.op j 0
  let c := H.S.side j 0
  let f := H.S.side (j+1) 0
  let v : Cover := z + S.patch.L.val • Lattice.lift x
  have hy : wrap f z + S.ratio.embed x = wrap f v := by
    unfold v; rw [map_add]
    rfl
  have hv : band (Disk.Wilson.rev t d) f.val (margin H (j+1)) (v (axesPerm d)) := by
    simp only [v, Pi.add_apply, nsmul_eq_mul]
    exact band_step S.patch.L.property S.sizes (margin_paid H j) (hx d hd)
      ⟨(box_test.mp hz).1 _,(box_test.mp hz).2 _⟩
  have he : Lattice.lift (wrap f v) (axesPerm d) = v (axesPerm d) := by
    apply (ZMod.valMinAbs_spec _ _).mpr
    refine ⟨rfl, ?_⟩
    change -(f.val : ℤ) < v (axesPerm d)*2 ∧ v (axesPerm d)*2 ≤ f.val
    rw [mul_comm]
    exact band_centers hv
  rw [hy,he]
  exact hv

private lemma diff {a b : Tile} (h : a ≠ b) :
    ∃ d : Axis, (d = 0 ∨ d = 1) ∧ Disk.Wilson.rev a d ≠ Disk.Wilson.rev b d := by
  revert a b
  decide

theorem region_disjoint (H : YM.RG.History G81) (j : ℕ) :
    Pairwise (Disjoint on region H j) := by
  intro a b hab
  obtain ⟨d,hd,hrev⟩ := diff hab
  refine Set.disjoint_left.mpr fun x hx hy => ?_
  have h₁ := (hx d hd).1
  have h₂ := (hy d hd).1
  unfold sideSign at h₁ h₂
  cases h : Disk.Wilson.rev a d <;> cases k : Disk.Wilson.rev b d <;>
    simp [h,k] at hrev h₁ h₂ <;> omega

theorem region_inside (H : YM.RG.History G81) (j : ℕ) :
    region H j 0 ⊆ Carre.zone (H.S.side j 0) := by
  intro y hy
  have h₀ := val_of_band y (axesPerm 0) (m := margin H j) (hy 0 (Or.inl rfl))
  have h₁ := val_of_band y (axesPerm 1) (m := margin H j) (hy 1 (Or.inr rfl))
  unfold Carre.zone
  simp only [Set.mem_setOf,Disk.Wilson.inside,Carre.toSite_coordinate]
  exact ⟨h₀.1,h₀.2,h₁.1,h₁.2⟩

#print axioms region_step
#print axioms region_disjoint
#print axioms region_inside
end Disk.Engine.Chain
