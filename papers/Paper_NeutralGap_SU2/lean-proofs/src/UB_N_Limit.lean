import Mathlib

/-!
The scalar limit for eigenvectors transforming by the same sign.
Choose the power n first so the geometric term fits under the strict
threshold. The remaining error then tends to zero at this fixed power.
-/

noncomputable section
open Filter
open scoped Topology
namespace Neutral

theorem same_limit {a : ℝ} (ha : 0 ≤ a) (ha1 : a < 1)
    (lam γ d : ℕ → ℝ)
    (hlam : Tendsto lam atTop (𝓝 1))
    (hd : ∀ i, d i = Real.sqrt (2*(1-lam i)/(1-a)))
    (h : ∀ b : ℝ, a < b → ∀ i n : ℕ, b ≤ γ i →
      γ i ≤ a + (d i)^2 + 2/(b^(2*n)) * (1-lam i+2*d i) + 4*(a/b)^(2*n)) :
    ∀ b : ℝ, a < b → ∀ᶠ i in atTop, γ i < b := by
  intro b hab
  have hb : 0 < b := ha.trans_lt hab
  have hr : 0 ≤ a/b := div_nonneg ha hb.le
  have hr' : a/b < 1 := (div_lt_one hb).mpr hab
  have hs : (a/b)^2 < 1 := by nlinarith
  have ht := (tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg (a/b)) hs).const_mul 4
  rw [mul_zero] at ht
  obtain ⟨n, hn⟩ := (ht.eventually (gt_mem_nhds (sub_pos.mpr hab))).exists
  change 4 * ((a/b)^2)^n < b-a at hn
  rw [← pow_mul] at hn
  have h₀ : Tendsto (fun i => 1-lam i) atTop (𝓝 0) := by
    simpa only [sub_self] using hlam.const_sub 1
  have hm : Tendsto (fun i => 2*(1-lam i)/(1-a)) atTop (𝓝 0) := by
    have hh := (h₀.const_mul 2).div (tendsto_const_nhds (x := 1-a)) (sub_pos.mpr ha1).ne'
    simpa only [mul_zero, zero_div] using! hh
  have hd₀ : Tendsto d atTop (𝓝 0) := by
    rw [show d = fun i => Real.sqrt (2*(1-lam i)/(1-a)) from funext hd]
    simpa only [Real.sqrt_zero, Function.comp_def] using (Real.continuous_sqrt.tendsto 0).comp hm
  have he : Tendsto (fun i => (d i)^2 + 2/(b^(2*n)) * (1-lam i+2*d i)) atTop (𝓝 0) := by
    simpa only [zero_pow (by decide : (2:ℕ) ≠ 0), mul_zero, add_zero] using
      (hd₀.pow 2).add ((h₀.add (hd₀.const_mul 2)).const_mul (2/(b^(2*n))))
  have hp : 0 < b-a-4*(a/b)^(2*n) := sub_pos.mpr hn
  filter_upwards [he.eventually (gt_mem_nhds hp)] with i hi
  change (d i)^2 + 2/(b^(2*n)) * (1-lam i+2*d i) < b-a-4*(a/b)^(2*n) at hi
  by_contra! hbi
  linarith only [hi, h b hab i n hbi, hbi]

#print axioms same_limit
end Neutral
