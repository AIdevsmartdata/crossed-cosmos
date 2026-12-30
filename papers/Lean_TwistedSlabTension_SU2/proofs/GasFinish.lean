import GasJoin
import GasLog
import GasRadius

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


variable {N n h : ℕ} {r : ℕ → ℝ}
abbrev gasSets (A : Alloy X D) (n : ℕ) :=
  ∀ i : ℕ, Set (Config G (A.B.a.S.side i n))

/-- The good sector, whole sector, and all good inputs, respectively.
The values above the final level are padding and never used. -/
def bucket (T : gasSets A n) (Q : ∀ i, i ≤ h → PostRep A n i)
    (i : ℕ) : ℝ :=
  if hi : i ≤ h then
    ∫ U in T i, (Q i hi).eval U ∂prior G (A.B.a.S.side i n)
  else 0

def marked (T : gasSets A n) : gasSets A n := fun i => goodSites A n i ∩ T i
abbrev openMass (Q : ∀ i, i ≤ h → PostRep A n i) :=
  bucket (goodSites A n) Q

def Stayed (T : gasSets A n) (Q : ∀ i, i ≤ h → PostRep A n i)
    (eps : ℕ → ℝ) : Prop :=
  ∀ i (hi : i < h),
    (∀ U ∈ T (i+1), (∫ V in (T i)ᶜ, (A.B.a.clock.op i n).density
      (Q (i+1) hi).beta U V ∂prior G (A.B.a.S.side i n)) ≤ eps i) ∧
    (∀ U ∈ goodSites A n (i+1) \ T (i+1), (∫ V in T i, (A.B.a.clock.op i n).density
      (Q (i+1) hi).beta U V ∂prior G (A.B.a.S.side i n)) ≤ eps i)

def GasConclusion (T : gasSets A n) (Q : ∀ i, i ≤ h → PostRep A n i)
    (eps : ℕ → ℝ) : Prop :=
  let v := bucket (marked T) Q
  let z := bucket T Q
  0 ≤ Real.log (z h / v h) ∧
  Real.log (z h / v h) ≤ Real.log (z 0 / v 0) +
    ∑ i ∈ Finset.range h, (gasCost A n i + 2 * eps i +
      eps i * openMass Q (i+1) / v (i+1))

set_option maxHeartbeats 2600000 in
theorem postingGasBudget (T : gasSets A n)
    (Q : ∀ i, i ≤ h → PostRep A n i)
    (safe : ∀ i (hi : i ≤ h), SafePost A N n r i (Q i hi))
    (edge : ∀ i (hi : i < h), PostEdge A n i (Q (i+1) hi) (Q i hi.le))
    (ht : ∀ i ≤ h, MeasurableSet (T i))
    (hg : ∀ i ≤ h, 0 < bucket (marked T) Q i)
    (eps : ℕ → ℝ) (he : ∀ i < h, 0 ≤ eps i) (hs : ∀ i < h, eps i ≤ 1 / 2)
    (stay : Stayed T Q eps) : GasConclusion T Q eps := by
  have gt (i : ℕ) (hi : i ≤ h) : bucket (marked T) Q i ≤ bucket T Q i := by
    simp only [bucket,dif_pos hi,marked]
    exact setIntegral_mono_set (safe i hi).integrable.integrableOn
      (ae_of_all _ (safe i hi).2.2.2) (Filter.Eventually.of_forall fun _ hx => hx.2)
  have ha (i : ℕ) (hi : i < h) : 0 ≤ openMass Q (i+1) := by
    simp only [openMass,bucket,dif_pos (show i + 1 ≤ h from hi)]
    exact integral_nonneg ((safe (i+1) hi).2.2.2)
  have both (i : ℕ) (hi : i < h) :
      (1 - eps i) * bucket T Q (i+1) ≤ bucket T Q i ∧
      bucket (marked T) Q i ≤ Real.exp (gasCost A n i) *
        (bucket (marked T) Q (i+1) + eps i * openMass Q (i+1)) := by
    simp only [openMass,marked,bucket,dif_pos (show i+1 ≤ h from hi),dif_pos hi.le]
    exact postingGasJoin (safe (i+1) hi) (edge i hi)
      (ht (i+1) hi) (ht i hi.le) (he i hi) (stay i hi).1 (stay i hi).2
  exact Tension.gasLog h (bucket (marked T) Q) (bucket T Q) (openMass Q) eps
    (gasCost A n) hg gt he hs ha (fun i hi => (both i hi).1)
    (fun i hi => (both i hi).2)

/- Iteration down from a positive modified top density whose beta agrees with
the selected physical history. This does not construct that initial density,
or prove flat-ball positivity and quotient-sector leakage. -/
set_option maxHeartbeats 2600000 in
theorem postingGasIteration (g : G.Simple) (R : Factor A)
    (N n h : ℕ) (cut : h ≤ N)
    (history : History G) (selected : history.Selected)
    (shares : history.levels = A.B.a)
    (size : A.B.a.S.scale h ≤ 4*A.B.a.clock.bar) (slope : 0 ≤ G.slopeConstant)
    (W : PostRep A n h)
    (live : Lives (Roof.spatial A).bake N h n W)
    (beta : W.beta = history.β N n h) (pos : ∀ U, 0 ≤ W.eval U) :
    ∃ Q : ∀ i, i ≤ h → PostRep A n i, Q h le_rfl = W ∧
      (∀ i (hi : i ≤ h), SafePost A N n (ladderRadius A.B.a h) i (Q i hi)) ∧
      (∀ i (hi : i < h), PostEdge A n i (Q (i+1) hi) (Q i hi.le)) ∧
      ∀ (T : gasSets A n) (eps : ℕ → ℝ), (∀ i ≤ h, MeasurableSet (T i)) →
        (∀ i ≤ h, 0 < bucket (marked T) Q i) →
        (∀ i < h, 0 ≤ eps i) → (∀ i < h, eps i ≤ 1 / 2) →
        Stayed T Q eps → GasConclusion T Q eps := by
  have ht := topGap history selected N n h cut
  rw [← beta, shares] at ht
  obtain ⟨Q,hq,safe,step⟩ := postingGasStair g R N n h cut (ladderRadius A.B.a h)
    (fun i _ => radiusSmall A.B.a h i size slope)
    (fun i _ => radiusDrop A.B.a h i) W live ht pos
  exact ⟨Q,hq,safe,step,fun T eps hm hg he hs stay =>
    postingGasBudget T Q safe step hm hg eps he hs stay⟩

#print GasConclusion
#print Stayed
#check postingGasIteration
#print axioms postingGasIteration
end YM.PhysicalNext.Repeat.ClearanceR

