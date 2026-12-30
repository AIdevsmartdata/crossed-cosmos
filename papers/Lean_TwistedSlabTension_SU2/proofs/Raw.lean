import Witness

/-!
# Comparison on an unflagged output before the reset

The anchor sum follows YM/Vac/Caps.lean, volumeE. Only EBound is needed.
In particular the early regular terms need not vanish at the unit field.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Lattice Wilson RG AnalyticBridge VerifiedReset Collection
open scoped BigOperators Classical

section Raw
variable {G : Gauge} {s : Side} {p : BudgetPoint} {U : Config G s}

lemma rawBudget {a : Activities G s} {h : ℝ} (he : a.EBound p h)
    (hu : flags p.threshold U = ∅) :
    SumBudget (fun i => ‖a.E i U‖) ((Fintype.card (Site s) : ℝ) * h) := by
  obtain ⟨b,hb,hx⟩ := he
  let q (x : Site s) (i : ℕ) :=
    if (a.reg i).site = x then p.mass (a.reg i).support (b i) else 0
  have hs (x) : Summable (q x) := (hx x).2.1
  have ht : Summable (fun i => ∑ x, q x i) := summable_sum fun x _ => hs x
  have hd (i) : ‖a.E i U‖ ≤ ∑ x, q x i := by
    have hg : Healthy p.threshold (a.reg i).support U := by simp [Healthy, hu]
    simp only [q, Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte]
    exact ((hb i).2 U hg [] (Nat.zero_le _) (by simp)).trans (p.loMass _ _ (hb i).1)
  have ha := ht.of_nonneg_of_le (fun i => norm_nonneg (a.E i U)) hd
  refine ⟨fun i => norm_nonneg _, ha, (ha.tsum_le_tsum hd ht).trans ?_⟩
  calc
    _ = ∑ x, ∑' i, q x i := Summable.tsum_finsetSum (fun x _ => hs x)
    _ ≤ ∑ _ : Site s, h := Finset.sum_le_sum fun x _ => (hx x).2.2
    _ = _ := by simp

lemma rawEarly (L : Collection.Listing G s) (v : Collection.Source G s)
    (P : PathData G) (c : Clip) (β τ γ : ℝ) (hu : flags p.threshold U = ∅) :
    earlyValue L P c p v β τ γ U =
      Real.exp (τ * (Fintype.card (Site s) : ℝ) - P.inChannels c p β U -
        (∑' i, v.logRead i U) + -γ * receipt P c p U) := by
  have ha : (L.read v).additive p U = ∑' i, v.logRead i U := by
    unfold Activities.additive
    apply tsum_congr
    intro i
    exact masked_eq p.threshold (L.reg i).support (v.logRead i) U (by simp [Healthy, hu])
  rw [earlyValue, Rep.eval, Rep.exponent]
  dsimp only [frozen]
  rw [(L.read v).gas_one p hu, mul_one, ha, Real.exp_add]

private lemma rawRatio {x y V h : ℝ} (b d : ℝ)
    (hx : |x| ≤ V*h) (hy : |y| ≤ V*h) :
    0 < Real.exp (b-x+d) ∧ 0 < Real.exp (b-y+d) ∧
    |Real.log (Real.exp (b-x+d) / Real.exp (b-y+d))| ≤ 2*V*h := by
  refine ⟨Real.exp_pos _, Real.exp_pos _, ?_⟩
  rw [← Real.exp_sub, Real.log_exp, show b-x+d-(b-y+d) = y-x by ring]
  exact (abs_sub y x).trans ((add_le_add hy hx).trans_eq (by ring))

lemma rawAllowance (a : Levels G) (m : ℕ) (V : ℝ) (hV : 0 ≤ V) :
    2*V*Time.forecastE a m ≤ V*a.clock.allowance m/32 := by
  have hd : 0 ≤ a.clock.allowance m :=
    Real.rpow_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)) _
  unfold Time.forecastE
  exact (mul_le_mul_of_nonneg_left
    (mul_le_mul_of_nonneg_right (Time.authorized G (a.params m)).1 hd)
    (mul_nonneg (by norm_num : (0:ℝ) ≤ 2) hV)).trans_eq (by ring)
end Raw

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
    {N m n : ℕ} {c c₁ : ℝ} (H : Chord R N m n c c₁) (Y Z : Chord.Flight A N m n)
set_option quotPrecheck false
local notation "B" => A.B.a.budget m
local notation "W" => A.B.kin.path N m
local notation "S" => A.B.a.clock.op m n
local notation "α" => A.B.kin.alpha N m
local notation "Vₘ" => (Fintype.card (Site (A.B.a.S.side m n)) : ℝ)

lemma rawLogBound {U : Config G (A.B.a.S.side m n)}
    (hu : flags (B).threshold U = ∅) :
    |∑' i, (H.source Y).logRead i U| ≤ Vₘ * Time.forecastE A.B.a m := by
  have hb := rawBudget (Apse.gloss H Y).unweighted hu
  exact (norm_tsum_le_tsum_norm hb.2.1).trans hb.2.2

include H in
set_option maxHeartbeats 800000 in
/-- Both pushes are evaluated at the same coupling. The listings and sources
on the output are allowed to differ. -/
theorem postingGasStep (hβ : Y.val.beta = Z.val.beta) (hv : Y.val.v = Z.val.v)
    (hl : Rain.listIn Y.val = Rain.listIn Z.val)
    {U : Config G (A.B.a.S.side m n)} (hu : flags (B).threshold U = ∅) :
    0 < (S).push Y.val.beta Y.val.eval U ∧
    0 < (S).push Y.val.beta Z.val.eval U ∧
    |Real.log ((S).push Y.val.beta Y.val.eval U / (S).push Y.val.beta Z.val.eval U)| ≤
      2 * Vₘ * Time.forecastE A.B.a m ∧
    2 * Vₘ * Time.forecastE A.B.a m ≤ Vₘ * A.B.a.clock.allowance m / 32 := by
  obtain ⟨τ,hY,hZ⟩ := postingTrialCommon H Y Z hβ hv hl
  unfold TrialPush at hY hZ
  rw [← hβ] at hZ
  rw [hY, hZ, rawEarly (H.listing Y) (H.source Y) _ _ _ _ _ hu,
    rawEarly (H.listing Z) (H.source Z) _ _ _ _ _ hu]
  have hr := rawRatio (τ * Vₘ - (W).inChannels (A.B.a.params m).clip (B) Y.val.beta U)
    (-α * Collection.receipt W (A.B.a.params m).clip (B) U)
    (rawLogBound H Y hu) (rawLogBound H Z hu)
  exact ⟨hr.1, hr.2.1, hr.2.2, rawAllowance A.B.a m Vₘ (Nat.cast_nonneg _)⟩

end YM.PhysicalNext.Repeat.ClearanceR
