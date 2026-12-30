import NuitGazLoi
import NuitGazSupport

/-!
Physical splitting of any marked set of cells. Translation removes
the choice of the plane, the two RG cones transport disjoint half-board
tests, and the unconditioned fine Wilson law supplies reflection
positivity. There is no assumption on a factorization of the coarse law.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells Chain Tiles Disk.Chess Disk.Chess.Torus
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 3200000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i : Axis} {j J h m l : ℕ}
    {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω} [IsProbabilityMeasure ν]

lemma shifted_event (P : PathLaw ν H J) (hs : H.Selected) (hh : h ≤ J)
    {A : Set (fields H h)} (hA : MeasurableSet A) (z : Site (H.S.side h 0)) :
    (ν.map (P.u h)).real A =
      ∫ U, conditional hh (flag (Lattice.translate z ⁻¹' A)) U ∂start H J := by
  rw [mass P hs hh hA,shift hh (flag_env hA) z]
  have he : flag A ∘ Lattice.translate z = flag (Lattice.translate z ⁻¹' A) := by
    funext V
    by_cases h : Lattice.translate z V ∈ A <;> simp [flag,h]
  rw [he]

variable [NeZero (m+m)]

def data (P : PathLaw ν H J) (hs : H.Selected) (hh : h ≤ J)
    (hl : 2 ∣ l) (hR : margin H h+2 < l/2) (hm : (m+m)*l = (H.S.side h 0).val)
    (u : ℝ) (f : mesh H h) (i : Axis) (a : Chess.Torus.Circle m) :
    HalfTests i (0:Per (H.S.side J 0)) (H.β J 0 J) G81
      (Chess.weight (ν.map (P.u h)) (spread H h u (Tiles.face l f))) (reflection i a) := by
  let A := checks H h l u f i a
  let r := reflection (ι:=Axis) i a
  let C := cones H h J i
  have ha (c) : MeasurableSet (A c) := checks_meas u f i a c
  have hi (S b) : Interior (C.region h b) (test r A S b) := inside hR hm u f i a S b
  have he (S b) : RG.Envelope (conditional hh (test r A S b)) :=
    conditional_env hh ⟨(hi S b).borel,(hi S b).cost⟩
  refine {
    read := fun S b => conditional hh (test r A S b)
    expectation := ?_
    integrable := fun S => weighted_int _ ((he S true).mul (he S false))
    first := ?_
    last := ?_
    image := copied hh i ha (mirror_checks hl hm u f i a) }
  · intro S
    have hm' : MeasurableSet (Chess.marked (spread H h u (Tiles.face (m:=m) l f)) S) :=
      marked_meas (fun _ => high_meas _ _ _ _) S
    rw [Chess.weight,shifted_event P hs hh hm' (-origin l f i a),moved,
      halves hh ha S (hi S)]
    exact expectation _ _
  · intro S z x y
    have eq := (C.propagate (hi S true) hh le_rfl).localSites _ _
      (agree_first i (margin H J) z x y)
    exact congrArg Complex.re eq
  · intro S z x y
    have eq := (C.propagate (hi S false) hh le_rfl).localSites _ _
      (agree_last i (margin H J) z x y)
    exact congrArg Complex.re eq

omit [NeZero (m+m)] in
theorem splits (P : PathLaw ν H J) (hs : H.Selected) (hh : h ≤ J)
    (hn : 2 ∣ (H.S.side J 0).val) (hl : 2 ∣ l) (hR : margin H h+2 < l/2)
    (u : ℝ) : Tiles.Splits P h l u := by
  intro m _ hm f i a
  exact ⟨(data P hs hh hl hR hm u f i a).decompose hn⟩

#print axioms splits
end Disk.Engine.Planes
