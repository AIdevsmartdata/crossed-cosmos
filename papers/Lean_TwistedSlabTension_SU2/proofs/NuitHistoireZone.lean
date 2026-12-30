import NuitHistoireMarges
import NuitHistoireLecture

/-!
The observation box has half-side 0.2495 in the long directions.
The three extra lattice units include rounding and face endpoints.
Only the reading of the base tile requires a gauge and support check.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ}

namespace Chain

def baseTile (n : Side) : Set (Site n) :=
  {y | ∀ d : Axis, d = 0 ∨ d = 1 →
    (n.val : ℤ) ≤ 2000 * (Lattice.lift y (axesPerm d) + 3) ∧
    2000 * (Lattice.lift y (axesPerm d) - 3) ≤ 999 * (n.val : ℤ)}

theorem inside_base (hwide : 2000*(margin H h+3) < (H.S.side h 0).val) (t : Tile) :
    Set.MapsTo (affine (Carre.mirror t) 0) (baseTile (H.S.side h 0)) (region H h t) := by
  intro y hy d hd
  let n := H.S.side h 0
  let u := Lattice.lift y (axesPerm d)
  have he : (n.val : ℤ) ≤ 2000 * (u + 3) ∧ 2000 * (u - 3) ≤ 999 * (n.val : ℤ) := hy d hd
  have hm : 2000 * (margin H h+3) < n.val := hwide
  have hx : (margin H h : ℤ) < u ∧ 2 * (u + margin H h) < n.val := by omega
  have hz : Lattice.lift (affine (Carre.mirror t) 0 y) (axesPerm d) =
      sideSign (rev t d) u := by
    apply (ZMod.valMinAbs_spec _ _).mpr
    constructor
    · simp [sideSign,affine, Carre.mirror, Signed.act,u,Lattice.lift]
    · change -(n.val : ℤ) < sideSign (rev t d) u * 2 ∧ sideSign (rev t d) u * 2 ≤ n.val
      unfold sideSign
      split <;> omega
  rw [hz]
  unfold band
  have hh : sideSign (rev t d) (sideSign (rev t d) u) = u := by
    cases rev t d <;> simp [sideSign]
  rw [hh]
  exact hx

/-- The covariance and endpoint argument in YM.Cells.Interior.unchanged,
applied here to a reading with arbitrary target type. -/
theorem move_support {n : Side} {K M : Set (Site n)} {X : Type*}
    (f : Config G81 n → X) (hi : GaugeInvariant f) (hl : LocalOn K f)
    (s : Signed) (hs : Set.MapsTo (affine s 0) K M) :
    GaugeInvariant (f ∘ pull s 0) ∧ LocalOn M (f ∘ pull s 0) := by
  constructor
  · intro t U
    change f (pull s 0 (Lattice.gauge t U)) = _
    have he : pull s 0 (Lattice.gauge t U) = Lattice.gauge (t ∘ affine s 0) (pull s 0 U) := by
      funext ⟨x,i⟩
      change ((posDir i).rotate s).read (Lattice.gauge t U) (affine s 0 x) = _
      rw [Step.gauge_read]
      simp only [Lattice.gauge, Step.vec_rotate, Step.vec_pos, pull, affine, Signed.act_add,
        add_zero,Function.comp_apply]
    rw [he]
    exact hi _ _
  · intro u v ha
    apply hl
    intro p hz hz'
    let d := (posDir p.2).rotate s
    let x := affine s 0 p.1
    change d.read u x = d.read v x
    have hh : x ∈ M := hs hz
    have hw : x + d.vec ∈ M := by
      simpa only [x,d,Step.vec_rotate,Step.vec_pos,affine,add_zero,Signed.act_add] using hs hz'
    generalize d = D at *
    rcases D with ⟨k,w|w⟩
    · exact ha (x,k) hh hw
    change (u (x-step k,k))⁻¹ = (v (x-step k,k))⁻¹
    rw [ha]
    · simpa [Step.vec,sub_eq_add_neg] using hw
    · simpa using hh

def tiled (H : YM.RG.History G81) (h J : ℕ) : Cones H h J Tile where
  region := region H
  covers j _ _ := region_step H j
  apart j _ _ := region_disjoint H j

variable {S : Sheet G81} {D : Rolls S} {θ : Protection D} {M C : ℝ} {k m : ℕ}

private lemma fit_nat {r b : ℕ} {u : ℝ} (hx : (r:ℝ)+1 < u)
    (hb : 100*u^2 ≤ (b:ℝ)) : r < b := by
  have hh : (r:ℝ) < b := by nlinarith [Nat.cast_nonneg (α := ℝ) r]
  exact_mod_cast hh

theorem enough (θ : Protection D) (M C : ℝ) (k m : ℕ) :
    ∀ᶠ x : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81) (E : GasEngine H.levels H),
    Profile81 θ M C k m x b h H E → 2000*(margin H h + 3) < (H.S.side h 0).val := by
  let r : ℕ := 2000 * (18 * (S.first + 4) + 3)
  filter_upwards [Real.tendsto_log_atTop.eventually_gt_atTop ((r:ℝ)+1)] with x hx
  intro b h H E hp
  obtain ⟨_,_,hb,_,_,hw,_⟩ := hp
  have he : 2000 * (margin H h + 3) = r := by
    unfold margin
    rw [hw.initial.stage (h+1) le_rfl]
  have hr : r < b := fit_nat hx hb
  rw [he,Disk.Engine.length hw.period]
  exact hr.trans_le (Nat.le_mul_of_pos_right _ (H.S.denominator h).property)

end Chain

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {s : Atlas} {B q : ℝ}
namespace Geometry
variable (G : Geometry s H J h B q)

structure BaseReading : Prop where
  ml : s.ml = MeasurableSpace.comap
    (fun z => (G.D.localValue true z, G.D.localValue false z)) inferInstance
  gauge : ∀ a, GaugeInvariant (readAt G.D G.coord a 0)
  support : ∀ a, LocalOn (Chain.baseTile (H.S.side h 0)) (readAt G.D G.coord a 0)
  symmetry : ∀ a t, readAt G.D G.coord a t =
    readAt G.D G.coord a 0 ∘ pull (Carre.mirror t) 0

variable {G}

private theorem BaseReading.test_eq (g : G.BaseReading)
    {A : Set (Local s.Y s.V)} (ha : MeasurableSet A) (t r : Tile)
    (U V : fields H h) (he : ∀ a, readAt G.D G.coord a t U = readAt G.D G.coord a r V) :
    Chain.Cones.test (G.coord t) A U = Chain.Cones.test (G.coord r) A V := by
  have hh : G.coord t U ∈ A ↔ G.coord r V ∈ A := by
    change @MeasurableSet _ s.ml A at ha
    rw [g.ml] at ha
    obtain ⟨B,hB,rfl⟩ := ha
    exact iff_of_eq (congrArg (fun p => p ∈ B) (Prod.ext (he true) (he false)))
  by_cases ht : G.coord t U ∈ A
  · simp [Chain.Cones.test,ht,hh.mp ht]
  · simp [Chain.Cones.test,ht,mt hh.mpr ht]

def BaseReading.footprint (g : G.BaseReading)
    (hw : 2000*(Chain.margin H h + 3) < (H.S.side h 0).val) : G.Footprint where
  cones := Chain.tiled H h J
  readings := by
    have hs (a : Bool) (t : Tile) : GaugeInvariant (readAt G.D G.coord a t) ∧
        LocalOn (Chain.region H h t) (readAt G.D G.coord a t) := by
      rw [g.symmetry a t]
      exact Chain.move_support _ (g.gauge a) (g.support a) _ (Chain.inside_base hw t)
    refine ⟨G.mc,fun t A hA => ⟨?_,measurable_const.indicator (G.mc t hA),?_,1,?_⟩⟩
    · intro k U
      exact g.test_eq hA t t _ _ (fun a => (hs a t).1 k U)
    · intro U V he
      exact g.test_eq hA t t U V (fun a => (hs a t).2 U V he)
    · intro U
      unfold Chain.Cones.test Set.indicator
      split <;> simp
  symmetry := by
    intro t A hA
    funext U
    exact g.test_eq hA t 0 U _ (fun a => congrFun (g.symmetry a t) U)
  cut := Chain.region_inside H J

theorem BaseReading.experiment (g : G.BaseReading)
    (hw : 2000*(Chain.margin H h + 3) < (H.S.side h 0).val)
    (hh : h ≤ J) (hn : 2 ≤ (H.S.side J 0).val)
    (ht : G.Typical) : Experiment H J h B q :=
  (g.footprint hw).experiment hh hn ht

#print axioms Chain.enough
#print axioms BaseReading.experiment
end Geometry

variable {S : Sheet G81} {D : Rolls S} {θ : Protection D} {M C : ℝ} {k m : ℕ}

def HasBase (θ : Protection D) (M C : ℝ) (k m : ℕ) : Prop :=
  ∀ q : ℝ, 0 < q → ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81)
    (E : GasEngine H.levels H), Profile81 θ M C k m (81*B) b h H E →
    ∀ J : ℕ, max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J →
      ∃ (s : Atlas) (G : Geometry s H J h B q), G.BaseReading ∧ G.Typical

theorem HasBase.experiments (hd : HasBase θ M C k m) :
    Experiments θ M C k m := by
  intro q hq
  filter_upwards [hd q hq,bar81.eventually (Chain.enough θ M C k m)] with B he hw
  intro b h H E hp J hj
  have hh : h ≤ J := (le_max_left _ _).trans hj
  obtain ⟨s,G,g,ht⟩ := he b h H E hp J hj
  have hw' := hw b h H E hp
  obtain ⟨h4,_,_,_,_,wait,_⟩ := hp
  have hn := size_four (J := J) wait.period h4
  exact g.experiment hw' hh (by omega) ht

theorem HasBase.realized (hd : HasBase θ M C k m) (hM : 0 < M) (hC : 0 < C) :
    Realized (family81 θ M C k m reading) :=
  realized81 hM hC hd.experiments

theorem HasBase.contract (hd : HasBase θ M C k m) (hM : 0 < M) (hC : 0 < C)
    (spectral : ContractD (family81 θ M C k m reading)) :
    ContractB (family81 θ M C k m reading) :=
  physicalB hM hC hd.experiments spectral

#print axioms HasBase.realized
#print axioms HasBase.contract
end Disk.Engine
