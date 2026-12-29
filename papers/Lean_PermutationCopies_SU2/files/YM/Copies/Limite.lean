import YM.UVExtension.Hearth.Dine
import YM.Copies.Moteur
import YM.Copies.Cauchy

/-!
# NEW FILE. The final statements for the copies group

`everyPaidLevelLimit` : the engine, with the history built by analytic shooting (offset zero), so that the
convergence theorem `UVExtension.Hearth.arrival` of the public files applies (`Settles`).
`copies_theorem` : for at least 28 copies and every large bar `x`, one history on a family of cubic tori, whose
smallest torus has a side between `100 (log x)^2` and `C (log x)^A`, such that at EVERY period the Wilson
probabilities of the sectors (1) agree with those of the effective density of any level `m`, uniformly in the
cutoff, and (2) converge when the cutoff is removed, with no mass lost.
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

lemma settles_of_arrival {H : History G} (hH : H.Selected)
    (h : ∀ (n m : ℕ) (F : Config G (H.S.side m n) → ℂ), Envelope F →
      UVExtension.Arrives (fun N => UVExtension.Hearth.tasting (H.rep N n m) F)) : YM.Copies.Settles H := by
  intro n m F hF
  obtain ⟨z,hz⟩ := h n m F hF
  refine ⟨z, hz.congr' ?_⟩
  filter_upwards [eventually_ge_atTop m] with N hN
  let R := H.rep N n m
  have hs (U : Config G (H.S.side m n)) : SectorNext.Vacuum.stripped R U = Real.exp (-R.scalar) * R.eval U := rfl
  have h1 : ∫ U, SectorNext.Vacuum.stripped R U ∂prior G (H.S.side m n) =
      Real.exp (-R.scalar) * partition G (H.S.side N n) (H.β N n N) := by
    simp_rw [hs]; rw [MeasureTheory.integral_const_mul, H.partition_eq hH N n m hN]
  have h2 : ∫ U, (SectorNext.Vacuum.stripped R U : ℂ) * F U ∂prior G (H.S.side m n) =
      (Real.exp (-R.scalar) : ℂ) * ∫ U, (R.eval U : ℂ) * F U ∂prior G (H.S.side m n) := by
    rw [← MeasureTheory.integral_const_mul]
    refine MeasureTheory.integral_congr_ae (Eventually.of_forall fun U => ?_)
    change (SectorNext.Vacuum.stripped R U : ℂ) * F U = _
    rw [hs]; push_cast; ring
  have he : (Real.exp (-R.scalar) : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr (Real.exp_pos _).ne'
  have hZ : (partition G (H.S.side N n) (H.β N n N) : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr (partition_pos _).ne'
  change UVExtension.Hearth.tasting R F = _
  unfold UVExtension.Hearth.tasting
  rw [h1, h2]; push_cast; field_simp
  rfl

theorem everyPaidLevelLimit (hG : G.Simple) {b : ℝ} (hb : 0 < b) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (V : Delays θ), s.kernel.penalty = b ∧
      ∀ (Z : Bar V) (I : Wait Z) (a : Levels G), Paid I a → AsDivisors a.S →
        ∃ H : History G, H.levels = a ∧ H.Selected ∧ YM.Copies.Settles H := by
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
  obtain ⟨hp,B,hB,-,R,-,-,-,-,-,-,-,-,-,-,-,⟨S⟩,htx,hF₁,hF₂,-⟩ := hV V (DelayLe.refl _) Z I a ha hdiv
  obtain ⟨N⟩ := UVExtension.Spire.utilize R hG S
  obtain ⟨Y,hY,-⟩ := N.exists_bolt
  have hr : UVExtension.Upland.Arc R N Y :=
    ⟨hY,UVExtension.Roads.Unum.commute R (show UVExtension.Roads.Tags.Tax R.shape _ from htx) hF₁ hF₂ hG N,hF₂,hF₁,htx⟩
  let κ : UVExtension.Orchard.Keys N := fun _ _ => UVExtension.Orchard.rose0 N
  have hsel : (UVExtension.Orchard.Path N κ).Selected := hr.centered
  refine ⟨UVExtension.Orchard.Path N κ,hB,hsel,settles_of_arrival hsel fun n m F hF => ?_⟩
  refine UVExtension.Hearth.arrival N κ m n hr (UVExtension.Orchard.rose0 N) tendsto_const_nhds (fun _ => F) ?_
    (Eventually.of_forall fun _ => hF)
  obtain ⟨c,hc⟩ := hF.cost
  exact ⟨⟨c,Eventually.of_forall fun _ => hc⟩,fun ε he => Eventually.of_forall fun _ x => by simpa using he.le⟩
end YM.PhysicalNext.Repeat.Legato

namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

/-- **Sector probabilities of the copies theory: one coupling, one family of cubic tori, uniform in the cutoff,
with a limit when the cutoff is removed.** -/
theorem copies_theorem (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] (hk : 28 ≤ Fintype.card Ω) :
    ∃ (C M x₁ : ℝ) (A : ℕ), 0 < C ∧ 0 < M ∧ ∀ x : ℝ, x₁ ≤ x → ∃ H : History (groupe Ω),
      H.Selected ∧ H.levels.clock.bar = x ∧
      100 * (Real.log x)^2 ≤ ((H.S.period 0).val : ℝ) ∧ ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^A ∧
      ∀ (p : ℕ) (T : Set (Axis → Part Ω)),
        (∀ N m : ℕ, m ≤ N →
          |(law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Sec (proj Ω) _ T) -
            (∫ U in Sec (proj Ω) _ T, (H.rep N p m).eval U ∂prior (groupe Ω) (H.S.side m p)) /
              partition (groupe Ω) (H.S.side N p) (H.β N p N)| ≤
          M * ((H.S.period p).val : ℝ)^4 * Real.exp (-x/2) * (1/3)^m) ∧
        (∃ ℓ : ℝ, Tendsto (fun N => (law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Sec (proj Ω) _ T)) atTop (𝓝 ℓ)) ∧
        Tendsto (fun N => (law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Plat (proj Ω) _)) atTop (𝓝 1) := by
  obtain ⟨s,D,θ,C,x₁,A,-,hC,h⟩ := YM.PhysicalNext.Repeat.Legato.smallTorusWith (P := Settles) (groupe_simple Ω)
    (YM.PhysicalNext.Repeat.Legato.everyPaidLevelLimit (groupe_simple Ω) one_pos)
  obtain ⟨M,hM,hu⟩ := copies_uniform Ω hk
  have hprice : ∀ u : (groupe Ω).El, proj Ω u ≠ 1 → 1 ≤ (groupe Ω).price u :=
    fun u hu => (price_one Ω u fun h => hu ((proj_one Ω u).mpr h)).ge
  refine ⟨C,M,max x₁ 1,A,hC,hM,fun x hx => ?_⟩
  obtain ⟨H,hsel,hset,hbar,hpen,h1,h2,-⟩ := h x ((le_max_left _ _).trans hx)
  have hb : 1 ≤ H.levels.clock.bar := by rw [hbar]; exact (le_max_right _ _).trans hx
  refine ⟨H,hsel,hbar,h1,h2,fun p T => ⟨fun N m hm => ?_,?_,?_⟩⟩
  · have := hu H hsel hb hpen N p m hm T
    rwa [hbar] at this
  · exact sector_limits (detects Ω) (fibers Ω) hprice (slope_large Ω hk) H hsel hb hpen hset p T
  · exact flat_limit (fibers Ω) hprice (slope_large Ω hk) H hsel hb p
end YM.Copies
