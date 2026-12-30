import Raw

/-!
# Restriction of a spatial input to fields with no flags

Only the forced coefficients change. In particular the listing, including
all extra tests, is definitionally unchanged, as is the order of the chord.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Lattice Wilson RG MeasureTheory
open scoped BigOperators Classical

section Restriction
variable {G : Gauge} {s : Side} {p : BudgetPoint} {δ w : ℝ}

def zeroK (a : Activities G s) : Activities G s :=
  { a with K := fun _ _ => 0 }

lemma zeroK_valid {a : Activities G s} (h : a.Valid p δ w) :
    (zeroK a).Valid p δ w := by
  refine ⟨⟨h.regular.smooth, h.regular.at_flat, h.regular.vanish⟩,
    ?_, ?_, h.boundE, ?_⟩
  · exact ⟨fun _ _ _ => rfl, h.forced.symtest, fun _ => measurable_const,
      h.forced.meas_test, fun _ _ _ _ _ => rfl, h.forced.reads_test,
      fun _ _ hn => (hn rfl).elim⟩
  · intro σ b
    obtain ⟨t⟩ := h.moves σ b
    exact ⟨⟨t.ep, t.kp, t.reg_site, t.reg_support, t.forced_support,
      t.forced_inventory, t.forced_tests, t.valuesE, fun _ _ => rfl⟩⟩
  · obtain ⟨b, hb, hs⟩ := h.boundK
    refine ⟨b, fun i => ⟨(hb i).1, fun _ => ?_⟩, hs⟩
    change ‖(0 : ℝ)‖ ≤ b i
    rw [norm_zero]
    exact (hb i).1

lemma zeroK_bad (a : Activities G s) {U : Config G s} (hu : flags p.threshold U ≠ ∅) :
    (zeroK a).gas p U = 0 := by
  unfold Activities.gas
  refine (tsum_congr (g := fun _ => (0 : ℝ)) ?_).trans tsum_zero
  intro b
  unfold Activities.gasOccurrence
  by_cases hb : (zeroK a).admissible p U b
  · rw [if_pos hb]
    have hn : b ≠ ∅ := by
      intro he
      apply hu
      simpa [he] using hb.2.symm
    obtain ⟨i, hi⟩ := Finset.nonempty_iff_ne_empty.mpr hn
    exact Finset.prod_eq_zero (f := fun j => (zeroK a).K j U) hi rfl
  · exact if_neg hb

def zeroRep (Q : Rep G s) : Rep G s :=
  { Q with activities := zeroK Q.activities }

lemma zeroRep_eval (Q : Rep G s) :
    (zeroRep Q).eval =
      Set.indicator {U : Config G s | flags Q.p.threshold U = ∅} Q.eval := by
  funext U
  by_cases hu : U ∈ {V : Config G s | flags Q.p.threshold V = ∅}
  · rw [Set.indicator_of_mem hu]
    change Real.exp (Q.exponent U) * (zeroK Q.activities).gas Q.p U =
      Real.exp (Q.exponent U) * Q.activities.gas Q.p U
    rw [(zeroK Q.activities).gas_one Q.p (U := U) hu, Q.activities.gas_one Q.p (U := U) hu]
  · rw [Set.indicator_of_notMem hu]
    change Real.exp (Q.exponent U) * (zeroK Q.activities).gas Q.p U = 0
    rw [zeroK_bad (p := Q.p) (U := U) Q.activities hu, mul_zero]
end Restriction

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

def zeroFlight : Chord.Flight A N m n := by
  have h := Y.property.1
  exact ⟨zeroRep Y.val, ⟨h.path, h.point, h.clip,
    ⟨h.valid.paths, zeroK_valid h.valid.labels⟩, trivial⟩, Y.property.2⟩

lemma zeroFlight_listing : Rain.listIn Y.val = Rain.listIn (zeroFlight Y).val := rfl

lemma zeroFlight_pitch : H.pitch Y = H.pitch (zeroFlight Y) := rfl

set_option quotPrecheck false
local notation "B" => A.B.a.budget m
local notation "S" => A.B.a.clock.op m n
local notation "Vₘ" => (Fintype.card (Site (A.B.a.S.side m n)) : ℝ)
local notation "GoodIn" => {U : Config G (A.B.a.S.side (m+1) n) |
    flags (A.B.a.budget (m+1)).threshold U = ∅}

lemma zeroFlight_eval : (zeroFlight Y).val.eval = Set.indicator GoodIn Y.val.eval := by
  change (zeroRep Y.val).eval = _
  rw [zeroRep_eval, Y.property.1.point]

include H in
/-- One spatial step, comparing the original density to its restriction at
the scheduled fine threshold. Both pushes use the original coupling. -/
theorem postingGasZero {U : Config G (A.B.a.S.side m n)} (hu : flags (B).threshold U = ∅) :
    0 < (S).push Y.val.beta Y.val.eval U ∧
    0 < (S).push Y.val.beta (Set.indicator GoodIn Y.val.eval) U ∧
    |Real.log ((S).push Y.val.beta Y.val.eval U /
      (S).push Y.val.beta (Set.indicator GoodIn Y.val.eval) U)| ≤
      2 * Vₘ * Time.forecastE A.B.a m ∧
    2 * Vₘ * Time.forecastE A.B.a m ≤ Vₘ * A.B.a.clock.allowance m / 32 := by
  rw [← zeroFlight_eval Y]
  exact postingGasStep H Y (zeroFlight Y) rfl rfl (zeroFlight_listing Y) hu

end YM.PhysicalNext.Repeat.ClearanceR
