import NuitDisqueAtlas

/-!
Physical contract B, conditional only on the construction of the
charts, filling, truncation, reference tightness and local sampling.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4800000
set_option maxRecDepth 8192

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω}
    {s : Atlas} {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}

def Geometry.model (G : Geometry s H J h B q) (E : GasEngine H.levels H)
    (b : ℕ) (hN : 4 ≤ (H.S.side J 0).val) (hh : h ≤ J)
    (P : PathLaw ν H J) [IsProbabilityMeasure ν]
    (T : G.Typical) (sample : G.Sampling P)
    (hp : 0 < gasP81 H J 0 0) (hq : 0 < q)
    {η : ℝ} (hd : Disagreement ν (fun b => P.event (target b) J)
      (fun b => P.event (target b) h) η)
    (he : Real.exp (184*81*B) * η ≤ gasP81 H J 0 0 * (q/2)) :
    Model (s.spaces H h Ω) ((run81 reading (81*B) b h H E).trial J) B
      (YM.Copies.boxZ (H.β J 0 J / 81) (H.S.side J 0).val false
        (H.S.side J 0).val (H.S.side J 0).val) q := by
  let n := H.S.side J 0
  letI : ∀ i, NeZero (Square n.val i) := sides_pos n.property n.property n.property
  let d : Draws n.val (H.β J 0 J / 81) (gasP81 H J 0 0) G.D ν
      (fun b => P.event (target b) J) G.coord (P.u h) := sample
  have gasIn := gas_at E hh hp
  have hs := E.selected
  have hη : η ≤ gasP81 H J 0 0 * (q/2) := by
    rcases le_total η 0 with hη | hη
    · exact hη.trans (by positivity)
    · have hB := G.fill.Bpos
      exact (le_mul_of_one_le_left hη (Real.one_le_exp_iff.mpr (by positivity))).trans he
  have hpro (A : Mark) := Draws.probe_int G.fill A d
  have hco := P.probe_eq hs hh G.fill G.meas
  have hreg := regular_inputs G.fill (hs.represents J 0 h hh).good G.meas G.mkcut
    G.trunc gasIn.dirty
  have href (A : Mark) (_ : A ≠ ∅) :
      Reference G.D (dx H h) (tags H h) G.coord (act H J h) (bad (rep H J h)) ∅
        (sharp (rep H J h)) A (gasP81 H J 0 0) q ((run81 reading (81*B) b h H E).trial J).gasError := by
    simp only [run81]
    exact ⟨G.clean P hs hh T hd hη A, gasIn.bound⟩
  have heq : Disk.Wilson.partition (Square n.val) (H.β J 0 J / 81) =
      YM.Copies.boxZ (H.β J 0 J / 81) n.val false n.val n.val :=
    Disk.Wilson.partition_eq (H.β J 0 J / 81) n.property n.property n.property
  refine Eq.mp (congrArg (fun z => Model (s.spaces H h Ω)
    ((run81 reading (81*B) b h H E).trial J) B z q) heq) ?_
  exact {
    fineProb := law_prob (Square n.val) (H.β J 0 J / 81) 81
    core := G.D
    ε₀ := G.ε
    fill := G.fill
    K := d.K
    allowed := d.lift_meas
    fineInt := d.fine_int G.fill
    ν := ν
    law := inferInstanceAs (IsProbabilityMeasure ν)
    x := P.u h
    coord := G.coord
    SJ := fun b => P.event (target b) J
    Sh := fun b => P.event (target b) h
    p := gasP81 H J 0 0
    hp := hp
    fineProbRef := P.fine_ref
    history := d.history hN
    disagreement := η
    coupling := hd
    loss := he.trans (mul_le_mul_of_nonneg_left (by linarith : q/2 ≤ q) hp.le)
    dx := dx H h
    S := tags H h
    bad := bad (rep H J h)
    empty := (∅ : Support (H.S.side h 0))
    act := act H J h
    cut := G.cut
    gas := gas H J h
    sharp := sharp (rep H J h)
    trunc := G.trunc
    envelope := gasIn.envelope
    charts := G.charts
    regular := hreg
    probeInt := hpro
    coarse := hco
    reference := href
  }

variable {S : Sheet G81} {D : Rolls S} {θ : Protection D} {M C : ℝ} {k m : ℕ}

def Experiment (H : YM.RG.History G81) (J h : ℕ) (B q : ℝ) : Prop :=
  ∃ (s : Atlas) (G : Geometry s H J h B q), G.Typical ∧
    ∃ (Ω : Type) (_ : MeasurableSpace Ω) (ν : Measure Ω), IsProbabilityMeasure ν ∧
      ∃ (P : PathLaw ν H J), Nonempty (G.Sampling P)

def Experiments (θ : Protection D) (M C : ℝ) (k m : ℕ) : Prop :=
  ∀ q : ℝ, 0 < q → ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81)
    (E : GasEngine H.levels H), Profile81 θ M C k m (81*B) b h H E →
    ∀ J : ℕ, max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J → Experiment H J h B q

lemma size_four {b : ℕ} (hper : (H.S.period 0).val = b) (hd : 4 ∣ b) :
    4 ≤ (H.S.side J 0).val := by
  rw [length hper J]
  have hb : 0 < b := hper ▸ (H.S.period 0).property
  exact (Nat.le_of_dvd hb hd).trans
    (Nat.le_mul_of_pos_right _ (H.S.denominator J).property)

theorem realized81 (hM : 0 < M) (hC : 0 < C) (hex : Experiments θ M C k m) :
    Realized (family81 θ M C k m reading) := by
  intro q hq
  obtain ⟨M',hm,hb⟩ := gasBudget81_exists
  filter_upwards [hex q hq, weighted_loss θ hM C k m hm hq, profile81_positive θ hM hC k m,
    bar81.eventually (eventually_ge_atTop (1:ℝ))] with B he hl hp hx
  intro r hr
  obtain ⟨b,h,H,E,pf,rfl⟩ := hr
  intro J hJ
  change max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J at hJ
  have hh := (le_max_left _ _).trans hJ
  have pos := hp b h H E pf J hh 0 0
  have loss := hl b h H E pf J hJ
  obtain ⟨s,G,ht,Ω,mΩ,ν,prob,P,⟨d⟩⟩ := he b h H E pf J hJ
  letI := prob
  obtain ⟨hd,_,_,_,_,hw,_⟩ := pf
  have hn := size_four (J := J) hw.period hd
  have disc := P.disagreement hb hw.selected (hw.bar.symm ▸ hx) hw.penalty target hh
  obtain ⟨size,beta⟩ := trial_size (81*B) b h H E J hw.period
  rw [size, beta]
  exact ⟨(H.S.side J 0).property, _, ⟨G.model E b hn hh P ht d pos hq disc loss⟩⟩

theorem physicalB (hM : 0 < M) (hC : 0 < C) (hex : Experiments θ M C k m)
    (hd : ContractD (family81 θ M C k m reading)) :
    ContractB (family81 θ M C k m reading) :=
  Disk.contractB _ (realized81 hM hC hex) hd

#print axioms Geometry.model
#print axioms realized81
#print axioms physicalB
end Disk.Engine
