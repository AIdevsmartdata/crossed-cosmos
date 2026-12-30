import GasWilson81

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

open Legato
set_option maxRecDepth 8192

set_option maxHeartbeats 6700000 in
/-- The extra period multiplier is chosen after all engine data, before
the large bar. This permits any fixed simultaneous divisibility goals. -/
theorem postingGasWilsonMul81 :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ ∀ m : ℕ, ∀ᶠ x : ℝ in atTop,
      ∃ b : ℕ, 4 ∣ b ∧ 100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^k ∧
        ∀ ℓ : ℕ, ∃ (H : History G81) (E : GasEngine H.levels H),
          GasWaitResult θ x ((m+1)*b) ℓ H ∧ SmallNoise81 x H ∧ WilsonReturn81 E.A E.N M := by
  obtain ⟨M,hm,hbud⟩ := gasBudget81_exists
  obtain ⟨s,D,θ,C,x₁,k,hs,hc,run⟩ := smallTorusGasWaitMul (groupe_simple Om)
  refine ⟨s,D,θ,M,C,k,hs,hm,hc,fun m => ?_⟩
  filter_upwards [eventually_ge_atTop x₁,
    noise_on_shallow_levels (G:=G81) (noiseConstant G81) (((m:ℝ)+1)*C)
      k (noiseConstant_pos G81) (by positivity)] with x hx hn
  obtain ⟨b,hb,lo,hi,go⟩ := run x hx
  refine ⟨b,hb,lo,hi,fun ℓ => ?_⟩
  obtain ⟨H,hw⟩ := go m ℓ
  obtain ⟨E⟩ := hw.engine
  have sm : SmallNoise81 x H := by
    apply hn.2 H
    rw [hw.period]
    push_cast
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left hi (by positivity)
  have chain := engine81 hn.1 H E hw.bar hw.penalty sm
  refine ⟨H,E,hw,sm,wilsonOfChain81 hbud chain ?_ ?_⟩
  · rw [E.levels,hw.bar]; exact hn.1
  · rw [E.levels]; exact hw.penalty

#check postingGasWilsonMul81
#print axioms postingGasWilsonMul81
end YM.PhysicalNext.Repeat.ClearanceR
