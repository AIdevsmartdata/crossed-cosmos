import YM.Copies.Moteur

/-!
# Keep the directed data of the history supplied by the copies engine

The proof of `everyPaidLevelGas` follows `everyPaidLevel` in `YM.Copies.Moteur` up to
the final projection. The factor and the bolt refer to the very same alloy.
`smallTorusGas` uses the ordinary wait of `smallTorusWith`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.Legato
open Function Filter Set Lattice RG RG.Shoot Wilson Precision RG.Supply Input Org Extra.Histories Source
open JointLoad JointLoad.Heir JointLoad.Heir.Suite JointLoad.Psalm Clockwork
open AnalyticBridge VerifiedReset Collection Quotes Next.Scheduling Extra.Iteration Song Geo
open ThroughLaunch Roof Push.PriceCompiler Further.StrongStartup SectorNext
open WilsonStartup Progress.DirectedRecipe Time Next.Foundations UVNext.CouplingReset
open Cub Circlet Graces Roost
open scoped Topology BigOperators Classical Matrix.Norms.Frobenius ContDiff Interval InnerProductSpace
variable {G : Gauge}

/-- The levels are indexed by the requested system, and the representatives
in the bolt produce the selected history itself. -/
structure GasEngine (a : Levels G) (H : History G) where
  X : Metals G
  D : Rolls X.p
  A : Alloy X D
  R : Roost.Factor A
  N : Org.Bolt A
  levels : A.B.a = a
  history : A.B.bake.make N.history = H

theorem GasEngine.selected {a : Levels G} {H : History G} (E : GasEngine a H) :
    H.Selected := by
  rw [← E.history]
  exact E.N.choice

set_option maxHeartbeats 2400000 in
theorem everyPaidLevelGas (hG : G.Simple) {b : ℝ} (hb : 0 < b) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (V : Delays θ), s.kernel.penalty = b ∧
      ∀ (Z : Bar V) (I : Wait Z) (a : Levels G), Paid I a → AsDivisors a.S →
        ∃ H : History G, H.levels = a ∧ H.Selected ∧ Nonempty (GasEngine a H) := by
  obtain ⟨K,hKb,hK⟩ := YM.Axial.viable G b hb
  let v : Orders := ⟨4,fun i=>6+i,fun i=>2+i,fun _=>100⟩
  have he : Draft v := by
    refine ⟨le_rfl,fun i j hij=> Nat.add_le_add_left hij 6,fun i j hij=> Nat.add_le_add_left hij 2,fun i j _=>le_rfl,
      fun i=> by change (0:ℝ) < 100; norm_num,fun i=>by change _ ≤ 6+i; omega,fun i=>by change _ ≤ 2+i; omega⟩
  obtain ⟨s,T,p,W,hs,-,H⟩ := multitude_foot hG hK v he (fun _=>1) (fun _=>1)
  let u : Tariffs := ⟨fun _=>0,fun _=>le_rfl,fun _=>1⟩
  let X : Extra.Multi.Scope := ⟨fun _=>1,fun _=>0,fun _=>1,fun _=>le_rfl,fun _=>Nat.zero_lt_one⟩
  obtain ⟨t,-,hx⟩ := H u X
  obtain ⟨⟨D⟩,hk⟩ := hx t le_rfl
  obtain ⟨w,hk⟩ := hk D
  let Q (_ _ : ℕ) : JointLoad.Clockwork.Menu := ⟨Push.SectorMeasure.Chi.canonical,1,0,0,0,0,0,0,one_pos,le_rfl⟩
  let J₀ (_ _ : ℕ) : JointLoad.Folio.Aux := ⟨40,1,1,le_rfl⟩
  let E : Next.Scheduling.Exchange := ⟨0,0,1,1,1,0,0,by norm_num⟩
  let ξ : Extra.Multi.Tariff := ⟨fun _=>1,fun _=>0,fun _=>le_rfl⟩
  obtain ⟨P,hk⟩ := hk w le_rfl (fun _ _=> ⟨1,1,1,1,le_rfl,zero_lt_one,zero_lt_one⟩) (fun _ _=> E) ξ
  obtain ⟨θ,-,hH⟩ := hk _ (fun _=>one_pos)
  let U : Delays θ := ⟨fun _=>0,fun _ _=>0,fun _=>1,fun _=>1⟩
  obtain ⟨V,-,-,hV⟩ := hH Q J₀ U
  refine ⟨_,D,θ,V,?_,fun Z I a ha hdiv => ?_⟩
  · exact (congr_arg KernelChoices.penalty hs).trans hKb
  obtain ⟨hp,B,hB,-,R,-⟩ := hV V (DelayLe.refl _) Z I a ha hdiv
  let A : Alloy (UVExtension.Case.provider s T t) D := ⟨P,θ,V,Z,I,hp,B⟩
  obtain ⟨N⟩ := winning (A := A) hG (R.worksNow hG)
  exact ⟨A.B.bake.make N.history,hB,N.choice,
    ⟨⟨UVExtension.Case.provider s T t,D,A,R,N,hB,rfl⟩⟩⟩

/-- Fixed penalty 401. The bounds and the profile are chosen before the bar.
This retains the factor, representatives, and actual moves for every cutoff. -/
theorem smallTorusGas (hG : G.Simple) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (C x₁ : ℝ) (A : ℕ),
      s.kernel.penalty = 401 ∧ 0 < C ∧
      ∀ x : ℝ, x₁ ≤ x → ∃ H : History G, H.Selected ∧
        Nonempty (GasEngine H.levels H) ∧ H.levels.clock.bar = x ∧
        H.levels.clock.kernel.penalty = 401 ∧
        100 * (Real.log x)^2 ≤ ((H.S.period 0).val : ℝ) ∧
        ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^A ∧
        H.levels.clock.J 0 = s.first ∧ H.levels.clock.stage = s.profile ∧
        H.levels.clock.theta = θ.theta := by
  obtain ⟨s,D,θ,V,hs,h⟩ := everyPaidLevelGas hG (b := 401) (by norm_num)
  refine smallTorusWith (b := 401) (P := fun H => Nonempty (GasEngine H.levels H))
    hG ⟨s,D,θ,V,hs,fun Z I a ha hd => ?_⟩
  obtain ⟨H,hlev,hsel,hgas⟩ := h Z I a ha hd
  refine ⟨H,hlev,hsel,?_⟩
  rw [hlev]
  exact hgas

end YM.PhysicalNext.Repeat.Legato
