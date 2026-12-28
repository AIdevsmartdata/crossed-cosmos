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

/-! ### The main pair: the first cube has the side `4 m = 4 n` -/

theorem first_1a : Step 4 6 3 (0.1284) 0.1532 0.1844 0.2248 := by constructor <;> norm_num
theorem first_1b : Step 6 8 4 0.2248 0.2441 0.2656 0.2897 := by constructor <;> norm_num
theorem first_factors : Factors 1.3 1.71 2.28 0.084 := by constructor <;> norm_num

/-- 1 round(s) from the ratio `0.1284`. -/
theorem first_cut {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) (st : Cut P a b c m 0.1284) : Cut P a b c (2 * m) (0.2897 ^ 2) :=
  st.next' h (by omega) first_1a first_1b

/-! ### The other pairs: the first cube has the side `4 m = 4 n` -/

theorem others_1a : Step 4 6 3 (0.1563) 0.1884 0.23 0.2862 := by constructor <;> norm_num
theorem others_1b : Step 6 8 4 0.2862 0.313 0.3436 0.3791 := by constructor <;> norm_num
theorem others_2a : Step 4 6 3 (0.3791 ^ 2) 0.1724 0.2091 0.2576 := by constructor <;> norm_num
theorem others_2b : Step 6 8 4 0.2576 0.2807 0.3067 0.3363 := by constructor <;> norm_num
theorem others_3a : Step 4 6 3 (0.3363 ^ 2) 0.1342 0.1604 0.1937 := by constructor <;> norm_num
theorem others_3b : Step 6 8 4 0.1937 0.2098 0.2275 0.2471 := by constructor <;> norm_num
theorem others_factors : Factors 1.29 1.68 2.2 0.062 := by constructor <;> norm_num

/-- 3 round(s) from the ratio `0.1563`. -/
theorem others_cut {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {a b c m : ℕ} (hm : 0 < m) (st : Cut P a b c m 0.1563) : Cut P a b c (2 * (2 * (2 * m))) (0.2471 ^ 2) :=
  ((st.next' h (by omega) others_1a others_1b).next' h (by omega) others_2a others_2b).next' h (by omega) others_3a others_3b

end OneBox4
