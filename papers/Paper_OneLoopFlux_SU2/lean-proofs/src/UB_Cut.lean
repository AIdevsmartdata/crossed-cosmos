import UB_Current
import UB_Walk

noncomputable section

namespace OneLoop

private theorem pair_weight {n x : ℕ} (hx : x ≤ n) (u v : ℝ) :
    (2 * (x : ℝ) - n) * f n u x * f n v x +
    (2 * ((n - x : ℕ) : ℝ) - n) * f n u (n - x) * f n v (n - x) =
    piece n x u v + piece n (n - x) u v := by
  unfold piece e
  rw [show n - (n - x) = x by omega, Nat.cast_sub hx]
  by_cases h : 2 * x ≤ n
  · rw [show n - 2 * (n - x) = 0 by omega, Nat.cast_sub h]
    push_cast
    ring
  · rw [show n - 2 * x = 0 by omega, Nat.cast_sub (by omega : 2 * (n - x) ≤ n)]
    rw [Nat.cast_mul, Nat.cast_sub hx]
    push_cast
    ring

/-- Pair the reflected summands without dividing the index set by parity. -/
theorem grouped (n : ℕ) (hn : 1 ≤ n) {u v : ℝ} (hc : Current n u v) : Grouped n u v := by
  let F : Fin (n - 1) → ℝ := fun i =>
    (2 * ((i.val : ℝ) + 1) - (n : ℝ)) * f n u (i.val + 1) * f n v (i.val + 1)
  let W : Fin (n - 1) → ℝ := fun i => piece n (i.val + 1) u v
  have hp (i : Fin (n - 1)) :
      F i + F (flip _ i) = W i + W (flip _ i) := by
    have hr : (flip (n - 1) i).val + 1 = n - (i.val + 1) := by rw [flip_val]; omega
    have he := pair_weight (by omega : i.val + 1 ≤ n) u v
    unfold F W
    rw [← hr] at he
    push_cast at he
    exact he
  have hsum : ∑ i, F i + ∑ i, F (flip (n - 1) i) =
      ∑ i, W i + ∑ i, W (flip (n - 1) i) := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => hp i
  rw [Equiv.sum_comp (flip (n - 1)) F, Equiv.sum_comp (flip (n - 1)) W] at hsum
  have heq : ∑ i, F i = ∑ i, W i := by linarith
  unfold Grouped
  rw [show c n u v = 2 * ∑ i, F i from hc, heq]
  exact congrArg (fun z : ℝ => 2 * z) (Fin.sum_univ_eq_sum_range
    (fun i => piece n (i + 1) u v) (n - 1))

theorem e_nonneg {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) : 0 ≤ e n r u v := by
  exact sub_nonneg.mpr (mul_le_mul (sub_nonneg.mp (oddHeat_nn hr hn hu))
    (sub_nonneg.mp (oddHeat_nn hr hn hv)) (f_nn _ _ hv) (f_nn _ _ hu))

private theorem product_increase {x y a b X Y A B : ℝ}
    (ha : 0 ≤ x - a) (hb : 0 ≤ y - b)
    (hA : x - a ≤ X - A) (hB : y - b ≤ Y - B)
    (hx : x ≤ X) (hy : y ≤ Y) (h₁ : 0 ≤ A) (h₂ : 0 ≤ B) :
    x * y - a * b ≤ X * Y - A * B := by
  have p := mul_nonneg (sub_nonneg.mpr hA) h₂
  have q := mul_nonneg (sub_nonneg.mpr hB) (show 0 ≤ X - (x - a) by linarith)
  have s := mul_nonneg ha (sub_nonneg.mpr hy)
  have t := mul_nonneg hb (sub_nonneg.mpr hx)
  linarith only [p, q, s, t]

theorem e_mono {n r : ℕ} (hr : 0 < r) (hn : 2 * r < n)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) : e n r u v ≤ e (n + 1) r u v := by
  exact product_increase (oddHeat_nn hr hn hu) (oddHeat_nn hr hn hv)
    (oddHeat_mono hr hn hu) (oddHeat_mono hr hn hv)
    (nearHeat_mono hr hn hu) (nearHeat_mono hr hn hv) (f_nn _ _ hu) (f_nn _ _ hv)

theorem mono (n : ℕ) (hn : 1 ≤ n) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    Mono n u v := by
  refine ⟨grouped n hn (current n hn hu hv), ?_⟩
  intro r hr hrn
  exact ⟨e_nonneg hr hrn hu hv, e_mono hr hrn hu hv⟩

theorem e_le {n m r : ℕ} (hr : 0 < r) (hn : 2 * r < n) (hm : n ≤ m)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) : e n r u v ≤ e m r u v := by
  induction m, hm using Nat.le_induction with
  | base => exact le_rfl
  | succ m hm ih => exact ih.trans (e_mono hr (by omega : 2 * r < m) hu hv)

private theorem piece_le {n m r : ℕ} (hr : 0 < r) (hm : n ≤ m)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    piece n r u v ≤ ((n - 2 * r : ℕ) : ℝ) * e m r u v := by
  unfold piece
  by_cases hn : 2 * r < n
  · exact mul_le_mul_of_nonneg_left (e_le hr hn hm hu hv) (Nat.cast_nonneg _)
  · simp [show n - 2 * r = 0 by omega]

theorem piece_superadd (a b : ℕ) {r : ℕ} (hr : 0 < r)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    piece a r u v + piece b r u v ≤ piece (a + b) r u v := by
  by_cases h : 2 * r < a + b
  · refine (add_le_add (piece_le hr (show a ≤ a + b by omega) hu hv)
      (piece_le hr (show b ≤ a + b by omega) hu hv)).trans ?_
    rw [← add_mul, piece]
    exact mul_le_mul_of_nonneg_right
      (by exact_mod_cast (show a - 2 * r + (b - 2 * r) ≤ a + b - 2 * r by omega))
      (e_nonneg hr h hu hv)
  · simp [piece, show a - 2 * r = 0 by omega, show b - 2 * r = 0 by omega,
      show a + b - 2 * r = 0 by omega]

private theorem pad_grouped {n M : ℕ} (hn : 1 ≤ n) (hM : n - 1 ≤ M)
    {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    c n u v = 2 * ∑ i ∈ Finset.range M, piece n (i + 1) u v := by
  have hc : Grouped n u v := (mono n hn hu hv).1
  unfold Grouped at hc
  rw [hc]
  congr 1
  apply Finset.sum_subset (Finset.range_mono hM)
  intro i _ hi
  rw [Finset.mem_range] at hi
  simp [piece, show n - 2 * (i + 1) = 0 by omega]

theorem cut_b (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {u v : ℝ}
    (hu : 0 ≤ u) (hv : 0 ≤ v) : CutB a b u v := by
  unfold CutB
  rw [pad_grouped ha (by omega : a - 1 ≤ a + b) hu hv,
      pad_grouped hb (by omega : b - 1 ≤ a + b) hu hv,
      pad_grouped (by omega : 1 ≤ a + b) (by omega : a + b - 1 ≤ a + b) hu hv,
      ← mul_add, ← Finset.sum_add_distrib]
  exact mul_le_mul_of_nonneg_left
    (Finset.sum_le_sum fun i _ => piece_superadd a b (Nat.succ_pos i) hu hv) (by norm_num)

theorem c_nn (n : ℕ) (hn : 1 ≤ n) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    0 ≤ c n u v := by
  rw [pad_grouped hn (by omega : n - 1 ≤ n) hu hv]
  refine mul_nonneg (by norm_num) (Finset.sum_nonneg ?_)
  intro i _
  by_cases h : 2 * (i + 1) < n
  · exact mul_nonneg (Nat.cast_nonneg _) (e_nonneg (Nat.succ_pos i) h hu hv)
  · simp [piece, show n - 2 * (i + 1) = 0 by omega]

#print axioms mono
#print axioms cut_b
#print axioms c_nn

end OneLoop
