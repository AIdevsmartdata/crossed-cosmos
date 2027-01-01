import UB_Reflection

/-!
Comparison of the powers of 3I-D. In one step the walk may go left,
stay, or go right. The odd part on an odd segment only has a left
move at its last site. This is the diagonal 3 in the folded generator.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

def walk (n k r : ℕ) : ℝ := entry (step (D (n - 1)) ^ k) r 1
def oddWalk (n k r : ℕ) : ℝ := walk n k r - walk n k (n - r)

theorem walk_nn (n k r : ℕ) : 0 ≤ walk n k r := by
  unfold walk entry
  split
  · exact pow_nn (step_D_nn _) k _ _
  · exact le_rfl

theorem walk_out {n r : ℕ} (k : ℕ) (h : r = 0 ∨ n ≤ r) : walk n k r = 0 := by
  unfold walk entry
  rw [dif_neg (by omega)]

theorem walk_zero (n r : ℕ) : walk n 0 r = (if r = 1 ∧ 1 < n then 1 else 0) := by
  unfold walk entry
  rw [pow_zero]
  split
  next h =>
    simp only [Matrix.one_apply, Fin.ext_iff]
    split_ifs <;> first | rfl | omega
  next h => rw [if_neg (by omega)]

theorem walk_step {n r : ℕ} (k : ℕ) (hr : 0 < r) (hn : r < n) :
    walk n (k + 1) r = walk n k (r - 1) + walk n k r + walk n k (r + 1) := by
  let i : Fin (n - 1) := ⟨r - 1, by omega⟩
  let j : Fin (n - 1) := ⟨0, by omega⟩
  have hi : i.val + 1 = r := by dsimp [i]; omega
  have h (l : ℕ) : walk n l r = (step (D (n - 1)) ^ l) i j := by
    simpa only [hi, show j.val + 1 = 1 from rfl, walk] using
      entry_at (step (D (n - 1)) ^ l) i j
  have hp : step (D (n - 1)) ^ (k + 1) =
      (1 + (S (n - 1) + (S (n - 1))ᵀ)) * step (D (n - 1)) ^ k := by
    rw [pow_succ', step_D, A]
  rw [h (k + 1), h k, hp]
  rw [Matrix.add_mul, Matrix.one_mul, Matrix.add_mul, Matrix.add_apply, Matrix.add_apply,
    S_mul, St_mul, show i.val + 2 = r + 1 by omega, show j.val + 1 = 1 from rfl,
    show i.val = r - 1 from rfl]
  unfold walk
  ring

theorem walk_mono (n k r : ℕ) : walk n k r ≤ walk (n + 1) k r := by
  induction k generalizing r with
  | zero =>
    rw [walk_zero, walk_zero]
    split_ifs <;> first | omega | norm_num
  | succ k ih =>
    by_cases h : 0 < r ∧ r < n
    · rw [walk_step k h.1 h.2, walk_step k h.1 (show r < n + 1 by omega)]
      exact add_le_add (add_le_add (ih _) (ih _)) (ih _)
    · rw [walk_out k.succ (by omega : r = 0 ∨ n ≤ r)]
      exact walk_nn _ _ _

theorem oddWalk_wall {n r : ℕ} (k : ℕ) (h : r = 0 ∨ 2 * r = n) :
    oddWalk n k r = 0 := by
  unfold oddWalk
  rcases h with h | h
  · rw [walk_out k (Or.inl h), walk_out k (by omega : n - r = 0 ∨ n ≤ n - r), sub_self]
  · rw [show n - r = r by omega, sub_self]

theorem oddWalk_zero {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n) :
    oddWalk n 0 r = if r = 1 then 1 else 0 := by
  rw [oddWalk, walk_zero, walk_zero]
  split_ifs <;> first | omega | norm_num

theorem oddWalk_step {n r : ℕ} (k : ℕ) (hr : 0 < r) (hn : 2 * r < n) :
    oddWalk n (k + 1) r = oddWalk n k (r - 1) +
      (if 2 * (r + 1) ≤ n then oddWalk n k r + oddWalk n k (r + 1) else 0) := by
  unfold oddWalk
  rw [walk_step k hr (show r < n by omega),
    walk_step k (show 0 < n - r by omega) (show n - r < n by omega),
    show n - (r - 1) = n - r + 1 by omega, show n - (r + 1) = n - r - 1 by omega]
  split
  · ring
  · rw [show n - r = r + 1 by omega, show r + 1 - 1 = r by omega]
    ring

theorem oddWalk_nn (n k r : ℕ) (hn : 2 * r ≤ n) : 0 ≤ oddWalk n k r := by
  induction k generalizing r with
  | zero =>
    by_cases hw : r = 0 ∨ 2 * r = n
    · rw [oddWalk_wall 0 hw]
    rw [oddWalk_zero (by omega : 0 < r) (by omega : 2 * r < n)]
    split <;> norm_num
  | succ k ih =>
    by_cases hw : r = 0 ∨ 2 * r = n
    · rw [oddWalk_wall (k + 1) hw]
    rw [oddWalk_step k (by omega : 0 < r) (by omega : 2 * r < n)]
    refine add_nonneg (ih _ (by omega)) ?_
    split
    · exact add_nonneg (ih r hn) (ih _ (by omega))
    · exact le_rfl

theorem oddWalk_mono (n k r : ℕ) (hn : 2 * r ≤ n) :
    oddWalk n k r ≤ oddWalk (n + 1) k r := by
  induction k generalizing r with
  | zero =>
    by_cases hw : r = 0 ∨ 2 * r = n
    · rw [oddWalk_wall 0 hw]
      exact oddWalk_nn _ _ _ (by omega)
    rw [oddWalk_zero (by omega : 0 < r) (by omega : 2 * r < n),
        oddWalk_zero (by omega : 0 < r) (by omega : 2 * r < n + 1)]
  | succ k ih =>
    by_cases hw : r = 0 ∨ 2 * r = n
    · rw [oddWalk_wall (k + 1) hw]
      exact oddWalk_nn _ _ _ (by omega)
    rw [oddWalk_step k (by omega : 0 < r) (by omega : 2 * r < n),
        oddWalk_step k (by omega : 0 < r) (by omega : 2 * r < n + 1),
        if_pos (by omega : 2 * (r + 1) ≤ n + 1)]
    refine add_le_add (ih _ (by omega)) ?_
    split
    · exact add_le_add (ih r hn) (ih _ (by omega))
    · exact add_nonneg (oddWalk_nn _ _ _ (by omega)) (oddWalk_nn _ _ _ (by omega))

def leftHeat (n r : ℕ) (t : ℝ) : ℝ := entry (UD (n - 1) t) r 1

theorem leftHeat_series (n r : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    HasSum (fun k : ℕ => coeff t k * walk n k r) (leftHeat n r t) := by
  unfold leftHeat walk entry
  by_cases h : 0 < r ∧ r ≤ n - 1 ∧ 0 < 1 ∧ 1 ≤ n - 1
  · simp only [dif_pos h]
    exact heat_series (step_D_nn _) ht _ _
  · simp only [dif_neg h, mul_zero]
    exact hasSum_zero

theorem leftHeat_eq_f {n r : ℕ} (hr : 0 < r) (hn : r < n) (t : ℝ) :
    leftHeat n r t = f n t (n - r) := by
  have hh := entry_flip (m := n - 1) t r 1 hr (by omega) (by omega) (by omega)
  rw [show n - 1 + 1 = n by omega] at hh
  exact hh.symm

theorem oddHeat_series {n r : ℕ} (hr : 0 < r) (hn : r < n) {t : ℝ} (ht : 0 ≤ t) :
    HasSum (fun k : ℕ => coeff t k * oddWalk n k r)
      (f n t (n - r) - f n t r) := by
  have hs := (leftHeat_series n r ht).sub (leftHeat_series n (n - r) ht)
  rw [leftHeat_eq_f hr hn, leftHeat_eq_f (by omega : 0 < n - r) (by omega : n - r < n),
    show n - (n - r) = r by omega] at hs
  simpa only [oddWalk, mul_sub] using hs

theorem oddHeat_nn {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ f n t (n - r) - f n t r := by
  rw [← (oddHeat_series hr (by omega : r < n) ht).tsum_eq]
  exact tsum_nonneg fun k => mul_nonneg (coeff_nn ht k) (oddWalk_nn n k r hn.le)

theorem oddHeat_mono {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n) {t : ℝ} (ht : 0 ≤ t) :
    f n t (n - r) - f n t r ≤ f (n + 1) t (n + 1 - r) - f (n + 1) t r := by
  have hs := oddHeat_series hr (by omega : r < n) ht
  have hs' := oddHeat_series hr (by omega : r < n + 1) ht
  rw [← hs.tsum_eq, ← hs'.tsum_eq]
  exact hs.summable.tsum_le_tsum
    (fun k => mul_le_mul_of_nonneg_left (oddWalk_mono n k r hn.le) (coeff_nn ht k)) hs'.summable

theorem nearHeat_mono {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n) {t : ℝ} (ht : 0 ≤ t) :
    f n t (n - r) ≤ f (n + 1) t (n + 1 - r) := by
  have hs := leftHeat_series n r ht
  have hs' := leftHeat_series (n + 1) r ht
  rw [← leftHeat_eq_f hr (by omega : r < n), ← leftHeat_eq_f hr (by omega : r < n + 1),
    ← hs.tsum_eq, ← hs'.tsum_eq]
  exact hs.summable.tsum_le_tsum
    (fun k => mul_le_mul_of_nonneg_left (walk_mono n k r) (coeff_nn ht k)) hs'.summable

#print axioms oddHeat_mono
#print axioms nearHeat_mono

end OneLoop
