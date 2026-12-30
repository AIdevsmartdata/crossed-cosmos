import Etirement

/-! The three spatial chords of DESCENTE_trois_cylindres §5.
All integer lengths at least two are allowed. -/
set_option autoImplicit false
set_option maxHeartbeats 650000
namespace YM.TroisCylindres

private theorem young_seven {X Y : ℝ} (hx : 0 ≤ X) (hy : 0 ≤ Y) :
    7 * X * Y^6 ≤ 6 * Y^7 + X^7 := by
  have hh : 0 ≤ (X - Y)^2 *
      (X^5 + 2*X^4*Y + 3*X^3*Y^2 + 4*X^2*Y^3 + 5*X*Y^4 + 6*Y^5) := by
    positivity
  linear_combination hh

/-- Log-convexity at the three lengths n, 2n and 8n, with no interpolation
of powers to nonintegral exponents. -/
theorem power_chord_8 {f : ℕ → ℝ} (hf : OneBox.IsPowerSum f)
    {n : ℕ} (hn : 2 ≤ n) (ha : 0 < f n) (hb : 0 < f (2*n))
    (hc : 0 < f (8*n)) :
    7 * Real.log (f (2*n)) ≤ 6 * Real.log (f n) + Real.log (f (8*n)) := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  have sums (k : ℕ) (hk : 2 ≤ k) : HasSum (fun i => z i ^ k) (f k) := by
    rw [hz k hk]
    exact (OneBox.summable_powers h0 one_le_two hs hk).hasSum
  have hsum : (7 * f n * f (2*n)^6) * f (2*n) ≤
      (6 * f (2*n)^7) * f n + f n ^ 7 * f (8*n) := by
    refine hasSum_le (fun i => ?_)
      ((sums (2*n) (by omega)).mul_left (7 * f n * f (2*n)^6))
      (((sums n hn).mul_left (6 * f (2*n)^7)).add
        ((sums (8*n) (by omega)).mul_left (f n ^ 7)))
    have hzi := pow_nonneg (h0 i) n
    have hh := mul_le_mul_of_nonneg_right
      (young_seven (mul_nonneg ha.le hzi) hb.le) hzi
    change 7 * f n * f (2*n)^6 * z i ^ (2*n) ≤
      6 * f (2*n)^7 * z i ^ n + f n ^ 7 * z i ^ (8*n)
    rw [show z i ^ (2*n) = (z i ^ n)^2 by rw [Nat.mul_comm 2 n, pow_mul],
      show z i ^ (8*n) = (z i ^ n)^8 by rw [Nat.mul_comm 8 n, pow_mul]]
    linear_combination hh
  have hpow : f (2*n)^7 ≤ f n ^ 6 * f (8*n) := by
    apply le_of_mul_le_mul_left _ ha
    linear_combination hsum
  have hl := Real.log_le_log (pow_pos hb 7) hpow
  rw [Real.log_mul (pow_pos ha 6).ne' hc.ne', Real.log_pow, Real.log_pow] at hl
  norm_num at hl
  exact hl

variable {P : ℕ → ℕ → ℕ → ℕ → ℝ}

/-- Divide the finite chord by the time length by comparing linear growth
rates. No exchange of a derivative and a limit is needed. -/
theorem top_chord_8 (h : OneBox4.Boxes P) (hp : BoxPositive P)
    {n c d : ℕ} (hn : 2 ≤ n) (hc : 2 ≤ c) (hd : 2 ≤ d) :
    7 * topLog (fun k => P k (2*n) c d) ≤
      6 * topLog (fun k => P k n c d) + topLog (fun k => P k (8*n) c d) := by
  have hn₂ : 2 ≤ 2*n := by omega
  have hn₈ : 2 ≤ 8*n := by omega
  have ha := section_rate h hp hn hc hd
  have hb := section_rate h hp hn₂ hc hd
  have he := section_rate h hp hn₈ hc hd
  apply sub_nonpos.mp
  apply slope_le_zero (C :=
    6 * (Real.log (P 2 n c d) - 2 * topLog (fun k => P k n c d)) +
    (Real.log (P 2 (8*n) c d) - 2 * topLog (fun k => P k (8*n) c d)))
  intro k hk
  have hch := power_chord_8 (h.power k c d) hn (hp _ _ _ _ hn hk hc hd)
    (hp _ _ _ _ hn₂ hk hc hd) (hp _ _ _ _ hn₈ hk hc hd)
  change 7 * Real.log (P (2*n) k c d) ≤
    6 * Real.log (P n k c d) + Real.log (P (8*n) k c d) at hch
  rw [h.symm01 (2*n) k c d, h.symm01 n k c d, h.symm01 (8*n) k c d] at hch
  have h₁ := ha.growth 2 k le_rfl hk
  have h₂ := hb.lower k hk
  have h₈ := he.growth 2 k le_rfl hk
  norm_num only [Nat.cast_ofNat] at h₁ h₈
  linear_combination hch + 6 * h₁ + 7 * h₂ + h₈

/-- Extending one side from 2n to 8n multiplies the pressure loss relative
to the n-cube by at most 7/4. -/
theorem section_chord_8 (h : OneBox4.Boxes P) (hp : BoxPositive P)
    {n c d : ℕ} (hn : 2 ≤ n) (hc : n ≤ c) (hd : n ≤ d) :
    p0 P n - sectionP P (8*n) c d ≤
      (7/4 : ℝ) * (p0 P n - sectionP P (2*n) c d) := by
  have htop := top_chord_8 h hp hn (hn.trans hc) (hn.trans hd)
  have hmono := sectionP_le_cube h hp hn (le_refl n) hc hd
  have hn' : 0 < n := by omega
  have hc' : 0 < c := by omega
  have hd' : 0 < d := by omega
  have hscaled : 14 * sectionP P (2*n) c d ≤
      6 * sectionP P n c d + 8 * sectionP P (8*n) c d := by
    apply le_of_mul_le_mul_left _ (show 0 < (n : ℝ) * c * d by positivity)
    unfold sectionP
    push_cast
    field_simp
    linarith only [htop]
  linarith only [hmono, hscaled]

/-- All three sides are extended in succession. -/
theorem corde_8 (h : OneBox4.Boxes P) (hpos : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) :
    p0 P n - p0 P (8*n) ≤ (7/4 : ℝ)^3 * (p0 P n - p0 P (2*n)) := by
  have h₂ : n ≤ 2*n := by omega
  have h₈ : n ≤ 8*n := by omega
  have step₁ := section_chord_8 h hpos hn h₂ h₂
  have step₂ := section_chord_8 h hpos hn h₈ h₂
  have step₃ := section_chord_8 h hpos hn h₈ h₈
  rw [sectionP_cube P (2*n)] at step₁
  rw [sectionP_swap12 h (2*n) (8*n) (2*n)] at step₂
  rw [sectionP_cube P (8*n), sectionP_swap12 h (2*n) (8*n) (8*n),
    sectionP_swap23 h (8*n) (2*n) (8*n)] at step₃
  linear_combination 49 / 16 * step₁ + 7 / 4 * step₂ + step₃

#print axioms corde_8
end YM.TroisCylindres
