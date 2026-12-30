import NuitGazMiroir
import NuitGazDamiers
import NuitDisqueTypique
import NuitDisqueLecture

/-!
For each selected profile the divisibility of the base period supplies
a compatible tiling at every cutoff. The deterministic small-chord test
and the two-half decomposition suffice for the reference estimate.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Chess Disk.Chess.Torus
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192
attribute [local instance] Atlas.mv Atlas.ml Atlas.mr

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {M C x q B ε : ℝ} {k d b h J l : ℕ} {a : Atlas}
    {H : YM.RG.History G81} {E : GasEngine H.levels H}
    {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω}

lemma Tiles.exists_cells {n : Side} (hd : 2*l ∣ n.val) :
    ∃ m : ℕ, NeZero (m+m) ∧ (m+m)*l = n.val := by
  obtain ⟨m,hm⟩ := hd
  have he : (m+m)*l = n.val := by rw [hm]; ring
  exact ⟨m, ⟨fun h => (show 0 < n.val from n.property).ne' (by rw [← he,h,zero_mul])⟩, he⟩

lemma Tiles.tiling (hd : 2*l ∣ d+1) (pf : Profile81 θ M C k d x b h H E) (j : ℕ) :
    ∃ m : ℕ, NeZero (m+m) ∧ (m+m)*l = (H.S.side j 0).val := by
  have hb := dvd_trans hd pf.2.1
  obtain ⟨_,_,_,_,_,hw,_⟩ := pf
  apply exists_cells
  rw [length hw.period]
  exact dvd_mul_of_dvd_left hb _

lemma Tiles.multiple (hl : 2 ≤ l) : 2*l ∣ Nat.lcm 32 (2*l) - 1 + 1 := by
  have hp := Nat.lcm_pos (by decide : 0 < 32) (by omega : 0 < 2*l)
  rw [Nat.sub_add_cancel hp]
  exact Nat.dvd_lcm_right _ _

def Geometry.Passes (G : Geometry a H J h B q) (u : ℝ) : Prop :=
  ∀ z ∈ tags H h false, (∀ f, G81.chord (faceValue z f) < u) →
    ∀ i, readAt G.D G.coord false i z = 1

def Tiles.Splits (P : PathLaw ν H J) (h l : ℕ) (u : ℝ) : Prop :=
  ∀ (m : ℕ) [NeZero (m+m)], (m+m)*l = (H.S.side h 0).val →
    ∀ (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m),
      Nonempty (Chess.Split (Chess.weight (ν.map (P.u h))
        (spread H h u (Tiles.face l f))) (reflection i a))

def Geometry.dissemination (G : Geometry a H J h B q)
    (P : PathLaw ν H J) (R : ScaleData H J h x q l) (hl : 2 ≤ l)
    (hp : G.Passes (testRadius x)) (hs : Tiles.Splits P h l (testRadius x))
    (m : ℕ) [NeZero (m+m)] (hm : (m+m)*l = (H.S.side h 0).val) :
    G.Dissemination P m where
  σ := R.σ
  A := R.A
  Λ := R.Λ
  δ := R.δ
  w := R.w
  t := R.t
  u := testRadius x
  valid := R.valid
  hb := R.hb
  ht := R.ht
  ht' := R.ht'
  hu := R.hu.le
  hu' := R.hu'
  face := Tiles.face l
  injective := Tiles.injective hl hm
  centre := Tiles.centre l
  pass := hp
  split := hs m hm
  scale := R.scale m hm

theorem typical81 (θ : Protection D) (hM : 0 < M) (hC : 0 < C) (k d : ℕ)
    (hl : 2 ≤ l) (hd : 2*l ∣ d+1) (hq : 0 < q) (hε : 0 < ε) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81) (E : GasEngine H.levels H),
      Profile81 θ M C k d (81*B) b h H E →
      ∀ J : ℕ, h ≤ J → ∀ {a : Atlas} (G : Geometry a H J h B q)
        {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω} [IsProbabilityMeasure ν]
        (P : PathLaw ν H J),
      (((H.S.side h 0).val : ℝ)^2 * testRadius (81*B) ≤ ε →
        G.Passes (testRadius (81*B))) →
      Tiles.Splits P h l (testRadius (81*B)) → G.Typical := by
  filter_upwards [scales81 θ hM hC k d l q hq ε hε] with B hB
  intro b h H E pf J hJ a G Ω _ ν _ P hp hs
  obtain ⟨hu,hr⟩ := hB b h H E pf
  obtain ⟨r⟩ := hr J hJ
  obtain ⟨m,hz,hm⟩ := Tiles.tiling hd pf h
  letI : NeZero (m+m) := hz
  obtain ⟨_,_,_,_,_,hw,_⟩ := pf
  exact (G.dissemination P r hl (hp hu) hs m hm).typical hw.selected hJ

#print axioms Tiles.tiling
#print axioms typical81
end Disk.Engine
