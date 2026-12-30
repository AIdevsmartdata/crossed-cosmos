import NuitGazRayon
import NuitDisqueVolume
import NuitGazFamille

/-! Scale data for the physical representative at the observation
level. A fixed side length ℓ may be applied to every exact tiling. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Chess.Torus
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192

structure ScaleData (H : History G81) (J h : ℕ) (x q : ℝ) (ℓ : ℕ) where
  σ : ℝ
  A : ℝ
  Λ : ℝ
  δ : ℝ
  w : ℝ
  t : ℝ
  valid : (H.rep J 0 h).Lawful σ A Λ δ w
  hb : 0 ≤ (H.rep J 0 h).beta
  ht : 0 < t
  ht' : t ≤ (H.rep J 0 h).p.threshold
  hu : 0 < testRadius x
  hu' : testRadius x ≤ (H.rep J 0 h).p.threshold
  scale : ∀ m : ℕ, ∀ [NeZero (m+m)], (m+m)*ℓ = (H.S.side h 0).val →
    (Fintype.card (mesh H h) : ℝ) *
      Real.exp (budget (H.rep J 0 h) A Λ δ w t (testRadius x) m) ≤ gasP81 H J 0 0 * (q/2)

namespace Scales

lemma cells (m : ℕ) [NeZero (m+m)] : Fintype.card (Cells m) = (m+m)^4 := by
  unfold Cells Grid Chess.Torus.Circle
  rw [Fintype.card_fun,ZMod.card,Fintype.card_fin]

lemma mesh_size (H : History G81) (h : ℕ) :
    (Fintype.card (mesh H h) : ℝ) = Fintype.card PlaqAxes * gasVolume H.S 0 h := by
  unfold mesh Face
  rw [Fintype.card_prod,Nat.cast_mul,mul_comm]

lemma tiled {m ℓ : ℕ} [NeZero (m+m)] (S : Schedule) (h : ℕ)
    (ht : (m+m)*ℓ = (S.side h 0).val) :
    gasVolume S 0 h = Fintype.card (Cells m) * (ℓ : ℝ)^4 := by
  rw [gasVolume,site_card,← ht,cells,mul_pow,Nat.cast_mul,Nat.cast_pow ℓ]

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

lemma physical_safe (B : Org.Bolt A) {N h : ℕ} (hh : h ≤ N) :
    SafePost A N 0 (ladderRadius A.B.a h) h (B.history N 0 h) := by
  let H := A.B.bake.make B.history
  have act := ((B.sticks N 0).prices h (Nat.zero_le h) hh).1
  have live : Lives (Roof.spatial A).bake N h 0 (B.history N 0 h) :=
    ⟨act.path,act.point,act.clip,act.valid,trivial⟩
  exact ⟨live, topGap H B.choice N 0 h hh,
    (B.choice.represents N 0 h hh).band, eval_nonneg H B.choice N 0 h hh⟩

variable {T : Stage} {C M x : ℝ} {k h J : ℕ}

lemma lower (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hM : 0 < M) (wr : WilsonReturn81 A B M) (hh : h ≤ J) :
    Real.exp (-(((A.B.a.S.period 0).val : ℝ)^4 * (Real.log x)^2)) ≤
      2 * gasP81 (A.B.bake.make B.history) J 0 0 := by
  have he := NuitGaz.bill u b (Nat.zero_le h) (gasFloorSafe81 B J)
  have hc : Real.exp (-(((A.B.a.S.period 0).val : ℝ)^4 * (Real.log x)^2)) ≤
      gasFloor81 B J (gasRadius81 A 0) := by
    rw [← NuitGaz.volZero]
    unfold gasVolume gasFloor81 gasForced81
    unfold gasVolume at he
    exact Real.exp_monotone (by linarith only [he])
  have hl := (NuitGaz.logVolume A.B.a.S h).trans (NuitGaz.volBound u b le_rfl).1
  have hs : A.B.a.S.scale h ≤ 4*A.B.a.clock.bar := by
    rw [b.bar]
    linarith only [hl,u.pos]
  obtain ⟨_,_,_,_,_,_,all⟩ := wr J h hh hs
  have h0 := NuitGaz.leak u b hM B J 0
  linarith only [hc,(all 0 0).2.1,h0.2]

lemma cost (B : Org.Bolt A)
    (u : NuitGaz.Uniform T C M 1 x k) (b : NuitGaz.Box A.B.a T C x k h)
    (hh : h ≤ J) {m ℓ : ℕ} [NeZero (m+m)]
    (ht : (m+m)*ℓ = (A.B.a.S.side h 0).val) :
    let a := A.B.a
    let R := B.history J 0 h
    let P := (a.params h).paths
    let L := a.clock.loopCap h
    let D := a.clock.allowance h
    let w := a.clock.forcedAllowance h
    (Faces.excess R P L D w + Faces.tubeCost R P L D (gasRadius81 A h)) /
      Fintype.card (Cells m) ≤ (ℓ : ℝ)^4 * (Real.log x)^2 := by
  have he := NuitGaz.bill u b le_rfl (physical_safe B hh)
  have hp : (0 : ℝ) < Fintype.card (Cells m) := by positivity
  dsimp only
  apply (div_le_iff₀ hp).mpr
  rw [tiled _ _ ht] at he
  unfold Faces.excess
  rw [mul_add]
  have hw : (Fintype.card (Site (A.B.a.S.side h 0)) : ℝ) =
      Fintype.card (Cells m) * (ℓ:ℝ)^4 := tiled _ _ ht
  change gasExError A 0 h (B.history J 0 h) +
    Fintype.card (Site (A.B.a.S.side h 0))*A.B.a.clock.forcedAllowance h +
    gasTubeCost A 0 h (B.history J 0 h) (gasRadius81 A h) ≤ _
  rw [hw]
  exact he.trans_eq (by ring)

end Scales
end Disk.Engine
