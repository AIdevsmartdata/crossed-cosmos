import YM.FullVolume.C.Ribbon
import YM.PhysicalNext.RG_NEXT_COMPLETE_REPEATABLE_NONLINEAR_STEP.Slide.Echo
import YM.UVNext.COUPLING_RESET.Probe

/-! Common pre-reset scalar for two constant trials.
The flights supply the path and budget point. Equality of incoming listings
is used only to compute a common truncation order. The vacuum coordinate
`v` is separate from the kinetic coupling `beta` in the token.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Set Lattice RG Pressure Pressure.Tube Tree Wilson Finset MeasureTheory
open ConnectedActivityE6 Shell Coat SliceRows Pulse Mask Raw Matter Pond
open Push Push.AbsoluteSums Gas Ursell Trees Multiple Letter OmitClusters RG Shoot Precision
open SectorMeasure Oriented Reserves
open AnalyticBridge VerifiedReset Collection Quotes UVNext Next.Scheduling Org
open Extra.Iteration Greenbelt Match Song Refrain
open ConnectedActivityE6.Blaze Blaze.March Captain Silica Height Brim Time Supply Input Testing
open PriceCompiler Opera
open JointLoad JointLoad.Heir JointLoad.Heir.Suite JointLoad.Psalm Clockwork Roof Daisy Charity
open Rain Roost Lotus Mallow Marlin Trio
open UVNext.CouplingReset Animals Progress.DirectedRecipe Ovens
open scoped Topology InnerProductSpace Matrix.Norms.Frobenius ContDiff BigOperators Classical

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D} {R : Factor A}
    {N m n : ℕ} {c c₁ : ℝ}

set_option maxHeartbeats 1000000 in
lemma stanzaFee_eq (H : Chord R N m n c c₁) (Y Z : Chord.Flight A N m n)
    (M : Return.Wood A.B m n)
    (U : Roof.Embrasure (U:=A) (Y:=R.shape) (N:=N) (m:=m) (n:=n)
      (fun _ => Y.val) (Set.Icc (0 : ℝ) 0) 0)
    (V : Roof.Embrasure (U:=A) (Y:=R.shape) (N:=N) (m:=m) (n:=n)
      (fun _ => Z.val) (Set.Icc (0 : ℝ) 0) 0)
    (hβ : Y.val.beta = Z.val.beta) (hv : Y.val.v = Z.val.v)
    (hl : Rain.listIn Y.val = Rain.listIn Z.val) :
    stanzaFee U (H.pitch Y) M 0 = stanzaFee V (H.pitch Z) M 0 := by
  have hd : H.pitch Y = H.pitch Z := congrArg H.order hl
  rw [← hd]
  unfold Rain.stanzaFee
  apply congrArg₂ (fun a b : ℝ => a - b)
  · -- Unfold before rewriting so the two guides disappear.
    simp only [Roof.Embrasure.payment, Song.weighty, Song.token, hβ, hv]
  · have hpath : Y.val.path = Z.val.path :=
      Y.property.1.path.trans Z.property.1.path.symm
    have hp : Y.val.p = Z.val.p :=
      Y.property.1.point.trans Z.property.1.point.symm
    have ht : flags (Pressure.temp (A.B.a.clock.hatBeta m))
        (1 : Config G (A.B.a.S.side m n)) = ∅ :=
      UVNext.CouplingReset.flags_one (A.B.a.budget m)
    have hsize := (A.B.a.S.oneStep m n).exact_size
    have hc := (Roof.volumic (m:=m) (n:=n) A R.inn.terms).2
    have hcover := (Nat.mul_one (A.B.a.S.side m n).val).symm
    -- The left side of span is the lifted guide. With multiplicity one
    -- its lifted unit field is definitionally the unit field.
    have hs := Slide.span R.shape A (N:=N) (m:=m) (n:=H.pitch Y) (M:=1)
      (c:=A.B.a.S.side m n) (C':=A.B.a.S.side m n)
      (f:=A.B.a.S.side (m+1) n) (F:=A.B.a.S.side (m+1) n)
      hsize hc hsize hcover (u:=Z.val) (w:=Y.val)
      (Y:=V.houses (V.latch 0)) (K:=U.houses (U.latch 0))
      hpath hp hβ H.paid R.pledging.jewels R.pledging.conducts.full 0 1 ht
    rw [map_zero] at hs
    exact hs

end YM.PhysicalNext.Repeat.ClearanceR
