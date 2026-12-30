import Complete

/-!
# One-step drift for the full gas

The physical transfer and the auxiliary step share the same estimate
relative to the scheduled coupling. Only the auxiliary step needs the
projection estimate on the actual output listing.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Lattice Wilson RG AnalyticBridge VerifiedReset Collection
open scoped BigOperators Classical

section CalendarBounds
variable {G : Gauge} (a : Levels G) (m : ℕ)

lemma gasStageDrift :
    (a.params (m+1)).drift ≤ Real.log (a.S.block m).val / 16 := by
  have hL : 0 < Real.log (a.S.block m).val := Real.log_pos (by
    exact_mod_cast (show 1 < (a.S.block m).val from
      lt_of_lt_of_le (by norm_num) (a.S.block_large m)))
  have hj : (4 : ℝ) ≤ a.clock.J (m+1) := by exact_mod_cast a.clock.adm (m+1)
  have hj2 : (16 : ℝ) ≤ (a.clock.J (m+1) : ℝ)^2 := by
    exact (by norm_num : (16 : ℝ) ≤ 4^2).trans (pow_le_pow_left₀ (by norm_num) hj 2)
  have hr := (a.fits.driftSmall m).trans (inv_anti₀ (by norm_num) hj2)
  exact ((div_le_iff₀ hL).mp hr).trans_eq (by ring)

lemma gasTransferDrift {coarse fine : ℝ}
    (ht : |fine - coarse - G.slopeConstant * Real.log (a.S.block m).val| ≤
      (a.params (m+1)).drift) :
    |coarse - a.clock.hatBeta m - (fine - a.clock.hatBeta (m+1))| ≤
      Real.log (a.S.block m).val / 16 := by
  have he : coarse - a.clock.hatBeta m - (fine - a.clock.hatBeta (m+1)) =
      -(fine - coarse - G.slopeConstant * Real.log (a.S.block m).val) := by
    unfold Calendar.hatBeta Levels.S
    rw [Schedule.scale_succ]
    ring
  rw [he, abs_neg]
  exact ht.trans (gasStageDrift a m)

private lemma gasCorrection {d : ℝ}
    (hd : (a.budget m).threshold^2 * |d| ≤ Time.forecastE a m) :
    |d| ≤ 1 / 64 := by
  let v := a.clock.hatCoupling m
  have hv : 0 < v := inv_pos.mpr (Real.sqrt_pos.mpr (zero_lt_one.trans (a.fits.delayed m)))
  have ht : v ≤ (a.budget m).threshold :=
    le_mul_of_one_le_right hv.le (Real.one_le_exp (sq_nonneg _))
  have hv1 := ht.trans (a.budget m).threshold_le
  have ha : a.clock.allowance m ≤ (a.budget m).threshold^2 := by
    have hh : a.clock.allowance m ≤ v^2 :=
      (Real.rpow_le_rpow_of_exponent_ge hv hv1
        (by norm_num : (2 : ℝ) ≤ 11/5)).trans_eq (Real.rpow_two _)
    exact hh.trans (pow_le_pow_left₀ hv.le ht 2)
  refine le_of_mul_le_mul_left ?_ (sq_pos_of_pos (a.budget m).threshold_pos)
  linarith only [hd, ha, rawAllowance a m 1 zero_le_one]
end CalendarBounds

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
    {N m n : ℕ} {c c₁ : ℝ} (H : Chord R N m n c c₁) (Y : Chord.Flight A N m n)

set_option maxHeartbeats 1500000 in
theorem postingGasDrift (g : G.Simple) :
    |(H.moment Y).beta - A.B.a.clock.hatBeta m -
      (Y.val.beta - A.B.a.clock.hatBeta (m+1))| ≤
      Real.log (A.B.a.S.block m).val / 16 := by
  let d := Averaging.delta ((H.listing Y).read (H.source Y))
  have hd : |d| ≤ 1 / 64 :=
    gasCorrection A.B.a m (Averaging.delta_bound g (Apse.gloss H Y).projects)
  have hβ : (H.moment Y).beta = Y.val.beta + A.B.kin.alpha N m + d := rfl
  apply gasTransferDrift A.B.a m
  rw [hβ]
  have he (b r u : ℝ) : b - (b + r + d) - u = -(r + u + d) := by ring
  rw [he, abs_neg]
  have hd1 : |d| ≤ 1 := hd.trans (by norm_num)
  refine (abs_add_le ..).trans ?_
  exact (add_le_add le_rfl hd1).trans (A.B.support.kinetic N m H.paid)

#check postingGasDrift
#print axioms postingGasDrift
end YM.PhysicalNext.Repeat.ClearanceR
