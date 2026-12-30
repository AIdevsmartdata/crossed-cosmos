import NuitDisqueHistoire
import GasReturn

/-!
A bound on actual disagreement of two indicators, using the law of each
successive pair of levels. The pair laws are the only coupling assumption.
The union contains the defect of the fine field only once.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option synthInstance.maxHeartbeats 280000
set_option maxRecDepth 8192

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    {H : YM.RG.History G81} {J : ℕ}

abbrev fields (H : YM.RG.History G81) (j : ℕ) := YM.Wilson.Config G81 (H.S.side j 0)

structure PathLaw (ν : Measure Ω) (H : YM.RG.History G81) (J : ℕ) where
  u : ∀ i, Ω → fields H i
  meas : ∀ i, Measurable (u i)
  initial : MeasurePreserving (u J) ν (YM.Wilson.law G81 (H.S.side J 0) (H.β J 0 J))
  adjacent : ∀ i, i < J → ∀ A : Set (fields H (i+1)), MeasurableSet A →
    ∀ B : Set (fields H i), MeasurableSet B →
    ν.real ((u (i+1) ⁻¹' A) ∩ (u i ⁻¹' B)) =
      ∫ ω in u (i+1) ⁻¹' A, ∫ V in B,
        (H.levels.clock.op i 0).density (H.β J 0 (i+1)) (u (i+1) ω) V
          ∂YM.Wilson.prior G81 (H.S.side i 0) ∂ν

private lemma firstFiber {G : Gauge} {Q : Type*} [Group Q] {π : G.El →* Q}
    (h : ∀ q : Q, MeasurableSet {u : G.El | π u = q}) :
    MeasurableSet {u : G.El | π u = 1} := h 1

abbrev Target := Set (Axis → YM.Copies.Part Om)

namespace PathLaw
variable (P : PathLaw ν H J)

def event (T : Target) (i : ℕ) : Set Ω :=
  P.u i ⁻¹' Sec (proj Om) (H.S.side i 0) T

lemma event_meas (T : Target) (i : ℕ) : MeasurableSet (P.event T i) :=
  P.meas i (sec_meas (fibers Om) T)

variable [IsProbabilityMeasure ν]

lemma leak_one (T : Target) (i : ℕ) (hi : i < J) :
    ν.real (P.event T (i+1) \ P.event T i) ≤ loss H J 0 i (proj Om) := by
  let A := Sec (proj Om) (H.S.side (i+1) 0) T
  let B := Sec (proj Om) (H.S.side i 0) T
  have ha : MeasurableSet A := sec_meas (fibers Om) T
  have hb : MeasurableSet B := sec_meas (fibers Om) T
  let d := H.levels.clock.op i 0
  let β := H.β J 0 (i+1)
  let c := loss H J 0 i (proj Om)
  have hc : 0 ≤ c := mul_nonneg (Nat.cast_nonneg _) (leak_nonneg _ _)
  let f := fun ω => ∫ V in Bᶜ, d.density β (P.u (i+1) ω) V
    ∂YM.Wilson.prior G81 (H.S.side i 0)
  have hg (ω) : 0 ≤ f ω := integral_nonneg (fun V => d.density_positive _ _ V)
  change ν.real ((P.u (i+1) ⁻¹' A) ∩ (P.u i ⁻¹' Bᶜ)) ≤ c
  rw [P.adjacent i hi A ha Bᶜ hb.compl]
  change (∫ ω in P.u (i+1) ⁻¹' A, f ω ∂ν) ≤ c
  rw [← integral_indicator (P.meas _ ha)]
  calc
    _ ≤ ∫ _ω : Ω, c ∂ν := by
      refine integral_mono_of_nonneg
        (Eventually.of_forall (fun ω => Set.indicator_nonneg (fun w _ => hg w) ω))
        (integrable_const _) (Eventually.of_forall fun ω => ?_)
      by_cases hw : ω ∈ P.u (i+1) ⁻¹' A
      · rw [Set.indicator_of_mem hw]
        exact density_out d (detects Om) (H.levels.blocks i 0).branches β
          (firstFiber (fibers Om)) hb hw
      · rw [Set.indicator_of_notMem hw]
        exact hc
    _ = _ := by simp

lemma leak_chain (T : Target) {h : ℕ} (hh : h ≤ J) :
    ν.real (P.event T J \ P.event T h) ≤
      ∑ i ∈ Finset.Ico h J, loss H J 0 i (proj Om) := by
  induction hh using Nat.decreasingInduction with
  | self => simp
  | of_succ i hi ih =>
    have sub : P.event T J \ P.event T i ⊆
        (P.event T J \ P.event T (i+1)) ∪ (P.event T (i+1) \ P.event T i) := by
      rintro ω ⟨hj,hn⟩
      by_cases hc : ω ∈ P.event T (i+1)
      · exact Or.inr ⟨hc,hn⟩
      · exact Or.inl ⟨hj,hc⟩
    rw [Finset.sum_eq_sum_Ico_succ_bot (Nat.lt_of_succ_le hi)]
    exact (measureReal_mono sub).trans
      ((measureReal_union_le _ _).trans ((add_le_add ih (P.leak_one T i hi)).trans_eq (add_comm _ _)))

lemma disagreement {M : ℝ} (hb : gasBudget81 M) (hs : H.Selected)
    (hx : 1 ≤ H.levels.clock.bar) (hn : H.levels.clock.kernel.penalty = 401)
    (T : Bool → Target) {h : ℕ} (hh : h ≤ J) :
    Disagreement ν (fun b => P.event (T b) J) (fun b => P.event (T b) h)
      (2 * gasLeak81 H J h M) := by
  refine ⟨fun b => P.event_meas _ _, fun b => P.event_meas _ _, fun b => ?_⟩
  let outside := (Plat (proj Om) (H.S.side J 0))ᶜ
  let A := P.u J ⁻¹' outside
  let B := P.event (T b) J \ P.event (T b) h
  let C := P.event (T b)ᶜ J \ P.event (T b)ᶜ h
  have ho : MeasurableSet outside := (plat_meas (firstFiber (fibers Om))).compl
  have he : ν.real A = (YM.Wilson.law G81 (H.S.side J 0) (H.β J 0 J)).real outside := by
    exact congrArg ENNReal.toReal (P.initial.measure_preimage ho.nullMeasurableSet)
  refine ⟨A ∪ (B ∪ C), (P.meas J ho).union
    (((P.event_meas _ _).diff (P.event_meas _ _)).union
      ((P.event_meas _ _).diff (P.event_meas _ _))), ?_, ?_⟩
  · have hb' : ν.real A + ∑ i ∈ Finset.Ico h J, loss H J 0 i (proj Om) ≤
        gasLeak81 H J h M := by
      rw [he]
      exact hb H hs hx hn J h hh
    have low : 0 ≤ ν.real A := measureReal_nonneg
    refine (measureReal_union_le _ _).trans ?_
    have hbc : ν.real (B ∪ C) ≤
        (∑ i ∈ Finset.Ico h J, loss H J 0 i (proj Om)) +
          ∑ i ∈ Finset.Ico h J, loss H J 0 i (proj Om) :=
      (measureReal_union_le _ _).trans
        (add_le_add (P.leak_chain (T b) hh) (P.leak_chain (T b)ᶜ hh))
    linarith
  · intro ω hw
    constructor
    · intro hj
      by_contra hl
      exact hw (Or.inr (Or.inl ⟨hj,hl⟩))
    · intro hl
      by_contra hj
      have hp : P.u J ω ∈ Plat (proj Om) (H.S.side J 0) := by
        by_contra hp
        exact hw (Or.inl hp)
      rw [← sec_union (T b)] at hp
      have hj' : ω ∈ P.event (T b)ᶜ J := hp.resolve_left hj
      have hl' : ω ∉ P.event (T b)ᶜ h := fun h' => Set.disjoint_left.mp (sec_disjoint (T b)) hl h'
      exact hw (Or.inr (Or.inr ⟨hj',hl'⟩))

#print axioms disagreement
end PathLaw
end Disk.Engine
