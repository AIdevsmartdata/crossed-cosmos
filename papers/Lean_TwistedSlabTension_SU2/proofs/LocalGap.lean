import Interface
import Sectors

set_option autoImplicit false

namespace Tension

/-- The twist lowers the odd log trace by at least ρ, of which the
even spectral tail can absorb at most ρ/4. -/
private theorem odd_log_bound (S : Sectors) {M L : ℕ} (hM : 1 ≤ M) (hL : 1 ≤ L)
    {ρ : ℝ} (hρ : 0 < ρ) (hr : S.even.r M L ≤ ρ/4) (hR : ρ ≤ S.R M L) :
    Real.log (S.odd.Y M L) ≤ (L : ℝ) * Real.log (S.even.top M) - 3*ρ/4 := by
  have he := S.even.Y_pos hM hL
  have ho := S.odd.Y_pos hM hL
  unfold Sectors.R Sectors.Z at hR
  have hdiff := (le_div_iff₀ (add_pos he ho)).mp hR
  have hratio : S.odd.Y M L / S.even.Y M L ≤ 1 - ρ := by
    apply (div_le_iff₀ he).mpr
    linarith only [hdiff, mul_pos hρ ho]
  have hlog := Real.log_le_sub_one_of_pos (div_pos ho he)
  rw [Real.log_div ho.ne' he.ne'] at hlog
  have htrace : Real.log (S.odd.Y M L) ≤ Real.log (S.even.Y M L) - ρ := by
    linarith only [hlog, hratio]
  have ht : 0 < 1 + S.even.r M L :=
    add_pos_of_pos_of_nonneg zero_lt_one (S.even.r_nonneg hM hL)
  rw [S.even.form M L hM hL,
    Real.log_mul (pow_pos (S.even.top_pos M hM) L).ne' ht.ne', Real.log_pow] at htrace
  linarith only [htrace, Real.log_le_sub_one_of_pos ht, hr]

theorem local_gap (S : Sectors) {M L : ℕ} (hM : 1 ≤ M) (hL : 1 ≤ L)
    {ρ : ℝ} (hρ : 0 < ρ) (hr : S.even.r M L ≤ ρ/4) (hR : ρ ≤ S.R M L) :
    ρ/2 ≤ (L : ℝ) * S.gap M := by
  have hl := Real.log_le_log (pow_pos (S.odd.top_pos M hM) L) (S.odd.Y_low hM hL)
  rw [Real.log_pow] at hl
  unfold Sectors.gap
  linarith only [hl, odd_log_bound S hM hL hρ hr hR, hρ]

theorem long_gap (S : Sectors) {M L : ℕ} (hL : 1 ≤ L) (hM : L ≤ M)
    {ρ f : ℝ} (hρ : 0 < ρ) (hr : S.even.r L L ≤ ρ/4) (hR : ρ ≤ S.R L L)
    (hf : (M : ℝ)*f ≤ Real.log (S.even.top M))
    (hc : (L : ℝ)*(Real.log (S.even.top L) - L*f) ≤ ρ/4) :
    ρ * (M : ℝ) / (2 * (L : ℝ)^2) ≤ S.gap M := by
  have hs : Real.log (S.odd.Y L L) ≤ (L : ℝ)^2 * f - ρ/2 := by
    linarith only [odd_log_bound S hL hL hρ hr hR, hc]
  have hm := hL.trans hM
  have hp : (S.odd.top M ^ L) ^ L ≤ S.odd.Y L L ^ M := by
    calc
      (S.odd.top M ^ L) ^ L ≤ S.odd.Y M L ^ L :=
        pow_le_pow_left₀ (pow_pos (S.odd.top_pos M hm) L).le (S.odd.Y_low hm hL) L
      _ = S.odd.Y L M ^ L := by rw [S.odd.sym M L hm hL]
      _ ≤ _ := S.odd.norm hL hL hM
  have hl := Real.log_le_log (pow_pos (pow_pos (S.odd.top_pos M hm) L) L) hp
  rw [Real.log_pow, Real.log_pow, Real.log_pow] at hl
  have hLpos : (0 : ℝ) < L := by exact_mod_cast (show 0 < L from hL)
  apply (div_le_iff₀ (by positivity : 0 < 2 * (L : ℝ)^2)).mpr
  unfold Sectors.gap
  linarith only [hl, mul_le_mul_of_nonneg_left hs (Nat.cast_nonneg M : (0 : ℝ) ≤ M),
    mul_le_mul_of_nonneg_left hf (sq_nonneg (L : ℝ))]

end Tension
