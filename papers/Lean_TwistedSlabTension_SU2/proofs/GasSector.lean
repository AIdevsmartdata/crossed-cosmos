import GasFinish
import GasFlat
import Penalty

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


open YM.Copies
variable {L : Type*} [Group L] [Finite L] {π : G.El →* L} {F : Set G.El}
variable {N n h : ℕ} {r : ℕ → ℝ}

def sectorsOf (A : Alloy X D) (n : ℕ) (π : G.El →* L) (T : Set (Axis → L)) :
    gasSets A n := fun i => Sec π (A.B.a.S.side i n) T

/-- Only the link noises enter this number. -/
def priceNoise (A : Alloy X D) (n : ℕ) (M : ℝ) (i : ℕ) : ℝ :=
  (Fintype.card (Edge (Site (A.B.a.S.side i n))) : ℝ) *
    (M * Real.exp (-100*A.B.a.clock.bar))

def noiseConstant (G : Gauge) : ℝ := Classical.choose (YM.Copies.constants G)

theorem noiseConstant_pos (G : Gauge) : 0 < noiseConstant G :=
  (Classical.choose_spec (YM.Copies.constants G)).1

set_option maxHeartbeats 2600000 in
theorem sectorNoise (A : Alloy X D)
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (hmeas : ∀ q, MeasurableSet {u : G.El | π u = q})
    (slope : 0 ≤ G.slopeConstant)
    (hbar : 1 ≤ A.B.a.clock.bar) (hpen : A.B.a.clock.kernel.penalty = 401) :
    ∀ (n i : ℕ) (b : ℝ), b ∈ band A.B.a (i+1) →
      (Fintype.card (Edge (Site (A.B.a.S.side i n))) : ℝ) *
        leak (A.B.a.clock.op i n) b π ≤ priceNoise A n (noiseConstant G) i := by
  have hM := noiseConstant_pos G
  have hC := (Classical.choose_spec (YM.Copies.constants G)).2
  intro n i b hb
  have hs (j : ℕ) : 0 ≤ A.B.a.S.scale j := by
    induction j with
    | zero => rw [Schedule.scale_zero]
    | succ j ih =>
      rw [Schedule.scale_succ]
      exact add_nonneg ih (Real.log_nonneg (by exact_mod_cast (A.B.a.S.block j).property))
  have hb' : (A.B.a.clock.bar + G.slopeConstant * A.B.a.S.scale (i+1))/2 ≤ b := hb.1
  have hlo : A.B.a.clock.bar/2 ≤ b := by linarith only [hb',mul_nonneg slope (hs (i+1))]
  have h1 : 1 ≤ b * 401 := by linarith
  have hy : b * 401 = b * (A.B.a.clock.op i n).kernel.penalty := by
    rw [show (A.B.a.clock.op i n).kernel.penalty = 401 from hpen]
  have hl := (leak_scaled (A.B.a.clock.op i n) hp (hmeas 1) hy h1).trans (hC _ h1).1
  exact mul_le_mul_of_nonneg_left (hl.trans (mul_le_mul_of_nonneg_left
    (Real.exp_le_exp.mpr (by linarith only [hbar,hlo])) hM.le)) (Nat.cast_nonneg _)

set_option maxHeartbeats 2600000 in
theorem sectorStays
    (Q : ∀ i, i ≤ h → PostRep A n i)
    (safe : ∀ i (hi : i ≤ h), SafePost A N n r i (Q i hi))
    (hF : Detects π F) (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (hmeas : ∀ q, MeasurableSet {u : G.El | π u = q})
    (T : Set (Axis → L)) (eps : ℕ → ℝ)
    (hl : ∀ (i : ℕ) (hi : i < h),
      (Fintype.card (Edge (Site (A.B.a.S.side i n))) : ℝ) *
        leak (A.B.a.clock.op i n) (Q (i+1) hi).beta π ≤ eps i) :
    Stayed (sectorsOf A n π T) Q eps := by
  intro i hi
  let S := A.B.a.clock.op i n
  let b := (Q (i+1) hi).beta
  have hb : S.patch.Branches S.kernel G := (A.B.a.blocks i n).branches
  constructor
  · intro U hu
    exact (density_out S hF hb b (hmeas 1) (sec_meas hmeas T) hu).trans (hl i hi)
  · intro U hu
    have hu' : U ∈ Sec π (A.B.a.S.side (i+1) n) Tᶜ := by
      have hf := goodSites_flat A n (i+1) hp hu.1
      exact ⟨hf,fun hh => hu.2 ⟨hf,hh⟩⟩
    have hle := density_out S hF hb b (hmeas 1) (sec_meas hmeas Tᶜ) hu'
    have hk := A.B.a.transition_mass i n b
    refine le_trans ?_ (hle.trans (hl i hi))
    refine setIntegral_mono_set (hk.integrable U).integrableOn
      (ae_of_all _ (hk.positive U)) (Filter.Eventually.of_forall ?_)
    exact fun _ hx hx' => hx'.2 hx.2

set_option maxHeartbeats 3200000 in
theorem postingGasSector (g : G.Simple) (R : Factor A)
    (N n h : ℕ) (cut : h ≤ N)
    (history : History G) (selected : history.Selected)
    (shares : history.levels = A.B.a)
    (size : A.B.a.S.scale h ≤ 4*A.B.a.clock.bar) (slope : 0 ≤ G.slopeConstant)
    (W : PostRep A n h)
    (live : Lives (Roof.spatial A).bake N h n W)
    (beta : W.beta = history.β N n h) (pos : ∀ U, 0 ≤ W.eval U)
    (hbar : 1 ≤ A.B.a.clock.bar) (hpen : A.B.a.clock.kernel.penalty = 401)
    (hF : Detects π F) (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (hmeas : ∀ q, MeasurableSet {u : G.El | π u = q})
    (small : ∀ i < h, priceNoise A n (noiseConstant G) i ≤ 1 / 2) :
    ∃ Q : ∀ i, i ≤ h → PostRep A n i, Q h le_rfl = W ∧
      (∀ i (hi : i ≤ h), SafePost A N n (ladderRadius A.B.a h) i (Q i hi)) ∧
      (∀ i (hi : i < h), PostEdge A n i (Q (i+1) hi) (Q i hi.le)) ∧
      ∀ T : Set (Axis → L), (∀ i ≤ h, 0 < bucket (marked (sectorsOf A n π T)) Q i) →
        GasConclusion (sectorsOf A n π T) Q (priceNoise A n (noiseConstant G)) := by
  obtain ⟨Q,hq,safe,step,budget⟩ :=
    postingGasIteration g R N n h cut history selected shares size slope W live beta pos
  refine ⟨Q,hq,safe,step,?_⟩
  intro T hg
  have posE (i : ℕ) (_hi : i < h) : 0 ≤ priceNoise A n (noiseConstant G) i :=
    mul_nonneg (Nat.cast_nonneg _) (mul_nonneg (noiseConstant_pos G).le (Real.exp_pos _).le)
  exact budget _ _ (fun _ _ => sec_meas hmeas T) hg posE small
    (sectorStays Q safe hF hp hmeas T _ (fun i hi =>
      sectorNoise A hp hmeas slope hbar hpen n i _ (safe (i+1) hi).2.2.1))

#check postingGasSector
#print axioms postingGasSector
end YM.PhysicalNext.Repeat.ClearanceR

