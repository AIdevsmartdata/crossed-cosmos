import NuitDisqueRepere
import NuitDisquePhysique

/-!
Physical data for a simultaneous disk layout on the observation torus.
Continuous Haar coordinates are retained to prove the chart identities.
Only two real observables generate the measurable space used by the
descent kernel, so no gauge choice is needed in the locality argument.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 6200

variable {Y I : Type} [Fintype I] {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}

def pairReading (D : Core Y (I → S.El)) (z : Local Y (I → S.El)) : ℝ × ℝ :=
  (D.localValue true z, D.localValue false z)

structure LayoutData (Y I : Type) [Fintype I] (H : YM.RG.History G81)
    (J h : ℕ) (B q : ℝ) where
  hn : 2 ≤ (H.S.side h 0).val
  D : Core Y (I → S.El)
  A : Mark → Type
  fA : ∀ M, Fintype (A M)
  ε : ℝ
  r : ℝ
  stable : Collar.Stable D B ε r
  coord : Tile → fields H h → Local Y (I → S.El)
  observable : ∀ a i, Measurable (readAt D coord a i)
  cut : fields H h → ℝ
  mkcut : Measurable cut
  trunc : ∀ z, |act H J h z - cut z| ≤ q
  layout : ∀ M : Mark, Layout (H.S.side h 0) hn D coord cut (bad (rep H J h)) M (A M)

namespace LayoutData

attribute [local instance] LayoutData.fA
variable (P : LayoutData Y I H J h B q)

def atlas : Atlas where
  Y := Y
  V := I → S.El
  R M := Outside (H.S.side h 0) (P.A M)
  mv := inferInstance
  ml := MeasurableSpace.comap (pairReading P.D) inferInstance
  mr _ := inferInstance

lemma meas (a : Bool) :
    @Measurable _ _ P.atlas.ml _ (P.D.localValue a) := by
  have hp : @Measurable _ _ P.atlas.ml _ (pairReading P.D) := by
    intro S hS
    exact ⟨S,hS,rfl⟩
  cases a
  · exact measurable_snd.comp hp
  · exact measurable_fst.comp hp

lemma coord_meas (i : Tile) :
    @Measurable _ _ _ P.atlas.ml (P.coord i) := by
  intro S hS
  obtain ⟨T,hT,rfl⟩ := hS
  exact ((P.observable true i).prodMk (P.observable false i)) hT

def geometry : Geometry P.atlas H J h B q where
  D := P.D
  ε := P.ε
  fill := P.stable.filling
  coord := P.coord
  mc := P.coord_meas
  md := P.meas
  cut := P.cut
  mkcut := P.mkcut
  trunc := P.trunc
  charts M := ((P.layout M).frame P.stable.haar).charts

attribute [local instance] Atlas.mv

lemma induced :
    P.atlas.ml = MeasurableSpace.comap
      (fun z => (P.geometry.D.localValue true z, P.geometry.D.localValue false z))
      inferInstance := rfl

#print axioms geometry
#print axioms induced
end LayoutData
end Disk.Engine
