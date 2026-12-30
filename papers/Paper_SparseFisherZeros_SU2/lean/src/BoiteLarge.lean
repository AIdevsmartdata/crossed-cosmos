/-
Adapted from Grand.PortWilson, in the same project (Apache 2.0).
Use the wider threshold already proved in B2BoxPure, with the original
complex-matrix definition of the Wilson integral and transfer operator.
-/
import Grand.PortWilson
import B2BoxPure
open MeasureTheory Filter Topology
open D4 D4.BoiteWilson D4.ChaineHaar D4.ChaineHaar.Haar

noncomputable section
namespace OneSmallBox
def Wide (β : ℝ) (n : ℕ) : Prop :=
  Z β (3 * n / 2) (2 * n) (2 * n) (2 * n) ^ 4 ≤
    1.01402 * Z β (2 * n) (2 * n) (2 * n) (2 * n) ^ 3

namespace Bridge
theorem wide_iff (β : ℝ) {n : ℕ} (h : 2 ∣ n) :
    Wide β n ↔ ZHaar β (2*n) (2*n) (2*n) (3*n/2) ^ 4 ≤
    1.01402 * ZHaar β (2*n) (2*n) (2*n) (2*n) ^ 3 := by
  obtain ⟨k, rfl⟩ := h
  have h3 : 3 * (2 * k) / 2 = 3 * k := by omega
  have e : cst β (3 * k) (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) ^ 4 =
      cst β (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) (2 * (2 * k)) ^ 3 := by
    unfold cst
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  unfold Wide
  rw [h3, Z_eq, Z_eq, ZHaar_move, mul_pow, mul_pow, e, mul_left_comm (1.01402 : ℝ)]
  exact mul_le_mul_iff_right₀ (pow_pos (cst_pos _ _ _ _ _) 3)
end Bridge

theorem wide_gap (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hR : Wide β n) : GapConclusion β n := by
  have h2 : 2 ∣ n := (by norm_num : (2 : ℕ) ∣ 4).trans h4
  have hq := (Bridge.wide_iff β h2).1 hR
  intro a b c ea eb ec ha hb hc
  refine Bridge.gap_of_trace_ratio β a b c (by positivity) ?_
  intro J l hl
  exact OneBox4.ratio_gapWide (ZHaar β) (Grand.boites β) hn h4
    (ZHaar_pos _ _ _ _ _) hq ea eb ec ha hb hc hl
#print axioms wide_gap
end OneSmallBox
