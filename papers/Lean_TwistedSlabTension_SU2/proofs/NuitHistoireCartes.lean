import NuitHistoirePartage
import NuitHistoireTestPhysique
import NuitDisqueConcordance

/-!
Physical Haar layouts of the four reflected readings. The remaining
input is the stability estimate on the actual one-tile action.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192
variable {n : Side} {Q : Rep G81 n} {m : ℕ} {Z q R u : ℝ}
local instance squarePosC (n : Side) : ∀ i, NeZero (Disk.Wilson.Square n.val i) :=
  YM.Copies.sides_pos n.property n.property n.property

def layout (h : Disk.Cut.Confined Q Z q R m) (hr : room Q m)
    (hut : u ≤ Q.p.threshold) (E : Mark) :
    Layout n (atLeastTwo (sized hr)) ((tileAction h hr).D u Q.p.threshold hut)
      (coord n) (Disk.Cut.cut Q Z m) (bad Q) E (Exterior n E) where
  wires := assign (lower (sized hr)) E
  outer := outer Q Z m hr
  flags := badOutside Q m hr
  y := collar0 (sized hr)
  coordinates := coordinates (tileAction h hr) (sized hr) sign_comm u Q.p.threshold hut
  action := action h hr hut
  common := common (tileAction h hr) hr hut

variable {H : YM.RG.History G81} {J h : ℕ} {B r : ℝ}
variable (hc : Disk.Cut.Confined (rep H J h) (gasZ81 H J) q R m)
    (hr : room (rep H J h) m) (hut : u ≤ (rep H J h).p.threshold)
    (stable : Collar.Stable ((tileAction hc hr).D u _ hut) B 1 r)

def physical : LayoutData (Carre.Fine (H.S.side h 0)) (I (H.S.side h 0)) H J h B q where
  hn := atLeastTwo (sized hr)
  D := (tileAction hc hr).D u _ hut
  A := Exterior (H.S.side h 0)
  fA _ := inferInstance
  ε := 1
  r := r
  stable := stable
  coord := coord (H.S.side h 0)
  observable := observable (tileAction hc hr) u _ hut
  cut := Disk.Cut.cut (rep H J h) (gasZ81 H J) m
  mkcut := hc.meas
  trunc := hc.approx
  layout := layout hc hr hut

theorem coherent :
    (physical hc hr hut stable).Coherent (Chain.baseTile (H.S.side h 0)) u where
  gauge := gauge_coord (tileAction hc hr) (sized hr) sign_comm hut
  localize := local_coord (tileAction hc hr) (sized hr) sign_comm hut
  mirror := reflect_coord (tileAction hc hr) (sized hr) sign_comm hut
  test U hU i := by
    let W := pull (Carre.mirror i) 0 U
    refine ⟨W,extract W,trial _ i,rfl,?_⟩
    change pass u (fill W (extract W)) ↔ _
    rw [fill_extract]
    exact test_pass (sized hr) hU i

include stable in
theorem exists_layout :
    ∃ (Y J₀ : Type) (_ : Fintype J₀) (P : LayoutData Y J₀ H J h B q),
      P.Coherent (Chain.baseTile (H.S.side h 0)) u :=
  ⟨_,_,_,physical hc hr hut stable,coherent hc hr hut stable⟩

#print axioms layout
#print axioms exists_layout
end Disk.Engine.Patch81
