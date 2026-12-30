import GasReturn
import GasFloor

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

open Legato
set_option maxRecDepth 8192
variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

/-- An explicit finite bound on the flagged mass of the positive majorant
in Wilson normalization. The limit of this bound is a separate question. -/
def WilsonReturn81 (A : Alloy X D) (B : Org.Bolt A) (M : ℝ) : Prop :=
  let H := A.B.bake.make B.history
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
        gasFloor81 B N (gasRadius81 A 0) ≤ gasP81 H N u v + gasLeak81 H N 0 M ∧
        (bucket (tag81 A u v) Q h - bucket (marked (tag81 A u v)) Q h) / gasZ81 H N ≤
          (Real.exp (gasBound81 A h Q (noiseConstant G81)) - 1) *
            (gasP81 H N u v + gasLeak81 H N h M)

set_option maxHeartbeats 4800000 in
theorem wilsonOfChain81 {M : ℝ} (hb : gasBudget81 M) {B : Org.Bolt A}
    (chain : Chain81 A B) (bar : 1 ≤ A.B.a.clock.bar)
    (pen : A.B.a.clock.kernel.penalty = 401) :
    WilsonReturn81 A B M := by
  intro N h cut size
  obtain ⟨Q,hq,safe,edge,dom,good,all⟩ := chain N h cut size
  refine ⟨Q,hq,safe,edge,dom,good,fun u v => ⟨(all u v).1,?_,?_⟩⟩
  · have floor := physicalFloorFine81 B N u v (gasRadius81_pos A 0) (gasRadius81_le A 0)
    exact floor.trans (add_le_add le_rfl (hb _ B.choice bar pen N 0 (Nat.zero_le N)))
  have lg := gasExplicit81 Q safe u v (noiseConstant_pos G81).le (all u v).2
  exact physicalMass81 hb B bar pen N h cut Q safe good u v ((all u v).1 h le_rfl) lg.2

set_option maxHeartbeats 6200000 in
theorem postingGasWilson81 :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ ∀ᶠ x : ℝ in atTop,
      ∃ b : ℕ, 4 ∣ b ∧ 100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^k ∧
        ∀ ℓ : ℕ, ∃ (H : History G81) (E : GasEngine H.levels H),
          GasWaitResult θ x b ℓ H ∧ SmallNoise81 x H ∧ WilsonReturn81 E.A E.N M := by
  obtain ⟨M,hm,hbud⟩ := gasBudget81_exists
  obtain ⟨s,D,θ,C,k,hs,hc,run⟩ := postingGas81Wait
  refine ⟨s,D,θ,M,C,k,hs,hm,hc,?_⟩
  filter_upwards [run,eventually_ge_atTop (1:ℝ)] with x hx hx1
  obtain ⟨b,hb,lo,hi,go⟩ := hx
  refine ⟨b,hb,lo,hi,fun ℓ => ?_⟩
  obtain ⟨H,E,hw,sm,chain⟩ := go ℓ
  refine ⟨H,E,hw,sm,wilsonOfChain81 hbud chain ?_ ?_⟩
  · rw [E.levels,hw.bar]; exact hx1
  · rw [E.levels]; exact hw.penalty


#print WilsonReturn81
#check postingGasWilson81
#print axioms postingGasWilson81
end YM.PhysicalNext.Repeat.ClearanceR
