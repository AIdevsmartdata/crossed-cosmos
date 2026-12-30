import Zero

/-!
# One simultaneous step, including the output representation.
The proof of outputEvaluation specializes YM/RG17/Clearance/Trial.lean,
lines 84–99, using our common witness. The band for the next step
is deliberately *not* asserted.
-/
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
    {N m n : ℕ} {c c₁ : ℝ} (H : Chord R N m n c c₁) (Y : Chord.Flight A N m n)

set_option quotPrecheck false
local notation "B" => A.B.a.budget m
local notation "S" => A.B.a.clock.op m n
local notation "Vₘ" => (Fintype.card (Site (A.B.a.S.side m n)) : ℝ)
local notation "GoodIn" => {U : Config G (A.B.a.S.side (m+1) n) |
    flags (A.B.a.budget (m+1)).threshold U = ∅}

set_option maxHeartbeats 1500000 in
theorem outputEvaluation (g : G.Simple) : (H.moment Y).eval =
      (A.B.a.clock.op m n).push Y.val.beta Y.val.eval ∧
    (H.moment Y).activities.KBound (B) (Return.forcing A.B m) := by
  let F : ℝ → Rep G (A.B.a.S.side (m+1) n) := fun _ => Y.val
  have hb := Roof.coating H.earns.conducts H.paid (R:=F) (s:=Set.univ) (fun x _=>Y.property.2)
  have hX (x : ℝ) (_ : x ∈ (Set.univ : Set ℝ)) := Apse.gloss H Y
  obtain ⟨τ,hτ,-⟩ := postingTrialCommon H Y Y rfl rfl rfl
  unfold TrialPush at hτ
  have hF (x : ℝ) (_ : x ∈ (Set.univ : Set ℝ)) : UVNext.CouplingReset.target (a:=A.B.a) F x = _ := hτ
  have hx : (0:ℝ) ∈ Set.univ := Set.mem_univ _
  obtain ⟨he,h⟩ := Return.settled (τ:=fun _ => τ) (Q:=F) (a:=fun _=> H.source Y)
    g H.paid hb hX hF hx
  constructor
  ·
    rw [← h] at he
    exact he
  exact (Return.records (a:=fun _=> H.source Y) g H.paid hb hX hx 0).2

set_option maxHeartbeats 1500000 in
theorem postingGasComplete (g : G.Simple) :
    Lives (Roof.spatial A).bake N m n (H.moment Y) ∧
    (H.moment Y).eval = (S).push Y.val.beta Y.val.eval ∧
    (H.moment Y).activities.KBound (B) (Return.forcing A.B m) ∧
    ∀ U : Config G (A.B.a.S.side m n), flags (B).threshold U = ∅ →
    0 < (S).push Y.val.beta Y.val.eval U ∧
    0 < (S).push Y.val.beta (Set.indicator GoodIn Y.val.eval) U ∧
    |Real.log ((S).push Y.val.beta Y.val.eval U /
      (S).push Y.val.beta (Set.indicator GoodIn Y.val.eval) U)| ≤
      2 * Vₘ * Time.forecastE A.B.a m ∧
    2 * Vₘ * Time.forecastE A.B.a m ≤ Vₘ * A.B.a.clock.allowance m / 32 := by
  obtain ⟨he,hk⟩ := outputEvaluation H Y g
  exact ⟨Apse.savory g H Y, he, hk, fun _ hu => postingGasZero H Y hu⟩

#check postingGasComplete
#print axioms postingGasComplete
end YM.PhysicalNext.Repeat.ClearanceR

