import GasStair
import GasMeasure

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

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D}
    {N n i : ℕ} {r : ℕ → ℝ}

theorem SafePost.integrable {Q : PostRep A n i} (safe : SafePost A N n r i Q) :
    Integrable Q.eval (prior G (A.B.a.S.side i n)) :=
  (Q.envelope safe.1.valid).integrable _

theorem goodSites_measurable (A : Alloy X D) (n i : ℕ) :
    MeasurableSet (goodSites A n i) :=
  RG.flags_measurable_eq (A.B.a.budget i).threshold ∅

set_option maxHeartbeats 2400000 in
/-- One step from level i+1 to level i. Retention uses every input in S.
The other direction uses the restricted push, so the inward leakage
hypothesis is needed only for good inputs outside S. -/
theorem postingGasJoin {Q : PostRep A n (i+1)} {W : PostRep A n i}
    {S : Set (Config G (A.B.a.S.side (i+1) n))}
    {S' : Set (Config G (A.B.a.S.side i n))} {eps : ℝ}
    (safe : SafePost A N n r (i+1) Q) (edge : PostEdge A n i Q W)
    (hS : MeasurableSet S) (hS' : MeasurableSet S') (he : 0 ≤ eps)
    (hout : ∀ U ∈ S, (∫ V in S'ᶜ, (A.B.a.clock.op i n).density Q.beta U V
      ∂prior G (A.B.a.S.side i n)) ≤ eps)
    (hin : ∀ U ∈ goodSites A n (i+1) \ S, (∫ V in S', (A.B.a.clock.op i n).density Q.beta U V
      ∂prior G (A.B.a.S.side i n)) ≤ eps) :
    (1 - eps) * (∫ U in S, Q.eval U ∂prior G (A.B.a.S.side (i+1) n)) ≤
      (∫ V in S', W.eval V ∂prior G (A.B.a.S.side i n)) ∧
    (∫ V in goodSites A n i ∩ S', W.eval V ∂prior G (A.B.a.S.side i n)) ≤
      Real.exp (gasCost A n i) *
        ((∫ U in goodSites A n (i+1) ∩ S, Q.eval U ∂prior G (A.B.a.S.side (i+1) n)) +
          eps * ∫ U in goodSites A n (i+1), Q.eval U ∂prior G (A.B.a.S.side (i+1) n)) := by
  let K : Config G (A.B.a.S.side (i+1) n) → Config G (A.B.a.S.side i n) → ℝ :=
    (A.B.a.clock.op i n).density Q.beta
  let Z := (A.B.a.clock.op i n).push Q.beta (Set.indicator (goodSites A n (i+1)) Q.eval)
  have hk := A.B.a.transition_mass i n Q.beta
  have hG := goodSites_measurable A n (i+1)
  have hq := safe.integrable
  have hpos : ∀ U, 0 ≤ Q.eval U := safe.2.2.2
  have hw : Integrable W.eval (prior G (A.B.a.S.side i n)) := by
    rw [edge.1]
    exact StepData.push_integrable hk _ hq
  have hz : Integrable Z (prior G (A.B.a.S.side i n)) :=
    StepData.push_integrable hk _ (hq.indicator hG)
  have hrest : Z = fun V => ∫ U in goodSites A n (i+1), K U V * Q.eval U
      ∂prior G (A.B.a.S.side (i+1) n) := by
    funext V
    unfold Z StepData.push
    rw [← integral_indicator hG]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun U => ?_
    change K U V * Set.indicator (goodSites A n (i+1)) Q.eval U =
      Set.indicator (goodSites A n (i+1)) (fun U => K U V * Q.eval U) U
    by_cases hu : U ∈ goodSites A n (i+1)
    · rw [Set.indicator_of_mem hu, Set.indicator_of_mem hu]
    · rw [Set.indicator_of_notMem hu, Set.indicator_of_notMem hu, mul_zero]
  have hz0 : ∀ V, 0 ≤ Z V := by
    rw [hrest]
    exact fun V => integral_nonneg fun U => mul_nonneg (hk.positive U V) (hpos U)
  obtain ⟨hretain, hleak⟩ := Tension.gasMeasureKernel
    (μ := prior G (A.B.a.S.side (i+1) n)) (ν := prior G (A.B.a.S.side i n))
    (qIn := Q.eval) (qOut := W.eval) (rOut := Z)
    K hG hS hS' hq hpos he hk.integrable hk.positive hk.total
    (StepData.push_integrand hk _ hq) edge.1 hrest hout hin
  exact Tension.gasMeasure (G := goodSites A n (i+1)) (S := S) (qIn := Q.eval)
    (μ := prior G (A.B.a.S.side (i+1) n)) (eta := gasCost A n i)
    (goodSites_measurable A n i) hS' hw hz hz0
    (fun V hV => edge.2.2 V hV.1) hretain hleak

#check postingGasJoin
#print axioms postingGasJoin
end YM.PhysicalNext.Repeat.ClearanceR
