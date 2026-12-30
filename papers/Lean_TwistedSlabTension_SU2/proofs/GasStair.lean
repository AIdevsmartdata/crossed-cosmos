import GasDrift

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

/-!
Backward transport on the finite interval [0,h]. The single-step drift of
the coupling is an input. Membership in the band at every lower level
is a conclusion. The ordinary push is reconstructed before each restriction.
-/
private theorem stair {D' : ℕ → Type*}
    (E : ∀ i, D' (i+1) → D' i → Prop)
    (h : ℕ) (step : ∀ i < h, ∀ x : D' (i+1), ∃ y : D' i, E i x y) (a : D' h) :
    ∃ Q : ∀ i, i ≤ h → D' i, Q h le_rfl = a ∧
      ∀ i (hi : i < h), E i (Q (i+1) hi) (Q i hi.le) := by
  induction h with
  | zero =>
    let Q : ∀ i, i ≤ 0 → D' i := fun i hi => (Nat.eq_zero_of_le_zero hi).symm ▸ a
    refine ⟨Q, rfl, ?_⟩
    intro i hi
    omega
  | succ h ih =>
    obtain ⟨b,hb⟩ := step h (Nat.lt_succ_self h) a
    obtain ⟨f,hf,hs⟩ := ih (fun i hi => step i (by omega)) b
    let Q : ∀ i, i ≤ h+1 → D' i := fun i hi =>
      if hj : i ≤ h then f i hj else
        (show h+1 = i by omega) ▸ a
    have top : Q (h+1) le_rfl = a := by
      dsimp only [Q]
      rw [dif_neg (Nat.not_succ_le_self h)]
    have low (i : ℕ) (hi : i ≤ h) : Q i (by omega) = f i hi := dif_pos hi
    refine ⟨Q, top, ?_⟩
    intro i hi
    by_cases hn : i = h
    · subst i
      rw [top, low h le_rfl, hf]
      exact hb
    · have hlt : i < h := by omega
      rw [low (i+1) hlt, low i hlt.le]
      exact hs i hlt

abbrev PostRep (A : Alloy X D) (n i : ℕ) := Rep G (A.B.a.S.side i n)
abbrev goodSites (A : Alloy X D) (n i : ℕ) :=
  { U : Config G (A.B.a.S.side i n) | flags (A.B.a.budget i).threshold U = ∅ }

def gasCost (A : Alloy X D) (n i : ℕ) : ℝ :=
  (Fintype.card (Site (A.B.a.S.side i n)) : ℝ) * A.B.a.clock.allowance i / 32

def SafePost (A : Alloy X D) (N n : ℕ) (r : ℕ → ℝ) (i : ℕ) (Q : PostRep A n i) : Prop :=
  Lives (Roof.spatial A).bake N i n Q ∧
  |Q.beta - A.B.a.clock.hatBeta i| ≤ r i ∧
  Q.beta ∈ band A.B.a i ∧ ∀ U, 0 ≤ Q.eval U

def PostEdge (A : Alloy X D) (n i : ℕ) (Q : PostRep A n (i+1)) (W : PostRep A n i) : Prop :=
  W.eval = (A.B.a.clock.op i n).push Q.beta Q.eval ∧
  W.activities.KBound (A.B.a.budget i) (Return.forcing A.B i) ∧
  ∀ U ∈ goodSites A n i, 0 < W.eval U ∧
    0 < (A.B.a.clock.op i n).push Q.beta
      (Set.indicator (goodSites A n (i+1)) Q.eval) U ∧
    |Real.log (W.eval U / (A.B.a.clock.op i n).push Q.beta
      (Set.indicator (goodSites A n (i+1)) Q.eval) U)| ≤ gasCost A n i

set_option maxHeartbeats 2400000 in
theorem postingGasStair (g : G.Simple) (R : Factor A)
    (N n h : ℕ) (cut : h ≤ N) (r : ℕ → ℝ)
    (small : ∀ i ≤ h, r i ≤ A.B.a.clock.hatBeta i / 2)
    (drop : ∀ i < h, Real.log (A.B.a.S.block i).val / 16 ≤ r i - r (i+1))
    (W : PostRep A n h)
    (live : Lives (Roof.spatial A).bake N h n W)
    (close : |W.beta - A.B.a.clock.hatBeta h| ≤ r h)
    (pos : ∀ U, 0 ≤ W.eval U) :
    ∃ Q : ∀ i, i ≤ h → PostRep A n i, Q h le_rfl = W ∧
      (∀ i (hi : i ≤ h), SafePost A N n r i (Q i hi)) ∧
      ∀ i (hi : i < h), PostEdge A n i (Q (i+1) hi) (Q i hi.le) := by
  have inside (i : ℕ) (hi : i ≤ h) (b : ℝ)
      (hb : |b - A.B.a.clock.hatBeta i| ≤ r i) : b ∈ band A.B.a i := by
    obtain ⟨hl,hu⟩ := abs_le.mp hb
    constructor <;> linarith only [hl,hu,small i hi]
  let D' := fun i => {Q : PostRep A n i // SafePost A N n r i Q}
  let E : ∀ i, D' (i+1) → D' i → Prop := fun i q w => PostEdge A n i q.val w.val
  let wh : D' h := ⟨W,live,close,inside h le_rfl W.beta close,pos⟩
  have step (i : ℕ) (hi : i < h) (q : D' (i+1)) : ∃ w : D' i, E i q w := by
    let H : Chord R N i n (1/16) (1/16) :=
      Classical.choice (Chord.acquires R.pledging (lt_of_lt_of_le hi cut))
    let Y : Chord.Flight A N i n := ⟨q.val,q.property.1,q.property.2.2.1⟩
    obtain ⟨hl,he,hk,hloc⟩ := postingGasComplete H Y g
    have hc : |(H.moment Y).beta - A.B.a.clock.hatBeta i| ≤ r i := by
      have hy : |Y.val.beta - A.B.a.clock.hatBeta (i+1)| ≤ r (i+1) := q.property.2.1
      obtain ⟨hl₁,hu₁⟩ := abs_le.mp hy
      obtain ⟨hl₂,hu₂⟩ := abs_le.mp ((postingGasDrift H Y g).trans (drop i hi))
      exact abs_le.mpr ⟨by linarith only [hl₁,hl₂], by linarith only [hu₁,hu₂]⟩
    have hn (U) : 0 ≤ (H.moment Y).eval U := by
      rw [he]
      apply integral_nonneg
      intro X'
      exact smul_nonneg ((A.B.a.transition_mass i n Y.val.beta).positive X' U)
        (q.property.2.2.2 X')
    refine ⟨⟨H.moment Y,hl,hc,inside i hi.le _ hc,hn⟩, ?_⟩
    change PostEdge A n i Y.val (H.moment Y)
    refine ⟨he,hk,?_⟩
    intro U hu
    obtain ⟨hp,hq,hlg,heta⟩ := hloc U hu
    rw [he]
    exact ⟨hp,hq,hlg.trans heta⟩
  obtain ⟨f,hf,hs⟩ := stair E h step wh
  exact ⟨fun i hi => (f i hi).val, congrArg Subtype.val hf,
    fun i hi => (f i hi).property, hs⟩

#check postingGasStair
#print axioms postingGasStair
end YM.PhysicalNext.Repeat.ClearanceR

