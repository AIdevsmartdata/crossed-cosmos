/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Larger

/-!
# The first rounds, with explicit numbers

This file is written by `numbers.py`. The rounds go through the sides `4 m → 6 m → 8 m` (`Cut.next'`). After them the ratio is so small that the uniform rounds of `Larger.lean` apply, with the given factors.
-/

noncomputable section

namespace OneBox4

/-! ### No twist, from `1.014`: the first cube has the side `4 m = 2 n` -/

theorem free_1a : Step 4 6 3 (0.1582) 0.1908 0.2332 0.2906 := by constructor <;> norm_num
theorem free_1b : Step 6 8 4 0.2906 0.318 0.3493 0.3858 := by constructor <;> norm_num
theorem free_2a : Step 4 6 3 (0.3858 ^ 2) 0.1789 0.2176 0.2691 := by constructor <;> norm_num
theorem free_2b : Step 6 8 4 0.2691 0.2936 0.3214 0.3533 := by constructor <;> norm_num
theorem free_3a : Step 4 6 3 (0.3533 ^ 2) 0.1487 0.1787 0.2173 := by constructor <;> norm_num
theorem free_3b : Step 6 8 4 0.2173 0.2358 0.2563 0.2792 := by constructor <;> norm_num
theorem free_factors : Factors 1.3 1.7 2.25 0.078 := by constructor <;> norm_num

/-- 3 round(s) from the ratio `0.1582`. -/
theorem free_cut {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) (st : Cut P a b c m 0.1582) : Cut P a b c (2 * (2 * (2 * m))) (0.2792 ^ 2) :=
  ((st.next' h (by omega) free_1a free_1b).next' h (by omega) free_2a free_2b).next' h (by omega) free_3a free_3b

end OneBox4
