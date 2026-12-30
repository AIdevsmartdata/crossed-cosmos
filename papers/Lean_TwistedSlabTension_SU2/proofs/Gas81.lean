import GasEngine
import GasScale
import GasLift81
import GasMajor

/-!
For all sufficiently large bars, with no supplied factor, representative,
price estimate or flatness hypothesis, the same history works at every
cutoff and every intermediate level of log-refinement at most four bars.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

open Legato
set_option maxRecDepth 8192

abbrev G81 := groupe Om
variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

def tag81 (A : Alloy X D) (u v : Om) : gasSets A 0 :=
  sectorsOf A 0 (proj Om) {fun i => cls Om (gasHol81 u v i)}

def Chain81 (A : Alloy X D) (B : Org.Bolt A) : Prop :=
  ∀ N h : ℕ, h ≤ N → A.B.a.S.scale h ≤ 4*A.B.a.clock.bar →
    ∃ Q : ∀ i, i ≤ h → PostRep A 0 i, Q h le_rfl = sharpRep (B.history N 0 h) ∧
      (∀ i (hi : i ≤ h), SafePost A N 0 (ladderRadius A.B.a h) i (Q i hi)) ∧
      (∀ i (hi : i < h), PostEdge A 0 i (Q (i+1) hi) (Q i hi.le)) ∧
      (∀ U V, flags (B.history N 0 h).p.threshold U = flags (B.history N 0 h).p.threshold V →
        |(B.history N 0 h).activities.gas (B.history N 0 h).p U| ≤
          (Q h le_rfl).activities.gas (Q h le_rfl).p V) ∧
      (∀ U, flags (B.history N 0 h).p.threshold U = ∅ →
        (Q h le_rfl).eval U = (B.history N 0 h).eval U) ∧
      ∀ u v : Om, (∀ i ≤ h, 0 < bucket (marked (tag81 A u v)) Q i) ∧
        GasConclusion (tag81 A u v) Q (priceNoise A 0 (noiseConstant G81))

set_option maxHeartbeats 4400000 in
theorem realize81 (R : Factor A) (B : Org.Bolt A)
    (bar : 1 ≤ A.B.a.clock.bar) (pen : A.B.a.clock.kernel.penalty = 401)
    (noise : ∀ i : ℕ, A.B.a.S.scale i ≤ 4*A.B.a.clock.bar →
      priceNoise A 0 (noiseConstant G81) i ≤ 1 / 2) :
    Chain81 A B := by
  intro N h cut size
  have act := ((B.sticks N 0).prices h (Nat.zero_le h) cut).1
  have live : Lives (Roof.spatial A).bake N h 0 (B.history N 0 h) :=
    ⟨act.path,act.point,act.clip,act.valid,trivial⟩
  have small : ∀ i < h, priceNoise A 0 (noiseConstant G81) i ≤ 1 / 2 :=
    fun i hi => noise i ((shallow_mono A.B.a.S hi.le).trans size)
  obtain ⟨Q,hq,safe,edge,all⟩ := postingGasPositive (groupe_simple Om) R N 0 h cut
    (A.B.bake.make B.history) B.choice rfl size om81_slope (sharpRep (B.history N 0 h))
    (sharpRep_lives (A:=A) live) rfl (sharpRep_nonneg act.valid)
    bar pen (detects Om) (copy_price Om) small
  refine ⟨Q,hq,safe,edge,?_,?_,?_⟩
  · rw [hq]
    exact fun _ _ he => sharpRep_gas act.valid he
  · rw [hq]
    exact fun _ he => sharpRep_good _ he
  · exact fun u v => all _ (fun _ _ => gasFlatLift81 u v _)


def SmallNoise81 (x : ℝ) (H : History G81) : Prop :=
  ∀ i : ℕ, H.S.scale i ≤ 4*x →
    (Fintype.card (Edge (Site (H.S.side i 0))) : ℝ) *
      (noiseConstant G81 * Real.exp (-100*x)) ≤ 1 / 2

set_option maxHeartbeats 4800000 in
theorem engine81 {x : ℝ} (hx : 1 ≤ x) (H : History G81) (E : GasEngine H.levels H)
    (bar : H.levels.clock.bar = x) (pen : H.levels.clock.kernel.penalty = 401)
    (noise : SmallNoise81 x H) : Chain81 E.A E.N := by
  apply realize81 E.R
  · rw [E.levels,bar]; exact hx
  · rw [E.levels]; exact pen
  · change SmallNoise81 E.A.B.a.clock.bar (E.A.B.bake.make E.N.history)
    rw [E.history,E.levels,bar]
    exact noise

set_option maxHeartbeats 4800000 in
/-- Here Om = ZMod 9 × ZMod 9. The initial period is chosen once per bar.
The entire logarithmic budget holds for each pair of long translations. -/
theorem postingGas81 :
    ∃ (C : ℝ) (k : ℕ), 0 < C ∧ ∀ᶠ x : ℝ in atTop,
      ∃ (H : History G81) (E : GasEngine H.levels H), H.Selected ∧
        H.levels.clock.bar = x ∧ H.levels.clock.kernel.penalty = 401 ∧
        100 * (Real.log x)^2 ≤ ((H.S.period 0).val : ℝ) ∧
        ((H.S.period 0).val : ℝ) ≤ C * (Real.log x)^k ∧
        SmallNoise81 x H ∧ Chain81 E.A E.N := by
  obtain ⟨s,D,θ,C,x₁,k,_,hc,run⟩ := smallTorusGas (groupe_simple Om)
  refine ⟨C,k,hc,?_⟩
  filter_upwards [eventually_ge_atTop x₁,
    noise_on_shallow_levels (G:=G81) (noiseConstant G81) C k (noiseConstant_pos G81) hc]
    with x hx hn
  obtain ⟨H,sel,⟨E⟩,bar,pen,lo,hi,_⟩ := run x hx
  exact ⟨H,E,sel,bar,pen,lo,hi,hn.2 H hi,engine81 hn.1 H E bar pen (hn.2 H hi)⟩

#print Chain81
#print GasConclusion
#check postingGas81
#print axioms postingGas81
end YM.PhysicalNext.Repeat.ClearanceR
