import NuitDisqueHaar

/-!
The full chart identity is derived from the quotient decomposition
and the measure-preserving partition of continuous links in each fiber.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.Copies
open YM.Copies.Carre
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 3200000
set_option maxRecDepth 3200

variable {n : Side} {R V Y Flag : Type*} [MeasurableSpace R] [MeasurableSpace V]

structure Frame (n : Side) (hn : 2 ≤ n.val) (D : Core Y V)
    (coord : Tile → Fine n → Option (Y × V)) (cut : Fine n → ℝ)
    (bad : Fine n → Flag) (E : Mark) (R : Type*) [MeasurableSpace R] where
  dr : Measure R
  finite : IsFiniteMeasure dr
  split : ∀ a : Bool, Cut n (if a then parity E else false) dr
    (Measure.pi (fun _ : ↥E => D.dv))
  outer : R → ℝ
  flags : R → Flag
  y : R → ↥E → Y
  coordinates : ∀ a r v (i : ↥E), D.localValue a (coord i ((split a).join hn (r,v))) =
    D.value a (D.collar a (y r i)) (v i)
  action : ∀ a r v, cut ((split a).join hn (r,v)) =
    outer r + ∑ i : ↥E, D.L (D.collar a (y r i)) (v i)
  common : ∀ a r v, (∀ i : ↥E, D.T (D.collar a (y r i)) (v i)) →
    bad ((split a).join hn (r,v)) = flags r

variable {hn : 2 ≤ n.val} {D : Core Y V} {coord : Tile → Fine n → Option (Y × V)}
    {cut : Fine n → ℝ} {bad : Fine n → Flag} {E : Mark}

def Frame.charts (F : Frame n hn D coord cut bad E R) :
    Charts D (YM.Wilson.prior (groupe Om) n) (fun b => Sector n (holo b)) coord cut bad E R where
  dr := F.dr
  mult := massLinks n
  join a r v := (F.split a).join hn (r,v)
  outer := F.outer
  flags := F.flags
  y := F.y
  haar a f hi := by
    letI := F.finite
    exact (F.split a).haar hn f hi
  coordinates := F.coordinates
  split := F.action
  common := F.common

#print axioms Frame.charts
end Disk.Engine
