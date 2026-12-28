/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Wilson

/-!
# Infinite volume: the conclusions of `Haar3.lean` under the two inequalities

`Haar3.lean` derives an infinite-volume limit, its uniqueness along the tori with even sides, the decay of correlations and an area law from one number,
`e(8 k) = 2 log Z(8k,16k,16k) - log Z(16k,16k,16k) ≤ 0.12`. The two inequalities of the one-box test, with the constants `1.026` and `1/10`, give `e(8 k) ≤ 0.066` for `8 k = 12 n` if `n` is even
and `β ≥ 0`, and for `8 k = 6 n` if `4 ∣ n`, for every real `β`.
-/

noncomputable section

namespace OneBox

open MeasureTheory ChaineHaar Haar3 Haar3.Cube

/-- One more doubling: the partition functions on the square of the double side at the times `4 m` and `8 m`. -/
theorem double_bound {V : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ} (h : Cells V) {m : ℕ} (hm : 0 < m) {r x y : ℝ} (hr : 0 ≤ r) (st : SquareState V m r)
    (hx0 : 0 ≤ x) (hx1 : x < 1) (num : (1 + r ^ 3) ^ 8 * (1 + x ^ 4) ^ 3 ≤ (1 + x ^ 3) ^ 4) (hy0 : 0 ≤ y) (hy1 : y ≤ 0.4261) (num' : (1 + x ^ 3) ^ 8 * (1 + y ^ 4) ^ 3 ≤ (1 + y ^ 3) ^ 4) :
    ∃ L : ℝ, 0 < L ∧ V false false false (m * 4) (m * 8) (m * 8) ≤ 1.033 * L ∧ L ^ 2 ≤ V false false false (m * 8) (m * 8) (m * 8) := by
  obtain ⟨J, z, z0, zs, hz⟩ := h.untwisted false (b := m * 8) (c := m * 8) (by omega) (by omega)
  obtain ⟨i, hi, -, up⟩ := square_step h (m := m) (M := m * 8) hm (by omega) (by omega) hr st hx0 hx1 num hy0 (by linarith) num' z0 zs hz
  refine ⟨(z i ^ m) ^ 4, by positivity, (up 4 (by norm_num)).trans ?_, ?_⟩
  · refine mul_le_mul_of_nonneg_right ?_ (by positivity)
    have := pow_le_pow_left₀ hy0 hy1 4
    norm_num at this ⊢
    linarith
  · have h3 := (summable_powers z0 one_le_two zs (by omega : 2 ≤ m * 8)).le_tsum i fun j _ => pow_nonneg (z0 j) _
    rw [← hz (m * 8) (by omega)] at h3
    calc ((z i ^ m) ^ 4) ^ 2 = z i ^ (m * 8) := by rw [← pow_mul, ← pow_mul]
      _ ≤ _ := h3

/-- The number `e` from such a bound. -/
theorem e_le_of_bound {β : ℝ} {k : ℕ} (hk : 0 < k) {L : ℝ} (hL : 0 < L) (h1 : Z3 β (8 * k) (16 * k) (16 * k) ≤ 1.033 * L) (h2 : L ^ 2 ≤ Z3 β (16 * k) (16 * k) (16 * k)) :
    e (Z3 β) (8 * k) ≤ 66 / 1000 := by
  have p1 : 0 < Z3 β (8 * k) (16 * k) (16 * k) := Z3_pos β ⟨4 * k, by omega, by ring⟩ _ _
  have b1 := Real.log_le_log p1 h1
  have b2 := Real.log_le_log (pow_pos hL 2) h2
  rw [Real.log_mul (by norm_num) hL.ne'] at b1
  rw [Real.log_pow] at b2
  have b3 := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1.033 by norm_num)
  change 2 * Real.log (Z3 β (8 * k) (2 * (8 * k)) (2 * (8 * k))) - Real.log (Z3 β (2 * (8 * k)) (2 * (8 * k)) (2 * (8 * k))) ≤ _
  rw [show 2 * (8 * k) = 16 * k by ring]
  push_cast at b2
  norm_num at b3 ⊢
  linarith

/-- `β ≥ 0` and `n` even: `e(12 n) ≤ 0.066`. -/
theorem e_le {β : ℝ} (hβ : 0 ≤ β) {l : ℕ} (hl : 0 < l) (h : Inequalities β (2 * l)) : e (Z3 β) (8 * (3 * l)) ≤ 66 / 1000 := by
  have hc := wilson_cells hβ
  obtain ⟨r, r0, r1, s⟩ := iterate hc (by omega : 0 < 3 * l) (wilson_state hβ hl h) 0
  have r5 : r ≤ 1 / 5 := by
    have := exp_bounds.2.1
    rw [pow_zero, pow_one] at r1
    linarith
  obtain ⟨n1, n2⟩ := uniform_numbers r0 r5
  obtain ⟨L, hL, a, b⟩ := double_bound hc (by positivity) r0 s (x := 1.37 * r) (y := 2 * r) (by positivity) (by linarith) n1 (by positivity) (by linarith) n2
  rw [Z8_sans, show 2 * 2 ^ 0 * (3 * l) * 4 = 8 * (3 * l) by ring, show 2 * 2 ^ 0 * (3 * l) * 8 = 16 * (3 * l) by ring] at a
  rw [Z8_sans, show 2 * 2 ^ 0 * (3 * l) * 8 = 16 * (3 * l) by ring] at b
  exact e_le_of_bound (by omega) hL a b

/-- `β` real and `4 ∣ n`: `e(6 n) ≤ 0.066`. -/
theorem e_le_even (β : ℝ) {l : ℕ} (hl : 0 < l) (h : Inequalities β (4 * l)) : e (Z3 β) (8 * (3 * l)) ≤ 66 / 1000 := by
  obtain ⟨L, hL, a, b⟩ := double_bound (wilson_cells_even β) (by omega : 0 < 3 * l) (by norm_num) (wilson_state_even β hl h) (x := 0.294) (y := 0.4261) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) le_rfl (by norm_num)
  rw [Z8_sans, show 2 * (3 * l * 4) = 8 * (3 * l) by ring, show 2 * (3 * l * 8) = 16 * (3 * l) by ring] at a
  rw [Z8_sans, show 2 * (3 * l * 8) = 16 * (3 * l) by ring] at b
  exact e_le_of_bound (by omega) hL a b

/-- **Infinite-volume limit from the two inequalities with the constants `1.026` and `1/10`, unit quaternions**, for `β ≥ 0` and even `n`, with `N = 768 n`: exactly one linear form is the limit of the
Wilson expectations along the tori with even sides; it has decaying correlations, a Gibbs measure, an area law and a Hilbert space with a gap (`LimiteComplete` of `Haar3.lean`). -/
theorem limit_from_one_box {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h2 : 2 ∣ n) (h : Inequalities β n) : ∃! ν : C(VolumeInfini.ChampZ, ℝ) →ₗ[ℝ] ℝ, VolumeInfini.LimiteComplete β (768 * n) ν := by
  obtain ⟨l, rfl⟩ := h2
  rw [show 768 * (2 * l) = 512 * (3 * l) by ring]
  exact VolumeInfini.limite_complete_huit β (by omega : 1 ≤ 3 * l) ((e_le hβ (by omega) h).trans (by norm_num))

/-- The same for every real `β` if `4 ∣ n`, with `N = 384 n`. -/
theorem limit_from_one_box_even (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h : Inequalities β n) : ∃! ν : C(VolumeInfini.ChampZ, ℝ) →ₗ[ℝ] ℝ, VolumeInfini.LimiteComplete β (384 * n) ν := by
  obtain ⟨l, rfl⟩ := h4
  rw [show 384 * (4 * l) = 512 * (3 * l) by ring]
  exact VolumeInfini.limite_complete_huit β (by omega : 1 ≤ 3 * l) ((e_le_even β (by omega) h).trans (by norm_num))

/-- `limit_from_one_box` in matrix form: limit, decay of correlations, area law (`LimiteTexte` of `Haar3.lean`). -/
theorem limit_from_one_box_matrices {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h2 : 2 ∣ n) (h : Inequalities β n) :
    ∃! ν : C(Relecture.ChampTexte, ℝ) →ₗ[ℝ] ℝ, Relecture.LimiteTexte β (768 * n) ν :=
  Relecture.limite_texte_de_quaternions (limit_from_one_box hβ hn h2 h)

end OneBox
