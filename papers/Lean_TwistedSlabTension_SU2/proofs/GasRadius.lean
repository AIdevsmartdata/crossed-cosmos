import GasStair

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Function Filter Set Lattice RG Pressure Pressure.Tube Tree Wilson Finset MeasureTheory
open ConnectedActivityE6 Shell Coat SliceRows Pulse Mask Raw Matter Pond
open Push Push.AbsoluteSums Gas Ursell Trees Multiple Letter OmitClusters RG Shoot Precision
open SectorMeasure Oriented Reserves
open AnalyticBridge VerifiedReset Collection Quotes UVNext Next.Scheduling Org
open Extra.Iteration Greenbelt Match Song Refrain
open ConnectedActivityE6.Blaze Blaze.March Captain Silica Height Brim Time Supply Input Testing
open PriceCompiler Opera
open JointLoad JointLoad.Heir JointLoad.Heir.Suite JointLoad.Psalm Clockwork Roof Daisy Charity
open Rain Roost Lotus Mallow Marlin Trio
open UVNext.CouplingReset Animals Progress.DirectedRecipe Ovens
open scoped Topology InnerProductSpace Matrix.Norms.Frobenius ContDiff BigOperators Classical

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D} {R : Factor A}


def ladderRadius (a : Levels G) (h i : ℕ) : ℝ := (2*a.S.scale h - a.S.scale i)/16

lemma radiusDrop (a : Levels G) (h i : ℕ) :
    Real.log (a.S.block i).val /16 ≤ ladderRadius a h i - ladderRadius a h (i+1) := by
  unfold ladderRadius
  rw [Schedule.scale_succ]
  exact le_of_eq (by ring)

lemma radiusSmall (a : Levels G) (h i : ℕ) (hsize : a.S.scale h ≤ 4*a.clock.bar)
    (hs : 0 ≤ G.slopeConstant) :
    ladderRadius a h i ≤ a.clock.hatBeta i / 2 := by
  have hi (j : ℕ) : 0 ≤ a.S.scale j := by
    induction j with
    | zero => rw [Schedule.scale_zero]
    | succ j ih =>
      rw [Schedule.scale_succ]
      exact add_nonneg ih (Real.log_nonneg (by exact_mod_cast (a.S.block j).property))
  change (2*a.S.scale h - a.S.scale i)/16 ≤
      (a.clock.bar + G.slopeConstant*a.S.scale i) / 2
  linarith only [hsize,hi i,mul_nonneg hs (hi i)]

lemma topGap (history : History G) (run : history.Selected)
    (N n h : ℕ) (cut : h ≤ N) :
    |history.β N n h - history.levels.clock.hatBeta h| ≤
      ladderRadius history.levels h h := by
  have close (i : ℕ) (hi : i ≤ N) :
      |history.β N n i - history.levels.clock.hatBeta i| ≤
        history.levels.S.scale i / 16 := by
    induction i with
    | zero =>
      rw [run.reaches]
      simp [Calendar.hatBeta, Levels.S]
    | succ i ih =>
      obtain ⟨hl,hu⟩ := abs_le.mp (ih (Nat.le_of_succ_le hi))
      obtain ⟨fl,fu⟩ := abs_le.mp
        (gasTransferDrift history.levels i (coarse := history.β N n i)
          (fine := history.β N n (i+1)) (run.steps N n i hi).2)
      rw [Schedule.scale_succ]
      exact abs_le.mpr ⟨by linarith only [hl,fu],by linarith only [hu,fl]⟩
  apply (close h cut).trans
  unfold ladderRadius
  exact le_of_eq (by ring)

#print axioms topGap
end YM.PhysicalNext.Repeat.ClearanceR

