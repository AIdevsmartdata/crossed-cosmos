import ZG_FewZeros
import ZE_TubeLog

/-! Unconditional forms of the theorems on zeros: a gap on the whole interval, or zeros close to the real axis at every large dyadic scale. -/

open Filter Metric Set OneSmallBox YM.TroisCylindres

namespace YM.Zeros

/-- Either one size works on the whole interval, or some real coupling is approached by zeros at every large dyadic scale. -/
theorem gap_or_pinching {N₀ : ℕ} (hN : 2 ≤ N₀) (B : ℝ) :
    (∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ ∀ β ∈ Icc 0 B, Wide β n ∧ GapConclusion β n) ∨
    ∃ b ∈ Icc 0 B, ∀ r : ℝ, 0 < r → ∀ᶠ k : ℕ in atTop, ∃ z ∈ ball (b : ℂ) r,
      Zcube (2 * (2 ^ k * N₀)) z = 0 ∨ Zcube (2 * (2 * (2 ^ k * N₀))) z = 0 := by
  by_cases h : ∀ b ∈ Icc 0 B, NoPinch N₀ b
  · exact Or.inl (uniform_gap_of_no_pinching hN h)
  · right
    push_neg at h
    obtain ⟨b, hb, hn⟩ := h
    refine ⟨b, hb, fun r hr => ?_⟩
    by_contra hc
    refine hn ⟨r, hr, (Filter.not_eventually.mp hc).mono fun k hk z hz => ?_⟩
    push_neg at hk
    exact hk z hz

/-- Either one size works on the whole interval, or at every large dyadic scale `k` no set of at most `2^(η k)` points
contains all the zeros at distance less than `c/(k+1)` from `[0,B]`. -/
theorem gap_or_many_zeros {N₀ : ℕ} (hN : 2 ≤ N₀) {B c η : ℝ} (hc : 0 < c) (hη : η < 1) :
    (∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ ∀ β ∈ Icc 0 B, Wide β n ∧ GapConclusion β n) ∨
    ∀ᶠ k : ℕ in atTop, ∀ m : ℕ, (m : ℝ) ≤ (2 : ℝ) ^ (η * k) → ¬ FewZeros N₀ B c k m := by
  by_cases h : ∃ᶠ k : ℕ in atTop, ∃ m : ℕ, (m : ℝ) ≤ (2 : ℝ) ^ (η * k) ∧ FewZeros N₀ B c k m
  · exact Or.inl (uniform_gap_of_few_zeros hN hc hη h)
  · exact Or.inr ((Filter.not_frequently.mp h).mono fun k hk m hm hf => hk ⟨m, hm, hf⟩)

end YM.Zeros

#print axioms YM.Zeros.gap_or_pinching
#print axioms YM.Zeros.gap_or_many_zeros
