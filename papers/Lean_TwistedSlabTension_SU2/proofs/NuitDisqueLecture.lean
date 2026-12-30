import NuitDisqueTrial
import NuitGazFamille

/-!
The physical reading data for the family of selected histories. The
fixed domain keeps its edge indices under extension to a rectangle.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxRecDepth 8192
set_option maxHeartbeats 4200000

def reading : TwistedSlab.Reading := fun H _E _h j =>
  let n := H.S.side j 0
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  trial (Square n.val) (H.β j 0 j / 81) 81

lemma length {H : YM.RG.History G81} {b : ℕ} (h : (H.S.period 0).val = b)
    (j : ℕ) :
    (H.S.side j 0).val = b * (H.S.denominator j).val := by
  rw [← h]
  exact PNat.mul_coe _ _

lemma trial_eq (x : ℝ) (b h : ℕ) (H : YM.RG.History G81)
    (E : GasEngine H.levels H) (j : ℕ) :
    let n := H.S.side j 0
    letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
    (run81 reading x b h H E).trial j =
      {trial (Square n.val) (H.β j 0 j / 81) 81 with gasError := maxGas81 E.N h j} :=
  rfl

theorem trial_size (x : ℝ) (b h : ℕ) (H : YM.RG.History G81)
    (E : GasEngine H.levels H) (j : ℕ) (hb : (H.S.period 0).val = b) :
    (run81 reading x b h H E).N j = (H.S.side j 0).val ∧
    (run81 reading x b h H E).β j = H.β j 0 j / 81 :=
  ⟨(length hb j).symm, rfl⟩

#print axioms trial_eq
#print axioms trial_size

end Disk.Engine
