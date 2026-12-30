import YM.FullVolume.Orbit.Stardust
import Fee

/-!
# Shared pre-reset vacuum for two spatial inputs

The proof of `postingWitness` adapts YM/RG17/Clearance/Trial.lean, lines 42–77.
The forest is an argument and the existential retains the actual embrasure.
The two inputs keep their own output listings and sources on every field.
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
local notation "W" => A.B.kin.path N m
local notation "S" => A.B.a.clock.op m n
local notation "α" => A.B.kin.alpha N m

abbrev TrialWindow := Roof.Embrasure (U:=A) (Y:=R.shape) (N:=N) (m:=m) (n:=n)
    (fun _ => Y.val) (Set.Icc (0 : ℝ) 0) 0

def TrialPush (τ : ℝ) : Prop :=
  (A.B.a.clock.op m n).push Y.val.beta Y.val.eval =
    earlyValue (H.listing Y) W (A.B.a.params m).clip (B) (H.source Y) Y.val.beta τ α

set_option maxHeartbeats 1200000 in
lemma postingWitness (M : Return.Wood A.B m n) :
    ∃ U : TrialWindow (R:=R) Y, TrialPush H Y (stanzaFee U (H.pitch Y) M 0) := by
  let F : ℝ → Rep G (A.B.a.S.side (m+1) n) := fun _ => Y.val
  have hF (x) (_ : x ∈ Set.Icc (0 : ℝ) 0) : Lives (Roof.spatial A).bake N (m+1) n (F x) ∧
      (F x).beta ∈ band A.B.a (m+1) := Y.property
  have hx : (0 : ℝ) ∈ Set.Icc (0:ℝ) 0 := Set.left_mem_Icc.mpr le_rfl
  have hv : Curve (A.B.a.budget (m+1)) F (Set.Icc 0 0) := by
    rw [← Y.property.1.point]; exact Rain.unchanged ..
  obtain ⟨U,-⟩ := verdict H.earns H.paid hv hF hx
  let d := H.order (Rain.listIn (F 0))
  have hk := ((H.city (Rain.listIn (F 0))).emits F U hv hF rfl 0 hx).1
  obtain ⟨hX,hL,-⟩ := H.at_turn U hx hv hF
  change H.listing Y = _ at hX
  change H.source Y = _ at hL
  let t := U.latch 0
  let Yd := H.tone.offers d (Rain.minute U hF 0)
  let k := Rain.lint R.target A m
  let e := Trio.base k (radiusB (A.B.a.clock.hatBeta m))
  let V := U.sister t
  have ht := (Roof.coating R.pledging.conducts H.paid (fun x hx => (hF x hx).2)).decent
  have he := Boulevard.lays R.shape A (A.B.a.S.oneStep m n).exact_size V R.inn.chip H.paid
      R.pledging.jewels R.pledging.conducts.full (R.pledging.agenda _ _ (step_paid A.B.a m)|>.1) ht
      (U.honors t) M
  let q := stanzaFee U d M 0
  refine ⟨U, ?_⟩
  change (A.B.a.clock.op m n).push Y.val.beta Y.val.eval =
    earlyValue (H.listing Y) W (A.B.a.params m).clip (B) (H.source Y) Y.val.beta q α
  rw [hX, hL]; funext i
  apply Eq.trans (he.2 i)
  have hi := Marlin.carries (B) U.doors e (2*e) (uptick U d 0) (beams U hF H.tone d 0)
    (Rain.nights U hF H.tone d 0) i (R:=posting (B) U.base) (U.fullSong 0) (fun _=>⟨rfl,rfl⟩)
    W (A.B.a.params m).clip Y.val.beta (U.payment M 0) α (Meadow.barony _ Chi.canonical d α 0 1)
    (lavish R.pledging H.paid U hv hF R.inn (R.settles _ _) H.tone d 0 hx) hk
    (fun i=> Trio.levy (B) V α d (screens R.target A m) e Yd i _ _ he.1)
    (fun s b=> Song.motion (B) U.base V Chi.canonical α s b)
    (fun s b=> Beam.moves U.base (B) Chi.canonical V s b _)
  exact hi

variable (Z : Chord.Flight A N m n)

lemma postingWitnessPair (M : Return.Wood A.B m n) :
    ∃ (U : TrialWindow (R:=R) Y) (V : TrialWindow (R:=R) Z),
      TrialPush H Y (stanzaFee U (H.pitch Y) M 0) ∧
      TrialPush H Z (stanzaFee V (H.pitch Z) M 0) := by
  obtain ⟨U, hU⟩ := postingWitness H Y M
  obtain ⟨V, hV⟩ := postingWitness H Z M
  exact ⟨U, V, hU, hV⟩

set_option maxHeartbeats 800000 in
/-- Both flights already have the prescribed path and budget point.
Equality of the input vacuum is needed for the prefactor in the token. -/
theorem postingTrialCommon (hβ : Y.val.beta = Z.val.beta) (hv : Y.val.v = Z.val.v)
    (hl : Rain.listIn Y.val = Rain.listIn Z.val) :
    ∃ τ, TrialPush H Y τ ∧ TrialPush H Z τ := by
  let M : Return.Wood A.B m n := Classical.choice (Tree.select (S).ratio (S).patch.odd_side)
  obtain ⟨U, V, hU, hV⟩ := postingWitnessPair H Y Z M
  have he := stanzaFee_eq H Y Z M U V hβ hv hl
  exact ⟨_, hU, (congrArg (TrialPush H Z) he).mpr hV⟩

end YM.PhysicalNext.Repeat.ClearanceR
