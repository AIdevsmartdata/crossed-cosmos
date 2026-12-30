import NuitGazParties

/-!
Reference tightness for the selected family. The remaining disk input
is a deterministic implication from small plaquette chords to the
four passing local readings in the untwisted sector.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192
attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {M C x q B ε : ℝ} {k d b h J l : ℕ} {a : Atlas}
    {H : YM.RG.History G81} {E : GasEngine H.levels H}

def cellSide (s : Sheet G81) := 2 * (18 * (s.first + 4) + 3)

def cellPeriod (s : Sheet G81) := Nat.lcm 32 (2*cellSide s) - 1

lemma period_spec (s : Sheet G81) :
    2 * cellSide s ∣ cellPeriod s + 1 ∧ 32 ∣ cellPeriod s + 1 := by
  have hp := Nat.lcm_pos (by decide : 0 < 32)
    (show 0 < 2 * cellSide s by unfold cellSide; omega)
  rw [cellPeriod,Nat.sub_add_cancel hp]
  exact ⟨Nat.dvd_lcm_right _ _,Nat.dvd_lcm_left _ _⟩

theorem splits81 (pf : Profile81 θ M C k d x b h H E) (hh : h ≤ J)
    (hl : 2 ∣ l) (hr : 18 * (s.first+4) + 2 < l/2)
    {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω} [IsProbabilityMeasure ν]
    (P : PathLaw ν H J) (u : ℝ) : Tiles.Splits P h l u := by
  obtain ⟨hb,_,_,_,_,hw,_⟩ := pf
  apply Planes.splits P hw.selected hh _ hl _ u
  · rw [length hw.period]
    exact dvd_mul_of_dvd_left (dvd_trans (by decide : 2 ∣ 4) hb) _
  · unfold Chain.margin
    rw [hw.initial.stage (h+1) le_rfl]
    exact hr

theorem typical_of_pass81 (θ : Protection D) (hM : 0 < M) (hC : 0 < C) (k d : ℕ)
    (hd : 2*cellSide s ∣ d+1) (hq : 0 < q) (hε : 0 < ε) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E →
      ∀ J : ℕ, h ≤ J → ∀ {a : Atlas} (G : Geometry a H J h B q),
      (((H.S.side h 0).val : ℝ)^2 * testRadius (81*B) ≤ ε →
        G.Passes (testRadius (81*B))) → G.Typical := by
  have hl : 2 ≤ cellSide s := by unfold cellSide; omega
  have he : 2 ∣ cellSide s := dvd_mul_right _ _
  have hr : 18 * (s.first+4) + 2 < cellSide s / 2 := by unfold cellSide; omega
  filter_upwards [typical81 θ hM hC k d hl hd hq hε] with B hevent
  intro b h H E pf J hh a G hp
  let L := Chain.complete H J
  letI : IsProbabilityMeasure L.ν := L.prob
  exact hevent b h H E pf J hh G L.path hp (splits81 pf hh he hr L.path _)

#print axioms splits81
#print axioms typical_of_pass81
end Disk.Engine
