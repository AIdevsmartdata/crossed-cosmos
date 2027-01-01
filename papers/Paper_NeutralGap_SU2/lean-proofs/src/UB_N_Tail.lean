import UB_N_Centered

/-!
The stationary tail estimate used in the separation lemma. We iterate a
centred majorant for the absolute value of the second eigenfunction.
No pointwise bound on this eigenfunction is assumed.
-/
noncomputable section
namespace Neutral

variable {X : Type} [Fintype X]

theorem tail_remainder (M : Chain X) {r : X → X → Prop} {a b gamma : ℝ}
    (g : X → ℝ) (h : Gap M r a) (hi : Fixed r (fun x => |g x|))
    (he : ∀ x, M.P g x = gamma * g x) (hn : M.E (fun x => g x ^ 2) = 1)
    (hb : 0 < b) (hbg : b ≤ gamma) (n : ℕ) :
    ∃ R : X → ℝ, Fixed r R ∧ M.E R = 0 ∧
      (∀ x, b ^ n * |g x| ≤ 1 + R x) ∧ M.E (fun x => R x ^ 2) ≤ a ^ (2*n) := by
  let u : X → ℝ := fun x => |g x|
  have hu : M.E (fun x => u x ^ 2) = 1 := by
    simpa only [u, sq_abs] using hn
  have hPu (x : X) : b * u x ≤ M.P u x := by
    calc
      b * u x ≤ gamma * |g x| := mul_le_mul_of_nonneg_right hbg (abs_nonneg _)
      _ = |M.P g x| := by rw [he x, abs_mul, abs_of_pos (hb.trans_le hbg)]
      _ ≤ M.P u x := M.abs_P g x
  induction n with
  | zero =>
    have hm : M.E u ≤ 1 := by
      refine le_of_sq_le_sq ?_ zero_le_one
      simpa only [one_pow, hu] using M.E_mean_sq u
    refine ⟨fun x => u x - M.E u, ?_, ?_, ?_, ?_⟩
    · exact fun x y hxy => congrArg (fun z => z - M.E u) (hi x y hxy)
    · rw [M.E_sub u (fun _ => M.E u), M.E_const, sub_self]
    · intro x
      rw [pow_zero, one_mul]
      change u x ≤ 1 + (u x - M.E u)
      linarith only [hm]
    · rw [Nat.mul_zero, pow_zero, M.E_center_sq u, hu]
      exact sub_le_self _ (sq_nonneg _)
  | succ n ih =>
    obtain ⟨R, hfix, hmean, hpoint, hsq⟩ := ih
    refine ⟨M.P R, h.stable _ hfix, (M.E_P R).trans hmean, ?_, ?_⟩
    · intro x
      calc
        b ^ (n + 1) * |g x| = b ^ n * (b * u x) := by rw [pow_succ, mul_assoc]
        _ ≤ b ^ n * M.P u x := mul_le_mul_of_nonneg_left (hPu x) (pow_nonneg hb.le _)
        _ = M.P (fun y => b ^ n * u y) x := (M.P_smul _ u x).symm
        _ ≤ M.P (fun y => 1 + R y) x := M.P_mono hpoint x
        _ = 1 + M.P R x := by rw [M.P_add (fun _ => 1) R, M.P_const]
    · have hh := h.second R hfix
      simp only [hmean, sub_zero] at hh
      rw [Nat.mul_succ, pow_add, mul_comm _ (a^2)]
      exact hh.trans (mul_le_mul_of_nonneg_left hsq (sq_nonneg _))

theorem tail_of_remainder (M : Chain X) {a b : ℝ} (g R : X → ℝ) (hb : 0 < b)
    (n : ℕ) (hR : ∀ x, b ^ n * |g x| ≤ 1 + R x)
    (hR2 : M.E (fun x => R x ^ 2) ≤ a ^ (2*n))
    (D : X → X → ℝ) (hD : ∀ x y, 0 ≤ D x y ∧ D x y ≤ 2) :
    M.J (fun x y => D x y * (g x)^2) ≤
      2 / (b^(2*n)) * M.J D + 4*(a/b)^(2*n) := by
  have hp (x y : X) :
      b^(2*n) * (D x y * (g x)^2) ≤ 2 * D x y + 4 * (R x)^2 := by
    have hsq : (b^n * |g x|)^2 ≤ (1 + R x)^2 := by
      simpa only [pow_two] using
        mul_self_le_mul_self (mul_nonneg (pow_nonneg hb.le n) (abs_nonneg _)) (hR x)
    calc
      b^(2*n) * (D x y * (g x)^2) = D x y * (b^n * |g x|)^2 := by
        rw [Nat.mul_comm 2 n, pow_mul, mul_pow, sq_abs]
        ring
      _ ≤ D x y * (1 + R x)^2 := mul_le_mul_of_nonneg_left hsq (hD x y).1
      _ ≤ 2 * D x y + 4 * (R x)^2 := by
        linarith only [mul_nonneg (hD x y).1 (sq_nonneg (R x - 1)),
          mul_nonneg (sub_nonneg.mpr (hD x y).2) (sq_nonneg (R x))]
  have hscale : b^(2*n) * M.J (fun x y => D x y * (g x)^2) ≤
      2 * M.J D + 4 * a^(2*n) := by
    calc
      _ = M.J (fun x y => b^(2*n) * (D x y * (g x)^2)) :=
        (M.J_smul _ (fun x y => D x y * (g x)^2)).symm
      _ ≤ M.J (fun x y => 2 * D x y + 4 * (R x)^2) := M.J_mono hp
      _ = 2 * M.J D + 4 * M.E (fun x => (R x)^2) := by
        rw [M.J_add (fun x y => 2 * D x y) (fun x _ => 4 * (R x)^2),
          M.J_smul 2 D, M.J_fst (fun x => 4 * (R x)^2),
          M.E_smul 4 (fun x => (R x)^2)]
      _ ≤ _ := add_le_add_right (mul_le_mul_of_nonneg_left hR2 (by norm_num : (0:ℝ) ≤ 4)) _
  calc
    _ ≤ (2 * M.J D + 4 * a^(2*n)) / b^(2*n) :=
      (le_div_iff₀ (pow_pos hb _)).2 (by rw [mul_comm]; exact hscale)
    _ = _ := by rw [div_pow]; ring

theorem tail (M : Chain X) {r : X → X → Prop} {a b gamma : ℝ}
    (g : X → ℝ) (h : Gap M r a) (hi : Fixed r (fun x => |g x|))
    (he : ∀ x, M.P g x = gamma * g x) (hn : M.E (fun x => g x ^ 2) = 1)
    (hb : 0 < b) (hbg : b ≤ gamma) (n : ℕ)
    (D : X → X → ℝ) (hD : ∀ x y, 0 ≤ D x y ∧ D x y ≤ 2) :
    M.J (fun x y => D x y * (g x)^2) ≤
      2 / (b^(2*n)) * M.J D + 4*(a/b)^(2*n) := by
  obtain ⟨R, _, _, hpoint, hsq⟩ := tail_remainder M g h hi he hn hb hbg n
  exact tail_of_remainder M g R hb n hpoint hsq D hD

#print axioms tail
end Neutral
