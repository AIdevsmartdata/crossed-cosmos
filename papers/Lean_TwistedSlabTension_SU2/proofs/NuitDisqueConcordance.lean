import NuitDisquePlan
import NuitDisqueJauge
import NuitDisqueBorel

/-!
The data needed for locality and typicality are expressed on the
physical coordinates. Frame changes may be different on the original
and flipped collars. The reference test sees a list of actual faces.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 6200

variable {Y I : Type} [Fintype I] {H : YM.RG.History G81} {h J : ℕ} {B q u : ℝ}

namespace LayoutData

def reflector (i : Tile) : Signed :=
  ⟨Equiv.refl _,fun d => Disk.Wilson.rev i (axesPerm.symm d)⟩

variable (P : LayoutData Y I H J h B q)

structure Coherent (S₀ : Set (Site (H.S.side h 0))) (u : ℝ) : Prop where
  gauge : ∀ t U, P.D.Same (P.coord 0 (Lattice.gauge t U)) (P.coord 0 U)
  localize : ∀ U V, Agrees S₀ U V → P.D.Same (P.coord 0 U) (P.coord 0 V)
  mirror : ∀ i U, P.D.Same (P.coord i U) (P.coord 0 (pull (reflector i) 0 U))
  test : ∀ U ∈ tags H h false, ∀ i,
    ∃ (y : Y) (v : I → S.El) (F : Finset (mesh H h)),
      P.coord i U = some (y,v) ∧ (P.D.A y v ↔ ∀ f ∈ F, G81.chord (faceValue U f) ≤ u)

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {P} {S₀ : Set (Site (H.S.side h 0))}

namespace Coherent
variable (g : P.Coherent S₀ u)
include g

theorem invariant (a : Bool) : GaugeInvariant (readAt P.geometry.D P.geometry.coord a 0) :=
  fun t U => (g.gauge t U).read a

theorem support (a : Bool) : LocalOn S₀ (readAt P.geometry.D P.geometry.coord a 0) :=
  fun U V h => (g.localize U V h).read a

theorem symmetry (a : Bool) (i : Tile) :
    readAt P.geometry.D P.geometry.coord a i =
    readAt P.geometry.D P.geometry.coord a 0 ∘ pull (reflector i) 0 :=
  funext fun U => (g.mirror i U).read a

theorem passes (U : fields H h) (hU : U ∈ tags H h false)
    (hu : ∀ f, G81.chord (faceValue U f) < u) (i : Tile) :
    readAt P.geometry.D P.geometry.coord false i U = 1 := by
  classical
  obtain ⟨y,v,F,hz,hA⟩ := g.test U hU i
  have ha := hA.mpr fun f _ => (hu f).le
  change P.D.localValue false (P.coord i U) = _
  rw [hz]
  simp [Core.localValue,Core.value,ha]

#print axioms invariant
#print axioms symmetry
#print axioms passes
end Coherent
end LayoutData
end Disk.Engine
