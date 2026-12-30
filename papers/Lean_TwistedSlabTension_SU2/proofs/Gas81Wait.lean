import Gas81
import GasWait

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

open Legato

set_option maxHeartbeats 4400000 in
/-- Choose the side before the waiting time. For each requested wait the
same selected history serves all cutoffs, with all long translations. -/
theorem postingGas81Wait :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < C ∧ ∀ᶠ x : ℝ in atTop,
      ∃ b : ℕ, 4 ∣ b ∧ 100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^k ∧
        ∀ ℓ : ℕ, ∃ (H : History G81) (E : GasEngine H.levels H),
          GasWaitResult θ x b ℓ H ∧ SmallNoise81 x H ∧ Chain81 E.A E.N := by
  obtain ⟨s,D,θ,C,x₁,k,hs,hc,run⟩ := smallTorusGasWait (groupe_simple Om)
  refine ⟨s,D,θ,C,k,hs,hc,?_⟩
  filter_upwards [eventually_ge_atTop x₁,
    noise_on_shallow_levels (G:=G81) (noiseConstant G81) C k (noiseConstant_pos G81) hc]
    with x hx hn
  obtain ⟨b,hb,lo,hi,go⟩ := run x hx
  refine ⟨b,hb,lo,hi,fun ℓ => ?_⟩
  obtain ⟨H,hw⟩ := go ℓ
  obtain ⟨E⟩ := hw.engine
  have sm : SmallNoise81 x H := hn.2 H (by rw [hw.period]; exact hi)
  exact ⟨H,E,hw,sm,engine81 hn.1 H E hw.bar hw.penalty sm⟩

#print Legato.GasWaitResult
#print Legato.GasInitial
#check postingGas81Wait
#print axioms postingGas81Wait
end YM.PhysicalNext.Repeat.ClearanceR
