import YM.SharpGram.Assembly.Expenditures
import YM.PhysicalNext.RG_NEXT_COMPLETE_REPEATABLE_NONLINEAR_STEP.Pane.PetitCote

/-!
# NEW FILE. The renormalization history on every paid level system, for the weakened `Simple`

`everyPaidLevel` collects what the public proof gives before the choice of the bar, of the waits and of
the level system. `smallTorus` combines it with `Wait.engineSmall`, `Bar.every` and `Bar.bill_poly`:
for EVERY large enough number `x` there is a selected history with bar `x` whose smallest torus (period
index 0) has a side between `100 (log x)^2` and a fixed power of `log x`.
All constants (`s`, `θ`, `C`, `A`, `x₁`) are chosen before `x`.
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

theorem everyPaidLevel (hG : G.Simple) {b : ℝ} (hb : 0 < b) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (V : Delays θ), s.kernel.penalty = b ∧
      ∀ (Z : Bar V) (I : Wait Z) (a : Levels G), Paid I a → AsDivisors a.S →
        ∃ H : History G, H.levels = a ∧ H.Selected := by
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
  obtain ⟨N⟩ := winning (A := (⟨P,θ,V,Z,I,hp,B⟩ : Alloy (UVExtension.Case.provider s T t) D)) hG (R.worksNow hG)
  exact ⟨_,hB,N.choice⟩

/-- The choice of the small torus, for any property `P` of histories that the engine provides on every paid
level system. -/
theorem smallTorusWith (hG : G.Simple) {b : ℝ} {P : History G → Prop}
    (hE : ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (V : Delays θ), s.kernel.penalty = b ∧
      ∀ (Z : Bar V) (I : Wait Z) (a : Levels G), Paid I a → AsDivisors a.S →
        ∃ H : History G, H.levels = a ∧ H.Selected ∧ P H) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (C x₁ : ℝ) (A : ℕ), s.kernel.penalty = b ∧ 0 < C ∧
      ∀ x : ℝ, x₁ ≤ x → ∃ H : History G, H.Selected ∧ P H ∧ H.levels.clock.bar = x ∧
        H.levels.clock.kernel.penalty = b ∧
        100 * (Real.log x)^2 ≤ ((H.S.period 0).val : ℝ) ∧ ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^A ∧
        H.levels.clock.J 0 = s.first ∧ H.levels.clock.stage = s.profile ∧
        H.levels.clock.theta = θ.theta := by
  obtain ⟨s,D,θ,V,hs,h⟩ := hE
  obtain ⟨x₀,hx₀⟩ := Bar.every V
  obtain ⟨C,hC,hbill⟩ := Bar.bill_poly V (Gauge.slopeConstant_pos hG) s.first
  refine ⟨s,D,θ,4*C+8,max x₀ (Real.exp 1),2*(V.growth s.first+1),hs,by positivity,fun x hx => ?_⟩
  obtain ⟨Z,rfl⟩ := hx₀ x ((le_max_left _ _).trans hx)
  have hxe : Real.exp 1 ≤ Z.value := (le_max_right _ _).trans hx
  have hq : 1 ≤ Real.log Z.value := by
    rw [show (1:ℝ) = Real.log (Real.exp 1) from (Real.log_exp 1).symm]
    exact Real.log_le_log (Real.exp_pos _) hxe
  let R : ℝ := C * (Real.log Z.value)^(2*(V.growth s.first+1))
  have hR0 : 0 ≤ R := by positivity
  let K : ℕ := ⌈R⌉₊
  have hK : ∀ y : ℝ, 0 ≤ y → (Z.bill s.first y : ℝ) ≤ K * Real.exp y := fun y hy =>
    (hbill Z hxe y hy).trans (mul_le_mul_of_nonneg_right (Nat.le_ceil R) (Real.exp_pos y).le)
  let I : Wait Z := ⟨fun _=>0,fun _ _=>0,fun _=>by simp,0⟩
  obtain ⟨a,ha,hdiv,hper,hbar⟩ := I.engineSmall hG K hK
  obtain ⟨H,rfl,hH,hP⟩ := h Z I a ha hdiv
  have hper' : ((H.S.period 0).val : ℝ) = 4*((K:ℝ)+1) := by
    have : (H.S.period 0).val = 4*(K+1) := by simpa only [I,Nat.zero_add] using hper
    rw [this]; push_cast; ring
  refine ⟨H,hH,hP,hbar,(congr_arg KernelChoices.penalty ha.kernel).trans hs,?_,?_,ha.firstZero,ha.stage,ha.theta⟩
  · rw [hper']
    have h0 := hK 0 le_rfl
    rw [Real.exp_zero, mul_one] at h0
    have h1 : 100 * (Real.log Z.value)^2 ≤ (Z.bill s.first 0 : ℝ) := by
      have hc : (Real.log Z.value)^2 ≤ (Nat.ceil ((Real.log Z.value)^2) : ℝ) := Nat.le_ceil _
      have : 100 * Nat.ceil ((Real.log Z.value)^2) ≤ Z.bill s.first 0 := by
        unfold Bar.bill; simp only [mul_zero, add_zero]; omega
      have h2 : (100 * (Nat.ceil ((Real.log Z.value)^2) : ℝ)) ≤ (Z.bill s.first 0 : ℝ) := by exact_mod_cast this
      linarith
    linarith [Nat.cast_nonneg (α := ℝ) K]
  · rw [hper']
    have h1 : (K:ℝ) ≤ R + 1 := (Nat.ceil_lt_add_one hR0).le
    have h2 : 1 ≤ (Real.log Z.value)^(2*(V.growth s.first+1)) := one_le_pow₀ hq
    calc
      _ ≤ 4*(R+1+1) := by linarith
      _ ≤ (4*C+8) * (Real.log Z.value)^(2*(V.growth s.first+1)) := by simp only [R]; nlinarith

/-- **The engine on a small torus.** For every `x ≥ x₁` there is a selected history with bar `x`, penalty `b`,
and smallest torus of side between `100 (log x)^2` and `C (log x)^A`. The stage data of level 0 do not
depend on `x`. -/
theorem smallTorus (hG : G.Simple) {b : ℝ} (hb : 0 < b) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (C x₁ : ℝ) (A : ℕ), s.kernel.penalty = b ∧ 0 < C ∧
      ∀ x : ℝ, x₁ ≤ x → ∃ H : History G, H.Selected ∧ H.levels.clock.bar = x ∧
        H.levels.clock.kernel.penalty = b ∧
        100 * (Real.log x)^2 ≤ ((H.S.period 0).val : ℝ) ∧ ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^A ∧
        H.levels.clock.J 0 = s.first ∧ H.levels.clock.stage = s.profile ∧
        H.levels.clock.theta = θ.theta := by
  obtain ⟨s,D,θ,V,hs,h⟩ := everyPaidLevel hG hb
  obtain ⟨s,D,θ,C,x₁,A,hs,hC,H⟩ := smallTorusWith (P := fun _ => True) hG
    ⟨s,D,θ,V,hs,fun Z I a ha hd => by obtain ⟨H,h1,h2⟩ := h Z I a ha hd; exact ⟨H,h1,h2,trivial⟩⟩
  refine ⟨s,D,θ,C,x₁,A,hs,hC,fun x hx => ?_⟩
  obtain ⟨K,h1,-,h2⟩ := H x hx
  exact ⟨K,h1,h2⟩
end YM.PhysicalNext.Repeat.Legato
