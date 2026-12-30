import Etirement

/-! Two trace chords for the entry estimate. All arguments use natural
powers, including for odd step sizes. -/

set_option autoImplicit false
namespace YM.TroisCylindres

/-- Midpoint log-convexity. Sum the nonnegative quantities
zᵢ^a (f(a) zᵢ^m - f(a+m))² and cancel the positive factor f(a). -/
theorem power_midpoint {f : ℕ → ℝ} (hf : OneBox.IsPowerSum f)
    (hp : ∀ a, 2 ≤ a → 0 < f a) {a : ℕ} (ha : 2 ≤ a) (m : ℕ) :
    2 * Real.log (f (a + m)) ≤ Real.log (f a) + Real.log (f (a + m + m)) := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  have sums (k : ℕ) (hk : 2 ≤ k) : HasSum (fun i => z i ^ k) (f k) := by
    rw [hz k hk]
    exact (OneBox.summable_powers h0 one_le_two hs hk).hasSum
  have hsum : (2 * f a * f (a + m)) * f (a + m) ≤
      f (a + m)^2 * f a + f a ^ 2 * f (a + m + m) := by
    refine hasSum_le (fun i => ?_)
      ((sums (a + m) (by omega)).mul_left (2 * f a * f (a + m)))
      (((sums a ha).mul_left (f (a + m)^2)).add
        ((sums (a + m + m) (by omega)).mul_left (f a ^ 2)))
    change 2 * f a * f (a + m) * z i ^ (a + m) ≤
      f (a + m)^2 * z i ^ a + f a ^ 2 * z i ^ (a + m + m)
    rw [pow_add (z i) (a + m) m, pow_add (z i) a m]
    linear_combination mul_nonneg (pow_nonneg (h0 i) a)
      (sq_nonneg (f a * z i ^ m - f (a + m)))
  have ht : f (a + m)^2 ≤ f a * f (a + m + m) := by
    apply le_of_mul_le_mul_left _ (hp a ha)
    linear_combination hsum
  have hl := Real.log_le_log (pow_pos (hp (a + m) (by omega)) 2) ht
  rw [Real.log_mul (hp a ha).ne' (hp (a + m + m) (by omega)).ne', Real.log_pow] at hl
  norm_num only [Nat.cast_ofNat] at hl
  exact hl

private theorem grid_midpoint {f : ℕ → ℝ} (hf : OneBox.IsPowerSum f)
    (hp : ∀ a, 2 ≤ a → 0 < f a) {m : ℕ} (hm : 2 ≤ m) (j : ℕ) (hj : 1 ≤ j) :
    2 * Real.log (f ((j+1)*m)) ≤ Real.log (f (j*m)) + Real.log (f ((j+2)*m)) := by
  have ha := hm.trans (Nat.le_mul_of_pos_left m hj)
  rw [show (j+1)*m = j*m + m by ring, show (j+2)*m = j*m + m + m by ring]
  exact power_midpoint hf hp ha m

/-- The four second differences have weights 4,3,2,1. -/
theorem corde_cinq {f : ℕ → ℝ} (hf : OneBox.IsPowerSum f)
    (hp : ∀ a, 2 ≤ a → 0 < f a) {m : ℕ} (hm : 2 ≤ m) :
    5 * Real.log (f (4*m)) ≤ Real.log (f (8*m)) + 4 * Real.log (f (3*m)) := by
  have h := grid_midpoint hf hp hm
  linear_combination 4 * h 3 (by decide) + 3 * h 4 (by decide) +
    2 * h 5 (by decide) + h 6 (by decide)

/-- Positive weights on the twelve second differences between 3m and 16m. -/
theorem corde_treize {f : ℕ → ℝ} (hf : OneBox.IsPowerSum f)
    (hp : ∀ a, 2 ≤ a → 0 < f a) {m : ℕ} (hm : 2 ≤ m) :
    13 * Real.log (f (8*m)) ≤ 5 * Real.log (f (16*m)) + 8 * Real.log (f (3*m)) := by
  have h := grid_midpoint hf hp hm
  linear_combination 8 * h 3 (by decide) + 16 * h 4 (by decide) +
    24 * h 5 (by decide) + 32 * h 6 (by decide) + 40 * h 7 (by decide) +
    35 * h 8 (by decide) + 30 * h 9 (by decide) + 25 * h 10 (by decide) +
    20 * h 11 (by decide) + 15 * h 12 (by decide) + 10 * h 13 (by decide) +
    5 * h 14 (by decide)

#print axioms corde_cinq
#print axioms corde_treize
end YM.TroisCylindres
